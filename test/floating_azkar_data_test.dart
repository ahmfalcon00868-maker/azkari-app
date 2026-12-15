import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/data/floating_azkar_data.dart';

/// حراسة قاعدة أذكار الذكر العائم: توثيق كل نص، وتمييز القرآن عن الحديث،
/// وتنوع حقيقي في التصنيفات، وعدم تكرار النصوص.
void main() {
  final db = kFloatingZikrDatabase;

  group('اتساع القاعدة وتنوعها', () {
    test('عدد الأذكار كبير وموسّع', () {
      expect(db.length, greaterThanOrEqualTo(90));
    });

    test('عدة تصنيفات، وكل تصنيف ممتلئ فعليًا', () {
      final byCategory = <String, int>{};
      for (final z in db) {
        byCategory[z.category] = (byCategory[z.category] ?? 0) + 1;
      }
      expect(byCategory.length, greaterThanOrEqualTo(8));
      for (final entry in byCategory.entries) {
        expect(entry.value, greaterThanOrEqualTo(4),
            reason: 'التصنيف ${entry.key} قليل جدًا فلا يتحقق التوزيع');
      }
    });

    test('القرآن والحديث مميّزان وبعدد كافٍ', () {
      final quran = db.where((z) => z.kind == FloatingZikrKind.quran).toList();
      final hadith = db.where((z) => z.kind == FloatingZikrKind.hadith).toList();
      expect(quran.length, greaterThanOrEqualTo(25));
      expect(hadith.length, greaterThanOrEqualTo(60));
      for (final z in quran) {
        expect(z.source.startsWith('القرآن الكريم'), isTrue,
            reason: 'آية بلا نسبة صريحة للقرآن: ${z.text}');
        expect(z.source.contains(':'), isTrue,
            reason: 'آية بلا سورة/آية: ${z.text}');
        expect(z.category, FloatingZikrCategory.quran);
      }
      for (final z in hadith) {
        expect(z.source.startsWith('القرآن الكريم'), isFalse,
            reason: 'حديث منسوب للقرآن: ${z.text}');
      }
    });
  });

  group('سلامة التوثيق', () {
    test('كل ذكر له نص ومصدر غير فارغين', () {
      for (final z in db) {
        expect(z.text.trim(), isNotEmpty);
        expect(z.source.trim(), isNotEmpty, reason: 'ذكر بلا مصدر: ${z.text}');
      }
    });

    test('كل حديث مبيَّن الدرجة (صحيح/حسن) أو في الصحيحين', () {
      // الصحيحان (البخاري ومسلم) صحيحان بذاتهما، فذكرهما كافٍ لبيان الدرجة.
      for (final z in db.where((z) => z.kind == FloatingZikrKind.hadith)) {
        final ok = z.source.contains('صحيح') ||
            z.source.contains('حسن') ||
            z.source.contains('متفق عليه') ||
            z.source.contains('رواه البخاري') ||
            z.source.contains('رواه مسلم');
        expect(ok, isTrue, reason: 'بلا درجة: ${z.text} — ${z.source}');
      }
    });

    test('لا نص مكرر ولا شبه مكرر (بعد إزالة التشكيل)', () {
      String normalize(String input) => input
          .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final seen = <String, String>{};
      for (final z in db) {
        final key = normalize(z.text);
        expect(seen.containsKey(key), isFalse,
            reason: 'تكرار: "${z.text}" و"${seen[key]}"');
        seen[key] = z.text;
      }
    });

    test('لا يوجد نص فارغ أو يحتوي محارف الترميز أو أسطرًا جديدة', () {
      for (final z in db) {
        expect(z.text.contains('\n'), isFalse);
        expect(z.text.contains('\u001E'), isFalse);
        expect(z.text.contains('\u001F'), isFalse);
        expect(z.text.length, lessThanOrEqualTo(320),
            reason: 'نص أطول من أن يظهر في ثلاث أسطر: ${z.text}');
      }
    });
  });

  group('شكل الإرسال إلى الخدمة', () {
    test('كل عنصر يرسل المفاتيح الثلاثة كما هي', () {
      for (final z in db) {
        final map = z.toChannelMap();
        expect(map.keys.toSet(), {'text', 'source', 'category'});
        expect(map['text'], z.text);
        expect(map['source'], z.source);
        expect(map['category'], z.category);
      }
    });

    test('قائمة القناة بنفس الترتيب والعدد', () {
      final items = floatingZikrChannelItems();
      expect(items.length, db.length);
      expect(items.first['text'], db.first.text);
      expect(items.last['text'], db.last.text);
    });
  });
}
