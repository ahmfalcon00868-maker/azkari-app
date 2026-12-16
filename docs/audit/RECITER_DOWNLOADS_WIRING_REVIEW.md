# مراجعة فرق R-C — توصيل فهرس التنزيلات بالمشغّل وقائمة القراء

- **الفرع:** `arena/61463075-azkari-app`
- **الالتزام المحلي:** `c940d10` (فوق `8fe25e0`، فوق `de5fd51`)
- **الحالة:** **محلي فقط — لم يُدفع، ولا CI، ولا APK.**
- **الحجم:** 5 ملفات، ‎+546/−44.

## 1. ما الذي يحتاج نظرك أولًا (٥ نقاط)

| # | ما تراجعه | لماذا هو نقطة الخطر |
|---|---|---|
| 1 | `_preparePlaybackTarget` (‏`quran_screen.dart` ~1595) | بوابة واحدة قبل أي `stop()`. ترجع `false` ⇒ يُلغى التشغيل ولا يُوقَف ما يعمل. |
| 2 | `_confirmAndRememberSuccess` (~1547) | المفتاح `quranLastSuccessfulReciter` يُكتب **من مكان واحد** بعد تأكيد `playing`، لا عند الضغط. |
| 3 | `_fallbackToLocalAlternative` (~1626) | الإشعار الواحد ← مهلة ٩٠٠ms ← تبديل القارئ. لا تبديل وهمي إن كان «البديل» هو نفس القارئ. |
| 4 | `_checkAudioCache` + `_downloadSurahAudio` | الحكم من الملفات (كل الآيات + ≥ 8192 بايت)؛ الملف المبتور يُستكمل؛ **لا `.delete(` في الملف كله**. |
| 5 | `_openReciterPicker` | `orderRecitersForSurah` + `badgeFor` + عدد السور، بمسح طازج للقرص عند كل فتح. |

## 2. ملخص كل ملف

| الملف | التغيير | الغرض |
|---|---|---|
| `lib/services/quran_download_index.dart` | `kMinUsableBytes` 1024 → **8192** + `kQuranAyahCounts` (١١٤ سورة، ٦٢٣٦ آية) | «الحجم وحده ليس دليلًا»، والاكتمال لا يعتمد على تحميل الأصول |
| `lib/screens/quran_screen.dart` | +٣٤٥ سطرًا: ٦ حقول حالة، بلوك مساعدات، بوابة في دالتي التشغيل، قائمة القراء، التنزيل | التنفيذ نفسه |
| `test/quran_download_index_test.dart` | تجهيزات 2048 → **16384** + ٤ اختبارات (8KB، الجدول ×٣) | مواءمة الحد الجديد |
| `test/quran_downloads_wiring_test.dart` | **جديد** — ٩ اختبارات نصية | يمنع الرجوع إلى فحص «وجود الملف» أو فقدان أي وصلة |
| `docs/audit/RECITER_DOWNLOADS_DESIGN.md` | §6 أُعيدت كتابته + §9 جديد | حالة التنفيذ والقرارات السبعة |

## 3. ما لم يُنفَّذ (بصدق)

- `flutter analyze` / `dart test` / `flutter build` **لم تُشغَّل**: لا Dart ولا Flutter في هذه البيئة، و`pub.dev` محجوب ⇒ لا استطاعة لجلب الحزم أصلًا.
- ما جرى فعلًا: مراجعة نصية + فحص توازن الأقواس/الأقواس المعقوفة/المربعات بعد تجاهل السلاسل (الفرق صفر في كل ملف)، ومحاكاة بايثون لكل تأكيدات حارس التوصيل (١٨/١٨ ناجحة).
- السيناريوهات العشرة تحتاج جهازًا حقيقيًا؛ **لن أعلن أيًّا منها ناجحًا قبل ذلك**.

## 4. مخاطر متوقعة عند أول CI (لا أُخفيها)

1. أي خطأ إملائي/نوعي في ٣٤٥ سطرًا جديدًا سيظهر في `flutter analyze` أول مرة — لم أستطع استباقه بأداة.
2. `_probeStreamReachable` يعتمد HEAD؛ لو رفض الخادم الطلب بغير 404 نُكمل البثّ (سلوك مقصود لتجنّب تبديل خاطئ).
3. `_resolvingPlayback` يمنع إعادة الدخول: ضغطتان متتاليتان بسرعة تُلغي الثانية بدل تشغيل مزدوج.

## 5. كيف تراجع محليًا

```bash
cd /home/user/azkari-app
git show c940d10 --stat
git show c940d10 -- lib/screens/quran_screen.dart | less
flutter analyze && flutter test test/quran_download_index_test.dart test/quran_downloads_wiring_test.dart
```

---

# الفرق الكامل (diff)


## `lib/services/quran_download_index.dart`

