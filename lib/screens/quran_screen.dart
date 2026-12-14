import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../services/khushu_service.dart';
import '../services/quran_download_index.dart';
import '../services/quran_ayah_tracker.dart';
import '../services/quran_download_engine.dart';
import '../services/quran_download_progress.dart';
import 'quran_downloads_manager_screen.dart';
import 'sha7nawy_payment_screen.dart';

class QuranReciter {
  final String id;
  final String nameAr;
  final String nameEn;
  final String everyAyahFolder;
  final int quranComId;
  /// «غير متاح مؤقتًا»: لا يوجد مصدر صوت موثوق لهذا القارئ (تحقق موثّق في
  /// docs/audit/). يبقى ظاهرًا في القائمة بوضوح ولا يُستبدل صوته بقارئ آخر.
  final bool temporarilyUnavailable;

  const QuranReciter(
      this.id, this.nameAr, this.nameEn, this.everyAyahFolder, this.quranComId,
      {this.temporarilyUnavailable = false});
}

/// يبني رابط آية واحدة من EveryAyah لقارئ معيّن.
/// مصدر واحد للحقيقة يستخدمه التشغيل والتنزيل والاختبارات، بصيغة `SSSAAA.mp3`.
String everyAyahAyahUrl(QuranReciter reciter, int surahNumber, int ayahNumber) {
  final sStr = surahNumber.toString().padLeft(3, '0');
  final aStr = ayahNumber.toString().padLeft(3, '0');
  return 'https://everyayah.com/data/${reciter.everyAyahFolder}/$sStr$aStr.mp3';
}

const List<QuranReciter> kReciters = [
  QuranReciter('ar.ibrahimakhdar', 'إبراهيم الأخضر', 'Ibrahim Al-Akhdar', 'Ibrahim_Akhdar_32kbps', 0),
  // فحص CI (docs/audit/AUDIO_PROBE.md): الإملاء الصحيح على EveryAyah هو
  // «Shaatree» لا «Shatri» — الأول 3/3 والثاني 404×3.
  QuranReciter('ar.abubakrshatri', 'أبو بكر الشاطري', 'Abu Bakr Ash-Shatri', 'Abu_Bakr_Ash-Shaatree_128kbps', 4),
  QuranReciter('ar.ahmedajamy', 'أحمد العجمي', 'Ahmed Al-Ajamy', 'Ahmed_ibn_Ali_al-Ajamy_128kbps_ketaballah.net', 0),
  QuranReciter('ar.akramalaqimy', 'أكرم العلاقمي', 'Akram Al-Alaqimy', 'Akram_AlAlaqimy_128kbps', 0),
  QuranReciter('ar.aymansowaid', 'أيمن سويد', 'Ayman Sowaid', 'Ayman_Sowaid_64kbps', 0),
  QuranReciter('ar.khalifaltunaiji', 'خليفة الطنيجي', 'Khalifa Al-Tunaiji', 'khalefa_al_tunaiji_64kbps', 0),
  QuranReciter('ar.saadalghamdi', 'سعد الغامدي', 'Saad Al-Ghamdi', 'Ghamadi_40kbps', 0),
  QuranReciter('ar.saudalshuraim', 'سعود الشريم', 'Saud Al-Shuraim', 'Saood_ash-Shuraym_128kbps', 0),
  QuranReciter('ar.sahl', 'سهل ياسين', 'Sahl Yassin', 'Sahl_Yassin_128kbps', 0),
  QuranReciter('ar.salahbudair', 'صلاح البدير', 'Salah Al-Budair', 'Salah_Al_Budair_128kbps', 0),
  QuranReciter('ar.salahbukhatir', 'صلاح بو خاطر', 'Salaah Bukhatir', 'Salaah_AbdulRahman_Bukhatir_128kbps', 0),
  QuranReciter('ar.abdulbasitmurattal', 'عبد الباسط عبد الصمد', 'Abdul Basit', 'Abdul_Basit_Murattal_192kbps', 2),
  QuranReciter('ar.abdurrahmaansudais', 'عبد الرحمن السديس', 'Abdurrahman As-Sudais', 'Abdurrahmaan_As-Sudais_192kbps', 3),
  QuranReciter('ar.abdullahbasfar', 'عبد الله بصفر', 'Abdullah Basfar', 'Abdullah_Basfar_192kbps', 0),
  QuranReciter('ar.abdullahjuhany', 'عبد الله عواد الجهني', 'Abdullah Al-Juhany', 'Abdullaah_3awwaad_Al-Juhaynee_128kbps', 0),
  QuranReciter('ar.abdullahmatroud', 'عبد الله مطرود', 'Abdullah Matroud', 'Abdullah_Matroud_128kbps', 0),
  // فحص آلي (CI): مجلد EveryAyah غير موجود بست إملاءات مختلفة، وquran.com لا
  // يحوي تسجيلًا منسوبًا لهذا القارئ ⇒ «غير متاح مؤقتًا» بلا استبدال صوته.
  QuranReciter('ar.abdulmuhsinalqasim', 'عبد المحسن القاسم', 'Abdul Muhsin Al-Qasim', 'Abdul_Muhsin_Al_Qasim_192kbps', 0,
      temporarilyUnavailable: true),
  QuranReciter('ar.hudhaify', 'علي الحذيفي', 'Ali Al-Hudhaify', 'Hudhaify_128kbps', 0),
  QuranReciter('ar.alijaber', 'علي جابر', 'Ali Jaber', 'Ali_Jaber_64kbps', 0),
  QuranReciter('ar.faresabbad', 'فارس عباد', 'Fares Abbad', 'Fares_Abbad_64kbps', 0),
  QuranReciter('ar.mahermuaiqly', 'ماهر المعيقلي', 'Maher Al-Muaiqly', 'MaherAlMuaiqly128kbps', 10),
  QuranReciter('ar.muhammadayyub', 'محمد أيوب', 'Muhammad Ayyub', 'Muhammad_Ayyoub_128kbps', 0),
  QuranReciter('ar.muhammadjibreel', 'محمد جبريل', 'Muhammad Jibreel', 'Muhammad_Jibreel_128kbps', 0),
  QuranReciter('ar.minshawi', 'محمد صديق المنشاوي', 'Muhammad Al-Minshawi', 'Minshawy_Murattal_128kbps', 9),
  QuranReciter('ar.muhammadtablawi', 'محمد محمود الطبلاوي', 'Muhammad Al-Tablawi', 'Mohammad_al_Tablaway_128kbps', 0),
  QuranReciter('ar.husary', 'محمود خليل الحصري', 'Mahmoud Al-Husary', 'Husary_128kbps', 6),
  QuranReciter('ar.mahmoudbanna', 'محمود علي البنا', 'Mahmoud Ali Al-Banna', 'mahmoud_ali_al_banna_32kbps', 0),
  QuranReciter('ar.alafasy', 'مشاري راشد العفاسي', 'Mishary Alafasy', 'Alafasy_128kbps', 7),
  // فحص آلي (CI): المجلد موجود لكنه ناقص (سورة يس والكهف: 404)، وquran.com لا
  // يحوي تسجيلًا منسوبًا له ⇒ «غير متاح مؤقتًا» حفاظًا على دقة النسبة.
  QuranReciter('ar.mustafaismail', 'مصطفى إسماعيل', 'Mustafa Ismail', 'Mustafa_Ismail_48kbps', 0,
      temporarilyUnavailable: true),
  QuranReciter('ar.nasseralqatami', 'ناصر القطامي', 'Nasser Al-Qatami', 'Nasser_Alqatami_128kbps', 0),
  QuranReciter('ar.haniarrifai', 'هاني الرفاعي', 'Hani Ar-Rifai', 'Hani_Rifai_192kbps', 5),
  QuranReciter('ar.yasseraldossari', 'ياسر الدوسري', 'Yasser Al-Dosari', 'Yasser_Ad-Dussary_128kbps', 0),
  // فحص آلي (CI): 9 إملاءات للمجلد × 3 آيات × 3 تشغيلات = 404 في كلها
  // (docs/audit/reciter_deep_probe.json) ⇒ «غير متاح مؤقتًا» بلا استبدال.
  QuranReciter('ar.yassinaljazaery', 'ياسين الجزائري', 'Yassin Al-Jazaery', 'Yassin_Al_Jazaery_64kbps', 0,
      temporarilyUnavailable: true),
];


String transliterateQuranWord(String rawWord, {bool turkish = false}) {
  // Strip Quranic stop/waqf symbols
  final w = rawWord
      .replaceAll(RegExp(r'[\u06D6-\u06ED\u0640]'), '')
      .trim();
  if (w.isEmpty) return '';

  final bare = w
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
      .replaceAll('ٱ', 'ا');

  // Exact common Quranic words for natural reading
  const exactCommon = {
'بسم': 'bism',
'الله': 'Allahi',
'لله': 'lillahi',
'الرحمن': 'ar-Rahmani',
'الرحيم': 'ar-Rahimi',
'الحمد': 'al-hamdu',
'رب': 'Rabbi',
'العالمين': 'al-alamin',
'مالك': 'Maliki',
'ملك': 'Maliki',
'يوم': 'yawmi',
'الدين': 'ad-din',
'اياك': 'iyyaka',
'نعبد': 'na’budu',
'نستعين': 'nasta’in',
'اهدنا': 'ihdina',
'الصراط': 'as-sirata',
'المستقيم': 'al-mustaqim',
'صراط': 'sirata',
'الذين': 'alladhina',
'انعمت': 'an’amta',
'عليهم': 'alayhim',
'غير': 'ghayri',
'المغضوب': 'al-maghdubi',
'ولا': 'wa la',
'الضالين': 'ad-dallin',
'الم': 'Alif-Lam-Mim',
'قل': 'qul',
'هو': 'Huwa',
'احد': 'Ahad',
'الصمد': 'as-Samad',
  };
  if (exactCommon.containsKey(bare)) {
    final res = exactCommon[bare]!;
    if (turkish) {
      return res
          .replaceAll('dh', 'z')
          .replaceAll('sh', 'ş')
          .replaceAll('gh', 'ğ')
          .replaceAll('th', 's')
          .replaceAll('wa la', 've la')
          .replaceAll('al-', 'el-').replaceAll('an’amta', 'en’amte');
    }
    return res;
  }

  final Map<String, String> cons = turkish
      ? const {
'ب': 'b', 'ت': 't', 'ث': 's', 'ج': 'c', 'ح': 'h', 'خ': 'h',
'د': 'd', 'ذ': 'z', 'ر': 'r', 'ز': 'z', 'س': 's', 'ش': 'ş',
'ص': 's', 'ض': 'd', 'ط': 't', 'ظ': 'z', 'ع': 'a', 'غ': 'ğ',
'ف': 'f', 'ق': 'k', 'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n',
'ه': 'h', 'ة': 'h', 'و': 'v', 'ي': 'y', 'ى': 'a', 'ء': '’',
'أ': 'e', 'إ': 'i', 'آ': 'a', 'ا': 'a', 'ٱ': 'a', 'ؤ': 'u', 'ئ': 'y',
        }
      : const {
'ب': 'b', 'ت': 't', 'ث': 'th', 'ج': 'j', 'ح': 'h', 'خ': 'kh',
'د': 'd', 'ذ': 'dh', 'ر': 'r', 'ز': 'z', 'س': 's', 'ش': 'sh',
'ص': 's', 'ض': 'd', 'ط': 't', 'ظ': 'z', 'ع': 'a', 'غ': 'gh',
'ف': 'f', 'ق': 'q', 'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n',
'ه': 'h', 'ة': 'h', 'و': 'w', 'ي': 'y', 'ى': 'a', 'ء': '’',
'أ': 'a', 'إ': 'i', 'آ': 'aa', 'ا': 'a', 'ٱ': 'a', 'ؤ': 'u', 'ئ': 'y',
        };

  final runes = w.runes.toList();
  final buf = StringBuffer();
  for (int i = 0; i < runes.length; i++) {
    final ch = String.fromCharCode(runes[i]);
    if (ch == 'َ') {
      buf.write('a');
    } else if (ch == 'ِ') {
      buf.write('i');
    } else if (ch == 'ُ') {
      buf.write('u');
    } else if (ch == 'ً') {
      buf.write('an');
    } else if (ch == 'ٍ') {
      buf.write('in');
    } else if (ch == 'ٌ') {
      buf.write('un');
    } else if (ch == 'ٰ') {
      buf.write('a');
    } else if (ch == 'ْ' || ch == 'ّ') {
      // sukun / shadda handled softly
    } else if (cons.containsKey(ch)) {
      buf.write(cons[ch]);
    }
  }
  final out = buf.toString();
  return out.isEmpty ? bare : out;
}

String stripLeadingBasmala(int surahNumber, int ayahIndex, String text) {
  if (surahNumber == 1 || surahNumber == 9 || ayahIndex != 0) return text;
  final words = text.trim().split(RegExp(r'\s+'));
  if (words.length <= 4) return text;
  String norm(String w) => w
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
      .replaceAll('ٱ', 'ا');
  if (norm(words[0]) == 'بسم' &&
      norm(words[1]) == 'الله' &&
      (norm(words[2]) == 'الرحمن' || norm(words[2]) == 'الرحمان') &&
      norm(words[3]) == 'الرحيم') {
    return words.sublist(4).join(' ').trim();
  }
  return text;
}

const List<(String, String)> kQuranFonts = [
  ('AmiriQuran', 'عثماني (أميري)'),
  ('Lateef', 'خط لطيف'),
  ('Scheherazade', 'خط شهرزاد'),
  ('NotoKufi', 'نوتو كوفي'),
];

String fontLabelForLang(String id, String lang) {
  const enMap = {
'AmiriQuran': 'Uthmani (Amiri)',
'Lateef': 'Lateef Font',
'Scheherazade': 'Scheherazade',
'NotoKufi': 'Noto Kufi',
  };
  const trMap = {
'AmiriQuran': 'Osmani (Amiri)',
'Lateef': 'Latif Hat',
'Scheherazade': 'Şehrazat Hat',
'NotoKufi': 'Noto Kufi',
  };
  if (lang == 'tr') return trMap[id] ?? id;
  if (lang == 'en') return enMap[id] ?? id;
  return kQuranFonts.firstWhere((f) => f.$1 == id, orElse: () => kQuranFonts.first).$2;
}

String normalizeLatinForSearch(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r"[\s\-'’`.,_]"), '')
      .replaceAll('aa', 'a')
      .replaceAll('ee', 'i')
      .replaceAll('ii', 'i')
      .replaceAll('oo', 'u')
      .replaceAll('uu', 'u');
}

String normalizeArabicForSearch(String input) {
  return input
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'), '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim()
      .toLowerCase();
}

Widget buildHighlightedQuranText(
  String text,
  String query, {
  TextStyle? baseStyle,
  Color highlightColor = const Color(0xFFF59E0B),
  int maxLines = 3,
  TextDirection? textDirection,
}) {
  final q = query.trim();
  if (q.isEmpty) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textDirection: textDirection,
      style: baseStyle,
    );
  }
  final normChars = <String>[];
  final origIndices = <int>[];
  for (int i = 0; i < text.length; i++) {
    final ch = text[i];
    if (RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]').hasMatch(ch)) {
      continue;
    }
    var n = ch;
    if (n == 'أ' || n == 'إ' || n == 'آ' || n == 'ٱ') n = 'ا';
    if (n == 'ى') n = 'ي';
    if (n == 'ة') n = 'ه';
    normChars.add(n.toLowerCase());
    origIndices.add(i);
  }
  final normText = normChars.join();
  final normQ = normalizeArabicForSearch(q).toLowerCase();
  if (normQ.isEmpty) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textDirection: textDirection,
      style: baseStyle,
    );
  }
  final matchRanges = <(int, int)>[];
  int start = 0;
  while (true) {
    final idx = normText.indexOf(normQ, start);
    if (idx < 0) break;
    final origStart = origIndices[idx];
    final lastNormIdx = (idx + normQ.length - 1).clamp(0, origIndices.length - 1);
    var origEnd = origIndices[lastNormIdx] + 1;
    while (origEnd < text.length &&
        RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]').hasMatch(text[origEnd])) {
      origEnd++;
    }
    matchRanges.add((origStart, origEnd));
    start = idx + normQ.length;
  }
  if (matchRanges.isEmpty) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textDirection: textDirection,
      style: baseStyle,
    );
  }
  final spans = <TextSpan>[];
  int cursor = 0;
  for (final r in matchRanges) {
    if (r.$1 > cursor) spans.add(TextSpan(text: text.substring(cursor, r.$1)));
    spans.add(TextSpan(
      text: text.substring(r.$1, r.$2),
      style: TextStyle(
        color: highlightColor,
        fontWeight: FontWeight.bold,
        backgroundColor: highlightColor.withOpacity(0.18),
      ),
    ));
    cursor = r.$2;
  }
  if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));
  return RichText(
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    textDirection: textDirection,
    text: TextSpan(style: baseStyle, children: spans),
  );
}

