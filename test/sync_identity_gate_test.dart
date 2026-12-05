import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/auth/auth_session_manager.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_identity.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_triggers.dart';

import 'sync_fakes.dart';

/// T26–T28: بوابة الهوية + حاجز التعطيل.
void main() {
  AuthIdentityResult resultOf(AuthIdentityStatus status, String? uid) =>
      AuthIdentityResult(status: status, userId: uid);

  SyncIdentityGate gateOf({
    required AuthIdentityResult auth,
    String? token,
    String? currentUser,
  }) =>
      SyncIdentityGate(
        ensureIdentity: () async => auth,
        sessionToken: () => token,
        currentUserId: () => currentUser,
      );

  group('بوابة الهوية (الشروط الخمسة)', () {
    test('T26: لا هوية / هوية ناقصة / توكن ناقص / عدم تطابق ⇒ null', () async {
      // (1) localOnly
      expect(
        await gateOf(auth: resultOf(AuthIdentityStatus.localOnly, null))
            .resolveUid(),
        isNull,
      );
      // (2) userId غائب
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, null), token: 't')
            .resolveUid(),
        isNull,
      );
      // (2ب) userId فارغ
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, ''),
                token: 't',
                currentUser: '')
            .resolveUid(),
        isNull,
      );
      // (3) توكن غائب أو فارغ
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, 'uid-1'),
                token: null,
                currentUser: 'uid-1')
            .resolveUid(),
        isNull,
      );
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, 'uid-1'),
                token: '',
                currentUser: 'uid-1')
            .resolveUid(),
        isNull,
      );
      // (4) لا currentUser
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, 'uid-1'),
                token: 't',
                currentUser: null)
            .resolveUid(),
        isNull,
      );
      // (5) عدم تطابق الهوية
      expect(
        await gateOf(
                auth: resultOf(AuthIdentityStatus.restored, 'uid-1'),
                token: 't',
                currentUser: 'uid-2')
            .resolveUid(),
        isNull,
      );
    });

    test('T26ب: الشروط الخمسة مكتملة ⇒ currentUser.id حصرًا', () async {
      for (final AuthIdentityStatus status in <AuthIdentityStatus>[
        AuthIdentityStatus.restored,
        AuthIdentityStatus.refreshed,
        AuthIdentityStatus.created,
      ]) {
        expect(
          await gateOf(
                  auth: resultOf(status, 'uid-1'),
                  token: 'token-abc',
                  currentUser: 'uid-1')
              .resolveUid(),
          'uid-1',
        );
      }
    });

    test('T26ج: استثناء في ensureIdentity ⇒ المحرك needsAuth بلا شبكة', () async {
      final FakeSyncServer server = FakeSyncServer();
      late SyncOutcome outcome;
      await withDevice(<String, Object?>{SyncKeys.deviceKey: 'dev-aaaa'}, (p) async {
        outcome = await SyncEngine(
          prefs: p,
          remote: server,
          resolveUid: () async => throw StateError('auth boom'),
          enabled: () => true,
        ).syncNow();
      });
      expect(outcome.kind, SyncOutcomeKind.needsAuth);
      expect(server.pullCalls, 0);
    });
  });

  group('حاجز التعطيل', () {
    test('T27: SyncFlags.enabled=false يمنع حتى الاستدعاء المباشر للمحرك',
        () async {
      expect(SyncFlags.enabled, isFalse, reason: 'الحاجز مغلق قبل بوابة التفعيل');

      final FakeSyncServer server = FakeSyncServer();
      bool resolveCalled = false;
      late SyncOutcome outcome;

      await withDevice(
        <String, Object?>{
          SyncKeys.deviceKey: 'dev-aaaa',
          SyncKeys.tasbihLifetime: 5,
        },
        (p) async {
          outcome = await SyncEngine(
            prefs: p,
            remote: server,
            resolveUid: () async {
              resolveCalled = true;
              return kTestUid;
            },
          ).syncNow(); // بلا تمرير enabled ⇒ يستخدم المفتاح العام
        },
      );

      expect(outcome.kind, SyncOutcomeKind.needsAuth);
      expect(outcome.detail, 'disabled');
      expect(resolveCalled, isFalse, reason: 'لا تُلمس الهوية');
      expect(server.pullCalls, 0, reason: 'لا سحب');
      expect(server.insertCalls + server.updateCalls, 0, reason: 'لا دفع');
    });

    test('T27ب: المُشغِّل اليدوي معطّل أيضًا في هذه النسخة', () async {
      final SyncOutcome outcome = await SyncTriggers.instance.syncNow(manual: true);
      expect(outcome.kind, SyncOutcomeKind.needsAuth);
      expect(outcome.detail, 'disabled');
    });

    test('T28: عند التمكين الصريح تعمل الدورة (ضبط للاختبار فقط)', () async {
      final FakeSyncServer server = FakeSyncServer();
      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 7,
      }, server);
      expect(run.outcome.kind, SyncOutcomeKind.pushed);
      expect(server.doc().counter(SyncKeys.tasbihLifetime).total, 7);
    });
  });
}
