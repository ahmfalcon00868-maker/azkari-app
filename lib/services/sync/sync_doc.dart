import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'sync_keys.dart';
import 'sync_model.dart';

/// مستند المزامنة (schema = 2).
///
/// يُخزَّن محليًا في `SharedPreferences` تحت مفتاح واحد ([SyncKeys.metaKey])
/// ويُرسل/يُستقبل كـJSON. لا يحتوي أي مفتاح محظور (PRO/دفع/جهاز) — انظر
/// [SyncKeys.forbiddenExact].
class SyncDoc {
  SyncDoc({
    required this.device,
    this.updated = 0,
    Map<String, DeviceCounter>? counters,
    Map<String, ItemMap>? items,
    Map<String, SyncValue>? values,
  })  : counters = <String, DeviceCounter>{...?counters},
        items = <String, ItemMap>{...?items},
        values = <String, SyncValue>{...?values};

  factory SyncDoc.empty(String device) => SyncDoc(device: device);

  /// يفكّ أي مستند قادم، **ويسقط كل مفتاح خارج القائمة البيضاء**
  /// ([SyncKeys.synced]) — فلا يمكن لمستند مُلفّق أن يُدخل `is_azkari_pro`
  /// أو أي مفتاح غير مسموح إلى الذاكرة أو إلى نسخة لاحقة.
  factory SyncDoc.fromJson(Map<String, dynamic> json, {String? device}) {
    final counters = <String, DeviceCounter>{};
    final rawCounters = json['counters'];
    if (rawCounters is Map) {
      rawCounters.forEach((key, value) {
        final name = key.toString();
        if (value is Map && SyncKeys.isSynced(name)) {
          counters[name] = DeviceCounter.fromJson(value.cast<String, dynamic>());
        }
      });
    }
    final items = <String, ItemMap>{};
    final rawItems = json['items'];
    if (rawItems is Map) {
      rawItems.forEach((key, value) {
        final name = key.toString();
        if (value is Map && SyncKeys.isSynced(name)) {
          items[name] = ItemMap.fromJson(value.cast<String, dynamic>());
        }
      });
    }
    final values = <String, SyncValue>{};
    final rawValues = json['values'];
    if (rawValues is Map) {
      rawValues.forEach((key, value) {
        final name = key.toString();
        if (value is Map && SyncKeys.isSynced(name)) {
          values[name] = SyncValue.fromJson(value.cast<String, dynamic>());
        }
      });
    }
    return SyncDoc(
      device: device ?? json['device'] as String? ?? '',
      updated: (json['updated'] as num?)?.toInt() ?? 0,
      counters: counters,
      items: items,
      values: values,
    );
  }

  static const int schema = 2;

  String device;
  int updated;
  final Map<String, DeviceCounter> counters;
  final Map<String, ItemMap> items;
  final Map<String, SyncValue> values;

  DeviceCounter counter(String key) => counters[key] ?? DeviceCounter.empty;

  ItemMap itemMap(String key) => items[key] ?? ItemMap.empty;

  SyncValue? value(String key) => values[key];

  /// دمج مستندين: العدادات بـ`max` لكل جهاز، والعناصر بالأحدث لكل معرّف،
  /// والقيم المفردة بالأحدث (أو الأصغر لمفاتيح `min`).
  SyncDoc merge(SyncDoc other) {
    final merged = SyncDoc(
      device: device,
      updated: max(updated, other.updated),
      counters: <String, DeviceCounter>{...counters},
      items: <String, ItemMap>{...items},
      values: <String, SyncValue>{...values},
    );

    other.counters.forEach((key, counter) {
      final mine = merged.counters[key];
      merged.counters[key] = mine == null ? counter : mine.merge(counter);
    });
    other.items.forEach((key, map) {
      final mine = merged.items[key];
      merged.items[key] = mine == null ? map : mine.merge(map);
    });
    other.values.forEach((key, value) {
      final mine = merged.values[key];
      merged.values[key] = mine == null ? value : mine.merge(value);
    });
    return merged;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schema': schema,
        'device': device,
        'updated': updated,
        'counters': <String, dynamic>{
          for (final entry in counters.entries) entry.key: entry.value.toJson(),
        },
        'items': <String, dynamic>{
          for (final entry in items.entries) entry.key: entry.value.toJson(),
        },
        'values': <String, dynamic>{
          for (final entry in values.entries) entry.key: entry.value.toJson(),
        },
      };