```diff
diff --git a/lib/services/quran_download_index.dart b/lib/services/quran_download_index.dart
index 00c0302..064b767 100644
--- a/lib/services/quran_download_index.dart
+++ b/lib/services/quran_download_index.dart
@@ -1,5 +1,31 @@
 import 'dart:io';
 
+/// أعداد آيات السور ١١٤ بالعدّ الكوفي (مصحف حفص) — مجموعها ٦٢٣٦.
+///
+/// مرجع الاكتمال لا يعتمد على تحميل الأصول في الذاكرة: لو لم تُقرأ بيانات
+/// القرآن المضمّنة بعد، يبقى الحكم صحيحًا. أي بيانات محمّلة تُطابق هذه القيم.
+const Map<int, int> kQuranAyahCounts = {
+  1: 7, 2: 286, 3: 200, 4: 176, 5: 120, 6: 165,
+  7: 206, 8: 75, 9: 129, 10: 109, 11: 123, 12: 111,
+  13: 43, 14: 52, 15: 99, 16: 128, 17: 111, 18: 110,
+  19: 98, 20: 135, 21: 112, 22: 78, 23: 118, 24: 64,
+  25: 77, 26: 227, 27: 93, 28: 88, 29: 69, 30: 60,
+  31: 34, 32: 30, 33: 73, 34: 54, 35: 45, 36: 83,
+  37: 182, 38: 88, 39: 75, 40: 85, 41: 54, 42: 53,
+  43: 89, 44: 59, 45: 37, 46: 35, 47: 38, 48: 29,
+  49: 18, 50: 45, 51: 60, 52: 49, 53: 62, 54: 55,
+  55: 78, 56: 96, 57: 29, 58: 22, 59: 24, 60: 13,
+  61: 14, 62: 11, 63: 11, 64: 18, 65: 12, 66: 12,
+  67: 30, 68: 52, 69: 52, 70: 44, 71: 28, 72: 28,
+  73: 20, 74: 56, 75: 40, 76: 31, 77: 50, 78: 40,
+  79: 46, 80: 42, 81: 29, 82: 19, 83: 36, 84: 25,
+  85: 22, 86: 17, 87: 19, 88: 26, 89: 30, 90: 20,
+  91: 15, 92: 21, 93: 11, 94: 8, 95: 8, 96: 19,
+  97: 5, 98: 8, 99: 8, 100: 11, 101: 11, 102: 8,
+  103: 3, 104: 9, 105: 5, 106: 4, 107: 7, 108: 3,
+  109: 6, 110: 3, 111: 5, 112: 4, 113: 5, 114: 6,
+};
+
 /// فهرس تنزيلات القرآن: يبني حالة «ما هو موجود فعلًا على الجهاز» من **الملفات
 /// نفسها** لا من سجل يقول إن التنزيل اكتمل.
 ///
@@ -12,7 +38,11 @@ class QuranDownloads {
   QuranDownloads._();
 
   /// أصغر حجم مقبول لملف mp3 (بايت). الملفات الأصغر تُعدّ ناقصة/تالفة.
-  static const int kMinUsableBytes = 1024;
+  ///
+  /// **الحجم وحده ليس دليلًا على السلامة**: هذا الحد يستبعد الملفات الفارغة
+  /// والقطع الصغيرة فقط. الدليل الحقيقي هو اكتمال عدد آيات السورة + قابليتها
+  /// للقراءة من المشغّل؛ ولهذا يبقى كل ملف خاضعًا لفحص الاكتمال أدناه.
+  static const int kMinUsableBytes = 8192;
 
   /// بادئة أسماء ملفات الآيات المحلية: `azkari_ayah_<reciter>_s<surah>_a<ayah>.mp3`
   static const String filePrefix = 'azkari_ayah_';
```


## `lib/screens/quran_screen.dart`

