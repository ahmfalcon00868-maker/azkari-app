/// S3 — إدارة الهوية والجلسة.
///
/// القاعدة الحاكمة: **لا هوية جديدة إلا عند الحاجة الحقيقية**، وأي فشل غير حاسم
/// (شبكة/تخزين/تسجيل محدود) يترك التطبيق يعمل محليًا كما هو بلا أي تغيير في
/// بيانات المستخدم.
///
/// هذا الملف **لا يعرف Supabase** ولا الشبكة: يتعامل مع [AuthPort] المجرّد،
/// والتنفيذ الحقيقي في `supabase_auth_port.dart`، والاختبار يستخدم بديلًا وهميًا.
library;

/// حالة نتيجة ضمان الهوية.
enum AuthIdentityStatus {
  /// جلسة محفوظة صالحة استُعيدت.
  restored,

  /// جلسة محفوظة منتهية وجُدّدت بنجاح.
  refreshed,

  /// أُنشئت هوية مجهولة جديدة (مرة واحدة كحد أقصى لكل تشغيل).
  created,

  /// لا هوية الآن: التطبيق يعمل محليًا فقط.
  localOnly,
}

/// سبب الفشل — يحدّد هل يُسمح بمحاولة تسجيل جديد أم لا.
enum AuthFailureKind {
  /// شبكة/مهلة/5xx ⇒ تُعاد المحاولة في تشغيل لاحق، **بلا** هوية جديدة.
  network,

  /// 429 من خادم المصادقة ⇒ لا إعادة محاولة في نفس التشغيل.
  rateLimited,

  /// رفض صريح من الخادم (400/401/403) ⇒ التجديد مرفوض نهائيًا.
  rejected,

  /// التخزين الآمن غير متاح ⇒ **لا تسجيل إطلاقًا** (منع تدفّق الهويات).
  storage,

  /// أي شيء آخر غير مُصنَّف ⇒ لا هوية جديدة.
  unknown,
}

/// خطأ مصادقة مصنَّف (لا يُستخدم لتمرير رسائل الخادم الخام إلى الواجهة).
class AuthFailure implements Exception {
  const AuthFailure(this.kind, this.message);

  final AuthFailureKind kind;
  final String message;

  /// هل يجوز أن نُنشئ هوية جديدة بعد هذا الفشل؟
  bool get allowsNewIdentity => kind == AuthFailureKind.rejected;

  @override
  String toString() => 'AuthFailure($kind): $message';
}

/// لقطة عن الجلسة الحالية.
class AuthSnapshot {
  const AuthSnapshot({required this.userId, this.expiresAt});

  /// هامش أمان: نُجدّد قبل الانتهاء بقليل.
  static const Duration expiryMargin = Duration(seconds: 60);

  final String userId;

  /// انتهاء صلاحية access token (UTC)، أو `null` إن تعذّر قراءتها.
  final DateTime? expiresAt;

  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !expiresAt!.isAfter(now.add(expiryMargin));
}

/// منفذ المصادقة: كل ما تحتاجه الإدارة من العالم الخارجي.
abstract class AuthPort {
  /// هل عميل المصادقة متاح ومهيّأ؟
  Future<bool> available();

  /// هل التخزين الآمن للجلسة يعمل فعلًا (كتابة/قراءة/حذف)؟
  /// إن لم يكن، لا نُسجّل الدخول أصلًا حتى لا نولّد هوية لكل تشغيل.
  Future<bool> canPersistSession();

  /// الجلسة المحفوظة (تُقرأ من التخزين الآمن عند الإقلاع) أو `null`.
  Future<AuthSnapshot?> readSession();

  /// تجديد الجلسة الحالية. يرمي [AuthFailure].
  Future<AuthSnapshot> refresh();

  /// تسجيل مجهول جديد. يرمي [AuthFailure].
  Future<AuthSnapshot> signInAnonymously();
}

/// نتيجة [AuthSessionManager.ensureIdentity] — بلا أي بيانات حساسة.
class AuthIdentityResult {
  const AuthIdentityResult({
    required this.status,
    this.userId,
    this.failure,
    this.detail,
  });

  final AuthIdentityStatus status;
  final String? userId;
  final AuthFailureKind? failure;

  /// وصف قصير للتشخيص (لا يحتوي توكنات).
  final String? detail;

  bool get hasIdentity => userId != null;

  @override
  String toString() {
    final suffix = detail == null ? '' : ' ($detail)';
    return 'AuthIdentityResult(${status.name}$suffix)';
  }
}

