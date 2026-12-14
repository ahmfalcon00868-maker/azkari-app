import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/services/zikr_overlay_policy.dart';

/// سياسة الذكر العائم: قرارات التشغيل/الإيقاف/طلب الصلاحية + صوت الصلاة.
/// كل حالات الدورة التي طلبها المستخدم ممثلة هنا نصًّا صريحًا:
/// منح → سحب → منح، والعودة من إعدادات النظام، وعدم إظهار صوت أثناء التلاوة.
void main() {
  group('حدود المدة', () {
    test('القيم الشاذة تُقيَّد بلا استثناء', () {
      expect(clampOverlayIntervalMinutes(0), kOverlayMinIntervalMinutes);
      expect(clampOverlayIntervalMinutes(-30), kOverlayMinIntervalMinutes);
      expect(clampOverlayIntervalMinutes(5), 5);
      expect(clampOverlayIntervalMinutes(30), 30);
      expect(clampOverlayIntervalMinutes(60), 60);
      expect(clampOverlayIntervalMinutes(600), kOverlayMaxIntervalMinutes);
    });

    test('الحدود مطابقة لمنطق Kotlin', () {
      expect(kOverlayMinIntervalMinutes, 5);
      expect(kOverlayMaxIntervalMinutes, 60);
    });
  });

  group('قرار المزامنة', () {
    ZikrOverlayAction decide({
      bool enabled = true,
      bool granted = true,
      bool running = false,
      bool requested = false,
    }) =>
        decideOverlayAction(
          enabled: enabled,
          permissionGranted: granted,
          running: running,
          permissionRequested: requested,
        );

    test('مطفأة ومتوقفة ⇒ لا شيء', () {
      expect(decide(enabled: false, running: false),
          ZikrOverlayAction.none);
    });

    test('مطفأة وتعمل ⇒ إيقاف (لإزالة النافذة والإشعار)', () {
      expect(decide(enabled: false, running: true), ZikrOverlayAction.stop);
    });

    test('مفعّلة بلا صلاحية ولم تُطلب بعد ⇒ طلب الصلاحية', () {
      expect(decide(granted: false, requested: false),
          ZikrOverlayAction.requestPermission);
    });

    test('بلا صلاحية وسبق طلبها ⇒ لا نُكرّر الطلب تلقائيًا', () {
      expect(decide(granted: false, requested: true), ZikrOverlayAction.none);
    });

    test('مفعّلة بصلاحية ومتوقفة ⇒ تشغيل', () {
      expect(decide(granted: true, running: false), ZikrOverlayAction.start);
    });

    test('تعمل بالفعل ⇒ لا شيء (لا تشغيل مزدوج ولا ذكر إضافي)', () {
      expect(decide(granted: true, running: true), ZikrOverlayAction.none);
    });

    test('دورة منح ← سحب ← منح ← عودة من الإعدادات', () {
      // منح: تبدأ الخدمة.
      expect(decide(granted: true, running: false), ZikrOverlayAction.start);
      // سحب الصلاحية أثناء العمل: الخدمة تعمل لكن النافذة ستفشل ⇒ نُبلغ.
      expect(decide(granted: false, running: true, requested: true),
          ZikrOverlayAction.none);
      // عودة المستخدم من الإعدادات بعد المنح: تُشغَّل من جديد.
      expect(decide(granted: true, running: false), ZikrOverlayAction.start);
    });
  });

  group('صوت الصلاة على النبي', () {
    test('يُكتشف ذكر الصلاة بعد إزالة التشكيل', () {
      expect(isSalawatZikr('اللهم صل على محمد'), isTrue);
      expect(isSalawatZikr('صلي على الحبيب'), isTrue);
      expect(isSalawatZikr('سبحان الله وبحمده'), isFalse);
    });

    test('أثناء تلاوة القرآن: لا صوت مطلقًا', () {
      expect(
        shouldPlaySalawatSound(zikr: 'اللهم صل على محمد', soundAllowed: false),
        isFalse,
      );
      expect(
        shouldPlaySalawatSound(zikr: 'سبحان الله وبحمده', soundAllowed: false),
        isFalse,
      );
    });

    test('بعد توقف التلاوة: يعود الصوت للذكر المناسب فقط', () {
      expect(
        shouldPlaySalawatSound(zikr: 'اللهم صل على محمد', soundAllowed: true),
        isTrue,
      );
      expect(
        shouldPlaySalawatSound(zikr: 'سبحان الله وبحمده', soundAllowed: true),
        isFalse,
      );
    });
  });

  group('مفتاح حالة الواجهة', () {
    test('الخطأ يسبق كل الحالات', () {
      expect(
        overlayStatusKey(
            enabled: true, permissionGranted: true, running: true, lastError: 'x'),
        'error',
      );
    });

    test('الحالات الأخرى', () {
      expect(
        overlayStatusKey(
            enabled: false, permissionGranted: false, running: false),
        'off',
      );
      expect(
        overlayStatusKey(
            enabled: true, permissionGranted: false, running: false),
        'permission_missing',
      );
      expect(
        overlayStatusKey(enabled: true, permissionGranted: true, running: true),
        'running',
      );
      expect(
        overlayStatusKey(enabled: true, permissionGranted: true, running: false),
        'idle',
      );
    });
  });
}