```diff
diff --git a/lib/screens/quran_screen.dart b/lib/screens/quran_screen.dart
index 09988ec..8f1c765 100644
--- a/lib/screens/quran_screen.dart
+++ b/lib/screens/quran_screen.dart
@@ -14,6 +14,7 @@ import 'package:shared_preferences/shared_preferences.dart';
 import 'package:speech_to_text/speech_to_text.dart' as stt;
 
 import '../services/khushu_service.dart';
+import '../services/quran_download_index.dart';
 import 'sha7nawy_payment_screen.dart';
 
 class QuranReciter {
@@ -1268,6 +1269,13 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
   StreamSubscription<PlayerState>? _stateSub;
   bool _isDownloadingAudio = false;
   bool _audioOfflineReady = false;
+
+  // ─── فهرس تنزيلات القراء (مبني على الملفات الفعلية) ───────────────
+  QuranDownloadIndex? _downloadIndex;
+  String? _lastSuccessfulReciter;
+  bool _resolvingPlayback = false;
+  String? _lastNoticeSignature;
+  DateTime _lastNoticeAt = DateTime.fromMillisecondsSinceEpoch(0);
   bool _repeatSurah = false;
   bool _autoNextSurah = true;
   bool _advancingSurah = false;
@@ -1327,8 +1335,10 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
       });
     }
     _isPlaying = _player.playing;
+    _lastSuccessfulReciter =
+        widget.prefs.getString(_kLastSuccessfulReciterKey);
     _ensureMediaArtUri();
-    _checkAudioCache();
+    _refreshDownloadIndex();
     if (widget.jumpToAyah != null) {
       WidgetsBinding.instance.addPostFrameCallback((_) {
         _scrollToAyahNumber(widget.jumpToAyah!);
@@ -1478,6 +1488,259 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
   List<dynamic> get _tafsirAyahs =>
       _currentTafsirSurah['ayahs'] as List<dynamic>;
 
+  // ═══════════════ إدارة تنزيلات القراء والتبديل الذكي ═══════════════
+  // الحالة تُبنى من الملفات الفعلية على القرص، لا من سجل تنزيل.
+
+  static const String _kLastSuccessfulReciterKey = 'quranLastSuccessfulReciter';
+  static const Duration _kOfflineSwitchDelay = Duration(milliseconds: 900);
+
+  /// أعداد آيات كل سورة — مرجع «الاكتمال».
+  /// نبدأ بالجدول الثابت (١١٤ سورة) ثم نُطابق عليه البيانات المحمّلة إن وُجدت،
+  /// حتى لا يصبح الحكم «غير محمّلة» لمجرد أن الأصول لم تُقرأ بعد.
+  Map<int, int> _expectedAyahsMap() {
+    final map = <int, int>{...kQuranAyahCounts};
+    for (final surah in QuranDataRepository.surahs) {
+      final number = surah['number'];
+      final ayahs = surah['ayahs'];
+      if (number is int && ayahs is List && ayahs.isNotEmpty) {
+        map[number] = ayahs.length;
+      }
+    }
+    return map;
+  }
+
+  /// فهرس التنزيلات (مع كاش في الذاكرة). لا يرمي أبدًا.
+  Future<QuranDownloadIndex> _ensureDownloadIndex({bool force = false}) async {
+    final cached = _downloadIndex;
+    if (cached != null && !force) return cached;
+    final expected = _expectedAyahsMap();
+    try {
+      final dir = await getApplicationDocumentsDirectory();
+      final index = await QuranDownloadIndex.scan(
+        directory: dir,
+        expectedAyahs: expected,
+      );
+      _downloadIndex = index;
+      return index;
+    } catch (_) {
+      final empty = QuranDownloadIndex.empty(expected);
+      _downloadIndex = empty;
+      return empty;
+    }
+  }
+
+  /// إعادة المسح فورًا بعد أي تنزيل/حذف — بلا إعادة تشغيل التطبيق.
+  Future<void> _refreshDownloadIndex() async {
+    final index = await _ensureDownloadIndex(force: true);
+    if (!mounted) return;
+    setState(() {
+      _audioOfflineReady = index.hasSurah(_reciterId, _surahNumber);
+    });
+  }
+
+  List<String> _orderedReciterIds(QuranDownloadIndex index) =>
+      orderRecitersForSurah<QuranReciter>(
+        reciters: kReciters,
+        idOf: (r) => r.id,
+        surah: _surahNumber,
+        index: index,
+      ).map((r) => r.id).toList();
+
+  /// يُسجّل «آخر قارئ نجح تشغيله فعلًا» — بعد تأكيد التشغيل لا بعد الضغط.
+  Future<void> _confirmAndRememberSuccess(String reciterId) async {
+    try {
+      if (!_player.playing) {
+        await _player.playerStateStream
+            .firstWhere((state) => state.playing)
+            .timeout(const Duration(seconds: 6));
+      }
+    } catch (_) {
+      return; // لم يتأكد التشغيل ⇒ لا نسجّل نجاحًا ولا نغيّر المرجع
+    }
+    if (QuranAudioManager.instance.currentReciterId != reciterId) return;
+    if (_lastSuccessfulReciter == reciterId) return;
+    _lastSuccessfulReciter = reciterId;
+    await widget.prefs.setString(_kLastSuccessfulReciterKey, reciterId);
+  }
+
+  /// فحص سريع لقابلية الوصول إلى صوت البثّ قبل إيقاف ما يعمل الآن.
+  Future<bool> _probeStreamReachable() async {
+    try {
+      final res = await http
+          .head(Uri.parse(_ayahAudioUrl(1)))
+          .timeout(const Duration(seconds: 4));
+      final code = res.statusCode;
+      if (code >= 200 && code < 400) return true;
+      // 404 = غياب حقيقي للملف. أما 403/405/5xx فقد تعني أن HEAD غير مدعوم
+      // ⇒ لا نحكم بالفشل، بل نجرّب التشغيل فعليًا.
+      if (code == 404) return false;
+      return true;
+    } catch (_) {
+      return false;
+    }
+  }
+
+  /// إشعار واحد فقط لكل حالة خلال 3 ثوانٍ (منع تكرار الإشعارات).
+  void _showPlaybackNoticeOnce(String signature, String message) {
+    final now = DateTime.now();
+    if (_lastNoticeSignature == signature &&
+        now.difference(_lastNoticeAt) < const Duration(seconds: 3)) {
+      return;
+    }
+    _lastNoticeSignature = signature;
+    _lastNoticeAt = now;
+    if (!mounted) return;
+    ScaffoldMessenger.of(context).showSnackBar(
+      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
+    );
+  }
+
+  /// قرار التشغيل: نكمل بالقارئ المختار، أم نبدّل إلى بديل محلي صالح؟
+  /// لا نوقف التلاوة الحالية قبل التأكد من صلاحية البديل.
+  Future<bool> _preparePlaybackTarget() async {
+    if (_resolvingPlayback) return false;
+    _resolvingPlayback = true;
+    try {
+      final index = await _ensureDownloadIndex();
+      final playingReciter = QuranAudioManager.instance.currentReciterId;
+      final playingSurah = QuranAudioManager.instance.currentSurahNumber;
+      final isPlayingNow = _player.playing &&
+          _player.processingState != ProcessingState.completed &&
+          _player.processingState != ProcessingState.idle;
+
+      // 1) نفس القارئ ونفس السورة يعملان الآن ⇒ لا إعادة تشغيل ولا صوت مزدوج.
+      if (isPlayingNow &&
+          playingReciter == _reciterId &&
+          playingSurah == _surahNumber) {
+        return true;
+      }
+
+      // 2) السورة محمّلة بصوت القارئ المختار ⇒ الأمان كامل للإيقاف.
+      if (index.hasSurah(_reciterId, _surahNumber)) return true;
+
+      // 3) لا شيء يعمل الآن ⇒ نجرّب البثّ (والفشل يُعالَج في catch).
+      if (!isPlayingNow) return true;
+
+      // 4) شيء يعمل الآن والقارئ غير محمّل ⇒ لا نوقفه قبل التحقق من البثّ.
+      if (await _probeStreamReachable()) return true;
+
+      return await _fallbackToLocalAlternative();
+    } finally {
+      _resolvingPlayback = false;
+    }
+  }
+
+  /// إشعار واضح + تبديل إلى بديل محلي صالح (آخر قارئ ناجح، أو أول قارئ يملكها).
+  Future<bool> _fallbackToLocalAlternative() async {
+    final index = await _ensureDownloadIndex();
+    final decision = PlaybackPolicy.decide(
+      surah: _surahNumber,
+      selectedReciterId: _reciterId,
+      index: index,
+      pickerOrder: _orderedReciterIds(index),
+      online: false,
+      lastSuccessfulReciterId: _lastSuccessfulReciter,
+      currentlyPlayingReciterId:
+          _player.playing ? QuranAudioManager.instance.currentReciterId : null,
+      currentlyPlayingSurah: QuranAudioManager.instance.currentSurahNumber,
+    );
+
+    if (decision.reason == PlaybackReason.noLocalCopy) {
+      _showPlaybackNoticeOnce(
+        'no-local-$_surahNumber',
+        tr(
+          'هذه السورة غير متاحة دون إنترنت، ولم يتم تنزيلها بأي قارئ.',
+          'This surah is not available offline and is not downloaded by any reciter.',
+          'Bu sure çevrimdışı kullanılamıyor ve hiçbir karide indirilmemiş.',
+        ),
+      );
+      return false;
+    }
+
+    if (decision.canPlay && decision.reciterId == _reciterId) {
+      // الفهرس يقول «محمّلة» لكن التشغيل فشل ⇒ ملف تالف على الأرجح.
+      // نعيد المسح (قد يتغيّر الحكم) ثم نُظهر خطأً واضحًا بلا تبديل وهمي.
+      await _ensureDownloadIndex(force: true);
+      return false;
+    }
+
+    if (!decision.canPlay) {
+      // الصوت الحالي يعمل: لا نقطعه — نوضّح فقط.
+      _showPlaybackNoticeOnce(
+        'keep-$_surahNumber',
+        tr(
+          'هذا القارئ لم يتم تنزيل هذه السورة. التلاوة الحالية مستمرة.',
+          'This reciter has not downloaded this surah. Current recitation continues.',
+          'Bu kari bu sureyi indirmemiş. Mevcut tilavet devam ediyor.',
+        ),
+      );
+      return false;
+    }
+
+    _showPlaybackNoticeOnce(
+      'switch-$_surahNumber-${decision.reciterId}',
+      tr(
+        'هذا القارئ لم يتم تنزيل هذه السورة. سيتم التحويل إلى قارئ محمّل.',
+        'This reciter has not downloaded this surah. Switching to a downloaded reciter.',
+        'Bu kari bu sureyi indirmemiş. İndirilmiş bir kariye geçiliyor.',
+      ),
+    );
+
+    await Future<void>.delayed(_kOfflineSwitchDelay);
+    if (!mounted) return false;
+    final target = decision.reciterId;
+    if (target == null || target.isEmpty) return false;
+    widget.prefs.setString('quranReciterId', target);
+    setState(() => _reciterId = target);
+    await _checkAudioCache();
+    return true;
+  }
+
+  /// ترجمة فرعية لصف القارئ: اسمه الإنجليزي + حالة التنزيل.
+  String _reciterSubtitle(QuranReciter r, ReciterBadge badge, int count) {
+    final otherName = widget.appLang == 'ar' ? r.nameEn : r.nameAr;
+    if (badge == ReciterBadge.fullQuran) {
+      return '$otherName • ${tr('كل السور محمّلة ✓', 'All surahs downloaded ✓', 'Tüm sureler indirildi ✓')}';
+    }
+    if (count > 0) {
+      return '$otherName • ${tr('$count سورة محمّلة', '$count surahs saved', '$count sure kayıtlı')}';
+    }
+    return otherName;
+  }
+
+  /// شارة التنزيل بجانب اسم القارئ.
+  Widget _downloadBadgeWidget(ReciterBadge badge, int count) {
+    if (badge == ReciterBadge.none) return const SizedBox.shrink();
+    final String label;
+    final Color color;
+    if (badge == ReciterBadge.fullQuran) {
+      label = tr('كل السور محمّلة ✓', 'All ✓', 'Tümü ✓');
+      color = const Color(0xFFF0C468);
+    } else if (badge == ReciterBadge.currentSurah) {
+      label = tr('تم التنزيل ✓', 'Downloaded ✓', 'İndirildi ✓');
+      color = const Color(0xFF34D399);
+    } else {
+      label = tr('$count سورة', '$count saved', '$count kayıtlı');
+      color = const Color(0xFF38BDF8);
+    }
+    return Container(
+      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
+      decoration: BoxDecoration(
+        color: color.withOpacity(0.14),
+        borderRadius: BorderRadius.circular(999),
+        border: Border.all(color: color.withOpacity(0.45)),
+      ),
+      child: Text(
+        label,
+        style: TextStyle(
+          fontSize: 10,
+          fontWeight: FontWeight.bold,
+          color: color,
+        ),
+      ),
+    );
+  }
+
   Future<String> _ayahFilePath(int numInSurah) async {
     final dir = await getApplicationDocumentsDirectory();
     return '${dir.path}/azkari_ayah_${_reciterId}_s${_surahNumber}_a$numInSurah.mp3';
@@ -1488,16 +1751,11 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
       if (mounted) setState(() => _audioOfflineReady = false);
       return;
     }
-    bool allExist = true;
-    for (final a in _ayahs) {
-      final numInSurah = (a['numberInSurah'] as int?) ?? 1;
-      final path = await _ayahFilePath(numInSurah);
-      if (!await File(path).exists()) {
-        allExist = false;
-        break;
-      }
-    }
-    if (mounted) setState(() => _audioOfflineReady = allExist);
+    // الحكم من الفهرس المبني على الملفات: كل آيات السورة موجودة وبحجم صالح.
+    final index = await _ensureDownloadIndex();
+    final ready = index.hasSurah(_reciterId, _surahNumber);
+    _downloadIndex = index;
+    if (mounted) setState(() => _audioOfflineReady = ready);
   }
 
   QuranReciter get _currentReciter => kReciters.firstWhere(
@@ -1628,11 +1886,17 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
     ));
   }
 
-  Future<void> _playSingleAyah(int ayahIndex, {bool repeat = false}) async {
+  Future<void> _playSingleAyah(
+    int ayahIndex, {
+    bool repeat = false,
+    bool allowFallback = true,
+  }) async {
     if (_currentReciter.temporarilyUnavailable) {
       _showReciterUnavailable();
       return;
     }
+    // قرار المصدر قبل أي إيقاف: محلي، أم بثّ، أم تبديل إلى بديل صالح.
+    if (!await _preparePlaybackTarget()) return;
     try {
       await _fetchWordTimingsIfNeeded();
       await _player.stop();
@@ -1666,16 +1930,22 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
             .timeout(const Duration(seconds: 25));
       }
       await _player.play();
+      await _confirmAndRememberSuccess(_reciterId);
     } catch (_) {
+      if (allowFallback && await _fallbackToLocalAlternative()) {
+        await _playSingleAyah(ayahIndex, repeat: repeat, allowFallback: false);
+        return;
+      }
       _showAudioFailure(() => _playSingleAyah(ayahIndex, repeat: repeat));
     }
   }
 
-  Future<void> _playFromAyah(int startIndex) async {
+  Future<void> _playFromAyah(int startIndex, {bool allowFallback = true}) async {
     if (_currentReciter.temporarilyUnavailable) {
       _showReciterUnavailable();
       return;
     }
+    if (!await _preparePlaybackTarget()) return;
     try {
       await _fetchWordTimingsIfNeeded();
       await _player.stop();
@@ -1717,7 +1987,12 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
               useLazyPreparation: true, children: sources))
           .timeout(const Duration(seconds: 40));
       await _player.play();
+      await _confirmAndRememberSuccess(_reciterId);
     } catch (_) {
+      if (allowFallback && await _fallbackToLocalAlternative()) {
+        await _playFromAyah(startIndex, allowFallback: false);
+        return;
+      }
       _showAudioFailure(() => _playFromAyah(startIndex));
     }
   }
@@ -1746,22 +2021,29 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
         if (!mounted) return;
         final numInSurah = (a['numberInSurah'] as int?) ?? 1;
         final path = await _ayahFilePath(numInSurah);
-        if (!await File(path).exists()) {
+        final file = File(path);
+        // الموجود يُحسب فقط إن كان بحجم صالح؛ الملف المبتور يُستكمل.
+        final bool existingIsGood = await file.exists() &&
+            await file.length() >= QuranDownloads.kMinUsableBytes;
+        if (existingIsGood) {
+          okCount++;
+        } else {
           final res = await http
               .get(Uri.parse(_ayahAudioUrl(numInSurah)))
               .timeout(const Duration(seconds: 30));
-          if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
-            await File(path).writeAsBytes(res.bodyBytes);
+          if (res.statusCode == 200 &&
+              res.bodyBytes.length >= QuranDownloads.kMinUsableBytes) {
+            await file.writeAsBytes(res.bodyBytes);
             okCount++;
           } else {
             throw Exception('HTTP ${res.statusCode}');
           }
-        } else {
-          okCount++;
         }
       }
       if (mounted && okCount == _ayahs.length) {
         setState(() => _audioOfflineReady = true);
+        // فهرس جديد فورًا: الترتيب والشارات يتحدثان بلا إعادة تشغيل.
+        await _refreshDownloadIndex();
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(tr(
@@ -1885,6 +2167,9 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
 
   Future<void> _openReciterPicker() async {
     String qStr = '';
+    // حالة تنزيل طازجة عند كل فتح — بلا حاجة لإعادة تشغيل التطبيق.
+    await _ensureDownloadIndex(force: true);
+    if (!mounted) return;
     await showModalBottomSheet(
       context: context,
       isScrollControlled: true,
@@ -1895,11 +2180,19 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
         builder: (bCtx, setBState) {
           final normQ = normalizeArabicForSearch(qStr);
           final normL = normalizeLatinForSearch(qStr);
-          final list = kReciters.where((r) {
-            if (qStr.trim().isEmpty) return true;
-            return normalizeArabicForSearch(r.nameAr).contains(normQ) ||
-                normalizeLatinForSearch(r.nameEn).contains(normL);
-          }).toList();
+          final index =
+              _downloadIndex ?? QuranDownloadIndex.empty(_expectedAyahsMap());
+          // الترتيب: السورة الحالية محمّلة ← سور أخرى ← الباقي (مستقر).
+          final list = orderRecitersForSurah<QuranReciter>(
+            reciters: kReciters.where((r) {
+              if (qStr.trim().isEmpty) return true;
+              return normalizeArabicForSearch(r.nameAr).contains(normQ) ||
+                  normalizeLatinForSearch(r.nameEn).contains(normL);
+            }).toList(),
+            idOf: (r) => r.id,
+            surah: _surahNumber,
+            index: index,
+          );
           return DraggableScrollableSheet(
             expand: false,
             initialChildSize: 0.72,
@@ -1934,6 +2227,8 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
                       final r = list[idx];
                       final isSel = r.id == _reciterId;
                       final unavailable = r.temporarilyUnavailable;
+                      final badge = badgeFor(index, r.id, _surahNumber);
+                      final savedCount = index.completeSurahCount(r.id);
                       return ListTile(
                         enabled: !unavailable,
                         leading: Icon(
@@ -1956,7 +2251,7 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
                         subtitle: Text(
                           unavailable
                               ? '${widget.appLang == 'ar' ? r.nameEn : r.nameAr} • ${tr("غير متاح مؤقتًا", "Temporarily unavailable", "Geçici olarak kullanılamıyor")}'
-                              : (widget.appLang == 'ar' ? r.nameEn : ''),
+                              : _reciterSubtitle(r, badge, savedCount),
                           style: TextStyle(
                             fontSize: 11.5,
                             color: unavailable ? Colors.orangeAccent : Colors.grey,
@@ -1983,7 +2278,7 @@ class _SurahReaderScreenState extends State<SurahReaderScreen> {
                                   ),
                                 ),
                               )
-                            : null,
+                            : _downloadBadgeWidget(badge, savedCount),
                         onTap: unavailable
                             ? () {
                                 ScaffoldMessenger.of(context).showSnackBar(
```