  /// إعادة تسمية مساهمة جهاز **مع الحفاظ على قيمتها** — بلا جمع وبلا دمج.
  ///
  /// يُعيد المفتاح الهدف المستخدم (`to`، أو `to#2`… عند التصادم)، أو `null`
  /// إن لم يكن هناك ما يُنقل. العملية عاطلة عند التكرار.
  String? renameContribution(String from, String to) {
    if (from.isEmpty || to.isEmpty || from == to) return null;

    final bool hasFrom = counters.values.any((c) => c.devices.containsKey(from)) ||
        items.values.any((m) => m.items.values.any((i) => i.d == from)) ||
        values.values.any((v) => v.d == from) ||
        device == from;
    if (!hasFrom) return null;

    String target = to;
    int suffix = 2;
    while (_isDeviceOccupied(target)) {
      target = '$to#$suffix';
      suffix++;
    }

    counters.forEach((String key, DeviceCounter counter) {
      final CounterEntry? entry = counter.devices.remove(from);
      if (entry != null) counter.devices[target] = entry;
    });

    // جمع ثم كتابة (بلا تعديل أثناء المرور).
    items.forEach((String key, ItemMap map) {
      final List<String> ids = <String>[
        for (final MapEntry<String, SyncItem> entry in map.items.entries)
          if (entry.value.d == from) entry.key,
      ];
      for (final String id in ids) {
        final SyncItem item = map.items[id]!;
        map.items[id] =
            SyncItem(v: item.v, t: item.t, d: target, del: item.del);
      }
    });

    final List<String> valueKeys = <String>[
      for (final MapEntry<String, SyncValue> entry in values.entries)
        if (entry.value.d == from) entry.key,
    ];
    for (final String key in valueKeys) {
      final SyncValue value = values[key]!;
      values[key] = SyncValue(v: value.v, t: value.t, d: target, min: value.min);
    }

    if (device == from) device = target;
    return target;
  }

  bool _isDeviceOccupied(String key) =>
      counters.values.any((c) => c.devices.containsKey(key)) ||
      items.values.any((m) => m.items.values.any((i) => i.d == key)) ||
      values.values.any((v) => v.d == key);

  /// بصمة المحتوى (بلا `updated`/`device`) لتحديد «هل هناك تغيير لم يُرفع؟».
  String hash() => stableHash(
        canonicalJson(<String, dynamic>{
          'counters': toJson()['counters'],
          'items': toJson()['items'],
          'values': toJson()['values'],
        }),
      );
}

/// كل قراءات/كتابات طبقة المزامنة على التخزين المحلي.
///
/// المبدأ: **`SharedPreferences` هي مصدر الحقيقة**، والمستند مرآة قابلة للدمج.
/// لذلك لا يوجد Outbox: أي تغيير محلي يُلتقط بـ[capture]، ويُعلَّم «معلّقًا» تلقائيًا
/// لأن بصمته تختلف عن بصمة آخر رفع ناجح — وهذا يظل صحيحًا بعد إغلاق التطبيق.
class SyncStore {
  SyncStore._();

  /// بصمة آخر رفع ناجح (محلية، لا تُزامَن).
  static const String pushedHashKey = 'azkari_sync_v2_pushed_hash';

  static String deviceId(SharedPreferences prefs) {
    final existing = prefs.getString(SyncKeys.deviceKey);
    if (existing != null && existing.length >= 8) return existing;
    final created = _newId();
    prefs.setString(SyncKeys.deviceKey, created);
    return created;
  }

