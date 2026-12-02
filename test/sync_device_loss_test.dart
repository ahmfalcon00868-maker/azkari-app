import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_keys.dart';

import 'sync_fakes.dart';

/// T13–T15: فقدان جهاز.
///
/// **حد G3 موثَّق هنا نصًّا واختبارًا:** مساهمة جهاز لم يكمل أي رفع ناجح ثم
/// تلف = فقد دائم؛ لا يدّعي المحرك غير ذلك.
void main() {
  group('فقدان جهاز', () {
    test('T13: جهاز يرفع ثم يتوقف — مساهمته تبقى سحابيًا', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 8,
      };
      a = (await syncState(a, server)).state;
      // A يتوقف هنا للأبد.
      expect(server.doc().counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n,
          8);

      final SyncRun b = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 0,
      }, server);

      expect(b.outcome.ok, isTrue);
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 8,
          reason: 'مساهمة A محفوظة');
      expect(b.state[SyncKeys.tasbihLifetime], 8,
          reason: 'B استلم مساهمة A محليًا');
    });

    test('T14 (حد G3): جهاز لم يرفع قط ثم تلف ⇒ لا يمكن استرجاع مساهمته',
        () async {
      final FakeSyncServer server = FakeSyncServer();
      // A يعدّل محليًا ولا يزامن أبدًا.
      final DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 12,
      };
      // B يزامن وحده.
      final SyncRun b = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 3,
      }, server);

      expect(a[SyncKeys.tasbihLifetime], 12);
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa'], isNull,
          reason: 'G3: ما لم يُرفع لا يوجد سحابيًا');
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 3);
      expect(b.state[SyncKeys.tasbihLifetime], 3);
    });

    test('T15: تلف بين الرفع والتحقق — الحالة تُحسم بالقراءة لا بالتخمين',
        () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      };
      a = (await syncState(a, server)).state;

      server.failPullAtCall = server.pullCalls + 2; // يفشل التحقق فقط
      final SyncRun dying = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 5);
      });
      expect(dying.outcome.kind, SyncOutcomeKind.offline);

      // بعد "تلف" A: القراءة التالية من جهاز آخر تُظهر النتيجة الحقيقية.
      final SyncRun b = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 0,
      }, server);

      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 5,
          reason: 'الكتابة كانت قد نجحت قبل التلف');
      expect(b.state[SyncKeys.tasbihLifetime], 5);
      expect(b.outcome.ok, isTrue);
    });
  });
}