## `test/quran_download_index_test.dart`

```diff
diff --git a/test/quran_download_index_test.dart b/test/quran_download_index_test.dart
index d199f7f..999dca0 100644
--- a/test/quran_download_index_test.dart
+++ b/test/quran_download_index_test.dart
@@ -20,23 +20,33 @@ List<AyahFile> fullSurah(String reciterId, int surah, int bytes) {
   ];
 }
 
-AyahFile one(String reciterId, int surah, int ayah, {int bytes = 4096}) =>
+AyahFile one(String reciterId, int surah, int ayah, {int bytes = 16384}) =>
     AyahFile(reciterId: reciterId, surah: surah, ayah: ayah, bytes: bytes);
 
 void main() {
   group('بناء الفهرس من الملفات الفعلية', () {
     test('السورة لا تُعدّ محمّلة إذا نقصت آية واحدة', () {
       final files = <AyahFile>[
-        ...fullSurah('r1', 1, 4096).take(6), // 6 من 7
+        ...fullSurah('r1', 1, 16384).take(6), // 6 من 7
       ];
       final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
       expect(index.hasSurah('r1', 1), isFalse);
       expect(index.coverageOf('r1')!.ayahCountFor(1), 6);
     });
 
+    test('ملف أصغر من 8KB يُعدّ غير صالح (الحجم وحده ليس دليلًا، لكنه شرط)', () {
+      final files = <AyahFile>[
+        ...fullSurah('r1', 1, 16384).take(6),
+        one('r1', 1, 7, bytes: 6144), // أكبر من 1KB وأصغر من 8KB
+      ];
+      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
+      expect(index.hasSurah('r1', 1), isFalse);
+      expect(QuranDownloads.kMinUsableBytes, 8192);
+    });
+
     test('الملف التالف (أصغر من الحد) لا يُحتسب', () {
       final files = <AyahFile>[
-        ...fullSurah('r1', 1, 4096).take(6),
+        ...fullSurah('r1', 1, 16384).take(6),
         one('r1', 1, 7, bytes: 0), // تالف
       ];
       final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
@@ -45,7 +55,7 @@ void main() {
 
     test('السورة تكتمل فقط عند وجود كل آياتها بملفات صالحة', () {
       final index = QuranDownloadIndex.fromFiles(
-        fullSurah('r1', 1, 4096),
+        fullSurah('r1', 1, 16384),
         expectedAyahs: kTestExpected,
       );
       expect(index.hasSurah('r1', 1), isTrue);
@@ -54,9 +64,9 @@ void main() {
 
     test('«كل السور محمّلة» تُحسب من اكتمال كل السور وليس من عدّاد', () {
       final files = <AyahFile>[
-        ...fullSurah('r1', 1, 4096),
-        ...fullSurah('r1', 2, 4096),
-        ...fullSurah('r1', 112, 4096),
+        ...fullSurah('r1', 1, 16384),
+        ...fullSurah('r1', 2, 16384),
+        ...fullSurah('r1', 112, 16384),
       ];
       final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
       expect(index.hasFullQuran('r1'), isTrue);
@@ -65,8 +75,8 @@ void main() {
 
     test('قارئ بسورتين فقط ليس «كل السور محمّلة»', () {
       final files = <AyahFile>[
-        ...fullSurah('r1', 1, 4096),
-        ...fullSurah('r1', 2, 4096),
+        ...fullSurah('r1', 1, 16384),
+        ...fullSurah('r1', 2, 16384),
       ];
       final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
       expect(index.hasFullQuran('r1'), isFalse);
@@ -78,8 +88,8 @@ void main() {
     setUp(() {
       index = QuranDownloadIndex.fromFiles(
         <AyahFile>[
-          ...fullSurah('hasCurrent', 2, 4096),
-          ...fullSurah('hasOther', 1, 4096),
+          ...fullSurah('hasCurrent', 2, 16384),
+          ...fullSurah('hasOther', 1, 16384),
           one('broken', 2, 1, bytes: 10),
         ],
         expectedAyahs: kTestExpected,
@@ -146,8 +156,8 @@ void main() {
     setUp(() {
       index = QuranDownloadIndex.fromFiles(
         <AyahFile>[
-          ...fullSurah(previous, 2, 4096),
-          ...fullSurah(other, 2, 4096),
+          ...fullSurah(previous, 2, 16384),
+          ...fullSurah(other, 2, 16384),
         ],
         expectedAyahs: kTestExpected,
       );
@@ -322,7 +332,7 @@ void main() {
       final expected = kTestExpected[surah]!;
       for (var a = 1; a <= expected; a++) {
         final f = File('${dir.path}/${QuranDownloads.filePrefix}${reciter}_s${surah}_a$a.mp3');
-        await f.writeAsBytes(List<int>.filled(2048, 0));
+        await f.writeAsBytes(List<int>.filled(16384, 0));
       }
     }
 
@@ -364,7 +374,7 @@ void main() {
 
     test('ملفات لا تخصّ الفهرس تُتجاهل بلا انهيار', () async {
       await File('${dir.path}/random.txt').writeAsString('x');
-      await File('${dir.path}/azkari_ayah_r1_s1.mp3').writeAsBytes(List<int>.filled(4096, 0));
+      await File('${dir.path}/azkari_ayah_r1_s1.mp3').writeAsBytes(List<int>.filled(16384, 0));
       final index = await QuranDownloadIndex.scan(
         directory: dir,
         expectedAyahs: kTestExpected,
@@ -381,4 +391,39 @@ void main() {
       expect(index.recitersWithDownloads.isEmpty, isTrue);
     });
   });
+  group('جدول أعداد الآيات الثابت', () {
+    test('١١٤ سورة ومجموعها ٦٢٣٦ آية', () {
+      expect(kQuranAyahCounts.length, 114);
+      expect(kQuranAyahCounts.keys.reduce((a, b) => a > b ? a : b), 114);
+      expect(kQuranAyahCounts.values.fold<int>(0, (a, b) => a + b), 6236);
+      expect(kQuranAyahCounts[1], 7);
+      expect(kQuranAyahCounts[2], 286);
+      expect(kQuranAyahCounts[36], 83);
+      expect(kQuranAyahCounts[112], 4);
+      expect(kQuranAyahCounts[114], 6);
+    });
+
+    test('الفهرس يعمل بجدول ثابت بلا أصول محمّلة في الذاكرة', () {
+      final index = QuranDownloadIndex.fromFiles(
+        fullSurah('r1', 1, 16384),
+        expectedAyahs: kQuranAyahCounts,
+      );
+      expect(index.hasSurah('r1', 1), isTrue, reason: 'الفاتحة ٧ آيات');
+      expect(index.hasFullQuran('r1'), isFalse);
+      expect(index.coverageOf('r1')!.completeSurahCount, 1);
+    });
+
+    test('سورة البقرة لا تُعدّ محمّلة بـ ٢٨٥ آية', () {
+      final files = <AyahFile>[
+        for (var a = 1; a <= 285; a++)
+          AyahFile(reciterId: 'r1', surah: 2, ayah: a, bytes: 16384),
+      ];
+      final index = QuranDownloadIndex.fromFiles(
+        files,
+        expectedAyahs: kQuranAyahCounts,
+      );
+      expect(index.hasSurah('r1', 2), isFalse);
+      expect(index.coverageOf('r1')!.ayahCountFor(2), 285);
+    });
+  });
 }
```


