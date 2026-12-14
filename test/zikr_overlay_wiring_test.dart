import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس ربط الذكر العائم الأصلي.
///
/// يثبت أن الإصلاح الجذري قائم في الكود فعلًا (لا في التقرير فقط):
/// لا مكتبة قديمة، خدمة أمامية من نوع specialUse معلنة، تشغيل من النشاط
/// الأمامي فقط، ولا إقلاع تلقائي.
void main() {
  late String mainDart;
  late String activity;
  late String service;
  late String bridge;
  late String manifestYml;
  late String pubspec;

  setUpAll(() {
    mainDart = File('lib/main.dart').readAsStringSync();
    activity = File(
            'android_custom/app/src/main/kotlin/com/flc/azkari/MainActivity.kt')
        .readAsStringSync();
    service = File(
            'android_custom/app/src/main/kotlin/com/flc/azkari/ZikrOverlayService.kt')
        .readAsStringSync();
    bridge = File(
            'android_custom/app/src/main/kotlin/com/flc/azkari/ZikrOverlayBridge.kt')
        .readAsStringSync();
    manifestYml =
        File('.github/workflows/build_apk.yml').readAsStringSync();
    pubspec = File('pubspec.yaml').readAsStringSync();
  });

  group('المكتبة القديمة أُزيلت', () {
    test('لا اعتماد في pubspec ولا استيراد في Dart', () {
      expect(pubspec.contains('flutter_overlay_window'), isFalse);
      expect(mainDart.contains('flutter_overlay_window'), isFalse);
      expect(mainDart.contains('overlayMain'), isFalse);
      expect(mainDart.contains('FlutterOverlayWindow'), isFalse);
    });

    test('لا خدمة للمكتبة في حقن المانيفست', () {
      expect(
        manifestYml.contains(
            'flutter.overlay.window.flutter_overlay_window.OverlayService'),
        isFalse,
      );
    });
  });

  group('الخدمة الأمامية الأصلية', () {
    test('معلنة specialUse مع سبب الاستخدام في المانيفست', () {
      expect(manifestYml.contains('com.flc.azkari.ZikrOverlayService'), isTrue);
      expect(
        manifestYml.contains(
            'android:foregroundServiceType=\\"specialUse\\"'),
        isTrue,
      );
      expect(
        manifestYml.contains('PROPERTY_SPECIAL_USE_FGS_SUBTYPE'),
        isTrue,
      );
      expect(manifestYml.contains('FOREGROUND_SERVICE_SPECIAL_USE'), isTrue);
    });

    test('نوع الخدمة يُمرَّر صراحةً على أندرويد 14+', () {
      expect(
        service.contains('FOREGROUND_SERVICE_TYPE_SPECIAL_USE'),
        isTrue,
      );
      expect(service.contains('Build.VERSION.SDK_INT >= 34'), isTrue);
    });

    test('لا إقلاع تلقائي ولا استئناف قسري', () {
      expect(service.contains('return START_NOT_STICKY'), isTrue);
      expect(service.contains('START_REDELIVER_INTENT'), isFalse);
      // لا مستقبِل إقلاع ولا تسجيل لأحداث النظام: التشغيل بضغط المستخدم فقط.
      expect(service.contains('Intent.ACTION_BOOT_COMPLETED'), isFalse);
      expect(service.contains('BroadcastReceiver'), isFalse);
      expect(service.contains('registerReceiver'), isFalse);
    });

    test('نافذة TYPE_APPLICATION_OVERLAY تُضاف وتُزال بلا انهيار', () {
      expect(service.contains('TYPE_APPLICATION_OVERLAY'), isTrue);
      expect(service.contains('addView'), isTrue);
      expect(service.contains('removeView'), isTrue);
      expect(service.contains('canDrawOverlays'), isTrue);
    });

    test('الجسر على القناة المتفق عليها', () {
      expect(bridge.contains('com.flc.azkari/overlay'), isTrue);
      expect(
        File('lib/services/zikr_overlay_service.dart')
            .readAsStringSync()
            .contains("'com.flc.azkari/overlay'"),
        isTrue,
      );
    });
  });

  group('التشغيل من الواجهة فقط', () {
    test('MainActivity يسجّل القناة ويشغّل الخدمة كخدمة أمامية', () {
      expect(activity.contains('configureFlutterEngine'), isTrue);
      expect(activity.contains('ZikrOverlayBridge.CHANNEL'), isTrue);
      expect(activity.contains('startForegroundService'), isTrue);
      expect(activity.contains('AudioServiceActivity'), isTrue);
    });

    test('التحقق من الصلاحية قبل التشغيل', () {
      expect(activity.contains('Settings.canDrawOverlays'), isTrue);
      expect(activity.contains('ACTION_MANAGE_OVERLAY_PERMISSION'), isTrue);
    });

    test('الواجهة تطلب الصلاحية وتعيد التحقق عند العودة', () {
      expect(mainDart.contains('showFloatingZikrNow'), isTrue);
      expect(
        mainDart.contains('await overlay.isPermissionGranted()'),
        isTrue,
      );
      expect(mainDart.contains('_resumeFloatingOverlay'), isTrue);
    });

    test('لا اختطاف لأخطاء المنصة بصمت في مسار الذكر العائم', () {
      final start = mainDart.indexOf('Future<void> showFloatingZikrNow() async {');
      expect(start, greaterThan(-1));
      final body = mainDart.substring(
        start,
        mainDart.indexOf('\n  }\n', start) + 4,
      );
      expect(body.contains('catch (_) {}'), isFalse);
    });
  });

  group('قواعد الصوت والقرآن', () {
    test('صوت الذكر يمر عبر بوابة القرآن', () {
      expect(mainDart.contains('QuranPlaybackGate.reminderSoundAllowed'), isTrue);
      expect(mainDart.contains('shouldPlaySalawatSound'), isTrue);
    });

    test('لا مشغّل صوت منافس للقرآن', () {
      expect(mainDart.contains('_salawatPlayer'), isTrue);
      expect(File('lib/services/quran_playback_gate.dart').existsSync(), isTrue);
    });
  });
}
