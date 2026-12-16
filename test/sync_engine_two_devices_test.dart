import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/sync/sync_doc.dart';
import 'package:azkari/services/sync/sync_engine.dart';
import 'package:azkari/services/sync/sync_keys.dart';
import 'package:azkari/services/sync/sync_model.dart';
import 'package:azkari/services/sync/sync_remote.dart';

import 'sync_fakes.dart';

/// T1–T6 (جهازان) و R1–R5 (اختبارات حارسة).
void main() {
  DeviceState twoDevices() => <String, Object?>{
        'a': <String, Object?>{
          SyncKeys.deviceKey: 'dev-aaaa',
          SyncKeys.tasbihLifetime: 5,
        },
        'b': <String, Object?>{
          SyncKeys.deviceKey: 'dev-bbbb',
          SyncKeys.tasbihLifetime: 5,
        },
      };

  group('جهازان على النسخة نفسها', () {
    test('T1: A ثم B — تعارض حقيقي يُدمج بلا فقد', () async {
      final FakeSyncServer server = FakeSyncServer();
      final Map<String, Object?> d = twoDevices();
      DeviceState a = d['a']! as DeviceState;
      DeviceState b = d['b']! as DeviceState;

      a = (await syncState(a, server)).state; // إدراج (rev 1)
      b = (await syncState(b, server)).state; // rev 2: A=5, B=5

      // A يزيد إلى 20 ويرفع (rev 3).
      a = (await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 20);
      }))
          .state;

      // B يزيد إلى 20، ويسبقه A بزيادة 5 قبل كتابته ⇒ تعارض.
      server.injectBeforeUpdate = () {
        final SyncDoc other = server.doc(device: 'dev-aaaa');
        other.counters[SyncKeys.tasbihLifetime] =
            other.counter(SyncKeys.tasbihLifetime).bump('dev-aaaa', 5);
        return other.toJson();
      };
      final SyncRun bRun = await syncState(b, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 20);
      });

      final SyncDoc row = server.doc();
      expect(bRun.outcome.kind, SyncOutcomeKind.pushed);
      expect(bRun.outcome.rounds, 2, reason: 'تعارض ثم نجاح');
      expect(server.conflicts, 1);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 25);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 15);
      expect(row.counter(SyncKeys.tasbihLifetime).total, 40);
    });

    test('T2: B ثم A (ترتيب معاكس) — لا فقد أيضًا', () async {
      final FakeSyncServer server = FakeSyncServer();
      final Map<String, Object?> d = twoDevices();
      DeviceState a = d['a']! as DeviceState;
      DeviceState b = d['b']! as DeviceState;

      a = (await syncState(a, server)).state;
      b = (await syncState(b, server)).state;

      b = (await syncState(b, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 20);
      }))
          .state;

      server.injectBeforeUpdate = () {
        final SyncDoc other = server.doc(device: 'dev-bbbb');
        other.counters[SyncKeys.tasbihLifetime] =
            other.counter(SyncKeys.tasbihLifetime).bump('dev-bbbb', 5);
        return other.toJson();
      };
      final SyncRun aRun = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 20);
      });

      final SyncDoc row = server.doc();
      expect(aRun.outcome.kind, SyncOutcomeKind.pushed);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 20);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 20);
      expect(row.counter(SyncKeys.tasbihLifetime).total, 40);
    });

    test('T3: جهاز ثالث ينضم — ثلاث مساهمات مستقلة', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 4,
      };
      DeviceState b = <String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 6,
      };
      DeviceState c = <String, Object?>{
        SyncKeys.deviceKey: 'dev-cccc',
        SyncKeys.tasbihLifetime: 3,
      };

      a = (await syncState(a, server)).state;
      b = (await syncState(b, server)).state;
      final SyncRun cRun = await syncState(c, server);

      final SyncDoc row = server.doc();
      expect(cRun.outcome.ok, isTrue);
      expect(row.counter(SyncKeys.tasbihLifetime).devices.length, 3);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 4);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 6);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-cccc']!.n, 3);
      expect(row.counter(SyncKeys.tasbihLifetime).total, 13);
      expect(cRun.state[SyncKeys.tasbihLifetime], 13);
    });

    test('T4: رفع مبني على نسخة قديمة يُرفض ثم يُدمج', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      };
      a = (await syncState(a, server)).state;
      final int revBefore = server.rev;

      server.injectBeforeUpdate = () {
        final SyncDoc other = server.doc();
        other.counters[SyncKeys.tasbihLifetime] =
            other.counter(SyncKeys.tasbihLifetime).bump('dev-zzzz', 100);
        return other.toJson();
      };
      final SyncRun run = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 2);
      });

      expect(server.conflicts, 1);
      expect(run.outcome.kind, SyncOutcomeKind.pushed);
      expect(run.outcome.rounds, 2);
      expect(server.rev, revBefore + 2, reason: 'كتابة الكاتب الآخر ثم كتابتنا');
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-zzzz']!.n, 100,
          reason: 'مساهمة الكاتب الآخر لم تُمحَ');
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 2);
    });

    test('T5: قراءة التحقق تكشف استبدالًا بعد الرفع', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 5,
      };
      a = (await syncState(a, server)).state;

      server.afterWrite = (FakeSyncServer s) {
        // كاتب قديم استبدل الصف بمحتوى **لا يحتوي** مساهمتنا الأخيرة.
        final SyncDoc stale = SyncDoc(device: 'dev-bbbb');
        stale.counters[SyncKeys.tasbihLifetime] = DeviceCounter(
          <String, CounterEntry>{
            'dev-aaaa': const CounterEntry(n: 5, seq: 5),
            'dev-bbbb': const CounterEntry(n: 1, seq: 1),
          },
        );
        s.payload = deepCopy(stale.toJson());
        s.rev = s.rev + 1; // نسخة جديدة برقم جديد لكن محتواها أقدم
      };

      final SyncRun run = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 9);
      });

      expect(run.outcome.kind, SyncOutcomeKind.pushed);
      expect(run.outcome.rounds, 2, reason: 'التحقق رفض الجولة الأولى');
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 9);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 1);
    });

    test('T6: تقارب عاطل — لا كتابات ولا تكرار بعد الاستقرار', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 5,
      };
      DeviceState b = <String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 8,
      };
      for (int i = 0; i < 5; i++) {
        a = (await syncState(a, server)).state;
        b = (await syncState(b, server)).state;
      }
      final int writes = server.insertCalls + server.updateCalls;
      final int rev = server.rev;
      for (int i = 0; i < 5; i++) {
        a = (await syncState(a, server)).state;
        b = (await syncState(b, server)).state;
      }
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).total, 13);
      expect(row.counter(SyncKeys.tasbihLifetime).devices.length, 2);
      expect(server.insertCalls + server.updateCalls, writes,
          reason: 'لا كتابات جديدة بعد الاستقرار');
      expect(server.rev, rev);
    });
  });

  group('اختبارات حارسة (R1–R5)', () {
    test('R1: لا تكرار لمساهمات العدادات', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 3,
        SyncKeys.totalAzkarCompleted: 2,
      };
      for (int i = 0; i < 4; i++) {
        a = (await syncState(a, server)).state;
      }
      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).total, 3);
      expect(row.counter(SyncKeys.totalAzkarCompleted).total, 2);
      expect(row.counter(SyncKeys.tasbihLifetime).devices.length, 1);
    });

    test('R2: رفع جهاز لا يحذف مساهمة جهاز آخر', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 10,
      };
      DeviceState b = <String, Object?>{
        SyncKeys.deviceKey: 'dev-bbbb',
        SyncKeys.tasbihLifetime: 14,
      };
      a = (await syncState(a, server)).state;
      b = (await syncState(b, server)).state;

      final SyncDoc row = server.doc();
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-aaaa']!.n, 10);
      expect(row.counter(SyncKeys.tasbihLifetime).devices['dev-bbbb']!.n, 14);
      expect(row.counter(SyncKeys.tasbihLifetime).total, 24);
    });

    test('R3: تعارض دائم لا يُعلن نجاحًا', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      };
      a = (await syncState(a, server)).state;
      final Object? hashBefore = a[SyncStore.pushedHashKey];
      expect(hashBefore, isNotNull);

      server.failPushTimes = 99;
      server.failPushStatus = PushStatus.conflict;
      final SyncRun run = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 2);
      });

      expect(run.outcome.kind, SyncOutcomeKind.conflict);
      expect(run.outcome.ok, isFalse);
      expect(run.state[SyncStore.pushedHashKey], equals(hashBefore),
          reason: 'لا تتقدّم بصمة الرفع بلا تأكيد');
    });

    test('R4: «معلّق» لا يُمسح قبل مطابقة المرفوع', () async {
      final FakeSyncServer server = FakeSyncServer();
      DeviceState a = <String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 1,
      };
      a = (await syncState(a, server)).state;
      final Object? hashBefore = a[SyncStore.pushedHashKey];
      expect(hashBefore, isNotNull);

      server.dropContributionOnWrite = true;
      final SyncRun run = await syncState(a, server, prepare: (p) async {
        await p.setInt(SyncKeys.tasbihLifetime, 8);
      });

      expect(run.outcome.ok, isFalse);
      expect(run.outcome.rounds, 3);
      expect(run.state[SyncStore.pushedHashKey], equals(hashBefore));
      expect(run.state[SyncKeys.tasbihLifetime], 8,
          reason: 'البيانات المحلية سليمة');
    });

    test('R5: مفاتيح PRO/الدفع/الهوية لا تُستورد ولا تُصدَّر', () async {
      final FakeSyncServer server = FakeSyncServer();
      final SyncDoc hostile = SyncDoc(device: 'dev-aaaa');
      hostile.values['is_azkari_pro'] = const SyncValue(v: true, t: 1, d: 'x');
      hostile.values['pro_support_total_egp'] =
          const SyncValue(v: 199, t: 1, d: 'x');
      hostile.values['azkari_last_payment_ref'] =
          const SyncValue(v: 'REF', t: 1, d: 'x');
      hostile.values['fbUserId'] = const SyncValue(v: '1234', t: 1, d: 'x');
      hostile.values['azkari_supabase_session'] =
          const SyncValue(v: '{"access_token":"x"}', t: 1, d: 'x');
      hostile.values['tasbihPhrase'] =
          const SyncValue(v: 'سبحان الله', t: 1, d: 'x');
      server.seedDoc(hostile);

      final SyncRun run = await syncState(<String, Object?>{
        SyncKeys.deviceKey: 'dev-aaaa',
        SyncKeys.tasbihLifetime: 4,
      }, server);

      expect(run.outcome.ok, isTrue);
      final String pushed = jsonEncode(server.payload);
      for (final String key in <String>[
        'is_azkari_pro',
        'pro_support_total_egp',
        'azkari_last_payment_ref',
        'fbUserId',
        'azkari_supabase_session',
      ]) {
        expect(pushed.contains(key), isFalse, reason: 'تسرّب $key للرفع');
        expect(run.state.containsKey(key), isFalse, reason: 'تسرّب $key محليًا');
      }
      expect(run.state['tasbihPhrase'], 'سبحان الله');
    });
  });
}
