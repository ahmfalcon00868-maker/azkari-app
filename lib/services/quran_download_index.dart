import 'dart:io';

/// أعداد آيات السور ١١٤ بالعدّ الكوفي (مصحف حفص) — مجموعها ٦٢٣٦.
///
/// مرجع الاكتمال لا يعتمد على تحميل الأصول في الذاكرة: لو لم تُقرأ بيانات
/// القرآن المضمّنة بعد، يبقى الحكم صحيحًا. أي بيانات محمّلة تُطابق هذه القيم.
const Map<int, int> kQuranAyahCounts = {
  1: 7, 2: 286, 3: 200, 4: 176, 5: 120, 6: 165,
  7: 206, 8: 75, 9: 129, 10: 109, 11: 123, 12: 111,
  13: 43, 14: 52, 15: 99, 16: 128, 17: 111, 18: 110,
  19: 98, 20: 135, 21: 112, 22: 78, 23: 118, 24: 64,
  25: 77, 26: 227, 27: 93, 28: 88, 29: 69, 30: 60,
  31: 34, 32: 30, 33: 73, 34: 54, 35: 45, 36: 83,
  37: 182, 38: 88, 39: 75, 40: 85, 41: 54, 42: 53,
  43: 89, 44: 59, 45: 37, 46: 35, 47: 38, 48: 29,
  49: 18, 50: 45, 51: 60, 52: 49, 53: 62, 54: 55,
  55: 78, 56: 96, 57: 29, 58: 22, 59: 24, 60: 13,
  61: 14, 62: 11, 63: 11, 64: 18, 65: 12, 66: 12,
  67: 30, 68: 52, 69: 52, 70: 44, 71: 28, 72: 28,
  73: 20, 74: 56, 75: 40, 76: 31, 77: 50, 78: 40,
  79: 46, 80: 42, 81: 29, 82: 19, 83: 36, 84: 25,
  85: 22, 86: 17, 87: 19, 88: 26, 89: 30, 90: 20,
  91: 15, 92: 21, 93: 11, 94: 8, 95: 8, 96: 19,
  97: 5, 98: 8, 99: 8, 100: 11, 101: 11, 102: 8,
  103: 3, 104: 9, 105: 5, 106: 4, 107: 7, 108: 3,
  109: 6, 110: 3, 111: 5, 112: 4, 113: 5, 114: 6,
};

/// فهرس تنزيلات القرآن: يبني حالة «ما هو موجود فعلًا على الجهاز» من **الملفات
/// نفسها** لا من سجل يقول إن التنزيل اكتمل.
///
/// قواعد ثابتة في هذا الملف (مقصودة، ومُختبَرة):
/// 1. لا نعتبر السورة محمّلة إلا إذا وُجد **كل** ملفات آياتها وبحجم صالح.
/// 2. الملف الفارغ أو الأصغر من [kMinUsableBytes] يُعدّ تالفًا ويُستبعد.
/// 3. لا حذف ولا تنزيل تلقائي في هذا الملف؛ الحذف **بطلب صريح من المستخدم**
///    فقط عبر [QuranDownloads.deleteSurahFiles]، ويقتصر على سورة/قارئ واحدين.
/// 4. قرارات التشغيل/التبديل دوال نقية (بلا شبكة وبلا واجهة) لتكون قابلة للاختبار.
class QuranDownloads {
  QuranDownloads._();

  /// أصغر حجم مقبول لملف mp3 (بايت). الملفات الأصغر تُعدّ ناقصة/تالفة.
  ///
  /// **الحجم وحده ليس دليلًا على السلامة**: هذا الحد يستبعد الملفات الفارغة
  /// والقطع الصغيرة فقط. الدليل الحقيقي هو اكتمال عدد آيات السورة + قابليتها
  /// للقراءة من المشغّل؛ ولهذا يبقى كل ملف خاضعًا لفحص الاكتمال أدناه.
  static const int kMinUsableBytes = 8192;

  /// بادئة أسماء ملفات الآيات المحلية: `azkari_ayah_<reciter>_s<surah>_a<ayah>.mp3`
  static const String filePrefix = 'azkari_ayah_';

  static final RegExp fileNamePattern =
      RegExp(r'^azkari_ayah_(.+)_s(\d+)_a(\d+)\.mp3$');

