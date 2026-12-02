import 'dart:convert';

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
      final SyncDoc doc = _docWith(device: 'dev-aaaa', n: 7);
      final int totalBefore = doc.counter(SyncKeys.tasbihLifetime).total;

      final String? target = SyncRename.rename(doc, 'dev-aaaa', 'dev-bbbb');

      expect(target, 'dev-bbbb');
      expect(doc.device, 'dev-bbbb');
      final CounterEntry moved =
          doc.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!;
      expect(moved.n, 7);
      expect(moved.seq, 7);
      expect(doc.counter(SyncKeys.tasbihLifetime).total, totalBefore);
      expect(doc.counter(SyncKeys.tasbihLifetime).devices.containsKey('dev-aaaa'),
          isFalse);
      expect(doc.items['bookmarkedSurahs']!.items['2']!.d, 'dev-bbbb');
      expect(doc.values['tasbihPhrase']!.d, 'dev-bbbb');
      expect(doc.values['tasbihPhrase']!.v, 'سبحان الله');
    });

    test('T19: تصادم الاسم ⇒ مفتاح جديد بلاحقة، بلا دمج المساهمتين', () {
      final SyncDoc doc = _docWith(device: 'dev-aaaa', n: 5);
      doc.counters[SyncKeys.tasbihLifetime] =
          doc.counter(SyncKeys.tasbihLifetime).merge(
                DeviceCounter(<String, CounterEntry>{
                  'dev-bbbb': const CounterEntry(n: 9, seq: 9),
                }),
              );

      final String? target = SyncRename.rename(doc, 'dev-aaaa', 'dev-bbbb');

      expect(target, 'dev-bbbb#2');
      final DeviceCounter counter = doc.counter(SyncKeys.tasbihLifetime);
      expect(counter.devices['dev-bbbb']!.n, 9, reason: 'المساهمة القائمة لم تُمسّ');
      expect(counter.devices['dev-bbbb#2']!.n, 5, reason: 'المنقولة بقيمتها');
      expect(counter.total, 14, reason: 'لا جمع في مفتاح واحد');
      expect(counter.devices.length, 2);
    });

    test('T20: عاطلة — تشغيلها ثانيًا لا يغيّر شيئًا', () {
      final SyncDoc doc = _docWith(device: 'dev-aaaa', n: 3);
      SyncRename.rename(doc, 'dev-aaaa', 'dev-bbbb');
      final String afterFirst = SyncPending.contentKey(doc);

      final String? second = SyncRename.rename(doc, 'dev-aaaa', 'dev-bbbb');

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

  group('توصيل loadMeta/capture بإعادة التسمية', () {
    String metaWith(String device, Map<String, Object?> counters) =>
        jsonEncode(<String, Object?>{
          'schema': 2,
          'device': device,
          'updated': 5,
          'counters': counters,
          'items': <String, Object?>{
            'bookmarkedSurahs': <String, Object?>{
              '2': <String, Object?>{'v': true, 't': 5, 'd': device},
            },
          },
          'values': <String, Object?>{
            'tasbihPhrase': <String, Object?>{
              'v': 'سبحان الله',
              't': 5,
              'd': device,
            },
          },
        });

    test('T32: مستند قديم ⇒ loadMeta يحفظ الجهاز وcapture يعيد التسمية ودورة كاملة',
        () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 6,
        SyncKeys.metaKey: metaWith('dev-aaaa', <String, Object?>{
          'tasbihLifetime': <String, Object?>{
            'dev-aaaa': <String, Object?>{'n': 6, 's': 6},
          },
        }),
      });

      // (1) الهوية القديمة محفوظة، لا يطمسها deviceKey الحالي.
      expect(SyncStore.loadMeta(prefs).device, 'dev-aaaa');

      // (2) capture يعيد التسمية بحفظ القيمة قبل استبدال الهوية.
      final SyncDoc doc = await SyncStore.capture(prefs);
      expect(doc.device, 'dev-bbbb');
      expect(doc.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa'], isNull);
      expect(doc.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 6);
      expect(doc.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.seq, 6);
      expect(doc.items['bookmarkedSurahs']!.items['2']!.d, 'dev-bbbb');
      expect(doc.values['tasbihPhrase']!.d, 'dev-bbbb');
      expect(doc.values['tasbihPhrase']!.v, 'سبحان الله');

      // (3) دورة مزامنة كاملة والخادم يحمل مساهمة الجهاز القديم أيضًا.
      final FakeSyncServer server = FakeSyncServer();
      final SyncDoc seeded = SyncDoc(device: 'dev-aaaa');
      seeded.counters[SyncKeys.tasbihLifetime] = DeviceCounter(
        <String, CounterEntry>{
          'dev-aaaa': const CounterEntry(n: 4, seq: 4),
        },
      );
      server.seedDoc(seeded);

      final DeviceState state = <String, Object?>{
        for (final String key in prefs.getKeys()) key: prefs.get(key),
      };
      final SyncRun run = await syncState(state, server);

      final SyncDoc row = server.doc();
      expect(run.outcome.ok, isTrue);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 4,
          reason: 'مساهمة الجهاز القديم لم تُدمج ولا تُمحَ');
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 6);
      expect(row.counter(SyncKeys.tasbihLifetime).total, 10);
    });

    test('T33: تصادم داخل capture ⇒ لاحقة فريدة بلا دمج', () async {
      final SharedPreferences prefs = await device(<String, Object>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 14,
        SyncKeys.metaKey: metaWith('dev-aaaa', <String, Object?>{
          'tasbihLifetime': <String, Object?>{
            'dev-aaaa': <String, Object?>{'n': 5, 's': 5},
            'dev-bbbb': <String, Object?>{'n': 9, 's': 9},
          },
        }),
      });

      final SyncDoc doc = await SyncStore.capture(prefs);
      final DeviceCounter counter = doc.counter(SyncKeys.tasbihLifetime);

      expect(counter.devices['dev-bbbb']!.n, 9, reason: 'المساهمة القائمة سليمة');
      expect(counter.devices['dev-bbbb#2']!.n, 5, reason: 'المنقولة بقيمتها');
      expect(counter.devices['dev-aaaa'], isNull);
      expect(counter.total, 14, reason: 'لا جمع');
    });
  });
}
