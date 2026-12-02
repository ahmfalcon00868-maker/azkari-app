import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_session_manager.dart';
import 'secure_session_store.dart';

/// التنفيذ الحقيقي لـ[AuthPort] فوق `supabase_flutter`.
///
/// كل تعامل مع Supabase يبقى هنا: الإدارة ([AuthSessionManager]) لا تعرف
/// الشبكة ولا أنواع الحزم، ولذلك تُختبر بالكامل ببديل وهمي.
///
/// **S3:** لا قراءة ولا كتابة لأي بيانات مستخدم؛ الجلسة وحدها (في التخزين الآمن
/// الذي وفّرناه في S1).
class SupabaseAuthPort implements AuthPort {
  SupabaseAuthPort({
    SecureSessionStore? store,
    this.restorePollAttempts = 20,
    this.restorePollInterval = const Duration(milliseconds: 100),
  }) : _store = store ?? SecureSessionStore.shared;

  /// المدير المستخدم في التطبيق (منفذ حقيقي).
  static final AuthSessionManager manager =
      AuthSessionManager(port: SupabaseAuthPort());

  final SecureSessionStore _store;

  /// العميل قد يستعيد الجلسة من التخزين بعد اكتمال التهيئة بقليل؛ نمنحه
  /// مهلة قصيرة (2 ثانية كحد أقصى) قبل الحكم بعدم وجود جلسة.
  final int restorePollAttempts;
  final Duration restorePollInterval;

  @override
  Future<bool> available() async {
    try {
      // الوصول إلى العميل يرمي إن لم تُنفَّذ التهيئة بعد.
      final _ = Supabase.instance.client;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> canPersistSession() => _store.probe();

  @override
  Future<AuthSnapshot?> readSession() async {
    final auth = Supabase.instance.client.auth;
    Session? session = auth.currentSession;

    if (session == null && await _hasPersistedSession()) {
      for (int i = 0; i < restorePollAttempts && session == null; i++) {
        await Future<void>.delayed(restorePollInterval);
        session = auth.currentSession;
      }
    }
    if (session == null) return null;
    return _snapshotOf(session);
  }

  @override
  Future<AuthSnapshot> refresh() async {
    AuthResponse response;
    try {
      response = await Supabase.instance.client.auth.refreshSession();
    } catch (error) {
      throw _mapFailure(error);
    }
    final Session? session =
        response.session ?? Supabase.instance.client.auth.currentSession;
    if (session == null) {
      throw const AuthFailure(AuthFailureKind.unknown, 'noSessionAfterRefresh');
    }
    return _snapshotOf(session);
  }

  @override
  Future<AuthSnapshot> signInAnonymously() async {
    AuthResponse response;
    try {
      response = await Supabase.instance.client.auth.signInAnonymously();
    } catch (error) {
      throw _mapFailure(error);
    }
    final Session? session =
        response.session ?? Supabase.instance.client.auth.currentSession;
    if (session == null) {
      throw const AuthFailure(AuthFailureKind.unknown, 'noSessionAfterSignIn');
    }
    return _snapshotOf(session);
  }

  Future<bool> _hasPersistedSession() async {
    try {
      return await _store.hasAccessToken();
    } catch (_) {
      return false;
    }
  }

  AuthSnapshot _snapshotOf(Session session) => AuthSnapshot(
        userId: session.user.id,
        expiresAt: jwtExpiry(session.accessToken),
      );

  /// يحوّل خطأ Supabase إلى تصنيف واضح يحدّد هل يُسمح بهوية جديدة أم لا.
  AuthFailure _mapFailure(Object error) {
    if (error is AuthFailure) return error;
    if (error is TimeoutException) {
      return const AuthFailure(AuthFailureKind.network, 'timeout');
    }
    if (error is SocketException) {
      return const AuthFailure(AuthFailureKind.network, 'socket');
    }
    if (error is AuthException) {
      final String rawCode = '${error.statusCode ?? ''}';
      final int? code = int.tryParse(rawCode);
      if (code == 429) {
        return const AuthFailure(AuthFailureKind.rateLimited, 'http429');
      }
      if (code != null && code >= 500) {
        return const AuthFailure(AuthFailureKind.network, 'http5xx');
      }
      if (code != null && code >= 400) {
        // 400/401/403: رفض صريح من خادم المصادقة.
        return AuthFailure(AuthFailureKind.rejected, 'http$code');
      }
      // بلا رمز حالة = فشل شبكة/غير حاسم.
      return AuthFailure(AuthFailureKind.network, _short(error.message));
    }
    if (kDebugMode) debugPrint('[auth] unmapped error: $error');
    return AuthFailure(AuthFailureKind.unknown, _short('$error'));
  }

  static String _short(String value) =>
      value.length <= 120 ? value : '${value.substring(0, 120)}…';
}

/// تاريخ انتهاء صلاحية توكن JWT (UTC)، أو `null` إن تعذّرت قراءته.
///
/// نقرأ `exp` من الحمولة مباشرة بدل الاعتماد على حقول `Session` التي تتغيّر
/// بين إصدارات الحزم.
DateTime? jwtExpiry(String token) {
  try {
    final List<String> parts = token.split('.');
    if (parts.length < 2) return null;
    final String normalized = base64Url.normalize(parts[1]);
    final Object? payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
    if (payload is Map && payload['exp'] is num) {
      final int seconds = (payload['exp'] as num).toInt();
      if (seconds <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
    }
  } catch (_) {
    // توكن غير متوقع ⇒ لا تاريخ؛ الإدارة تتعامل معه كجلسة لا نعرف صلاحيتها.
  }
  return null;
}
