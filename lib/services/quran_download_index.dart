import 'dart:io';

/// فهرس تنزيلات القرآن: يبني حالة «ما هو موجود فعلًا على الجهاز» من **الملفات
/// نفسها** لا من سجل يقول إن التنزيل اكتمل.
///
/// قواعد ثابتة في هذا الملف (مقصودة، ومُختبَرة):
/// 1. لا نعتبر السورة محمّلة إلا إذا وُجد **كل** ملفات آياتها وبحجم صالح.
/// 2. الملف الفارغ أو الأصغر من [kMinUsableBytes] يُعدّ تالفًا ويُستبعد.
/// 3. لا حذف ولا تنزيل في هذا الملف — قراءة فقط.
/// 4. قرارات التشغيل/التبديل دوال نقية (بلا شبكة وبلا واجهة) لتكون قابلة للاختبار.
class QuranDownloads {
  QuranDownloads._();

  /// أصغر حجم مقبول لملف mp3 (بايت). الملفات الأصغر تُعدّ ناقصة/تالفة.
  static const int kMinUsableBytes = 1024;

  /// بادئة أسماء ملفات الآيات المحلية: `azkari_ayah_<reciter>_s<surah>_a<ayah>.mp3`
  static const String filePrefix = 'azkari_ayah_';

  static final RegExp fileNamePattern =
      RegExp(r'^azkari_ayah_(.+)_s(\d+)_a(\d+)\.mp3$');
}

/// ملف آية واحد مكتشَف على القرص (أو مُمرَّر في الاختبارات).
class AyahFile {
  const AyahFile({
    required this.reciterId,
    required this.surah,
    required this.ayah,
    required this.bytes,
  });

  final String reciterId;
  final int surah;
  final int ayah;
  final int bytes;

  bool get usable => bytes >= QuranDownloads.kMinUsableBytes;
}

/// تغطية قارئ واحد: الآيات الصالحة لكل سورة، والسور **المكتملة** فقط تُعدّ
/// سورًا محمّلة.
class ReciterCoverage {
  ReciterCoverage({
    required this.reciterId,
    required Map<int, Set<int>> ayahsBySurah,
    required this.expectedAyahs,
  }) : _ayahsBySurah = ayahsBySurah,
       completeSurahs = _computeCompleteSurahs(ayahsBySurah, expectedAyahs);

  final String reciterId;
  final Map<int, Set<int>> _ayahsBySurah;
  final Map<int, int> expectedAyahs;

  /// السور التي اكتملت كل آياتها بملفات صالحة.
  final Set<int> completeSurahs;

  static Set<int> _computeCompleteSurahs(
    Map<int, Set<int>> ayahsBySurah,
    Map<int, int> expectedAyahs,
  ) {
    final done = <int>{};
    for (final entry in ayahsBySurah.entries) {
      final surah = entry.key;
      final expected = expectedAyahs[surah] ?? 0;
      if (expected <= 0) continue;
      final got = entry.value;
      if (got.length < expected) continue;
      var missing = false;
      for (var a = 1; a <= expected; a++) {
        if (!got.contains(a)) {
          missing = true;
          break;
        }
      }
      if (!missing) done.add(surah);
    }
    return done;
  }

  /// عدد السور المحمّلة **كاملة** لهذا القارئ.
  int get completeSurahCount => completeSurahs.length;

  bool hasSurah(int surah) => completeSurahs.contains(surah);

  /// عدد الآيات الصالحة المسجَّلة لسورة (للتشخيص فقط، لا للحكم بالاكتمال).
  int ayahCountFor(int surah) => _ayahsBySurah[surah]?.length ?? 0;

  bool get isFullQuran {
    if (expectedAyahs.isEmpty) return false;
    for (final entry in expectedAyahs.entries) {
      if (!completeSurahs.contains(entry.key)) return false;
    }
    return true;
  }
}

/// فهرس كل القارئين على هذا الجهاز.
class QuranDownloadIndex {
  QuranDownloadIndex({
    required Map<String, ReciterCoverage> byReciter,
    required this.expectedAyahs,
  }) : _byReciter = byReciter;

  final Map<String, ReciterCoverage> _byReciter;
  final Map<int, int> expectedAyahs;

  static QuranDownloadIndex empty(Map<int, int> expectedAyahs) =>
      QuranDownloadIndex(byReciter: const {}, expectedAyahs: expectedAyahs);

  /// يبني الفهرس من قائمة ملفات (المصدر الوحيد للحقيقة).
  /// الملفات غير الصالحة ([AyahFile.usable] == false) تُهمَل كليًا.
  static QuranDownloadIndex fromFiles(
    List<AyahFile> files, {
    required Map<int, int> expectedAyahs,
  }) {
    final grouped = <String, Map<int, Set<int>>>{};
    for (final f in files) {
      if (!f.usable) continue;
      if (f.surah <= 0 || f.ayah <= 0) continue;
      final perSurah = grouped.putIfAbsent(f.reciterId, () => {});
      perSurah.putIfAbsent(f.surah, () => <int>{}).add(f.ayah);
    }
    final byReciter = <String, ReciterCoverage>{};
    grouped.forEach((reciterId, perSurah) {
      byReciter[reciterId] = ReciterCoverage(
        reciterId: reciterId,
        ayahsBySurah: perSurah,
        expectedAyahs: expectedAyahs,
      );
    });
    return QuranDownloadIndex(byReciter: byReciter, expectedAyahs: expectedAyahs);
  }

