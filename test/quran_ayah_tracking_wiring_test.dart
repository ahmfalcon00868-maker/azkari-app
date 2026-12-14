import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس توصيل لتتبّع الآية: يضمن أن المؤشّر وزر الانتقال يعتمدان على **رقم
/// الآية داخل السورة** من جلسة تتبّع واحدة، وأن أي حدث قديم لا يجد طريقًا
/// لتغيير المؤشّر، وأن الإصلاحات السابقة لم تُدهس.
void main() {
  late String src;

  setUpAll(() {
    src = File('lib/screens/quran_screen.dart').readAsStringSync();
  });

  String funcBody(String signature, {int window = 3000}) {
    final start = src.indexOf(signature);
    expect(start, greaterThanOrEqualTo(0), reason: 'لم أجد: $signature');
    return src.substring(start, start + window);
  }

  test('المتتبِّع مستورد ومُنشأ في الشاشة', () {
    expect(src.contains("import '../services/quran_ayah_tracker.dart';"), isTrue);
    expect(src.contains('final AyahTracker _tracker = AyahTracker();'), isTrue);
  });

  test('لا حالة عامة للآية النشطة (سبب التلوّث بين الشاشات)', () {
    expect(src.contains('QuranAudioManager.instance.playingAyahIndex'), isFalse);
    expect(src.contains('QuranAudioManager.instance.playStartAyahIndex'), isFalse,
        reason: 'لا نقرأ فهرس البداية العام في التتبّع');
  });

  test('التظليل بالرقم لا بالفهرس', () {
    expect(src.contains('final activeNum = _activeAyahNumber;'), isTrue);
    expect(src.contains('activeNum != null && numInSurah == activeNum'), isTrue);
    expect(RegExp(r'_playingAyahIndex == i').hasMatch(src), isFalse);
  });

  test('زر الانتقال يقرأ نفس مرجع المؤشّر بالحرف', () {
    final jump = funcBody('if (_isPlaying && _activeAyahNumber != null)');
    expect(jump.contains('final n = _activeAyahNumber;'), isTrue);
    expect(jump.contains('_scrollToAyahNumber(n, flash: true);'), isTrue);
    // لا حساب فهرس مستقل داخل الزر.
    expect(jump.contains('_ayahs[idx]'), isFalse);
  });

  test('كل تشغيل يبدأ جلسة تتبّع بعد ثبات المصدر', () {
    for (final sig in <String>[
      'Future<void> _playSingleAyah(',
      'Future<void> _playFromAyah(',
    ]) {
      final body = funcBody(sig, window: 4200);
      final setSource = body.indexOf('setAudioSource');
      final begin = body.indexOf('_beginTracking(');
      expect(setSource, greaterThanOrEqualTo(0), reason: 'setAudioSource في $sig');
      expect(begin, greaterThan(setSource),
          reason: 'التتبّع يجب أن يبدأ بعد ضبط المصدر في $sig');
    }
  });

  test('الحدث مرتبط بمعرّف الجلسة ومرفوض بعد إبطالها', () {
    expect(src.contains('final sid = session.id;'), isTrue);
    expect(src.contains('_tracker.accept(sid, idx, surah: _surahNumber)'), isTrue);
  });

  test('الإبطال في المواضع الحرجة', () {
    expect(src.contains('if (wentIdle) _ayahProgress = 0.0;'), isTrue);
    final readerClass = src.indexOf('class _SurahReaderScreenState');
    expect(readerClass, greaterThan(0));
    final disposeStart = src.indexOf('void dispose() {', readerClass);
    expect(disposeStart, greaterThan(readerClass));
    final dispose = src.substring(disposeStart, disposeStart + 600);
    expect(dispose.contains('_cancelTracking();'), isTrue);
    expect(src.contains('_tracker.expectIndex(0);'), isTrue,
        reason: 'تكرار السورة يثبّت المؤشر على الآية الأولى');
  });

  test('الانتقال التلقائي محمي بحارس ملكية المشغّل', () {
    expect(src.contains('final ownsPlayer ='), isTrue);
    expect(
      RegExp(r'completed &&\s+ownsPlayer').hasMatch(src),
      isTrue,
    );
  });

  test('التمرير المؤجَّل لا يعمل بعد هدف أحدث', () {
    expect(src.contains('final epoch = ++_scrollEpoch;'), isTrue);
    expect(src.contains('if (!mounted || epoch != _scrollEpoch) return;'), isTrue);
  });

  test('إصلاحات سابقة لم تُدهس: الشاطري وتعطيل التحديثات', () {
    final activity = File(
      'android_custom/app/src/main/kotlin/com/flc/azkari/MainActivity.kt',
    ).readAsStringSync();
    expect(activity.contains('class MainActivity : AudioServiceActivity()'),
        isTrue);
    // أزيلت ميزة أزرار الصوت نهائيًا: لا قناة صوت ولا اعتراض مفاتيح، والنشاط
    // باقٍ كما هو. (قناة الذكر العائم `com.flc.azkari/overlay` لا علاقة لها
    // بأزرار الصوت ولا تعترض أي KeyEvent.)
    expect(activity.contains('com.flc.azkari/volume'), isFalse);
    expect(activity.contains('dispatchKeyEvent'), isFalse);
    expect(activity.contains('onKeyDown'), isFalse);
    expect(activity.contains('KEYCODE_VOLUME'), isFalse);
    expect(activity.contains('VolumeButton'), isFalse);
    expect(src.contains('Abu_Bakr_Ash-Shaatree_128kbps'), isTrue);
    final updates = File('lib/services/update_service.dart').readAsStringSync();
    expect(updates.contains('kUpdatesEnabled = false'), isTrue);
    final sync = File('lib/services/sync/sync_engine.dart').readAsStringSync();
    expect(sync.contains('enabled = false'), isTrue);
  });
}
