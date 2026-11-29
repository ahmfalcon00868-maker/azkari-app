import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azkari/services/auth/auth_session_manager.dart';

/// بديل وهمي كامل: لا شبكة، لا منصة، وتتبّع كل نداء.
class FakeAuthPort implements AuthPort {
  FakeAuthPort({
    this.snapshot,
    this.isAvailable = true,
    this.storageHealthy = true,
    this.refreshHandler,
    this.signInHandler,
  });

  AuthSnapshot? snapshot;
  bool isAvailable;
  bool storageHealthy;
  Future<AuthSnapshot> Function()? refreshHandler;
  Future<AuthSnapshot> Function()? signInHandler;

  int availableCalls = 0;
  int probeCalls = 0;
  int readCalls = 0;
  int refreshCalls = 0;
  int signInCalls = 0;

  @override
  Future<bool> available() async {
    availableCalls++;
    return isAvailable;
  }

  @override
  Future<bool> canPersistSession() async {
    probeCalls++;
    return storageHealthy;
  }

  @override
  Future<AuthSnapshot?> readSession() async {
    readCalls++;
    return snapshot;
  }

  @override
  Future<AuthSnapshot> refresh() async {
    refreshCalls++;
    final handler = refreshHandler;
    if (handler == null) {
      throw const AuthFailure(AuthFailureKind.network, 'no-network-in-fake');
    }
    return handler();
  }

