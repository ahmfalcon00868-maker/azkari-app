import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/services/volume_button_policy.dart';

void main() {
  bool decide({
    bool pref = true,
    int tab = kTasbihTabIndex,
    bool current = true,
    bool resumed = true,
  }) =>
      shouldCaptureVolumeButtons(
        prefEnabled: pref,
        tabIndex: tab,
        routeIsCurrent: current,
        appResumed: resumed,
      );

  group('اعتراض أزرار الصوت', () {
    test('يُفعَّل في تبويب السبحة فقط عندما يكون الإعداد مفعّلًا', () {
      expect(decide(), isTrue);
    });

    test('لا يُفعَّل إذا أوقفه المستخدم من الإعدادات', () {
      expect(decide(pref: false), isFalse);
    });

    test('لا يُفعَّل في أي تبويب آخر', () {
      for (final tab in [0, 1, 2, 4, 5]) {
        expect(decide(tab: tab), isFalse, reason: 'tab $tab');
      }
    });

    // هذا هو العطل المُبلَّغ عنه: الوصول للسبحة بالتمرير لم يكن يفعّل الاعتراض.
    test('يُفعَّل حتى لو تغيّر التبويب بالتمرير (لا نقر)', () {
      expect(decide(tab: 3), isTrue);
    });

    // شاشة فرعية فوق الشل (قارئ سورة/أدوات) يجب أن تُعيد الصوت الطبيعي.
    test('يُلغى عند فتح شاشة فرعية', () {
      expect(decide(current: false), isFalse);
    });

    test('يُلغى عند خروج التطبيق من المقدمة', () {
      expect(decide(resumed: false), isFalse);
    });

    test('يعود بعد الرجوع من الشاشة الفرعية أو استئناف التطبيق', () {
      expect(decide(current: true, resumed: true), isTrue);
      expect(decide(current: false, resumed: false), isFalse);
    });

    test('كل الشروط لازمة معًا', () {
      expect(decide(pref: false, tab: 3, current: true, resumed: true), isFalse);
      expect(decide(pref: true, tab: 0, current: true, resumed: true), isFalse);
      expect(decide(pref: true, tab: 3, current: true, resumed: false), isFalse);
      expect(decide(pref: true, tab: 3, current: false, resumed: true), isFalse);
    });

    test('ثابت تبويب السبحة = 3 (مطابق لترتيب الواجهة)', () {
      expect(kTasbihTabIndex, 3);
    });
  });
}
