import 'dart:convert';

/// أوليات الدمج في طبقة المزامنة — **قاعدتان فقط**:
///
/// 1) [DeviceCounter]: عدّاد لكل جهاز، يُدمج بـ`max` لكل جهاز، والإجمالي = Σ `n`.
///    لا تُفقد زيادة ولا تُحتسب مرتين مهما تكرّرت المحاولة أو تغيّر ترتيبها.
/// 2) [ItemMap]: خريطة عناصر بمعرّف ثابت، لكل عنصر `ts` وجهاز، ويفوز الأحدث.
///    المجموعة (favorite/bookmark) = عناصر بقيمة `true`، والحذف = `del: true` بزمن.
///
/// لا يوجد شيء غير ذلك: لا CRDT عام، ولا ترقيم إصدارات متجهة، ولا مكتبات.

/// عدّاد جهاز واحد: `n` التراكمي لذلك الجهاز، `seq` آخر تسلسل، و`corr` زمن آخر
/// **تصحيح يدوي** (نقصان) إن حدث.
///
/// وجود `corr` يحلّ الحالة التي يصحّح فيها المستخدم العدّاد نزولًا: التصحيح
/// الأحدث يفوز على قيمة أعلى قادمة من السحابة، لكنه **لا يمسّ** مساهمات
/// الأجهزة الأخرى (لذلك يبقى الإجمالي مجموعًا صحيحًا).
class CounterEntry {
  const CounterEntry({required this.n, required this.seq, this.corr = 0});

  static const CounterEntry zero = CounterEntry(n: 0, seq: 0);

  final int n;
  final int seq;
  final int corr;

  CounterEntry plus(int delta) =>
      CounterEntry(n: n + delta, seq: seq + delta, corr: corr);

  CounterEntry corrected(int value, int at) =>
      CounterEntry(n: value < 0 ? 0 : value, seq: seq + 1, corr: at);

  /// الأحدث يفوز: التصحيح الأحدث أولًا، ثم الرقم الأكبر، ثم التسلسل.
  bool isNewerThan(CounterEntry other) {
    if (corr != other.corr) return corr > other.corr;
    if (n != other.n) return n > other.n;
    return seq > other.seq;
  }

  @override
  bool operator ==(Object other) =>
      other is CounterEntry &&
      other.n == n &&
      other.seq == seq &&
      other.corr == corr;

  @override
  int get hashCode => Object.hash(n, seq, corr);
}

/// عدّاد موزّع: مساهمة كل جهاز محفوظة منفصلة.
class DeviceCounter {
  DeviceCounter([Map<String, CounterEntry>? devices])
      : devices = <String, CounterEntry>{...?devices};

  factory DeviceCounter.fromJson(Map<String, dynamic> json) {
    final devices = <String, CounterEntry>{};
    for (final entry in json.entries) {
      if (entry.key.isEmpty) continue;
      final raw = entry.value;
      if (raw is Map<String, dynamic>) {
        devices[entry.key] = CounterEntry(
          n: (raw['n'] as num?)?.toInt() ?? 0,
          seq: (raw['s'] as num?)?.toInt() ?? 0,
          corr: (raw['c'] as num?)?.toInt() ?? 0,
        );
      }
    }
    return DeviceCounter(devices);
  }

  static final DeviceCounter empty = DeviceCounter();

  final Map<String, CounterEntry> devices;

  int get total =>
      devices.values.fold<int>(0, (sum, entry) => sum + entry.n);

  CounterEntry entryFor(String device) =>
      devices[device] ?? CounterEntry.zero;

  /// زيادة محلية: تُغيِّر مساهمة الجهاز الحالي فقط.
  DeviceCounter bump(String device, int delta) {
    final current = entryFor(device);
    return DeviceCounter(<String, CounterEntry>{
      ...devices,
      device: current.plus(delta),
    });
  }

  /// يوفّق مساهمة [device] مع الرقم المحلي الفعلي:
  ///
  /// - محلي أكبر ⇒ زيادة على هذا الجهاز فقط.
  /// - محلي أصغر (تراجع/إلغاء) ⇒ نقصان من مساهمة **هذا الجهاز** فقط،
  ///   ولا تُمسّ مساهمات الأجهزة الأخرى أبدًا.
  DeviceCounter reconcile(String device, int local,
      {int at = 0, bool allowDecrease = true}) {
    final int total = this.total;
    if (local > total) return bump(device, local - total);
    if (local < total) {
      // عدّاد تراكمي: النقصان كتابة قديمة من الذاكرة ⇒ يُتجاهل (لا يُفقد شيء).
      if (!allowDecrease) return this;
      final CounterEntry mine = entryFor(device);
      final int reduce = (total - local).clamp(0, mine.n).toInt();
      if (reduce == 0) return this;
      // نقصان = تصحيح مستخدم ⇒ يُسجّل بزمنه ليفوز على النسخ الأعلى القادمة.
      return DeviceCounter(<String, CounterEntry>{
        ...devices,
        device: mine.corrected(mine.n - reduce, at),
      });
    }
    return this;
  }

  /// تصفير/ضبط صريح: يُصفّر الإجمالي ويبدأ من [value] على هذا الجهاز وحده.
  DeviceCounter resetTo(String device, int value) {
    final seq = entryFor(device).seq + 1;
    return DeviceCounter(<String, CounterEntry>{
      device: CounterEntry(n: value < 0 ? 0 : value, seq: seq),
    });
  }

