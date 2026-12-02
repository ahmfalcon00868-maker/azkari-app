import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_remote.dart';

import 'sync_fakes.dart';

/// T7–T12: الشبكة وإعادة المحاولة. (التباعد الزمني في SyncTriggers، وهذه
/// الاختبارات تثبت أن المحرك نفسه لا يكرّر ولا يعلن نجاحًا زائفًا.)
void main() {
  group('الشبكة وإعادة المحاولة', () {
    test('T7: تعذّر السحب — محلي فقط، بلا كتابة', () async {
      final FakeSyncServer server = FakeSyncServer()
        ..forcedPullError = PushStatus.offline;
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 4,
      }, server);

      expect(run.outcome.kind, SyncOutcomeKind.offline);
      expect(server.insertCalls, 0);
      expect(server.updateCalls, 0);
      expect(run.state[SyncKeys.tasbihLifetime], 4);
      expect(run.state[SyncStore.pushedHashKey], isNull);
    });

    test('T8: فشل الرفع بعد سحب ناجح — لا تُسجَّل بصمة رفع', () async {
      final FakeSyncServer server = FakeSyncServer()
        ..failPushTimes = 1
        ..failPushStatus = PushStatus.offline;
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 6,
      }, server);

      expect(run.outcome.kind, SyncOutcomeKind.offline);
      expect(server.insertCalls, 1);
      expect(server.payload, isNull);
      expect(run.state[SyncStore.pushedHashKey], isNull);
      expect(run.state[SyncKeys.tasbihLifetime], 6);
    });

    test('T9: فشل خادم ثم نجاح — بلا تكرار في العدادات', () async {
      final FakeSyncServer server = FakeSyncServer()
        ..failPushTimes = 1
        ..failPushStatus = PushStatus.offline;
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 5,
      };

      final SyncRun first = await syncState(a, server);
      expect(first.outcome.kind, SyncOutcomeKind.offline);

      final SyncRun second = await syncState(first.state, server);
      expect(second.outcome.kind, SyncOutcomeKind.pushed);

      final SyncRun third = await syncState(second.state, server);
      expect(third.outcome.kind, SyncOutcomeKind.upToDate);

      expect(server.doc().counter(SyncKeys.tasbihLifetime).total, 5);
      expect(second.state[SyncKeys.tasbihLifetime], 5);
    });

    test('T10: 429 لا يفتح موجة محاولات', () async {
      final FakeSyncServer server = FakeSyncServer()
        ..failPushTimes = 99
        ..failPushStatus = PushStatus.offline;
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 3,
      }, server);

      expect(run.outcome.kind, SyncOutcomeKind.offline);
      expect(server.updateCalls + server.insertCalls, 1,
          reason: 'محاولة واحدة لكل دورة');
    });

    test('T11: بلا جلسة ⇒ لا شبكة إطلاقًا · و403 ⇒ forbidden بلا تكرار', () async {
      final FakeSyncServer server = FakeSyncServer();
      late SyncOutcome noSession;
      await withDevice(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      }, (prefs) async {
        noSession = await engineFor(prefs, server, uid: null).syncNow();
      });
      expect(noSession.kind, SyncOutcomeKind.needsAuth);
      expect(server.pullCalls, 0);

      final FakeSyncServer forbidden = FakeSyncServer()
        ..forcedPullError = PushStatus.forbidden;
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      }, forbidden);
      expect(run.outcome.kind, SyncOutcomeKind.forbidden);
      expect(forbidden.pullCalls, 1);
      expect(forbidden.insertCalls + forbidden.updateCalls, 0);
    });

    test('T12: انقطاع بين الرفع والتحقق — لا نجاح زائف، والدورة التالية تكمل',
        () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 2,
      };
      a = (await syncState(a, server)).state;

      final Object? hashBefore = a[SyncStore.pushedHashKey];
      expect(hashBefore, isNotNull, reason: 'رفع سابق ناجح');

      // السحب الأول ينجح، والثاني (قراءة التحقق) يفشل.
      server.failPullAtCall = server.pullCalls + 2;
      final SyncRun interrupted = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 7);
      });

      expect(interrupted.outcome.kind, SyncOutcomeKind.offline);
      expect(interrupted.state[SyncStore.pushedHashKey], equals(hashBefore),
          reason: 'لا تتقدّم بصمة الرفع بلا تأكيد');
      expect(server.doc().counter(SyncKeys.tasbihLifetime).total, 7,
          reason: 'الكتابة نجحت فعلًا، والنقص محلي فقط');

      final SyncRun resumed = await syncState(interrupted.state, server);
      expect(resumed.outcome.ok, isTrue);
      expect(server.doc().counter(SyncKeys.tasbihLifetime).total, 7,
          reason: 'لا تكرار بعد الإكمال');
    });
  });
}