  @override
  Future<AuthSnapshot> signInAnonymously() async {
    signInCalls++;
    final handler = signInHandler;
    if (handler == null) {
      throw const AuthFailure(AuthFailureKind.network, 'no-network-in-fake');
    }
    return handler();
  }
}

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1, 12);

  AuthSnapshot valid(String id) =>
      AuthSnapshot(userId: id, expiresAt: now.add(const Duration(hours: 1)));

  AuthSnapshot expired(String id) =>
      AuthSnapshot(userId: id, expiresAt: now.subtract(const Duration(hours: 1)));

  AuthSessionManager managerFor(FakeAuthPort port) =>
      AuthSessionManager(port: port, now: () => now);

  group('إنشاء الهوية', () {
    test('لا جلسة ⇒ تسجيل مجهول واحد فقط', () async {
      final port = FakeAuthPort(signInHandler: () async => valid('user-1'));
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.created);
      expect(result.userId, 'user-1');
      expect(result.hasIdentity, isTrue);
      expect(port.signInCalls, 1);
      expect(port.refreshCalls, 0);
    });

    test('تكرار ensureIdentity لا يُنشئ هوية ثانية', () async {
      final port = FakeAuthPort(signInHandler: () async => valid('user-1'));
      final manager = managerFor(port);

      final first = await manager.ensureIdentity();
      final second = await manager.ensureIdentity();
      final third = await manager.ensureIdentity();

      expect(first.userId, 'user-1');
      expect(second.userId, 'user-1');
      expect(third.userId, 'user-1');
      expect(port.signInCalls, 1, reason: 'محاولة واحدة لكل تشغيل');
      expect(port.readCalls, 1, reason: 'النتيجة مُذكَّرة');
    });

    test('استدعاءات متزامنة ⇒ single-flight', () async {
      final Completer<AuthSnapshot> gate = Completer<AuthSnapshot>();
      final port = FakeAuthPort(signInHandler: () => gate.future);
      final manager = managerFor(port);

      final Future<AuthIdentityResult> a = manager.ensureIdentity();
      final Future<AuthIdentityResult> b = manager.ensureIdentity();
      final Future<AuthIdentityResult> c = manager.ensureIdentity();
      gate.complete(valid('user-9'));

      final results = await Future.wait(<Future<AuthIdentityResult>>[a, b, c]);

      expect(results.map((r) => r.userId).toSet(), <String>{'user-9'});
      expect(port.signInCalls, 1);
    });
  });

  group('استعادة الجلسة وتجديدها', () {
    test('جلسة محفوظة صالحة ⇒ استعادة بلا تسجيل ولا تجديد', () async {
      final port = FakeAuthPort(snapshot: valid('user-1'));
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.restored);
      expect(result.userId, 'user-1');
      expect(port.signInCalls, 0);
      expect(port.refreshCalls, 0);
    });

    test('جلسة منتهية ⇒ تجديد واحد ونفس الهوية', () async {
      final port = FakeAuthPort(
        snapshot: expired('user-1'),
        refreshHandler: () async => valid('user-1'),
      );
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.refreshed);
      expect(result.userId, 'user-1', reason: 'نفس الهوية لا هوية جديدة');
      expect(port.refreshCalls, 1);
      expect(port.signInCalls, 0);
    });

    test('فشل التجديد بالشبكة ⇒ محلي فقط، بلا هوية جديدة', () async {
      final port = FakeAuthPort(
        snapshot: expired('user-1'),
        refreshHandler: () async =>
            throw const AuthFailure(AuthFailureKind.network, 'offline'),
      );
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.localOnly);
      expect(result.failure, AuthFailureKind.network);
      expect(result.hasIdentity, isFalse);
      expect(port.signInCalls, 0, reason: 'الشبكة لا تُنشئ هوية');
      expect(port.refreshCalls, 1);
    });

    test('رفض صريح للتجديد ⇒ تسجيل مجهول واحد فقط', () async {
      final port = FakeAuthPort(
        snapshot: expired('user-1'),
        refreshHandler: () async =>
            throw const AuthFailure(AuthFailureKind.rejected, 'http400'),
        signInHandler: () async => valid('user-2'),
      );
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.created);
      expect(result.userId, 'user-2');
      expect(port.refreshCalls, 1);
      expect(port.signInCalls, 1);
    });

    test('تجديد يعيد هوية مختلفة ⇒ لا تُتبنّى ولا تُنشأ هوية', () async {
      final port = FakeAuthPort(
        snapshot: expired('user-1'),
        refreshHandler: () async => valid('user-other'),
        signInHandler: () async => valid('user-new'),
      );
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.localOnly);
      expect(result.detail, 'identityMismatch');
      expect(port.signInCalls, 0);
    });

    test('الجلسة المحفوظة تبقى بعد فشل تجديد، وتُستعاد عند عودة الشبكة', () async {
      final port = FakeAuthPort(
        snapshot: expired('user-1'),
        refreshHandler: () async =>
            throw const AuthFailure(AuthFailureKind.network, 'offline'),
      );

      final firstLaunch = await managerFor(port).ensureIdentity();
      expect(firstLaunch.status, AuthIdentityStatus.localOnly);
      expect(port.snapshot, isNotNull, reason: 'الجلسة لم تُمحَ');

      port.refreshHandler = () async => valid('user-1');
      final secondLaunch = await managerFor(port).ensureIdentity();

      expect(secondLaunch.status, AuthIdentityStatus.refreshed);
      expect(secondLaunch.userId, 'user-1');
      expect(port.signInCalls, 0);
    });

    test('الهوية تبقى نفسها عبر ثلاث عمليات تشغيل', () async {
      final port = FakeAuthPort(snapshot: valid('user-1'));
      final Set<String> seen = <String>{};

      for (int launch = 0; launch < 3; launch++) {
        final result = await managerFor(port).ensureIdentity();
        expect(result.hasIdentity, isTrue);
        seen.add(result.userId!);
      }

      expect(seen, <String>{'user-1'});
      expect(port.signInCalls, 0);
    });
  });

  group('حالات تمنع الهوية الجديدة', () {
    test('التخزين الآمن معطّل ⇒ لا تسجيل إطلاقًا', () async {
      final port = FakeAuthPort(storageHealthy: false);
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.localOnly);
      expect(result.failure, AuthFailureKind.storage);
      expect(port.signInCalls, 0, reason: 'منع تدفّق الهويات');
      expect(port.readCalls, 0);
    });

    test('عميل المصادقة غير جاهز ⇒ لا تسجيل ولا قراءة', () async {
      final port = FakeAuthPort(isAvailable: false);
      final manager = managerFor(port);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.localOnly);
      expect(result.detail, 'clientNotReady');
      expect(port.probeCalls, 0);
      expect(port.readCalls, 0);
      expect(port.signInCalls, 0);
    });

    test('429 عند التسجيل ⇒ محلي فقط، ولا إعادة محاولة', () async {
      final port = FakeAuthPort(
        signInHandler: () async =>
            throw const AuthFailure(AuthFailureKind.rateLimited, 'http429'),
      );
      final manager = managerFor(port);

      final first = await manager.ensureIdentity();
      final second = await manager.ensureIdentity();

      expect(first.failure, AuthFailureKind.rateLimited);
      expect(second.status, AuthIdentityStatus.localOnly);
      expect(port.signInCalls, 1, reason: 'لا تكرار في نفس التشغيل');
    });

    test('استثناء غير مصنَّف من المنفذ لا يُسقط الإقلاع', () async {
      final port = _ExplodingPort();
      final manager = AuthSessionManager(port: port, now: () => now);

      final result = await manager.ensureIdentity();

      expect(result.status, AuthIdentityStatus.localOnly);
      expect(result.failure, AuthFailureKind.unknown);
    });
  });

  group('لا يمسّ بيانات المستخدم', () {
    test('لا يُكتب أي مفتاح في SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final port = FakeAuthPort(signInHandler: () async => valid('user-1'));
      await managerFor(port).ensureIdentity();

      expect(prefs.getKeys(), isEmpty,
          reason: 'المصادقة لا تكتب أي تفضيل أو بيانات');
    });
  });
}

/// منفذ يرمي استثناءات خام (خطأ برمجي أو سلوك غير متوقع من الحزمة).
class _ExplodingPort implements AuthPort {
  @override
  Future<bool> available() async => true;

  @override
  Future<bool> canPersistSession() async => true;

  @override
  Future<AuthSnapshot?> readSession() async => throw StateError('boom-read');

  @override
  Future<AuthSnapshot> refresh() async => throw StateError('boom-refresh');

  @override
  Future<AuthSnapshot> signInAnonymously() async =>
      throw StateError('boom-signin');
}
