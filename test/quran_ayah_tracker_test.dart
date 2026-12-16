import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/quran_ayah_tracker.dart';

/// ساعة قابلة للتحكم حتى تكون نافذة الاستقرار بعد القفزة حتمية في الاختبار.
class _FakeClock {
  DateTime now = DateTime(2026, 1, 1, 12);
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

void main() {
  late _FakeClock clock;
  late AyahTracker tracker;

  setUp(() {
    clock = _FakeClock();
    tracker = AyahTracker(clock: clock.call);
  });

  /// سورة من ٧ آيات: mapping الفهرس ← رقم الآية داخل السورة.
  List<int> nums(int from, int count) =>
      List<int>.generate(count, (i) => from + i);

  group('هوية الآية — الفهرس ← numberInSurah', () {
    test('تشغيل من أول السورة: كل حدث يعطي رقم الآية الصحيح', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 10));
      expect(tracker.activeAyahNumber, 1);

      for (var i = 1; i < 10; i++) {
        expect(
          tracker.accept(session.id, i, surah: 2),
          isTrue,
          reason: 'الحدث $i يجب أن يُقبل',
        );
        expect(tracker.activeAyahNumber, i + 1,
            reason: 'الفهرس $i = الآية ${i + 1}');
      }
    });

    test('التشغيل من موضع محدد: الفهرس صفر يعني الآية التي بدأنا منها', () {
      // بدأنا من الآية ٥، فقائمة المصدر تبدأ بها.
      final session = tracker.begin(
        surah: 2,
        ayahNumbers: nums(5, 6), // 5..10
      );
      expect(tracker.activeAyahNumber, 5);
      // الفهرس صفر هو الموضع الذي بدأنا منه: مكرر ولا يغيّر شيئًا.
      expect(tracker.accept(session.id, 0, surah: 2), isFalse);
      expect(tracker.activeAyahNumber, 5);
      expect(tracker.accept(session.id, 1, surah: 2), isTrue);
      expect(tracker.activeAyahNumber, 6);
    });

    test('آية واحدة (تشغيل مفرد): يبقى الرقم ثابتًا', () {
      final session = tracker.begin(surah: 112, ayahNumbers: [2]);
      expect(tracker.activeSourceIndex, 0);
      expect(tracker.activeAyahNumber, 2);
      expect(tracker.accept(session.id, 0, surah: 112),
          isFalse, reason: 'مكرر ولا يغيّر شيئًا');
      expect(tracker.activeAyahNumber, 2);
    });