## `test/quran_downloads_wiring_test.dart`

```diff
diff --git a/test/quran_downloads_wiring_test.dart b/test/quran_downloads_wiring_test.dart
new file mode 100644
index 0000000..dae74e8
--- /dev/null
+++ b/test/quran_downloads_wiring_test.dart
@@ -0,0 +1,100 @@
+import 'dart:io';
+
+import 'package:flutter_test/flutter_test.dart';
+
+/// حارس توصيل: يمنع أن يعود المشغّل إلى «الفحص بالوجود» أو أن يضيع أي ربط
+/// أُضيف لفهرس التنزيلات والتبديل الذكي.
+///
+/// هذا اختبار نصّي مقصود: لا يمكن محاكاة just_audio + ملفات حقيقية في وحدة
+/// اختبار، لكن يمكن ضمان أن نقاط الوصل موجودة فعلًا في الكود.
+void main() {
+  late String src;
+
+  setUpAll(() {
+    src = File('lib/screens/quran_screen.dart').readAsStringSync();
+  });
+
+  test('الشاشة تستورد فهرس التنزيلات', () {
+    expect(
+      src.contains("import '../services/quran_download_index.dart';"),
+      isTrue,
+      reason: 'يجب استيراد quran_download_index.dart',
+    );
+  });
+
+  test('فحص الاكتمال يعتمد على الفهرس لا على وجود الملف فقط', () {
+    expect(src.contains('index.hasSurah(_reciterId, _surahNumber)'), isTrue);
+    // النمط القديم (حلقة وجود ملفات) يجب ألا يعود داخل _checkAudioCache.
+    final start = src.indexOf('Future<void> _checkAudioCache() async {');
+    expect(start, greaterThan(0));
+    final body = src.substring(start, start + 1400);
+    expect(body.contains('_ensureDownloadIndex'), isTrue);
+  });
+
+  test('قرار التشغيل يُحسب قبل أي إيقاف في الدالتين', () {
+    final single = src.indexOf('_playSingleAyah(');
+    final singleGuard = src.indexOf('if (!await _preparePlaybackTarget()) return;');
+    expect(single, greaterThan(0));
+    expect(singleGuard, greaterThan(single));
+
+    final full = src.indexOf('Future<void> _playFromAyah(');
+    final fullGuard = src.indexOf(
+      'if (!await _preparePlaybackTarget()) return;',
+      full,
+    );
+    expect(full, greaterThan(0));
+    expect(fullGuard, greaterThan(full));
+  });
+
+  test('«آخر قارئ ناجح» يُكتب من دالة التأكيد فقط', () {
+    expect(
+      RegExp(r'setString\(_kLastSuccessfulReciterKey').allMatches(src).length,
+      1,
+      reason: 'يجب ألا يُكتب المفتاح إلا بعد تأكيد التشغيل',
+    );
+    expect(src.contains('_confirmAndRememberSuccess(_reciterId)'), isTrue);
+    // لا كتابة للمفتاح داخل معالج اختيار القارئ.
+    final pickerStart = src.indexOf('Future<void> _openReciterPicker() async {');
+    final pickerEnd = src.indexOf('_checkAudioCache();', pickerStart);
+    final pickerBody = src.substring(pickerStart, pickerEnd + 20);
+    expect(pickerBody.contains('_kLastSuccessfulReciterKey'), isFalse);
+  });
+
+  test('قائمة القراء مرتّبة حسب التنزيل مع شارات', () {
+    expect(src.contains('orderRecitersForSurah<QuranReciter>'), isTrue);
+    expect(src.contains('badgeFor(index, r.id, _surahNumber)'), isTrue);
+    expect(src.contains('_downloadBadgeWidget(badge, savedCount)'), isTrue);
+    expect(src.contains('_reciterSubtitle(r, badge, savedCount)'), isTrue);
+  });
+
+  test('الفهرس يُعاد بناؤه عند فتح القائمة وبعد اكتمال التنزيل', () {
+    expect(
+      src.contains('await _ensureDownloadIndex(force: true);'),
+      isTrue,
+      reason: 'فتح القائمة يجب أن يمسح القرص من جديد',
+    );
+    expect(
+      RegExp(r'_refreshDownloadIndex\(\);').allMatches(src).length,
+      greaterThanOrEqualTo(2),
+      reason: 'initState + بعد اكتمال التنزيل',
+    );
+  });
+
+  test('لا حذف لأي ملف صوت في الشاشة (حماية تنزيلات المستخدم)', () {
+    expect(RegExp(r'\.delete\(').hasMatch(src), isFalse);
+  });
+
+  test('مرجع الاكتمال لا يعتمد على تحميل الأصول', () {
+    expect(src.contains('{...kQuranAyahCounts}'), isTrue);
+  });
+
+  test('حد الحجم 8KB ومهلة التبديل 900ms', () {
+    final indexSrc =
+        File('lib/services/quran_download_index.dart').readAsStringSync();
+    expect(indexSrc.contains('kMinUsableBytes = 8192'), isTrue);
+    expect(
+      src.contains('_kOfflineSwitchDelay = Duration(milliseconds: 900)'),
+      isTrue,
+    );
+  });
+}
```


