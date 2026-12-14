/// تتبّع الآية المسموعة فعليًا — مرجع واحد للحقيقة.
///
/// الفكرة الجذرية: لكل عملية تشغيل **جلسة** (`session`) بمعرّف متزايد، وتحويل
/// صريح من فهرس المصدر (`sourceIndex` داخل قائمة `AudioSource`) إلى
/// **رقم الآية داخل السورة** (`numberInSurah`) — لا حساب `start + index`.
///
/// كل حدث يأتي من المشغّل يحمل معرّف الجلسة التي سُجّل باسمها؛ فإن اختلف عن
/// الجلسة الحالية رُفض. بهذا لا يستطيع حدث متأخر من تشغيل سابق أن يحرّك المؤشّر
/// بعد أن بدأ تشغيل أحدث، ولا بعد التبديل بين سورتين أو قارئين.
///
/// القواعد المطبَّقة (كلها قابلة للاختبار بلا واجهة وبلا صوت):
/// 1. حدث بلا جلسة، أو من جلسة قديمة، أو بسورة مختلفة ⇒ مرفوض بلا أثر.
/// 2. فهرس خارج حدود الجلسة ⇒ مرفوض.
/// 3. الحدث المكرر المتتالي على نفس الفهرس ⇒ يُهمل (يمنع تمريرًا/وميضًا مزدوجًا).
/// 4. بعد `expectIndex` (قفزة واعية إلى آية محددة) تُرفض — خلال نافذة استقرار —
///    كل الأحداث التي لا تطابق الهدف، فلا يُسحب المؤشّر للخلف بحدث متأخر.
/// 5. `cancel` يُبطل الجلسة فورًا: بعد الإيقاف أو تغيير السورة لا يُقبل شيء.
class AyahTrackingSession {
  const AyahTrackingSession({
    required this.id,
    required this.surah,
    required this.ayahNumbers,
  });

  /// معرّف فريد ومتزايد لهذه الجلسة.
  final int id;

  /// رقم السورة التي تعمل الآن.
  final int surah;

  /// `ayahNumbers[i]` = رقم الآية داخل السورة (1..N) للفهرس `i` في المصدر.
  final List<int> ayahNumbers;

  int get length => ayahNumbers.length;

  int? numberAt(Object? sourceIndex) {
    if (sourceIndex is! int) return null;
    if (sourceIndex < 0 || sourceIndex >= ayahNumbers.length) return null;
    return ayahNumbers[sourceIndex];
  }
}

/// سبب رفض حدث تتبّع (يُستخدم في الاختبارات والتشخيص).
enum AyahEventRejection {
  accepted,
  noSession,
  staleSession,
  wrongSurah,
  outOfRange,
  duplicate,
  settlingAfterJump,
}

class AyahTracker {
  AyahTracker({
    DateTime Function()? clock,
    this.settleWindow = const Duration(milliseconds: 700),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// مدة تجاهل الأحداث غير المطابقة بعد قفزة واعية.
  final Duration settleWindow;

  int _nextSessionId = 1;
  AyahTrackingSession? _session;
  int? _activeSourceIndex;
  int? _lastAcceptedIndex;
  int? _settleTarget;
  DateTime? _settleUntil;

  AyahTrackingSession? get session => _session;
  int? get sessionId => _session?.id;
  bool get isTracking => _session != null;
  int? get activeSurah => _session?.surah;
  int? get activeSourceIndex => _activeSourceIndex;
  int? get activeAyahNumber => _session?.numberAt(_activeSourceIndex);

  /// يبدأ جلسة جديدة ويُبطل كل ما قبلها.
  AyahTrackingSession begin({
    required int surah,
    required List<int> ayahNumbers,
    int startIndex = 0,
  }) {
    assert(ayahNumbers.isNotEmpty, 'جلسة تتبّع بلا آيات');
    final session = AyahTrackingSession(
      id: _nextSessionId++,
      surah: surah,
      ayahNumbers: List<int>.unmodifiable(ayahNumbers),
    );
    _session = session;
    _settleTarget = null;
    _settleUntil = null;
    if (session.length == 0) {
      _activeSourceIndex = null;
      _lastAcceptedIndex = null;
    } else {
      var start = startIndex;
      final last = session.length - 1;
      if (start < 0) start = 0;
      if (start > last) start = last;
      _activeSourceIndex = start;
      _lastAcceptedIndex = start;
    }
    return session;
  }

  /// يقيّم حدثًا بلا تغيير أي حالة (للتشخيص والاختبار).
  AyahEventRejection evaluate(
    int eventSessionId,
    int sourceIndex, {
    required int surah,
  }) {
    final session = _session;
    if (session == null) return AyahEventRejection.noSession;
    if (eventSessionId != session.id) return AyahEventRejection.staleSession;
    if (surah != session.surah) return AyahEventRejection.wrongSurah;
    if (sourceIndex < 0 || sourceIndex >= session.length) {
      return AyahEventRejection.outOfRange;
    }
    final settleTarget = _settleTarget;
    final settleUntil = _settleUntil;
    if (settleTarget != null &&
        settleUntil != null &&
        _clock().isBefore(settleUntil) &&
        sourceIndex != settleTarget) {
      return AyahEventRejection.settlingAfterJump;
    }
    if (sourceIndex == _lastAcceptedIndex) return AyahEventRejection.duplicate;
    return AyahEventRejection.accepted;
  }

  /// يُطبِّق الحدث إن كان مقبولًا ويعيد `true`؛ وإلا فلا أثر له.
  bool accept(
    int eventSessionId,
    int sourceIndex, {
    required int surah,
  }) {
    final verdict = evaluate(eventSessionId, sourceIndex, surah: surah);
    if (verdict != AyahEventRejection.accepted) {
      // الوصول إلى هدف القفزة يُنهي نافذة الاستقرار ولو كان مكررًا.
      if (verdict == AyahEventRejection.duplicate &&
          _settleTarget != null &&
          sourceIndex == _settleTarget) {
        _settleTarget = null;
        _settleUntil = null;
        _activeSourceIndex = sourceIndex;
        return true;
      }
      return false;
    }
    _activeSourceIndex = sourceIndex;
    _lastAcceptedIndex = sourceIndex;
    _settleTarget = null;
    _settleUntil = null;
    return true;
  }

  /// قفزة واعية إلى فهرس محدد (تكرار السورة، عودة إلى البداية…):
  /// تُثبِّت المؤشّر عليه وترفض — لنافذة قصيرة — أي حدث لا يطابقه.
  void expectIndex(int sourceIndex, {Duration? window}) {
    final session = _session;
    if (session == null) return;
    var target = sourceIndex;
    final last = session.length - 1;
    if (target < 0) target = 0;
    if (target > last) target = last < 0 ? 0 : last;
    _activeSourceIndex = target;
    _lastAcceptedIndex = target;
    _settleTarget = target;
    _settleUntil = _clock().add(window ?? settleWindow);
  }

  /// يُبطل التتبّع تمامًا: بعد الإيقاف أو تغيير السورة/القارئ لا يُقبل أي حدث.
  void cancel() {
    _session = null;
    _activeSourceIndex = null;
    _lastAcceptedIndex = null;
    _settleTarget = null;
    _settleUntil = null;
  }
}