class QuranDataRepository {
  static List<dynamic>? _surahs;
  static List<dynamic>? _tafsirSurahs;

  static Future<void> ensureLoaded() async {
    if (_surahs != null && _tafsirSurahs != null) return;
    final qStr = await rootBundle.loadString('assets/data/quran_uthmani.json');
    final tStr = await rootBundle.loadString('assets/data/tafsir_muyassar.json');
    final qJson = jsonDecode(qStr) as Map<String, dynamic>;
    final tJson = jsonDecode(tStr) as Map<String, dynamic>;
    _surahs = qJson['data']['surahs'] as List<dynamic>;
    _tafsirSurahs = tJson['data']['surahs'] as List<dynamic>;
  }

  static List<dynamic> get surahs => _surahs ?? [];
  static List<dynamic> get tafsirSurahs => _tafsirSurahs ?? [];
}

class QuranAudioManager {
  static final QuranAudioManager instance = QuranAudioManager._();
  QuranAudioManager._();

  final AudioPlayer player = AudioPlayer();
  int? currentSurahNumber;
  String? currentReciterId;
  String currentSurahName = '';
  String currentSurahNameEn = '';
  String currentReciterName = '';
  String currentReciterNameEn = '';
  final Map<String, String> translationsCache = {};
  Uri? cachedArtUri;
  int? playingAyahIndex;
  int playStartAyahIndex = 0;
  double ayahProgress = 0.0;
  int currentPositionMs = 0;
  // Map<"surah:ayah", List<[wordPos, startMs, endMs]>>
  final Map<String, List<List<int>>> wordSegments = {};
  final Map<String, String> exactAudioUrls = {};
}


class SpotlightStep {
  final GlobalKey targetKey;
  final String title;
  final String body;
  const SpotlightStep({
    required this.targetKey,
    required this.title,
    required this.body,
  });
}

class _SpotlightHolePainter extends CustomPainter {
  final Rect? holeRect;
  _SpotlightHolePainter(this.holeRect);

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    if (holeRect != null) {
      final rr = RRect.fromRectAndRadius(holeRect!.inflate(6), const Radius.circular(14));
      final hole = Path()..addRRect(rr);
      final combined = Path.combine(PathOperation.difference, full, hole);
      canvas.drawPath(combined, Paint()..color = Colors.black.withOpacity(0.78));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = const Color(0xFF38BDF8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    } else {
      canvas.drawPath(full, Paint()..color = Colors.black.withOpacity(0.78));
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightHolePainter oldDelegate) =>
      oldDelegate.holeRect != holeRect;
}

bool isSpotlightTourActive = false;

void showSpotlightTour(
  BuildContext context, {
  required List<SpotlightStep> steps,
  required String nextLabel,
  required String finishLabel,
  required String skipLabel,
  VoidCallback? onComplete,
}) {
  if (steps.isEmpty || isSpotlightTourActive) return;
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  isSpotlightTourActive = true;
  int idx = 0;
  OverlayEntry? entry;

  Rect? rectFor(GlobalKey k) {
    final ctx = k.currentContext;
    if (ctx == null) return null;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final pos = box.localToGlobal(Offset.zero);
    return pos & box.size;
  }

  entry = OverlayEntry(
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setOState) {
        final step = steps[idx];
        final hole = rectFor(step.targetKey);
        final mq = MediaQuery.of(ctx);
        final screenH = mq.size.height;
        final showAbove = hole != null && hole.center.dy > screenH * 0.52;
        final isLast = idx == steps.length - 1;

        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {},
                  child: CustomPaint(
                    painter: _SpotlightHolePainter(hole),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: showAbove ? null : ((hole?.bottom ?? 120) + 18).clamp(48.0, screenH - 220),
                bottom: showAbove
                    ? (screenH - hole.top + 18).clamp(48.0, screenH - 220)
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A192F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF38BDF8), width: 1.6),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0288D1).withOpacity(0.42),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0288D1).withOpacity(0.28),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
'${idx + 1} / ${steps.length}',
                              style: const TextStyle(
                                color: Color(0xFF38BDF8),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.body,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              entry?.remove();
                              isSpotlightTourActive = false;
                              onComplete?.call();
                            },
                            child: Text(skipLabel, style: const TextStyle(color: Colors.white60)),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0288D1),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            onPressed: () {
                              if (isLast) {
                                entry?.remove();
                                onComplete?.call();
                              } else {
                                setOState(() => idx += 1);
                              }
                            },
                            child: Text(isLast ? finishLabel : nextLabel),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
  overlay.insert(entry);
}

class QuranHomeScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final bool isDarkMode;
  final bool isEnglish;
  final String appLang;
  final double fontScale;
  final VoidCallback? onSurahCompleted;

  const QuranHomeScreen({
    super.key,
    required this.prefs,
    required this.isDarkMode,
    required this.isEnglish,
    this.appLang = 'ar',
    required this.fontScale,
    this.onSurahCompleted,
  });

  @override
  State<QuranHomeScreen> createState() => _QuranHomeScreenState();
}

class _QuranHomeScreenState extends State<QuranHomeScreen> {
  bool _loading = true;
  String _search = '';
  String _ayahSearch = '';
  final TextEditingController _surahSearchCtrl = TextEditingController();
  final TextEditingController _ayahSearchCtrl = TextEditingController();
  bool _downloadingAll = false;
  int _downloadDoneCount = 0;
  final GlobalKey _surahsTabKey = GlobalKey();
  final GlobalKey _juzTabKey = GlobalKey();
  final GlobalKey _ayahsTabKey = GlobalKey();