  /// تعبير يخصّ **قارئًا وسورة واحدة فقط** (لا يلتقط قارئًا آخر ولا سورة أخرى).
  static RegExp surahFilePattern(String reciterId, int surah) => RegExp(
        '^azkari_ayah_${RegExp.escape(reciterId)}_s${surah}_a\\d+\\.mp3\$',
      );

  /// حذف تنزيل سورة واحدة لقارئ واحد — بطلب صريح من المستخدم فقط.
  ///
  /// - لا يُحذف أي ملف لا يطابق (قارئ، سورة) بدقة.
  /// - لا حذف تلقائي ولا «تنظيف» لأي شيء آخر.
  /// - لا يرمي عند تعذّر حذف ملف؛ يُبلغ عنه في التقرير.
  static Future<QuranDeleteReport> deleteSurahFiles({
    required Directory directory,
    required String reciterId,
    required int surah,
  }) async {
    final report = QuranDeleteReport(reciterId: reciterId, surah: surah);
    if (!await directory.exists()) return report;
    final pattern = surahFilePattern(reciterId, surah);
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.isEmpty
          ? ''
          : entity.uri.pathSegments.last;
      if (!pattern.hasMatch(name)) continue;
      int size = 0;
      try {
        size = await entity.length();
      } catch (_) {
        size = 0;
      }
      try {
        await entity.delete();
        report.deletedFiles++;
        report.freedBytes += size;
      } catch (_) {
        report.failedFiles++;
      }
    }
    return report;
  }
}

/// نتيجة حذف تنزيل سورة (للعرض والتشخيص).
class QuranDeleteReport {
  QuranDeleteReport({required this.reciterId, required this.surah});

  final String reciterId;
  final int surah;
  int deletedFiles = 0;
  int failedFiles = 0;
  int freedBytes = 0;
  bool get success => failedFiles == 0;
  bool get deletedAnything => deletedFiles > 0;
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
    Map<int, int> bytesBySurah = const <int, int>{},
  }) : _ayahsBySurah = ayahsBySurah,
       _bytesBySurah = bytesBySurah,
       completeSurahs = _computeCompleteSurahs(ayahsBySurah, expectedAyahs);

  final String reciterId;
  final Map<int, Set<int>> _ayahsBySurah;
  final Map<int, int> _bytesBySurah;
  final Map<int, int> expectedAyahs;

  /// مجموع أحجام الملفات الصالحة لسورة (بايت) — للعرض في إدارة التنزيلات.
  int bytesFor(int surah) => _bytesBySurah[surah] ?? 0;

  /// مجموع أحجام كل تنزيلات هذا القارئ.
  int get totalBytes =>
      _bytesBySurah.values.fold<int>(0, (sum, b) => sum + b);

  /// السور التي لها ملفات صالحة (كاملة أو ناقصة) — لعرض «الناقصة» أيضًا.
  Set<int> get surahsWithFiles =>
      _ayahsBySurah.keys.where((s) => (_ayahsBySurah[s] ?? const {}).isNotEmpty).toSet();

  /// السور التي لها ملفات لكنها لم تكتمل.
  Set<int> get incompleteSurahs =>
      surahsWithFiles.where((s) => !completeSurahs.contains(s)).toSet();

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
    final bytesByReciter = <String, Map<int, int>>{};
    for (final f in files) {
      if (!f.usable) continue;
      if (f.surah <= 0 || f.ayah <= 0) continue;
      final perSurah = grouped.putIfAbsent(f.reciterId, () => {});
      perSurah.putIfAbsent(f.surah, () => <int>{}).add(f.ayah);
      final perReciterBytes =
          bytesByReciter.putIfAbsent(f.reciterId, () => {});
      perReciterBytes[f.surah] = (perReciterBytes[f.surah] ?? 0) + f.bytes;
    }
    final byReciter = <String, ReciterCoverage>{};
    grouped.forEach((reciterId, perSurah) {
      byReciter[reciterId] = ReciterCoverage(
        reciterId: reciterId,
        ayahsBySurah: perSurah,
        expectedAyahs: expectedAyahs,
        bytesBySurah: bytesByReciter[reciterId] ?? const <int, int>{},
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
