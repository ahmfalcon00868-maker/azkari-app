import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/azkar_data.dart';
import 'data/floating_azkar_data.dart';
import 'screens/explore_islamic_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/quran_screen.dart';
import 'services/quran_download_engine.dart';
import 'services/quran_playback_gate.dart';
import 'screens/more_screen.dart';
import 'widgets/favorite_star_button.dart';
import 'widgets/tasbih_skins.dart';
import 'services/daily_task_completion.dart';
import 'services/favorites_store.dart';
import 'services/search_policy.dart';
import 'services/reminder_bootstrap.dart';
import 'services/widget_sync_logic.dart';
import 'services/widget_service.dart';
import 'services/widget_sync_store.dart';
import 'services/khushu_service.dart';
import 'services/notification_service.dart';
import 'services/zikr_overlay_policy.dart';
import 'services/zikr_overlay_service.dart';
import 'services/crash_report_service.dart';
import 'services/cloud_sync_service.dart';
import 'services/update_service.dart';
import 'screens/sha7nawy_payment_screen.dart';
import 'widgets/google_play_icon.dart';
import 'widgets/startup_failure_screen.dart';
import 'services/startup_diagnostics.dart';
import 'services/supabase_bootstrap.dart';
import 'services/sync/sync_engine.dart';
import 'services/sync/sync_identity.dart';
import 'services/sync/sync_remote.dart';
import 'services/sync/sync_triggers.dart';

/// صفحة التطبيق الرسمية للتحميل والمشاركة (متجر APKPure).
///
/// تُستخدم في: مشاركة التطبيق مع الأصدقاء، تقييم التطبيق، مشاركة الأذكار
/// كبطاقة/نص، ورسائل النشر. لا تُستخدم في التحديث الذاتي (انظر
/// `UpdateService`) الذي يحتاج رابط ملف APK مباشر.
const String kAppDownloadLink = 'https://apkpure.com/p/com.flc.azkari';

/// آيات قصيرة لويدجت «آية اليوم» (نص + المرجع).
const List<List<String>> kWidgetAyahPool = [
  ['﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾', 'الرعد ٢٨'],
  ['﴿وَاذْكُرْ رَبَّكَ إِذَا نَسِيتَ﴾', 'الكهف ٢٤'],
  ['﴿وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ﴾', 'الطلاق ٣'],
  ['﴿فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ﴾', 'البقرة ١٥٢'],
  ['﴿وَسَبِّحْ بِحَمْدِ رَبِّكَ قَبْلَ طُلُوعِ الشَّمْسِ وَقَبْلَ غُرُوبِهَا﴾', 'طه ١٣٠'],
  ['﴿إِنَّ مَعَ الْعُسْرِ يُسْرًا﴾', 'الشرح ٦'],
  ['﴿وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ﴾', 'البقرة ١٨٦'],
];

const List<String> kSplashVerses = [
'﴿وَاذْكُرْ رَبَّكَ إِذَا نَسِيتَ﴾',
'﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾',
'﴿فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ﴾',
'﴿وَسَبِّحْ بِحَمْدِ رَبِّكَ قَبْلَ طُلُوعِ الشَّمْسِ وَقَبْلَ غُرُوبِهَا﴾',
'﴿وَالذَّاكِرِينَ اللَّهَ كَثِيرًا وَالذَّاكِرَاتِ أَعَدَّ اللَّهُ لَهُمْ مَغْفِرَةً وَأَجْرًا عَظِيمًا﴾',
];

String stripAllTashkeel(String input) {
  return input.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'), '');
}

Widget buildHighlightedSearchText(
  String text,
  String query, {
  TextStyle? baseStyle,
  Color highlightColor = const Color(0xFFF59E0B),
  int maxLines = 2,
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
    if (r.$1 > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, r.$1)));
    }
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
  if (cursor < text.length) {
    spans.add(TextSpan(text: text.substring(cursor)));
  }
  return RichText(
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    textDirection: textDirection,
    text: TextSpan(style: baseStyle, children: spans),
  );
}

const List<String> kFloatingAzkarPool = [
'سبحان الله وبحمده',
'سبحان الله العظيم',
'أستغفر الله العظيم وأتوب إليه',
'الحمد لله رب العالمين',
'لا إله إلا الله وحده لا شريك له',
'الله أكبر كبيرا والحمد لله كثيرا',
'لا حول ولا قوة إلا بالله العلي العظيم',
'لا إله إلا أنت سبحانك إني كنت من الظالمين',
'اللهم صل وسلم وبارك على نبينا محمد',
'صل على رسول الله محمد',
'صل على محمد وآل محمد',
'حسبي الله لا إله إلا هو عليه توكلت',
'سبحان الله والحمد لله ولا إله إلا الله والله أكبر',
'اللهم إني أسألك الهدى والتقى والعفاف والغنى',
'رب اغفر لي ولوالدي وللمؤمنين',
'اللهم أعني على ذكرك وشكرك وحسن عبادتك',
'يا حي يا قيوم برحمتك أستغيث',
'اللهم إنك عفو تحب العفو فاعف عني',
'رضيت بالله ربا وبالإسلام دينا وبمحمد صلى الله عليه وسلم نبيا',
'اللهم بارك لنا في أوقاتنا وأعمالنا',
'تذكير: حان وقت ذكر الله وأذكار الصباح والمساء',
'تذكير: لا تنس الصلاة في وقتها والخشوع فيها',
'تذكير: اقرأ وردك اليومي من القرآن الكريم',
'اللهم ارزقنا حسن الخاتمة وثبت قلوبنا على دينك',
'أصبحنا وأصبح الملك لله والحمد لله',
'أمسينا وأمسى الملك لله والحمد لله',
'باسمك اللهم أموت وأحيا',
'سبحان الله وبحمده عدد خلقه ورضا نفسه وزنة عرشه ومداد كلماته',
'اللهم اجعل القرآن ربيع قلوبنا ونور صدورنا',
'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار',
'اللهم اغفر للمسلمين والمسلمات الأحياء منهم والأموات',
'أستغفر الله الذي لا إله إلا هو الحي القيوم وأتوب إليه',
];

class SoundEffectsService {
  static final SoundEffectsService instance = SoundEffectsService._();
  SoundEffectsService._();

  Future<void> init() async {}
  Future<void> playTap() async {}
  Future<void> playChime33() async {}
}

String toEnglishTranslit(String ar) {
  final clean = ar.replaceAll(RegExp(r'[ً-ٰٟ]'), '').trim();
  if (clean.contains('الله لا إله إلا هو الحي القيوم')) {
    return 'Allahu la ilaha illa Huwal-Hayyul-Qayyum... (Ayat Al-Kursi)';
  }
  if (clean.contains('قل هو الله أحد')) return 'Qul Huwa Allahu Ahad... (Al-Ikhlas)';
  if (clean.contains('قل أعوذ برب الفلق')) return 'Qul A’udhu bi-Rabbil-Falaq... (Al-Falaq)';
  if (clean.contains('قل أعوذ برب الناس')) return 'Qul A’udhu bi-Rabbin-Nas... (An-Nas)';
  if (clean.contains('أصبحنا وأصبح الملك لله')) return 'Asbahna wa asbahal-mulku lillah, wal-hamdulillahi...';
  if (clean.contains('أمسينا وأمسى الملك لله')) return 'Amsayna wa amsal-mulku lillah, wal-hamdulillahi...';
  if (clean.contains('اللهم أنت ربي لا إله إلا أنت')) return 'Allahumma Anta Rabbi la ilaha illa Anta... (Sayyid Al-Istighfar)';
  if (clean.contains('رضيت بالله ربا')) return 'Raditu billahi Rabban wa bil-Islami dinan wa bi-Muhammadin nabiyya.';
  if (clean.contains('حسبي الله لا إله إلا هو')) return 'Hasbiyallahu la ilaha illa Huwa alayhi tawakkaltu.';
  if (clean.contains('بسم الله الذي لا يضر مع اسمه')) return 'Bismillahil-ladhi la yadurru ma’asmihi shay’un fil-ardi wa la fis-sama’.';
  if (clean.contains('سبحان الله وبحمده')) return 'SubhanAllahi wa bihamdih.';
  if (clean.contains('أستغفر الله')) return 'Astaghfirullahal-Azim wa atubu ilayh.';
  if (clean.contains('اللهم صل')) return 'Allahumma salli wa sallim ala Nabiyyina Muhammad.';
  if (clean.contains('يا مقلب القلوب')) return 'Ya Muqallibal-qulubi thabbit qalbi ala dinik.';
  if (clean.contains('الحمد لله')) return 'Alhamdulillah.';
  if (clean.contains('لا إله إلا الله وحده لا شريك له')) return 'La ilaha illAllahu wahdahu la sharika lah...';
  if (clean.contains('أعوذ بكلمات الله التامات')) return 'A’udhu bi-kalimatillahit-tammati min sharri ma khalaq.';
  if (clean.contains('يا حي يا قيوم')) return 'Ya Hayyu Ya Qayyum bi-rahmatika astaghith.';
  if (clean.contains('اللهم عافني في بدني')) return 'Allahumma afini fi badani, Allahumma afini fi sam’i...';
  if (clean.contains('اللهم إني أعوذ بك من الهم')) return 'Allahumma inni a’udhu bika minal-hammi wal-hazan...';
  if (clean.contains('اللهم إني أسألك العفو والعافية')) return 'Allahumma inni as’alukal-afwa wal-afiyah fid-dunya wal-akhirah.';
  // General phonetic fallback
  const map = {
'ا': 'a', 'أ': 'a', 'إ': 'i', 'آ': 'aa', 'ب': 'b', 'ت': 't', 'ث': 'th',
'ج': 'j', 'ح': 'h', 'خ': 'kh', 'د': 'd', 'ذ': 'dh', 'ر': 'r', 'ز': 'z',
'س': 's', 'ش': 'sh', 'ص': 's', 'ض': 'd', 'ط': 't', 'ظ': 'z', 'ع': '’',
'غ': 'gh', 'ف': 'f', 'ق': 'q', 'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n',
'ه': 'h', 'و': 'w', 'ي': 'y', 'ى': 'a', 'ة': 'h', 'ء': '’', 'ئ': 'y',
'ؤ': 'w', ' ': ' ', '\n': '\n',
  };
  final buf = StringBuffer();
  for (final r in clean.runes) {
    final ch = String.fromCharCode(r);
    buf.write(map[ch] ?? '');
  }
  return buf.toString();
}


String translateShortZikr(String ar, String lang) {
  if (lang == 'ar') return ar;
  const enMap = {
'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ': 'SubhanAllahi wa bihamdih (Glory and praise be to Allah)',
'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ': 'Astaghfirullahal-Azim wa atubu ilayh',
'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ': 'Alhamdulillahi Rabbil-Alamin',
'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ': 'Allahumma salli wa sallim ala Nabiyyina Muhammad',
'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ': 'La hawla wa la quwwata illa billah',
'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ': 'La ilaha illa Anta subhanaka inni kuntu minaz-zalimin',
'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ': 'SubhanAllah, Alhamdulillah, La ilaha illAllah, Allahu Akbar',
'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ': 'HasbiyAllahu la ilaha illa Huwa alayhi tawakkaltu',
  };
  const trMap = {
'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ': 'Subhanallahi ve bihamdih',
'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ': 'Estağfirullah el-Azim ve etübü ileyh',
'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ': 'Elhamdülillahi Rabbil-Alemin',
'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ': 'Allahümme salli ve sellim ala Nebiyyina Muhammed',
'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ': 'La havle ve la kuvvete illa billah',
'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ': 'La ilahe illa Ente subhaneke inni küntü minez-zalimin',
'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ': 'Subhanallah, Elhamdülillah, La ilahe illallah, Allahu Ekber',
'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ': 'Hasbiyallahu la ilahe illa Hu aleyhi tevekkeltü',
  };
  if (lang == 'tr') return trMap[ar] ?? ar;
  return enMap[ar] ?? ar;
}

String lightTashkeel(String text) {
  var out = text.replaceAll(RegExp(r'[\u064E\u064F\u0650\u0652]'), '');
  const criticalWords = <String, String>{
'الجبن': 'الجُبنِ',
'جبن': 'جُبنٍ',
'البخل': 'البُخلِ',
'بخل': 'بُخلٍ',
'غلبة الدين': 'غَلَبةِ الدَّينِ',
'قهر الرجال': 'قَهرِ الرجال',
'العجز': 'العَجزِ',
'الكسل': 'الكَسَلِ',
'الهم والحزن': 'الهَمِّ والحَزَنِ',
'الضر': 'الضُّرِّ',
'الشرك': 'الشِّركِ',
'الخبث والخبائث': 'الخُبُثِ والخَبائِثِ',
'الخبث': 'الخُبُثِ',
'البرص': 'البَرَصِ',
'الجنون': 'الجُنونِ',
'الجذام': 'الجُذامِ',
'سيئ الأسقام': 'سَيِّئِ الأَسقامِ',
'سيء الأسقام': 'سَيِّئِ الأَسقامِ',
'درك الشقاء': 'دَرَكِ الشَّقاءِ',
'جهد البلاء': 'جَهدِ البَلاءِ',
'سوء القضاء': 'سُوءِ القَضاءِ',
'شماتة الأعداء': 'شَماتَةِ الأَعداءِ',
'عذاب القبر': 'عَذابِ القَبرِ',
'فتنة المحيا والممات': 'فِتنةِ المَحيا والمَماتِ',
'الذل': 'الذُّلِّ',
'القلة': 'القِلَّةِ',
'الفقر': 'الفَقرِ',
'الكفر': 'الكُفرِ',
'سخطك': 'سَخَطِكَ',
'عقوبتك': 'عُقوبَتِكَ',
'زوال نعمتك': 'زَوالِ نِعمَتِكَ',
'تحول عافيتك': 'تَحَوُّلِ عافِيَتِكَ',
'فجاءة نقمتك': 'فُجاءَةِ نِقمَتِكَ',
'الردى': 'الرَّدى',
'الهدم': 'الهَدمِ',
'الغرق': 'الغَرَقِ',
'الحرق': 'الحَرَقِ',
'الهرم': 'الهَرَمِ',
'أشرك': 'أُشرِكَ',
'أضل': 'أَضِلَّ',
'أزل': 'أَزِلَّ',
'أظلم': 'أَظلِمَ',
'أجهل': 'أَجهَلَ',
'يجهل علي': 'يُجهَلَ عَلَيَّ',
  };
  criticalWords.forEach((k, v) {
    if (out.contains(k)) out = out.replaceAll(k, v);
  });
  return out;
}

String formatHijriAndGregorian(DateTime date, String lang) {
  const weekDaysAr = [
'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
  ];
  const weekDaysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const weekDaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  const hijriMonthsAr = [
'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة'
  ];
  const hijriMonthsEn = [
'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah',
'Rajab', 'Sha’ban', 'Ramadan', 'Shawwal', 'Dhul-Qi’dah', 'Dhul-Hijjah'
  ];
  const hijriMonthsTr = [
'Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir', 'Cemaziyelevvel', 'Cemaziyelahir',
'Recep', 'Şaban', 'Ramazan', 'Şevval', 'Zilkade', 'Zilhicce'
  ];
  final jd = (date.millisecondsSinceEpoch / 86400000).floor() + 2440588;
  final l = jd - 1948440 + 10632;
  final n = ((l - 1) / 10631).floor();
  final l2 = l - 10631 * n + 354;
  final j = ((10985 - l2) / 5316).floor() * ((50 * l2) / 17719).floor() +
      (l2 / 5670).floor() * ((43 * l2) / 15238).floor();
  final l3 = l2 -
      ((30 - j) / 15).floor() * ((17719 * j) / 50).floor() -
      (j / 16).floor() * ((15238 * j) / 43).floor() +
      29;
  final hMonth = ((24 * l3) / 709).floor();
  final hDay = l3 - ((709 * hMonth) / 24).floor();
  final hYear = 30 * n + j - 30;

  final wIdx = (date.weekday - 1).clamp(0, 6);
  final mIdx = (hMonth - 1).clamp(0, 11);
  final gStr = '${date.day}/${date.month}/${date.year}';
  if (lang == 'tr') {
    return '${weekDaysTr[wIdx]} • $hDay ${hijriMonthsTr[mIdx]} $hYear • $gStr';
  }
  if (lang == 'en') {
    return '${weekDaysEn[wIdx]} • $hDay ${hijriMonthsEn[mIdx]} $hYear AH • $gStr';
  }
  return '${weekDaysAr[wIdx]} • $hDay ${hijriMonthsAr[mIdx]} $hYear هـ • $gStr';
}

class AppColors {
  static const Color primaryBlue = Color(0xFF0D47A1);
  static const Color skyBlue = Color(0xFF38BDF8);
  static const Color midBlue = Color(0xFF0288D1);

  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFF5F7FA);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF101010);
  static const Color borderDark = Color(0xFF222222);
  static const Color primaryDark = Color(0xFF4FC3F7);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFA0AEC0);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installStartupErrorHandlers();
  // منطقة محمية: أي خطأ غير مُلتقَط كان يُبتلع سابقًا بلا أثر. الآن يُسجَّل
  // ويُطبع، ولا يمنع الواجهة من الظهور.
  await runZonedGuarded<Future<void>>(
    _bootstrap,
    (Object error, StackTrace stack) {
      StartupDiagnostics.instance.error('uncaught-async', error, stack);
    },
  );
}

/// يجعل كل خطأ مرئيًا: في Logcat قبلًا، وفي شاشة الفشل عند الحاجة.
void _installStartupErrorHandlers() {
  FlutterError.onError = (FlutterErrorDetails details) {
    StartupDiagnostics.instance
        .error('framework', details.exception, details.stack);
    // يُبقي السلوك القديم (طباعة الخطأ) لكن بعد تسجيله.
    FlutterError.presentError(details);
  };
  ui.PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    // سابقًا كانت `return true` وحدها: ابتلاع صامت كامل لكل خطأ غير متزامن.
    StartupDiagnostics.instance.error('platform-dispatcher', error, stack);
    // نُرجع true كي لا يُسقط خطأ في خدمة اختيارية التطبيق كله؛ لكنه لم يعد صامتًا.
    return true;
  };
}

/// مسار الإقلاع الأساسي: كل ما هو إلزامي لرسم أول إطار فقط.
///
/// ما لا يجوز أن يمنع الفتح: الصوت في الخلفية، الإشعارات، المزامنة السحابية،
/// الإنترنت. كلها إما بمهلة صريحة هنا أو مؤجّلة إلى ما بعد أول إطار.
Future<void> _bootstrap() async {
  StartupDiagnostics.instance.phase('bootstrap-start');

  await guardedStartup(
    'orientation',
    () => SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    timeout: const Duration(seconds: 3),
  );

  // صوت الخلفية: يُنتظر لأنه يُستخدم في أول إطار (آية البدء)، لكن بمهلة صريحة
  // حتى لا يُعلّق الإقلاع على أي جهاز.
  await guardedStartup(
    'audio-background',
    () => JustAudioBackground.init(
      androidNotificationChannelId: 'com.flc.azkari.channel.audio',
      androidNotificationChannelName: 'تلاوة القرآن الكريم • أذكاري',
      androidNotificationIcon: 'drawable/ic_notification',
      androidNotificationOngoing: false,
      androidStopForegroundOnPause: true,
      notificationColor: const Color(0xFF0288D1),
    ),
    timeout: const Duration(seconds: 6),
  );

  final prefs = await loadPrefsSafely();
  if (prefs == null) {
    // فشل التخزين: رسالة مفهومة + إعادة محاولة، لا شاشة بيضاء ولا حذف بيانات.
    StartupDiagnostics.instance.error(
      'storage-unavailable',
      'SharedPreferences.getInstance() failed twice',
    );
    runApp(
      StartupFailureApp(
        lang: _deviceLanguageCode(),
        loadPrefs: loadPrefsSafely,
        onReady: _startApplication,
      ),
    );
    return;
  }
  _startApplication(prefs);
}

/// يفتح التطبيق الحقيقي ثم يؤجّل كل تهيئة اختيارية إلى ما بعد أول إطار.
void _startApplication(SharedPreferences prefs) {
  runApp(AzkariApp(prefs: prefs));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _initOptionalServices();
  });
}

/// تهيئة الخدمات الاختيارية: لا شيء منها يستطيع منع الواجهة من الظهور.
///
/// S1 من طبقة المزامنة: تهيئة عميل Supabase هنا فقط (بعد أول إطار).
/// لا تنشئ جلسة، ولا تُزامن، ولا تعتمد على الشبكة ولا تمنع الإقلاع.
Future<void> _initOptionalServices() async {
  await guardedStartup(
    'supabase-client',
    () => SupabaseBootstrap.instance.start(),
    timeout: const Duration(seconds: 10),
  );

  await guardedStartup(
    'notifications',
    () => NotificationService.instance.init(),
    timeout: const Duration(seconds: 6),
  );

  // S4: مُشغِّلات المزامنة. لا شيء يعمل ما دام SyncFlags.enabled == false،
  // وحتى عند التفعيل لا تبدأ إلا بعد جهوزية المصادقة (الجلسة من S3).
  await guardedStartup(
    'sync-triggers',
    () async {
      if (!SyncFlags.enabled) return;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      SyncTriggers.instance.attach(
        SyncEngine(
          prefs: prefs,
          remote: SupabaseSyncRemote(),
          // بوابة S4: ensureIdentity + توكن جلسة فعلي + تطابق
          // currentUser.id مع هوية S3. تُعيد null ⇒ needsAuth بلا شبكة.
          resolveUid: SyncIdentityGate.supabase().resolveUid,
        ),
      );
      SyncTriggers.instance.start();
    },
    timeout: const Duration(seconds: 5),
  );
}

/// قراءة التخزين المحلي بمحاولتين ومهلة لكل محاولة. تعيد `null` عند الفشل
/// بدل رمي استثناء يُسقط الإقلاع.
Future<SharedPreferences?> loadPrefsSafely() async {
  const int attempts = 2;
  for (int attempt = 1; attempt <= attempts; attempt++) {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 6));
      StartupDiagnostics.instance.phase('storage-ready(attempt=$attempt)');
      return prefs;
    } catch (error, stack) {
      StartupDiagnostics.instance.error('storage-attempt-$attempt', error, stack);
      if (attempt < attempts) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
  }
  return null;
}

/// لغة شاشة الفشل: من الجهاز مباشرة (لا نعتمد على التخزين لأنه هو الفاشل).
String _deviceLanguageCode() {
  final String code =
      ui.PlatformDispatcher.instance.locale.languageCode.toLowerCase();
  if (code == 'tr') return 'tr';
  if (code == 'en') return 'en';
  return 'ar';
}

class AzkariApp extends StatefulWidget {
  final SharedPreferences prefs;
  const AzkariApp({super.key, required this.prefs});

  @override
  State<AzkariApp> createState() => _AzkariAppState();
}

class _AzkariAppState extends State<AzkariApp> with WidgetsBindingObserver {
  late bool isDarkMode;
  late String appLang; // 'ar', 'en', 'tr'
  bool get isEnglish => appLang == 'en';
  bool get isTurkish => appLang == 'tr';
  set isEnglish(bool v) => appLang = v ? 'en' : 'ar';
  late bool buttonSoundEnabled;
  late bool hapticEnabled;
  late double fontScale;
  late String azkarFontFamily;
  late bool minimalTashkeel;
  late bool autoNext;
  late bool showProgress;
  late bool showSource;
  late bool collapseCompletedAzkar;
  late bool dailyAudio;
  late bool morningReminder;
  late bool eveningReminder;
  late bool sleepReminder;
  late bool floatingEnabled;
  late int floatingIntervalMinutes;
  late int tasbihCount;
  late int tasbihLifetime;
  late String tasbihPhrase;
  late Map<String, int> tasbihCountsByPhrase;

  /// علامات مائية لكل ذكر: آخر مجموع ضغطات استهلكه التطبيق من سجل الويدجت
  /// الأصلي (`widget_totals`). تُحفظ مع العدّادات في كتابة واحدة.
  Map<String, int> widgetTotalsSeen = <String, int>{};

  /// مفتاح الحالة الذرّية لمزامنة الويدجت:
  /// العدّادات + العلامات المائية + الإجمالي + الذكر + **المراجعة المستهلكة**.
  static const String kWidgetSyncStateKey = 'widget_sync_state';

  /// آخر مراجعة ويدجت استوعبها التطبيق. تُحفظ **داخل** [kWidgetSyncStateKey]
  /// ليكون استهلاك الضغطات والمراجعة عملية واحدة غير قابلة للانقسام.
  int widgetRevisionSeen = 0;

  /// تخزين متين (ملف + fsync) لحالة المزامنة الحرجة.
  WidgetSyncStore? _widgetSyncStore;
  WidgetSyncStore get widgetSyncStore =>
      _widgetSyncStore ??= WidgetSyncStore(prefs: widget.prefs);
  late int currentStreak;
  late int bestStreak;
  late int totalAzkarCompleted;
  late String lastActiveDate;
  late String firstInstallDate;
  late bool hasRatedPromptShown;
  late bool taskMorningDone;
  late bool taskEveningDone;
  late bool taskSleepDone;
  late bool taskMulkDone;
  late bool taskKahfDone;
  late String tasksDate;
  late String fbUserName;
  late String fbUserPhoto;
  late List<ZikrItem> azkarList;
  late List<Map<String, dynamic>> customAzkar;
  late List<String> customTasbihPhrases;
  late bool onboardingDone;
  late String reminderMode; // 'notification' or 'overlay'
  late bool dailyAyahEnabled;
  late int dailyAyahIndex;
  late Map<int, Map<String, dynamic>> editedAzkarOverrides;
  late Set<int> deletedAzkarIds;
  late String lastDailyAyahDate;
  late String lastStartupAudioDate;
  late String lastDoubleRewardPromptDate;
  late List<String> activeDaysHistory;

  /// تاريخ آخر تصفير يومي لعدادات الأذكار (YYYY-MM-DD).
  late String lastAzkarResetDate;

  /// عدد التسبيحات المطلوبة للدورة الواحدة (0 = مفتوح بلا حد).
  late int tasbihTarget;
  Timer? _midnightTimer;

  /// مستمع أحداث خدمة الذكر العائم الأصلية.
  StreamSubscription<ZikrOverlayEvent>? _overlaySub;

  /// آخر خطأ حقيقي في الذكر العائم (لا يُبتلع).
  String? _overlayError;