  String tr(String ar, String en, [String? trText]) {
    if (widget.appLang == 'tr') return trText ?? _kQuranEnToTr[en] ?? en;
    if (widget.appLang == 'en' || widget.isEnglish) return en;
    return ar;
  }

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    try {
      await QuranDataRepository.ensureLoaded();
    } catch (_) {}
    if (!mounted) return;
    setState(() => _loading = false);
    if (!(widget.prefs.getBool('seenQuranHomeTour') ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.prefs.setBool('seenQuranHomeTour', true);
        showSpotlightTour(
          context,
          nextLabel: tr('التالي', 'Next', 'İleri'),
          finishLabel: tr('تم', 'Done', 'Tamam'),
          skipLabel: tr('تخطي', 'Skip', 'Atla'),
          steps: [
            SpotlightStep(
              targetKey: _surahsTabKey,
              title: tr('السور (114)', 'Surahs (114)', 'Sureler (114)'),
              body: tr('تصفح جميع سور القرآن الكريم أو ابحث بالاسم.', 'Browse all 114 Surahs or search by name.', 'Tüm 114 sureye göz atın veya arayın.'),
            ),
            SpotlightStep(
              targetKey: _juzTabKey,
              title: tr('الأجزاء (30)', 'Juz (30)', 'Cüzler (30)'),
              body: tr('انتقل مباشرة إلى أي جزء أو حزب لمتابعة وردك.', 'Jump directly to any Juz to continue reading.', 'Okumaya devam etmek için doğrudan cüze gidin.'),
            ),
            SpotlightStep(
              targetKey: _ayahsTabKey,
              title: tr('البحث في الآيات', 'Search Ayahs', 'Ayet Ara'),
              body: tr('ابحث عن أي آية بكلمة منها أو برقمها مثل 2:255 للوصول إليها فوراً.', 'Search any Ayah by word or reference like 2:255 to jump straight to it.', 'Herhangi bir ayeti kelimeyle veya 2:255 gibi numarayla arayın.'),
            ),
          ],
        );
      });
    }
  }

  Future<void> _downloadAllSurahsForReciter() async {
    if (_downloadingAll) return;
    final reciterId = widget.prefs.getString('quranReciterId') ?? 'ar.hudhaify';
    setState(() {
      _downloadingAll = true;
      _downloadDoneCount = 0;
    });
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/quran_audio/$reciterId');
    if (!await folder.exists()) await folder.create(recursive: true);

    final reciter = kReciters.firstWhere((r) => r.id == reciterId, orElse: () => kReciters.first);
    for (int s = 1; s <= 114; s++) {
      if (!_downloadingAll || !mounted) break;
      // لا نزاحم تنزيلًا جاريًا لنفس السورة من شاشة التلاوة.
      if (!QuranDownloadLock.tryAcquire(reciterId, s)) continue;
      final surahMap = QuranDataRepository.surahs.firstWhere((e) => e['number'] == s, orElse: () => null);
      if (surahMap != null) {
        final ayahs = (surahMap['ayahs'] as List<dynamic>?) ?? [];
        final docDir = await getApplicationDocumentsDirectory();
        for (final a in ayahs) {
          if (!_downloadingAll || !mounted) break;
          final aNum = (a['numberInSurah'] as int?) ?? 1;
          final f = File('${docDir.path}/azkari_ayah_${reciterId}_s${s}_a$aNum.mp3');
          if (!await f.exists()) {
            try {
              final url = everyAyahAyahUrl(reciter, s, aNum);
              final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 25));
              if (res.statusCode == 200 && res.bodyBytes.isNotEmpty) {
                await f.writeAsBytes(res.bodyBytes);
              }
            } catch (_) {}
          }
        }
      }
      QuranDownloadLock.release(reciterId, s);
      if (mounted) setState(() => _downloadDoneCount = s);
    }
    if (mounted) setState(() => _downloadingAll = false);
  }

  List<Map<String, dynamic>> _buildJuzSummary() {
    final Map<int, Set<int>> juzSurahs = {};
    final Map<int, Set<int>> juzHizbs = {};
    final Map<int, (int, int)> juzFirstAyah = {};

    for (final s in QuranDataRepository.surahs) {
      final sNum = s['number'] as int;
      final ayahs = s['ayahs'] as List<dynamic>;
      for (final a in ayahs) {
        final juz = a['juz'] as int;
        final hizbQuarter = a['hizbQuarter'] as int? ?? 1;
        final hizb = ((hizbQuarter - 1) ~/ 4) + 1;
        juzSurahs.putIfAbsent(juz, () => {}).add(sNum);
        juzHizbs.putIfAbsent(juz, () => {}).add(hizb);
        juzFirstAyah.putIfAbsent(juz, () => (sNum, a['numberInSurah'] as int));
      }
    }

    return List.generate(30, (i) {
      final j = i + 1;
      return {
'juz': j,
'surahCount': juzSurahs[j]?.length ?? 0,
'hizbCount': juzHizbs[j]?.length ?? 2,
'firstSurah': juzFirstAyah[j]?.$1 ?? 1,
'firstAyah': juzFirstAyah[j]?.$2 ?? 1,
      };
    });
  }

  /// إغلاق البحث وتصفير حالته تمامًا.
  void _closeQuranSearch() {
    FocusScope.of(context).unfocus();
    if (_surahSearchCtrl.text.isNotEmpty) _surahSearchCtrl.clear();
    if (_ayahSearchCtrl.text.isNotEmpty) _ayahSearchCtrl.clear();
    if (_search.isNotEmpty || _ayahSearch.isNotEmpty) {
      setState(() {
        _search = '';
        _ayahSearch = '';
      });
    }
  }

  void _openSurah(int surahNumber, {int? jumpToAyah}) {
    // اختيار نتيجة يُغلق طبقة النتائج، فلا تبقى عالقة عند العودة.
    _closeQuranSearch();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SurahReaderScreen(
          initialSurahNumber: surahNumber,
          prefs: widget.prefs,
          isDarkMode: widget.isDarkMode,
          isEnglish: widget.isEnglish,
          appLang: widget.appLang,
          initialFontScale: widget.fontScale,
          jumpToAyah: jumpToAyah,
          onSurahCompleted: widget.onSurahCompleted,
        ),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  void dispose() {
    _surahSearchCtrl.dispose();
    _ayahSearchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lastSurah = widget.prefs.getInt('lastQuranSurah');
    final lastAyah = widget.prefs.getInt('lastQuranAyah');
    final lastName = widget.prefs.getString('lastQuranSurahName') ?? '';
    final bookmarkedSurahs =
        widget.prefs.getStringList('bookmarkedSurahs') ?? [];

    final normQuery = normalizeArabicForSearch(_search);
    final normLat = normalizeLatinForSearch(_search);
    final surahs = QuranDataRepository.surahs.where((s) {
      if (_search.trim().isEmpty) return true;
      final name = normalizeArabicForSearch((s['name'] ?? '').toString());
      final en = normalizeLatinForSearch((s['englishName'] ?? '').toString());
      final enTr = normalizeLatinForSearch((s['englishNameTranslation'] ?? '').toString());
      return (normQuery.isNotEmpty && name.contains(normQuery)) ||
          (normLat.isNotEmpty && (en.contains(normLat) || enTr.contains(normLat))) ||
          s['number'].toString() == _search.trim();
    }).toList();

    final juzList = _loading ? <Map<String, dynamic>>[] : _buildJuzSummary();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('القرآن الكريم (بدون نت)', 'Noble Quran (Offline)', 'Kur’an-ı Kerim (Çevrimdışı)')),
          actions: [
          IconButton(
            tooltip: tr('الانتقال للعلامة المرجعية', 'Go to Bookmark'),
            onPressed: () {
              final bSurah = widget.prefs.getInt('lastQuranSurah');
              final bAyah = widget.prefs.getInt('lastQuranAyah');
              if (bSurah == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(tr('لا توجد علامة مرجعية محفوظة بعد', 'No bookmark saved yet')),
                  ),
                );
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SurahReaderScreen(
                    prefs: widget.prefs,
                    initialSurahNumber: bSurah,
                    isEnglish: widget.isEnglish,
                    appLang: widget.appLang,
                    isDarkMode: widget.isDarkMode,
                    initialFontScale: widget.fontScale,
                    jumpToAyah: bAyah,
                    onSurahCompleted: widget.onSurahCompleted,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.bookmark_rounded, color: Colors.amber),
          ),

            IconButton(
              key: const ValueKey('open-downloads-manager'),
              tooltip: tr('إدارة التنزيلات', 'Manage downloads', 'İndirmeleri yönet'),
              onPressed: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => QuranDownloadsManagerScreen(
                          prefs: widget.prefs,
                          appLang: widget.appLang,
                          isDarkMode: widget.isDarkMode,
                          isEnglish: widget.isEnglish,
                          fontScale: widget.fontScale,
                          onChanged: () {},
                        ),
                      ),
                    )
                    .then((_) {
                  if (mounted) setState(() {});
                });
              },
              icon: const Icon(Icons.folder_open_rounded),
            ),
            IconButton(
              tooltip: tr('تحميل التلاوات بدون نت', 'Download Audio Offline'),
              onPressed: _downloadingAll
                  ? () => setState(() => _downloadingAll = false)
                  : () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dCtx) => AlertDialog(
                          title: Text(tr('تحميل القرآن كاملاً', 'Download Full Quran Audio', 'Tüm Kur’an Seslerini İndir')),
                          content: Text(tr(
'سيتم تحميل التلاوات للاستماع بدون إنترنت.\nالحجم التقريبي للمصحف كاملاً: ~750 ميجابايت (يمكنك الإيقاف في أي وقت).',
'Audio files will be saved for offline listening.\nEstimated total size: ~750 MB (you can stop anytime).',
'Sesler çevrimdışı dinleme için indirilecek.\nTahmini toplam boyut: ~750 MB (istediğiniz zaman durdurabilirsiniz).',
                          )),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dCtx, false),
                              child: Text(tr('إلغاء', 'Cancel', 'İptal')),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(dCtx, true),
                              child: Text(tr('بدء التحميل', 'Start Download', 'İndirmeyi Başlat')),
                            ),
                          ],
                        ),
                      );
                      if (ok == true) _downloadAllSurahsForReciter();
                    },
              icon: Icon(
                _downloadingAll
                    ? Icons.stop_circle_rounded
                    : Icons.cloud_download_rounded,
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(key: _surahsTabKey, text: tr('السور (114)', 'Surahs (114)', 'Sureler (114)')),
              Tab(key: _juzTabKey, text: tr('الأجزاء (30)', 'Juz (30)', 'Cüzler (30)')),
              Tab(key: _ayahsTabKey, text: tr('الآيات', 'Ayahs', 'Ayetler')),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (_downloadingAll)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Column(
                        children: [
                          LinearProgressIndicator(
                            value: _downloadDoneCount / 114.0,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tr('جاري تحميل السور للاستماع بدون نت: $_downloadDoneCount / 114',
'Downloading Surahs offline: $_downloadDoneCount / 114'),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  if (lastSurah != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () =>
                            _openSurah(lastSurah, jumpToAyah: lastAyah),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0D47A1), Color(0xFF0288D1)],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.bookmark_rounded,
                                  color: Colors.amber),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  tr(
'متابعة العلامة المرجعية: $lastName (آية ${lastAyah ?? 1})',
'Resume Bookmark: $lastName (Ayah ${lastAyah ?? 1})',
                                  ),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  color: Colors.white70, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: TextField(
                                controller: _surahSearchCtrl,
                                onChanged: (v) => setState(() => _search = v),
                                decoration: InputDecoration(
                                  hintText: tr('ابحث باسم السورة (بدون تشكيل)...', 'Search Surah...', 'Sure ara...'),
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  suffixIcon: _search.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: tr('إغلاق البحث', 'Close search', 'Aramayı kapat'),
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: _closeQuranSearch,
                                        ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                itemCount: surahs.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (ctx, i) {
                                  final s = surahs[i];
                                  final num = s['number'] as int;
                                  final ayahs =
                                      (s['ayahs'] as List<dynamic>).length;
                                  final revType = s['revelationType'] == 'Meccan'
                                      ? tr('مكية', 'Meccan', 'Mekki')
                                      : tr('مدنية', 'Medinan', 'Medeni');
                                  final isBookmarked = bookmarkedSurahs
                                      .contains(num.toString());
                                  return ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: const Color(0xFF0D47A1)
                                          .withOpacity(0.18),
                                      child: Text('$num',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                    ),
                                    title: buildHighlightedQuranText(
                                      (s['name'] ?? '').toString(),
                                      _search,
                                      textDirection: TextDirection.rtl,
                                      baseStyle: TextStyle(
                                        fontFamily: 'AmiriQuran',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 19,
                                        color: Theme.of(context).textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                    subtitle: Text(
                                      widget.appLang != 'ar'
                                          ? '${s['englishName'] ?? ''} • $revType • $ayahs ${tr("آية", "Ayahs", "Ayet")}'
                                          : '$revType • $ayahs ${tr("آية", "Ayahs", "Ayet")}',
                                    ),
                                    trailing: Icon(
                                      isBookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.arrow_forward_ios_rounded,
                                      color: isBookmarked
                                          ? Colors.amber
                                          : Colors.grey,
                                      size: isBookmarked ? 24 : 16,
                                    ),
                                    onTap: () => _openSurah(num),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: juzList.length,
                          itemBuilder: (ctx, i) {
                            final j = juzList[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      const Color(0xFF0288D1).withOpacity(0.2),
                                  child: Text('${j['juz']}'),
                                ),
                                title: Text(
                                  tr('الجزء ${j['juz']}', 'Juz ${j['juz']}'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                subtitle: Text(
                                  tr(
'عدد السور: ${j['surahCount']} • الأحزاب: ${j['hizbCount']}',
'Surahs: ${j['surahCount']} • Hizbs: ${j['hizbCount']}',
                                  ),
                                ),
                                trailing: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16),
                                onTap: () => _openSurah(
                                  j['firstSurah'] as int,
                                  jumpToAyah: j['firstAyah'] as int,
                                ),
                              ),
                            );
                          },
                        ),
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                              child: TextField(
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  hintText: tr(
'ابحث عن آية (مثال: الله نور السماوات أو 2:255)...',
'Search Ayah (e.g. Arabic word or 2:255)...',
'Ayet ara (ör. Arapça kelime veya 2:255)...',
                                  ),
                                  suffixIcon: _ayahSearch.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: tr('إغلاق البحث', 'Close search', 'Aramayı kapat'),
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: _closeQuranSearch,
                                        ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  isDense: true,
                                ),
                                controller: _ayahSearchCtrl,
                                onChanged: (v) => setState(() => _ayahSearch = v),
                              ),
                            ),
                            Expanded(
                              child: Builder(
                                builder: (ctx) {
                                  final rawQ = _ayahSearch.trim();
                                  final normAyahQ = normalizeArabicForSearch(rawQ);
                                  if (rawQ.isEmpty || (normAyahQ.length < 2 && !rawQ.contains(':'))) {
                                    return Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.manage_search_rounded, size: 52, color: Color(0xFF38BDF8)),
                                            const SizedBox(height: 12),
                                            Text(
                                              tr(
'اكتب كلمة من الآية أو رقمها (مثل 2:255) للبحث المباشر',
'Type a word from an Ayah or reference (like 2:255) to search',
'Doğrudan aramak için ayetten bir kelime veya 2:255 yazın',
                                              ),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(color: Colors.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }

                                  final matches = <Map<String, dynamic>>[];
                                  final refMatch = RegExp(r'^(\d+):(\d+)$').firstMatch(rawQ);
                                  if (refMatch != null) {
                                    final sTarget = int.tryParse(refMatch.group(1)!);
                                    final aTarget = int.tryParse(refMatch.group(2)!);
                                    for (final s in QuranDataRepository.surahs) {
                                      if (s['number'] == sTarget) {
                                        final ayahsList = (s['ayahs'] as List<dynamic>);
                                        for (final a in ayahsList) {
                                          if (a['numberInSurah'] == aTarget) {
                                            matches.add({
'surahNum': sTarget,
'surahName': s['name'],
'surahEn': s['englishName'],
'ayahNum': aTarget,
'text': a['text'],
                                            });
                                            break;
                                          }
                                        }
                                        break;
                                      }
                                    }
                                  } else {
                                    for (final s in QuranDataRepository.surahs) {
                                      final sNum = s['number'] as int;
                                      final ayahsList = s['ayahs'] as List<dynamic>;
                                      for (final a in ayahsList) {
                                        final aText = (a['text'] ?? '').toString();
                                        if (normalizeArabicForSearch(aText).contains(normAyahQ)) {
                                          matches.add({
'surahNum': sNum,
'surahName': s['name'],
'surahEn': s['englishName'],
'ayahNum': a['numberInSurah'],
'text': aText,
                                          });
                                          if (matches.length >= 60) break;
                                        }
                                      }
                                      if (matches.length >= 60) break;
                                    }
                                  }

                                  if (matches.isEmpty) {
                                    return Center(
                                      child: Text(tr('لم يتم العثور على آيات مطابقة', 'No matching Ayahs found', 'Eşleşen ayet bulunamadı')),
                                    );
                                  }

                                  return ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                                    itemCount: matches.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1),
                                    itemBuilder: (_, idx) {
                                      final item = matches[idx];
                                      return ListTile(
                                        title: buildHighlightedQuranText(
                                          (item['text'] ?? '').toString(),
                                          _ayahSearch,
                                          textDirection: TextDirection.rtl,
                                          maxLines: 3,
                                          baseStyle: TextStyle(
                                            fontFamily: 'AmiriQuran',
                                            fontSize: 17,
                                            height: 1.7,
                                            color: Theme.of(context).textTheme.bodyLarge?.color,
                                          ),
                                        ),
                                        subtitle: Text(
'${widget.appLang == 'ar' ? item['surahName'] : item['surahEn']} • ${tr('الآية', 'Ayah', 'Ayet')} ${item['ayahNum']}',
                                          style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12),
                                        ),
                                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                                        onTap: () => _openSurah(
                                          item['surahNum'] as int,
                                          jumpToAyah: item['ayahNum'] as int,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class SurahReaderScreen extends StatefulWidget {
  final int initialSurahNumber;
  final SharedPreferences prefs;
  final bool isDarkMode;
  final bool isEnglish;
  final String appLang;
  final double initialFontScale;
  final int? jumpToAyah;
  final bool flashSurahHeader;
  final VoidCallback? onSurahCompleted;

  /// يبدأ التشغيل بعد فتح الشاشة (يُستخدم من «تشغيل الآن» في مدير التنزيلات
  /// فقط؛ الفتح العادي لا يشغّل شيئًا).
  final bool startPlayback;

  const SurahReaderScreen({
    super.key,
    required this.initialSurahNumber,
    required this.prefs,
    required this.isDarkMode,
    required this.isEnglish,
    this.appLang = 'ar',
    required this.initialFontScale,
    this.jumpToAyah,
    this.flashSurahHeader = false,
    this.onSurahCompleted,
    this.startPlayback = false,
  });

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  late int _surahNumber;
  late double _fontScale;
  late String _fontFamily;
  late bool _tajweedColors;
  late String _reciterId;
  bool _focusDimMode = false;

  AudioPlayer get _player => QuranAudioManager.instance.player;
  bool _isPlaying = false;
  bool _showTranslitBar = false;
  int _syncOffsetMs = 0;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _translitScrollCtrl = ScrollController();
  final GlobalKey _tajweedHelpKey = GlobalKey();
  final GlobalKey _surahSettingsKey = GlobalKey();
  final GlobalKey _playerBarKey = GlobalKey();
  // ─── تتبّع الآية: مرجع واحد داخل هذه الشاشة، لا حالة عامة مشتركة ──────
  // كان المؤشّر فهرسًا عامًّا في `QuranAudioManager` تُكتب فيه كل شاشة قارئ
  // (وشاشات سابقة ما زالت في المكدّس)، فيتحرك إلى آية ليست هي المسموعة.
  final AyahTracker _tracker = AyahTracker();

  /// رقم الآية داخل السورة (`numberInSurah`) للآية التي تُسمَع الآن.
  /// لا شيء آخر يكتب على المؤشّر: لا التمرير ولا فهرس القائمة.
  int? get _activeAyahNumber =>
      _tracker.activeSurah == _surahNumber ? _tracker.activeAyahNumber : null;

  int? get _playingAyahIndex => _indexOfAyahNumber(_activeAyahNumber);
  double get _ayahProgress => QuranAudioManager.instance.ayahProgress;
  set _ayahProgress(double v) => QuranAudioManager.instance.ayahProgress = v;
  int? _flashAyahNum;
  bool _flashVisible = false;
  Timer? _flashTimer;
  final Map<int, GlobalKey> _ayahKeys = {};
  StreamSubscription<int?>? _idxSub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<PlayerState>? _stateSub;
  bool _isDownloadingAudio = false;
  bool _audioOfflineReady = false;

  /// تقدم تنزيل السورة الحالية (حقيقي من الملفات، لا مؤقت تقديري).
  ///
  /// يأتي من محرّك التنزيل المشترك، فما يبدأ هنا يظهر في مدير التنزيلات
  /// بالحالة نفسها والعكس.
  SurahDownloadProgress? _downloadProgress;
  String? _downloadStateSignature;

  // ─── فهرس تنزيلات القراء (مبني على الملفات الفعلية) ───────────────
  QuranDownloadIndex? _downloadIndex;
  String? _lastSuccessfulReciter;
  bool _resolvingPlayback = false;
  String? _lastNoticeSignature;
  DateTime _lastNoticeAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _repeatSurah = false;
  bool _autoNextSurah = true;
  bool _advancingSurah = false;

  /// جلسة «ردد واحفظ» نشطة: تمنع تماماً الانتقال التلقائي للسورة التالية
  /// الذي كان يقطع الترديد بعد الآية الأولى.
  bool _isHifzSessionActive = false;
  int _hifzSessionToken = 0;
  double _speed = 1.0;

  Timer? _sleepTimer;
  int _sleepSecondsRemaining = 0;
  bool _stopAfterSurah = false;

  String tr(String ar, String en, [String? trText]) {
    if (widget.appLang == 'tr') return trText ?? _kQuranEnToTr[en] ?? en;
    if (widget.appLang == 'en' || widget.isEnglish) return en;
    return ar;
  }

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurahNumber;
    _fontScale = widget.initialFontScale;
    _fontFamily = widget.prefs.getString('quranFontFamily') ?? 'AmiriQuran';
    _tajweedColors = widget.prefs.getBool('quranTajweedColors') ?? true;
    _reciterId = widget.prefs.getString('quranReciterId') ?? 'ar.hudhaify';
    _syncOffsetMs = widget.prefs.getInt('quranSyncOffsetMs') ?? 0;
    if (!(widget.prefs.getBool('seenSurahTour') ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.prefs.setBool('seenSurahTour', true);
        showSpotlightTour(
          context,
          nextLabel: tr('التالي', 'Next', 'İleri'),
          finishLabel: tr('تم', 'Done', 'Tamam'),
          skipLabel: tr('تخطي', 'Skip', 'Atla'),
          steps: [
            SpotlightStep(
              targetKey: _tajweedHelpKey,
              title: tr('دليل ألوان التجويد', 'Tajweed Color Guide', 'Tecvid Renk Rehberi'),
              body: tr('اضغط هنا لمعرفة معاني ألوان التجويد والتشكيل.', 'Tap here to view Tajweed color & symbol meanings.', 'Tecvid renk ve işaret anlamlarını görmek için dokunun.'),
            ),
            SpotlightStep(
              targetKey: _surahSettingsKey,
              title: tr('إعدادات السورة والقراء', 'Surah & Reciter Settings', 'Sure ve Kari Ayarları'),
              body: tr('غيّر الخط، الحجم، تزامن الكلمات بالملي ثانية، أو اختر القارئ.', 'Change font, size, millisecond word sync, or choose reciter.', 'Yazı tipini, boyutunu, milisaniye senkronunu veya kariyi değiştirin.'),
            ),
            SpotlightStep(
              targetKey: _playerBarKey,
              title: tr('مشغل التلاوة والتحميل', 'Recitation & Download Bar', 'Tilavet ve İndirme Çubuğu'),
              body: tr('شغّل التلاوة، اضبط السرعة، أو حمّل السورة للاستماع بدون نت. واضغط على أي آية للتفسير والعلامة المرجعية.', 'Play audio, adjust speed, or download offline. Tap any Ayah for explanation & bookmark.', 'Sesli dinleyin, hızı ayarlayın veya çevrimdışı indirin.'),
            ),
          ],
        );
      });
    }
    _isPlaying = _player.playing;
    _lastSuccessfulReciter =
        widget.prefs.getString(_kLastSuccessfulReciterKey);
    _ensureMediaArtUri();
    _refreshDownloadIndex();
    QuranDownloadEngine.instance.addListener(_onDownloadEngineChanged);
    _syncDownloadStateFromEngine();
    if (widget.jumpToAyah != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToAyahNumber(widget.jumpToAyah!);
      });
    } else if (widget.flashSurahHeader) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _triggerAyahFlash(1);
      });
    }
    if (widget.startPlayback) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // لا تشغيل إن لم تُحمَّل آيات السورة بعد.
        if (mounted && _ayahs.isNotEmpty) _playFullSurah();
      });
    }

    _posSub = _player.positionStream.listen((pos) {
      if (!mounted || !_isPlaying) return;
      if (QuranAudioManager.instance.currentSurahNumber != _surahNumber) return;
      QuranAudioManager.instance.currentPositionMs = pos.inMilliseconds;
      final dur = _player.duration;
      if (dur != null && dur.inMilliseconds > 0) {
        final p = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
        setState(() => _ayahProgress = p);
      }
    });

    _stateSub = _player.playerStateStream.listen((state) async {
      if (!mounted) return;
      final wentIdle = state.processingState == ProcessingState.idle;
      setState(() {
        _isPlaying = state.playing;
        if (wentIdle) _ayahProgress = 0.0;
      });
      // أثناء جلسة «ردد واحفظ» لا نُنفّذ الانتقال التلقائي للسورة التالية:
      // انتهاء صوت الآية الواحدة ليس نهاية السورة.
      // لا نتعامل مع «انتهاء» تشغيل يخصّ سورة/قارئًا آخر: شاشات قرآنية أخرى
      // قد تكون في المكدّس وتستمع لنفس المشغّل الواحد.
      final ownsPlayer =
          QuranAudioManager.instance.currentSurahNumber == _surahNumber &&
              QuranAudioManager.instance.currentReciterId == _reciterId;
      if (state.processingState == ProcessingState.completed &&
          ownsPlayer &&
          !_advancingSurah &&
          !_isHifzSessionActive) {
        _advancingSurah = true;
        try {
          widget.onSurahCompleted?.call();
          if (_stopAfterSurah) {
            _cancelSleepTimer();
            _cancelTracking();
            return;
          }
          if (_repeatSurah) {
            _tracker.expectIndex(0);
            await _player.seek(Duration.zero, index: 0);
            await _player.play();
          } else if (_autoNextSurah && _surahNumber < 114) {
            await _player.stop();
            if (!mounted) return;
            _cancelTracking();
            setState(() {
              _surahNumber += 1;
              _ayahProgress = 0.0;
            });
            await _checkAudioCache();
            await _playFromAyah(0);
            _scrollToAyahNumber(1, flash: false);
          }
        } finally {
          _advancingSurah = false;
        }
      }
    });
  }

  void _triggerAyahFlash(int ayahNum) {
    _flashTimer?.cancel();
    int ticks = 0;
    setState(() {
      _flashAyahNum = ayahNum;
      _flashVisible = true;
    });
    _flashTimer = Timer.periodic(const Duration(milliseconds: 220), (t) {
      ticks++;
      if (!mounted || ticks >= 5) {
        t.cancel();
        if (mounted) {
          setState(() {
            _flashAyahNum = null;
            _flashVisible = false;
          });
        }
        return;
      }
      setState(() => _flashVisible = !_flashVisible);
    });
  }

  /// يبدأ جلسة تتبّع جديدة ويربط الأحداث بها.
  ///
  /// [ayahNumbers] تحويل صريح: `sourceIndex → numberInSurah`. لا جمع ولا طرح.
  void _beginTracking({required List<int> ayahNumbers, int startIndex = 0}) {
    _idxSub?.cancel();
    if (ayahNumbers.isEmpty) {
      _cancelTracking();
      return;
    }
    final session = _tracker.begin(
      surah: _surahNumber,
      ayahNumbers: ayahNumbers,
      startIndex: startIndex,
    );
    if (mounted) {
      setState(() {
        _ayahProgress = 0.0;
        QuranAudioManager.instance.currentPositionMs = 0;
      });
    }
    // معرّف الجلسة يُلتقط في الإغلاق: أي حدث منها بعد إبطالها يُرفض.
    final sid = session.id;
    _idxSub = _player.currentIndexStream.listen((idx) {
      if (!mounted || idx == null) return;
      if (QuranAudioManager.instance.currentSurahNumber != _surahNumber) return;
      if (!_tracker.accept(sid, idx, surah: _surahNumber)) return;
      final numInSurah = _tracker.activeAyahNumber;
      if (numInSurah == null) return;
      setState(() {
        _ayahProgress = 0.0;
        QuranAudioManager.instance.currentPositionMs = 0;
      });
      _scrollToAyahNumber(numInSurah, flash: false);
    });
  }

  /// يُبطل التتبّع: لا حدث بعد الإيقاف أو تغيير السورة يحرّك المؤشّر.
  void _cancelTracking() {
    _idxSub?.cancel();
    _idxSub = null;
    _tracker.cancel();
  }

  int? _indexOfAyahNumber(int? numInSurah) {
    if (numInSurah == null || _ayahs.isEmpty) return null;
    for (var i = 0; i < _ayahs.length; i++) {
      final a = _ayahs[i];
      if (a is Map && a['numberInSurah'] == numInSurah) return i;
    }
    return null;
  }

  /// عصر التمرير: يمنع متابعة `then` قديمة من سحب الشاشة بعد هدف أحدث.
  int _scrollEpoch = 0;

  void _scrollToAyahNumber(int ayahNum, {bool flash = true}) {
    final idx = _ayahs.indexWhere((a) => a['numberInSurah'] == ayahNum);
    if (idx < 0) return;
    final epoch = ++_scrollEpoch;
    if (flash) _triggerAyahFlash(ayahNum);

    final key = _ayahKeys[ayahNum];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        alignment: 0.5,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOut,
      );
      return;
    }

    if (!_scrollController.hasClients) return;
    final viewport = _scrollController.position.viewportDimension;
    final targetOffset = ((idx * 140.0) - (viewport / 2) + 70.0)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    _scrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOut,
    ).then((_) {
      if (!mounted || epoch != _scrollEpoch) return;
      if (_ayahKeys[ayahNum]?.currentContext != null) {
        Scrollable.ensureVisible(
          _ayahKeys[ayahNum]!.currentContext!,
          alignment: 0.5,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Map<String, dynamic> get _currentSurah =>
      QuranDataRepository.surahs[_surahNumber - 1] as Map<String, dynamic>;

  Map<String, dynamic> get _currentTafsirSurah =>
      QuranDataRepository.tafsirSurahs[_surahNumber - 1] as Map<String, dynamic>;

  List<dynamic> get _ayahs => _currentSurah['ayahs'] as List<dynamic>;
  List<dynamic> get _tafsirAyahs =>
      _currentTafsirSurah['ayahs'] as List<dynamic>;

  // ═══════════════ إدارة تنزيلات القراء والتبديل الذكي ═══════════════
  // الحالة تُبنى من الملفات الفعلية على القرص، لا من سجل تنزيل.

  static const String _kLastSuccessfulReciterKey = 'quranLastSuccessfulReciter';
  static const Duration _kOfflineSwitchDelay = Duration(milliseconds: 900);

  /// أعداد آيات كل سورة — مرجع «الاكتمال».
  /// نبدأ بالجدول الثابت (١١٤ سورة) ثم نُطابق عليه البيانات المحمّلة إن وُجدت،
  /// حتى لا يصبح الحكم «غير محمّلة» لمجرد أن الأصول لم تُقرأ بعد.
  Map<int, int> _expectedAyahsMap() {
    final map = <int, int>{...kQuranAyahCounts};
    for (final surah in QuranDataRepository.surahs) {
      final number = surah['number'];
      final ayahs = surah['ayahs'];
      if (number is int && ayahs is List && ayahs.isNotEmpty) {
        map[number] = ayahs.length;
      }
    }
    return map;
  }

  /// فهرس التنزيلات (مع كاش في الذاكرة). لا يرمي أبدًا.
  Future<QuranDownloadIndex> _ensureDownloadIndex({bool force = false}) async {
    final cached = _downloadIndex;
    if (cached != null && !force) return cached;
    final expected = _expectedAyahsMap();
    try {
      final dir = await getApplicationDocumentsDirectory();
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: expected,
      );
      _downloadIndex = index;
      return index;
    } catch (_) {
      final empty = QuranDownloadIndex.empty(expected);
      _downloadIndex = empty;
      return empty;
    }
  }

  /// إعادة المسح فورًا بعد أي تنزيل/حذف — بلا إعادة تشغيل التطبيق.
  Future<void> _refreshDownloadIndex() async {
    final index = await _ensureDownloadIndex(force: true);
    if (!mounted) return;
    setState(() {
      _audioOfflineReady = index.hasSurah(_reciterId, _surahNumber);
    });
  }

  List<String> _orderedReciterIds(QuranDownloadIndex index) =>
      orderRecitersForSurah<QuranReciter>(
        reciters: kReciters,
        idOf: (r) => r.id,
        surah: _surahNumber,
        index: index,
      ).map((r) => r.id).toList();

  /// يُسجّل «آخر قارئ نجح تشغيله فعلًا» — بعد تأكيد التشغيل لا بعد الضغط.
  Future<void> _confirmAndRememberSuccess(String reciterId) async {
    try {
      if (!_player.playing) {
        await _player.playerStateStream
            .firstWhere((state) => state.playing)
            .timeout(const Duration(seconds: 6));
      }
    } catch (_) {
      return; // لم يتأكد التشغيل ⇒ لا نسجّل نجاحًا ولا نغيّر المرجع
    }
    if (QuranAudioManager.instance.currentReciterId != reciterId) return;
    if (_lastSuccessfulReciter == reciterId) return;
    _lastSuccessfulReciter = reciterId;
    await widget.prefs.setString(_kLastSuccessfulReciterKey, reciterId);
  }

  /// فحص سريع لقابلية الوصول إلى صوت البثّ قبل إيقاف ما يعمل الآن.
  Future<bool> _probeStreamReachable() async {
    try {
      final res = await http
          .head(Uri.parse(_ayahAudioUrl(1)))
          .timeout(const Duration(seconds: 4));
      final code = res.statusCode;
      if (code >= 200 && code < 400) return true;
      // 404 = غياب حقيقي للملف. أما 403/405/5xx فقد تعني أن HEAD غير مدعوم
      // ⇒ لا نحكم بالفشل، بل نجرّب التشغيل فعليًا.
      if (code == 404) return false;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// إشعار واحد فقط لكل حالة خلال 3 ثوانٍ (منع تكرار الإشعارات).
  void _showPlaybackNoticeOnce(String signature, String message) {
    final now = DateTime.now();
    if (_lastNoticeSignature == signature &&
        now.difference(_lastNoticeAt) < const Duration(seconds: 3)) {
      return;
    }
    _lastNoticeSignature = signature;
    _lastNoticeAt = now;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 3)),
    );
  }

  /// قرار التشغيل: نكمل بالقارئ المختار، أم نبدّل إلى بديل محلي صالح؟
  /// لا نوقف التلاوة الحالية قبل التأكد من صلاحية البديل.
  Future<bool> _preparePlaybackTarget() async {
    if (_resolvingPlayback) return false;
    _resolvingPlayback = true;
    try {
      final index = await _ensureDownloadIndex();
      final playingReciter = QuranAudioManager.instance.currentReciterId;
      final playingSurah = QuranAudioManager.instance.currentSurahNumber;
      final isPlayingNow = _player.playing &&
          _player.processingState != ProcessingState.completed &&
          _player.processingState != ProcessingState.idle;

      // 1) نفس القارئ ونفس السورة يعملان الآن ⇒ لا إعادة تشغيل ولا صوت مزدوج.
      if (isPlayingNow &&
          playingReciter == _reciterId &&
          playingSurah == _surahNumber) {
        return true;
      }

      // 2) السورة محمّلة بصوت القارئ المختار ⇒ الأمان كامل للإيقاف.
      if (index.hasSurah(_reciterId, _surahNumber)) return true;

      // 3) لا شيء يعمل الآن ⇒ نجرّب البثّ (والفشل يُعالَج في catch).
      if (!isPlayingNow) return true;

      // 4) شيء يعمل الآن والقارئ غير محمّل ⇒ لا نوقفه قبل التحقق من البثّ.
      if (await _probeStreamReachable()) return true;

      return await _fallbackToLocalAlternative();
    } finally {
      _resolvingPlayback = false;
    }
  }

  /// إشعار واضح + تبديل إلى بديل محلي صالح (آخر قارئ ناجح، أو أول قارئ يملكها).
  Future<bool> _fallbackToLocalAlternative() async {
    final index = await _ensureDownloadIndex();
    final decision = PlaybackPolicy.decide(
      surah: _surahNumber,
      selectedReciterId: _reciterId,
      index: index,
      pickerOrder: _orderedReciterIds(index),
      online: false,
      lastSuccessfulReciterId: _lastSuccessfulReciter,
      currentlyPlayingReciterId:
          _player.playing ? QuranAudioManager.instance.currentReciterId : null,
      currentlyPlayingSurah: QuranAudioManager.instance.currentSurahNumber,
    );

    if (decision.reason == PlaybackReason.noLocalCopy) {
      _showPlaybackNoticeOnce(
        'no-local-$_surahNumber',
        tr(
          'هذه السورة غير متاحة دون إنترنت، ولم يتم تنزيلها بأي قارئ.',
          'This surah is not available offline and is not downloaded by any reciter.',
          'Bu sure çevrimdışı kullanılamıyor ve hiçbir karide indirilmemiş.',
        ),
      );
      return false;
    }

    if (decision.canPlay && decision.reciterId == _reciterId) {
      // الفهرس يقول «محمّلة» لكن التشغيل فشل ⇒ ملف تالف على الأرجح.
      // نعيد المسح (قد يتغيّر الحكم) ثم نُظهر خطأً واضحًا بلا تبديل وهمي.
      await _ensureDownloadIndex(force: true);
      return false;
    }

    if (!decision.canPlay) {
      // الصوت الحالي يعمل: لا نقطعه — نوضّح فقط.
      _showPlaybackNoticeOnce(
        'keep-$_surahNumber',
        tr(
          'هذا القارئ لم يتم تنزيل هذه السورة. التلاوة الحالية مستمرة.',
          'This reciter has not downloaded this surah. Current recitation continues.',
          'Bu kari bu sureyi indirmemiş. Mevcut tilavet devam ediyor.',
        ),
      );
      return false;
    }

    _showPlaybackNoticeOnce(
      'switch-$_surahNumber-${decision.reciterId}',
      tr(
        'هذا القارئ لم يتم تنزيل هذه السورة. سيتم التحويل إلى قارئ محمّل.',
        'This reciter has not downloaded this surah. Switching to a downloaded reciter.',
        'Bu kari bu sureyi indirmemiş. İndirilmiş bir kariye geçiliyor.',
      ),
    );

    await Future<void>.delayed(_kOfflineSwitchDelay);
    if (!mounted) return false;
    final target = decision.reciterId;
    if (target == null || target.isEmpty) return false;
    widget.prefs.setString('quranReciterId', target);
    setState(() => _reciterId = target);
    await _checkAudioCache();
    return true;
  }

  /// ترجمة فرعية لصف القارئ: اسمه الإنجليزي + حالة التنزيل.
  String _reciterSubtitle(QuranReciter r, ReciterBadge badge, int count) {
    final otherName = widget.appLang == 'ar' ? r.nameEn : r.nameAr;
    if (badge == ReciterBadge.fullQuran) {
      return '$otherName • ${tr('كل السور محمّلة ✓', 'All surahs downloaded ✓', 'Tüm sureler indirildi ✓')}';
    }
    if (count > 0) {
      return '$otherName • ${tr('$count سورة محمّلة', '$count surahs saved', '$count sure kayıtlı')}';
    }
    return otherName;
  }

  /// شارة التنزيل بجانب اسم القارئ.
  Widget _downloadBadgeWidget(ReciterBadge badge, int count) {
    if (badge == ReciterBadge.none) return const SizedBox.shrink();
    final String label;
    final Color color;
    if (badge == ReciterBadge.fullQuran) {
      label = tr('كل السور محمّلة ✓', 'All ✓', 'Tümü ✓');
      color = const Color(0xFFF0C468);
    } else if (badge == ReciterBadge.currentSurah) {
      label = tr('تم التنزيل ✓', 'Downloaded ✓', 'İndirildi ✓');
      color = const Color(0xFF34D399);
    } else {
      label = tr('$count سورة', '$count saved', '$count kayıtlı');
      color = const Color(0xFF38BDF8);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Future<String> _ayahFilePath(int numInSurah) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/azkari_ayah_${_reciterId}_s${_surahNumber}_a$numInSurah.mp3';
  }

  Future<void> _checkAudioCache() async {
    if (_ayahs.isEmpty) {
      if (mounted) setState(() => _audioOfflineReady = false);
      return;
    }
    // الحكم من الفهرس المبني على الملفات: كل آيات السورة موجودة وبحجم صالح.
    final index = await _ensureDownloadIndex();
    final ready = index.hasSurah(_reciterId, _surahNumber);
    _downloadIndex = index;
    if (mounted) setState(() => _audioOfflineReady = ready);
  }

  QuranReciter get _currentReciter => kReciters.firstWhere(
        (r) => r.id == _reciterId,
        orElse: () => kReciters.first,
      );

  String _ayahAudioUrl(int ayahNumInSurah) {
    return everyAyahAyahUrl(_currentReciter, _surahNumber, ayahNumInSurah);
  }

  Future<void> _ensureMediaArtUri() async {
    if (QuranAudioManager.instance.cachedArtUri != null) return;
    try {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/azkari_sky_blue_art.png');
      if (!await f.exists()) {
        // Pure solid Sky Blue (#0288D1) 1x1 PNG so Android MediaStyle tints the notification Sky Blue
        final skyBluePng = base64Decode(
'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk2P7/PwAFfwL9l9vP4QAAAABJRU5ErkJggg==',
        );
        await f.writeAsBytes(skyBluePng);
      }
      QuranAudioManager.instance.cachedArtUri = Uri.file(f.path);
    } catch (_) {}
  }

  MediaItem _surahMediaItem({int? ayahNum}) {
    final surahName = (_currentSurah['name'] ?? '').toString();
    final reciterName = kReciters
        .firstWhere((r) => r.id == _reciterId, orElse: () => kReciters.first)
        .nameAr;
    final titleStr = ayahNum != null ? '$surahName • الآية $ayahNum' : surahName;
    return MediaItem(
      id: 'surah_${_reciterId}_${_surahNumber}_${ayahNum ?? 0}',
      album: 'أذكاري • القرآن الكريم',
      title: titleStr,
      artist: reciterName,
      artUri: QuranAudioManager.instance.cachedArtUri,
    );
  }

  Future<void> _playFullSurah() async {
    try {
      await _playFromAyah(0);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr(
            'تعذر تشغيل التلاوة، تأكد من الإنترنت أو حمّل السورة',
            'Audio failed — check your connection or download the surah',
            'Ses çalınamadı — bağlantıyı kontrol edin veya sureyi indirin',
          )),
          action: SnackBarAction(
            label: tr('إعادة المحاولة', 'Retry', 'Tekrar dene'),
            onPressed: () => _playFullSurah(),
          ),
        ));
      }
    }
  }

  Future<void> _fetchWordTimingsIfNeeded() async {
    final recId = _currentReciter.quranComId;
    if (recId <= 0) return;
    final keyPrefix = '$_surahNumber:1';
    if (QuranAudioManager.instance.wordSegments.containsKey('${recId}_$keyPrefix')) {
      return;
    }
    try {
      final url =
'https://api.quran.com/api/v4/recitations/$recId/by_chapter/$_surahNumber?per_page=300';
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final files = (data['audio_files'] as List<dynamic>?) ?? [];
        for (final f in files) {
          final vKey = (f['verse_key'] ?? '').toString();
          final segs = (f['segments'] as List<dynamic>?) ?? [];
          final parsed = <List<int>>[];
          for (final seg in segs) {
            if (seg is List && seg.length >= 3) {
              parsed.add([
                (seg[0] as num).toInt(),
                (seg[1] as num).toInt(),
                (seg[2] as num).toInt(),
              ]);
            }
          }
          final rawUrl = (f['url'] ?? '').toString();
          if (vKey.isNotEmpty && parsed.isNotEmpty) {
            QuranAudioManager.instance.wordSegments['${recId}_$vKey'] = parsed;
            if (rawUrl.isNotEmpty) {
              QuranAudioManager.instance.exactAudioUrls['${recId}_$vKey'] =
                  rawUrl.startsWith('http')
                      ? rawUrl
                      : 'https://verses.quran.com/$rawUrl';
            }
          }
        }
      }
    } catch (_) {}
  }

  /// رسالة واضحة عند اختيار قارئ غير متاح مؤقتًا (لا استبدال صوته بقارئ آخر).
  void _showReciterUnavailable() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(
      'هذا القارئ غير متاح مؤقتًا (لا يوجد مصدر موثوق). اختر قارئًا آخر من إعدادات المصحف.',
      'This reciter is temporarily unavailable (no verified source). Pick another reciter from Quran settings.',
      'Bu kari geçici olarak kullanılamıyor (doğrulanmış kaynak yok). Kur’an ayarlarından başka bir kari seçin.',
    ))));
  }

  /// فشل الشبكة/الرابط: رسالة + زر إعادة محاولة (لا حالة «تحميل» لا تنتهي).
  void _showAudioFailure(VoidCallback retry) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
        'تعذر تشغيل التلاوة (شبكة أو رابط غير متاح).',
        'Audio failed (network or unavailable link).',
        'Ses çalınamadı (ağ veya kullanılamayan bağlantı).',
      )),
      action: SnackBarAction(
        label: tr('إعادة المحاولة', 'Retry', 'Tekrar dene'),
        onPressed: retry,
      ),
    ));
  }

  Future<void> _playSingleAyah(
    int ayahIndex, {
    bool repeat = false,
    bool allowFallback = true,
  }) async {
    if (_currentReciter.temporarilyUnavailable) {
      _showReciterUnavailable();
      return;
    }
    // قرار المصدر قبل أي إيقاف: محلي، أم بثّ، أم تبديل إلى بديل صالح.
    if (!await _preparePlaybackTarget()) return;
    try {
      await _fetchWordTimingsIfNeeded();
      await _player.stop();
      await _player.setVolume(1.0);
      await _player.setSpeed(_speed);
      await _player.setLoopMode(repeat ? LoopMode.one : LoopMode.off);
      QuranAudioManager.instance.currentSurahNumber = _surahNumber;
      QuranAudioManager.instance.currentReciterId = _reciterId;
      QuranAudioManager.instance.currentSurahName = (_currentSurah['name'] ?? '').toString();
      QuranAudioManager.instance.currentSurahNameEn = (_currentSurah['englishName'] ?? '').toString();
      QuranAudioManager.instance.currentReciterName = _currentReciter.nameAr;
      QuranAudioManager.instance.currentReciterNameEn = _currentReciter.nameEn;
      final numInSurah = (_ayahs[ayahIndex]['numberInSurah'] as int?) ?? (ayahIndex + 1);
      final localPath = await _ayahFilePath(numInSurah);
      if (await File(localPath).exists()) {
        await _player.setAudioSource(
            AudioSource.file(localPath, tag: _surahMediaItem(ayahNum: numInSurah)));
      } else {
        final exactUrl = QuranAudioManager.instance.exactAudioUrls[
'${_currentReciter.quranComId}_$_surahNumber:$numInSurah'];
        final url = exactUrl ?? _ayahAudioUrl(numInSurah);
        await _player
            .setAudioSource(AudioSource.uri(Uri.parse(url),
                tag: _surahMediaItem(ayahNum: numInSurah)))
            .timeout(const Duration(seconds: 25));
      }
      // بعد ثبات المصدر الجديد فقط: ربط الحدث بخريطة الفهرس ← رقم الآية.
      _beginTracking(ayahNumbers: <int>[numInSurah]);
      await _player.play();
      await _confirmAndRememberSuccess(_reciterId);
    } catch (_) {
      if (allowFallback && await _fallbackToLocalAlternative()) {
        await _playSingleAyah(ayahIndex, repeat: repeat, allowFallback: false);
        return;
      }
      _showAudioFailure(() => _playSingleAyah(ayahIndex, repeat: repeat));
    }
  }

  Future<void> _playFromAyah(int startIndex, {bool allowFallback = true}) async {
    if (_currentReciter.temporarilyUnavailable) {
      _showReciterUnavailable();
      return;
    }
    if (!await _preparePlaybackTarget()) return;
    try {
      await _fetchWordTimingsIfNeeded();
      await _player.stop();
      await _player.setVolume(1.0);
      await _player.setSpeed(_speed);
      await _player.setLoopMode(LoopMode.off);
      QuranAudioManager.instance.currentSurahNumber = _surahNumber;
      QuranAudioManager.instance.currentReciterId = _reciterId;
      QuranAudioManager.instance.currentSurahName = (_currentSurah['name'] ?? '').toString();
      QuranAudioManager.instance.currentSurahNameEn = (_currentSurah['englishName'] ?? '').toString();
      QuranAudioManager.instance.currentReciterName = _currentReciter.nameAr;
      QuranAudioManager.instance.currentReciterNameEn = _currentReciter.nameEn;
      final ayahNums = <int>[
        for (final a in _ayahs.sublist(startIndex)) a['numberInSurah'] as int,
      ];
      final sources = <AudioSource>[];
      for (final a in _ayahs.sublist(startIndex)) {
        final numInSurah = a['numberInSurah'] as int;
        final localPath = await _ayahFilePath(numInSurah);
        if (await File(localPath).exists()) {
          sources.add(AudioSource.file(
            localPath,
            tag: _surahMediaItem(ayahNum: numInSurah),
          ));
        } else {
          final exactUrl = QuranAudioManager.instance.exactAudioUrls[
'${_currentReciter.quranComId}_$_surahNumber:$numInSurah'];
          sources.add(AudioSource.uri(
            Uri.parse(exactUrl ?? _ayahAudioUrl(numInSurah)),
            tag: _surahMediaItem(ayahNum: numInSurah),
          ));
        }
      }
      await _player
          .setAudioSource(ConcatenatingAudioSource(
              useLazyPreparation: true, children: sources))
          .timeout(const Duration(seconds: 40));
      _beginTracking(ayahNumbers: ayahNums);
      await _player.play();
      await _confirmAndRememberSuccess(_reciterId);
    } catch (_) {
      if (allowFallback && await _fallbackToLocalAlternative()) {
        await _playFromAyah(startIndex, allowFallback: false);
        return;
      }
      _showAudioFailure(() => _playFromAyah(startIndex));
    }
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _player.pause();
    } else if (_player.audioSource != null &&
        QuranAudioManager.instance.currentSurahNumber == _surahNumber &&
        QuranAudioManager.instance.currentReciterId == _reciterId &&
        _player.processingState != ProcessingState.completed &&
        _player.processingState != ProcessingState.idle) {
      await _player.play();
    } else {
      await _player.setLoopMode(LoopMode.off);
      await _playFullSurah();
    }
  }

  /// يزامن شارة السورة مع حالة المحرّك (بلا بدء أي تنزيل تلقائي).
  void _syncDownloadStateFromEngine() {
    final task = QuranDownloadEngine.instance.taskFor(_reciterId, _surahNumber);
    if (task == null) return;
    if (!mounted) return;
    setState(() {
      _downloadProgress = task.progress;
      _isDownloadingAudio = task.running;
    });
    _downloadStateSignature = '${task.key}#${task.status.name}';
  }

  void _onDownloadEngineChanged() {
    if (!mounted) return;
    final task = QuranDownloadEngine.instance.taskFor(_reciterId, _surahNumber);
    if (task == null) return;
    final signature = '${task.key}#${task.status.name}';
    final isNewState = signature != _downloadStateSignature;
    setState(() {
      _downloadProgress = task.progress;
      _isDownloadingAudio = task.running;
    });
    if (!isNewState) return;
    final previous = _downloadStateSignature;
    _downloadStateSignature = signature;
    if (task.status == QuranDownloadStatus.completed &&
        !_audioOfflineReady &&
        previous != null) {
      setState(() => _audioOfflineReady = true);
      _refreshDownloadIndex();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(
            'تم حفظ السورة كاملة للاستماع بدون نت',
            'Surah audio saved offline',
            'Sure çevrimdışı dinleme için kaydedildi',
          )),
        ),
      );
    } else if (task.status == QuranDownloadStatus.failed &&
        previous != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(
            'توقف التنزيل: الملفات المحفوظة بأمان، ويمكنك إعادة المحاولة',
            'Download stopped: saved files are safe, you can retry',
            'İndirme durdu: kaydedilen dosyalar güvende, yeniden deneyebilirsiniz',
          )),
        ),
      );
    }
  }

  /// يبدأ تنزيل صوت السورة في المحرّك المشترك.
  ///
  /// لا ينتظر الانتهاء: التنزيل يكمل عند مغادرة الشاشة، ويُدار من مدير
  /// التنزيلات بنفس المهمة (لا نسختان متعارضتان).
  Future<void> _downloadSurahAudio() async {
    if (_ayahs.isEmpty) return;
    final reciterId = _reciterId;
    final surahNumber = _surahNumber;
    final engine = QuranDownloadEngine.instance;
    final existing = engine.taskFor(reciterId, surahNumber);
    if (existing != null && existing.running) return;
    final dir = await getApplicationDocumentsDirectory();
    final numbers = <int>[
      for (final a in _ayahs) (a['numberInSurah'] as int?) ?? 1,
    ];
    final task = engine.startOrResume(
      reciterId: reciterId,
      surah: surahNumber,
      ayahNumbers: numbers,
      dir: dir,
      urlFor: _ayahAudioUrl,
    );
    if (!mounted) return;
    setState(() {
      _downloadProgress = task.progress;
      _isDownloadingAudio = task.running;
    });
    _downloadStateSignature = '${task.key}#${task.status.name}';
    // تصحيح العدّ من الملفات قبل بدء العرض (قد تكون هناك آيات محفوظة).
    await engine.refreshFromDisk(task);
  }

  void _cancelSleepTimer() {
    _sleepTimer?.cancel();
    if (mounted) {
      setState(() {
        _sleepSecondsRemaining = 0;
        _stopAfterSurah = false;
      });
    }
  }

  void _startSleepTimerSeconds(int totalSeconds) {
    _cancelSleepTimer();
    setState(() => _sleepSecondsRemaining = totalSeconds);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_sleepSecondsRemaining <= 1) {
        t.cancel();
        await _player.pause();
        await _player.setVolume(1.0);
        if (mounted) setState(() => _sleepSecondsRemaining = 0);
      } else {
        setState(() => _sleepSecondsRemaining -= 1);
        if (_sleepSecondsRemaining <= 30) {
          await _player.setVolume(max(0.05, _sleepSecondsRemaining / 30.0));
        }
      }
    });
  }

  void _openTajweedGuide() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('دليل الألوان والتجويد والتشكيل', 'Tajweed & Tashkeel Guide'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                _guideRow(const Color(0xFF38BDF8), tr('الأزرق السماوي: علامات المدّ، الألف الخنجرية، وهمزة الوصل (ٓ ٰ ٱ)', 'Sky Blue: Madd, dagger Alif & Wasl')),
                _guideRow(const Color(0xFFF59E0B), tr('الذهبي / البرتقالي: الشدّة ومواضع التشديد والغنة (ّ)', 'Amber: Shaddah & emphasis')),
                _guideRow(const Color(0xFF10B981), tr('الأخضر: علامات الوقف والوصل القرآنية (ۖ ۗ ۚ ۛ ۙ)', 'Green: Quranic pause & stop marks')),
                const Divider(height: 22),
                Text(
                  tr('معاني التشكيل وعلامات المصحف:', 'Tashkeel & Marks:'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(tr(
'• الفتحة (ـَ) والضمة (ـُ) والكسرة (ـِ): حركات النطق الأساسية.\n'
'• السكون (ـْ): خلو الحرف من الحركة.\n'
'• التنوين (ـً ـٌ ـٍ): نون ساكنة تُلفظ ولا تُكتب.\n'
'• (مـ): وقف لازم • (لا): عدم الوقف • (ج): وقف جائز • (صلى): الوصل أولى • (قلى): الوقف أولى.',
'Basic Arabic diacritics (Fatha, Damma, Kasra, Sukun, Tanween) and Mushaf pause marks.',
                ), style: const TextStyle(height: 1.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _guideRow(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }


  Future<void> _openReciterPicker() async {
    String qStr = '';
    // حالة تنزيل طازجة عند كل فتح — بلا حاجة لإعادة تشغيل التطبيق.
    await _ensureDownloadIndex(force: true);
    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bCtx) => StatefulBuilder(
        builder: (bCtx, setBState) {
          final normQ = normalizeArabicForSearch(qStr);
          final normL = normalizeLatinForSearch(qStr);
          final index =
              _downloadIndex ?? QuranDownloadIndex.empty(_expectedAyahsMap());
          // الترتيب: السورة الحالية محمّلة ← سور أخرى ← الباقي (مستقر).
          final list = orderRecitersForSurah<QuranReciter>(
            reciters: kReciters.where((r) {
              if (qStr.trim().isEmpty) return true;
              return normalizeArabicForSearch(r.nameAr).contains(normQ) ||
                  normalizeLatinForSearch(r.nameEn).contains(normL);
            }).toList(),
            idOf: (r) => r.id,
            surah: _surahNumber,
            index: index,
          );
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            minChildSize: 0.45,
            builder: (_, scrollCtrl) => Column(
              children: [
                const SizedBox(height: 12),
                Text(
                  tr('اختر القارئ (${kReciters.length})', 'Select Reciter (${kReciters.length})', 'Kari Seç (${kReciters.length})'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: TextField(
                    autofocus: false,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: tr('ابحث باسم القارئ...', 'Search reciter name...', 'Kari adı ara...'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                      isDense: true,
                    ),
                    onChanged: (v) => setBState(() => qStr = v),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollCtrl,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final r = list[idx];
                      final isSel = r.id == _reciterId;
                      final unavailable = r.temporarilyUnavailable;
                      final badge = badgeFor(index, r.id, _surahNumber);
                      final savedCount = index.completeSurahCount(r.id);
                      return ListTile(
                        enabled: !unavailable,
                        leading: Icon(
                          unavailable
                              ? Icons.cloud_off_rounded
                              : (isSel
                                  ? Icons.check_circle_rounded
                                  : Icons.person_rounded),
                          color: unavailable
                              ? Colors.orangeAccent
                              : (isSel ? const Color(0xFF38BDF8) : Colors.grey),
                        ),
                        title: Text(
                          widget.appLang == 'ar' ? r.nameAr : r.nameEn,
                          style: TextStyle(
                            fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            color: isSel ? const Color(0xFF38BDF8) : null,
                          ),
                        ),
                        subtitle: Text(
                          unavailable
                              ? '${widget.appLang == 'ar' ? r.nameEn : r.nameAr} • ${tr("غير متاح مؤقتًا", "Temporarily unavailable", "Geçici olarak kullanılamıyor")}'
                              : _reciterSubtitle(r, badge, savedCount),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: unavailable ? Colors.orangeAccent : Colors.grey,
                          ),
                        ),
                        trailing: unavailable
                            ? Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.orangeAccent.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                      color:
                                          Colors.orangeAccent.withOpacity(0.5)),
                                ),
                                child: Text(
                                  tr('غير متاح مؤقتًا', 'Unavailable',
                                      'Kullanılamıyor'),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.orangeAccent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : _downloadBadgeWidget(badge, savedCount),
                        onTap: unavailable
                            ? () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(tr(
                                      'تسجيلات هذا القارئ غير متاحة من مصدر موثوق حاليًا. لن نستبدل صوته بقارئ آخر.',
                                      'This reciter’s recordings are not available from a verified source. We will not substitute another reciter.',
                                      'Bu karinin kayıtları doğrulanmış bir kaynaktan sağlanamıyor. Başka bir kariyle değiştirmiyoruz.',
                                    )),
                                  ),
                                );
                              }
                            : () async {
                          Navigator.pop(bCtx);
                          if (r.id == _reciterId) return;
                          final wasPlaying = _isPlaying;
                          if (wasPlaying) {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (dCtx) => AlertDialog(
                                title: Text(tr('تغيير القارئ', 'Change Reciter', 'Kari Değiştir')),
                                content: Text(tr(
'التلاوة تعمل حالياً. هل تريد إيقاف القارئ الحالي والتشغيل بصوت القارئ الجديد؟',
'Audio is currently playing. Switch to the new reciter?',
'Ses şu an çalıyor. Yeni kariye geçilsin mi?',
                                )),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx, false),
                                    child: Text(tr('إلغاء', 'Cancel', 'İptal')),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(dCtx, true),
                                    child: Text(tr('تغيير', 'Switch', 'Değiştir')),
                                  ),
                                ],
                              ),
                            );
                            if (ok != true) return;
                          }
                          widget.prefs.setString('quranReciterId', r.id);
                          setState(() => _reciterId = r.id);
                          await _checkAudioCache();
                          if (wasPlaying) {
                            await _playFromAyah(_playingAyahIndex ?? 0);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDisplaySettings() {
    showModalBottomSheet(
      context: context,
      // isScrollControlled ضروري: بدونه يُقصّ الشيت عند ≈56% من ارتفاع الشاشة
      // (سبب عطل «آخر عنصر ظاهر هو اختر القارئ ويظهر نصفه»).
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.45,
          maxChildSize: 0.95,
          builder: (sheetCtx, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(
              20,
              16,
              20,
              20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
            ),
            children: [
                Text(tr('إعدادات المصحف والقراءة ', 'Quran Settings '),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: kQuranFonts.map((f) {
                    return ChoiceChip(
                      label: Text(fontLabelForLang(f.$1, widget.appLang)),
                      selected: _fontFamily == f.$1,
                      onSelected: (_) {
                        widget.prefs.setString('quranFontFamily', f.$1);
                        setState(() => _fontFamily = f.$1);
                        setSheetState(() {});
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _fontScale,
                  min: 0.85,
                  max: 1.60,
                  divisions: 6,
                  label: '${(_fontScale * 100).round()}%',
                  onChanged: (v) {
                    setState(() => _fontScale = v);
                    setSheetState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tr('إظهار ألوان التجويد', 'Show Tajweed Colors')),
                  value: _tajweedColors,
                  onChanged: (v) {
                    widget.prefs.setBool('quranTajweedColors', v);
                    setState(() => _tajweedColors = v);
                    setSheetState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tr('وضع التركيز الليلي', 'Focus Dim Mode')),
                  value: _focusDimMode,
                  onChanged: (v) {
                    setState(() => _focusDimMode = v);
                    setSheetState(() {});
                  },
                ),
                Text(
                  tr(
'ضبط تزامن الكلمات: ${_syncOffsetMs > 0 ? "+$_syncOffsetMs" : "$_syncOffsetMs"} مللي ثانية',
'Word Sync Offset: ${_syncOffsetMs > 0 ? "+$_syncOffsetMs" : "$_syncOffsetMs"} ms',
'Kelime Senkron Ayarı: ${_syncOffsetMs > 0 ? "+$_syncOffsetMs" : "$_syncOffsetMs"} ms',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Slider(
                  value: _syncOffsetMs.toDouble(),
                  min: -500,
                  max: 500,
                  divisions: 20,
                  label: '${_syncOffsetMs}ms',
                  onChanged: (v) {
                    setState(() => _syncOffsetMs = v.round());
                    setSheetState(() {});
                    widget.prefs.setInt('quranSyncOffsetMs', _syncOffsetMs);
                  },
                ),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: Colors.grey.withOpacity(0.4)),
                  ),
                  leading: const Icon(Icons.record_voice_over_rounded, color: Color(0xFF38BDF8)),
                  title: Text(tr('اختر القارئ (${kReciters.length})', 'Choose Reciter (${kReciters.length})', 'Kari Seç (${kReciters.length})'),
                      style: const TextStyle(fontSize: 12.5, color: Colors.grey)),
                  subtitle: Text(
                    widget.appLang == 'ar' ? _currentReciter.nameAr : _currentReciter.nameEn,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  trailing: const Icon(Icons.search_rounded),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _openReciterPicker();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSleepTimerDialog() {
    final customCtrl = TextEditingController(text: '20');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('مؤقت التلاوة قبل النوم ', 'Bedtime Recitation Timer '),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: customCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: tr('عدد الدقائق (أو أي رقم)', 'Minutes'),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    final mins = int.tryParse(customCtrl.text.trim()) ?? 15;
                    Navigator.pop(ctx);
                    if (mins > 0) _startSleepTimerSeconds(mins * 60);
                  },
                  child: Text(tr('تشغيل', 'Start')),
                ),
              ],
            ),
            ListTile(
              leading: const Icon(Icons.access_time_rounded),
              title: Text(tr('تحديد ساعة التوقف بالضبط', 'Pick exact stop time')),
              onTap: () async {
                Navigator.pop(ctx);
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.now(),
                );
                if (picked != null) {
                  final now = DateTime.now();
                  var target = DateTime(
                      now.year, now.month, now.day, picked.hour, picked.minute);
                  if (target.isBefore(now)) {
                    target = target.add(const Duration(days: 1));
                  }
                  _startSleepTimerSeconds(target.difference(now).inSeconds);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.stop_circle_outlined),
              title: Text(tr('التوقف عند نهاية السورة', 'Stop at Surah end')),
              onTap: () {
                Navigator.pop(ctx);
                _cancelSleepTimer();
                setState(() => _stopAfterSurah = true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<String> _fetchLocalizedAyahExplanation(int ayahNum, String fallbackAr) async {
    if (widget.appLang == 'ar') return fallbackAr;
    final transId = widget.appLang == 'tr' ? 77 : 20; // 77=Diyanet TR, 20=Saheeh Intl EN
    final cacheKey = '${transId}_$_surahNumber:$ayahNum';
    if (QuranAudioManager.instance.translationsCache.containsKey(cacheKey)) {
      return QuranAudioManager.instance.translationsCache[cacheKey]!;
    }
    try {
      final url =
'https://api.quran.com/api/v4/quran/translations/$transId?verse_key=$_surahNumber:$ayahNum';
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['translations'] as List<dynamic>?) ?? [];
        if (list.isNotEmpty) {
          final raw = (list.first['text'] ?? '').toString();
          final clean = raw.replaceAll(RegExp(r'<[^>]*>'), '').trim();
          if (clean.isNotEmpty) {
            QuranAudioManager.instance.translationsCache[cacheKey] = clean;
            return clean;
          }
        }
      }
    } catch (_) {}
    return fallbackAr;
  }

  void _showAyahSheet(int index) {
    int idx = index;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final ayah = _ayahs[idx] as Map<String, dynamic>;
          final numInSurah = ayah['numberInSurah'] as int;
          final text = (ayah['text'] ?? '').toString();
          final tafsir = (_tafsirAyahs[idx]['text'] ?? '').toString();
          final surahName = (_currentSurah['name'] ?? '').toString();

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$surahName • ${tr("آية", "Ayah")} $numInSurah',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          IconButton(
                            tooltip: tr('الآية السابقة', 'Previous'),
                            onPressed: idx > 0
                                ? () => setSheetState(() => idx -= 1)
                                : null,
                            icon: const Icon(Icons.arrow_back_ios_rounded,
                                size: 18),
                          ),
                          IconButton(
                            tooltip: tr('الآية التالية', 'Next'),
                            onPressed: idx < _ayahs.length - 1
                                ? () => setSheetState(() => idx += 1)
                                : null,
                            icon: const Icon(Icons.arrow_forward_ios_rounded,
                                size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: _fontFamily,
                      fontSize: 19,
                      height: 1.8,
                    ),
                  ),
                  if (widget.appLang != 'ar') ...[
                    const SizedBox(height: 8),
                    Text(
                      stripLeadingBasmala(_surahNumber, idx, text)
                          .split(RegExp(r'\s+'))
                          .where((w) => w.isNotEmpty)
                          .map((w) => transliterateQuranWord(w, turkish: widget.appLang == 'tr'))
                          .join(' '),
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const Divider(height: 18),
                  Text(
                    tr('التفسير الميسر:', 'Explanation:', 'Açıklama:'),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFF38BDF8)),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 160),
                    child: SingleChildScrollView(
                      child: FutureBuilder<String>(
                        future: _fetchLocalizedAyahExplanation(numInSurah, tafsir),
                        initialData: tafsir,
                        builder: (_, snap) => Text(
                          snap.data ?? tafsir,
                          textDirection: widget.appLang == 'ar'
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: const TextStyle(fontSize: 15, height: 1.7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Builder(builder: (_) {
                        final isThisBookmarked =
                            widget.prefs.getInt('lastQuranSurah') == _surahNumber &&
                            widget.prefs.getInt('lastQuranAyah') == numInSurah;
                        return ActionChip(
                          avatar: Icon(
                            isThisBookmarked
                                ? Icons.bookmark_remove_rounded
                                : Icons.bookmark_add_rounded,
                            color: isThisBookmarked ? Colors.redAccent : Colors.amber,
                            size: 18,
                          ),
                          label: Text(isThisBookmarked
                              ? tr('إزالة العلامة', 'Remove Bookmark')
                              : tr('علامة مرجعية', 'Bookmark')),
                          onPressed: () async {
                            final bList = (widget.prefs.getStringList('bookmarkedSurahs') ?? []).toSet();
                            if (isThisBookmarked) {
                              await widget.prefs.remove('lastQuranSurah');
                              await widget.prefs.remove('lastQuranAyah');
                              await widget.prefs.remove('lastQuranSurahName');
                              bList.remove(_surahNumber.toString());
                              await widget.prefs.setStringList('bookmarkedSurahs', bList.toList());
                            } else {
                              await widget.prefs
                                  .setInt('lastQuranSurah', _surahNumber);
                              await widget.prefs
                                  .setInt('lastQuranAyah', numInSurah);
                              await widget.prefs
                                  .setString('lastQuranSurahName', surahName);
                              bList.add(_surahNumber.toString());
                              await widget.prefs.setStringList('bookmarkedSurahs', bList.toList());
                            }
                            setState(() {});
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        );
                      }),
                      ActionChip(
                        avatar: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: Text(tr('ابدأ من هنا', 'Play from here')),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _playFromAyah(idx);
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.repeat_one_rounded, size: 18),
                        label: Text(tr('تكرار الآية', 'Repeat Ayah')),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _playSingleAyah(idx, repeat: true);
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(tr('نسخ', 'Copy')),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: text));
                          Navigator.pop(ctx);
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.share_rounded, size: 18),
                        label: Text(tr('مشاركة', 'Share')),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Share.share('$text\n[$surahName: $numInSurah]\n\n$tafsir');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  TextSpan _buildWordSyncedSpan(
    String text,
    int numInSurah,
    Color baseColor, {
    required bool isAnyPlaying,
    required bool isActiveAyah,
    required double progress,
  }) {
    if (!isAnyPlaying) {
      return _buildTajweedSpan(text, numInSurah);
    }
    if (!isActiveAyah) {
      return TextSpan(
        text: '$text  ﴿$numInSurah﴾',
        style: TextStyle(color: baseColor.withOpacity(0.36)),
      );
    }
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) {
      return TextSpan(text: '$text  ﴿$numInSurah﴾');
    }

    final segKey = '${_currentReciter.quranComId}_$_surahNumber:$numInSurah';
    final isPro = AzkariProManager.canUseFreeTaste(widget.prefs, surahNumber: _surahNumber);
    if (!isPro) {
      return TextSpan(
        text: '$text  ﴿$numInSurah﴾',
        style: TextStyle(color: baseColor),
      );
    }
    final segs = QuranAudioManager.instance.wordSegments[segKey];
    final posMs = QuranAudioManager.instance.currentPositionMs;
    final effectiveProgress = ((progress - 0.04) / 0.90).clamp(0.0, 1.0);

    final weights = words
        .map((w) => max(1, w.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '').length))
        .toList();
    final totalW = weights.fold<int>(0, (a, b) => a + b);
    int acc = 0;
    final spans = <TextSpan>[];
    final adjPosMs = (posMs + _syncOffsetMs).clamp(0, 9999999);
    final adjProgress = (effectiveProgress + (_syncOffsetMs / 4000.0)).clamp(0.0, 1.0);
    for (int i = 0; i < words.length; i++) {
      bool isSpoken;
      if (segs != null && segs.isNotEmpty) {
        final match = segs.firstWhere(
          (e) => e[0] == i + 1,
          orElse: () => i < segs.length ? segs[i] : segs.last,
        );
        isSpoken = adjPosMs >= match[1];
      } else {
        final startRatio = acc / totalW;
        acc += weights[i];
        isSpoken = adjProgress >= startRatio;
      }
      spans.add(TextSpan(
        text: i == words.length - 1 ? words[i] : '${words[i]} ',
        style: TextStyle(
          color: isSpoken ? baseColor : baseColor.withOpacity(0.30),
        ),
      ));
    }
    spans.add(TextSpan(
      text: '  ﴿$numInSurah﴾',
      style: TextStyle(
        color: progress >= 0.96
            ? const Color(0xFF38BDF8)
            : const Color(0xFF38BDF8).withOpacity(0.35),
      ),
    ));
    return TextSpan(children: spans);
  }

  TextSpan _buildTajweedSpan(String text, int numInSurah) {
    if (!_tajweedColors) {
      return TextSpan(text: '$text  ﴿$numInSurah﴾');
    }
    final spans = <TextSpan>[];
    for (final rune in text.runes) {
      final ch = String.fromCharCode(rune);
      Color? color;
      if (ch == 'ٓ' || ch == 'ٰ' || ch == 'ٱ') {
        color = const Color(0xFF38BDF8);
      } else if (ch == 'ّ') {
        color = const Color(0xFFF59E0B);
      } else if (ch == 'ۖ' || ch == 'ۗ' || ch == 'ۚ' || ch == 'ۛ' || ch == 'ۙ') {
        color = const Color(0xFF10B981);
      }
      spans.add(TextSpan(text: ch, style: color != null ? TextStyle(color: color) : null));
    }
    spans.add(TextSpan(
      text: '  ﴿$numInSurah﴾',
      style: const TextStyle(color: Color(0xFF38BDF8)),
    ));
    return TextSpan(children: spans);
  }

  /// Collapses elongated Quranic Madd vowels (e.g. "الاااا" -> "الا") for Khushu' tolerance
  String _normalizeQuranMadd(String input) {
    var s = normalizeArabicForSearch(input);
    s = s.replaceAll(RegExp(r'ا+'), 'ا');
    s = s.replaceAll(RegExp(r'و+'), 'و');
    s = s.replaceAll(RegExp(r'ي+'), 'ي');
    return s.trim();
  }

  Future<void> _openProToolsMenu() async {
    final isPro = AzkariProManager.isPro(widget.prefs);
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                          ),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: const Text('PRO',
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 8),
                      Text(tr('أدوات التلاوة والحفظ', 'Recitation & Hifz Tools'),
                          style: const TextStyle(
                              fontSize: 16.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (!isPro)
                    Text(tr('3 آيات مجانية يومياً', '3 free Ayahs/day'),
                        style: const TextStyle(fontSize: 11, color: Colors.amber)),
                ],
              ),
              const SizedBox(height: 14),
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.withOpacity(0.22))),
                leading: const Icon(Icons.mic_rounded, color: Color(0xFFF59E0B)),
                title: Text(tr('تلاوة', 'Tilawa'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(tr('سمِّع لنا ونحن نصحح لك إذا يوجد أخطاء', 'Recite to us and we will correct any mistakes'),
                    style: const TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () {
                  Navigator.pop(ctx);
                  _openSmartTasmeeSheet();
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.withOpacity(0.22))),
                leading: const Icon(Icons.repeat_on_rounded, color: Color(0xFF0288D1)),
                title: Text(tr('ردد واحفظ', 'Repeat & Memorize'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(tr('القارئ يعطيك مساحة لكي تردد وراءه للحفظ بسهولة', 'The reciter gives you room to repeat after him and memorize with ease'),
                    style: const TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () {
                  Navigator.pop(ctx);
                  _openHifzSheet();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _ensureProOrPrompt(String featureName) async {
    if (AzkariProManager.canUseFreeTaste(widget.prefs, surahNumber: _surahNumber)) {
      await AzkariProManager.consumeFreeTaste(widget.prefs);
      return true;
    }
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B)),
            const SizedBox(width: 8),
            Expanded(child: Text(tr('ميزة أذكاري PRO', 'Azkari PRO Feature'))),
          ],
        ),
        content: Text(
          tr(
'انتهت تجربتك اليومية المجانية (3 آيات). فعّل أذكاري PRO للاستمتاع غير المحدود بـ "$featureName" وجميع أدوات الحفظ.',
'Your daily 3-Ayah free taste is used. Unlock Azkari PRO for unlimited "$featureName".',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('لاحقاً', 'Later')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('تفعيل أذكاري PRO', 'Unlock PRO'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (res == true && mounted) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => Sha7nawyPaymentScreen(
            prefs: widget.prefs,
            appLang: widget.appLang,
            isDarkMode: widget.isDarkMode,
          ),
        ),
      );
      if (mounted) setState(() {});
    }
    return AzkariProManager.isPro(widget.prefs);
  }

  /// إيقاف جلسة «ردد واحفظ» فوراً والعودة للتلاوة العادية.
  Future<void> _stopHifzSession() async {
    if (!_isHifzSessionActive) return;
    _hifzSessionToken++;
    _isHifzSessionActive = false;
    try {
      await _player.stop();
    } catch (_) {}
    _cancelTracking();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr('تم إيقاف جلسة «ردد واحفظ»',
'Repeat & Memorize session stopped', 'Tekrar Et & Ezberle oturumu durduruldu')),
      ),
    );
  }

  /// ينتظر انتهاء صوت الآية الحالية بدقة ويعيد مدة الصوت الحقيقية بالملي ثانية.
  Future<int> _waitForAyahAudioEnd({required int token}) async {
    final startWatch = Stopwatch()..start();
    // انتظار بدء الصوت فعلياً (أو مهلة قصيرة إن فشل التحميل).
    while (mounted &&
        !_player.playing &&
        startWatch.elapsedMilliseconds < 4000 &&
        token == _hifzSessionToken) {
      await Future.delayed(const Duration(milliseconds: 120));
    }
    var durMs = _player.duration?.inMilliseconds ?? 0;
    final playWatch = Stopwatch()..start();
    while (mounted && _player.playing && token == _hifzSessionToken) {
      await Future.delayed(const Duration(milliseconds: 120));
    }
    if (durMs <= 0) durMs = playWatch.elapsedMilliseconds;
    return durMs.clamp(500, 180000);
  }

  Future<void> _openHifzSheet() async {
    if (!await _ensureProOrPrompt(tr('ردد واحفظ', 'Repeat & Memorize'))) return;
    int fromAyah = 1;
    int toAyah = _ayahs.length.clamp(1, 5);
    int repeatCount = 3;
    double silenceMultiplier = 1.0; // 1.0x or 1.25x reciter duration
    bool running = false;

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sCtx) => StatefulBuilder(
        builder: (sCtx, setS) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('ردد واحفظ', 'Repeat & Memorize'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  tr(
'القارئ يعطيك مساحة لكي تردد وراءه للحفظ بسهولة، ثم يعطيك صمتاً تلقائياً بنفس مدة القراءة.',
'The reciter gives you room to repeat after him and memorize with ease, then pauses for the same duration.',
                  ),
                  style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: fromAyah,
                        decoration: InputDecoration(
                          labelText: tr('من آية', 'From Ayah'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          isDense: true,
                        ),
                        items: List.generate(
                          _ayahs.length,
                          (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                        ),
                        onChanged: (v) {
                          if (v != null) {
                            setS(() {
                              fromAyah = v;
                              if (toAyah < fromAyah) toAyah = fromAyah;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: toAyah,
                        decoration: InputDecoration(
                          labelText: tr('إلى آية', 'To Ayah'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          isDense: true,
                        ),
                        items: List.generate(
                          _ayahs.length,
                          (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1}')),
                        ),
                        onChanged: (v) {
                          if (v != null && v >= fromAyah) {
                            setS(() => toAyah = v);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(tr('عدد مرات التكرار', 'Repeat Count'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [1, 3, 5, 10].map((c) {
                    return ChoiceChip(
                      label: Text('${c}x'),
                      selected: repeatCount == c,
                      onSelected: (_) => setS(() => repeatCount = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Text(tr('مدة الصمت بعد كل آية', 'Silence Pause Duration'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [1.0, 1.25].map((m) {
                    return ChoiceChip(
                      label: Text(m == 1.0
                          ? tr('نفس مدة القارئ (1.0x)', 'Exact Reciter Time (1.0x)')
                          : tr('أطول قليلاً (1.25x)', 'Extra Time (1.25x)')),
                      selected: silenceMultiplier == m,
                      onSelected: (_) => setS(() => silenceMultiplier = m),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: FilledButton.icon(
                    onPressed: running
                        ? null
                        : () async {
                            setS(() => running = true);
                            Navigator.pop(sCtx);
                            _hifzSessionToken++;
                            final token = _hifzSessionToken;
                            setState(() => _isHifzSessionActive = true);
                            try {
                              for (int r = 0; r < repeatCount; r++) {
                                for (int ay = fromAyah; ay <= toAyah; ay++) {
                                  if (!mounted || token != _hifzSessionToken) {
                                    return;
                                  }
                                  final idx = ay - 1;
                                  await _playSingleAyah(idx);
                                  if (!mounted || token != _hifzSessionToken) {
                                    return;
                                  }
                                  final audioMs =
                                      await _waitForAyahAudioEnd(token: token);
                                  if (!mounted || token != _hifzSessionToken) {
                                    return;
                                  }
                                  final silenceMs =
                                      (audioMs * silenceMultiplier).round();
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  messenger.hideCurrentSnackBar();
                                  messenger.showSnackBar(
                                    SnackBar(
                                      duration:
                                          Duration(milliseconds: silenceMs),
                                      content: Text(
                                        tr(
'دورك الآن: ردّد الآية $ay غيباً (${(silenceMs / 1000).toStringAsFixed(1)} ث)...',
'Your turn: recite Ayah $ay (${(silenceMs / 1000).toStringAsFixed(1)}s)...',
                                        ),
                                      ),
                                    ),
                                  );
                                  await Future.delayed(
                                      Duration(milliseconds: silenceMs));
                                }
                              }
                            } finally {
                              if (token == _hifzSessionToken) {
                                _isHifzSessionActive = false;
                                if (mounted) setState(() {});
                              }
                            }
                          },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(tr('بدء جلسة «ردد واحفظ»', 'Start Repeat & Memorize')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openSmartTasmeeSheet() async {
    if (!await _ensureProOrPrompt(tr('تلاوة', 'Tilawa'))) return;
    int targetAyahIdx = (_playingAyahIndex ?? 0).clamp(0, _ayahs.length - 1);
    final speech = stt.SpeechToText();
    bool listening = false;
    bool hideWords = true;
    int revealedWordCount = 0;
    bool mistakeHintGlow = false;
    String recognized = '';
    String feedback = '';
    String feedbackTone = 'sky'; // 'sky' | 'green' | 'amber' | 'red'
    bool initialized = await speech.initialize();

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (tCtx) => StatefulBuilder(
        builder: (tCtx, setT) {
          final targetAyah = _ayahs[targetAyahIdx] as Map<String, dynamic>;
          final targetNum = (targetAyah['numberInSurah'] as int?) ?? (targetAyahIdx + 1);
          final targetText = (targetAyah['text'] ?? '').toString();
          final words = targetText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
          final normTarget = _normalizeQuranMadd(targetText);
          final targetWordsNorm = normTarget.split(' ').where((w) => w.isNotEmpty).toList();

          void evaluateSpoken(String spoken, {bool isFinal = false}) {
            final normSpoken = _normalizeQuranMadd(spoken);
            if (normSpoken.isEmpty) return;
            final spokenWords = normSpoken.split(' ').where((w) => w.isNotEmpty).toList();

            // 1. Progressive Madd-aware word reveal (look-ahead sliding window of 3 words)
            int progress = revealedWordCount;
            for (final sw in spokenWords) {
              for (int k = progress; k < (progress + 3).clamp(0, targetWordsNorm.length); k++) {
                final tw = targetWordsNorm[k];
                if (tw == sw || (tw.length >= 3 && sw.length >= 3 && (tw.contains(sw) || sw.contains(tw)))) {
                  progress = k + 1;
                  mistakeHintGlow = false;
                  break;
                }
              }
            }
            if (progress > revealedWordCount) {
              revealedWordCount = progress;
            }

            if (revealedWordCount >= targetWordsNorm.length) {
              feedbackTone = 'green';
              mistakeHintGlow = false;
              feedback = tr('ممتاز! أتممت الآية $targetNum بإتقان.', 'Excellent! Ayah $targetNum completed.');
              return;
            }

            if (!isFinal) return;

            // 2. Repeat-Ayah Forgiveness: check if user repeated the current or previous Ayah
            if (targetAyahIdx > 0) {
              final prevText = (_ayahs[targetAyahIdx - 1]['text'] ?? '').toString();
              final prevWords = _normalizeQuranMadd(prevText).split(' ').toSet();
              int prevHits = spokenWords.where((w) => prevWords.contains(w)).length;
              if (prevHits >= 3) {
                feedbackTone = 'amber';
                mistakeHintGlow = false;
                feedback = tr(
'إعادة مقبولة للآية السابقة لتثبيت التلاوة — أكمل الآية $targetNum بهدوء.',
'Previous Ayah repetition accepted — continue Ayah $targetNum.',
                );
                return;
              }
            }

            // 3. Similar-verse (Mutashabihat) Radar + Red Glow "+ كلمة" Hint
            mistakeHintGlow = true;
            feedbackTone = 'red';
            String? mixedRef;
            int bestOverlap = 0;
            for (final sr in QuranDataRepository.surahs) {
              final sNum = sr['number'] as int;
              final sName = (sr['name'] ?? '').toString();
              for (final ay in (sr['ayahs'] as List<dynamic>)) {
                final aNum = ay['numberInSurah'] as int;
                if (sNum == _surahNumber && aNum == targetNum) continue;
                final candWords = _normalizeQuranMadd((ay['text'] ?? '').toString()).split(' ').toSet();
                int ov = spokenWords.where((w) => candWords.contains(w)).length;
                if (ov > bestOverlap && ov >= 4) {
                  bestOverlap = ov;
                  mixedRef = '$sName • الآية $aNum';
                }
              }
            }
            if (mixedRef != null) {
              feedback = tr(
'تنبيه متشابهات: ما قرأته قريب من ($mixedRef). اضغط زر (+ كلمة) المتوهج بالأحمر لمعرفة الكلمة القادمة.',
'Similar-verse alert: matches ($mixedRef). Tap the glowing (+ Word) button for a hint.',
              );
            } else {
              feedback = tr(
'توقفت أو أخطأت عند الكلمة التالية — اضغط زر (+ كلمة) المتوهج بالأحمر أو ( همسة القارئ).',
'Paused or missed the next word — tap glowing (+ Word) or Audio Whisper.',
              );
            }
          }

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  18, 16, 18, MediaQuery.of(tCtx).viewInsets.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr('تلاوة', 'Tilawa'),
                          style: const TextStyle(
                              fontSize: 16.5, fontWeight: FontWeight.bold)),
                      DropdownButton<int>(
                        value: targetAyahIdx,
                        items: List.generate(
                          _ayahs.length,
                          (i) => DropdownMenuItem(
                            value: i,
                            child: Text('${tr('آية', 'Ayah')} ${i + 1}'),
                          ),
                        ),
                        onChanged: (v) {
                          if (v != null) {
                            setT(() {
                              targetAyahIdx = v;
                              revealedWordCount = 0;
                              mistakeHintGlow = false;
                              recognized = '';
                              feedback = '';
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Hidden / Progressive Reveal Quran Box
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.grey.withOpacity(0.25)),
                    ),
                    child: Wrap(
                      textDirection: TextDirection.rtl,
                      spacing: 6,
                      runSpacing: 8,
                      children: List.generate(words.length, (i) {
                        final visible = !hideWords || i < revealedWordCount;
                        if (visible) {
                          return Text(
                            words[i],
                            style: TextStyle(
                              fontFamily: _fontFamily,
                              fontSize: 21,
                              color: (hideWords && i == revealedWordCount - 1)
                                  ? const Color(0xFF38BDF8)
                                  : null,
                            ),
                          );
                        }
                        return Container(
                          width: (words[i].length * 9.0).clamp(32.0, 96.0),
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ),
                  if (feedback.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (feedbackTone == 'green'
                                ? Colors.green
                                : feedbackTone == 'red'
                                    ? Colors.red
                                    : Colors.amber)
                            .withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: feedbackTone == 'green'
                              ? Colors.green
                              : feedbackTone == 'red'
                                  ? Colors.red
                                  : Colors.amber,
                        ),
                      ),
                      child: Text(feedback,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontSize: 12.5, height: 1.5)),
                    ),
                  ],
                  if (mistakeHintGlow) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tr('هل تود معرفة الكلمة القادمة؟',
'Want to see the next word?'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Azkari Quick Assist Dock
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: tr('إظهار / إخفاء الكل', 'Show/Hide All'),
                            onPressed: () => setT(() {
                              hideWords = !hideWords;
                              mistakeHintGlow = false;
                            }),
                            icon: Icon(hideWords
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: mistakeHintGlow
                                  ? [
                                      BoxShadow(
                                        color: Colors.red.withOpacity(0.65),
                                        blurRadius: 14,
                                        spreadRadius: 2,
                                      )
                                    ]
                                  : [],
                            ),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor:
                                    mistakeHintGlow ? Colors.redAccent : null,
                                side: BorderSide(
                                  color: mistakeHintGlow
                                      ? Colors.red
                                      : Colors.grey.withOpacity(0.4),
                                  width: mistakeHintGlow ? 2.0 : 1.0,
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                              ),
                              onPressed: () => setT(() {
                                hideWords = true;
                                revealedWordCount =
                                    (revealedWordCount + 1).clamp(0, words.length);
                                mistakeHintGlow = false;
                              }),
                              child: Text(tr('+ كلمة', '+ Word'),
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                            ),
                            onPressed: () => setT(() {
                              revealedWordCount = words.length;
                              mistakeHintGlow = false;
                            }),
                            child: Text(tr('+ آية', '+ Ayah'),
                                style: const TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            tooltip: tr('همسة القارئ الصوتية', 'Reciter Audio Whisper'),
                            onPressed: () async {
                              await _playSingleAyah(targetAyahIdx);
                              await Future.delayed(const Duration(seconds: 3));
                              await _player.pause();
                            },
                            icon: const Icon(Icons.headphones_rounded,
                                color: Color(0xFFF59E0B)),
                          ),
                        ],
                      ),
                      FloatingActionButton.small(
                        backgroundColor:
                            listening ? Colors.redAccent : const Color(0xFF0288D1),
                        onPressed: () async {
                          if (!initialized) {
                            setT(() => feedback = tr(
'يرجى السماح بصلاحية الميكروفون للتسميع.',
'Please grant microphone permission.'));
                            return;
                          }
                          if (listening) {
                            await speech.stop();
                            setT(() {
                              listening = false;
                              evaluateSpoken(recognized, isFinal: true);
                            });
                          } else {
                            setT(() {
                              listening = true;
                              recognized = '';
                              mistakeHintGlow = false;
                            });
                            await speech.listen(
                              localeId: 'ar_EG',
                              pauseFor: const Duration(seconds: 5),
                              listenFor: const Duration(seconds: 45),
                              onResult: (res) {
                                setT(() {
                                  recognized = res.recognizedWords;
                                  evaluateSpoken(recognized,
                                      isFinal: res.finalResult);
                                  if (res.finalResult) listening = false;
                                });
                              },
                            );
                          }
                        },
                        child: Icon(
                          listening ? Icons.stop_rounded : Icons.mic_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    try {
      await speech.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _flashTimer?.cancel();
    _cancelTracking();
    _posSub?.cancel();
    _stateSub?.cancel();
    QuranDownloadEngine.instance.removeListener(_onDownloadEngineChanged);
    _scrollController.dispose();
    _translitScrollCtrl.dispose();
    super.dispose();
  }

  /// قائمة أوضاع التشغيل: استمع / تلاوة / ردد — تظهر بالضغط المطوّل.
  Future<void> _openListenModesMenu() async {
    final action = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'listen-modes',
      barrierColor: Colors.black.withOpacity(0.88),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (ctx, _, __) => SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _modeCapsule(
                ctx,
                icon: Icons.headphones_rounded,
                title: tr('استمع', 'Listen', 'Dinle'),
                subtitle: tr('تلاوة القارئ — متاح مجاناً',
'Reciter audio — free', 'Kari sesi — ücretsiz'),
                value: 'listen',
                highlight: true,
              ),
              const SizedBox(height: 10),
              _modeCapsule(
                ctx,
                icon: Icons.record_voice_over_rounded,
                title: tr('تلاوة', 'Tilawa', 'Tilavet'),
                subtitle: tr('سمِّع لنا ونحن نصحح لك إذا يوجد أخطاء',
'Recite to us and we correct your mistakes',
'Bize okuyun, hataları düzeltelim'),
                value: 'tilawa',
              ),
              const SizedBox(height: 10),
              _modeCapsule(
                ctx,
                icon: Icons.repeat_on_rounded,
                title: tr('ردد', 'Repeat', 'Tekrar'),
                subtitle: tr('ردد وراء القارئ بنفس مدة القراءة',
'Repeat after the reciter with the same duration',
'Kari ile aynı sürede tekrar edin'),
                value: 'hifz',
              ),
              const SizedBox(height: 16),
              IconButton(
                tooltip: tr('إغلاق', 'Close', 'Kapat'),
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close_rounded,
                    color: Colors.white70, size: 26),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'listen':
        if (!_player.playing) await _toggleAudio();
        break;
      case 'tilawa':
        await _openSmartTasmeeSheet();
        break;
      case 'hifz':
        await _openHifzSheet();
        break;
    }
  }

  Widget _modeCapsule(
    BuildContext ctx, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    bool highlight = false,
  }) {
    return Material(
      color: highlight ? const Color(0xFF0288D1) : const Color(0xFF0A192F),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => Navigator.pop(ctx, value),
        child: Container(
          width: MediaQuery.of(ctx).size.width * 0.74,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: highlight
                  ? Colors.transparent
                  : const Color(0xFF38BDF8).withOpacity(0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surahName = (_currentSurah['name'] ?? '').toString();
    final savedSurah = widget.prefs.getInt('lastQuranSurah');
    final savedAyah = widget.prefs.getInt('lastQuranAyah');

    return Scaffold(
      backgroundColor: _focusDimMode ? const Color(0xFF000000) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerTop,
      floatingActionButton: _isHifzSessionActive
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Material(
                color: const Color(0xFF0A192F),
                elevation: 6,
                shape: StadiumBorder(
                  side: BorderSide(color: const Color(0xFF38BDF8).withOpacity(0.6)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.record_voice_over_rounded,
                          size: 18, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 8),
                      Text(
                        tr('جلسة «ردد واحفظ» جارية', 'Repeat & Memorize session', 'Tekrar oturumu'),
                        style: const TextStyle(
                            color: Color(0xFFE6F1FF),
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        tooltip: tr('إيقاف الجلسة', 'Stop session', 'Oturumu durdur'),
                        onPressed: _stopHifzSession,
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: Color(0xFFFDE047)),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(surahName, style: const TextStyle(fontSize: 18)),
            if (widget.appLang != 'ar')
              Text(
                (_currentSurah['englishName'] ?? '').toString(),
                style: const TextStyle(fontSize: 11.5, color: Colors.grey),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: tr('أدوات أذكاري PRO (تلاوة وردد واحفظ)', 'Azkari PRO Tools', 'Azkari PRO Araçları'),
            onPressed: _openProToolsMenu,
            icon: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B)),
          ),
          IconButton(
            key: _tajweedHelpKey,
            tooltip: tr('دليل الألوان والتجويد والتشكيل', 'Tajweed & Tashkeel Guide'),
            onPressed: _openTajweedGuide,
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: tr('الانتقال للعلامة المرجعية', 'Jump to Bookmark'),
            onPressed: () {
              final bSurah = widget.prefs.getInt('lastQuranSurah');
              final bAyah = widget.prefs.getInt('lastQuranAyah');
              if (bSurah == null || bAyah == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr('لا توجد علامة مرجعية محفوظة', 'No bookmark saved'))),
                );
                return;
              }
              if (bSurah != _surahNumber) {
                setState(() => _surahNumber = bSurah);
                _checkAudioCache();
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToAyahNumber(bAyah);
              });
            },
            icon: const Icon(Icons.bookmark_rounded, color: Colors.amber),
          ),
          IconButton(
            tooltip: tr('قفل الخشوع', 'Khushu lock', 'Huşu kilidi'),
            onPressed: () async {
              await KhushuService.toggle();
              if (mounted) setState(() {});
            },
            icon: Icon(
              KhushuService.active.value
                  ? Icons.dark_mode_rounded
                  : Icons.dark_mode_outlined,
              color: KhushuService.active.value
                  ? const Color(0xFF38BDF8)
                  : null,
            ),
          ),
          IconButton(
            key: _surahSettingsKey,
            tooltip: tr('إعدادات الصفحة', 'Page Settings'),
            onPressed: _openDisplaySettings,
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(14),
              itemCount: _ayahs.length + ((_surahNumber != 1 && _surahNumber != 9) ? 1 : 0),
              itemBuilder: (ctx, rawIdx) {
                final hasBasmalaHeader = _surahNumber != 1 && _surahNumber != 9;
                if (hasBasmalaHeader && rawIdx == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14, top: 4),
                    child: Text(
'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: _fontFamily,
                        fontSize: 22 * _fontScale,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF38BDF8),
                      ),
                    ),
                  );
                }
                final i = hasBasmalaHeader ? rawIdx - 1 : rawIdx;
                final ayah = _ayahs[i] as Map<String, dynamic>;
                final numInSurah = ayah['numberInSurah'] as int;
                final ayahText = stripLeadingBasmala(
                  _surahNumber,
                  i,
                  (ayah['text'] ?? '').toString(),
                );
                final isSavedBookmark = (savedSurah == _surahNumber &&
                        savedAyah == numInSurah) ||
                    (widget.jumpToAyah == numInSurah);
                final activeNum = _activeAyahNumber;
                final isActiveAyah =
                    activeNum != null && numInSurah == activeNum;
                final baseTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

                final ayahKey = _ayahKeys.putIfAbsent(numInSurah, () => GlobalKey());
                final isFlashing = _flashAyahNum == numInSurah && _flashVisible;
                return InkWell(
                  key: ayahKey,
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _showAyahSheet(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isFlashing
                          ? Colors.amber.withOpacity(0.38)
                          : (isSavedBookmark
                              ? Colors.amber.withOpacity(0.10)
                              : Colors.transparent),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isFlashing
                            ? Colors.amber
                            : (isSavedBookmark
                                ? Colors.amber.withOpacity(0.55)
                                : Colors.grey.withOpacity(0.18)),
                        width: isFlashing ? 2.0 : 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (isSavedBookmark)
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(Icons.bookmark_rounded,
                                color: Colors.amber, size: 18),
                          ),
                        RichText(
                          textDirection: TextDirection.rtl,
                          text: TextSpan(
                            style: TextStyle(
                              fontFamily: _fontFamily,
                              fontSize: 22 * _fontScale,
                              height: 2.0,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                            children: [
                              _buildWordSyncedSpan(
                                ayahText,
                                numInSurah,
                                baseTextColor,
                                isAnyPlaying: _isPlaying && _playingAyahIndex != null,
                                isActiveAyah: isActiveAyah,
                                progress: _ayahProgress,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isPlaying && _activeAyahNumber != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999)),
                ),
                onPressed: () {
                  // نفس الرقم الذي يظلّل به المؤشّر — لا حساب مستقل.
                  final n = _activeAyahNumber;
                  if (n != null) _scrollToAyahNumber(n, flash: true);
                },
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: Text(
                  tr('الانتقال للآية الحالية', 'Go to Current Ayah', 'Aktif Ayete Git'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          if (widget.appLang != 'ar' || _showTranslitBar)
            _buildBottomTranslitStrip(),
          Container(
            key: _playerBarKey,
            margin: const EdgeInsets.fromLTRB(10, 4, 10, 6),
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF0A1628)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF38BDF8).withOpacity(0.28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _PlayHoldButton(
                      isPlaying: _isPlaying,
                      onTap: _toggleAudio,
                      onLongPress: _openListenModesMenu,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _openReciterPicker,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  (() {
                                    final r = kReciters.firstWhere((r) => r.id == _reciterId,
                                        orElse: () => kReciters.first);
                                    return widget.appLang == 'ar' ? r.nameAr : r.nameEn;
                                  })(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down_rounded, size: 18, color: Color(0xFF38BDF8)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_sleepSecondsRemaining > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
'${(_sleepSecondsRemaining ~/ 60)}:${(_sleepSecondsRemaining % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF38BDF8), fontWeight: FontWeight.bold),
                        ),
                      ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints:
                              const BoxConstraints(minWidth: 34, minHeight: 34),
                          tooltip: tr('تحميل أوفلاين', 'Download Offline',
                              'Çevrimdışı indir'),
                          onPressed: (_audioOfflineReady || _isDownloadingAudio)
                              ? null
                              : _downloadSurahAudio,
                          icon: Icon(
                            _audioOfflineReady
                                ? Icons.offline_pin_rounded
                                : Icons.download_rounded,
                            size: 20,
                            color: _audioOfflineReady
                                ? Colors.green
                                : const Color(0xFF38BDF8),
                          ),
                        ),
                        // دائرة تقدم حتمية + النسبة أسفلها (لا تتقاطع مع الزر).
                        if (_downloadProgress != null)
                          _SurahDownloadProgressBadge(
                              progress: _downloadProgress!),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () async {
                        const speeds = [0.5, 0.75, 1.0, 1.25, 1.5];
                        final idx = speeds.indexOf(_speed);
                        final next = speeds[(idx + 1) % speeds.length];
                        setState(() => _speed = next);
                        await _player.setSpeed(_speed);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Text('${_speed}x',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF38BDF8))),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      tooltip: tr('إعادة تشغيل السورة', 'Restart Surah', 'Sureyi Yeniden Başlat'),
                      onPressed: () async {
                        await _playFromAyah(0);
                        _scrollToAyahNumber(1, flash: true);
                      },
                      icon: const Icon(Icons.replay_rounded, size: 19),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      tooltip: tr('تكرار السورة', 'Repeat Surah'),
                      onPressed: () => setState(() => _repeatSurah = !_repeatSurah),
                      icon: Icon(Icons.repeat_rounded,
                          size: 19,
                          color: _repeatSurah ? const Color(0xFF38BDF8) : null),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      tooltip: tr('السورة التالية تلقائياً', 'Auto Next'),
                      onPressed: () =>
                          setState(() => _autoNextSurah = !_autoNextSurah),
                      icon: Icon(Icons.skip_next_rounded,
                          size: 20,
                          color: _autoNextSurah ? const Color(0xFF38BDF8) : null),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      tooltip: tr('مؤقت قبل النوم', 'Sleep Timer'),
                      onPressed: _openSleepTimerDialog,
                      icon: const Icon(Icons.bedtime_rounded, size: 19),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomTranslitStrip() {
    if (_ayahs.isEmpty) return const SizedBox.shrink();
    final activeIdx =
        (_indexOfAyahNumber(_activeAyahNumber) ?? 0).clamp(0, _ayahs.length - 1);
    final ayah = _ayahs[activeIdx] as Map<String, dynamic>;
    final numInSurah = (ayah['numberInSurah'] as int?) ?? (activeIdx + 1);
    final rawText = stripLeadingBasmala(
      _surahNumber,
      activeIdx,
      (ayah['text'] ?? '').toString(),
    );
    final words = rawText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const SizedBox.shrink();

    final segKey = '${_currentReciter.quranComId}_$_surahNumber:$numInSurah';
    final segs = QuranAudioManager.instance.wordSegments[segKey];
    final posMs = QuranAudioManager.instance.currentPositionMs;
    final effectiveProgress = ((_ayahProgress - 0.04) / 0.90).clamp(0.0, 1.0);

    final weights = words
        .map((w) => max(1, w.replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '').length))
        .toList();
    final totalW = weights.fold<int>(0, (a, b) => a + b);
    int acc = 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white : Colors.black87;
    final isTr = widget.appLang == 'tr';

    final spans = <TextSpan>[];
    for (int i = 0; i < words.length; i++) {
      bool isSpoken = !_isPlaying;
      if (_isPlaying) {
        final adjPosMs = (posMs + _syncOffsetMs).clamp(0, 9999999);
        final adjProgress = (effectiveProgress + (_syncOffsetMs / 4000.0)).clamp(0.0, 1.0);
        if (segs != null && segs.isNotEmpty) {
          final match = segs.firstWhere(
            (e) => e[0] == i + 1,
            orElse: () => i < segs.length ? segs[i] : segs.last,
          );
          isSpoken = adjPosMs >= match[1];
        } else {
          final startRatio = acc / totalW;
          acc += weights[i];
          isSpoken = adjProgress >= startRatio;
        }
      }
      final tWord = transliterateQuranWord(words[i], turkish: isTr);
      spans.add(TextSpan(
        text: i == words.length - 1 ? '$tWord ($numInSurah)' : '$tWord ',
        style: TextStyle(
          color: isSpoken ? baseColor : baseColor.withOpacity(0.30),
          fontWeight: isSpoken && _isPlaying ? FontWeight.w600 : FontWeight.normal,
        ),
      ));
    }

    if (_isPlaying && _translitScrollCtrl.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_translitScrollCtrl.hasClients) return;
        final maxScroll = _translitScrollCtrl.position.maxScrollExtent;
        if (maxScroll > 0) {
          final target = (maxScroll * _ayahProgress).clamp(0.0, maxScroll);
          _translitScrollCtrl.jumpTo(target);
        }
      });
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1220) : const Color(0xFFF1F5F9),
        border: Border(
          top: BorderSide(color: Colors.grey.withOpacity(0.22)),
        ),
      ),
      child: SingleChildScrollView(
        controller: _translitScrollCtrl,
        scrollDirection: Axis.horizontal,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 13, height: 1.45),
            children: spans,
          ),
        ),
      ),
    );
  }
}

/// دائرة تقدّم تنزيل السورة + النسبة المئوية أسفلها.
///
/// قيمة الدائرة من [SurahDownloadProgress] (ملفات متحقَّق منها فعلًا)،
/// ولا تصل إلى 100% إلا عند اكتمال كل الآيات.
class _SurahDownloadProgressBadge extends StatelessWidget {
  const _SurahDownloadProgressBadge({required this.progress});

  final SurahDownloadProgress progress;

  @override
  Widget build(BuildContext context) {
    final percent = progress.percent;
    final color = progress.isComplete ? Colors.green : const Color(0xFF38BDF8);
    return SizedBox(
      width: 42,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              value: progress.value,
              strokeWidth: 2.2,
              backgroundColor: color.withOpacity(0.18),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$percent%',
            style: TextStyle(
              fontSize: 9,
              height: 1.0,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

const Map<String, String> _kQuranEnToTr = {
'Noble Quran (Offline)': 'Kur’an-ı Kerim (Çevrimdışı)',
'Surahs (114)': 'Sureler (114)',
'Juz (30)': 'Cüzler (30)',
'Go to Bookmark': 'Yer İmine Git',
'No bookmark saved yet': 'Henüz yer imi kaydedilmedi',
'Download Audio Offline': 'Sesleri Çevrimdışı İndir',
'Page Settings': 'Sayfa Ayarları',
'Tajweed & Tashkeel Guide': 'Tecvid ve Hareke Rehberi',
'Jump to Bookmark': 'Yer İmine Git',
'No bookmark saved': 'Kayıtlı yer imi yok',
'Repeat Surah': 'Sureyi Tekrarla',
'Auto Next': 'Sonraki Sure Otomatik',
'Sleep Timer': 'Uyku Zamanlayıcısı',
'Download Offline': 'Çevrimdışı İndir',
'Restart Surah': 'Baştan Başlat',
'Change Reciter': 'Kari Değiştir',
'Cancel': 'İptal',
'Switch': 'Değiştir',
};

/// زر التشغيل الدائري:
/// - ضغطة عادية: تشغيل/إيقاف التلاوة.
/// - ضغط مطوّل لثانية: قائمة الأوضاع (استمع / تلاوة / ردد).
class _PlayHoldButton extends StatefulWidget {
  const _PlayHoldButton({
    required this.isPlaying,
    required this.onTap,
    required this.onLongPress,
  });

  final bool isPlaying;
  final VoidCallback onTap;
  final Future<void> Function() onLongPress;

  @override
  State<_PlayHoldButton> createState() => _PlayHoldButtonState();
}

class _PlayHoldButtonState extends State<_PlayHoldButton> {
  Timer? _holdTimer;
  bool _handledLongPress = false;
  bool _pressed = false;

  void _startHold() {
    _handledLongPress = false;
    setState(() => _pressed = true);
    _holdTimer?.cancel();
    _holdTimer = Timer(const Duration(milliseconds: 1000), () {
      _handledLongPress = true;
      if (mounted) setState(() => _pressed = false);
      widget.onLongPress();
    });
  }

  void _endHold({required bool fireTap}) {
    _holdTimer?.cancel();
    _holdTimer = null;
    if (mounted) setState(() => _pressed = false);
    if (fireTap && !_handledLongPress) widget.onTap();
    _handledLongPress = false;
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _startHold(),
      onPointerUp: (_) => _endHold(fireTap: true),
      onPointerCancel: (_) => _endHold(fireTap: false),
      child: CircleAvatar(
        radius: 19,
        backgroundColor: const Color(0xFF38BDF8),
        child: AnimatedScale(
          scale: _pressed ? 0.88 : 1.0,
          duration: const Duration(milliseconds: 90),
          child: Icon(
            widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.black,
            size: 22,
          ),
        ),
      ),
    );
  }
}