  /// الدمج: `max` لكل جهاز ⇒ رفع جهاز لا يمسح زيادات جهاز آخر.
  DeviceCounter merge(DeviceCounter other) {
    final merged = <String, CounterEntry>{...devices};
    other.devices.forEach((device, entry) {
      final mine = merged[device];
      if (mine == null || entry.isNewerThan(mine)) merged[device] = entry;
    });
    return DeviceCounter(merged);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        for (final entry in devices.entries)
          entry.key: <String, dynamic>{
            'n': entry.value.n,
            's': entry.value.seq,
            if (entry.value.corr != 0) 'c': entry.value.corr,
          },
      };

  @override
  bool operator ==(Object other) {
    if (other is! DeviceCounter) return false;
    if (other.devices.length != devices.length) return false;
    for (final entry in devices.entries) {
      if (other.devices[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(
      devices.entries.map((e) => Object.hash(e.key, e.value)).toList());
}

/// عنصر واحد داخل [ItemMap].
class SyncItem {
  const SyncItem({this.v, required this.t, required this.d, this.del = false});

  final Object? v;
  final int t;
  final String d;
  final bool del;

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (!del) 'v': v,
        't': t,
        'd': d,
        if (del) 'del': true,
      };

  static SyncItem fromJson(Map<String, dynamic> json) => SyncItem(
        v: json['v'],
        t: (json['t'] as num?)?.toInt() ?? 0,
        d: json['d'] as String? ?? '',
        del: json['del'] == true,
      );

  /// هل هذا العنصر أحدث من [other]؟
  static bool isNewer(SyncItem a, SyncItem b) =>
      a.t > b.t || (a.t == b.t && a.d.compareTo(b.d) > 0);
}

/// خريطة عناصر بمعرّف ثابت (تخدم العناصر والمجموعات معًا).
class ItemMap {
  ItemMap([Map<String, SyncItem>? items])
      : items = <String, SyncItem>{...?items};

  factory ItemMap.fromJson(Map<String, dynamic> json) {
    final items = <String, SyncItem>{};
    for (final entry in json.entries) {
      final raw = entry.value;
      if (raw is Map<String, dynamic>) {
        items[entry.key] = SyncItem.fromJson(raw);
      }
    }
    return ItemMap(items);
  }

  static final ItemMap empty = ItemMap();

  final Map<String, SyncItem> items;

  SyncItem? operator [](String id) => items[id];

  /// العناصر المرئية فقط (بلا حذف).
  Map<String, SyncItem> get visible => <String, SyncItem>{
        for (final entry in items.entries)
          if (!entry.value.del) entry.key: entry.value,
      };

  ItemMap put(String id, Object? value, {required int t, required String d}) =>
      ItemMap(<String, SyncItem>{
        ...items,
        id: SyncItem(v: value, t: t, d: d),
      });

  ItemMap drop(String id, {required int t, required String d}) =>
      ItemMap(<String, SyncItem>{
        ...items,
        id: SyncItem(t: t, d: d, del: true),
      });

  ItemMap merge(ItemMap other) {
    final merged = <String, SyncItem>{...items};
    other.items.forEach((id, item) {
      final mine = merged[id];
      if (mine == null || SyncItem.isNewer(item, mine)) {
        merged[id] = item;
      }
    });
    return ItemMap(merged);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        for (final entry in items.entries) entry.key: entry.value.toJson(),
      };
}

/// قيمة مفردة تتبع «الأحدث يفوز»، مع دعم `min` لمفاتيح مثل تاريخ التثبيت.
class SyncValue {
  const SyncValue({
    this.v,
    required this.t,
    required this.d,
    this.min = false,
  });

  final Object? v;
  final int t;
  final String d;
  final bool min;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': v,
        't': t,
        'd': d,
        if (min) 'min': true,
      };

  static SyncValue fromJson(Map<String, dynamic> json) => SyncValue(
        v: json['v'],
        t: (json['t'] as num?)?.toInt() ?? 0,
        d: json['d'] as String? ?? '',
        min: json['min'] == true,
      );

  SyncValue merge(SyncValue other) {
    if (min) {
      final a = v?.toString();
      final b = other.v?.toString();
      if (a == null || a.isEmpty) return other;
      if (b == null || b.isEmpty) return this;
      return a.compareTo(b) <= 0 ? this : other;
    }
    if (other.t > t) return other;
    if (other.t == t && other.d.compareTo(d) > 0) return other;
    return this;
  }
}

/// ترتيب مفتاحي ثابت: للمقارنة بين قيمتين متساويتين معنويًا بغضّ النظر عن
/// ترتيب إدخال المفاتيح في الخرائط.
String canonicalJson(Object? value) => jsonEncode(_canon(value));

Object? _canon(Object? value) {
  if (value is Map) {
    final byKey = <String, Object?>{
      for (final key in value.keys) key.toString(): value[key],
    };
    final keys = byKey.keys.toList()..sort();
    return <String, Object?>{for (final key in keys) key: _canon(byKey[key])};
  }
  if (value is List) {
    return value.map(_canon).toList();
  }
  return value;
}

/// بصمة ثابتة (FNV-1a مصغّرة إلى 62 بت لتبقى موجبة على كل المنصات).
String stableHash(String input) {
  const int prime = 0x100000001b3;
  const int mask = 0x3FFFFFFFFFFFFFFF;
  int hash = 0x1cbf29ce4842223;
  for (final unit in utf8.encode(input)) {
    hash = ((hash ^ unit) * prime) & mask;
  }
  return hash.toRadixString(16).padLeft(16, '0');
}