  bool _overlayGranted = false;
  bool _overlayRunning = false;

  /// الميزة مطلوبة (مفتاحها مفعّل) لكن الخدمة متوقفة — تُعرض دعوة صريحة
  /// للتشغيل بدل تشغيلها تلقائيًا عند فتح التطبيق.
  bool _overlayNeedsStart = false;

  /// مختصر آخر عطل أصلي مسجَّل (يُقرأ من الطبقة الأصلية، لا يُبتلع).
  String? _crashSummary;
  bool _crashLoaded = false;

  /// مسار بدأه المستخدم: ضغط «تجربة الآن» ← فُتحت شاشة الصلاحية ← عاد للتطبيق.
  /// عندها فقط نُكمل التشغيل بعد منح الصلاحية (وليس عند فتح التطبيق).
  bool _startAfterPermission = false;
  Map<String, Object?> _overlayDiag = <String, Object?>{};
  Timer? _saveDebounce;
  final ap.AudioPlayer _splashAudioPlayer = ap.AudioPlayer();
  final ap.AudioPlayer _salawatPlayer = ap.AudioPlayer();

  String tr(String ar, String en, [String? trText]) {
    if (appLang == 'tr') return trText ?? kEnToTrUi[en] ?? en;
    if (appLang == 'en') return en;
    return ar;
  }

  void showLanguagePicker(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(
              tr('اختر اللغة', 'Choose Language', 'Dil Seçin'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final item in const [
              ('ar', 'العربية', 'Arabic'),
              ('en', 'English', 'İngilizce'),
              ('tr', 'Türkçe', 'Turkish'),
            ])
              ListTile(
                leading: const Icon(Icons.public_rounded, color: AppColors.skyBlue),
                title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: appLang == item.$1
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.skyBlue)
                    : null,
                onTap: () {
                  appLang = item.$1;
                  saveAllState(resyncTimers: false);
                  Navigator.pop(bCtx);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void playTapFeedback({bool stronger = false, bool silentChime = false}) {
    if (hapticEnabled) {
      if (stronger) {
        HapticFeedback.vibrate();
        Future.delayed(
          const Duration(milliseconds: 65),
          () => HapticFeedback.heavyImpact(),
        );
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  /// شكل السبحة المختار (0..4).
  int get sabhaSkinIndex => widget.prefs.getInt('sabhaSkin') ?? 0;

  /// يزامن ويدجت الشاشة الرئيسية بالعداد الحالي للسبحة.
  ///
  /// ويحفظ «خط الأساس» (الذكر + العدّاد) الذي صار الويدجت يعرضه، ليُحسب في
  /// المزامنة التالية عدد الضغطات الجديدة فقط دون مضاعفة.
  void syncTasbihWidget() {
    WidgetService.instance.syncTasbih(
      zikr: tasbihPhrase,
      count: tasbihCount,
      lifetime: tasbihLifetime,
    );
    widget.prefs.setString('widget_pushed_zikr', tasbihPhrase);
    widget.prefs.setInt('widget_pushed_count', tasbihCount);
  }

  /// يزامن ويدجت «آية اليوم» مع حالة ورد الأذكار.
  void syncAyahWidget() {
    final idx = DateTime.now().difference(DateTime(2024)).inDays.abs() %
        kWidgetAyahPool.length;
    final ayah = kWidgetAyahPool[idx];
    WidgetService.instance.syncAyah(
      ayah: ayah[0],
      reference: ayah[1],
      morningDone: taskMorningDone,
      eveningDone: taskEveningDone,
    );
  }

  List<Color> get sabhaColors {
    final skin = widget.prefs.getInt('sabhaSkin') ?? 0;
    switch (skin) {
      case 1:
        return const [Color(0xFF065F46), Color(0xFF10B981)];
      case 2:
        return const [Color(0xFF92400E), Color(0xFFD97706)];
      case 3:
        return const [Color(0xFF0F172A), Color(0xFF334155)];
      default:
        return const [Color(0xFF0D47A1), Color(0xFF0288D1)];
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // بوابة صوت التلاوة: تُقرأ لحظة قرار صوت الذكر من حالة المشغّل الفعلية
    // (وتستمر في الخلفية بعد إغلاق شاشة القرآن).
    QuranPlaybackGate.probe =
        () => QuranAudioManager.instance.player.playing;
    // تنظيف مفتاح ميزة «التسبيح بأزرار الصوت» التي أُزيلت نهائيًا.
    // حذف مفتاح واحد فقط؛ لا يمسّ أي إعداد آخر للمستخدم.
    widget.prefs.remove('volumeButtonsEnabled');
    // مدير التنزيلات: لقطة حالة لحفظ ما كان جاريًا (للاستئناف بعد الإغلاق)،
    // وليست دليلًا على الاكتمال — الملفات تبقى المرجع.
    QuranDownloadEngine.instance.persist =
        (json) => widget.prefs.setString('quranDownloadTasksV1', json);
    QuranDownloadEngine.instance
        .restoreFromJson(widget.prefs.getString('quranDownloadTasksV1'));
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // كل ما هنا اختياري: فشله أو تعليقه لا يجوز أن يمنع الواجهة (ظهرت أصلًا).
      await guardedStartup(
        'notification-permission',
        () async {
          final plugin = FlutterLocalNotificationsPlugin();
          await plugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission();
          // أذونات الإشعارات وتنبيهات المواعيد الدقيقة (أندرويد 13+ و14+).
          await NotificationService.instance.requestPermissions();
        },
        timeout: const Duration(seconds: 6),
      );
      // المزامنة تحتاج إنترنت: بلا إنترنت تفشل بهدوء ولا تؤثر على المحتوى.
      await guardedStartup(
        'subscription-sync',
        () => AzkariProManager.syncServerSubscription(widget.prefs),
        timeout: const Duration(seconds: 10),
      );
      if (mounted) setState(() {});
    });
    Timer.periodic(const Duration(minutes: 1), (_) async {
      if (!mounted) return;
      try {
        final granted = await AzkariProManager.recordActiveMinuteAndCheckSecretReward(widget.prefs);
        if (granted && mounted) setState(() {});
      } catch (_) {
        // عدّاد الدقائق ليس حرجًا: فشله لا يمسّ الاستخدام.
      }
    });
    SoundEffectsService.instance.init();
    _loadPrefsFromDisk();
    _rebuildAzkarList();
    resetDailyAzkarIfNeeded();
    _scheduleMidnightReset();
    // مهم: نقرأ حالة الويدجت أولاً ثم نكتبها، حتى لا يعود ذكر قديم عند الفتح.
    _pullTasbihFromWidget();
    syncAyahWidget();
    _syncReminders();
    _initFloatingOverlay();
    _playStartupAyahAudio();
  }

  Future<void> _playStartupAyahAudio() async {
    final today = DateTime.now().toIso8601String().split('T').first;
    if (!dailyAudio || lastStartupAudioDate == today) return;
    lastStartupAudioDate = today;
    widget.prefs.setString('lastStartupAudioDate', today);
    try {
      await _splashAudioPlayer.play(ap.AssetSource('audio/splash_ayah.mp3'));
    } catch (_) {}
  }

  void _loadPrefsFromDisk() {
    final p = widget.prefs;
    final today = DateTime.now().toIso8601String().split('T').first;

    isDarkMode = p.getBool('darkMode') ?? true;
    appLang = p.getString('appLang') ?? ((p.getBool('isEnglish') ?? false) ? 'en' : 'ar');
    buttonSoundEnabled = p.getBool('buttonSoundEnabled') ?? true;
    hapticEnabled = p.getBool('hapticEnabled') ?? true;
    fontScale = p.getDouble('fontScale') ?? 1.0;
    azkarFontFamily = p.getString('azkarFontFamily') ?? 'NotoKufi';
    minimalTashkeel = p.getBool('minimalTashkeel') ?? true;
    autoNext = p.getBool('autoNext') ?? true;
    showProgress = p.getBool('showProgress') ?? true;
    showSource = p.getBool('showSource') ?? true;
    collapseCompletedAzkar = p.getBool('collapseCompletedAzkar') ?? false;
    dailyAudio = p.getBool('dailyAudio') ?? true;
    morningReminder = p.getBool('morningReminder') ?? true;
    eveningReminder = p.getBool('eveningReminder') ?? true;
    sleepReminder = p.getBool('sleepReminder') ?? true;
    floatingEnabled = p.getBool('floatingEnabled') ?? false;
    floatingIntervalMinutes = p.getInt('floatingIntervalMinutes') ?? 60;
    onboardingDone = p.getBool('onboardingDone') ?? false;
    reminderMode = p.getString('reminderMode') ?? 'notification';
    dailyAyahEnabled = p.getBool('dailyAyahEnabled') ?? true;
    dailyAyahIndex = p.getInt('dailyAyahIndex') ?? 0;
    customTasbihPhrases = p.getStringList('customTasbihPhrases') ?? [];
    lastAzkarResetDate = p.getString('lastAzkarResetDate') ?? '';
    tasbihTarget = p.getInt('tasbihTarget') ?? 33;

    editedAzkarOverrides = {};
    final edRaw = p.getString('editedAzkarOverrides');
    if (edRaw != null) {
      try {
        final decoded = jsonDecode(edRaw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          final id = int.tryParse(k);
          if (id != null && v is Map<String, dynamic>) {
            editedAzkarOverrides[id] = v;
          }
        });
      } catch (_) {}
    }
    deletedAzkarIds = (p.getStringList('deletedAzkarIds') ?? [])
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toSet();
    tasbihPhrase =
        p.getString('tasbihPhrase') ?? 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ';
    tasbihLifetime = p.getInt('tasbihLifetime') ?? 0;

    final mapRaw = p.getString('tasbihCountsByPhrase');
    tasbihCountsByPhrase = {};
    if (mapRaw != null) {
      try {
        final decoded = jsonDecode(mapRaw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          tasbihCountsByPhrase[k] = (v as num).toInt();
        });
      } catch (_) {}
    }
    // الحالة الذرّية (إن وُجدت) هي الأحدث: تحمل العدّادات والعلامات المائية
    // والإجمالي في كتابة واحدة، فلا يمكن أن تتضاعف ضغطات أو تُفقد.
    final WidgetSyncState? syncState =
        WidgetSyncState.tryParse(p.getString(kWidgetSyncStateKey));
    if (syncState != null) {
      if (syncState.counts.isNotEmpty) {
        tasbihCountsByPhrase = Map<String, int>.from(syncState.counts);
      }
      widgetTotalsSeen = Map<String, int>.from(syncState.watermarks);
      if (syncState.lifetime > tasbihLifetime) {
        tasbihLifetime = syncState.lifetime;
      }
      if (syncState.zikr.trim().isNotEmpty) {
        tasbihPhrase = syncState.zikr;
      }
    }
    // المراجعة: من الحالة الحديثة (v=2 + وجود الحقل) ولو كانت صفرًا، وإلا المفتاح
    // القديم للإصدارات السابقة. لا نستخدم «== 0» كإشارة غياب لأن الصفر قيمة صحيحة.
    widgetRevisionSeen = WidgetSyncState.resolveRevision(
      syncState,
      p.getInt('widget_revision_seen') ?? 0,
    );
    tasbihCount =
        tasbihCountsByPhrase[tasbihPhrase] ?? (p.getInt('tasbihCount') ?? 0);

    currentStreak = p.getInt('currentStreak') ?? 0;
    bestStreak = p.getInt('bestStreak') ?? 0;
    totalAzkarCompleted = p.getInt('totalAzkarCompleted') ?? 0;
    lastActiveDate = p.getString('lastActiveDate') ?? '';
    firstInstallDate = p.getString('firstInstallDate') ?? today;
    if (p.getString('firstInstallDate') == null) {
      p.setString('firstInstallDate', today);
    }
    hasRatedPromptShown = p.getBool('hasRatedPromptShown') ?? false;

    tasksDate = p.getString('tasksDate') ?? today;
    if (tasksDate != today) {
      taskMorningDone = false;
      taskEveningDone = false;
      taskSleepDone = false;
      taskMulkDone = false;
      taskKahfDone = false;
      tasksDate = today;
      p.setString('tasksDate', today);
    } else {
      taskMorningDone = p.getBool('taskMorningDone') ?? false;
      taskEveningDone = p.getBool('taskEveningDone') ?? false;
      taskSleepDone = p.getBool('taskSleepDone') ?? false;
      taskMulkDone = p.getBool('taskMulkDone') ?? false;
      taskKahfDone = p.getBool('taskKahfDone') ?? false;
    }

    lastDailyAyahDate = p.getString('lastDailyAyahDate') ?? '';
    lastStartupAudioDate = p.getString('lastStartupAudioDate') ?? '';
    lastDoubleRewardPromptDate = p.getString('lastDoubleRewardPromptDate') ?? '';
    activeDaysHistory = p.getStringList('activeDaysHistory') ?? [today];
    if (!activeDaysHistory.contains(today)) {
      activeDaysHistory.add(today);
      if (activeDaysHistory.length > 60) {
        activeDaysHistory = activeDaysHistory.sublist(activeDaysHistory.length - 60);
      }
      p.setStringList('activeDaysHistory', activeDaysHistory);
    }
    fbUserName = p.getString('fbUserName') ?? '';
    fbUserPhoto = p.getString('fbUserPhoto') ?? '';

    final customRaw = p.getString('customAzkar');
    if (customRaw != null) {
      try {
        customAzkar =
            (jsonDecode(customRaw) as List<dynamic>).cast<Map<String, dynamic>>();
      } catch (_) {
        customAzkar = [];
      }
    } else {
      customAzkar = [];
    }
  }

  void switchTasbihPhrase(String newPhrase) {
    tasbihCountsByPhrase[tasbihPhrase] = tasbihCount;
    tasbihPhrase = newPhrase;
    tasbihCount = tasbihCountsByPhrase[newPhrase] ?? 0;
    saveAllState();
  }

  void refreshAfterRestore() {
    _loadPrefsFromDisk();
    _restoreAzkarState();
    setState(() {});
  }

  void _restoreAzkarState() {
    final raw = widget.prefs.getString('azkarState');
    if (raw != null) {
      try {
        final List<dynamic> decoded = jsonDecode(raw);
        for (final entry in decoded) {
          final matches = azkarList.where((z) => z.id == entry['id']);
          if (matches.isNotEmpty) {
            matches.first.count = entry['count'] ?? 0;
            matches.first.favorite = entry['favorite'] ?? matches.first.favorite;
          }
        }
      } catch (_) {}
    }
  }

  /// المواظبة اليومية — **بلا أي علاقة بإنجاز عادات الأذكار**.
  /// السلوك كما كان قبل جولة الإصلاحات: سلسلة/أفضل سلسلة/آخر نشاط + حفظ شامل.
  void recordDailyActivity() {
    final now = DateTime.now();
    final today = now.toIso8601String().split('T').first;
    final yesterday =
        now.subtract(const Duration(days: 1)).toIso8601String().split('T').first;

    if (lastActiveDate != today) {
      if (lastActiveDate == yesterday) {
        currentStreak += 1;
      } else {
        currentStreak = 1;
      }
      if (currentStreak > bestStreak) bestStreak = currentStreak;
      lastActiveDate = today;
    }

    saveAllState();
  }

  /// F13: تُضبط عادة اليوم عند **اكتمال** فئة الأذكار فقط (حدث الإنجاز)،
  /// لا عند فتح القارئ. آمنة للتكرار: العلامة اليومية تمنع التسجيل مرتين.
  ///
  /// **لا تمسّ المواظبة**: لا استدعاء لـ recordDailyActivity، ولا تغيير في
  /// currentStreak / bestStreak / lastActiveDate. تكتب مفاتيح المهام فقط.
  void recordCategoryCompletion(String category) {
    // أولًا: هل لهذه الفئة عادة يومية فعلًا؟ إن لا، فلا مساس بـ tasksDate
    // ولا بتصفير الأعلام ولا بأي كتابة — حتى لو اختلف التاريخ عن اليوم.
    final String? currentKey = DailyTaskCompletion.flagKeyFor(category);
    if (currentKey == null) return;

    final String today = DateTime.now().toIso8601String().split('T').first;
    final bool alreadyRecorded = currentKey == 'taskMorningDone'
        ? taskMorningDone
        : currentKey == 'taskEveningDone'
            ? taskEveningDone
            : taskSleepDone;

    final DailyTaskUpdate update = DailyTaskCompletion.plan(
      category: category,
      tasksDate: tasksDate,
      today: today,
      alreadyRecorded: alreadyRecorded,
    );

    if (update.newDay) {
      // يوم جديد: صفّ المهام يبدأ فارغًا (نفس سلوك بدء التشغيل) دون أي مساس
      // ببيانات أخرى أو بالمفضلة أو بالمواظبة.
      tasksDate = today;
      taskMorningDone = false;
      taskEveningDone = false;
      taskSleepDone = false;
      final p = widget.prefs;
      p.setString('tasksDate', today);
      p.setBool('taskMorningDone', false);
      p.setBool('taskEveningDone', false);
      p.setBool('taskSleepDone', false);
    }

    final String? key = update.flagKey;
    if (key == null) {
      // لا عادة لهذه الفئة، أو سُجّلت اليوم بالفعل ⇒ لا كتابة ولا تغيير.
      return;
    }
    if (key == 'taskMorningDone') taskMorningDone = true;
    if (key == 'taskEveningDone') taskEveningDone = true;
    if (key == 'taskSleepDone') taskSleepDone = true;
    widget.prefs.setBool(key, true);
    setState(() {});
  }

  /// حفظ المفضلة فورًا (F11): كتابة `azkarState` كاملة بانتظار اكتمال الكتابة،
  /// بدل تأجيل `saveLightState` 450ms. لا يغيّر توقيت بقية العدادات.
  /// `true` = كُتبت الحالة فعلًا في التخزين. `false` = فشل الحفظ
  /// (قيمة `setString` الراجعة `false` أو استثناء) — لا يُتجاهل أبدًا.
  Future<bool> saveFavoritesNow() =>
      FavoritesStore.saveNow(widget.prefs, azkarList);

  /// ضبط/إزالة تفضيل عنصر مع حفظ فوري، وتراجع كامل عند الفشل:
  /// تُعاد `favorite` لقيمتها السابقة في الذاكرة والواجهة، وتُعاد `false`.
  Future<bool> setFavoriteAndSave(ZikrItem item, {required bool value}) async {
    final bool previous = item.favorite;
    item.favorite = value;
    setState(() {});
    final bool ok = await saveFavoritesNow();
    if (!ok) {
      item.favorite = previous;
      setState(() {});
    }
    return ok;
  }

  bool isSecondDayOrLater() {
    final install = DateTime.tryParse(firstInstallDate);
    if (install == null) return false;
    return DateTime.now().difference(install).inHours >= 24;
  }

  Future<void> loginWithFacebook(BuildContext context) async {
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['public_profile'],
      );
      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData(
          fields: 'name,picture.width(200)',
        );
        fbUserName = (userData['name'] ?? '').toString();
        final fbId = (userData['id'] ?? '').toString();
        if (fbId.isNotEmpty) {
          await widget.prefs.setString('fbUserId', fbId);
          await AzkariProManager.syncServerSubscription(widget.prefs);
        }
        fbUserPhoto =
            ((userData['picture']?['data']?['url']) ?? '').toString();
        saveAllState();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(tr(
'تم تسجيل الدخول بنجاح: $fbUserName',
'Signed in as $fbUserName',
              )),
            ),
          );
        }
      } else if (context.mounted && result.status != LoginStatus.cancelled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr(
'تعذر تسجيل الدخول بفيسبوك',
'Facebook login failed',
            )),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr(
'تحقق من الاتصال بالإنترنت وإعدادات فيسبوك',
'Check internet connection and Facebook setup',
            )),
          ),
        );
      }
    }
  }

  Future<void> logoutFacebook() async {
    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}
    fbUserName = '';
    fbUserPhoto = '';
    saveAllState();
  }

  Future<void> _syncReminders() async {
    try {
      if (morningReminder) {
        await NotificationService.instance.scheduleDaily(
          id: 101,
          title: 'أذكاري • أذكار الصباح',
          body: '﴿وَاذْكُرْ رَبَّكَ إِذَا نَسِيتَ﴾ حان وقت أذكار الصباح',
          hour: 6,
          minute: 0,
        );
      } else {
        await NotificationService.instance.cancel(101);
      }
      if (eveningReminder) {
        await NotificationService.instance.scheduleDaily(
          id: 102,
          title: 'أذكاري • أذكار المساء',
          body: '﴿وَاذْكُرْ رَبَّكَ إِذَا نَسِيتَ﴾ حان وقت أذكار المساء',
          hour: 17,
          minute: 0,
        );
      } else {
        await NotificationService.instance.cancel(102);
      }
      if (sleepReminder) {
        await NotificationService.instance.scheduleDaily(
          id: 103,
          title: 'أذكاري • أذكار النوم',
          body: 'اختم يومك بأذكار النوم في سكينة وطمأنينة',
          hour: 22,
          minute: 30,
        );
      } else {
        await NotificationService.instance.cancel(103);
      }
      // ترحيل تذكيرات الإثنين/الخميس إلى الجدولة الأسبوعية — مرة واحدة،
      // عند بدء التطبيق، مع احترام إعداد المستخدم.
      await ReminderBootstrap(widget.prefs).run(
        mondayTitle: tr('صيام الإثنين', 'Monday fasting', 'Pazartesi orucu'),
        thursdayTitle:
            tr('صيام الخميس', 'Thursday fasting', 'Perşembe orucu'),
        body: tr(
          'لا تنس صيام اليوم إن شاء الله.',
          'Do not forget today\u2019s fast.',
          'Bugünkü orucu unutmayın.',
        ),
      );
    } catch (_) {}
  }

  // ─── الذكر العائم (خدمة أمامية أصلية) ─────────────────────────
  //
  // سبب جذري: المكتبة القديمة للنافذة كانت تُشغّل خدمتها بـ
  // `Context.startService()` من مؤقّت داخل التطبيق وهو في الخلفية، وهو ممنوع
  // على أندرويد 8+ ⇒ IllegalStateException مبتلع ⇒ لا نافذة إطلاقًا.
  // الآن: خدمة أمامية واحدة تُشغَّل بطلب المستخدم من واجهة التطبيق بعد تحقق
  // الصلاحية، وتضيف TYPE_APPLICATION_OVERLAY بنفسها. لا إقلاع تلقائي.

  /// قاعدة الأذكار المرسلة للخدمة: نص + مصدر + تصنيف.
  ///
  /// الاختيار (Shuffle Bag) والجدولة كلها في Kotlin، فلا يعتمد الظهور على
  /// بقاء هذه الشاشة مفتوحة.
  List<Map<String, String>> _floatingZikrItems() => floatingZikrChannelItems();

  /// نصوص النافذة والإشعار بلغة التطبيق.
  ZikrOverlayTexts _floatingOverlayTexts() {
    return ZikrOverlayTexts(
      brand: tr('أذكاري • واذكر ربك إذا نسيت', 'Azkari • remember your Lord',
          'Azkari • Rabbini hatırla'),
      channelName: tr('الذكر العائم', 'Floating Zikr', 'Yüzen Zikir'),
      channelDesc: tr(
          'إشعار ثابت ما دام الذكر العائم مفعّلًا',
          'Persistent while the floating zikr is on',
          'Yüzen zikir açıkken sabit bildirim'),
      notificationTitle: tr(
          'الذكر العائم يعمل', 'Floating zikr is on', 'Yüzen zikir açık'),
      notificationBody: tr(
          'يظهر الذكر فوق التطبيقات حسب المدة المختارة',
          'Shown over apps at your chosen interval',
          'Seçtiğiniz aralıkla uygulamaların üzerinde görünür'),
      notificationStop: tr(
          'إيقاف الذكر العائم', 'Stop floating zikr', 'Yüzen zikri kapat'),
      closeLabel: tr('إخفاء الذكر', 'Hide zikr', 'Zikri gizle'),
    );
  }

  /// تهيئة قناة الخدمة ثم استئنافها بلا إظهار ذكر مفاجئ.
  void _initFloatingOverlay() {
    final overlay = ZikrOverlayService.instance;
    overlay.ensureHandler();
    _overlaySub = overlay.events.listen(_onOverlayEvent);
    _resumeFloatingOverlay();
    loadCrashReport();
  }

  /// يقرأ مختصر آخر عطل أصلي لعرضه في الإعدادات.
  Future<void> loadCrashReport() async {
    final summary = await CrashReportService.instance.summary();
    if (!mounted) return;
    setState(() {
      _crashSummary = summary;
      _crashLoaded = true;
    });
  }

  /// ينسخ **النص الكامل** (مع Caused by وكل الـ stack واسم الملف والسطر).
  Future<void> copyCrashReport() async {
    final text = await CrashReportService.instance.last();
    if (!mounted) return;
    if (text == null || text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('لا يوجد تقرير عطل محفوظ.',
              'No crash report is stored.', 'Kayıtlı çökme raporu yok.')),
        ),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'نُسخ تقرير العطل كاملًا — ألصقه في المحادثة.',
            'The full crash report was copied — paste it in the chat.',
            'Tam çökme raporu kopyalandı — sohbete yapıştırın.')),
      ),
    );
  }

  Future<void> clearCrashReport() async {
    await CrashReportService.instance.clear();
    if (!mounted) return;
    setState(() => _crashSummary = null);
  }

  /// مزامنة حالة الخدمة مع الواجهة — **قراءةً فقط، بلا تشغيل ولا إيقاف**.
  ///
  /// ★ قاعدة أمان (سبب انهيار الإقلاع على Android 16):
  /// فتح التطبيق أو عودته للمقدمة لا يُشغّل الخدمة ولا يوقفها إطلاقًا. بدء خدمة
  /// أمامية أثناء الإقلاع البارد — قبل أن يصبح النشاط ظاهرًا فعليًا — يرفضه
  /// أندرويد 12+ (`ForegroundServiceStartNotAllowedException`)، والفشل في تلك
  /// اللحظة قد ينتهي بإغلاق التطبيق كله بدل إظهار رسالة.
  /// التشغيل الآن لا يكون إلا بضغط المستخدم على مفتاح الخيار أو زر
  /// «تشغيل الخدمة»، والنشاط ظاهر ومستأنَف.
  Future<void> _resumeFloatingOverlay() async {
    final overlay = ZikrOverlayService.instance;
    overlay.ensureHandler();
    final granted = await overlay.isPermissionGranted();
    final running = await overlay.isRunning();
    final action = decideOverlayAction(
      enabled: floatingEnabled,
      permissionGranted: granted,
      running: running,
      // لا نفتح شاشة الصلاحية تلقائيًا عند فتح التطبيق؛ الطلب بضغط المستخدم.
      permissionRequested: true,
    );
    // لا ننفّذ action.start هنا أبدًا؛ نكتفي بإظهار أن الخدمة تحتاج تشغيلًا.
    if (mounted) {
      setState(() => _overlayNeedsStart = action == ZikrOverlayAction.start);
    }
    await _refreshOverlayDiag();
  }

  /// يُكمل تشغيلًا بدأه المستخدم قبل فتح شاشة الصلاحية (بعد منحها والعودة).
  Future<void> _resumeUserInitiatedStart() async {
    if (!_startAfterPermission) return;
    final granted = await ZikrOverlayService.instance.isPermissionGranted();
    if (!granted) return;
    _startAfterPermission = false;
    await startFloatingService();
  }

  /// تشغيل الخدمة بطلب صريح من المستخدم (النشاط ظاهر الآن).
  ///
  /// هذا هو المسار المقصود والمختبر للتشغيل: لا يُستدعى تلقائيًا عند الإقلاع.
  Future<void> startFloatingService() async {
    final overlay = ZikrOverlayService.instance;
    overlay.ensureHandler();
    final granted = await overlay.isPermissionGranted();
    if (!granted) {
      // لا صلاحية: نفتح شاشة الصلاحية بدل تشغيل خدمة لن تظهر شيئًا.
      await showFloatingZikrNow();
      return;
    }
    final ok = await overlay.start(
      items: _floatingZikrItems(),
      intervalMinutes: clampOverlayIntervalMinutes(floatingIntervalMinutes),
      texts: _floatingOverlayTexts(),
      showNow: false,
    );
    if (!ok) {
      _overlayError = overlay.lastError ??
          tr('تعذّر تشغيل خدمة الذكر العائم.', 'The floating zikr service could not start.',
              'Yüzen zikir servisi başlatılamadı.');
    }
    await _refreshOverlayDiag();
    if (mounted) setState(() => _overlayNeedsStart = !ok);
  }

  /// أحداث الخدمة: الصوت محكوم ببوابة القرآن، والأعطال تُعرض لا تُبتلع.
  void _onOverlayEvent(ZikrOverlayEvent event) {
    if (!mounted) return;
    switch (event.kind) {
      case ZikrOverlayEventKind.shown:
        final zikr = event.detail ?? '';
        if (shouldPlaySalawatSound(
          zikr: zikr,
          soundAllowed: QuranPlaybackGate.reminderSoundAllowed,
        )) {
          _playSalawatSound();
        }
        _overlayError = null;
        break;
      case ZikrOverlayEventKind.started:
        _overlayRunning = true;
        _overlayError = null;
        break;
      case ZikrOverlayEventKind.stopped:
        _overlayRunning = false;
        if (event.detail == 'user' && floatingEnabled) {
          // إيقاف صريح (من الإشعار أو من زر الإيقاف): نُطفئ الميزة حتى لا
          // تعود عند فتح التطبيق التالي.
          floatingEnabled = false;
          saveAllState(resyncTimers: false);
        } else if (event.detail == 'failed') {
          _overlayError = tr(
              'تعذّر تشغيل خدمة الذكر العائم. جرّب من جديد.',
              'The floating zikr service could not start. Try again.',
              'Yüzen zikir servisi başlatılamadı. Yeniden deneyin.');
        } else if (event.detail == 'destroyed') {
          _overlayError = tr(
              'أوقفت خدمة الذكر العائم من النظام. أعد تشغيلها من هنا.',
              'The floating zikr service was stopped by the system. Start it again here.',
              'Yüzen zikir servisi sistem tarafından durduruldu. Buradan yeniden başlatın.');
        }
        break;
      case ZikrOverlayEventKind.permissionMissing:
        _overlayGranted = false;
        _overlayError = tr(
            'صلاحية «الظهور فوق التطبيقات» غير ممنوحة — امنحها ليظهر الذكر.',
            'Overlay permission is missing — grant it for the zikr to appear.',
            'Üzerinde gösterim izni yok — zikrin görünmesi için verin.');
        break;
      case ZikrOverlayEventKind.windowFailed:
        _overlayError = tr(
            'تعذّر إنشاء النافذة: ${event.detail ?? ''}',
            'Could not create the window: ${event.detail ?? ''}',
            'Pencere oluşturulamadı: ${event.detail ?? ''}');
        break;
      case ZikrOverlayEventKind.startFailed:
        _overlayError = tr(
            'رفض النظام تشغيل الخدمة: ${event.detail ?? ''}',
            'The system refused to start the service: ${event.detail ?? ''}',
            'Sistem servisi başlatmayı reddetti: ${event.detail ?? ''}');
        break;
      case ZikrOverlayEventKind.empty:
        _overlayError = tr('لا توجد أذكار للعرض', 'No zikr to show',
            'Gösterilecek zikir yok');
        break;
      case ZikrOverlayEventKind.hidden:
        break;
      case ZikrOverlayEventKind.unknown:
        break;
    }
    if (mounted) setState(() {});
  }

  /// صوت الصلاة على النبي — لا يمسّ مشغّل القرآن إطلاقًا.
  Future<void> _playSalawatSound() async {
    try {
      await _salawatPlayer.stop();
      await _salawatPlayer.play(ap.AssetSource('audio/salawat.mp3'));
    } catch (_) {
      // صوت الذكر اختياري: فشله لا يمنع ظهور الذكر العائم.
    }
  }

  Future<void> _refreshOverlayDiag() async {
    final overlay = ZikrOverlayService.instance;
    final diag = await overlay.diagnostics();
    final granted = await overlay.isPermissionGranted();
    final running = await overlay.isRunning();
    if (!mounted) return;
    final lastError = overlay.lastError;
    setState(() {
      _overlayDiag = diag;
      _overlayGranted = granted;
      _overlayRunning = running;
      _overlayNeedsStart = floatingEnabled && granted && !running;
      // لا نمسح رسالة عطل معروضة بسبب نجاح استدعاء آخر.
      if (lastError != null) _overlayError = lastError;
    });
  }

  /// يعرض ذكرًا الآن (تجربة فورية) — أو يطلب الصلاحية إن كانت ناقصة.
  Future<void> showFloatingZikrNow() async {
    final overlay = ZikrOverlayService.instance;
    overlay.ensureHandler();
    final granted = await overlay.isPermissionGranted();
    if (!granted) {
      final opened = await overlay.requestPermission();
      // إن فُتحت شاشة الصلاحية فسنُكمل التشغيل عند العودة (بضغط المستخدم أيضًا).
      _startAfterPermission = opened;
      if (!opened) {
        _overlayError = tr(
            'تعذّر فتح شاشة الصلاحية. افتحها من إعدادات النظام: التطبيقات › أذكاري › الظهور فوق التطبيقات.',
            'Could not open the permission screen. Open it from system settings: Apps › Azkari › Display over other apps.',
            'İzin ekranı açılamadı. Sistem ayarlarından açın: Uygulamalar › Azkari › Diğer uygulamaların üzerinde göster.');
      }
      await _refreshOverlayDiag();
      return;
    }
    final ok = await overlay.start(
      items: _floatingZikrItems(),
      intervalMinutes: clampOverlayIntervalMinutes(floatingIntervalMinutes),
      texts: _floatingOverlayTexts(),
      showNow: true,
    );
    if (!ok) _overlayError = overlay.lastError;
    await _refreshOverlayDiag();
  }

  void _rebuildAzkarList() {
    final base = getInitialAzkarList()
        .where((z) => !deletedAzkarIds.contains(z.id))
        .map((z) {
      final ov = editedAzkarOverrides[z.id];
      if (ov != null) {
        return ZikrItem(
          id: z.id,
          category: z.category,
          categoryLabel: z.categoryLabel,
          text: ov['text'] as String? ?? z.text,
          source: ov['source'] as String? ?? z.source,
          target: ov['target'] as int? ?? z.target,
          count: z.count,
          favorite: z.favorite,
        );
      }
      return z;
    }).toList();
    azkarList = base;
    _restoreAzkarState();
  }

  /// يكتب الحالة الحرجة (عدّادات + علامات مائية + إجمالي + ذكر + مراجعة) في
  /// **قيمة واحدة** عبر [WidgetSyncStore] الذي يثبّتها على القرص بـ fsync.
  ///
  /// يعيد `true` فقط عند تأكيد الإثبات؛ ولا يُعتبر `await setString` وحده نجاحًا.
  Future<bool> persistWidgetSyncState() async {
    tasbihCountsByPhrase[tasbihPhrase] = tasbihCount;
    final payload = WidgetSyncState(
      counts: tasbihCountsByPhrase,
      watermarks: widgetTotalsSeen,
      lifetime: tasbihLifetime,
      zikr: tasbihPhrase,
      revision: widgetRevisionSeen,
    ).encode();
    return widgetSyncStore.write(payload);
  }

  void saveLightState() {
    persistWidgetSyncState();
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 450), () {
      final p = widget.prefs;
      tasbihCountsByPhrase[tasbihPhrase] = tasbihCount;
      p.setInt('tasbihCount', tasbihCount);
      p.setInt('tasbihLifetime', tasbihLifetime);
      p.setString('tasbihCountsByPhrase', jsonEncode(tasbihCountsByPhrase));
      p.setInt('totalAzkarCompleted', totalAzkarCompleted);
      p.setInt('currentStreak', currentStreak);
      p.setInt('bestStreak', bestStreak);
      p.setString('lastActiveDate', lastActiveDate);
      p.setString(
'azkarState',
        jsonEncode(azkarList.map((e) => e.toJson()).toList()),
      );
    });
  }

  void saveAzkarEditsOnly() {
    final p = widget.prefs;
    final mapEnc = <String, dynamic>{};
    editedAzkarOverrides.forEach((k, v) {
      mapEnc[k.toString()] = v;
    });
    p.setString('editedAzkarOverrides', jsonEncode(mapEnc));
    p.setStringList(
'deletedAzkarIds', deletedAzkarIds.map((e) => e.toString()).toList());
    p.setString('customAzkar', jsonEncode(customAzkar));
    p.setString(
'azkarState',
      jsonEncode(azkarList.map((e) => e.toJson()).toList()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _pullTasbihFromWidget();
      // العودة من شاشة الصلاحية: نتحقق من الحالة فقط (بلا تشغيل تلقائي)،
      // ثم نُكمل المسار الذي بدأه المستخدم بنفسه إن كان معلّقًا.
      _resumeFloatingOverlay();
      _resumeUserInitiatedStart();
    }
  }

  /// يدمج ما تم في ويدجت الشاشة الرئيسية (ذكر جديد أو ضغطات) مع حالة التطبيق.
  ///
  /// القاعدة: تُتبنّى حالة الويدجت فقط إذا زادت مراجعتها عن آخر مراجعة رآها
  /// التطبيق، وتُضاف الضغطات الجديدة (فرق العدّاد) إلى عدّاد ذلك الذكر المحفوظ
  /// — فلا تضيع ضغطة ولا تُضاعف عند تكرار المزامنة.
  Future<void> _pullTasbihFromWidget({bool pushBack = true}) async {
    final snapshot = await WidgetService.instance.readTasbihState();

    // 1) المصدر الموثوق: الملف المتين (ثم نسخة التفضيلات كاحتياط).
    final int legacyRevision = widget.prefs.getInt('widget_revision_seen') ?? 0;
    final WidgetSyncState? stored =
        WidgetSyncState.tryParse(await widgetSyncStore.read());
    if (stored != null) {
      if (stored.counts.isNotEmpty) {
        tasbihCountsByPhrase = Map<String, int>.from(stored.counts);
      }
      if (stored.isModern || stored.watermarks.isNotEmpty) {
        widgetTotalsSeen = Map<String, int>.from(stored.watermarks);
      }
      if (stored.lifetime > tasbihLifetime) {
        tasbihLifetime = stored.lifetime;
      }
      if (stored.zikr.trim().isNotEmpty) {
        tasbihPhrase = stored.zikr;
      }
      tasbihCount = tasbihCountsByPhrase[tasbihPhrase] ?? tasbihCount;
    }
    widgetRevisionSeen =
        WidgetSyncState.resolveRevision(stored, legacyRevision);

    // 2) الخطة (لا تعدّل شيئًا بعد؛ خطة غير قابلة للتعديل).
    final plan = planTasbihSync(
      widget: snapshot,
      appZikr: tasbihPhrase,
      appCount: tasbihCount,
      appLifetime: tasbihLifetime,
      seenRevision: widgetRevisionSeen,
      appCountsByPhrase: tasbihCountsByPhrase,
      watermarks: widgetTotalsSeen,
      lastPushedCount: widget.prefs.getInt('widget_pushed_count') ?? 0,
      lastPushedZikr: widget.prefs.getString('widget_pushed_zikr') ?? '',
    );

    final bool changed = plan.zikr != tasbihPhrase ||
        plan.count != tasbihCount ||
        plan.lifetime != tasbihLifetime ||
        plan.seenRevision != widgetRevisionSeen ||
        plan.addedFromWidget > 0;

    if (!changed) {
      if (pushBack) syncTasbihWidget();
      return;
    }

    // 3) **نُثبّت على القرص أولًا**، ثم نطبّق في الذاكرة. إذا لم يتأكد الإثبات
    //    (fsync أو احتياط التفضيلات) لا نطبّق شيئًا: المحاولة القادمة ستعيد نفس
    //    الخطة من نفس نقطة البداية، فلا فقدان ولا مضاعفة.
    final bool persisted = await widgetSyncStore.write(
      WidgetSyncState(
        counts: plan.countsByPhrase,
        watermarks: plan.watermarks,
        lifetime: plan.lifetime,
        zikr: plan.zikr,
        revision: plan.seenRevision,
      ).encode(),
    );
    if (!persisted) {
      if (pushBack) syncTasbihWidget();
      return;
    }

    // 4) الآن فقط نطبّق في الذاكرة.
    tasbihPhrase = plan.zikr;
    tasbihCount = plan.count;
    tasbihLifetime = plan.lifetime;
    tasbihCountsByPhrase = Map<String, int>.from(plan.countsByPhrase);
    widgetTotalsSeen = Map<String, int>.from(plan.watermarks);
    widgetRevisionSeen = plan.seenRevision;

    saveLightState();
    if (mounted) setState(() {});
    if (pushBack) syncTasbihWidget();
  }

  /// تاريخ اليوم بصيغة YYYY-MM-DD.
  static String _dayKey(DateTime d) =>
'${d.year.toString().padLeft(4, '0')}-'
'${d.month.toString().padLeft(2, '0')}-'
'${d.day.toString().padLeft(2, '0')}';

  /// تصفير عدادات الأذكار اليومية عند بداية يوم جديد (12:00 ص).
  ///
  /// يحافظ على إجمالي التسبيحات (`tasbihLifetime`) وسلسلة الأيام
  /// (`currentStreak` / `bestStreak`) كما هي؛ يُصفَّر فقط `count` لكل ذكر.
  bool resetDailyAzkarIfNeeded({bool force = false}) {
    final today = _dayKey(DateTime.now());
    final saved = widget.prefs.getString('lastAzkarResetDate') ?? '';
    if (!force && saved == today) return false;
    for (final z in azkarList) {
      z.count = 0;
    }
    widget.prefs.setString('lastAzkarResetDate', today);
    widget.prefs.setString(
'azkarState',
      jsonEncode(azkarList.map((e) => e.toJson()).toList()),
    );
    lastAzkarResetDate = today;
    // مهام اليوم (أذكار الصباح/المساء…) تُعاد أيضاً لليوم الجديد.
    widget.prefs.setString('tasksDate', today);
    tasksDate = today;
    taskMorningDone = false;
    taskEveningDone = false;
    taskSleepDone = false;
    taskMulkDone = false;
    taskKahfDone = false;
    widget.prefs.setBool('taskMorningDone', false);
    widget.prefs.setBool('taskEveningDone', false);
    widget.prefs.setBool('taskSleepDone', false);
    widget.prefs.setBool('taskMulkDone', false);
    widget.prefs.setBool('taskKahfDone', false);
    if (mounted) setState(() {});
    return true;
  }

  /// يراجع كل دقيقة: يغطّي عبور منتصف الليل والتطبيق مفتوح.
  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();
    _midnightTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      resetDailyAzkarIfNeeded();
    });
  }

  void saveAllState({bool resyncTimers = true}) {
    final p = widget.prefs;
    tasbihCountsByPhrase[tasbihPhrase] = tasbihCount;
    p.setBool('darkMode', isDarkMode);
    p.setString('appLang', appLang);
    p.setBool('isEnglish', isEnglish);
    p.setBool('buttonSoundEnabled', buttonSoundEnabled);
    p.setBool('hapticEnabled', hapticEnabled);
    p.setDouble('fontScale', fontScale);
    p.setString('azkarFontFamily', azkarFontFamily);
    p.setBool('minimalTashkeel', minimalTashkeel);
    p.setBool('autoNext', autoNext);
    p.setBool('showProgress', showProgress);
    p.setBool('showSource', showSource);
    p.setBool('collapseCompletedAzkar', collapseCompletedAzkar);
    p.setBool('dailyAudio', dailyAudio);
    p.setBool('morningReminder', morningReminder);
    p.setBool('eveningReminder', eveningReminder);
    p.setBool('sleepReminder', sleepReminder);
    p.setBool('floatingEnabled', floatingEnabled);
    p.setInt('floatingIntervalMinutes', floatingIntervalMinutes);
    p.setInt('tasbihCount', tasbihCount);
    p.setInt('tasbihLifetime', tasbihLifetime);
    p.setString('tasbihPhrase', tasbihPhrase);
    p.setString('tasbihCountsByPhrase', jsonEncode(tasbihCountsByPhrase));
    persistWidgetSyncState();
    p.setInt('currentStreak', currentStreak);
    p.setInt('bestStreak', bestStreak);
    p.setInt('totalAzkarCompleted', totalAzkarCompleted);
    p.setString('lastActiveDate', lastActiveDate);
    p.setBool('hasRatedPromptShown', hasRatedPromptShown);
    p.setBool('taskMorningDone', taskMorningDone);
    p.setBool('taskEveningDone', taskEveningDone);
    p.setBool('taskSleepDone', taskSleepDone);
    p.setBool('taskMulkDone', taskMulkDone);
    p.setBool('taskKahfDone', taskKahfDone);
    p.setString('tasksDate', tasksDate);
    p.setString('fbUserName', fbUserName);
    p.setString('fbUserPhoto', fbUserPhoto);
    p.setString('customAzkar', jsonEncode(customAzkar));
    p.setString(
'azkarState',
      jsonEncode(azkarList.map((e) => e.toJson()).toList()),
    );
    p.setBool('onboardingDone', onboardingDone);
    p.setString('reminderMode', reminderMode);
    p.setBool('dailyAyahEnabled', dailyAyahEnabled);
    p.setInt('dailyAyahIndex', dailyAyahIndex);
    p.setStringList('customTasbihPhrases', customTasbihPhrases);
    p.setString('lastAzkarResetDate', lastAzkarResetDate);
    p.setInt('tasbihTarget', tasbihTarget);
    final mapEnc = <String, dynamic>{};
    editedAzkarOverrides.forEach((k, v) {
      mapEnc[k.toString()] = v;
    });
    p.setString('editedAzkarOverrides', jsonEncode(mapEnc));
    p.setStringList(
'deletedAzkarIds', deletedAzkarIds.map((e) => e.toString()).toList());
    if (resyncTimers) {
      _syncReminders();
    }
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _overlaySub?.cancel();
    _midnightTimer?.cancel();
    _splashAudioPlayer.dispose();
    _salawatPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = isDarkMode ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surface = isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final primary = isDarkMode ? AppColors.primaryDark : AppColors.primaryBlue;
    final textPrimary =
        isDarkMode ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return KeyedSubtree(
      key: ValueKey(appLang),
      child: MaterialApp(
      title: tr('أذكاري', 'Azkari', 'Zikirlerim'),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [appRouteObserver],
      locale: Locale(appLang),
      supportedLocales: const [Locale('ar'), Locale('en'), Locale('tr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: isDarkMode ? Brightness.dark : Brightness.light,
          primary: primary,
          secondary: AppColors.skyBlue,
          surface: surface,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: bg,
          foregroundColor: textPrimary,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: SplashWrapperScreen(appState: this),
      ),
    );
  }
}

class SplashWrapperScreen extends StatefulWidget {
  final _AzkariAppState appState;
  const SplashWrapperScreen({super.key, required this.appState});

  @override
  State<SplashWrapperScreen> createState() => _SplashWrapperScreenState();
}

class _SplashWrapperScreenState extends State<SplashWrapperScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late String _verse;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _verse = kSplashVerses[Random().nextInt(kSplashVerses.length)];
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
    Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      child: _showSplash
          ? Scaffold(
              key: const ValueKey('splash'),
              body: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF0288D1)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: Image.asset(
'assets/images/app_icon.png',
                                  width: 108,
                                  height: 108,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.mosque_rounded,
                                    size: 64,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                s.tr('أذكاري', 'Azkari'),
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _verse,
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontFamily: 'AmiriQuran',
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFBAE6FD),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : (!widget.appState.onboardingDone
              ? OnboardingScreen(key: const ValueKey('onboarding'), appState: widget.appState)
              : MainShellScreen(key: const ValueKey('main'), appState: widget.appState)),
    );
  }
}