    test('رقم الآية داخل السورة ≠ رقمها في المصحف: لا خلط', () {
      // سورة البقرة تبدأ من الآية 1 داخل السورة رغم أن رقمها في المصحف 8.
      final session = tracker.begin(surah: 2, ayahNumbers: [1, 2, 3]);
      tracker.accept(session.id, 2, surah: 2);
      expect(tracker.activeAyahNumber, 3, reason: 'الثالثة داخل السورة');
    });
  });

  group('الأحداث القديمة والجلسات', () {
    test('حدث متأخر من الجلسة السابقة يُرفض', () {
      final first = tracker.begin(surah: 2, ayahNumbers: nums(1, 10));
      tracker.accept(first.id, 3, surah: 2);
      expect(tracker.activeAyahNumber, 4);

      final second = tracker.begin(surah: 3, ayahNumbers: nums(1, 10));
      expect(tracker.activeAyahNumber, 1);

      // حدث يصل متأخرًا من التشغيل القديم.
      expect(tracker.accept(first.id, 5, surah: 2), isFalse);
      expect(tracker.activeAyahNumber, 1,
          reason: 'لا يُسحب المؤشر إلى تشغيل انتهى');
      expect(tracker.session!.id, second.id);
    });

    test('حدث بسورة مختلفة يُرفض حتى لو طابق معرّف الجلسة', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 10));
      expect(tracker.accept(session.id, 2, surah: 3), isFalse);
      expect(tracker.activeAyahNumber, 1);
    });

    test('حدث بفهرس خارج حدود الجلسة يُرفض', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 3));
      expect(tracker.accept(session.id, 3, surah: 2), isFalse);
      expect(tracker.accept(session.id, -1, surah: 2), isFalse);
      expect(tracker.activeAyahNumber, 1);
    });

    test('التبديل السريع بين السور: كل جلسة تعزل أحداث الأخرى', () {
      final s1 = tracker.begin(surah: 1, ayahNumbers: nums(1, 7));
      final s2 = tracker.begin(surah: 2, ayahNumbers: nums(1, 286));
      final s3 = tracker.begin(surah: 3, ayahNumbers: nums(1, 200));

      expect(tracker.accept(s3.id, 4, surah: 3), isTrue);
      expect(tracker.activeAyahNumber, 5);
      // أحداث ١ و٢ متأخرة.
      expect(tracker.accept(s1.id, 1, surah: 1), isFalse);
      expect(tracker.accept(s2.id, 100, surah: 2), isFalse);
      expect(tracker.activeAyahNumber, 5);
      expect(tracker.activeSurah, 3);
    });

    test('الإيقاف يُبطل التتبّع: لا حدث بعده يُقبل', () {
      final session = tracker.begin(surah: 36, ayahNumbers: nums(1, 83));
      tracker.accept(session.id, 10, surah: 36);
      tracker.cancel();
      expect(tracker.isTracking, isFalse);
      expect(tracker.activeAyahNumber, isNull);
      expect(tracker.accept(session.id, 11, surah: 36), isFalse);
      expect(tracker.evaluate(session.id, 11, surah: 36),
          AyahEventRejection.noSession);
    });

    test('الاستكمال بعد الإيقاف يبدأ جلسة جديدة من الموضع الصحيح', () {
      final first = tracker.begin(surah: 36, ayahNumbers: nums(1, 83));
      tracker.accept(first.id, 9, surah: 36);
      final resumeAt = tracker.activeAyahNumber!; // 10
      tracker.cancel();
      final second = tracker.begin(
        surah: 36,
        ayahNumbers: nums(resumeAt, 83 - resumeAt + 1),
      );
      expect(tracker.activeAyahNumber, resumeAt);
      expect(tracker.accept(second.id, 1, surah: 36), isTrue);
      expect(tracker.activeAyahNumber, resumeAt + 1);
      expect(tracker.accept(first.id, 2, surah: 36), isFalse);
    });
  });

  group('القفز والقفز المضاد', () {
    test('بعد القفزة لا يُسحب المؤشر بحدث قديم داخل النافذة', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 20));
      tracker.accept(session.id, 3, surah: 2);
      tracker.expectIndex(10);
      expect(tracker.activeAyahNumber, 11);

      // حدث متأخر للآية الرابعة (فهرس ٣) يصل بعد القفزة.
      expect(tracker.accept(session.id, 3, surah: 2), isFalse);
      expect(tracker.evaluate(session.id, 3, surah: 2),
          AyahEventRejection.settlingAfterJump);
      expect(tracker.activeAyahNumber, 11);
    });

    test('هدف القفزة نفسه يُقبل فورًا', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 20));
      tracker.expectIndex(10);
      expect(tracker.accept(session.id, 10, surah: 2), isTrue);
      expect(tracker.activeAyahNumber, 11);
    });

    test('بعد انتهاء نافذة الاستقرار يعود التتبّع طبيعيًا', () {
      final session = tracker.begin(surah: 2, ayahNumbers: nums(1, 20));
      tracker.expectIndex(10);
      clock.advance(const Duration(seconds: 2));
      expect(tracker.accept(session.id, 11, surah: 2), isTrue);
      expect(tracker.activeAyahNumber, 12);
    });
  });

  group('التكرار والتمرير', () {
    test('تكرار آية واحدة: الحدث المكرر لا يُحدث قفزة أو وميضًا مزدوجًا', () {
      final session = tracker.begin(surah: 1, ayahNumbers: [5]);
      expect(tracker.accept(session.id, 0, surah: 1), isFalse);
      expect(tracker.evaluate(session.id, 0, surah: 1),
          AyahEventRejection.duplicate);
      expect(tracker.activeAyahNumber, 5);
    });

    test('تكرار السورة (قفزة للأول) يثبّت المؤشر على الآية الأولى', () {
      final session = tracker.begin(surah: 67, ayahNumbers: nums(1, 30));
      tracker.accept(session.id, 17, surah: 67);
      tracker.expectIndex(0);
      expect(tracker.activeAyahNumber, 1);
      expect(tracker.accept(session.id, 0, surah: 67), isTrue);
      expect(tracker.activeAyahNumber, 1);
    });

    test('التمرير اليدوي لا يغيّر المؤشر: لا شيء خارج المشغّل يكتب عليه', () {
      final session = tracker.begin(surah: 18, ayahNumbers: nums(1, 110));
      tracker.accept(session.id, 5, surah: 18);
      final before = tracker.activeAyahNumber;
      // التمرير لا يستدعي أي دالة في المتتبِّع؛ المؤشر يبقى كما هو.
      expect(tracker.activeAyahNumber, before);
      expect(tracker.accept(session.id, 6, surah: 18), isTrue);
      expect(tracker.activeAyahNumber, before! + 1);
    });

    test('المؤشر وزر الانتقال يشتركان في نفس المصدر: activeAyahNumber', () {
      final session = tracker.begin(surah: 55, ayahNumbers: nums(1, 78));
      tracker.accept(session.id, 30, surah: 55);
      // ما يعرضه المؤشر هو بالضبط ما يستخدمه زر الانتقال.
      expect(tracker.activeAyahNumber, session.ayahNumbers[30]);
      expect(tracker.activeSourceIndex, 30);
    });
  });
}