/// يضمن هوية واحدة مستقرة للتطبيق:
///
/// 1. جلسة محفوظة صالحة ⇒ تُستعاد بلا شبكة.
/// 2. جلسة منتهية ⇒ تجديد **واحد**؛ وفشل غير حاسم ⇒ `localOnly`.
/// 3. لا جلسة ⇒ تسجيل مجهول **واحد** فقط.
/// 4. أي فشل ⇒ `localOnly` (التطبيق محلي كامل، والبيانات لم تُمسّ).
///
/// كل ذلك بلا أكثر من هوية واحدة لكل تشغيل، وبـ`single-flight` للمكالمات
/// المتزامنة، والنتيجة مُذكَّرة بعد أول تشغيل.
class AuthSessionManager {
  AuthSessionManager({required this.port, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AuthPort port;
  final DateTime Function() _now;

  AuthIdentityResult? _result;
  Future<AuthIdentityResult>? _inFlight;
  bool _signInAttempted = false;

  /// نتيجة آخر تشغيل (null قبل أول محاولة).
  AuthIdentityResult? get lastResult => _result;

  /// معرّف المستخدم الحالي إن وُجدت هوية.
  String? get userId => _result?.userId;

  /// يضمن الهوية مرة واحدة. آمن للتكرار ويُعيد نفس النتيجة.
  Future<AuthIdentityResult> ensureIdentity() {
    final AuthIdentityResult? cached = _result;
    if (cached != null) return Future<AuthIdentityResult>.value(cached);

    final Future<AuthIdentityResult>? running = _inFlight;
    if (running != null) return running;

    final Future<AuthIdentityResult> task = _guard();
    _inFlight = task;
    return task;
  }

  Future<AuthIdentityResult> _guard() async {
    AuthIdentityResult result;
    try {
      result = await _run();
    } catch (error) {
      // لا يُسمح لأي استثناء غير متوقع بالوصول إلى مسار الإقلاع.
      result = AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        failure: AuthFailureKind.unknown,
        detail: '$error',
      );
    }
    _result = result;
    _inFlight = null;
    return result;
  }

  Future<AuthIdentityResult> _run() async {
    if (!await _safe(port.available, fallback: false)) {
      return const AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        detail: 'clientNotReady',
      );
    }

    // تخزين آمن معطّل ⇒ لا تسجيل إطلاقًا (وإلا صار لكل تشغيل هوية جديدة).
    if (!await _safe(port.canPersistSession, fallback: false)) {
      return const AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        failure: AuthFailureKind.storage,
        detail: 'secureStorageUnavailable',
      );
    }

    final AuthSnapshot? stored = await _safe(port.readSession, fallback: null);
    if (stored != null) {
      if (!stored.isExpiredAt(_now())) {
        return AuthIdentityResult(
          status: AuthIdentityStatus.restored,
          userId: stored.userId,
        );
      }
      return _refreshStored(stored);
    }

    return _signInOnce();
  }

  /// تجديد جلسة محفوظة. لا يُنشئ هوية إلا إذا رفض الخادم التجديد صراحةً.
  Future<AuthIdentityResult> _refreshStored(AuthSnapshot stored) async {
    try {
      final AuthSnapshot refreshed = await port.refresh();
      if (refreshed.userId.isEmpty || refreshed.userId != stored.userId) {
        // هوية مختلفة عن المحفوظة: لا نتبنّاها صامتة ولا نُنشئ غيرها.
        return const AuthIdentityResult(
          status: AuthIdentityStatus.localOnly,
          failure: AuthFailureKind.unknown,
          detail: 'identityMismatch',
        );
      }
      return AuthIdentityResult(
        status: AuthIdentityStatus.refreshed,
        userId: refreshed.userId,
      );
    } on AuthFailure catch (failure) {
      if (!failure.allowsNewIdentity) {
        // شبكة/429/غير معروف: نبقي الجلسة ونعيد المحاولة في تشغيل لاحق.
        return AuthIdentityResult(
          status: AuthIdentityStatus.localOnly,
          failure: failure.kind,
          detail: failure.message,
        );
      }
      // رفض صريح للتجديد ⇒ تسجيل مجهول جديد واحد (البيانات المحلية كما هي).
      return _signInOnce();
    } catch (error) {
      return AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        failure: AuthFailureKind.unknown,
        detail: '$error',
      );
    }
  }

  Future<AuthIdentityResult> _signInOnce() async {
    if (_signInAttempted) {
      return const AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        detail: 'signInAlreadyAttempted',
      );
    }
    _signInAttempted = true;
    try {
      final AuthSnapshot created = await port.signInAnonymously();
      if (created.userId.isEmpty) {
        return const AuthIdentityResult(
          status: AuthIdentityStatus.localOnly,
          failure: AuthFailureKind.unknown,
          detail: 'emptyIdentity',
        );
      }
      return AuthIdentityResult(
        status: AuthIdentityStatus.created,
        userId: created.userId,
      );
    } on AuthFailure catch (failure) {
      return AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        failure: failure.kind,
        detail: failure.message,
      );
    } catch (error) {
      return AuthIdentityResult(
        status: AuthIdentityStatus.localOnly,
        failure: AuthFailureKind.unknown,
        detail: '$error',
      );
    }
  }

  Future<T> _safe<T>(Future<T> Function() action, {required T fallback}) async {
    try {
      return await action();
    } catch (_) {
      return fallback;
    }
  }
}
