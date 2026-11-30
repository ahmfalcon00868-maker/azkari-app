import 'dart:async';

import 'package:flutter/widgets.dart';

import 'sync_engine.dart';

/// مُشغِّلات S4: بدء التطبيق، العودة إلى المقدمة، الزر اليدوي، وإعادة محاولة
/// متباعدة. كلها معطّلة ما دام [SyncFlags.enabled] == false.
///
/// لا مزامنة في الخلفية، ولا من الودجت/الإشعارات، ولا مستمع اتصال
/// (`connectivity_plus` غير مستخدم) — فقط هذه المصادر الأربعة.
class SyncTriggers with WidgetsBindingObserver {
  SyncTriggers._();

  static final SyncTriggers instance = SyncTriggers._();

  /// التباعد المتزايد: 5s → 15s → 60s → 300s (سقف).
  static const List<Duration> backoff = <Duration>[
    Duration(seconds: 5),
    Duration(seconds: 15),
    Duration(seconds: 60),
    Duration(seconds: 300),
  ];

  SyncEngine? _engine;
  Timer? _timer;
  int _backoffIndex = 0;
  bool _running = false;
  bool _observing = false;

  /// آخر نتيجة (للسطر في الواجهة فقط — بلا بيانات مستخدم).
  SyncOutcome? last;

  bool get running => _running;

  /// يُربط المحرك مرة واحدة بعد جهوزية المصادقة.
  void attach(SyncEngine engine) {
    _engine = engine;
    last = null;
  }

  /// يعيد إلى الصفر (مفيد للاختبار والتفعيل).
  void reset() {
    _timer?.cancel();
    _timer = null;
    _backoffIndex = 0;
    _running = false;
    last = null;
  }

  /// بدء التطبيق: دورة واحدة بعد المصادقة.
  void start() {
    if (!SyncFlags.enabled) return;
    _observe();
    unawaited(syncNow());
  }

  /// العودة إلى المقدمة: محاولة فورية، وإلغاء أي مؤقّت معلّق.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!SyncFlags.enabled) return;
      unawaited(syncNow());
    } else {
      // في الخلفية: لا مزامنة ولا مؤقّتات.
      _timer?.cancel();
      _timer = null;
    }
  }

  /// دورة واحدة. لا تُشغَّل إطلاقًا إن كان المفتاح مغلقًا.
  Future<SyncOutcome> syncNow({bool manual = false}) async {
    if (!SyncFlags.enabled) {
      return const SyncOutcome(SyncOutcomeKind.needsAuth, detail: 'disabled');
    }
    final SyncEngine? engine = _engine;
    if (engine == null) return const SyncOutcome(SyncOutcomeKind.needsAuth);
    if (_running) return last ?? const SyncOutcome(SyncOutcomeKind.upToDate);

    _running = true;
    try {
      if (manual) {
        _backoffIndex = 0;
        _timer?.cancel();
        _timer = null;
      }
      final SyncOutcome outcome = await engine.syncNow();
      last = outcome;
      if (_shouldRetry(outcome.kind)) {
        _scheduleRetry();
      } else {
        _backoffIndex = 0;
        _timer?.cancel();
        _timer = null;
      }
      return outcome;
    } finally {
      _running = false;
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    if (_observing) {
      WidgetsBinding.instance.removeObserver(this);
      _observing = false;
    }
  }

  void _observe() {
    if (_observing) return;
    WidgetsBinding.instance.addObserver(this);
    _observing = true;
  }

  static bool _shouldRetry(SyncOutcomeKind kind) =>
      kind == SyncOutcomeKind.offline ||
      kind == SyncOutcomeKind.conflict ||
      kind == SyncOutcomeKind.error;

  void _scheduleRetry() {
    if (!SyncFlags.enabled) return;
    final int index = _backoffIndex.clamp(0, backoff.length - 1).toInt();
    final Duration delay = backoff[index];
    if (_backoffIndex < backoff.length - 1) _backoffIndex++;
    _timer?.cancel();
    _timer = Timer(delay, () {
      unawaited(syncNow());
    });
  }
}