  /// مسح مجلد التطبيق وبناء الفهرس من الملفات الفعلية.
  ///
  /// لا يرمي عند غياب المجلد؛ يعيد فهرسًا فارغًا.
  static Future<QuranDownloadIndex> scan({
    required Directory directory,
    required Map<int, int> expectedAyahs,
  }) async {
    final files = <AyahFile>[];
    try {
      if (!await directory.exists()) {
        return QuranDownloadIndex.empty(expectedAyahs);
      }
      await for (final entity in directory.list(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.isEmpty
            ? ''
            : entity.uri.pathSegments.last;
        final match = QuranDownloads.fileNamePattern.firstMatch(name);
        if (match == null) continue;
        final surah = int.tryParse(match.group(2) ?? '');
        final ayah = int.tryParse(match.group(3) ?? '');
        if (surah == null || ayah == null) continue;
        int bytes = 0;
        try {
          bytes = await entity.length();
        } catch (_) {
          bytes = 0;
        }
        files.add(
          AyahFile(
            reciterId: match.group(1) ?? '',
            surah: surah,
            ayah: ayah,
            bytes: bytes,
          ),
        );
      }
    } catch (_) {
      return QuranDownloadIndex.empty(expectedAyahs);
    }
    return QuranDownloadIndex.fromFiles(files, expectedAyahs: expectedAyahs);
  }

  ReciterCoverage? coverageOf(String reciterId) => _byReciter[reciterId];

  bool hasSurah(String reciterId, int surah) =>
      _byReciter[reciterId]?.hasSurah(surah) ?? false;

  int completeSurahCount(String reciterId) =>
      _byReciter[reciterId]?.completeSurahCount ?? 0;

  bool hasAnyDownload(String reciterId) => completeSurahCount(reciterId) > 0;

  bool hasFullQuran(String reciterId) =>
      _byReciter[reciterId]?.isFullQuran ?? false;

  Iterable<String> get recitersWithDownloads => _byReciter.keys;
}

/// درجة القارئ بالنسبة للسورة المفتوحة حاليًا (وهي أساس ترتيب القائمة).
enum ReciterTier {
  /// السورة الحالية محمّلة كاملة بصوته.
  currentSurahDownloaded,

  /// لا يملك السورة الحالية، لكنه يملك سورًا أخرى.
  otherSurahsDownloaded,

  /// لا يملك أي سورة محمّلة كاملة.
  notDownloaded,
}

ReciterTier tierOf(
  QuranDownloadIndex index,
  String reciterId,
  int surah,
) {
  if (index.hasSurah(reciterId, surah)) {
    return ReciterTier.currentSurahDownloaded;
  }
  if (index.hasAnyDownload(reciterId)) return ReciterTier.otherSurahsDownloaded;
  return ReciterTier.notDownloaded;
}

/// ترتيب ثابت ومتّسق: الدرجة أولًا، ثم الترتيب الأصلي للقائمة كما هو.
/// (لا نستخدم `List.sort` وحدها لأنها غير مستقرة في Dart.)
List<T> orderRecitersForSurah<T>({
  required List<T> reciters,
  required String Function(T) idOf,
  required int surah,
  required QuranDownloadIndex index,
}) {
  final decorated = <MapEntry<int, T>>[];
  for (var i = 0; i < reciters.length; i++) {
    decorated.add(MapEntry(i, reciters[i]));
  }
  decorated.sort((a, b) {
    final ta = tierOf(index, idOf(a.value), surah).index;
    final tb = tierOf(index, idOf(b.value), surah).index;
    if (ta != tb) return ta.compareTo(tb);
    return a.key.compareTo(b.key);
  });
  return decorated.map((e) => e.value).toList();
}

/// ما يُعرض بجانب اسم القارئ في القائمة.
enum ReciterBadge {
  /// كل سور القرآن محمّلة بصوته.
  fullQuran,

  /// السورة الحالية محمّلة (وليس كل القرآن).
  currentSurah,

  /// يملك سورًا أخرى فقط.
  otherSurahs,

  /// لا شيء محمّل.
  none,
}

ReciterBadge badgeFor(
  QuranDownloadIndex index,
  String reciterId,
  int surah,
) {
  if (index.hasFullQuran(reciterId)) return ReciterBadge.fullQuran;
  if (index.hasSurah(reciterId, surah)) return ReciterBadge.currentSurah;
  if (index.hasAnyDownload(reciterId)) return ReciterBadge.otherSurahs;
  return ReciterBadge.none;
}

/// أسباب قرار التشغيل/التبديل.
enum PlaybackReason {
  /// القارئ المختار يملك السورة محمّلة ⇒ تشغيل محلي مباشر.
  downloaded,

