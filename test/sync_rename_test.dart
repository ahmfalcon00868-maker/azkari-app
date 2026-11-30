import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_model.dart';
import 'package:azkari/services/sync/sync_pending.dart';
import 'package:azkari/services/sync/sync_rename.dart';

import 'sync_fakes.dart';

SyncDoc _docWith({required String device, required int n}) {
  final SyncDoc doc = SyncDoc(device: device)..updated = 100;
  doc.counters[SyncKeys.tasbihLifetime] = DeviceCounter(<String, CounterEntry>{
    device: CounterEntry(n: n, seq: n),
  });
  doc.items['bookmarkedSurahs'] = ItemMap(<String, SyncItem>{
    '2': SyncItem(v: true, t: 10, d: device),
  });
  doc.values['tasbihPhrase'] = SyncValue(v: 'سبحان الله', t: 10, d: device);
  return doc;
}

void main() {
  group('إعادة تسمية مساهمة الجهاز', () {
    test('T18: القيمة تُنقل كما هي بلا زيادة ولا نقصان', () {
      final SyncDoc doc = _docWith(device: 'dev-old', n: 7);
      final int totalBefore = doc.counter(SyncKeys.tasbihLifetime).total;

      final String? target = SyncRename.rename(doc, 'dev-old', 'dev-new');

      expect(target, 'dev-new');
      expect(doc.device, 'dev-new');
      final CounterEntry moved =
          doc.counter(SyncKeys.tasbihLifetime).devices['dev-new']!;
      expect(moved.n, 7);
      expect(moved.seq, 7);
      expect(doc.counter(SyncKeys.tasbihLifetime).total, totalBefore);
      expect(doc.counter(SyncKeys.tasbihLifetime).devices.containsKey('dev-old'),
          isFalse);
      expect(doc.items['bookmarkedSurahs']!.items['2']!.d, 'dev-new');
      expect(doc.values['tasbihPhrase']!.d, 'dev-new');
      expect(doc.values['tasbihPhrase']!.v, 'سبحان الله');
    });

    test('T19: تصادم الاسم ⇒ مفتاح جديد بلاحقة، بلا دمج المساهمتين', () {
      final SyncDoc doc = _docWith(device: 'dev-old', n: 5);
      doc.counters[SyncKeys.tasbihLifetime] =
          doc.counter(SyncKeys.tasbihLifetime).merge(
                DeviceCounter(<String, CounterEntry>{
                  'dev-new': const CounterEntry(n: 9, seq: 9),
                }),
              );

      final String? target = SyncRename.rename(doc, 'dev-old', 'dev-new');

      expect(target, 'dev-new#2');
      final DeviceCounter counter = doc.counter(SyncKeys.tasbihLifetime);
      expect(counter.devices['dev-new']!.n, 9, reason: 'المساهمة القائمة لم تُمسّ');
      expect(counter.devices['dev-new#2']!.n, 5, reason: 'المنقولة بقيمتها');
      expect(counter.total, 14, reason: 'لا جمع في مفتاح واحد');
      expect(counter.devices.length, 2);
    });

    test('T20: عاطلة — تشغيلها ثانيًا لا يغيّر شيئًا', () {
      final SyncDoc doc = _docWith(device: 'dev-old', n: 3);
      SyncRename.rename(doc, 'dev-old', 'dev-new');
      final String afterFirst = SyncPending.contentKey(doc);

      final String? second = SyncRename.rename(doc, 'dev-old', 'dev-new');

      expect(second, isNull);
      expect(SyncPending.contentKey(doc), afterFirst);
    });

    test('T21: التطبيق لا يكتب فوق تعديل محلي جرى أثناء الدورة', () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 4,
      });
      final SyncDoc before = await SyncStore.capture(prefs);

      // تعديل المستخدم أثناء الدورة.
      await prefs.setInt(SyncKeys.tasbihLifetime, 9);

      final SyncDoc remote = SyncDoc(device: 'dev-aaaa');
      remote.counters[SyncKeys.tasbihLifetime] = DeviceCounter(
        <String, CounterEntry>{'dev-bbbb': const CounterEntry(n: 20, seq: 20)},
      );
      await SyncStore.apply(prefs, remote, expected: before);

      expect(prefs.getInt(SyncKeys.tasbihLifetime), 9,
          reason: 'تعديل المستخدم لم يُكتب فوقه');
    });
  });
}
