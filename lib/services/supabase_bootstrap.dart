import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth/auth_session_manager.dart';
import 'auth/secure_session_store.dart';
import 'auth/supabase_auth_port.dart';
import 'cloud_sync_service.dart';
import 'startup_diagnostics.dart';

/// حالة تهيئة عميل Supabase.
///
/// **S1:** التهيئة لا تنشئ جلسة ولا تُزامن شيئًا. غرضها فقط تجهيز العميل
/// (وجلسة سابقة إن وُجدت) بطريقة **لا تحجب الإقلاع ولا تعتمد على الشبكة**.
enum SupabaseBootstrapStatus {
  /// لم تبدأ بعد (الحالة الطبيعية عند أول إطار).
  idle,

  /// قيد التهيئة في الخلفية.
  starting,

  /// جاهز.
  ready,

  /// تجاوزت التهيئة المهلة — تُترك تعمل ولا تمنع التطبيق.
  timedOut,

  /// فشلت لأي سبب آخر (شبكة/تخزين آمن غير متاح/عدم تهيئة) — تُسجَّل فقط.
  failed,
}

/// دالة التهيئة، قابلة للحقن كي تُختبر الحالات دون شبكة ودون قنوات منصة.
typedef SupabaseInitializer = Future<void> Function();

/// يهيّئ `Supabase.initialize` **بعد أول إطار**، وبمهلة، وبلا أي تأثير على
/// إقلاع التطبيق أو على عمله دون إنترنت.
///
/// المبادئ:
/// 1. لا `await` في مسار الإقلاع: يُستدعى من `addPostFrameCallback`.
/// 2. لا إنشاء جلسة (مجهولة أو غيرها) هنا إطلاقًا.
/// 3. أي فشل يُبتلع ويُسجَّل في `StartupDiagnostics` فقط.
/// 4. لا تُنادى التهيئة مرتين (`Supabase.initialize` يرمي عند التكرار).
class SupabaseBootstrap {
  SupabaseBootstrap({
    SupabaseInitializer? initializer,
    this.timeout = const Duration(seconds: 8),
    this.onStatusChanged,
    this.identityStarter,
    this.identityTimeout = const Duration(seconds: 12),
  }) : _initializer = initializer ?? _defaultInitializer;

  /// النسخة المستخدمة في التطبيق — مع ضمان الهوية (S3).
  static final SupabaseBootstrap instance =
      SupabaseBootstrap(identityStarter: _defaultIdentityStarter);

  final SupabaseInitializer _initializer;
  final Duration timeout;

  /// يُنفَّذ **بعد** `ready` وفي الخلفية تمامًا (لا يحجب الإقلاع ولا يغيّر الحالة).
  /// `null` ⇒ لا مصادقة (وهذا ما تستخدمه الاختبارات).
  final Future<void> Function()? identityStarter;
  final Duration identityTimeout;

  /// مراقب اختياري (اختبارات/تشخيص) — لا يُستخدم في الواجهة الآن.
  final void Function(SupabaseBootstrapStatus status)? onStatusChanged;

  SupabaseBootstrapStatus _status = SupabaseBootstrapStatus.idle;
  Future<void>? _inFlight;
  bool _scheduled = false;

  SupabaseBootstrapStatus get status => _status;
  bool get isReady => _status == SupabaseBootstrapStatus.ready;

  /// يبدأ التهيئة مرة واحدة فقط. آمن للتكرار ويُعيد نفس الـFuture.
  ///
  /// لا يرمي أبدًا: أي فشل يصبح حالة + سطر تشخيص.
  Future<void> start() {
    final Future<void>? running = _inFlight;
    if (running != null) return running;

    final Future<void> task = _run();
    _inFlight = task;
    return task;
  }

  /// يجدول التهيئة بعد أول إطار — بلا انتظار ولا تأثير على أول رسم.
  ///
  /// تُستدعى من مسار الإقلاع بدل `start()` كي لا ينتظر أحد.
  void startAfterFirstFrame() {
    if (_scheduled) return;
    _scheduled = true;
    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // مقصود: لا ننتظر ولا نُسند النتيجة إلى أحد.
        unawaited(start());
      });
    } catch (error) {
      // لا يوجد binding (بيئة غير Flutter) — لا شيء لنفعله.
      _status = SupabaseBootstrapStatus.failed;
      onStatusChanged?.call(_status);
      if (kDebugMode) debugPrint('[supabase] schedule failed: $error');
    }
  }

  Future<void> _run() async {
    _set(SupabaseBootstrapStatus.starting);
    try {
      await _initializer().timeout(timeout);
      _set(SupabaseBootstrapStatus.ready);
      _startIdentity();
    } on TimeoutException {
      // التهيئة قد تكتمل لاحقًا في الخلفية؛ نحن لا ننتظرها ولا نفشل التطبيق.
      _set(SupabaseBootstrapStatus.timedOut);
    } catch (error, stack) {
      _set(SupabaseBootstrapStatus.failed);
      if (kDebugMode) {
        debugPrint('[supabase] init failed: $error\n$stack');
      }
    }
  }

  /// مصادقة صامتة بعد الجهوزية: لا انتظار، ولا واجهة، ولا أي أثر على الحالة.
  void _startIdentity() {
    final Future<void> Function()? starter = identityStarter;
    if (starter == null) return;
    unawaited(() async {
      try {
        await starter().timeout(identityTimeout);
      } catch (error) {
        // فشل المصادقة لا يُسقط شيئًا: التطبيق يعمل محليًا.
        StartupDiagnostics.instance.phase('auth:starter-failed');
        if (kDebugMode) debugPrint('[auth] identity starter failed: $error');
      }
    }());
  }

  /// الضامن الافتراضي للهوية (S3): تسجيل/استعادة/تجديد، بلا أي مزامنة.
  static Future<void> _defaultIdentityStarter() async {
    final AuthIdentityResult result =
        await SupabaseAuthPort.manager.ensureIdentity();
    final String label = result.failure == null
        ? 'auth:${result.status.name}'
        : 'auth:${result.status.name}/${result.failure!.name}';
    StartupDiagnostics.instance.phase(label);
  }

  void _set(SupabaseBootstrapStatus value) {
    _status = value;
    try {
      onStatusChanged?.call(value);
    } catch (_) {
      // مراقب مكسور لا يُسقط شيئًا.
    }
  }

  /// التهيئة الحقيقية: نفس URL والمفتاح العام المستخدمين في بقية التطبيق
  /// (`CloudSyncService`) — مصدر واحد للحقيقة، والمفتاح عام بطبيعته.
  static Future<void> _defaultInitializer() async {
    await Supabase.initialize(
      url: CloudSyncService.kSupabaseProjectUrl,
      publishableKey: CloudSyncService.kSupabaseAnonKey,
      authOptions: FlutterAuthClientOptions(
        // إلزامي: تخزين آمن للجلسة (access + refresh) بدل SharedPreferences.
        localStorage: SecureSessionStore.shared,
        // الجلسة تُحفظ لتُستعاد بعد إعادة تشغيل التطبيق (S2 فصاعدًا).
        persistSession: true,
        autoRefreshToken: true,
        // S1: لا Deep Links ولا OAuth بعد — لا نفتح مستمع الروابط إطلاقًا.
        detectSessionInUri: false,
      ),
      // بدون سجلات في الإصدار المبني؛ في التطوير تبقى مفيدة للتشخيص.
      debug: kDebugMode,
    );
  }
}
