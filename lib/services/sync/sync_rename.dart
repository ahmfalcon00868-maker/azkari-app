import 'sync_doc.dart';
import 'sync_model.dart';

/// إعادة تسمية مساهمة جهاز **مع الحفاظ على قيمتها** — بلا جمع وبلا دمج.
///
/// `deviceKey` يبقى هوية المساهمة المستقلة، و`uid` مالك المستند السحابي فقط.
/// تُستخدم عند تغيّر معرّف الجهاز المحلي (مسح/استعادة/تثبيت جديد) أو عند
/// استيراد مستند يحمل معرّف جهاز سابق.
///
/// القواعد الملزمة:
/// 1. القيمة `{n, s, c}` تُنقل كما هي (لا `max`، لا مجموع).
/// 2. `d` في العناصر/القيم يُعاد تسميته فقط (لا يُمسّ `v/t/del`).
/// 3. عند تصادم الاسم الهدف: مفتاح فريد بلاحقة `#2`, `#3`… والمساهمتان تبقى
///    منفصلتين (لا تُدمجان أبدًا).
/// 4. عاطلة: تشغيلها مرة ثانية لا يغيّر شيئًا.
class SyncRename {
  SyncRename._();

  /// يُعيد المفتاح الجديد، أو `null` إن لم يكن هناك ما يُنقل.
  static String? rename(SyncDoc doc, String from, String to) {
    if (from.isEmpty || to.isEmpty || from == to) return null;

    final bool hasFrom =
        doc.counters.values.any((c) => c.devices.containsKey(from)) ||
            doc.items.values
                .any((m) => m.items.values.any((i) => i.d == from)) ||
            doc.values.values.any((v) => v.d == from) ||
            doc.device == from;
    if (!hasFrom) return null;

    String target = to;
    int suffix = 2;
    while (_isOccupied(doc, target)) {
      target = '$to#$suffix';
      suffix++;
    }

    doc.counters.forEach((String key, DeviceCounter counter) {
      final CounterEntry? entry = counter.devices.remove(from);
      if (entry != null) counter.devices[target] = entry;
    });

    // جمع أولًا ثم الكتابة (بلا تعديل أثناء المرور).
    doc.items.forEach((String key, ItemMap map) {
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
      for (final MapEntry<String, SyncValue> entry in doc.values.entries)
        if (entry.value.d == from) entry.key,
    ];
    for (final String key in valueKeys) {
      final SyncValue value = doc.values[key]!;
      doc.values[key] =
          SyncValue(v: value.v, t: value.t, d: target, min: value.min);
    }

    if (doc.device == from) doc.device = target;
    return target;
  }

  /// هل المفتاح مستخدم أصلًا بمساهمة أخرى؟
  static bool _isOccupied(SyncDoc doc, String key) =>
      doc.counters.values.any((c) => c.devices.containsKey(key)) ||
      doc.items.values.any((m) => m.items.values.any((i) => i.d == key)) ||
      doc.values.values.any((v) => v.d == key);
}
