import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/services/search_policy.dart';

void main() {
  group('ترتيب أقسام البحث', () {
    test('الأذكار أولًا ثم الأدعية ثم القرآن', () {
      expect(searchSectionRank(SearchSection.azkar), lessThan(searchSectionRank(SearchSection.duas)));
      expect(searchSectionRank(SearchSection.duas), lessThan(searchSectionRank(SearchSection.quran)));
    });

    test('ترتيب العرض المعلن مطابق للمطلوب', () {
      expect(kSearchSectionOrder, [
        SearchSection.azkar,
        SearchSection.duas,
        SearchSection.quran,
      ]);
    });

    test('فئة الأدعية تُصنَّف أدعية وبقية الفئات أذكارًا', () {
      expect(searchSectionForCategory('supplications'), SearchSection.duas);
      for (final c in ['morning', 'evening', 'sleep', 'wakeup', 'prayer', 'daily']) {
        expect(searchSectionForCategory(c), SearchSection.azkar, reason: c);
      }
    });

    test('ترتيب قائمة نتائج مختلطة يضع الأذكار أولًا ثم الأدعية ثم القرآن', () {
      final mixed = <(SearchSection, String)>[
        (SearchSection.quran, 'الفاتحة'),
        (SearchSection.duas, 'دعاء'),
        (SearchSection.azkar, 'سبحان الله'),
        (SearchSection.quran, 'آية الكرسي'),
      ];
      mixed.sort((a, b) => searchSectionRank(a.$1).compareTo(searchSectionRank(b.$1)));
      expect(mixed.map((e) => e.$1).toList(), [
        SearchSection.azkar,
        SearchSection.duas,
        SearchSection.quran,
        SearchSection.quran,
      ]);
    });
  });
}