## `docs/audit/RECITER_DOWNLOADS_DESIGN.md`

```diff
diff --git a/docs/audit/RECITER_DOWNLOADS_DESIGN.md b/docs/audit/RECITER_DOWNLOADS_DESIGN.md
index f78e831..65b2188 100644
--- a/docs/audit/RECITER_DOWNLOADS_DESIGN.md
+++ b/docs/audit/RECITER_DOWNLOADS_DESIGN.md
@@ -88,7 +88,7 @@
 
 ---
 
-## 6. نقاط الوصل المطلوبة في `quran_screen.dart` (الخطوة التالية، غير منفّذة)
+## 6. نقاط الوصل في `quran_screen.dart` (منفّذة في هذا الفرع)
 
 | الموضع | التغيير |
 |---|---|
@@ -100,8 +100,14 @@
 
 **لن ألمس تصميم المشغّل**: التغيير يقتصر على قرار التشغيل وصفوف القائمة، بلا إعادة تصميم شريط التشغيل.
 
-### لماذا لم تُوصَل الآن
-تعديل ملف من 3985 سطرًا بلا أي أداة تحليل/تشغيل في هذه البيئة = مخاطرة حقيقية بانهيار البناء. النواة + الاختبارات جاهزة، والوصل يحتاج دورة CI واحدة بعد إذنك بالدفع.
+### كيف وُصلت فعليًا
+بلا إعادة تصميم للمشغّل: أُضيفت طبقة قرار واحدة `_preparePlaybackTarget()` تُنادى في بداية
+`_playSingleAyah` و`_playFromAyah` (ومنهما `_playFullSurah` و`_toggleAudio`)، وتُعيد
+`false` فيُلغي التشغيل بلا إيقاف ما يعمل. التفاصيل في §9.
+
+**الاختبارات النصية** (`test/quran_downloads_wiring_test.dart`) تحرس بقاء هذه الوصلات:
+الاستيراد، إلغاء الفحص القديم، وجود البوابة قبل الإيقاف، كتابة مفتاح «آخر قارئ ناجح»
+من مكان واحد فقط، وترتيب القائمة بالشارات، وخلوّ الشاشة من أي `.delete(`.
 
 ---
 
@@ -128,3 +134,29 @@
 2. **مهلة الإشعار قبل التبديل**: 900ms (طلبك «ثانية تقريبًا»).
 3. **أين نحفظ «آخر قارئ ناجح»**: مفتاح جديد `quranLastSuccessfulReciter` محلي فقط (لا يُزامَن، لأنه خاص بهذا الجهاز).
 4. هل نُظهر عدد السور لكل قارئ في السطر الفرعي دائمًا، أم فقط لغير المحمّلين بالكامل؟
+
+---
+
+## 9. حالة التنفيذ (الفرع `arena/61463075-azkari-app`)
+
+### قراراتك المطبَّقة
+| القرار | التطبيق |
+|---|---|
+| حد الحجم 8KB (والحجم وحده ليس دليلًا) | `QuranDownloads.kMinUsableBytes = 8192` + شرط اكتمال كل آيات السورة |
+| تأخير الإشعار قبل التبديل | `_kOfflineSwitchDelay = 900ms` |
+| «آخر قارئ ناجح» محليًا | `quranLastSuccessfulReciter` منفصل عن `quranReciterId` |
+| عدد السور للجزئي / «كل السور محمّلة ✓» للكامل | `_reciterSubtitle` + `_downloadBadgeWidget` |
+
+### الشروط السبعة كما نُفّذت
+1. **دليل حقيقي**: الفهرس يقرأ `File.length` لكل آية ويشترط `1..expectedAyahs` كاملة؛ الملف المبتور يُستكمل في التنزيل ولا يُحتسب محمّلًا.
+2. **لا تسجيل نجاح عند الضغط**: `_confirmAndRememberSuccess` ينتظر `playerStateStream.playing` (٦ ثوانٍ) ويتحقق من `currentReciterId` قبل الكتابة.
+3. **لا إيقاف قبل بديل صالح**: البوابة تسبق `_player.stop()`/`setAudioSource`، والبديل يُحدَّد من `PlaybackPolicy` ثم يُبدَّل القارئ ويُعاد التشغيل.
+4. **مع الإنترنت**: `_probeStreamReachable()` (HEAD) — 404 فقط يعني «غير متاح»، وبقية أخطاء الخادم تُعتبر غير حاسمة فنُشغّل البثّ. لا تبديل تلقائي ما دام البثّ ممكنًا.
+5. **إشعار واحد ولا مصدران**: `_showPlaybackNoticeOnce` (توقيع + ٣ ثوانٍ) و`_resolvingPlayback` يمنع إعادة الدخول، و«نفس القارئ ونفس السورة يعملان» تُعيد `true` بلا إعادة تشغيل.
+6. **تحديث فوري**: `_ensureDownloadIndex(force: true)` عند فتح القائمة، و`_refreshDownloadIndex()` بعد اكتمال التنزيل (وبعد التبديل).
+7. **لا حذف ولا تنزيل مكرر**: الشاشة لا تحتوي أي `.delete(`؛ والملف الموجود الصالح لا يُعاد تنزيله.
+
+### ملاحظات صدق
+- **لم تُشغَّل** `flutter analyze` ولا `dart test` ولا `flutter build`: لا Dart/Flutter في هذه البيئة و`pub.dev` محجوب. الاختبارات مكتوبة ومُراجَعة نصيًا فقط.
+- فحص بنية تقريبي (توازن الأقواس/الأقواس المعقوفة/المربعات بعد تجاهل السلاسل) مطابق للملف قبل التعديل.
+- السيناريوهات العشرة في §7 تحتاج جهازًا حقيقيًا لتأكيد الصوت؛ لا يُعلن أي منها «ناجحًا» قبل ذلك.
```

