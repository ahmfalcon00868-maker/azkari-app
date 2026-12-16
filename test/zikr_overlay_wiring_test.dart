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

  group('استقلال الخدمة عن واجهة Flutter (المرحلة الثانية)', () {
    test('الجدولة والعرض داخل الخدمة لا في main.dart', () {
      expect(service.contains('handler.postDelayed(nextShowTask'), isTrue);
      expect(service.contains('private fun scheduleNextShow()'), isTrue);
      expect(mainDart.contains('_floatingTimer'), isFalse,
          reason: 'لا مؤقّت للذكر العائم في Dart');
    });

    test('إزالة التطبيق من التطبيقات الأخيرة لا توقف الخدمة', () {
      expect(service.contains('override fun onTaskRemoved'), isTrue);
      expect(service.contains('recordEvent("task_removed")'), isTrue);
      expect(
        manifestYml.contains('android:stopWithTask=\\"false\\"'),
        isTrue,
        reason: 'الخدمة يجب ألا تُوقف مع إزالة المهمة',
      );
    });

    test('الاختيار العشوائي والحفظ داخل الخدمة', () {
      expect(service.contains('ZikrBag'), isTrue);
      expect(service.contains('bag.next(items)'), isTrue);
      expect(service.contains('persistSelection()'), isTrue);
      expect(
        File('android_custom/app/src/main/kotlin/com/flc/azkari/ZikrSelection.kt')
            .existsSync(),
        isTrue,
      );
    });

    test('الضغط على البطاقة يُخفيها ولا يغيّر النص ولا يوقف الخدمة', () {
      expect(service.contains('advanceZikr'), isFalse,
          reason: 'تغيير النص أثناء الظهور لم يبقَ مطلوبًا');
      expect(service.contains('card.setOnClickListener'), isTrue);
      expect(service.contains('recordEvent("tap_hide")'), isTrue);
      expect(service.contains('hideOverlay(animate = true)'), isTrue);
      // الإيقاف الكامل يبقى من إشعار الخدمة أو من التطبيق فقط.
      expect(service.contains('ACTION_STOP'), isTrue);
    });

    test('النافذة مرئية من أول لحظة مع تأمين ضد تعطّل الحركة', () {
      expect(service.contains('ENTER_START_ALPHA'), isTrue);
      expect(service.contains('ENTER_FALLBACK_MS'), isTrue);
      expect(service.contains('EXIT_FALLBACK_MS'), isTrue);
      expect(service.contains('private fun normalize('), isTrue);
      expect(service.contains('view.alpha = 0f'), isFalse,
          reason: 'البدء بشفافية صفر يجعل النافذة غير مرئية في الخلفية');
    });

    test('قاعدة الأذكار تُرسل من Dart وتُفكّ في الخدمة', () {
      expect(mainDart.contains("import 'data/floating_azkar_data.dart'"), isTrue);
      expect(mainDart.contains('floatingZikrChannelItems()'), isTrue);
      expect(activity.contains('ZikrItemsCodec.encode'), isTrue);
      expect(service.contains('ZikrItemsCodec.decode'), isTrue);
    });
  });

  group('انهيار الإقلاع على Android 16: لا بدء تلقائي + مسار بدء محمي', () {
    /// يستخرج جسم دالة من المصدر حتى بداية الدالة التالية على نفس المستوى.
    String functionBody(String source, String signature) {
      final start = source.indexOf(signature);
      expect(start, greaterThanOrEqualTo(0), reason: 'الدالة موجودة: $signature');
      final candidates = <int>[
        source.indexOf('\n  Future<', start + signature.length),
        source.indexOf('\n  void ', start + signature.length),
      ].where((i) => i != -1).toList();
      final end = candidates.isEmpty
          ? source.length
          : candidates.reduce((a, b) => a < b ? a : b);
      return source.substring(start, end);
    }

    test('فتح التطبيق أو العودة للمقدمة لا يُشغّل الخدمة ولا يوقفها', () {
      final body = functionBody(
        mainDart,
        'Future<void> _resumeFloatingOverlay() async {',
      );
      expect(body.contains('overlay.start('), isFalse,
          reason: 'لا بدء تلقائي للخدمة الأمامية عند فتح التطبيق');
      expect(body.contains('overlay.stop('), isFalse,
          reason: 'لا إيقاف تلقائي عند فتح التطبيق');
      // التشغيل بضغط صريح فقط، ومن خلال دالة مستقلة واضحة.
      expect(mainDart.contains('Future<void> startFloatingService() async {'),
          isTrue);
      expect(body.contains('startFloatingService('), isFalse,
          reason: 'دالة المزامنة لا تستدعي التشغيل');
    });

    test('النشاط يرفض بدء الخدمة قبل ظهوره ويُبلّغ بدل الانهيار', () {
      expect(activity.contains('private var overlayResumed'), isTrue);
      expect(activity.contains('override fun onResume'), isTrue);
      expect(activity.contains('override fun onPause'), isTrue);
      expect(activity.contains('activity_not_resumed'), isTrue);
      expect(activity.contains('ZikrOverlayService.STATE_START_FAILED'), isTrue);
      // الوراثة تبقى كما هي لخدمة الصوت.
      expect(activity.contains('class MainActivity : AudioServiceActivity()'),
          isTrue);
    });

    test('فشل startForeground يُنهي الخدمة نفسها بدل قتل التطبيق', () {
      expect(service.contains('private fun ensureForeground(): Boolean'), isTrue);
      expect(service.contains('if (!ensureForeground())'), isTrue);
      expect(service.contains('stopSelf(startId)'), isTrue);
      expect(service.contains('startId'), isTrue);
      // بناء الإشعار داخل try أيضًا: قد يرمي قبل الوصول إلى startForeground.
      expect(service.contains('recordEvent("notification_failed")'), isTrue);
    });

    test('الخدمة لم تعد تُشغّل نفسها من الخلفية', () {
      expect(activity.contains('startForegroundService(intent)'), isTrue);
      expect(service.contains('startForegroundService(intent)'), isFalse,
          reason: 'الخدمة لا تُشغّل نفسها؛ التشغيل من النشاط فقط');
      expect(activity.contains('startForegroundService(intent)'), isTrue);
    });

    test('مسجّل الانهيارات الأصلي موجود ويُعرض في التشخيص', () {
      expect(
        File('android_custom/app/src/main/kotlin/com/flc/azkari/CrashRecorder.kt')
            .existsSync(),
        isTrue,
      );
      expect(activity.contains('CrashRecorder.install(this)'), isTrue);
      expect(activity.contains('"lastCrash"'), isTrue);
      expect(mainDart.contains("diag['lastCrash']"), isTrue);
    });
  });
}