  /// متصل بالشبكة والقارئ لا يملكها ⇒ بثّ عادي بلا ادّعاء تنزيل.
  streaming,

  /// القارئ المختار غير محمّل ⇒ التبديل إلى آخر قارئ نجح سابقًا.
  lastSuccessfulReciter,

  /// لا سابق صالح ⇒ أول قارئ في القائمة يملك السورة.
  firstReciterWithSurah,

  /// لا توجد أي نسخة محلية للسورة، وما يُشغّل الآن يعمل ⇒ لا نقطع التلاوة.
  keepCurrentPlaying,

  /// لا نسخة محلية ولا شيء يعمل ⇒ رسالة «غير متاحة دون إنترنت».
  noLocalCopy,

  /// الهدف هو نفسه ما يعمل الآن ⇒ لا تبديل (منع التكرار/التشغيل المزدوج).
  alreadyPlaying,
}

/// قرار واحد لا غير، يُنفَّذ مرة واحدة.
class PlaybackDecision {
  const PlaybackDecision({
    required this.reason,
    this.reciterId,
    this.requiresStoppingCurrent = false,
    this.showNotice = false,
  });

  final PlaybackReason reason;

  /// القارئ الذي سيُشتغَل (null = لا تشغيل جديد).
  final String? reciterId;

  /// لا يصبح true إلا عند وجود بديل صالح فعليًا.
  final bool requiresStoppingCurrent;

  /// هل نُظهر إشعارًا للمستخدم («هذا القارئ لم يتم تنزيل هذه السورة»)؟
  final bool showNotice;

  bool get canPlay => reciterId != null;

  @override
  String toString() =>
      'PlaybackDecision(${reason.name}, reciter: $reciterId, stop: '
      '$requiresStoppingCurrent, notice: $showNotice)';
}

/// سياسة التشغيل الذكية — دوال نقية بلا شبكة وبلا واجهة.
class PlaybackPolicy {
  PlaybackPolicy._();

  /// [pickerOrder] = ترتيب القائمة **بعد** [orderRecitersForSurah] (معرّفات).
  /// [currentlyPlayingReciterId] = القارئ الذي يعمل صوته الآن (إن وُجد).
  /// [lastSuccessfulReciterId] = آخر قارئ **نجح تشغيله فعلًا** (لا آخر ضغطة).
  static PlaybackDecision decide({
    required int surah,
    required String selectedReciterId,
    required QuranDownloadIndex index,
    required List<String> pickerOrder,
    required bool online,
    String? lastSuccessfulReciterId,
    String? currentlyPlayingReciterId,
    int? currentlyPlayingSurah,
  }) {
    final bool alreadyPlayingSame =
        currentlyPlayingReciterId == selectedReciterId &&
        currentlyPlayingSurah == surah;

    if (alreadyPlayingSame) {
      return PlaybackDecision(
        reason: PlaybackReason.alreadyPlaying,
        reciterId: selectedReciterId,
      );
    }

    if (index.hasSurah(selectedReciterId, surah)) {
      return PlaybackDecision(
        reason: PlaybackReason.downloaded,
        reciterId: selectedReciterId,
        requiresStoppingCurrent: currentlyPlayingReciterId != null,
      );
    }

    if (online) {
      // البث العادي مشروع، لكن لا ندّعي أي تنزيل.
      return PlaybackDecision(
        reason: PlaybackReason.streaming,
        reciterId: selectedReciterId,
        requiresStoppingCurrent: currentlyPlayingReciterId != null,
      );
    }

    // من هنا: بلا شبكة والقارئ المختار لا يملك السورة.
    if (lastSuccessfulReciterId != null &&
        lastSuccessfulReciterId != selectedReciterId &&
        index.hasSurah(lastSuccessfulReciterId, surah)) {
      return PlaybackDecision(
        reason: PlaybackReason.lastSuccessfulReciter,
        reciterId: lastSuccessfulReciterId,
        requiresStoppingCurrent: currentlyPlayingReciterId != null,
        showNotice: true,
      );
    }

    for (final id in pickerOrder) {
      if (id == selectedReciterId) continue;
      if (index.hasSurah(id, surah)) {
        return PlaybackDecision(
          reason: PlaybackReason.firstReciterWithSurah,
          reciterId: id,
          requiresStoppingCurrent: currentlyPlayingReciterId != null,
          showNotice: true,
        );
      }
    }

    // لا بديل صالح: لا نقطع ما يعمل الآن.
    if (currentlyPlayingReciterId != null) {
      return const PlaybackDecision(
        reason: PlaybackReason.keepCurrentPlaying,
        showNotice: true,
      );
    }

    return const PlaybackDecision(
      reason: PlaybackReason.noLocalCopy,
      showNotice: true,
    );
  }
}
