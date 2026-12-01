import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/data/azkar_data.dart';
import 'package:azkari/services/daily_task_completion.dart';

ZikrItem zikr({
  int id = 1,
  String category = 'morning',
  int target = 3,
  int count = 0,
}) =>
    ZikrItem(
      id: id,
      category: category,
      categoryLabel: 'أذكار الصباح',
      text: 'ذكر',
      source: 'المصدر',
      target: target,
      count: count,
    );

void main() {
  group('F13 — خريطة فئة الأذكار إلى مفتاح العادة', () {
    test('الصباح والمساء والنوم مربوطة بالمفاتيح الموجودة فعلًا', () {
      expect(DailyTaskCompletion.flagKeyFor('morning'), 'taskMorningDone');
      expect(DailyTaskCompletion.flagKeyFor('evening'), 'taskEveningDone');
      expect(DailyTaskCompletion.flagKeyFor('sleep'), 'taskSleepDone');
    });

    test('المفاتيح الثلاثة هي نفسها التي يقرأها/يكتبها التطبيق', () {
      expect(
        DailyTaskCompletion.flagByCategory.values.toSet(),
        <String>{'taskMorningDone', 'taskEveningDone', 'taskSleepDone'},
      );
    });

    test('الفئات بلا صف عادة تُرجع null (لا تخترع مفتاحًا)', () {
      expect(DailyTaskCompletion.flagKeyFor('prayer'), isNull);
      expect(DailyTaskCompletion.flagKeyFor('wakeup'), isNull);
      expect(DailyTaskCompletion.flagKeyFor('daily'), isNull);
      expect(DailyTaskCompletion.flagKeyFor(''), isNull);
    });

    test('تجاهل حالة الأحرف والمسافات الزائدة', () {
      expect(DailyTaskCompletion.flagKeyFor(' Morning '), 'taskMorningDone');
      expect(DailyTaskCompletion.flagKeyFor('SLEEP'), 'taskSleepDone');
    });
  });

  group('F13 — شرط «الاكتمال» الحقيقي', () {
    test('لا اكتمال لقائمة فارغة (لا إنجاز بمجرد فتح فئة)', () {
      expect(DailyTaskCompletion.isCategoryComplete(<ZikrItem>[]), isFalse);
    });

    test('جزئيًا: ذكر واحد ناقص ⇒ ليس اكتمالًا', () {
      final items = <ZikrItem>[
        zikr(id: 1, target: 1, count: 1),
        zikr(id: 2, target: 3, count: 2),
      ];
      expect(DailyTaskCompletion.isCategoryComplete(items), isFalse);
    });

    test('كل الأذكار بلغت هدفها ⇒ اكتمال', () {
      final items = <ZikrItem>[
        zikr(id: 1, target: 1, count: 1),
        zikr(id: 2, target: 3, count: 3),
        zikr(id: 3, target: 7, count: 9), // تجاوز الهدف لا يضر
      ];
      expect(DailyTaskCompletion.isCategoryComplete(items), isTrue);
    });
  });

  group('F13 — منع التكرار داخل اليوم', () {
    test('أول اكتمال يُسجَّل', () {
      expect(
        DailyTaskCompletion.shouldRecord(allDone: true, alreadyRecorded: false),
        isTrue,
      );
    });

    test('اكتمال ثانٍ في نفس اليوم لا يُسجَّل مرة أخرى', () {
      expect(
        DailyTaskCompletion.shouldRecord(allDone: true, alreadyRecorded: true),
        isFalse,
      );
    });

    test('بدون اكتمال لا يُسجَّل شيء حتى لو العلامة فارغة', () {
      expect(
        DailyTaskCompletion.shouldRecord(allDone: false, alreadyRecorded: false),
        isFalse,
      );
    });
  });
}
