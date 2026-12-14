import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/quran_playback_gate.dart';

/// بوابة صوت التلاوة: تمنع صوت «الصلاة على النبي» أثناء تلاوة فعلية، ولا تمسّ
/// مشغّل القرآن، وتعود طبيعية بمجرد انتهاء التلاوة.
void main() {
  tearDown(QuranPlaybackGate.resetForTests);

  group('قرار صوت الذكر', () {
    test('بلا تسجيل مسبار ⇒ يُسمح بالصوت (سلوك طبيعي)', () {
      expect(QuranPlaybackGate.quranAudibleNow, isFalse);
      expect(QuranPlaybackGate.reminderSoundAllowed, isTrue);
    });

    test('تلاوة تعمل الآن ⇒ الصوت ممنوع', () {
      QuranPlaybackGate.probe = () => true;
      expect(QuranPlaybackGate.quranAudibleNow, isTrue);
      expect(QuranPlaybackGate.reminderSoundAllowed, isFalse);
    });

    test('تلاوة متوقفة ⇒ الصوت مسموح', () {
      QuranPlaybackGate.probe = () => false;
      expect(QuranPlaybackGate.reminderSoundAllowed, isTrue);
    });

    test('الحالة تُقرأ لحظيًا: توقف التلاوة يعيد الصوت بلا إعادة تسجيل', () {
      var playing = true;
      QuranPlaybackGate.probe = () => playing;
      expect(QuranPlaybackGate.reminderSoundAllowed, isFalse);
      playing = false; // انتهت التلاوة
      expect(QuranPlaybackGate.reminderSoundAllowed, isTrue);
    });

    test('مشغّل غير متاح/استثناء ⇒ لا نمنع الصوت بلا سبب', () {
      QuranPlaybackGate.probe = () => throw StateError('player disposed');
      expect(QuranPlaybackGate.quranAudibleNow, isFalse);
      expect(QuranPlaybackGate.reminderSoundAllowed, isTrue);
    });
  });

  group('حارس التوصيل في التطبيق', () {
    late String mainSrc;

    setUpAll(() {
      mainSrc = File('lib/main.dart').readAsStringSync();
    });

    test('المسبار يُسجَّل من حالة المشغّل الفعلية لا من الشاشة', () {
      expect(
        mainSrc.contains(
            'QuranPlaybackGate.probe =\n        () => QuranAudioManager.instance.player.playing;'),
        isTrue,
      );
    });

    test('صوت الصلاة على النبي مشروط بالبوابة', () {
      // حدث ظهور الذكر هو المكان الوحيد الذي يقرأ البوابة قبل تشغيل الصوت.
      final evStart = mainSrc.indexOf('void _onOverlayEvent(');
      final evEnd = mainSrc.indexOf('Future<void> _playSalawatSound()');
      expect(evStart, greaterThan(0));
      expect(evEnd, greaterThan(evStart));
      final ev = mainSrc.substring(evStart, evEnd);
      expect(ev.contains('shouldPlaySalawatSound('), isTrue);
      expect(ev.contains('soundAllowed: QuranPlaybackGate.reminderSoundAllowed'),
          isTrue);
      // لا لمس لمشغّل القرآن داخل هذا المسار.
      expect(ev.contains('QuranAudioManager'), isFalse);
      expect(ev.contains('_player'), isFalse);
    });

    test('الذكر العائم يظهر بلا شرط صوت (الصوت داخل حدث الظهور فقط)', () {
      final fnStart = mainSrc.indexOf('Future<void> showFloatingZikrNow() async {');
      final fnEnd = mainSrc.indexOf('void _rebuildAzkarList()');
      expect(fnStart, greaterThan(0));
      expect(fnEnd, greaterThan(fnStart));
      final fn = mainSrc.substring(fnStart, fnEnd);
      // الظهور يبدأ النافذة دائمًا، ولا يقرأ بوابة الصوت ولا يشغّل الصوت بنفسه.
      expect(fn.contains('overlay.start('), isTrue);
      expect(fn.contains('QuranPlaybackGate'), isFalse,
          reason: 'ظهور الذكر مستقل عن حالة الصوت تمامًا');
      expect(fn.contains('salawat.mp3'), isFalse);
      // الصوت مشغَّل في مكان واحد فقط: دالة الصلاة على النبي.
      final playStart = mainSrc.indexOf('Future<void> _playSalawatSound()');
      final playEnd = mainSrc.indexOf('Future<void> _refreshOverlayDiag()');
      final play = mainSrc.substring(playStart, playEnd);
      expect(play.contains("AssetSource('audio/salawat.mp3')"), isTrue);
      expect(play.contains('QuranPlaybackGate'), isFalse);
    });
  });
}