/// مراقب مسارات عام للتطبيق (يُمرَّر إلى `navigatorObservers`).
final RouteObserver<ModalRoute<dynamic>> appRouteObserver =
    RouteObserver<ModalRoute<dynamic>>();

class MainShellScreen extends StatefulWidget {
  final _AzkariAppState appState;
  const MainShellScreen({super.key, required this.appState});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final PageController _pageController = PageController(initialPage: 0);
  final GlobalKey _navHomeKey = GlobalKey();
  final GlobalKey _navQuranKey = GlobalKey();
  final GlobalKey _navAzkarKey = GlobalKey();
  final GlobalKey _navTasbihKey = GlobalKey();
  final GlobalKey _navSettingsKey = GlobalKey();
  final GlobalKey _fbBtnKey = GlobalKey();
  final GlobalKey _tasksCardKey = GlobalKey();
  final GlobalKey _azkarAddKey = GlobalKey();
  final GlobalKey _azkarGridKey = GlobalKey();
  final GlobalKey _tasbihPhraseKey = GlobalKey();
  final GlobalKey _tasbihBtnKey = GlobalKey();
  final GlobalKey _settingsFloatingKey = GlobalKey();
  final GlobalKey _settingsFeedbackKey = GlobalKey();
  int _currentIndex = 0;
  String _searchQuery = '';
  final TextEditingController _homeSearchCtrl = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _homeSearchCtrl.dispose();
    WidgetsBinding.instance.removeObserver(this);
    KhushuService.active.removeListener(_onKhushuChanged);
    KhushuService.disable();
    _pageController.dispose();
    super.dispose();
  }

  /// لمس ويدجت الشاشة الرئيسية يفتح التبويب المناسب (السبحة / الأذكار).
  Future<void> _initWidgetLaunch() async {
    try {
      final initial = await HomeWidget.initiallyLaunchedFromHomeWidget();
      if (initial != null) _handleWidgetUri(initial);
      HomeWidget.widgetClicked.listen((uri) {
        if (uri != null) _handleWidgetUri(uri);
      });
    } catch (_) {
      // بعض المنصات لا تدعم ويدجت الشاشة الرئيسية — تجاهل بصمت.
    }
  }

  void _handleWidgetUri(Uri uri) {
    if (!mounted) return;
    final host = uri.host.toLowerCase();
    final idx = host.contains('tasbih') ? 3 : (host.contains('azkar') ? 2 : 0);
    setState(() => _currentIndex = idx);
    if (_pageController.hasClients) _pageController.jumpToPage(idx);
  }

  /// إغلاق البحث وتصفير حالته (يمنع بقاء طبقة النتائج بعد اختيار نتيجة).
  void _closeHomeSearch() {
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    if (_homeSearchCtrl.text.isNotEmpty) _homeSearchCtrl.clear();
    if (_searchQuery.isNotEmpty) setState(() => _searchQuery = '');
  }

  Widget _searchSectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 2),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      );

  /// بطاقة تشخيص الذكر العائم: الحالة الحقيقية + زر تجربة + فحص.
  Widget _buildOverlayStatusCard(_AzkariAppState s) {
    final granted = s._overlayGranted;
    final running = s._overlayRunning;
    final statusText = !granted
        ? s.tr('صلاحية الظهور فوق التطبيقات غير ممنوحة',
            'Overlay permission is not granted', 'Üzerinde gösterim izni yok')
        : running
            ? s.tr('الخدمة تعمل — سيظهر الذكر حسب المدة',
                'Service running — the zikr will appear on schedule',
                'Servis çalışıyor — zikir aralıkla görünecek')
            : s._overlayNeedsStart
                ? s.tr('الخدمة متوقفة — اضغط «تشغيل الخدمة» لتعود',
                    'Service stopped — tap "Start service" to resume',
                    'Servis durdu — sürdürmek için "Servisi başlat"a dokunun')
                : s.tr('الخدمة متوقفة', 'Service is stopped', 'Servis durdu');
    final diag = s._overlayDiag;
    final lastCrash = diag['lastCrash'];
    final notificationsText = diag['notificationsEnabled'] == false
        ? s.tr('الإشعارات مطفأة', 'notifications off', 'bildirimler kapalı')
        : s.tr('الإشعارات مفعّلة', 'notifications on', 'bildirimler açık');
    final shows = diag['shows'];
    final lastShowAt = diag['lastShowAt'];
    String? lastShowText;
    if (lastShowAt is int && lastShowAt > 0) {
      final at = DateTime.fromMillisecondsSinceEpoch(lastShowAt);
      final hh = at.hour.toString().padLeft(2, '0');
      final mm = at.minute.toString().padLeft(2, '0');
      final ss = at.second.toString().padLeft(2, '0');
      lastShowText = '$hh:$mm:$ss';
    }
    final diagLine = diag.isEmpty
        ? null
        : 'SDK ${diag['sdk']} • ${diag['lastState'] ?? '-'} • '
            '${s.tr('ظهور', 'shown', 'gösterim')}: ${shows ?? 0}'
            '${lastShowText == null ? '' : ' • ${s.tr('آخر ظهور', 'last', 'son')}: $lastShowText'}'
            ' • $notificationsText';
    final error = s._overlayError;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: s.isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (granted && running
                  ? const Color(0xFF34D399)
                  : AppColors.skyBlue)
              .withOpacity(0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                granted && running
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                size: 17,
                color: granted && running
                    ? const Color(0xFF34D399)
                    : AppColors.skyBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusText,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 6),
            Text(
              error,
              style: const TextStyle(fontSize: 11, color: Color(0xFFF87171)),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            s.tr(
              'يعمل بعد الخروج من أذكاري حتى تُوقفه. إيقافه بالقوة من إعدادات النظام (Force stop) يُنهي الخدمة — هذا حدّ في أندرويد نفسه.',
              'Keeps working after you leave Azkari until you stop it. A forced stop from system settings ends the service — that is an Android limit.',
              'Azkari’den çıktıktan sonra siz durdurana kadar çalışır. Sistem ayarlarından zorla durdurmak servisi bitirir — bu Android’in sınırıdır.',
            ),
            style: TextStyle(
              fontSize: 10,
              color: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.color
                  ?.withOpacity(0.8),
            ),
          ),
          if (lastCrash is String && lastCrash.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              s.tr('آخر انهيار مسجَّل: ', 'Last recorded crash: ',
                      'Kaydedilen son çökme: ') +
                  lastCrash,
              style: const TextStyle(fontSize: 10, color: Color(0xFFF87171)),
            ),
          ],
          if (diagLine != null) ...[
            const SizedBox(height: 6),
            Text(
              diagLine,
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.color
                    ?.withOpacity(0.75),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (!granted)
                OutlinedButton.icon(
                  onPressed: () =>
                      ZikrOverlayService.instance.requestPermission(),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text(
                    s.tr('فتح الصلاحية', 'Open permission', 'İzni aç'),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              if (granted && !running)
                FilledButton.icon(
                  onPressed: () => s.startFloatingService(),
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 15),
                  label: Text(
                    s.tr('تشغيل الخدمة', 'Start service', 'Servisi başlat'),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () => s.showFloatingZikrNow(),
                icon: const Icon(Icons.play_arrow_rounded, size: 15),
                label: Text(
                  s.tr('تجربة الآن', 'Try now', 'Şimdi dene'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => s._refreshOverlayDiag(),
                icon: const Icon(Icons.refresh_rounded, size: 15),
                label: Text(
                  s.tr('فحص', 'Check', 'Kontrol'),
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _zikrSearchTile(ZikrItem z) {
    final s = widget.appState;
    final isDua = searchSectionForCategory(z.category) == SearchSection.duas;
    return ListTile(
      dense: true,
      leading: Icon(
        isDua ? Icons.volunteer_activism_rounded : Icons.auto_awesome_rounded,
        color: isDua ? const Color(0xFF10B981) : AppColors.skyBlue,
        size: 19,
      ),
      title: buildHighlightedSearchText(
        s.isTurkish ? z.turkishText : (s.isEnglish ? z.englishText : z.text),
        _searchQuery,
        textDirection: s.appLang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        baseStyle: TextStyle(
          color: Theme.of(context).textTheme.bodyLarge?.color,
          fontSize: 14.5,
        ),
      ),
      subtitle: Text(z.categoryForLang(s.appLang)),
      onTap: () {
        final category = z.category;
        final id = z.id;
        _closeHomeSearch();
        _openCategoryReader(category, highlightZikrId: id);
      },
    );
  }

  void _onKhushuChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    KhushuService.active.addListener(_onKhushuChanged);
    _initWidgetLaunch();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      UpdateService.checkForUpdate(
        context,
        isEnglish: widget.appState.isEnglish,
      );
      final today = DateTime.now().toIso8601String().split('T').first;
      if (widget.appState.dailyAyahEnabled &&
          widget.appState.lastDailyAyahDate != today) {
        widget.appState.lastDailyAyahDate = today;
        widget.appState.widget.prefs.setString('lastDailyAyahDate', today);
        await _showDailyAyahDialog();
      } else {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && !isSpotlightTourActive) _maybeShowRareDoubleRewardDialog();
        });
      }
      if (mounted && !(widget.appState.widget.prefs.getBool('seenHomeTour') ?? false)) {
        Future.delayed(const Duration(milliseconds: 450), () {
          if (mounted && !isSpotlightTourActive) _startHomeSpotlightTour();
        });
      }
    });
  }


  void _checkTabSpotlightTour(int idx) {
    final s = widget.appState;
    final p = s.widget.prefs;
    if (idx == 2 && !(p.getBool('seenAzkarTour') ?? false)) {
      p.setBool('seenAzkarTour', true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showSpotlightTour(
          context,
          nextLabel: s.tr('التالي', 'Next', 'İleri'),
          finishLabel: s.tr('تم', 'Done', 'Tamam'),
          skipLabel: s.tr('تخطي', 'Skip', 'Atla'),
          steps: [
            SpotlightStep(
              targetKey: _azkarAddKey,
              title: s.tr('إضافة ذكر جديد', 'Add Custom Zikr', 'Yeni Zikir Ekle'),
              body: s.tr('أضف أذكارك وأدعيتك الخاصة في أي وقت.', 'Add your own custom Azkar and Duas anytime.', 'İstediğiniz zaman kendi zikirlerinizi ekleyin.'),
            ),
            SpotlightStep(
              targetKey: _azkarGridKey,
              title: s.tr('أقسام الأذكار', 'Azkar Categories', 'Zikir Kategorileri'),
              body: s.tr('اضغط على أي قسم للقراءة مع العداد والتعديل والمشاركة.', 'Tap any category to read with counter, editing & sharing.', 'Sayaç, düzenleme ve paylaşım için herhangi bir kategoriye dokunun.'),
            ),
          ],
        );
      });
    } else if (idx == 3 && !(p.getBool('seenTasbihTour') ?? false)) {
      p.setBool('seenTasbihTour', true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showSpotlightTour(
          context,
          nextLabel: s.tr('التالي', 'Next', 'İleri'),
          finishLabel: s.tr('تم', 'Done', 'Tamam'),
          skipLabel: s.tr('تخطي', 'Skip', 'Atla'),
          steps: [
            SpotlightStep(
              targetKey: _tasbihPhraseKey,
              title: s.tr('اختيار صيغة التسبيح', 'Choose Tasbih Phrase', 'Tesbih İfadesi Seç'),
              body: s.tr('اختر من الأذكار الجاهزة أو أضف تسبيحك الخاص.', 'Pick from built-in phrases or add your own.', 'Hazır ifadelerden seçin veya kendiniz ekleyin.'),
            ),
            SpotlightStep(
              targetKey: _tasbihBtnKey,
              title: s.tr('العداد التفاعلي', 'Interactive Counter', 'Etkileşimli Sayaç'),
              body: s.tr('اضغط للتسبيح باهتزاز لطيف بدون إيقاف تلاوة القرآن.', 'Tap to count with gentle haptics without pausing Quran audio.', 'Kur’an sesini durdurmadan nazik titreşimle sayın.'),
            ),
          ],
        );
      });
    } else if (idx == 4 && !(p.getBool('seenSettingsTour') ?? false)) {
      p.setBool('seenSettingsTour', true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showSpotlightTour(
          context,
          nextLabel: s.tr('التالي', 'Next', 'İleri'),
          finishLabel: s.tr('تم', 'Done', 'Tamam'),
          skipLabel: s.tr('تخطي', 'Skip', 'Atla'),
          steps: [
            SpotlightStep(
              targetKey: _settingsFloatingKey,
              title: s.tr('الذكر العائم فوق التطبيقات', 'Floating Zikr Overlay', 'Uygulamalar Üzerinde Zikir'),
              body: s.tr('فعّل الذكر العائم واختر مدة ظهوره من 5 دقائق إلى ساعة.', 'Enable floating Zikr and pick interval from 5 min to 1 hour.', 'Yüzen zikri etkinleştirin ve 5 dk - 1 saat arası seçin.'),
            ),
            SpotlightStep(
              targetKey: _settingsFeedbackKey,
              title: s.tr('نصيحة لتطوير التطبيق', 'Suggest Improvements', 'Geliştirme Önerisi'),
              body: s.tr('شاركنا رأيك أو اقتراحك ليصلنا ونطور التطبيق باستمرار.', 'Send your feedback or ideas to help us improve the app.', 'Uygulamayı geliştirmemiz için fikirlerinizi gönderin.'),
            ),
          ],
        );
      });
    }
  }

  void _startHomeSpotlightTour() {
    final s = widget.appState;
    s.widget.prefs.setBool('seenHomeTour', true);
    showSpotlightTour(
      context,
      nextLabel: s.tr('التالي', 'Next', 'İleri'),
      finishLabel: s.tr('تم', 'Done', 'Tamam'),
      skipLabel: s.tr('تخطي', 'Skip', 'Atla'),
      steps: [
        SpotlightStep(
          targetKey: _navHomeKey,
          title: s.tr('الشاشة الرئيسية', 'Home', 'Ana Sayfa'),
          body: s.tr('هنا تجد الذكر الموصى به الآن، ومهامك اليومية، والوصول السريع.', 'Find your recommended Azkar, daily tasks, and quick shortcuts here.', 'Önerilen zikirleri, günlük görevleri ve kısayolları burada bulun.'),
        ),
        SpotlightStep(
          targetKey: _navQuranKey,
          title: s.tr('القرآن الكريم', 'Noble Quran', 'Kur’an-ı Kerim'),
          body: s.tr('قراءة، تلاوة صوتية، تتبع كلمة بكلمة، وتفسير بدون إنترنت.', 'Read, listen with word-by-word tracking, and view explanations offline.', 'Çevrimdışı okuyun, kelime takibiyle dinleyin ve tefsiri görün.'),
        ),
        SpotlightStep(
          targetKey: _navAzkarKey,
          title: s.tr('كل الأذكار', 'All Azkar', 'Tüm Zikirler'),
          body: s.tr('أذكار الصباح والمساء والنوم والصلاة مع إمكانية التعديل والمشاركة.', 'Morning, Evening, Sleep & Prayer Azkar with editing and card sharing.', 'Sabah, Akşam, Uyku ve Namaz zikirlerini düzenleyin ve paylaşın.'),
        ),
        SpotlightStep(
          targetKey: _navTasbihKey,
          title: s.tr('السبحة الإلكترونية', 'Digital Tasbih', 'Dijital Tesbih'),
          body: s.tr('سبّح باهتزاز لطيف بدون إيقاف التلاوة مع حفظ عداد كل ذكر.', 'Count effortlessly with gentle haptics without pausing Quran audio.', 'Kur’an sesini durdurmadan nazik titreşimle tesbih çekin.'),
        ),
        SpotlightStep(
          targetKey: _navSettingsKey,
          title: s.tr('الإعدادات', 'Settings', 'Ayarlar'),
          body: s.tr('تحكم بالخطوط، الذكر العائم، والتحديثات من هنا.', 'Customize fonts, floating reminders, and app updates here.', 'Yazı tiplerini, yüzen zikri ve güncellemeleri buradan ayarlayın.'),
        ),
        SpotlightStep(
          targetKey: _fbBtnKey,
          title: s.tr('حسابك في أذكاري', 'Your Account', 'Hesabınız'),
          body: s.tr('سجّل دخولك بفيسبوك لربط اسمك وإنجازاتك في التطبيق.', 'Sign in with Facebook to link your profile and achievements.', 'Profilinizi ve başarılarınızı bağlamak için Facebook ile giriş yapın.'),
        ),
        SpotlightStep(
          targetKey: _tasksCardKey,
          title: s.tr('المهام والإنجازات', 'Tasks & Achievements', 'Görevler ve Başarılar'),
          body: s.tr('تابع مواظبتك اليومية، المستويات، وملصقات التفاعل المتحركة.', 'Track your daily streak, tiers, and animated progress stickers.', 'Günlük serinizi, seviyeleri ve animasyonlu rozetleri takip edin.'),
        ),
      ],
    );
  }

  void _maybeShowRareDoubleRewardDialog() {
    final s = widget.appState;
    final today = DateTime.now().toIso8601String().split('T').first;
    if (s.lastDoubleRewardPromptDate.isNotEmpty) {
      final last = DateTime.tryParse(s.lastDoubleRewardPromptDate);
      if (last != null && DateTime.now().difference(last).inDays < 7) {
        return;
      }
    }
    if (Random().nextInt(6) != 0) return;
    s.lastDoubleRewardPromptDate = today;
    s.widget.prefs.setString('lastDoubleRewardPromptDate', today);
    showDoubleRewardShareDialog(context, s);
  }

  Future<void> _showDailyAyahDialog() async {
    final s = widget.appState;
    try {
      await QuranDataRepository.ensureLoaded();
      final qList = QuranDataRepository.surahs;
      final tList = QuranDataRepository.tafsirSurahs;
      if (qList.isEmpty || !mounted) return;

      final flatAyahs = <Map<String, dynamic>>[];
      for (int sIdx = 0; sIdx < qList.length; sIdx++) {
        final surah = qList[sIdx] as Map<String, dynamic>;
        final tSurah = sIdx < tList.length ? tList[sIdx] as Map<String, dynamic> : null;
        final ayahs = (surah['ayahs'] ?? []) as List<dynamic>;
        final tAyahs = tSurah != null ? ((tSurah['ayahs'] ?? []) as List<dynamic>) : <dynamic>[];
        final sNum = (surah['number'] as int?) ?? (sIdx + 1);
        for (int aIdx = 0; aIdx < ayahs.length; aIdx++) {
          final a = ayahs[aIdx] as Map<String, dynamic>;
          final tText = aIdx < tAyahs.length
              ? ((tAyahs[aIdx] as Map<String, dynamic>)['text'] ?? '').toString()
              : '';
          final cleanAyahText = stripLeadingBasmala(
            sNum,
            aIdx,
            (a['text'] ?? '').toString(),
          );
          flatAyahs.add({
'surah': surah['name'] ?? '',
'surahEn': surah['englishName'] ?? '',
'num': a['numberInSurah'] ?? (aIdx + 1),
'text': cleanAyahText,
'tafsir': tText,
          });
        }
      }
      if (flatAyahs.isEmpty || !mounted) return;

      int idx = Random().nextInt(flatAyahs.length);
      final qFont = s.widget.prefs.getString('quranFontFamily') ?? 'AmiriQuran';
      final qScale = s.widget.prefs.getDouble('quranFontScale') ?? 1.0;

      await showDialog(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDState) {
            final item = flatAyahs[idx];
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
'${item['surah']}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.skyBlue,
                      ),
                    ),
                    if (s.appLang != 'ar')
                      Text(
'${item['surahEn']}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: SingleChildScrollView(
                        child: Text(
'${item['text']} ﴿${item['num']}﴾',
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: qFont,
                            fontSize: 22 * qScale,
                            height: 1.9,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setDState(() {
                              idx = (idx - 1 + flatAyahs.length) % flatAyahs.length;
                            });
                            s.dailyAyahIndex = idx;
                            s.widget.prefs.setInt('dailyAyahIndex', idx);
                          },
                          icon: const Icon(Icons.chevron_left_rounded),
                          label: Text(s.tr('السابق', 'Prev', 'Önceki')),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setDState(() {
                              idx = (idx + 1) % flatAyahs.length;
                            });
                            s.dailyAyahIndex = idx;
                            s.widget.prefs.setInt('dailyAyahIndex', idx);
                          },
                          icon: const Icon(Icons.chevron_right_rounded),
                          label: Text(s.tr('التالي', 'Next', 'Sonraki')),
                        ),
                      ],
                    ),
                    const Divider(),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () {
                            showDialog(
                              context: ctx,
                              builder: (infoCtx) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22)),
                                title: Text(s.tr('معلومات عن الميزة', 'About Feature', 'Özellik Hakkında')),
                                content: Text(
                                  s.tr(
'هذه الميزة تساعدك على قراءة آية من القرآن بالتسلسل عند بدء تشغيل التطبيق.\n\nيمكنك إيقاف تفعيل الميزة من الإعدادات في وقت لاحق أو من الزر بالأسفل.\n\nملاحظة: الخط وحجم الخط المستخدمان هنا هما نفس إعدادات صفحة القرآن.',
'Shows a sequential Quran Ayah on startup using your Quran font settings. You can disable it anytime below or in Settings.',
'Uygulama açılışında sırayla bir Kur’an ayeti gösterir. İstediğiniz zaman aşağıdan veya Ayarlar’dan kapatabilirsiniz.',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      s.dailyAyahEnabled = false;
                                      s.saveAllState(resyncTimers: false);
                                      Navigator.pop(infoCtx);
                                      Navigator.pop(ctx);
                                    },
                                    child: Text(s.tr('إيقاف الميزة', 'Disable', 'Kapat'),
                                        style: const TextStyle(color: Colors.redAccent)),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(infoCtx),
                                    child: Text(s.tr('متابعة', 'Continue', 'Devam')),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Text(s.tr('معلومات عن الميزة', 'Info', 'Bilgi')),
                        ),
                        TextButton(
                          onPressed: () {
                            final tafsir = (item['tafsir'] as String).isNotEmpty
                                ? item['tafsir'] as String
                                : s.tr('التفسير غير متوفر لهذه الآية.', 'Tafsir unavailable.');
                            showDialog(
                              context: ctx,
                              builder: (tCtx) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22)),
                                title: Text(s.tr('تفسير الآية', 'Tafsir', 'Tefsir')),
                                content: SingleChildScrollView(child: Text(tafsir)),
                                actions: [
                                  FilledButton(
                                    onPressed: () => Navigator.pop(tCtx),
                                    child: Text(s.tr('إغلاق', 'Close', 'Kapat')),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Text(s.tr('تفسير الآية', 'Tafsir', 'Tefsir')),
                        ),
                        FilledButton(
                          onPressed: () {
                            s.dailyAyahIndex = (idx + 1) % flatAyahs.length;
                            s.widget.prefs.setInt('dailyAyahIndex', s.dailyAyahIndex);
                            Navigator.pop(ctx);
                          },
                          child: Text(s.tr('تم', 'Done', 'Tamam')),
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
    } catch (_) {}
  }

  void _openCategoryReader(String category,
      {int initialIndex = 0, int? highlightZikrId}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AzkarReaderScreen(
          appState: widget.appState,
          category: category,
          initialIndex: initialIndex,
          highlightZikrId: highlightZikrId,
        ),
      ),
    );
  }

  void _openExplore({int tab = 0}) {
    final s = widget.appState;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExploreIslamicScreen(
          isEnglish: s.isEnglish,
          isDarkMode: s.isDarkMode,
          initialTab: tab,
        ),
      ),
    );
  }

  void _shareAppWithFriend() {
    final s = widget.appState;
    Share.share(
      s.tr(
'حمّل تطبيق «أذكاري» للأذكار اليومية والقرآن والسبحة بدون إنترنت:\n$kAppDownloadLink\nشارك تؤجر ',
'Download Azkari app for daily Azkar, Quran & offline Tasbih:\n$kAppDownloadLink',
      ),
    );
  }

  Future<void> _rateApp() async {
    final uri = Uri.parse(kAppDownloadLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openAchievementsScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AchievementsScreen(appState: widget.appState),
      ),
    );
  }

  void _openSurahDirectly(int surahNum) {
    final s = widget.appState;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FutureBuilder<void>(
          future: QuranDataRepository.ensureLoaded(),
          builder: (ctx, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return SurahReaderScreen(
              initialSurahNumber: surahNum,
              prefs: s.widget.prefs,
              isDarkMode: s.isDarkMode,
              isEnglish: s.isEnglish,
              initialFontScale: s.fontScale,
              onSurahCompleted: () {
                if (surahNum == 67) s.taskMulkDone = true;
                if (surahNum == 18) s.taskKahfDone = true;
                s.recordDailyActivity();
              },
            );
          },
        ),
      ),
    );
  }

  Widget _assetIcon(String path, IconData fallback, {double size = 34}) {
    return Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) =>
          Icon(fallback, size: size * 0.85, color: AppColors.skyBlue),
    );
  }

  void _openSettingsPage() {
    final s = widget.appState;
    final isDark = s.isDarkMode;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryBlue;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (routeCtx) => Scaffold(
          appBar: AppBar(
            title: Text(s.tr('الإعدادات', 'Settings')),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(routeCtx),
            ),
          ),
          body: _buildSettingsTab(routeCtx, cardColor, borderColor, primary, textSecondary),
        ),
      ),
    );
  }

  MoreStats _moreStats() {
    final s = widget.appState;
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - DateTime.monday));
    final weekDays = s.activeDaysHistory
        .where((d) => DateTime.tryParse(d) != null &&
            !DateTime.parse(d).isBefore(startOfWeek))
        .length;
    final todayItems = s.azkarList.where((z) => z.category == 'morning' || z.category == 'evening');
    final done = todayItems.where((z) => z.count >= z.target).length;
    return MoreStats(
      tasbihLifetime: s.tasbihLifetime,
      streak: s.currentStreak,
      azkarDoneToday: done,
      azkarTotalToday: todayItems.length,
      azkarDaysThisWeek: weekDays,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final isDark = s.isDarkMode;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryBlue;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final pages = [
      _buildHomeTab(context, cardColor, borderColor, primary, textSecondary),
      QuranHomeScreen(
        prefs: s.widget.prefs,
        isDarkMode: s.isDarkMode,
        isEnglish: s.isEnglish,
        appLang: s.appLang,
        fontScale: s.fontScale,
      ),
      _buildAllAzkarTab(context, cardColor, borderColor, primary, textSecondary),
      _buildTasbihTab(context, cardColor, borderColor, primary, textSecondary),
      MoreHubScreen(
        prefs: s.widget.prefs,
        appLang: s.appLang,
        isDarkMode: s.isDarkMode,
        stats: _moreStats(),
        onOpenSettings: _openSettingsPage,
        // F11: شاشة المفضلة تقرأ نفس كائنات الحالة (بلا نسخ ولا إعادة تهيئة).
        favoritesProvider: () =>
            s.azkarList.where((ZikrItem z) => z.favorite).toList(),
        fontScale: s.fontScale,
        fontFamily: s.azkarFontFamily,
        onRemoveFavorite: (ZikrItem item) async {
          final bool ok = await s.setFavoriteAndSave(item, value: false);
          s.saveLightState();
          return ok;
        },
      ),
    ];

    final drawerContent = _buildLeftDrawer(context, cardColor, primary);

    return Scaffold(
      key: _scaffoldKey,
      endDrawer: s.isEnglish ? null : drawerContent,
      drawer: s.isEnglish ? drawerContent : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (idx) {
                  if (_currentIndex != idx) {
                    setState(() => _currentIndex = idx);
                    Future.delayed(const Duration(milliseconds: 420), () {
                      if (mounted && _currentIndex == idx && !isSpotlightTourActive) {
                        _checkTabSpotlightTour(idx);
                      }
                    });
                  }
                },
                children: pages,
              ),
            ),
            StreamBuilder(
              stream: QuranAudioManager.instance.player.playerStateStream,
              builder: (context, snap) {
                final mgr = QuranAudioManager.instance;
                final player = mgr.player;
                final pState = snap.data;
                final active = player.audioSource != null &&
                    mgr.currentSurahNumber != null &&
                    pState != null &&
                    pState.processingState.name != 'idle' &&
                    pState.processingState.name != 'completed';
                if (!active) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: (s.isDarkMode ? const Color(0xFF0F172A) : Colors.white)
                        .withOpacity(0.95),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                        color: AppColors.skyBlue.withOpacity(0.45), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.graphic_eq_rounded,
                          color: AppColors.skyBlue, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SurahReaderScreen(
                                  prefs: s.widget.prefs,
                                  initialSurahNumber: mgr.currentSurahNumber!,
                                  isEnglish: s.isEnglish,
                                  appLang: s.appLang,
                                  isDarkMode: s.isDarkMode,
                                  initialFontScale: s.fontScale,
                                ),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.appLang == 'ar'
                                    ? mgr.currentSurahName
                                    : (mgr.currentSurahNameEn.isNotEmpty
                                        ? mgr.currentSurahNameEn
                                        : mgr.currentSurahName),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              Text(
                                s.appLang == 'ar'
                                    ? mgr.currentReciterName
                                    : (mgr.currentReciterNameEn.isNotEmpty
                                        ? mgr.currentReciterNameEn
                                        : mgr.currentReciterName),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          if (pState.playing) {
                            await player.pause();
                          } else {
                            await player.play();
                          }
                        },
                        icon: Icon(
                          pState.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: AppColors.skyBlue,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          await player.stop();
                        },
                        icon: const Icon(Icons.close_rounded, size: 19),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
      extendBody: true,
      bottomNavigationBar: KhushuService.active.value ? null : SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: (s.isDarkMode ? const Color(0xFF0B1220) : Colors.white)
                .withOpacity(0.90),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: (s.isDarkMode ? Colors.white : AppColors.primaryBlue)
                  .withOpacity(0.16),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(s.isDarkMode ? 0.50 : 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: NavigationBar(
              height: 62,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedIndex: _currentIndex,
              onDestinationSelected: (idx) {
                setState(() => _currentIndex = idx);
                if (_pageController.hasClients) {
                  _pageController.animateToPage(
                    idx,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              indicatorColor: primary.withOpacity(0.18),
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.home_rounded, key: _navHomeKey),
                  label: s.tr('الرئيسية', 'Home'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_rounded, key: _navQuranKey),
                  label: s.tr('القرآن', 'Quran'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded, key: _navAzkarKey),
                  label: s.tr('الأذكار', 'Azkar'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.scatter_plot_rounded, key: _navTasbihKey),
                  label: s.tr('السبحة', 'Tasbih'),
                ),
                NavigationDestination(
                  icon: Icon(Icons.apps_rounded, key: _navSettingsKey),
                  label: s.tr('المزيد', 'More', 'Daha fazla'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftDrawer(BuildContext context, Color cardColor, Color primary) {
    final s = widget.appState;
    return Drawer(
      backgroundColor: cardColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF0288D1)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white24,
                        backgroundImage: s.fbUserPhoto.isNotEmpty
                            ? NetworkImage(s.fbUserPhoto)
                            : null,
                        child: s.fbUserPhoto.isEmpty
                            ? const Icon(Icons.person_rounded,
                                color: Colors.white, size: 28)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.fbUserName.isNotEmpty
                              ? s.fbUserName
                              : s.tr('ضيف أذكاري', 'Azkari Guest'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0D47A1),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        if (s.fbUserName.isEmpty) {
                          s.loginWithFacebook(context);
                        } else {
                          s.logoutFacebook();
                        }
                      },
                      icon: const Icon(Icons.facebook_rounded),
                      label: Text(
                        s.fbUserName.isEmpty
                            ? s.tr('تسجيل الدخول بفيسبوك', 'Login with Facebook')
                            : s.tr('تسجيل الخروج', 'Sign Out'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Builder(builder: (_) {
              final isPro = AzkariProManager.isPro(s.widget.prefs);
              final expDt = AzkariProManager.expiresAt(s.widget.prefs);
              final remDays = AzkariProManager.remainingDays(s.widget.prefs);
              final devCount = AzkariProManager.linkedDevicesCount(s.widget.prefs);
              final lastRef = AzkariProManager.lastReference(s.widget.prefs);
              if (!isPro) {
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withOpacity(0.55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.workspace_premium_rounded,
                              color: Color(0xFFF59E0B), size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.tr('ترقية إلى أذكاري PRO', 'Upgrade to Azkari PRO', 'Azkari PRO’ya Yükselt'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.tr('تلاوة وتصحيح، ردد واحفظ، وتوقيت الكلمات.',
'Tilawa, Repeat & Memorize & QUL Timings.'),
                        style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFF59E0B),
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () async {
                                Navigator.pop(context);
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => Sha7nawyPaymentScreen(
                                      prefs: s.widget.prefs,
                                      appLang: s.appLang,
                                      isDarkMode: s.isDarkMode,
                                      initialProMode: true,
                                    ),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                              child: Text(s.tr('ترقية الآن', 'Upgrade'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900, fontSize: 12)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: () async {
                              await AzkariProManager.syncServerSubscription(s.widget.prefs);
                              if (mounted) setState(() {});
                            },
                            child: Text(s.tr('استعادة', 'Restore'),
                                style: const TextStyle(fontSize: 11.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }

              final expText = expDt != null
                  ? AzkariProManager.formatExpiryDate(expDt, s.appLang)
                  : s.tr('دائم', 'Lifetime');
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFF59E0B).withOpacity(0.18),
                      const Color(0xFF0D47A1).withOpacity(0.14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withOpacity(0.65),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [Color(0xFFFDE047), Color(0xFFF59E0B)]),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium_rounded,
                                  size: 13, color: Colors.black),
                              SizedBox(width: 4),
                              Text('PRO مُفعّل',
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900)),
                            ],
                          ),
                        ),
                        Text(
                          s.tr('متبقٍ $remDays يوم', '$remDays days left'),
                          style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF59E0B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
'${s.tr('ينتهي في:', 'Expires:')} $expText',
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
'${s.tr('الأجهزة المرتبطة:', 'Devices:')} $devCount / 2  •  ${s.tr('يعمل بدون إنترنت', 'Offline Ready')}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    if (lastRef.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: lastRef));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(s.tr('تم نسخ الرقم المرجعي: $lastRef',
'Copied reference: $lastRef')),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
'${s.tr('آخر مرجع:', 'Ref:')} $lastRef',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 10.5, color: Color(0xFF38BDF8)),
                              ),
                            ),
                            const Icon(Icons.copy_rounded,
                                size: 13, color: Color(0xFF38BDF8)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.star_rounded, color: primary),
              title: Text(s.tr('المفضلة', 'Favorites')),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => FavoritesScreen(
                      itemsProvider: () => s.azkarList
                          .where((ZikrItem z) => z.favorite)
                          .toList(),
                      onRemoveFavorite: (ZikrItem item) async {
                        final bool ok =
                            await s.setFavoriteAndSave(item, value: false);
                        s.saveLightState();
                        return ok;
                      },
                      lang: s.appLang,
                      isDarkMode: s.isDarkMode,
                      fontScale: s.fontScale,
                      fontFamily: s.azkarFontFamily,
                    ),
                  ),
                );
              },
            ),


            ListTile(
              leading: Icon(Icons.emoji_events_rounded, color: primary),
              title: Text(
                  s.tr('الإنجازات والمهام اليومية', 'Achievements & Tasks')),
              subtitle: Text(
                s.tr('المواظبة الحالية: ${s.currentStreak} يوم',
'Current streak: ${s.currentStreak} days'),
              ),
              onTap: () {
                Navigator.pop(context);
                _openAchievementsScreen();
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => s.showLanguagePicker(context),
                      icon: Icon(Icons.public_rounded, color: primary),
                      label: Text(
                        s.appLang == 'tr'
                            ? 'Türkçe'
                            : (s.appLang == 'en' ? 'English' : 'العربية'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: s.tr('تبديل المظهر', 'Toggle Theme'),
                    onPressed: () {
                      s.isDarkMode = !s.isDarkMode;
                      s.saveAllState(resyncTimers: false);
                    },
                    icon: Icon(
                      s.isDarkMode
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(
                s.buttonSoundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                color: primary,
              ),
              title: Text(s.tr('صوت الأزرار', 'Button Sound')),
              trailing: Switch(
                value: s.buttonSoundEnabled,
                onChanged: (v) {
                  s.buttonSoundEnabled = v;
                  s.saveAllState();
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.share_rounded, color: primary),
              title: Text(s.tr('مشاركة التطبيق مع صديق', 'Share with a Friend')),
              onTap: () {
                Navigator.pop(context);
                _shareAppWithFriend();
              },
            ),
            ListTile(
              leading: Icon(Icons.star_rate_rounded, color: primary),
              title: Text(s.tr('قيّم التطبيق', 'Rate App')),
              onTap: () {
                Navigator.pop(context);
                _rateApp();
              },
            ),
            ListTile(
              leading: Icon(Icons.system_update_rounded, color: primary),
              title: Text(s.tr('التحقق من التحديثات', 'Check for Updates')),
              onTap: () {
                Navigator.pop(context);
                UpdateService.checkForUpdate(
                  context,
                  isEnglish: s.isEnglish,
                  showNoUpdateMessage: true,
                );
              },
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                children: [
                  Text(
                    s.tr('تواصل معنا', 'Follow Us'),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Facebook',
                        onPressed: () => launchUrl(
                            Uri.parse('https://facebook.com'),
                            mode: LaunchMode.externalApplication),
                        icon: _assetIcon('assets/images/social_facebook.png',
                            Icons.facebook_rounded,
                            size: 28),
                      ),
                      IconButton(
                        tooltip: 'Instagram',
                        onPressed: () => launchUrl(
                            Uri.parse('https://instagram.com'),
                            mode: LaunchMode.externalApplication),
                        icon: _assetIcon('assets/images/social_instagram.png',
                            Icons.camera_alt_rounded,
                            size: 28),
                      ),
                      IconButton(
                        tooltip: 'TikTok',
                        onPressed: () => launchUrl(
                            Uri.parse('https://tiktok.com'),
                            mode: LaunchMode.externalApplication),
                        icon: _assetIcon('assets/images/social_tiktok.png',
                            Icons.audiotrack_rounded,
                            size: 28),
                      ),
                      InkWell(
                  borderRadius: BorderRadius.circular(99),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => Sha7nawyPaymentScreen(
                          prefs: s.widget.prefs,
                          appLang: s.appLang,
                          isDarkMode: s.isDarkMode,
                          initialProMode: true,
                        ),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: AzkariProManager.isPro(s.widget.prefs)
                          ? const LinearGradient(colors: [Color(0xFFFDE047), Color(0xFFF59E0B)])
                          : null,
                      color: AzkariProManager.isPro(s.widget.prefs)
                          ? null
                          : const Color(0xFFF59E0B).withOpacity(0.14),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: const Color(0xFFF59E0B).withOpacity(0.65),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.workspace_premium_rounded,
                          size: 14,
                          color: AzkariProManager.isPro(s.widget.prefs)
                              ? Colors.black
                              : const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AzkariProManager.isPro(s.widget.prefs)
                              ? 'PRO'
                              : s.tr('ترقية', 'Upgrade', 'Yükselt'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: AzkariProManager.isPro(s.widget.prefs)
                                ? Colors.black
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                        tooltip: 'Email',
                        onPressed: () => launchUrl(
                            Uri.parse('mailto:support@azkari.app'),
                            mode: LaunchMode.externalApplication),
                        icon: _assetIcon('assets/images/social_email.png',
                            Icons.email_rounded,
                            size: 28),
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

  Widget _buildHomeTab(BuildContext context, Color cardColor, Color borderColor,
      Color primary, Color textSecondary) {
    final s = widget.appState;
    final now = DateTime.now();
    final hour = now.hour;
    final isMorning = hour >= 3 && hour < 15;
    final activeCategory = isMorning ? 'morning' : 'evening';
    final activeItems =
        s.azkarList.where((z) => z.category == activeCategory).toList();
    final activeDone = activeItems.where((z) => z.count >= z.target).length;
    final progress =
        activeItems.isEmpty ? 0.0 : activeDone / activeItems.length;
    final isFriday = now.weekday == DateTime.friday;
    final normQuery = normalizeArabicForSearch(_searchQuery);

    // نتائج البحث تُحسب مرة واحدة ومرتبة: أذكار ← أدعية ← قرآن (سور ثم آيات).
    final azkarHits = <ZikrItem>[];
    final duaHits = <ZikrItem>[];
    final surahHits = <Map<String, dynamic>>[];
    final ayahHits = <Map<String, dynamic>>[];
    if (normQuery.isNotEmpty) {
      final lowerQuery = _searchQuery.trim().toLowerCase();
      for (final z in s.azkarList) {
        final hit = normalizeArabicForSearch(z.text).contains(normQuery) ||
            z.englishText.toLowerCase().contains(lowerQuery) ||
            z.turkishText.toLowerCase().contains(lowerQuery);
        if (!hit) continue;
        if (searchSectionForCategory(z.category) == SearchSection.duas) {
          duaHits.add(z);
        } else {
          azkarHits.add(z);
        }
      }
      final normLat = normalizeLatinForSearch(_searchQuery);
      for (final sr in QuranDataRepository.surahs) {
        if (surahHits.length >= 4) break;
        final nameHit =
            normalizeArabicForSearch((sr['name'] ?? '').toString()).contains(normQuery);
        final latinHit = normLat.isNotEmpty &&
            (normalizeLatinForSearch((sr['englishName'] ?? '').toString())
                    .contains(normLat) ||
                normalizeLatinForSearch(
                        (sr['englishNameTranslation'] ?? '').toString())
                    .contains(normLat));
        if (nameHit || latinHit || sr['number'].toString() == _searchQuery.trim()) {
          surahHits.add(sr);
        }
      }
      if (normQuery.length >= 2) {
        for (final sr in QuranDataRepository.surahs) {
          if (ayahHits.length >= 4) break;
          for (final ay in (sr['ayahs'] as List<dynamic>)) {
            final aTxt = (ay['text'] ?? '').toString();
            if (normalizeArabicForSearch(aTxt).contains(normQuery)) {
              ayahHits.add({
                'sNum': sr['number'],
                'sName': s.appLang == 'ar' ? sr['name'] : sr['englishName'],
                'aNum': ay['numberInSurah'],
                'text': aTxt,
              });
              if (ayahHits.length >= 4) break;
            }
          }
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.appLang == 'ar'
                        ? 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'
                        : 'Bismillahirrahmanirrahim',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: s.appLang == 'ar' ? 'AmiriQuran' : null,
                      fontSize: s.appLang == 'ar' ? 20 : 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatHijriAndGregorian(now, s.appLang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (s.fbUserName.isEmpty) {
                      s.loginWithFacebook(context);
                    }
                  },
                  key: _fbBtnKey,
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: primary.withOpacity(0.18),
                    backgroundImage: s.fbUserPhoto.isNotEmpty
                        ? NetworkImage(s.fbUserPhoto)
                        : null,
                    child: s.fbUserPhoto.isEmpty
                        ? const Icon(Icons.facebook_rounded, size: 18)
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: () {
                                    setState(() => _showSearch = !_showSearch);
                                    if (_showSearch && QuranDataRepository.surahs.isEmpty) {
                                      QuranDataRepository.ensureLoaded().then((_) {
                                        if (mounted) setState(() {});
                                      });
                                    }
                  },
                  icon: const Icon(Icons.search_rounded),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: () {
                                    if (s.isEnglish) {
                      _scaffoldKey.currentState?.openDrawer();
                    } else {
                      _scaffoldKey.currentState?.openEndDrawer();
                    }
                  },
                  icon: const Icon(Icons.menu_rounded),
                ),
              ],
            ),
          ],
        ),
        if (_showSearch) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _homeSearchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: s.tr('ابحث في الأذكار، الأدعية، السور، أو الآيات...', 'Search Azkar, Duas, Surahs, or Ayahs...', 'Zikir, Dua, Sure veya Ayet ara...'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: s.tr('إغلاق البحث', 'Close search', 'Aramayı kapat'),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _closeHomeSearch,
                    ),
              filled: true,
              fillColor: cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: borderColor),
              ),
            ),
          ),
          if (normQuery.isNotEmpty) ...[
            const SizedBox(height: 10),
            // 1) الأذكار
            if (azkarHits.isNotEmpty) ...[
              _searchSectionLabel(s.tr('الأذكار', 'Azkar', 'Zikirler')),
              ...azkarHits.take(5).map(_zikrSearchTile),
            ],
            // 2) الأدعية
            if (duaHits.isNotEmpty) ...[
              _searchSectionLabel(s.tr('الأدعية', 'Duas', 'Dualar')),
              ...duaHits.take(3).map(_zikrSearchTile),
            ],
            // 3) القرآن الكريم: السور ثم الآيات
            if (surahHits.isNotEmpty || ayahHits.isNotEmpty)
              _searchSectionLabel(
                  s.tr('القرآن الكريم', 'The Quran', 'Kur’an-ı Kerim')),
            ...surahHits.map((sr) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.menu_book_rounded,
                      color: AppColors.skyBlue, size: 20),
                  title: buildHighlightedSearchText(
                    s.appLang == 'ar'
                        ? (sr['name'] ?? '').toString()
                        : (sr['englishName'] ?? '').toString(),
                    _searchQuery,
                    baseStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  subtitle: Text(s.tr('سورة من القرآن الكريم', 'Quran Surah',
                      'Kur’an Suresi')),
                  onTap: () {
                    final surahNumber = sr['number'] as int;
                    _closeHomeSearch();
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SurahReaderScreen(
                        prefs: s.widget.prefs,
                        initialSurahNumber: surahNumber,
                        flashSurahHeader: true,
                        isEnglish: s.isEnglish,
                        appLang: s.appLang,
                        isDarkMode: s.isDarkMode,
                        initialFontScale: s.fontScale,
                      ),
                    ));
                  },
                )),
            ...ayahHits.map((ah) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.auto_stories_rounded,
                      color: Colors.amber, size: 20),
                  title: buildHighlightedSearchText(
                    (ah['text'] ?? '').toString(),
                    _searchQuery,
                    textDirection: TextDirection.rtl,
                    baseStyle: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                      '${ah['sName']} • ${s.tr('الآية', 'Ayah', 'Ayet')} ${ah['aNum']}'),
                  onTap: () {
                    final sNum = ah['sNum'] as int;
                    final aNum = ah['aNum'] as int;
                    _closeHomeSearch();
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SurahReaderScreen(
                        prefs: s.widget.prefs,
                        initialSurahNumber: sNum,
                        jumpToAyah: aNum,
                        isEnglish: s.isEnglish,
                        appLang: s.appLang,
                        isDarkMode: s.isDarkMode,
                        initialFontScale: s.fontScale,
                      ),
                    ));
                  },
                )),
          ],
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0D47A1), Color(0xFF0288D1)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s.tr('موصى به الآن', 'Recommended Now'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    s.tr('$activeDone من ${activeItems.length} مكتمل',
'$activeDone / ${activeItems.length} done'),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                isMorning
                    ? s.tr('أذكار الصباح', 'Morning Azkar')
                    : s.tr('أذكار المساء', 'Evening Azkar'),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                s.tr('حصن يومك بالذكر؛ قراءة هادئة ومصادر صحيحة موثقة.',
'Fortify your day with authentic daily remembrance.'),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _openCategoryReader(activeCategory),
                    child: Text(s.tr('ابدأ الآن ←', 'Start Now →'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.skyBlue),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _quickCard(
                cardColor,
                borderColor,
                _assetIcon('assets/images/icon_quran.png', Icons.menu_book_rounded),
                s.tr('القرآن الكريم', 'Quran'),
                () => setState(() => _currentIndex = 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _quickCard(
                cardColor,
                borderColor,
                _assetIcon('assets/images/icon_dua.png', Icons.spa_rounded),
                s.tr('دعاء وشعورك', 'Mood Dua'),
                () => _openExplore(tab: 0),
              ),
            ),

          ],
        ),
        const SizedBox(height: 14),
        Container(
          key: _tasksCardKey,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.tr('المهام اليومية (تلقائية)', 'Daily Tasks (Auto)'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: _openAchievementsScreen,
                    child: Text(s.tr('الإنجازات ', 'Achievements ')),
                  ),
                ],
              ),
              _autoTaskTile(
                s.tr('أذكار الصباح', 'Morning Azkar'),
                s.taskMorningDone,
                () => _openCategoryReader('morning'),
              ),
              _autoTaskTile(
                s.tr('أذكار المساء', 'Evening Azkar'),
                s.taskEveningDone,
                () => _openCategoryReader('evening'),
              ),
              _autoTaskTile(
                s.tr('أذكار النوم', 'Sleep Azkar'),
                s.taskSleepDone,
                () => _openCategoryReader('sleep'),
              ),
              _autoTaskTile(
                s.tr('قراءة سورة الملك يومياً', 'Read Surah Al-Mulk'),
                s.taskMulkDone,
                () => _openSurahDirectly(67),
              ),
              if (isFriday)
                _autoTaskTile(
                  s.tr('قراءة سورة الكهف (يوم الجمعة)',
'Surah Al-Kahf (Friday)'),
                  s.taskKahfDone,
                  () => _openSurahDirectly(18),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _autoTaskTile(String title, bool done, VoidCallback onTap) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
        color: done ? Colors.greenAccent : Colors.grey,
      ),
      title: Text(
        title,
        style: TextStyle(
          decoration: done ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
      onTap: onTap,
    );
  }

  Widget _buildAllAzkarTab(BuildContext context, Color cardColor,
      Color borderColor, Color primary, Color textSecondary) {
    final s = widget.appState;
    final allCategories = [
      ('morning', Icons.wb_sunny_rounded, s.tr('أذكار الصباح', 'Morning Azkar')),
      ('evening', Icons.nights_stay_rounded, s.tr('أذكار المساء', 'Evening Azkar')),
      ('prayer', Icons.mosque_rounded, s.tr('أذكار الصلاة وبعدها', 'Prayer Azkar')),
      ('adhan', Icons.campaign_rounded, s.tr('أذكار الأذان', 'Adhan Azkar')),
      ('sleep', Icons.bedtime_rounded, s.tr('أذكار النوم', 'Sleep Azkar')),
      ('wakeup', Icons.light_mode_rounded, s.tr('أذكار الاستيقاظ', 'Wake-up Azkar')),
      ('mosque', Icons.account_balance_rounded, s.tr('أذكار المسجد', 'Mosque Azkar')),
      ('wudu', Icons.water_drop_rounded, s.tr('أذكار الوضوء', 'Wudu Azkar')),
      ('daily', Icons.home_rounded, s.tr('المنزل والسفر', 'Home & Travel')),
      ('food', Icons.restaurant_rounded, s.tr('أذكار الطعام', 'Food Azkar')),
      ('khala', Icons.clean_hands_rounded, s.tr('دخول الخلاء والخروج', 'Restroom Dua')),
      ('supplications', Icons.favorite_rounded, s.tr('أذكار وأدعية عامة', 'General Azkar')),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _assetIcon('assets/images/icon_azkar.png', Icons.auto_awesome,
                    size: 30),
                const SizedBox(width: 8),
                Text(s.tr('كل الأذكار', 'All Azkar'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _showAddCustomZikrDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(s.tr('إضافة ذكر', 'Add Zikr')),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (s.customAzkar.isNotEmpty) ...[
          Text(s.tr('أذكاري المخصصة (رتّبها بالأسهم)', 'My Custom Azkar'),
              style: TextStyle(color: primary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...s.customAzkar.asMap().entries.map((entry) {
            final idx = entry.key;
            final z = entry.value;
            return Card(
              color: cardColor,
              child: ListTile(
                title: Text(z['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
'${z['before'] != '' ? '${z['before']}\n' : ''}${z['text']}\n(${z['target'] ?? 1}x) ${z['note'] ?? ''}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                      onPressed: idx > 0
                          ? () {
                              final item = s.customAzkar.removeAt(idx);
                              s.customAzkar.insert(idx - 1, item);
                              s.saveAllState();
                            }
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                      onPressed: idx < s.customAzkar.length - 1
                          ? () {
                              final item = s.customAzkar.removeAt(idx);
                              s.customAzkar.insert(idx + 1, item);
                              s.saveAllState();
                            }
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.redAccent, size: 18),
                      onPressed: () {
                        s.customAzkar.removeAt(idx);
                        s.saveAllState();
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
        ],
        GridView.builder(
          itemCount: allCategories.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (ctx, idx) {
            final (catKey, iconData, label) = allCategories[idx];
            return InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                final exists = s.azkarList.any((z) => z.category == catKey);
                if (exists) {
                  _openCategoryReader(catKey);
                } else {
                  _openBuiltInExtraCategory(catKey, label);
                }
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(iconData, color: AppColors.skyBlue, size: 26),
                    Text(label,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  void _openBuiltInExtraCategory(String catKey, String label) {
    final s = widget.appState;
    final Map<String, List<(String, String)>> extrasAr = {
'adhan': [
        (
'عند سماع المؤذن: يقول مثل ما يقول المؤذن إلا في الحيعلتين فيقول: لا حول ولا قوة إلا بالله.',
'متفق عليه',
        ),
        (
'اللهم رب هذه الدعوة التامة، والصلاة القائمة، آت محمداً الوسيلة والفضيلة، وابعثه مقاماً محموداً الذي وعدته.',
'رواه البخاري',
        ),
      ],
'mosque': [
        ('دخول المسجد: اللهم افتح لي أبواب رحمتك.', 'رواه مسلم'),
        ('الخروج من المسجد: اللهم إني أسألك من فضلك.', 'رواه مسلم'),
      ],
'wudu': [
        ('قبل الوضوء: بسم الله.', 'رواه أبو داود'),
        (
'بعد الوضوء: أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمداً عبده ورسوله.',
'رواه مسلم',
        ),
      ],
'food': [
        ('قبل الطعام: بسم الله (فإن نسي: بسم الله أوله وآخره).', 'رواه أبو داود'),
        (
'بعد الطعام: الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة.',
'رواه الترمذي',
        ),
      ],
'khala': [
        ('عند الدخول: اللهم إني أعوذ بك من الخبث والخبائث.', 'متفق عليه'),
        ('عند الخروج: غفرانك.', 'رواه أبو داود والترمذي'),
      ],
    };

    final Map<String, List<(String, String)>> extrasEn = {
'adhan': [
        ('Repeat what the Mu’adhdhin says, except at Hayya alas-Salah/Falah say: La hawla wa la quwwata illa billah.', 'Agreed upon'),
        ('Allahumma Rabba hadhihid-da’watit-tammah, was-salatil-qa’imah, ati Muhammadanil-wasilata wal-fadilah.', 'Sahih Al-Bukhari'),
      ],
'mosque': [
        ('Entering the Mosque: Allahumma-ftah li abwaba rahmatik (O Allah, open the doors of Your mercy for me).', 'Sahih Muslim'),
        ('Leaving the Mosque: Allahumma inni as’aluka min fadlik (O Allah, I ask You from Your bounty).', 'Sahih Muslim'),
      ],
'wudu': [
        ('Before Wudu: Bismillah (In the name of Allah).', 'Abu Dawud'),
        ('After Wudu: Ash-hadu an la ilaha illAllahu wahdahu la sharika lah, wa ash-hadu anna Muhammadan abduhu wa rasuluh.', 'Sahih Muslim'),
      ],
'food': [
        ('Before Eating: Bismillah (If forgotten: Bismillahi awwalahu wa akhirah).', 'Abu Dawud'),
        ('After Eating: Alhamdulillahil-ladhi at’amani hadha wa razaqanihi min ghayri hawlin minni wa la quwwah.', 'At-Tirmidhi'),
      ],
'khala': [
        ('Entering Restroom: Allahumma inni a’udhu bika minal-khubuthi wal-khaba’ith.', 'Agreed upon'),
        ('Leaving Restroom: Ghufranaka (I seek Your forgiveness).', 'Abu Dawud & At-Tirmidhi'),
      ],
    };

    final Map<String, List<(String, String)>> extrasTr = {
'adhan': [
        ('Ezanı işitince müezzinin söylediklerini tekrar et; Hayye ales-salah / felah kısmında "La havle ve la kuvvete illa billah" de.', 'Müttefekun Aleyh'),
        ('Allahümme Rabbe hazihid-da’vetit-tammeh ves-salatil-kaimeh, ati Muhammedenil-vesilete vel-fazileh.', 'Buhari'),
      ],
'mosque': [
        ('Camiye Girerken: Allahümmeftah li ebvabe rahmetik (Allah’ım, bana rahmet kapılarını aç).', 'Müslim'),
        ('Camiden Çıkarken: Allahümme inni es’elüke min fadlik (Allah’ım, Senin lütfundan dilerim).', 'Müslim'),
      ],
'wudu': [
        ('Abdestten Önce: Bismillah.', 'Ebu Davud'),
        ('Abdestten Sonra: Eşhedü en la ilahe illallahu vahdehu la şerike leh ve eşhedü enne Muhammeden abdühu ve resulüh.', 'Müslim'),
      ],
'food': [
        ('Yemekten Önce: Bismillah (Unutulursa: Bismillahi evvelehu ve ahireh).', 'Ebu Davud'),
        ('Yemekten Sonra: Elhamdülillahillezi et’ameni haza ve rezekanihi min gayri havlin minni ve la kuvveh.', 'Tirmizi'),
      ],
'khala': [
        ('Tuvalete Girerken: Allahümme inni euzü bike minel-hubsi vel-habais.', 'Müttefekun Aleyh'),
        ('Tuvaletten Çıkarken: Gufraneke (Allah’ım bağışlamanı dilerim).', 'Ebu Davud & Tirmizi'),
      ],
    };

    final activeMap = s.isTurkish
        ? extrasTr
        : (s.isEnglish ? extrasEn : extrasAr);
    final list = activeMap[catKey] ?? activeMap['wudu']!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(label)),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (ctx, i) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      list[i].$1,
                      textDirection:
                          (s.isEnglish || s.isTurkish) ? TextDirection.ltr : TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: (s.isEnglish || s.isTurkish) ? null : s.azkarFontFamily,
                        fontSize: 18 * s.fontScale,
                        height: 1.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(list[i].$2,
                        style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddCustomZikrDialog() {
    final s = widget.appState;
    final titleCtrl = TextEditingController();
    final textCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(s.tr('إضافة ذكر مخصص', 'Add Custom Zikr', 'Özel Zikir Ekle')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('العنوان', 'Title', 'Başlık'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: s.tr('نص الذكر', 'Zikr Text', 'Zikir Metni'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.tr('عدد التكرار', 'Repeat Count', 'Tekrar Sayısı'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.tr('إلغاء', 'Cancel', 'İptal')),
          ),
          FilledButton(
            onPressed: () {
              final txt = textCtrl.text.trim();
              if (txt.isEmpty) return;
              s.customAzkar.add({
'title': titleCtrl.text.trim().isEmpty
                    ? s.tr('ذكر مخصص', 'Custom Zikr', 'Özel Zikir')
                    : titleCtrl.text.trim(),
'before': '',
'text': txt,
'note': '',
'target': (int.tryParse(targetCtrl.text.trim()) ?? 1).clamp(1, 999),
              });
              s.saveAllState(resyncTimers: false);
              Navigator.pop(ctx);
            },
            child: Text(s.tr('إضافة', 'Add', 'Ekle')),
          ),
        ],
      ),
    );
  }

  Widget _quickCard(
    Color cardColor,
    Color borderColor,
    Widget iconWidget,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          children: [
            iconWidget,
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  /// تنفيذ تسبيحة واحدة (من اللمس) مع مزامنة الويدجت.
  void _tasbihTap(_AzkariAppState s, bool isOpenEnded, int target) {
    s.tasbihCount += 1;
    s.tasbihLifetime += 1;
    s.playTapFeedback(
      stronger: !isOpenEnded && target > 0 && s.tasbihCount % target == 0,
    );
    s.saveLightState();
    s.syncTasbihWidget();
    setState(() {});
  }

  /// إعدادات صفحة السبحة: الشكل فقط (أزرار الصوت أُزيلت من التطبيق).
  Future<void> _openTasbihSettings(SharedPreferences prefs) async {
    final lang = widget.appState.appLang;
    final dark = widget.appState.isDarkMode;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark ? const Color(0xFF0B1626) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) {
          final skin = prefs.getInt('sabhaSkin') ?? 0;
          const skinMeta = <List<String>>[
            ['الزر الزجاجي', 'Glass button', 'Cam buton'],
            ['شريط الخرز', 'Bead strip', 'Boncuk şerit'],
            ['الحلقة الدائرية', 'Bead ring', 'Halka'],
            ['خاتم التسبيح', 'Digital ring', 'Dijital yüzük'],
            ['نبضة النور', 'Light pulse', 'Işık nabzı'],
          ];
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.appState.tr('إعدادات السبحة', 'Tasbih settings', 'Tesbih ayarları'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.appState.tr('شكل السبحة', 'Tasbih shape', 'Tesbih şekli'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(5, (i) {
                    final label = lang == 'en'
                        ? skinMeta[i][1]
                        : (lang == 'tr' ? skinMeta[i][2] : skinMeta[i][0]);
                    return RadioListTile<int>(
                      value: i,
                      groupValue: skin,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFF38BDF8),
                      title: Text(label, style: const TextStyle(fontSize: 13.5)),
                      onChanged: (v) {
                        prefs.setInt('sabhaSkin', v ?? 0);
                        setSheet(() {});
                        setState(() {});
                      },
                    );
                  }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// يضبط عدد التسبيح المطلوب للدورة ويحفظه.
  void _setTasbihTarget(_AzkariAppState s, int target) {
    s.tasbihTarget = target;
    s.saveAllState(resyncTimers: false);
    setState(() {});
  }

  /// يطلب من المستخدم كتابة عدد مخصص للدورة.
  Future<void> _pickCustomTasbihTarget(_AzkariAppState s) async {
    final ctrl = TextEditingController(
        text: s.tasbihTarget > 0 ? '${s.tasbihTarget}' : '');
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(s.tr('عدد مخصص للدورة', 'Custom Cycle Count', 'Özel Tur Sayısı')),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: s.tr('مثال: 313', 'e.g. 313', 'Örn: 313'),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.tr('إلغاء', 'Cancel', 'İptal')),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim());
              Navigator.pop(ctx, (v != null && v > 0) ? v : null);
            },
            child: Text(s.tr('حفظ', 'Save', 'Kaydet')),
          ),
        ],
      ),
    );
    if (value != null && value > 0) _setTasbihTarget(s, value);
  }

  Widget _buildTasbihTab(BuildContext context, Color cardColor,
      Color borderColor, Color primary, Color textSecondary) {
    final s = widget.appState;
    final int target = s.tasbihTarget;
    final bool isOpenEnded = target <= 0;
    const presetTargets = [33, 99, 100, 1000];
    final bool isPresetTarget = presetTargets.contains(target);
    final int cycleVal = isOpenEnded ? s.tasbihCount : s.tasbihCount % target;
    final allPhrases = [
      ...kRandomShortAzkar,
      ...s.customTasbihPhrases.where((c) => !kRandomShortAzkar.contains(c)),
    ];
    final currentVal = allPhrases.contains(s.tasbihPhrase) ? s.tasbihPhrase : allPhrases.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _assetIcon('assets/images/icon_tasbih.png', Icons.scatter_plot_rounded, size: 28),
                  const SizedBox(width: 8),
                  Text(s.tr('السبحة الإلكترونية', 'Tasbih', 'Tesbih'),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      s.tasbihCount = 0;
                      s.saveAllState(resyncTimers: false);
                      s.syncTasbihWidget();
                      setState(() {});
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(s.tr('تصفير', 'Reset', 'Sıfırla')),
                  ),
                  // زر إعدادات الصفحة — أعلى يسار الصفحة في العربية (نهاية الصف).
                  IconButton(
                    tooltip: s.tr('إعدادات السبحة', 'Tasbih settings', 'Tesbih ayarları'),
                    onPressed: () => _openTasbihSettings(s.widget.prefs),
                    icon: const Icon(Icons.tune_rounded, size: 21),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: currentVal,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: borderColor),
                    ),
                  ),
                  items: allPhrases
                      .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            s.appLang != 'ar'
                                ? translateShortZikr(p, s.appLang)
                                : (s.minimalTashkeel ? lightTashkeel(p) : p),
                            overflow: TextOverflow.ellipsis,
                          )))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) s.switchTasbihPhrase(v);
                  },
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: () {
                  final ctrl = TextEditingController();
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      title: Text(s.tr('إضافة ذكر للسبحة', 'Add Tasbih Zikr', 'Tesbihe Zikir Ekle')),
                      content: TextField(
                        controller: ctrl,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: s.tr('اكتب الذكر هنا...', 'Enter Zikr...', 'Zikri yazın...'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(s.tr('إلغاء', 'Cancel', 'İptal')),
                        ),
                        FilledButton(
                          onPressed: () {
                            final txt = ctrl.text.trim();
                            if (txt.isNotEmpty) {
                              if (!s.customTasbihPhrases.contains(txt)) {
                                s.customTasbihPhrases.add(txt);
                              }
                              s.switchTasbihPhrase(txt);
                              s.saveAllState(resyncTimers: false);
                            }
                            Navigator.pop(ctx);
                          },
                          child: Text(s.tr('إضافة', 'Add', 'Ekle')),
                        ),
                      ],
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded),
                label: Text(s.tr('إضافة', 'Add', 'Ekle')),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              s.tr('عدد التسبيح في الدورة', 'Cycle Count', 'Tur Sayısı'),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in presetTargets)
                ChoiceChip(
                  label: Text('$t'),
                  selected: target == t,
                  onSelected: (_) => _setTasbihTarget(s, t),
                ),
              ChoiceChip(
                label: Text(s.tr('مفتوح ∞', 'Open ∞', 'Sınırsız ∞')),
                selected: isOpenEnded,
                onSelected: (_) => _setTasbihTarget(s, 0),
              ),
              ActionChip(
                avatar: const Icon(Icons.edit_rounded, size: 16),
                label: Text(
                  (!isOpenEnded && !isPresetTarget) ? '$target'
                      : s.tr('مخصص', 'Custom', 'Özel'),
                ),
                onPressed: () => _pickCustomTasbihTarget(s),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Text(
                  s.appLang != 'ar'
                      ? translateShortZikr(s.tasbihPhrase, s.appLang)
                      : (s.minimalTashkeel ? lightTashkeel(s.tasbihPhrase) : s.tasbihPhrase),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: s.appLang != 'ar' ? null : s.azkarFontFamily,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.tr(
                    isOpenEnded
                        ? 'مفتوح بلا حد  •  الإجمالي: ${s.tasbihLifetime}'
                        : 'الدورة: $cycleVal / $target  •  الإجمالي: ${s.tasbihLifetime}',
                    isOpenEnded
                        ? 'Open count  •  Total: ${s.tasbihLifetime}'
                        : 'Cycle: $cycleVal / $target  •  Total: ${s.tasbihLifetime}',
                    isOpenEnded
                        ? 'Sınırsız  •  Toplam: ${s.tasbihLifetime}'
                        : 'Tur: $cycleVal / $target  •  Toplam: ${s.tasbihLifetime}',
                  ),
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          KeyedSubtree(
            key: _tasbihBtnKey,
            child: Builder(builder: (_) {
              final onTap = () => _tasbihTap(s, isOpenEnded, target);
              switch (s.sabhaSkinIndex) {
                case 1:
                  return BeadStripTasbih(
                    count: s.tasbihCount,
                    target: target,
                    onCount: onTap,
                  );
                case 2:
                  return RingTasbih(
                    count: s.tasbihCount,
                    target: target,
                    onCount: onTap,
                  );
                case 3:
                  return DigitalRingTasbih(
                    count: s.tasbihCount,
                    target: target,
                    onCount: onTap,
                    onReset: () {
                      s.tasbihCount = 0;
                      s.saveAllState(resyncTimers: false);
                      s.syncTasbihWidget();
                      setState(() {});
                    },
                  );
                case 4:
                  return LightPulseTasbih(
                    count: s.tasbihCount,
                    target: target,
                    onCount: onTap,
                  );
                default:
                  return GlassCounterTasbih(
                    size: 190,
                    count: s.tasbihCount,
                    target: target,
                    gradientColors: s.sabhaColors,
                    onCount: onTap,
                  );
              }
            }),
          ),
        ],
      ),
    );
  }


  Widget _buildSettingsTab(BuildContext context, Color cardColor,
      Color borderColor, Color primary, Color textSecondary) {
    final s = widget.appState;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Text(s.tr('الإعدادات', 'Settings', 'Ayarlar'),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0A192F), Color(0xFF0D47A1), Color(0xFF0288D1)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                      ),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.workspace_premium_rounded, size: 14, color: Colors.black),
                        const SizedBox(width: 4),
                        Text(
                          AzkariProManager.isPro(s.widget.prefs)
                              ? s.tr('أذكاري PRO مُفعّل', 'AZKARI PRO ACTIVE')
                              : 'AZKARI PRO',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    s.tr('خالٍ من الإعلانات', 'Ad-Free'),
                    style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AzkariProManager.isPro(s.widget.prefs)
                    ? s.tr('شكراً لمساهمتك! جميع مزايا الحفظ الذكي متاحة لك.', 'Thank you! All smart Hifz features are active.')
                    : s.tr('تلاوة، ردد واحفظ، وتوقيت الكلمات بالمللي ثانية.', 'Tilawa, Repeat & Memorize & QUL Word Timings.'),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, height: 1.45),
              ),
              if (AzkariProManager.hasContributorBadge(s.widget.prefs)) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    s.tr('من مساهمي تطوير أذكاري • بارك الله فيك',
'Azkari Development Contributor • Thank you'),
                    style: const TextStyle(color: Color(0xFFFDE047), fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              if (AzkariProManager.isExpiringSoon(s.widget.prefs)) ...[
                const SizedBox(height: 8),
                Text(
                  s.tr('تنبيه هادئ: ينتهي اشتراك PRO خلال أقل من 3 أيام — يمكنك التجديد براحتك في أي وقت.',
'Friendly reminder: PRO expires within 3 days.'),
                  style: const TextStyle(color: Color(0xFFFDE047), fontSize: 11.5),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF59E0B),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Sha7nawyPaymentScreen(
                              prefs: s.widget.prefs,
                              appLang: s.appLang,
                              isDarkMode: s.isDarkMode,
                              initialProMode: true,
                            ),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                      child: Text(
                        AzkariProManager.isPro(s.widget.prefs)
                            ? s.tr('إدارة PRO', 'Manage PRO')
                            : s.tr('تفعيل PRO', 'Unlock PRO'),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.35)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => Sha7nawyPaymentScreen(
                              prefs: s.widget.prefs,
                              appLang: s.appLang,
                              isDarkMode: s.isDarkMode,
                              initialProMode: false,
                            ),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                      child: Text(
                        s.tr('المساهمة في التطوير', 'Support Dev'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: Text(s.tr('صوت النقرات والتسبيح اللطيف', 'Tap & Tasbih Sounds', 'Dokunma ve Tesbih Sesleri')),
                value: s.buttonSoundEnabled,
                onChanged: (v) {
                  s.buttonSoundEnabled = v;
                  s.saveAllState(resyncTimers: false);
                },
              ),
              SwitchListTile(
                title: Text(s.tr('الاهتزاز', 'Haptic Feedback', 'Titreşim')),
                value: s.hapticEnabled,
                onChanged: (v) {
                  s.hapticEnabled = v;
                  s.saveAllState(resyncTimers: false);
                },
              ),
              SwitchListTile(
                title: Text(s.tr('آية اليوم عند فتح التطبيق', 'Daily Ayah on Startup', 'Açılışta Günün Ayeti')),
                value: s.dailyAyahEnabled,
                onChanged: (v) {
                  s.dailyAyahEnabled = v;
                  s.saveAllState(resyncTimers: false);
                },
              ),
              SwitchListTile(
                key: _settingsFloatingKey,
                title: Text(s.tr('الذكر العائم فوق التطبيقات', 'Floating Zikr Overlay', 'Uygulamalar Üzerinde Zikir')),
                subtitle: Text(
                  s.tr(
                    'يبدأ من هنا فقط، ويستمر بعد الخروج من التطبيق. الضغط على البطاقة يخفيها ويبقى الخدمة تعمل.',
                    'Started here only, keeps working after you leave the app. Tapping the card hides it, the service stays on.',
                    'Yalnızca buradan başlar, uygulamadan çıkınca sürer. Karta dokunmak onu gizler, servis açık kalır.',
                  ),
                  style: const TextStyle(fontSize: 11),
                ),
                value: s.floatingEnabled,
                onChanged: (v) async {
                  s.floatingEnabled = v;
                  s.saveAllState(resyncTimers: false);
                  if (v) {
                    await s.showFloatingZikrNow();
                  } else {
                    await ZikrOverlayService.instance.stop();
                    await s._refreshOverlayDiag();
                  }
                  if (mounted) setState(() {});
                },
              ),
              if (s.floatingEnabled) ...[
                ListTile(
                  title: Text(s.tr('مدة ظهور الذكر العائم', 'Floating Reminder Interval', 'Zikir Gösterim Aralığı')),
                  subtitle: Wrap(
                    spacing: 8,
                    children: [5, 10, 15, 30, 60].map((mins) {
                      return ChoiceChip(
                        label: Text(
                          mins == 60
                              ? s.tr('ساعة', '1h', '1 sa')
                              : s.tr('$mins د', '${mins}m', '${mins} dk'),
                        ),
                        selected: s.floatingIntervalMinutes == mins,
                        onSelected: (_) {
                          s.floatingIntervalMinutes = mins;
                          s.saveAllState(resyncTimers: false);
                          ZikrOverlayService.instance.configure(
                            intervalMinutes: clampOverlayIntervalMinutes(mins),
                            texts: s._floatingOverlayTexts(),
                          );
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _buildOverlayStatusCard(s),
                ),
              ],
              ListTile(
                leading: const Icon(Icons.bug_report_outlined, size: 20),
                title: Text(
                  s.tr('تقرير آخر عطل', 'Last crash report',
                      'Son çökme raporu'),
                  style: const TextStyle(fontSize: 13),
                ),
                subtitle: Text(
                  s._crashSummary ??
                      (s._crashLoaded
                          ? s.tr('لا يوجد عطل مسجَّل', 'No crash recorded',
                              'Kayıtlı çökme yok')
                          : s.tr('جارٍ القراءة…', 'Loading…', 'Yükleniyor…')),
                  style: const TextStyle(fontSize: 10),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Wrap(
                  spacing: 0,
                  children: [
                    IconButton(
                      tooltip: s.tr('نسخ التقرير كاملًا', 'Copy full report',
                          'Tam raporu kopyala'),
                      icon: const Icon(Icons.copy_all_rounded, size: 18),
                      onPressed: () => s.copyCrashReport(),
                    ),
                    IconButton(
                      tooltip: s.tr('مسح التقرير', 'Clear report',
                          'Raporu temizle'),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      onPressed: () => s.clearCrashReport(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (s.appLang == 'ar') ...[
                SwitchListTile(
                  title: Text(s.tr('تشكيل مبسط ومريح في الأذكار', 'Light Tashkeel in Azkar')),
                  value: s.minimalTashkeel,
                  onChanged: (v) {
                    s.minimalTashkeel = v;
                    s.saveAllState(resyncTimers: false);
                  },
                ),
                ListTile(
                  title: Text(s.tr('نوع خط الأذكار', 'Azkar Font Family')),
                  subtitle: Wrap(
                    spacing: 8,
                    children: kQuranFonts.map((f) {
                      return ChoiceChip(
                        label: Text(fontLabelForLang(f.$1, s.appLang)),
                        selected: s.azkarFontFamily == f.$1,
                        onSelected: (_) {
                          s.azkarFontFamily = f.$1;
                          s.saveAllState(resyncTimers: false);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
              ListTile(
                title: Text(s.tr('حجم خط الأذكار', 'Azkar Font Size', 'Zikir Yazı Boyutu')),
                subtitle: Slider(
                  value: s.fontScale,
                  min: 0.85,
                  max: 1.50,
                  divisions: 6,
                  label: '${(s.fontScale * 100).round()}%',
                  onChanged: (v) {
                    s.fontScale = v;
                    s.saveAllState(resyncTimers: false);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.cloud_sync_rounded, color: primary),
                title: Text(s.tr('المزامنة السحابية والنسخ الاحتياطي (مجاني)', 'Free Cloud Sync & Backup', 'Ücretsiz Bulut Senkronizasyonu')),
                subtitle: Text(
                  s.widget.prefs.getString('last_cloud_sync_at') != null
                      ? s.tr('مرتبط بحسابك • اضغط للمزامنة أو النسخ', 'Account linked • Tap to sync or backup', 'Hesaba bağlı • Senkronize et')
                      : s.tr('احفظ إنجازاتك وسلسلتك وأذكارك المخصصة', 'Save your streaks, achievements & custom Azkar', 'Başarıları ve özel zikirleri yedekle'),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (cCtx) => SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              s.tr('المزامنة والنسخ الاحتياطي المجاني', 'Free Cloud Sync & Backup', 'Ücretsiz Yedekleme'),
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _SyncStatusTile(tr: s.tr),
                            ListTile(
                              leading: const Icon(Icons.copy_all_rounded, color: Colors.amber),
                              title: Text(s.tr('نسخ ملف النسخة الاحتياطية (JSON)', 'Copy Backup JSON', 'Yedek JSON Kopyala')),
                              onTap: () async {
                                final jsonStr = await CloudSyncService.instance.exportSnapshotJson(s.widget.prefs);
                                await Clipboard.setData(ClipboardData(text: jsonStr));
                                if (cCtx.mounted) Navigator.pop(cCtx);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(s.tr('تم نسخ النسخة الاحتياطية بنجاح', 'Backup JSON copied'))),
                                  );
                                }
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.paste_rounded, color: Colors.green),
                              title: Text(s.tr('استعادة من نص JSON', 'Restore from JSON', 'JSON ile Geri Yükle')),
                              onTap: () {
                                Navigator.pop(cCtx);
                                final pasteCtrl = TextEditingController();
                                showDialog(
                                  context: context,
                                  builder: (pCtx) => AlertDialog(
                                    title: Text(s.tr('استعادة النسخة الاحتياطية', 'Restore Backup')),
                                    content: TextField(
                                      controller: pasteCtrl,
                                      maxLines: 5,
                                      decoration: InputDecoration(
                                        hintText: s.tr('الصق نص JSON هنا...', 'Paste JSON here...'),
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                    ),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(pCtx), child: Text(s.tr('إلغاء', 'Cancel'))),
                                      FilledButton(
                                        onPressed: () async {
                                          final result = await CloudSyncService.instance.importSnapshotJson(s.widget.prefs, pasteCtrl.text);
                                          if (pCtx.mounted) Navigator.pop(pCtx);
                                          if (mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text(
                                                result.ok
                                                    ? s.tr('تمت الاستعادة بنجاح', 'Restored!')
                                                    : (result.message.isEmpty
                                                        ? s.tr('صيغة JSON غير صالحة', 'Invalid JSON')
                                                        : result.message),
                                              )),
                                            );
                                          }
                                        },
                                        child: Text(s.tr('استعادة', 'Restore')),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.route_rounded, color: primary),
                title: Text(s.tr('إعادة الجولة التعليمية', 'Replay App Tour', 'Uygulama Turunu Tekrarla')),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () {
                  s.widget.prefs.setBool('seenHomeTour', false);
                  s.widget.prefs.setBool('seenQuranHomeTour', false);
                  s.widget.prefs.setBool('seenSurahTour', false);
                  s.widget.prefs.setBool('seenAzkarTour', false);
                  s.widget.prefs.setBool('seenTasbihTour', false);
                  s.widget.prefs.setBool('seenSettingsTour', false);
                  setState(() => _currentIndex = 0);
                  if (_pageController.hasClients) {
                    _pageController.jumpToPage(0);
                  }
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _startHomeSpotlightTour();
                  });
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.info_outline_rounded, color: primary),
                title: Text(s.tr('إصدار التطبيق', 'App Version', 'Uygulama Sürümü')),
                trailing: const Text('1.0.0',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              ),
              const Divider(height: 1),
              ListTile(
                key: _settingsFeedbackKey,
                leading: Icon(Icons.lightbulb_outline_rounded, color: primary),
                title: Text(s.tr('نصيحة لتطوير التطبيق', 'Suggest App Improvements', 'Uygulama Geliştirme Önerisi')),
                subtitle: Text(s.tr('شاركنا أفكارك وملاحظاتك', 'Share your ideas & feedback', 'Fikir ve önerilerinizi paylaşın')),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                onTap: () {
                  final ctrl = TextEditingController();
                  showDialog(
                    context: context,
                    builder: (fCtx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      title: Text(s.tr('نصيحة لتطوير التطبيق', 'Suggest Improvements', 'Geliştirme Önerisi')),
                      content: TextField(
                        controller: ctrl,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: s.tr('اكتب اقتراحك أو الملاحظة هنا...', 'Write your suggestion or feedback here...', 'Önerinizi veya geri bildiriminizi yazın...'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(fCtx),
                          child: Text(s.tr('إلغاء', 'Cancel', 'İptal')),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            final body = Uri.encodeComponent(ctrl.text.trim());
                            Navigator.pop(fCtx);
                            launchUrl(
                              Uri.parse('mailto:support@azkari.app?subject=Azkari%20Suggestion&body=$body'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          child: Text(s.tr('بالبريد', 'Email', 'E-posta')),
                        ),
                        FilledButton(
                          onPressed: () {
                            final body = Uri.encodeComponent(ctrl.text.trim());
                            Navigator.pop(fCtx);
                            launchUrl(
                              Uri.parse('https://github.com/ahmfalcon00868-maker/azkari-app/issues/new?title=User%20Suggestion&body=$body'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          child: Text(s.tr('إرسال للمطور', 'Send Feedback', 'Geliştiriciye Gönder')),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.privacy_tip_outlined, color: primary),
                title: Text(s.tr('سياسة الخصوصية وحذف البيانات', 'Privacy Policy', 'Gizlilik Politikası')),
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => launchUrl(
                  Uri.parse(
'https://docs.google.com/document/d/1CRS1CVXWhUAgwBNWYXHooPk2JyUAiS6CSepioB6oZgA/edit?usp=drivesdk'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> showDoubleRewardShareDialog(
    BuildContext context, _AzkariAppState s) async {
  int countdown = 5;
  Timer? timer;
  bool disposed = false;

  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDState) {
        timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
          if (disposed) {
            t.cancel();
            return;
          }
          if (countdown > 0) {
            setDState(() => countdown -= 1);
          } else {
            t.cancel();
          }
        });

        final canTap = countdown == 0;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: AppColors.skyBlue.withOpacity(0.45), width: 1.4),
          ),
          title: Text(
            s.tr(
'هل تريد مضاعفة أجرك؟ ',
'Want to double your reward? ',
'Sevabını katlamak ister misin? ',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.tr(
'شارك التطبيق لغيرك، وكل حسنة يكسبها غيرك لك مثلها ',
'Share the app with others, and every good deed they earn brings you the same reward ',
'Uygulamayı başkalarıyla paylaş, onların kazandığı her sevap sana da yazılsın ',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, height: 1.6),
              ),
              if (!canTap) ...[
                const SizedBox(height: 14),
                Text(
'$countdown',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.skyBlue,
                  ),
                ),
              ],
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: canTap ? Colors.grey.shade700 : Colors.grey.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: !canTap
                  ? null
                  : () {
                      disposed = true;
                      timer?.cancel();
                      Navigator.pop(ctx);
                      if (!context.mounted) return;
                      showDialog(
                        context: context,
                        builder: (c2) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24)),
                          title: Text(
                            s.tr(
'لقد ضيعت أجراً عظيماً ',
'You missed a great reward ',
'Büyük bir sevabı kaçırdın ',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          actionsAlignment: MainAxisAlignment.spaceEvenly,
                          actions: [
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.grey.shade700,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => Navigator.pop(c2),
                              child: Text(s.tr('أعلم بذلك', 'I know', 'Biliyorum')),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF0288D1),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                Navigator.pop(c2);
                                Share.share(
                                  s.tr(
'تطبيق أذكاري: رفيقك اليومي للقرآن والأذكار والسبحة بدون إعلانات\n$kAppDownloadLink',
'Azkari App: Your ad-free daily Quran, Azkar & Tasbih companion\n$kAppDownloadLink',
'Zikirlerim: Reklamsız günlük Kur’an, Zikir ve Tesbih rehberin\n$kAppDownloadLink',
                                  ),
                                );
                              },
                              child: Text(s.tr('مضاعفة الأجر', 'Double Reward', 'Sevabı Katla')),
                            ),
                          ],
                        ),
                      );
                    },
              child: Text(
                canTap
                    ? s.tr('إلغاء', 'Cancel', 'İptal')
                    : '${s.tr('إلغاء', 'Cancel', 'İptal')} ($countdown)',
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: canTap ? const Color(0xFF0288D1) : Colors.grey.shade800,
                foregroundColor: Colors.white,
              ),
              onPressed: !canTap
                  ? null
                  : () {
                      disposed = true;
                      timer?.cancel();
                      Navigator.pop(ctx);
                      Share.share(
                        s.tr(
'تطبيق أذكاري: رفيقك اليومي للقرآن والأذكار والسبحة بدون إعلانات\n$kAppDownloadLink',
'Azkari App: Your ad-free daily Quran, Azkar & Tasbih companion\n$kAppDownloadLink',
'Zikirlerim: Reklamsız günlük Kur’an, Zikir ve Tesbih rehberin\n$kAppDownloadLink',
                        ),
                      );
                    },
              child: Text(
                canTap
                    ? s.tr('مضاعفة الأجر', 'Double Reward', 'Sevabı Katla')
                    : '${s.tr('مضاعفة الأجر', 'Double Reward', 'Sevabı Katla')} ($countdown)',
              ),
            ),
          ],
        );
      },
    ),
  );
  disposed = true;
  timer?.cancel();
}

class AchievementsScreen extends StatelessWidget {
  final _AzkariAppState appState;
  const AchievementsScreen({super.key, required this.appState});

  String _companionDurationText(_AzkariAppState s) {
    final start = DateTime.tryParse(s.firstInstallDate) ?? DateTime.now();
    final now = DateTime.now();
    int totalDays = now.difference(start).inDays;
    if (totalDays < 1) totalDays = 1;
    final years = totalDays ~/ 365;
    final months = (totalDays % 365) ~/ 30;
    final days = (totalDays % 365) % 30;

    final parts = <String>[];
    if (years > 0) parts.add(s.tr('$years سنة', '$years yr', '$years yıl'));
    if (months > 0) parts.add(s.tr('$months شهر', '$months mo', '$months ay'));
    if (days > 0 || parts.isEmpty) {
      parts.add(s.tr('$days يوم', '$days day(s)', '$days gün'));
    }
    return parts.join(' • ');
  }

  (String, Color, int, int) _tierInfo(_AzkariAppState s) {
    final score = s.totalAzkarCompleted + s.tasbihLifetime;
    if (score >= 100000) {
      return (s.tr('المستوى الألماسي', 'Diamond Tier', 'Elmas Seviye'), const Color(0xFF38BDF8), 100000, 6);
    }
    if (score >= 35000) {
      return (s.tr('المستوى البلاتيني', 'Platinum Tier', 'Platin Seviye'), const Color(0xFFCBD5E1), 100000, 5);
    }
    if (score >= 10000) {
      return (s.tr('المستوى الذهبي', 'Gold Tier', 'Altın Seviye'), const Color(0xFFFBBF24), 35000, 4);
    }
    if (score >= 2500) {
      return (s.tr('المستوى الفضي', 'Silver Tier', 'Gümüş Seviye'), const Color(0xFF94A3B8), 10000, 3);
    }
    if (score >= 500) {
      return (s.tr('المستوى البرونزي', 'Bronze Tier', 'Bronz Seviye'), const Color(0xFFD97706), 2500, 2);
    }
    return (s.tr('المستوى الخشبي', 'Wooden Tier', 'Ahşap Seviye'), const Color(0xFFA16207), 500, 1);
  }

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final isDark = s.isDarkMode;
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final (tierName, tierColor, nextGoal, tierLevel) = _tierInfo(s);
    final score = s.totalAzkarCompleted + s.tasbihLifetime;
    final tierProgress = (score / nextGoal).clamp(0.0, 1.0);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tr('الإنجازات والمواظبة', 'Achievements & Streak', 'Başarılar ve Seri')),
        actions: [
          IconButton(
            tooltip: s.tr('مضاعفة الأجر', 'Double Reward', 'Sevabı Katla'),
            onPressed: () => showDoubleRewardShareDialog(context, s),
            icon: const Icon(Icons.share_rounded, color: AppColors.skyBlue),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account & Companion Duration Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  tierColor.withOpacity(0.22),
                  AppColors.primaryBlue.withOpacity(0.18),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: tierColor.withOpacity(0.55)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: tierColor.withOpacity(0.25),
                      child: Icon(Icons.workspace_premium_rounded, color: tierColor, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tierName,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: tierColor,
                            ),
                          ),
                          Text(
                            s.fbUserName.isNotEmpty
                                ? s.tr('مرتبط بحساب: ${s.fbUserName}', 'Linked: ${s.fbUserName}', 'Bağlı: ${s.fbUserName}')
                                : s.tr('اربط حسابك لحفظ إنجازاتك سحابياً', 'Link account to sync progress', 'İlerlemeni kaydetmek için bağla'),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: tierProgress,
                    minHeight: 8,
                    color: tierColor,
                    backgroundColor: Colors.grey.withOpacity(0.2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
'$score / $nextGoal',
                  style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, color: AppColors.skyBlue, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
'${s.tr('منذ متى تعرف أذكاري:', 'With Azkari for:', 'Zikirlerim ile geçen süre:')} ${_companionDurationText(s)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Streak & Freeze Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
'assets/images/flame_$tierLevel.gif',
                      width: 52,
                      height: 52,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.amber,
                        size: 36,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.tr('المواظبة الحالية: ${s.currentStreak} يوم',
'Current Streak: ${s.currentStreak} days',
'Mevcut Seri: ${s.currentStreak} gün'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          Text(
                            s.tr('أفضل مواظبة: ${s.bestStreak} يوم • إجمالي الأذكار: ${s.totalAzkarCompleted}',
'Best: ${s.bestStreak} days • Total Azkar: ${s.totalAzkarCompleted}',
'En iyi: ${s.bestStreak} gün • Toplam: ${s.totalAzkarCompleted}'),
                            style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.ac_unit_rounded, color: AppColors.skyBlue, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.tr(
'يوم تجميد مجاني أسبوعياً يحفظ مواظبتك عند الانشغال',
'1 weekly Streak Freeze protects your streak on busy days',
'Haftalık 1 Seri Dondurma hakkı yoğun günlerde serini korur',
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 30-Day Activity Heatmap
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.tr('سجل النشاط (آخر 30 يوماً)', 'Activity Heatmap (Last 30 Days)', 'Aktivite Haritası (Son 30 Gün)'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 30,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 10,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemBuilder: (_, idx) {
                    final day = now.subtract(Duration(days: 29 - idx)).toIso8601String().split('T').first;
                    final active = s.activeDaysHistory.contains(day);
                    return Container(
                      decoration: BoxDecoration(
                        color: active ? AppColors.skyBlue : Colors.grey.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Weekly & Daily Tasks
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Text(
                    s.tr('تحديات اليوم والأسبوع', 'Daily & Weekly Challenges', 'Günlük ve Haftalık Görevler'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                  ),
                ),
                CheckboxListTile(
                  title: Text(s.tr('أذكار الصباح', 'Morning Azkar', 'Sabah Zikirleri')),
                  value: s.taskMorningDone,
                  onChanged: null,
                ),
                CheckboxListTile(
                  title: Text(s.tr('أذكار المساء', 'Evening Azkar', 'Akşam Zikirleri')),
                  value: s.taskEveningDone,
                  onChanged: null,
                ),
                CheckboxListTile(
                  title: Text(s.tr('أذكار النوم', 'Sleep Azkar', 'Uyku Zikirleri')),
                  value: s.taskSleepDone,
                  onChanged: null,
                ),
                CheckboxListTile(
                  title: Text(s.tr('تحدي 300 تسبيحة', '300 Tasbih Challenge', '300 Tesbih Görevi')),
                  value: s.tasbihLifetime >= 300,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final _AzkariAppState appState;
  const OnboardingScreen({super.key, required this.appState});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0; // 0 = welcome, 1 = language, 2 = reminder mode

  void _showFrequencyDialog(String mode) {
    final s = widget.appState;
    final options = <(String, String, int)>[
      (s.tr('أقصى حد', 'Maximum', 'Maksimum'), s.tr('كل 5 دقائق', 'Every 5 min', 'Her 5 dk'), 5),
      (s.tr('مكثف', 'Frequent', 'Sık'), s.tr('كل 10 دقائق', 'Every 10 min', 'Her 10 dk'), 10),
      (s.tr('سريع', 'Quick', 'Hızlı'), s.tr('كل 15 دقيقة', 'Every 15 min', 'Her 15 dk'), 15),
      (s.tr('متوازن', 'Balanced', 'Dengeli'), s.tr('كل 30 دقيقة', 'Every 30 min', 'Her 30 dk'), 30),
      (s.tr('عادي', 'Standard', 'Standart'), s.tr('كل ساعة', 'Every 1 hour', 'Her 1 saat'), 60),
    ];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          s.tr('معدل تكرار التذكير', 'Reminder Frequency'),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((opt) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.skyBlue.withOpacity(0.35)),
                ),
                title: Text(opt.$1,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(opt.$2),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  s.reminderMode = mode;
                  s.floatingEnabled = mode == 'overlay';
                  s.floatingIntervalMinutes = opt.$3;
                  s.saveAllState(resyncTimers: false);
                  if (mode == 'overlay') {
                    s.showFloatingZikrNow();
                  } else {
                    ZikrOverlayService.instance.stop();
                  }
                  Navigator.pop(ctx);
                  if (mounted) setState(() => _step = 3);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final isDark = s.isDarkMode;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final card = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _step == 0
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Image.asset(
'assets/images/app_icon.png',
                        width: 112,
                        height: 112,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.mosque_rounded,
                          size: 72,
                          color: AppColors.skyBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      s.tr('أهلاً بك في أذكاري', 'Welcome to Azkari'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.tr(
'رفيقك اليومي لأذكار الصباح والمساء والقرآن الكريم والسبحة الإلكترونية بدون إعلانات وبأعلى سلاسة.',
'Your daily companion for Azkar, Quran, and Tasbih.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.7,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (final tour in [
                          (Icons.auto_awesome_rounded, s.tr('أذكار وذكر عائم', 'Azkar & Overlay', 'Zikir & Yüzen')),
                          (Icons.menu_book_rounded, s.tr('القرآن وتتبع الكلمة', 'Quran Word Sync', 'Kur’an Takibi')),
                          (Icons.emoji_events_rounded, s.tr('إنجازات ومواظبة', 'Streaks & Tiers', 'Başarılar')),
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                              decoration: BoxDecoration(
                                color: card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.skyBlue.withOpacity(0.3)),
                              ),
                              child: Column(
                                children: [
                                  Icon(tour.$1, color: AppColors.skyBlue, size: 22),
                                  const SizedBox(height: 6),
                                  Text(
                                    tour.$2,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                      ),
                      onPressed: () => s.showLanguagePicker(context),
                      icon: const Icon(Icons.public_rounded,
                          color: AppColors.skyBlue),
                      label: Text(
                        s.appLang == 'tr'
                            ? 'Dil: Türkçe'
                            : (s.appLang == 'en'
                                ? 'Language: English'
                                : 'اللغة: العربية'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999)),
                        ),
                        onPressed: () {
                          setState(() => _step = 2);
                        },
                        child: Text(
                          s.tr('متابعة', 'Continue'),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                )
              : _step == 1
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.public_rounded,
                            size: 64, color: AppColors.skyBlue),
                        const SizedBox(height: 20),
                        const Text(
'اختر اللغة / Choose Language',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999)),
                            ),
                            onPressed: () {
                              s.isEnglish = false;
                              s.saveAllState(resyncTimers: false);
                              setState(() => _step = 4);
                            },
                            child: const Text('العربية',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999)),
                            ),
                            onPressed: () {
                              s.isEnglish = true;
                              s.saveAllState(resyncTimers: false);
                              setState(() => _step = 4);
                            },
                            child: const Text('English',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    )
                  : _step == 4
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.palette_outlined,
                                size: 60, color: AppColors.skyBlue),
                            const SizedBox(height: 18),
                            Text(
                              s.tr('اختر المظهر المريح لعينيك',
'Choose Your Theme', 'Temanızı Seçin'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      s.isDarkMode = true;
                                      s.saveAllState(resyncTimers: false);
                                      setState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0A0A0A),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: s.isDarkMode
                                              ? AppColors.skyBlue
                                              : Colors.grey.withOpacity(0.3),
                                          width: s.isDarkMode ? 2.2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          const Icon(Icons.dark_mode_rounded,
                                              size: 36, color: AppColors.skyBlue),
                                          const SizedBox(height: 10),
                                          Text(s.tr('الوضع الداكن', 'Dark Mode', 'Koyu'),
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      s.isDarkMode = false;
                                      s.saveAllState(resyncTimers: false);
                                      setState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: !s.isDarkMode
                                              ? AppColors.primaryBlue
                                              : Colors.grey.withOpacity(0.3),
                                          width: !s.isDarkMode ? 2.2 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          const Icon(Icons.light_mode_rounded,
                                              size: 36, color: Colors.amber),
                                          const SizedBox(height: 10),
                                          Text(s.tr('الوضع الفاتح', 'Light Mode', 'Açık'),
                                              style: const TextStyle(
                                                  color: Color(0xFF0F172A),
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999)),
                                ),
                                onPressed: () => setState(() => _step = 2),
                                child: Text(s.tr('التالي', 'Continue', 'Devam'),
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        )
                  : _step == 3
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.asset(
'assets/images/app_icon.png',
                                width: 88,
                                height: 88,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.account_circle_rounded,
                                  size: 72,
                                  color: AppColors.skyBlue,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              s.tr(
'ربط الحساب أم الدخول كزائر؟',
'Sign in or Continue as Guest?',
'Giriş Yap veya Misafir Devam Et?',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              s.tr(
'اربط حسابك لحفظ ملفك أو تابع كزائر فوراً وابدأ جولتك في التطبيق.',
'Link your account or jump right in as a guest.',
'Hesabınızı bağlayın veya misafir olarak hemen başlayın.',
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.5,
                                height: 1.6,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 28),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF1877F2),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999)),
                                ),
                                onPressed: () async {
                                  await s.loginWithFacebook(context);
                                  s.onboardingDone = true;
                                  s.saveAllState();
                                },
                                icon: const Icon(Icons.facebook_rounded),
                                label: Text(
                                  s.tr(
'تسجيل الدخول بفيسبوك',
'Sign in with Facebook',
'Facebook ile Giriş Yap',
                                  ),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999)),
                                ),
                                onPressed: () {
                                  s.onboardingDone = true;
                                  s.saveAllState();
                                },
                                icon: const Icon(Icons.person_outline_rounded),
                                label: Text(
                                  s.tr(
'المتابعة كزائر',
'Continue as Guest',
'Misafir Olarak Devam Et',
                                  ),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        )
                      : SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        s.tr('طريقة التذكير', 'Reminder Style'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      // Option 1: Notification Shade Preview
                      InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => _showFrequencyDialog('notification'),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: AppColors.skyBlue.withOpacity(0.5)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.notifications_active_rounded,
                                      color: AppColors.skyBlue),
                                  const SizedBox(width: 10),
                                  Text(
                                    s.tr('مركز الإشعارات', 'Notification Bar'),
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F172A),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: Colors.redAccent.withOpacity(0.8),
                                      width: 2),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.asset(
'assets/images/app_icon.png',
                                        width: 30,
                                        height: 30,
                                        errorBuilder: (_, __, ___) => const Icon(
                                            Icons.mosque_rounded,
                                            color: Colors.white,
                                            size: 24),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.tr('أذكاري • الآن',
'Azkari • Now'),
                                            style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 11),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            s.tr('سبحان الله وبحمده',
'SubhanAllah wa bihamdih'),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Option 2: Floating Overlay Preview
                      InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () async {
                          final granted = await ZikrOverlayService.instance
                              .isPermissionGranted();
                          if (!granted) {
                            await ZikrOverlayService.instance
                                .requestPermission();
                          }
                          if (mounted) {
                            _showFrequencyDialog('overlay');
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                                color: Colors.greenAccent.withOpacity(0.5)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.layers_rounded,
                                      color: Colors.greenAccent),
                                  const SizedBox(width: 10),
                                  Text(
                                    s.tr('فوق التطبيقات الأخرى',
'Floating Over Apps'),
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1E293B),
                                      Color(0xFF0F172A)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 7),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF0D47A1),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                                color: const Color(0xFF38BDF8),
                                                width: 1.5),
                                          ),
                                          child: Text(
                                            s.tr('اللهم ارحمني',
'O Allah, have mercy'),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.arrow_back_rounded,
                                          color: Colors.redAccent,
                                          size: 28,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: const [
                                        Icon(Icons.play_circle_fill_rounded,
                                            color: Colors.redAccent, size: 26),
                                        Icon(Icons.mail_rounded,
                                            color: Colors.blueAccent, size: 26),
                                        Icon(Icons.map_rounded,
                                            color: Colors.green, size: 26),
                                        Icon(Icons.camera_alt_rounded,
                                            color: Colors.white70, size: 26),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class AzkarReaderScreen extends StatefulWidget {
  final _AzkariAppState appState;
  final String category;
  final int initialIndex;
  final int? highlightZikrId;

  const AzkarReaderScreen({
    super.key,
    required this.appState,
    required this.category,
    this.initialIndex = 0,
    this.highlightZikrId,
  });

  @override
  State<AzkarReaderScreen> createState() => _AzkarReaderScreenState();
}

class _AzkarReaderScreenState extends State<AzkarReaderScreen> {
  bool _isEditMode = false;
  late DateTime _enteredAt;
  bool _celebrationShown = false;
  int? _flashingZikrId;
  bool _flashOn = false;
  Timer? _flashTimer;
  final ScrollController _azkarScrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _enteredAt = DateTime.now();
    if (widget.highlightZikrId != null) {
      _flashingZikrId = widget.highlightZikrId;
      _flashOn = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final items = widget.appState.azkarList
            .where((z) => z.category == widget.category)
            .toList();
        final idx = items.indexWhere((z) => z.id == widget.highlightZikrId);
        if (idx > 0 && _azkarScrollCtrl.hasClients) {
          _azkarScrollCtrl.animateTo(
            (idx * 220.0).clamp(0.0, _azkarScrollCtrl.position.maxScrollExtent),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
          );
        }
        int ticks = 0;
        _flashTimer = Timer.periodic(const Duration(milliseconds: 350), (t) {
          if (!mounted) {
            t.cancel();
            return;
          }
          ticks++;
          setState(() => _flashOn = !_flashOn);
          if (ticks >= 5) {
            t.cancel();
            setState(() {
              _flashingZikrId = null;
              _flashOn = false;
            });
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _azkarScrollCtrl.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final s = widget.appState;
    final mins = d.inMinutes;
    final secs = d.inSeconds % 60;
    if (mins == 0) {
      return s.tr('$secs ثانية', '$secs sec');
    }
    return s.tr('$mins دقيقة و $secs ثانية', '${mins}m ${secs}s');
  }

  void _showExitDurationSnackBar(String catLabel) {
    final spent = DateTime.now().difference(_enteredAt);
    if (spent.inSeconds < 2) return;
    final s = widget.appState;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 3),
        content: Text(
          s.tr(
'استغرقت ${_formatDuration(spent)} في $catLabel',
'Spent ${_formatDuration(spent)} in $catLabel',
          ),
        ),
      ),
    );
  }

  void _openAzkarPageSettings() {
    final s = widget.appState;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.tr('إعدادات صفحة الأذكار ', 'Azkar Page Settings '),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: kQuranFonts.map((f) {
                    return ChoiceChip(
                      label: Text(fontLabelForLang(f.$1, s.appLang)),
                      selected: s.azkarFontFamily == f.$1,
                      onSelected: (_) {
                        s.azkarFontFamily = f.$1;
                        s.saveAllState(resyncTimers: false);
                        setSheetState(() {});
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
                Slider(
                  value: s.fontScale,
                  min: 0.85,
                  max: 1.50,
                  divisions: 6,
                  label: '${(s.fontScale * 100).round()}%',
                  onChanged: (v) {
                    s.fontScale = v;
                    s.saveAllState(resyncTimers: false);
                    setSheetState(() {});
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.tr('تشكيل مبسط ومريح', 'Light Tashkeel')),
                  value: s.minimalTashkeel,
                  onChanged: (v) {
                    s.minimalTashkeel = v;
                    s.saveAllState(resyncTimers: false);
                    setSheetState(() {});
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.tr('إظهار المصدر والفضل', 'Show Source')),
                  value: s.showSource,
                  onChanged: (v) {
                    s.showSource = v;
                    s.saveAllState(resyncTimers: false);
                    setSheetState(() {});
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.tr('طيّ الذكر المكتمل تلقائياً',
'Auto-collapse Completed', 'Tamamlanan Zikri Küçült')),
                  value: s.collapseCompletedAzkar,
                  onChanged: (v) {
                    s.collapseCompletedAzkar = v;
                    s.saveAllState(resyncTimers: false);
                    setSheetState(() {});
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareZikrAsImage(String zikrText, String catLabel) async {
    final s = widget.appState;
    final themes = <(String, List<Color>, Color)>[
      (s.tr('أزرق ليلي', 'Midnight', 'Gece'), const [Color(0xFF0A192F), Color(0xFF0D47A1)], Colors.white),
      (s.tr('سماوي', 'Sky Blue', 'Gökyüzü'), const [Color(0xFF0284C7), Color(0xFF38BDF8)], Colors.white),
      (s.tr('أسود نقي', 'Pure Black', 'Siyah'), const [Color(0xFF09090B), Color(0xFF1E293B)], Colors.white),
      (s.tr('زمردي', 'Emerald', 'Zümrüt'), const [Color(0xFF064E3B), Color(0xFF10B981)], Colors.white),
      (s.tr('ذهبي داكن', 'Royal Gold', 'Altın'), const [Color(0xFF451A03), Color(0xFFB45309)], Colors.white),
      (s.tr('أبيض نقي', 'Clean White', 'Beyaz'), const [Color(0xFFF8FAFC), Color(0xFFE2E8F0)], const Color(0xFF0F172A)),
    ];
    int selectedTheme = 0;
    final cardKey = GlobalKey();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) {
          final theme = themes[selectedTheme];
          final textColor = theme.$3;
          final isLightCard = textColor != Colors.white;
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.tr('تخصيص بطاقة الذكر', 'Customize Zikr Card', 'Zikir Kartını Özelleştir'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  RepaintBoundary(
                    key: cardKey,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: theme.$2,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isLightCard ? Colors.black12 : Colors.white24,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            catLabel,
                            style: TextStyle(
                              color: textColor.withOpacity(0.75),
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            zikrText,
                            textAlign: TextAlign.center,
                            textDirection: s.appLang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                            style: TextStyle(
                              fontFamily: s.appLang == 'ar' ? s.azkarFontFamily : null,
                              color: textColor,
                              fontSize: 17.5,
                              height: 1.75,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Divider(color: textColor.withOpacity(0.18), height: 1),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
'assets/images/app_icon.png',
                                  width: 28,
                                  height: 28,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.mosque_rounded,
                                    color: textColor,
                                    size: 22,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: AlignmentDirectional.centerStart,
                                      child: Text(
'أذكاري - واذكر ربك إذا نسيت (Azkari)',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              GooglePlayIcon(size: 12),
                                              SizedBox(width: 4),
                                              Text('Google Play', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.apple_rounded, color: Colors.white, size: 11),
                                              SizedBox(width: 2),
                                              Text('App Store', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.skyBlue.withOpacity(0.22),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: AppColors.skyBlue.withOpacity(0.6)),
                                ),
                                child: Text(
                                  s.tr('شارك تؤجر', 'Share for Reward', 'Paylaş Kazan'),
                                  style: TextStyle(
                                    color: isLightCard ? AppColors.primaryBlue : Colors.white,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: List.generate(themes.length, (idx) {
                      final isSel = idx == selectedTheme;
                      return GestureDetector(
                        onTap: () => setDState(() => selectedTheme = idx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: themes[idx].$2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSel ? AppColors.skyBlue : Colors.grey,
                              width: isSel ? 3 : 1,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Share.share('$zikrText\n\nأذكاري - واذكر ربك إذا نسيت (Azkari)\n$kAppDownloadLink');
                          },
                          icon: const Icon(Icons.text_fields_rounded, size: 18),
                          label: Text(s.tr('نص', 'Text', 'Metin')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () async {
                            try {
                              final boundary = cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
                              if (boundary != null) {
                                final img = await boundary.toImage(pixelRatio: 2.5);
                                final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
                                if (bytes != null) {
                                  final dir = await getTemporaryDirectory();
                                  final file = File('${dir.path}/azkari_card.png');
                                  await file.writeAsBytes(bytes.buffer.asUint8List());
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  await Share.shareXFiles(
                                    [XFile(file.path)],
                                    text: '$catLabel • أذكاري (Azkari)\n$kAppDownloadLink',
                                  );
                                  return;
                                }
                              }
                            } catch (_) {}
                            if (ctx.mounted) Navigator.pop(ctx);
                            Share.share('$zikrText\n$kAppDownloadLink');
                          },
                          icon: const Icon(Icons.image_rounded, size: 18),
                          label: Text(s.tr('صورة', 'Image', 'Görsel')),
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
  }

  void _confirmResetAll(List<ZikrItem> items) {
    final s = widget.appState;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(s.tr('تأكيد التصفير', 'Confirm Reset')),
        content: Text(s.tr(
'هل أنت متأكد من تصفير جميع العدادات في هذا القسم؟',
'Reset all counters in this category?',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.tr('إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              for (final z in items) {
                z.count = 0;
              }
              _celebrationShown = false;
              s.saveAzkarEditsOnly();
              Navigator.pop(ctx);
              setState(() {});
            },
            child: Text(s.tr('تصفير', 'Reset')),
          ),
        ],
      ),
    );
  }

  void _showAddOrEditZikrDialog({ZikrItem? existing, required String catLabel}) {
    final s = widget.appState;
    String initialPre = '';
    String initialBody = existing?.text ?? '';
    if (existing != null && existing.text.contains('\n')) {
      final parts = existing.text.split('\n');
      initialPre = parts.first;
      initialBody = parts.sublist(1).join('\n');
    }

    final preCtrl = TextEditingController(text: initialPre);
    final bodyCtrl = TextEditingController(text: initialBody);
    final noteCtrl = TextEditingController(text: existing?.source ?? '');
    final targetCtrl =
        TextEditingController(text: '${existing?.target ?? 1}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          existing == null
              ? s.tr('إضافة ذكر جديد', 'Add Zikr')
              : s.tr('تعديل الذكر', 'Edit Zikr'),
          textAlign: TextAlign.center,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: preCtrl,
                decoration: InputDecoration(
                  labelText: s.tr('ما قبل الذكر (اختياري)', 'Intro (Optional)'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: s.tr('نص الذكر', 'Zikr Text'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: s.tr('ملاحظة / الفضل (اختياري)', 'Note / Virtue'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: s.tr('عدد الحبات / التكرار', 'Repeat Count'),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (existing != null)
            TextButton(
              onPressed: () {
                s.deletedAzkarIds.add(existing.id);
                s.azkarList.removeWhere((z) => z.id == existing.id);
                s.saveAzkarEditsOnly();
                Navigator.pop(ctx);
                setState(() {});
              },
              child: Text(s.tr('حذف', 'Delete'),
                  style: const TextStyle(color: Colors.redAccent)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.tr('إلغاء', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              final body = bodyCtrl.text.trim();
              if (body.isEmpty) return;
              final pre = preCtrl.text.trim();
              final fullText = pre.isNotEmpty ? '$pre\n$body' : body;
              final target = (int.tryParse(targetCtrl.text.trim()) ?? 1).clamp(1, 9999);
              final source = noteCtrl.text.trim();

              if (existing != null) {
                s.editedAzkarOverrides[existing.id] = {
'text': fullText,
'source': source,
'target': target,
                };
                final idx = s.azkarList.indexWhere((z) => z.id == existing.id);
                if (idx != -1) {
                  s.azkarList[idx] = ZikrItem(
                    id: existing.id,
                    category: existing.category,
                    categoryLabel: existing.categoryLabel,
                    text: fullText,
                    source: source,
                    target: target,
                    count: existing.count.clamp(0, target),
                    favorite: existing.favorite,
                  );
                }
              } else {
                final newId = DateTime.now().millisecondsSinceEpoch;
                s.azkarList.add(
                  ZikrItem(
                    id: newId,
                    category: widget.category,
                    categoryLabel: catLabel,
                    text: fullText,
                    source: source,
                    target: target,
                  ),
                );
              }
              s.saveAzkarEditsOnly();
              Navigator.pop(ctx);
              setState(() {});
            },
            child: Text(s.tr('تأكيد', 'Save')),
          ),
        ],
      ),
    );
  }

  void _showCompletionCelebration(String categoryLabel) {
    if (_celebrationShown) return;
    _celebrationShown = true;
    final s = widget.appState;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Done',
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (ctx, _, __) => const SizedBox.shrink(),
      transitionBuilder: (ctx, anim, _, __) {
        return Transform.scale(
          scale: Curves.easeOutBack.transform(anim.value),
          child: Opacity(
            opacity: anim.value,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(child: _ConfettiBurstWidget()),
                ),
                Center(
                  child: AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28)),
                    title: Text(
                      s.tr('تقبّل الله منك!', 'May Allah accept!'),
                      textAlign: TextAlign.center,
                    ),
                    content: Text(
                      s.tr(
'أتممت $categoryLabel بحمد الله. بارك الله في وقتك وزادك طمأنينة.',
'You completed $categoryLabel.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    actionsAlignment: MainAxisAlignment.center,
                    actions: [
                      FilledButton(
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(s.tr('الحمد لله', 'Alhamdulillah')),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final items =
        s.azkarList.where((z) => z.category == widget.category).toList();
    final isDark = s.isDarkMode;
    final bg = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final cardColor = isDark ? const Color(0xFF0E0E0E) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF222222) : const Color(0xFFE2E8F0);
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryBlue;
    final catLabel = items.isNotEmpty
        ? (items.first.categoryForLang(s.appLang))
        : s.tr('الأذكار', 'Azkar');

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _showExitDurationSnackBar(catLabel);
        }
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          title: Text(catLabel),
          actions: [
            IconButton(
              tooltip: s.tr('إضافة ذكر جديد', 'Add Zikr'),
              onPressed: () => _showAddOrEditZikrDialog(catLabel: catLabel),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
            if (_isEditMode && s.deletedAzkarIds.isNotEmpty)
              IconButton(
                tooltip: s.tr('استعادة الأذكار المحذوفة', 'Restore Deleted'),
                onPressed: () {
                  s.deletedAzkarIds.clear();
                  s._rebuildAzkarList();
                  s.saveAzkarEditsOnly();
                  setState(() {});
                },
                icon: const Icon(Icons.restore_from_trash_rounded,
                    color: Colors.amber),
              ),
            IconButton(
              tooltip: s.tr('تعديل الأذكار', 'Edit Azkar'),
              onPressed: () {
                            setState(() => _isEditMode = !_isEditMode);
              },
              icon: Icon(
                _isEditMode ? Icons.check_rounded : Icons.edit_rounded,
                color: _isEditMode ? Colors.greenAccent : null,
              ),
            ),
            IconButton(
              tooltip: s.tr('تصفير العدادات', 'Reset All'),
              onPressed: items.isEmpty ? null : () => _confirmResetAll(items),
              icon: const Icon(Icons.refresh_rounded),
            ),
            IconButton(
              tooltip: s.tr('قفل الخشوع', 'Khushu lock', 'Huşu kilidi'),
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
              tooltip: s.tr('إعدادات العرض', 'Display Settings'),
              onPressed: _openAzkarPageSettings,
              icon: const Icon(Icons.tune_rounded),
            ),
          ],
        ),

        body: items.isEmpty
            ? Center(
                child: Text(s.tr('لا توجد أذكار في هذا القسم', 'No Azkar here')),
              )
            : Column(
                children: [
                  Builder(builder: (_) {
                    final doneCount = items.where((z) => z.count >= z.target).length;
                    final pct = items.isEmpty ? 0.0 : doneCount / items.length;
                    return Container(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.tr(
'تم $doneCount من ${items.length}',
'Done $doneCount of ${items.length}',
'Tamamlanan: $doneCount / ${items.length}',
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: primary,
                                ),
                              ),
                              Text(
'${(pct * 100).round()}%',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 5,
                              backgroundColor: borderColor,
                              valueColor: AlwaysStoppedAnimation<Color>(primary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  Expanded(
                    child: ListView.builder(
                controller: _azkarScrollCtrl,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 90),
                itemCount: items.length + 1,
                itemBuilder: (context, index) {
                  if (index == items.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          side: BorderSide(color: primary.withOpacity(0.45)),
                        ),
                        onPressed: () => _showAddOrEditZikrDialog(catLabel: catLabel),
                        icon: Icon(Icons.add_rounded, color: primary),
                        label: Text(
                          s.tr('إضافة مربع ذكر جديد', 'Add New Zikr Card'),
                          style: TextStyle(color: primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }
                  final item = items[index];
                  final rawText = s.minimalTashkeel
                      ? lightTashkeel(item.text)
                      : item.text;
                  final parts = rawText.split('\n');
                  final hasIntro = parts.length > 1;
                  final intro = hasIntro ? parts.first : null;
                  final body = hasIntro ? parts.sublist(1).join('\n') : rawText;
                  final done = item.count >= item.target;
                  final progress =
                      item.target > 0 ? (item.count / item.target).clamp(0.0, 1.0) : 1.0;

                  if (s.collapseCompletedAzkar && done && !_isEditMode) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7F1D1D).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                            color: const Color(0xFF991B1B).withOpacity(0.45)),
                      ),
                      child: Row(
                        children: [
                          Text(
'${index + 1}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.redAccent),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.isTurkish
                                  ? item.turkishText
                                  : (s.isEnglish ? item.englishText : body),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
'${item.target} / ${item.target}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.redAccent),
                          ),
                        ],
                      ),
                    );
                  }

                  final isZikrFlashing = _flashingZikrId == item.id && _flashOn;
                  return RepaintBoundary(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      decoration: BoxDecoration(
                        color: isZikrFlashing ? Colors.amber.withOpacity(0.32) : cardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isZikrFlashing ? Colors.amber : borderColor,
                          width: isZikrFlashing ? 2.2 : 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
'${index + 1} / ${items.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white54 : Colors.black45,
                                ),
                              ),
                              Row(
                                children: [
                                  if (_isEditMode)
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _showAddOrEditZikrDialog(
                                        existing: item,
                                        catLabel: catLabel,
                                      ),
                                      icon: const Icon(Icons.edit_rounded,
                                          size: 20, color: Colors.amber),
                                    ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: s.tr('مشاركة', 'Share', 'Paylaş'),
                                    onPressed: () {
                                      final shareBody = s.isTurkish
                                          ? item.turkishText
                                          : (s.isEnglish ? item.englishText : item.text);
                                      showModalBottomSheet(
                                        context: context,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(22)),
                                        ),
                                        builder: (shCtx) => SafeArea(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              ListTile(
                                                leading: const Icon(Icons.text_fields_rounded,
                                                    color: AppColors.skyBlue),
                                                title: Text(s.tr('مشاركة كنص',
'Share as Text', 'Metin Olarak Paylaş')),
                                                onTap: () {
                                                  Navigator.pop(shCtx);
                                                  Share.share('$shareBody\n\n— ${s.tr("تطبيق أذكاري", "Azkari App", "Zikirlerim")}');
                                                },
                                              ),
                                              ListTile(
                                                leading: const Icon(Icons.image_rounded,
                                                    color: AppColors.skyBlue),
                                                title: Text(s.tr('مشاركة كبطاقة',
'Share as Image Card', 'Kart Olarak Paylaş')),
                                                onTap: () {
                                                  Navigator.pop(shCtx);
                                                  _shareZikrAsImage(shareBody, catLabel);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.share_rounded,
                                        size: 20, color: AppColors.skyBlue),
                                  ),
                                  FavoriteStarButton(
                                    isFavorite: item.favorite,
                                    addLabel: s.tr('إضافة إلى المفضلة',
                                        'Add to favorites'),
                                    removeLabel: s.tr('إزالة من المفضلة',
                                        'Remove from favorites'),
                                    color: AppColors.skyBlue,
                                    onPressed: () async {
                                      // F11: حفظ فوري + تراجع كامل عند الفشل.
                                      final bool ok = await s.setFavoriteAndSave(
                                          item,
                                          value: !item.favorite);
                                      if (mounted) {
                                        // إعادة بناء القارئ لإظهار الحالة النهائية
                                        // (بعد التراجع أيضًا).
                                        setState(() {});
                                        if (!ok) {
                                          // رسالة خفيفة فقط — بلا نافذة منبثقة.
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              duration:
                                                  const Duration(seconds: 3),
                                              content: Text(s.tr(
                                                'تعذّر حفظ التغيير، حاول مرة أخرى',
                                                'Could not save, please try again',
                                                'Kaydedilemedi, tekrar deneyin',
                                              )),
                                            ),
                                          );
                                        }
                                      }
                                      // بقية العدادات تبقى على مسارها المؤجّل.
                                      s.saveLightState();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (intro != null && !s.isEnglish && !s.isTurkish) ...[
                            Text(
                              intro,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: s.azkarFontFamily,
                                fontSize: 15 * s.fontScale,
                                fontWeight: FontWeight.bold,
                                color: primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                          if (s.isEnglish || s.isTurkish) ...[
                            Text(
                              body,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'AmiriQuran',
                                fontSize: 19 * s.fontScale,
                                height: 1.85,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              toEnglishTranslit(body),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.skyBlue,
                                fontSize: 13.5 * s.fontScale,
                                height: 1.5,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.isTurkish ? item.turkishText : item.englishText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14.5 * s.fontScale,
                                height: 1.6,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                              ),
                            ),
                          ] else
                            Text(
                              body,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: s.azkarFontFamily,
                                fontSize: 19 * s.fontScale,
                                height: 1.9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          if (s.showSource && item.source.isNotEmpty && !s.isEnglish && !s.isTurkish) ...[
                            const SizedBox(height: 10),
                            Text(
                              item.source,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          _PillCounterButton(
                            count: item.count,
                            target: item.target,
                            progress: progress,
                            done: done,
                            colors: s.sabhaColors,
                            onTap: () {
                              if (item.count < item.target) {
                                item.count += 1;
                                final justFinished = item.count == item.target;
                                s.playTapFeedback(stronger: justFinished, silentChime: true);
                                if (justFinished) {
                                  s.totalAzkarCompleted += 1;
                                  final bool allDone =
                                      DailyTaskCompletion.isCategoryComplete(
                                          items);
                                  if (allDone) {
                                    // F13: الإنجاز يُسجَّل هنا فقط (اكتمال الفئة)،
                                    // مرة واحدة في اليوم، وليس عند فتح القارئ.
                                    s.recordCategoryCompletion(
                                        widget.category);
                                    _showCompletionCelebration(catLabel);
                                  }
                                }
                                s.saveLightState();
                                setState(() {});
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PillCounterButton extends StatefulWidget {
  final int count;
  final int target;
  final double progress;
  final bool done;
  final List<Color> colors;
  final VoidCallback onTap;

  const _PillCounterButton({
    required this.count,
    required this.target,
    required this.progress,
    required this.done,
    required this.colors,
    required this.onTap,
  });

  @override
  State<_PillCounterButton> createState() => _PillCounterButtonState();
}

class _PillCounterButtonState extends State<_PillCounterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final remaining = (widget.target - widget.count).clamp(0, widget.target);
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 80),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              colors: widget.done
                  ? const [Color(0xFF7F1D1D), Color(0xFF991B1B)]
                  : widget.colors,
            ),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: (widget.done
                              ? const Color(0xFF7F1D1D)
                              : widget.colors.last)
                          .withOpacity(0.45),
                      blurRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              FractionallySizedBox(
                widthFactor: widget.progress,
                heightFactor: 1.0,
                child: Container(
                  color: Colors.white.withOpacity(0.18),
                ),
              ),
              Center(
                child: Text(
                  widget.done
                      ? '${widget.target} / ${widget.target}'
                      : '$remaining',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfettiBurstWidget extends StatefulWidget {
  const _ConfettiBurstWidget();

  @override
  State<_ConfettiBurstWidget> createState() => _ConfettiBurstWidgetState();
}

class _ConfettiBurstWidgetState extends State<_ConfettiBurstWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    const palette = [
      Color(0xFF38BDF8),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEC4899),
      Color(0xFFA855F7),
    ];
    _pieces = List.generate(42, (_) {
      return _ConfettiPiece(
        x: rng.nextDouble(),
        speed: 0.4 + rng.nextDouble() * 0.7,
        size: 6 + rng.nextDouble() * 6,
        color: palette[rng.nextInt(palette.length)],
        drift: (rng.nextDouble() - 0.5) * 0.25,
      );
    });
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _ConfettiPainter(_pieces, _ctrl.value),
      ),
    );
  }
}

class _ConfettiPiece {
  final double x;
  final double speed;
  final double size;
  final Color color;
  final double drift;
  _ConfettiPiece({
    required this.x,
    required this.speed,
    required this.size,
    required this.color,
    required this.drift,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double t;
  _ConfettiPainter(this.pieces, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in pieces) {
      final dx = (p.x + p.drift * t) * size.width;
      final dy = (t * p.speed) * size.height;
      paint.color = p.color.withOpacity((1.0 - t).clamp(0.0, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(dx, dy), width: p.size, height: p.size * 0.6),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.t != t;
}

class RoundedSquareCounterButton extends StatefulWidget {
  final double progress;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;
  final Color borderGlowColor;
  final double size;
  final VoidCallback onTap;

  const RoundedSquareCounterButton({
    super.key,
    required this.progress,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
    required this.borderGlowColor,
    this.size = 180,
    required this.onTap,
  });

  @override
  State<RoundedSquareCounterButton> createState() =>
      _RoundedSquareCounterButtonState();
}

class _RoundedSquareCounterButtonState
    extends State<RoundedSquareCounterButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    widget.onTap();
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final double s = widget.size;
    final double radius = s * 0.30;
    final double strokeWidth = max(5.0, s * 0.036);
    final double clampedProgress = widget.progress.clamp(0.0, 1.0);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: SizedBox(
          width: s + 16,
          height: s + 16,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Raised 3D button body with shadow
              AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                width: s - 6,
                height: s - 6,
                transform: Matrix4.translationValues(0, _isPressed ? 4 : 0, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.gradientColors,
                  ),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                    width: 1.5,
                  ),
                  boxShadow: _isPressed
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: widget.gradientColors.last.withOpacity(0.55),
                            blurRadius: 0,
                            offset: const Offset(0, 6),
                          ),
                          BoxShadow(
                            color: widget.borderGlowColor.withOpacity(
                              isDark ? 0.32 : 0.28,
                            ),
                            blurRadius: 20,
                            spreadRadius: 1,
                            offset: const Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.6 : 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 8),
                          ),
                        ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: s * 0.24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        fontSize: s * 0.09,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.88),
                      ),
                    ),
                  ],
                ),
              ),
              // Progress line wrapping around the rounded square
              IgnorePointer(
                child: CustomPaint(
                  size: Size(s + 12, s + 12),
                  painter: _RoundedSquareProgressPainter(
                    progress: clampedProgress,
                    radius: radius + 4,
                    strokeWidth: strokeWidth,
                    activeColor: widget.borderGlowColor,
                    trackColor: isDark
                        ? Colors.white.withOpacity(0.10)
                        : Colors.black.withOpacity(0.08),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundedSquareProgressPainter extends CustomPainter {
  final double progress;
  final double radius;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  _RoundedSquareProgressPainter({
    required this.progress,
    required this.radius,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = strokeWidth / 2 + 2;
    final Rect rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(rrect, trackPaint);

    if (progress <= 0) return;

    // Build path starting from top-center so it wraps cleanly clockwise
    final Path basePath = Path()..addRRect(rrect);
    final ui.PathMetric? metric = basePath.computeMetrics().firstOrNull;
    if (metric == null) return;

    final double totalLen = metric.length;
    // Start near top-center (approx 1/8th offset depending on RRect start)
    final double startOffset = totalLen * 0.125;
    final double drawLen = totalLen * progress.clamp(0.0, 1.0);

    final Path activePath = Path();
    if (startOffset + drawLen <= totalLen) {
      activePath.addPath(
        metric.extractPath(startOffset, startOffset + drawLen),
        Offset.zero,
      );
    } else {
      activePath.addPath(
        metric.extractPath(startOffset, totalLen),
        Offset.zero,
      );
      activePath.addPath(
        metric.extractPath(0, (startOffset + drawLen) - totalLen),
        Offset.zero,
      );
    }

    final Paint glowPaint = Paint()
      ..color = activeColor.withOpacity(0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round
      ;
    canvas.drawPath(activePath, glowPaint);

    final Paint activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(activePath, activePaint);
  }

  @override
  bool shouldRepaint(covariant _RoundedSquareProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

const Map<String, String> kEnToTrUi = {
'Home': 'Ana Sayfa',
'Quran': 'Kur’an',
'Azkar': 'Zikirler',
'All Azkar': 'Tüm Zikirler',
'Tasbih': 'Tesbih',
'Settings': 'Ayarlar',
'Welcome to Azkari': 'Zikirlerim’e Hoş Geldiniz',
'Your daily companion for Azkar, Quran, and Tasbih.': 'Zikirler, Kur’an ve Tesbih için günlük manevi rehberiniz.',
'Continue': 'Devam Et',
'Reminder Style': 'Hatırlatma Yöntemi',
'Notification Bar': 'Bildirim Çubuğu',
'Quiet notification in status bar': 'Bildirim çubuğunda sessiz hatırlatma',
'Floating Over Apps': 'Uygulamalar Üzerinde',
'Floating Zikr card over other apps': 'Diğer uygulamaların üzerinde şık zikir penceresi',
'Reminder Frequency': 'Hatırlatma Sıklığı',
'Qibla, Habits & Backup': 'Kıble, Alışkanlıklar ve Yedekleme',
'Achievements & Tasks': 'Başarılar ve Görevler',
'Button Sound': 'Tuş Sesi',
'Share with a Friend': 'Arkadaşınla Paylaş',
'Rate App': 'Uygulamayı Değerlendir',
'Check for Updates': 'Güncellemeleri Kontrol Et',
'Follow Us': 'Bizi Takip Edin',
'Tap & Tasbih Sounds': 'Dokunma ve Tesbih Sesleri',
'Haptic Feedback': 'Titreşim',
'Light Tashkeel in Azkar': 'Zikirlerde Sade Hareke',
'Azkar Font Family': 'Zikir Yazı Tipi',
'Azkar Font Size': 'Zikir Yazı Boyutu',
'App Version': 'Uygulama Sürümü',
'Contact Us': 'Bize Ulaşın',
'Privacy Policy': 'Gizlilik Politikası',
'Add': 'Ekle',
'Reset': 'Sıfırla',
'Tap': 'Dokun',
'Done': 'Tamam',
'Edit Azkar': 'Zikirleri Düzenle',
'Restore Deleted': 'Silinenleri Geri Yükle',
'Reset All': 'Tümünü Sıfırla',
'Display Settings': 'Görünüm Ayarları',
'Add Zikr': 'Zikir Ekle',
'Add New Zikr Card': 'Yeni Zikir Kartı Ekle',
'Edit Zikr': 'Zikri Düzenle',
'Confirm Reset': 'Sıfırlamayı Onayla',
'Reset all counters in this category?': 'Bu bölümdeki tüm sayaçlar sıfırlansın mı?',
'Cancel': 'İptal',
'Save': 'Kaydet',
'Delete': 'Sil',
'Next': 'Sonraki',
'Prev': 'Önceki',
'Tafsir': 'Tefsir',
'Info': 'Bilgi',
'Alhamdulillah': 'Elhamdülillah',
};

/// S4 — سطر حالة المزامنة وزر «مزامنة الآن» داخل لوحة المزامنة الحالية.
///
/// يعرض **حالة** فقط (بلا أي بيانات مستخدم)، ولا يعمل إطلاقًا ما دام
/// [SyncFlags.enabled] مغلقًا.
class _SyncStatusTile extends StatefulWidget {
  const _SyncStatusTile({required this.tr});

  final String Function(String, String, [String?]) tr;

  @override
  State<_SyncStatusTile> createState() => _SyncStatusTileState();
}

class _SyncStatusTileState extends State<_SyncStatusTile> {
  bool _busy = false;

  String _statusText() {
    if (!SyncFlags.enabled) {
      return widget.tr('المزامنة غير مفعّلة في هذه النسخة (قيد التحقق)',
          'Sync is not enabled in this build (verification gate)');
    }
    final SyncOutcome? last = SyncTriggers.instance.last;
    if (last == null) return widget.tr('لم تُجرَ مزامنة بعد', 'Not synced yet');
    switch (last.kind) {
      case SyncOutcomeKind.upToDate:
        return widget.tr('كل شيء محدَّث', 'Everything is up to date');
      case SyncOutcomeKind.pushed:
        return widget.tr('تمت المزامنة بنجاح', 'Synced successfully');
      case SyncOutcomeKind.offline:
        return widget.tr('لا اتصال — ستُعاد المحاولة تلقائيًا',
            'Offline — will retry automatically');
      case SyncOutcomeKind.needsAuth:
        return widget.tr('يلزم تسجيل الجلسة أولًا', 'Session required');
      case SyncOutcomeKind.forbidden:
        return widget.tr('رفض الخادم (403)', 'Server refused (403)');
      case SyncOutcomeKind.tooLarge:
        return widget.tr('البيانات أكبر من 256 KiB — لم تُرفع',
            'Data exceeds 256 KiB — not uploaded');
      case SyncOutcomeKind.conflict:
        return widget.tr('تعارض متكرر — ستُعاد المحاولة',
            'Persistent conflict — will retry');
      case SyncOutcomeKind.error:
        return widget.tr('خطأ غير متوقع', 'Unexpected error');
    }
  }

  Future<void> _run() async {
    if (_busy || !SyncFlags.enabled) return;
    setState(() => _busy = true);
    final SyncOutcome outcome = await SyncTriggers.instance.syncNow(manual: true);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(outcome.ok
            ? widget.tr('تمت المزامنة', 'Synced')
            : widget.tr('لم تكتمل المزامنة', 'Sync did not complete')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(_busy ? Icons.sync : Icons.cloud_sync_rounded,
          color: const Color(0xFF0288D1)),
      title: Text(widget.tr('مزامنة الحساب', 'Account sync')),
      subtitle: Text(_statusText()),
      trailing: _busy
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : TextButton(
              onPressed: _run,
              child: Text(widget.tr('مزامنة الآن', 'Sync now')),
            ),
    );
  }
}
