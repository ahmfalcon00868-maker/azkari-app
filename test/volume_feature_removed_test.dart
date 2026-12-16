import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس إزالة ميزة «التسبيح بأزرار الصوت» نهائيًا:
/// لا إعداد ولا بطاقة فحص ولا قناة ولا اعتراض، وأزرار الصوت تعمل بسلوك
/// أندرويد الطبيعي، مع بقاء النشاط وراثةً من AudioServiceActivity لمشغّل
/// القرآن وخدمة الصوت.
void main() {
  late String mainDart;
  late String activity;
  late String quranScreen;
  late String syncKeys;

  setUpAll(() {
    mainDart = File('lib/main.dart').readAsStringSync();
    activity = File(
            'android_custom/app/src/main/kotlin/com/flc/azkari/MainActivity.kt')
        .readAsStringSync();
    quranScreen = File('lib/screens/quran_screen.dart').readAsStringSync();
    syncKeys = File('lib/services/sync/sync_keys.dart').readAsStringSync();
  });

  group('الكود لم يبق منه شيء', () {
    test('ملفات الخدمة والسياسة والاختبارات القديمة محذوفة', () {
      expect(File('lib/services/volume_button_service.dart').existsSync(), isFalse);
      expect(File('lib/services/volume_button_policy.dart').existsSync(), isFalse);
      expect(File('test/volume_button_policy_test.dart').existsSync(), isFalse);
      expect(File('test/android_volume_wiring_test.dart').existsSync(), isFalse);
      expect(
        File('android_custom/app/src/main/kotlin/com/flc/azkari/VolumeKeyPolicy.kt')
            .existsSync(),
        isFalse,
      );
      expect(
        File('android_custom/app/src/test/kotlin/com/flc/azkari/VolumeKeyPolicyTest.kt')
            .existsSync(),
        isFalse,
      );
    });

    test('لا ذكر لخدمة الأزرار ولا قناتها في Dart', () {
      expect(mainDart.contains('VolumeButtonService'), isFalse);
      expect(mainDart.contains('volume_button_'), isFalse);
      expect(mainDart.contains('com.flc.azkari/volume'), isFalse);
      expect(mainDart.contains('_syncVolumeCapture'), isFalse);
      expect(mainDart.contains('_onVolumePressed'), isFalse);
    });

    test('لا اعتراض KeyEvent ولا قناة لأزرار الصوت في النشاط الأصلي', () {
      // النشاط قد يحمل قنوات أخرى (الذكر العائم) — الممنوع هو كل ما يخص
      // أزرار الصوت: اعتراض المفاتيح أو قناة `com.flc.azkari/volume`.
      expect(activity.contains('dispatchKeyEvent'), isFalse);
      expect(activity.contains('onKeyDown'), isFalse);
      expect(activity.contains('com.flc.azkari/volume'), isFalse);
      expect(activity.contains('KEYCODE_VOLUME'), isFalse);
      expect(activity.contains('VolumeButton'), isFalse);
      expect(activity.contains('AudioManager.adjustStreamVolume'), isFalse);
    });
  });

  group('الإعدادات والرسائل', () {
    test('التبديل وبطاقة «فحص أزرار الصوت» وشرحهما أُزيلت', () {
      expect(mainDart.contains('فحص أزرار الصوت'), isFalse);
      expect(mainDart.contains('Count with volume buttons'), isFalse);
      expect(mainDart.contains('Ses tuşları denetimi'), isFalse);
      expect(mainDart.contains('زر رفع أو خفض الصوت يزيد العداد'), isFalse);
      expect(mainDart.contains('volumeButtonsEnabled'), isTrue,
          reason: 'يبقى استدعاء واحد لتنظيف المفتاح القديم فقط');
      final occurrences =
          RegExp("volumeButtonsEnabled").allMatches(mainDart).length;
      expect(occurrences, 1);
      expect(mainDart.contains("remove('volumeButtonsEnabled')"), isTrue);
    });

    test('مفتاح الأزرار أُخرج من مفاتيح المزامنة', () {
      expect(syncKeys.contains('volumeButtonsEnabled'), isFalse);
      expect(syncKeys.contains('quranTajweedColors'), isTrue,
          reason: 'بقية المفاتيح لم تُمسّ');
    });
  });

  group('خدمة الصوت ومشغّل القرآن لم يتأثرا', () {
    test('النشاط يبقى وارثًا من AudioServiceActivity', () {
      expect(activity.contains('class MainActivity : AudioServiceActivity()'),
          isTrue);
      expect(activity.contains('com.ryanheise.audioservice.AudioServiceActivity'),
          isTrue);
    });

    test('مشغّل القرآن وخدمة الصوت كما هما', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('just_audio_background'), isTrue);
      expect(pubspec.contains('just_audio'), isTrue);
      expect(quranScreen.contains('QuranAudioManager'), isTrue);
      expect(mainDart.contains('QuranPlaybackGate.probe'), isTrue);
      expect(mainDart.contains('JustAudioBackground.init'), isTrue,
          reason: 'خدمة الصوت في الخلفية لازمة لمشغّل القرآن');
    });

    test('لا تغيير في أصول أندرويد بسبب الحذف', () {
      final manifest = File('android_custom/app/src/main/AndroidManifest.xml')
          .existsSync()
          ? File('android_custom/app/src/main/AndroidManifest.xml')
              .readAsStringSync()
          : '';
      const channel = 'com.flc.azkari/volume';
      if (manifest.isNotEmpty) {
        expect(manifest.contains(channel), isFalse);
      }
    });
  });
}