  static SyncDoc loadMeta(SharedPreferences prefs) {
    final raw = prefs.getString(SyncKeys.metaKey);
    if (raw == null || raw.isEmpty) return SyncDoc.empty('');
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        // نحتفظ بـ`device` المخزَّن في المستند (قد يكون معرّفًا قديمًا) حتى
        // يقارنه [capture] بالمعرّف الحالي ويعيد تسمية المساهمة قبل استبداله.
        return SyncDoc.fromJson(decoded);
      }
    } catch (_) {
      // مستند تالف لا يُسقط شيئًا: نبدأ من مستند فارغ، والبيانات الحقيقية
      // ما زالت في مفاتيح prefs وستُلتقط من جديد.
    }
    return SyncDoc.empty(prefs.getString(SyncKeys.deviceKey) ?? '');
  }

  static Future<void> saveMeta(SharedPreferences prefs, SyncDoc doc) =>
      prefs.setString(SyncKeys.metaKey, jsonEncode(doc.toJson()));

  /// يبني مستندًا يعكس الحالة المحلية الحالية، ويضيف `id` للعناصر التي بلا معرّف
  /// (مرة واحدة، بشكل غير مدمِّر)، ويحدّث العدادات من الفروق.
  static Future<SyncDoc> capture(SharedPreferences prefs, {int? now}) async {
    final int ts = now ?? DateTime.now().millisecondsSinceEpoch;
    final String device = deviceId(prefs);
    final SyncDoc doc = loadMeta(prefs);

    // (S4) استُعيد مستند قديم أو تغيّر معرّف الجهاز: نعيد تسمية المساهمة
    // القديمة إلى المعرّف الحالي **بحفظ قيمتها** ({n,s,c} لا تُجمع ولا تُدمج).
    final String storedDevice = doc.device;
    if (storedDevice.isNotEmpty && storedDevice != device) {
      doc.renameContribution(storedDevice, device);
    }
    doc.device = device;
    doc.updated = ts;

    // ── العدادات: الفرق بين الرقم المحلي وإجمالي المستند يُنسَب لهذا الجهاز.
    for (final String key in SyncKeys.counters) {
      final int? local = prefs.getInt(key);
      if (local == null) continue;
      doc.counters[key] = doc.counter(key).reconcile(
            device,
            local,
            at: ts,
            allowDecrease: SyncKeys.editableCounters.contains(key),
          );
    }

    // ── القيم المفردة.
    for (final String key in SyncKeys.intValues) {
      final int? local = prefs.getInt(key);
      if (local != null) _putValue(doc, key, local, ts, device);
    }
    for (final String key in SyncKeys.stringValues) {
      final String? local = prefs.getString(key);
      if (local != null) _putValue(doc, key, local, ts, device);
    }
    for (final String key in SyncKeys.boolValues) {
      final bool? local = prefs.getBool(key);
      if (local != null) _putValue(doc, key, local, ts, device);
    }
    for (final String key in SyncKeys.minValues) {
      final String? local = prefs.getString(key);
      if (local == null) continue;
      final SyncValue candidate = SyncValue(v: local, t: ts, d: device, min: true);
      final SyncValue? current = doc.values[key];
      doc.values[key] = current == null ? candidate : current.merge(candidate);
    }

    // ── قوائم JSON بمعرّف ثابت (تُضاف المعرّفات مرة واحدة فقط).
    for (final String key in SyncKeys.jsonListItems) {
      final List<Map<String, dynamic>> list = await ensureIds(prefs, key);
      ItemMap map = doc.itemMap(key);
      final Set<String> seen = <String>{};
      for (final Map<String, dynamic> element in list) {
        final String id = element['id'].toString();
        seen.add(id);
        final Object? value = key == SyncKeys.customHabits
            ? _withoutHabitDone(element)
            : element;
        final SyncItem? current = map[id];
        if (current == null || canonicalJson(current.v) != canonicalJson(value)) {
          map = map.put(id, value, t: ts, d: device);
        }
      }
      for (final String id in map.visible.keys.toList()) {
        if (!seen.contains(id)) map = map.drop(id, t: ts, d: device);
      }
      doc.items[key] = map;
    }

    // ── خريطة التجاوزات (المفتاح هو المعرّف أصلًا).
    final String? overrides = prefs.getString(SyncKeys.editedAzkarOverrides);
    if (overrides != null && overrides.isNotEmpty) {
      final Object? decoded = _tryDecode(overrides);
      if (decoded is Map) {
        ItemMap map = doc.itemMap(SyncKeys.editedAzkarOverrides);
        final Set<String> seen = <String>{};
        decoded.forEach((id, value) {
          final String key = id.toString();
          seen.add(key);
          final SyncItem? current = map[key];
          if (current == null ||
              canonicalJson(current.v) != canonicalJson(value)) {
            map = map.put(key, value, t: ts, d: device);
          }
        });
        for (final String id in map.visible.keys.toList()) {
          if (!seen.contains(id)) map = map.drop(id, t: ts, d: device);
        }
        doc.items[SyncKeys.editedAzkarOverrides] = map;
      }
    }

    // ── المجموعات (إشارات مرجعية، معرّفات محذوفة).
    for (final String key in SyncKeys.setKeys) {
      final List<String>? list = prefs.getStringList(key);
      if (list == null) continue;
      ItemMap map = doc.itemMap(key);
      final Set<String> seen = list.map((e) => e.toString()).toSet();
      for (final String id in seen) {
        final SyncItem? current = map[id];
        if (current == null || current.del || current.v != true) {
          map = map.put(id, true, t: ts, d: device);
        }
      }
      for (final String id in map.visible.keys.toList()) {
        if (!seen.contains(id)) map = map.drop(id, t: ts, d: device);
      }
      doc.items[key] = map;
    }

    // ── المفضّلة: تُشتق من `azkarState` (العدّاد اليومي يبقى محليًا).
    final String? azkarState = prefs.getString(SyncKeys.azkarState);
    if (azkarState != null && azkarState.isNotEmpty) {
      final Object? decoded = _tryDecode(azkarState);
      if (decoded is List) {
        ItemMap map = doc.itemMap(SyncKeys.favoritesItemKey);
        final Set<String> favorites = <String>{};
        for (final Object? element in decoded) {
          if (element is Map && element['favorite'] == true) {
            final Object? id = element['id'];
            if (id != null) favorites.add(id.toString());
          }
        }
        for (final String id in favorites) {
          final SyncItem? current = map[id];
          if (current == null || current.del || current.v != true) {
            map = map.put(id, true, t: ts, d: device);
          }
        }
        for (final String id in map.visible.keys.toList()) {
          if (!favorites.contains(id)) map = map.drop(id, t: ts, d: device);
        }
        doc.items[SyncKeys.favoritesItemKey] = map;
      }
    }

    await saveMeta(prefs, doc);
    return doc;
  }

  /// يطبّق مستندًا (مدموجًا) على الحالة المحلية. لا يحذف أي مفتاح محلي آخر.
  ///
  /// إذا مُرِّر [expected] (المستند الملتقَط *قبل* الدمج) فكل مفتاح تغيّر محليًا
  /// بعد الالتقاط **لا يُكتب فوقه**؛ أي تعديل حصل أثناء تطبيق بيانات بعيدة يبقى
  /// في `SharedPreferences` ويُلتقط في المرة التالية (لا يضيع ولا يُعدّ مرفوعًا).
  static Future<void> apply(
    SharedPreferences prefs,
    SyncDoc doc, {
    SyncDoc? expected,
  }) async {
    bool untouched(Object? current, Object? before) =>
        expected == null || current == before;

    for (final String key in SyncKeys.counters) {
      final DeviceCounter? counter = doc.counters[key];
      if (counter == null) continue;
      if (expected != null) {
        // null = المفتاح لم يكن موجودًا عند الالتقاط (جهاز جديد) ⇒ يُكتب.
        final int? before =
            expected.counters.containsKey(key) ? expected.counter(key).total : null;
        if (prefs.getInt(key) != before) continue;
      }
      await prefs.setInt(key, counter.total);
    }
    for (final String key in SyncKeys.intValues) {
      final Object? v = doc.values[key]?.v;
      if (v is int && untouched(prefs.getInt(key), expected?.values[key]?.v)) {
        await prefs.setInt(key, v);
      }
    }
    for (final String key in SyncKeys.stringValues) {
      final Object? v = doc.values[key]?.v;
      if (v is String &&
          untouched(prefs.getString(key), expected?.values[key]?.v)) {
        await prefs.setString(key, v);
      }
    }
    for (final String key in SyncKeys.boolValues) {
      final Object? v = doc.values[key]?.v;
      if (v is bool && untouched(prefs.getBool(key), expected?.values[key]?.v)) {
        await prefs.setBool(key, v);
      }
    }
    for (final String key in SyncKeys.minValues) {
      final Object? v = doc.values[key]?.v;
      if (v is String &&
          untouched(prefs.getString(key), expected?.values[key]?.v)) {
        await prefs.setString(key, v);
      }
    }

    // قوائم JSON.
    for (final String key in SyncKeys.jsonListItems) {
      final ItemMap? map = doc.items[key];
      if (map == null || map.items.isEmpty) continue;
      if (expected != null) {
        // حرس المحتوى (لا المعرّفات فقط): أي تعديل على عنصر موجود بنفس `id`
        // أثناء الدورة يمنع الكتابة فوقه، ويبقى محليًا ويُلتقط لاحقًا.
        final Map<String, String> local =
            _localListContent(await ensureIds(prefs, key), key);
        final Map<String, String> snapshot =
            _itemContent(expected.itemMap(key));
        if (!_sameContent(local, snapshot)) continue;
      }
      if (key == SyncKeys.customHabits) {
        await _applyHabits(prefs, map);
      } else {
        final List<Object?> list = <Object?>[
          for (final SyncItem item in map.visible.values) item.v,
        ];
        await prefs.setString(key, jsonEncode(list));
      }
    }

    final ItemMap? overrides = doc.items[SyncKeys.editedAzkarOverrides];
    if (overrides != null &&
        overrides.items.isNotEmpty &&
        (expected == null ||
            _sameMapContent(
                prefs.getString(SyncKeys.editedAzkarOverrides),
                expected.itemMap(SyncKeys.editedAzkarOverrides)))) {
      await prefs.setString(
        SyncKeys.editedAzkarOverrides,
        jsonEncode(<String, Object?>{
          for (final entry in overrides.visible.entries) entry.key: entry.value.v,
        }),
      );
    }

    for (final String key in SyncKeys.setKeys) {
      final ItemMap? map = doc.items[key];
      if (map == null || map.items.isEmpty) continue;
      final current = (prefs.getStringList(key) ?? const <String>[]).toSet();
      if (expected != null &&
          !_sameSet(current, expected.itemMap(key).visible.keys)) {
        continue;
      }
      await prefs.setStringList(key, _sortedStrings(map.visible.keys));
    }

    final ItemMap? favorites = doc.items[SyncKeys.favoritesItemKey];
    if (favorites != null &&
        favorites.items.isNotEmpty &&
        (expected == null ||
            _sameSet(_favoriteIds(prefs),
                expected.itemMap(SyncKeys.favoritesItemKey).visible.keys))) {
      await _applyFavorites(prefs, favorites);
    }
  }

  /// يستقبل مستندًا من السحابة: يلتقط المحلي، يدمج، يحفظ، يطبّق.
  /// (دوال الشبكة تُترك للمرحلة التالية — هذه دالة نقية قابلة للاختبار.)
  static Future<SyncDoc> acceptRemote(
    SharedPreferences prefs,
    SyncDoc remote, {
    int? now,
    bool markAsPushed = false,
  }) async {
    final SyncDoc local = await capture(prefs, now: now);
    final SyncDoc merged = local.merge(remote)..device = local.device;
    merged.updated = now ?? DateTime.now().millisecondsSinceEpoch;
    await saveMeta(prefs, merged);
    await apply(prefs, merged, expected: local);
    if (markAsPushed) await markPushed(prefs, merged);
    return merged;
  }

  /// هل توجد تغييرات محلية لم تُرفع؟ يعتمد على البصمة ⇒ يصمد بعد إغلاق التطبيق.
  static Future<bool> isPending(SharedPreferences prefs) async {
    final SyncDoc doc = await capture(prefs);
    final String? pushed = prefs.getString(pushedHashKey);
    return pushed == null || pushed != doc.hash();
  }

  /// يُسجّل أن [uploaded] (المستند الذي رُفع فعلًا) وصل للسحابة.
  ///
  /// **لا نعيد الالتقاط هنا**: لو حدث تعديل محلي بعد الرفع وقبل هذه اللحظة
  /// فبصمته تختلف عن البصمة المرفوعة، فيبقى الحساب «معلّقًا» ولا يُفقد التعديل.
  static Future<void> markPushed(
      SharedPreferences prefs, SyncDoc uploaded) async {
    await prefs.setString(pushedHashKey, uploaded.hash());
  }

  // ── أدوات داخلية ──────────────────────────────────────────────────

  /// يضيف `id` لأي عنصر ناقص في قائمة JSON، ويكتبها مرة واحدة فقط.
  /// **لا يحذف أي حقل** ولا يغيّر ترتيب العناصر.
  static Future<List<Map<String, dynamic>>> ensureIds(
      SharedPreferences prefs, String key) async {
    final String? raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final Object? decoded = _tryDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];

    bool changed = false;
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
    for (final Object? element in decoded) {
      if (element is! Map) continue;
      final Map<String, dynamic> map = element.cast<String, dynamic>();
      final Object? id = map['id'];
      if (id == null || id.toString().isEmpty) {
        map['id'] = _newId();
        changed = true;
      }
      out.add(map);
    }
    if (changed) await prefs.setString(key, jsonEncode(out));
    return out;
  }

  static Future<void> _applyHabits(SharedPreferences prefs, ItemMap doc) async {
    final List<Map<String, dynamic>> local =
        await ensureIds(prefs, SyncKeys.customHabits);
    final Map<String, Map<String, dynamic>> byId = <String, Map<String, dynamic>>{
      for (final Map<String, dynamic> element in local)
        element['id'].toString(): element,
    };
    final List<Map<String, dynamic>> out = <Map<String, dynamic>>[];
    for (final Map<String, dynamic> element in local) {
      final String id = element['id'].toString();
      final SyncItem? item = doc[id];
      if (item == null || item.del) continue; // محذوفة (محليًا أو من جهاز آخر)
      final Map<String, dynamic>? value = _asMap(item.v);
      if (value == null) continue;
      out.add(<String, dynamic>{
        ...value,
        'id': id,
        SyncKeys.habitDoneField: element[SyncKeys.habitDoneField] ?? false,
      });
    }
    final List<MapEntry<String, SyncItem>> added = doc.visible.entries
        .where((entry) => !byId.containsKey(entry.key))
        .toList()
      ..sort((a, b) => a.value.t.compareTo(b.value.t));
    for (final MapEntry<String, SyncItem> entry in added) {
      final Map<String, dynamic>? value = _asMap(entry.value.v);
      if (value == null) continue;
      out.add(<String, dynamic>{
        ...value,
        'id': entry.key,
        SyncKeys.habitDoneField: false,
      });
    }
    await prefs.setString(SyncKeys.customHabits, jsonEncode(out));
  }

  /// يعدّل علم المفضّلة فقط داخل `azkarState` — **لا يمسّ `count` ولا أي حقل آخر**.
  ///
  /// إن لم يكن `azkarState` موجودًا بعد (جهاز جديد)، تُضاف عناصر المفضّلة فقط
  /// بـ`count: 0`، وهي حالة الجهاز الجديد أصلًا.
  static Future<void> _applyFavorites(
      SharedPreferences prefs, ItemMap favorites) async {
    final String? raw = prefs.getString(SyncKeys.azkarState);
    final List<Object?> out = <Object?>[];
    final Set<String> seen = <String>{};
    final Object? decoded = raw == null || raw.isEmpty ? null : _tryDecode(raw);
    if (decoded is List) {
      for (final Object? element in decoded) {
        if (element is! Map) {
          out.add(element);
          continue;
        }
        final Map<String, dynamic> map = element.cast<String, dynamic>();
        final String? id = map['id']?.toString();
        if (id != null) {
          seen.add(id);
          final SyncItem? item = favorites[id];
          if (item != null) map['favorite'] = !item.del;
        }
        out.add(map);
      }
    }
    for (final String id in favorites.visible.keys) {
      if (seen.contains(id)) continue;
      out.add(<String, dynamic>{
        'id': int.tryParse(id) ?? id,
        'count': 0,
        'favorite': true,
      });
    }
    if (out.isEmpty) return;
    await prefs.setString(SyncKeys.azkarState, jsonEncode(out));
  }

  static void _putValue(
      SyncDoc doc, String key, Object value, int ts, String device) {
    final SyncValue? current = doc.values[key];
    if (current != null && canonicalJson(current.v) == canonicalJson(value)) {
      return;
    }
    doc.values[key] = SyncValue(v: value, t: ts, d: device);
  }

  static Map<String, dynamic> _withoutHabitDone(Map<String, dynamic> element) {
    final copy = Map<String, dynamic>.from(element)
      ..remove(SyncKeys.habitDoneField);
    return copy;
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map) return value.cast<String, dynamic>();
    return null;
  }

  static Object? _tryDecode(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// محتوى القائمة المحلية المُزامَن: `{id: canonical(value)}` مع إسقاط
  /// الحقول المحلية عمدًا (مثل `habitDone` في العادات).
  static Map<String, String> _localListContent(
      List<Map<String, dynamic>> list, String key) {
    final Map<String, String> out = <String, String>{};
    for (final Map<String, dynamic> element in list) {
      final String id = element['id'].toString();
      final Object? value = key == SyncKeys.customHabits
          ? _withoutHabitDone(element)
          : element;
      out[id] = canonicalJson(value);
    }
    return out;
  }

  /// محتوى لقطة الالتقاط لنفس المفتاح.
  static Map<String, String> _itemContent(ItemMap map) => <String, String>{
        for (final MapEntry<String, SyncItem> entry in map.visible.entries)
          entry.key: canonicalJson(entry.value.v),
      };

  /// محتوى خريطة JSON محلية (مثل `editedAzkarOverrides`) مقابل اللقطة.
  static bool _sameMapContent(String? raw, ItemMap snapshot) {
    final Map<String, String> local = <String, String>{};
    if (raw != null && raw.isNotEmpty) {
      final Object? decoded = _tryDecode(raw);
      if (decoded is! Map) return false;
      decoded.forEach((Object? id, Object? value) {
        local[id.toString()] = canonicalJson(value);
      });
    }
    return _sameContent(local, _itemContent(snapshot));
  }

  static bool _sameContent(
      Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, String> entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static bool _sameSet(Set<String> current, Iterable<String> before) {
    final expected = before.toSet();
    if (expected.length != current.length) return false;
    for (final id in expected) {
      if (!current.contains(id)) return false;
    }
    return true;
  }

  static Set<String> _favoriteIds(SharedPreferences prefs) {
    final raw = prefs.getString(SyncKeys.azkarState);
    if (raw == null || raw.isEmpty) return <String>{};
    final decoded = _tryDecode(raw);
    if (decoded is! List) return <String>{};
    final ids = <String>{};
    for (final element in decoded) {
      if (element is Map && element['favorite'] == true && element['id'] != null) {
        ids.add(element['id'].toString());
      }
    }
    return ids;
  }

  static List<String> _sortedStrings(Iterable<String> ids) {
    final list = ids.toList();
    list.sort((a, b) {
      final int? na = int.tryParse(a);
      final int? nb = int.tryParse(b);
      if (na != null && nb != null) return na.compareTo(nb);
      return a.compareTo(b);
    });
    return list;
  }

  static final Random _random = Random.secure();

  static String _newId() {
    final buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      buffer.write(_random.nextInt(16).toRadixString(16));
    }
    return buffer.toString();
  }
}
