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
      final start = mainSrc.indexOf(
          "if (phrase.contains('صل على')");
      expect(start, greaterThan(0));
      final block = mainSrc.substring(start, start + 700);
      expect(block.contains('QuranPlaybackGate.reminderSoundAllowed'), isTrue);
      // لا لمس لمشغّل القرآن داخل هذه الكتلة.
      expect(block.contains('QuranAudioManager'), isFalse);
      expect(block.contains('_player'), isFalse);
    });

    test('الذكر العائم يظهر بلا شرط صوت (الصوت داخله فقط)', () {
      final fnStart = mainSrc.indexOf('Future<void> showFloatingZikrNow()');
      final fn = mainSrc.substring(fnStart, fnStart + 2200);
      final overlayAt = fn.indexOf('FlutterOverlayWindow.showOverlay');
      final playAt = fn.indexOf("AssetSource('audio/salawat.mp3')");
      expect(playAt, greaterThan(0));
      expect(overlayAt, greaterThan(playAt),
          reason: 'ظهور الذكر مستقل ولا يعتمد على تشغيل الصوت');
    });
  });
}
