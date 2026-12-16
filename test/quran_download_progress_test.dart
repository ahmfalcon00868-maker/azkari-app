import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/quran_download_progress.dart';

void main() {
  group('نسبة تقدم التنزيل', () {
    test('تبدأ من 0% ولا تكتمل قبل كل الآيات', () {
      final p = SurahDownloadProgress(totalAyahs: 4);
      expect(p.percent, 0);
      expect(p.isComplete, isFalse);
      expect(p.missingAyahs, [1, 2, 3, 4]);
    });

    test('تتدرج مع كل آية محفوظة فعلًا', () {
      final p = SurahDownloadProgress(totalAyahs: 4);
      expect(p.markDone(1), isTrue);
      expect(p.percent, 25);
      expect(p.markDone(2), isTrue);
      expect(p.percent, 50);
      expect(p.markDone(3), isTrue);
      expect(p.percent, 75);
      expect(p.isComplete, isFalse);
      expect(p.markDone(4), isTrue);
      expect(p.percent, 100);
      expect(p.isComplete, isTrue);
    });

    test('النسبة تُقرَّب لأسفل: 1 من 3 = 33% و2 من 3 = 66% (لا 100 قبل الاكتمال)', () {
      final p = SurahDownloadProgress(totalAyahs: 3);
      p.markDone(1);
      expect(p.percent, 33);
      p.markDone(2);
      expect(p.percent, 66);
      expect(p.isComplete, isFalse);
      p.markDone(3);
      expect(p.percent, 100);
    });

    test('الآية الواحدة لا تُحتسب مرتين (استكمال تنزيل متوقف)', () {
      final p = SurahDownloadProgress(totalAyahs: 5);
      expect(p.markDone(1), isTrue);
      expect(p.markDone(1), isFalse, reason: 'مكررة لا تضاعف العدّ');
      expect(p.doneAyahs, 1);
      expect(p.percent, 20);
    });

    test('استكمال تنزيل سابق: الموجود يُحتسب ثم يُكمل الباقي بدقة', () {
      final p = SurahDownloadProgress(totalAyahs: 10);
      for (var a = 1; a <= 6; a++) {
        p.markDone(a); // ملفات كانت موجودة سابقًا
      }
      expect(p.percent, 60);
      expect(p.missingAyahs, [7, 8, 9, 10]);
      p.markDone(7);
      expect(p.percent, 70);
      expect(p.isComplete, isFalse);
    });

    test('انقطاع أثناء التنزيل: لا 100% ولا اكتمال', () {
      final p = SurahDownloadProgress(totalAyahs: 286);
      for (var a = 1; a <= 120; a++) {
        p.markDone(a);
      }
      expect(p.isComplete, isFalse);
      expect(p.percent, lessThan(100));
      expect(p.percent, 41); // 120/286
      expect(p.missingAyahs.length, 286 - 120);
    });

    test('سورة بلا آيات: 0% وليست مكتملة', () {
      final p = SurahDownloadProgress(totalAyahs: 0);
      expect(p.value, 0.0);
      expect(p.percent, 0);
      expect(p.isComplete, isFalse);
    });
  });

  group('قفل التنزيل', () {
    tearDown(QuranDownloadLock.resetForTests);

    test('لا تنزيلان متعارضان لنفس السورة والقارئ', () {
      expect(QuranDownloadLock.tryAcquire('ar.alafasy', 2), isTrue);
      expect(QuranDownloadLock.tryAcquire('ar.alafasy', 2), isFalse);
      expect(QuranDownloadLock.isBusy('ar.alafasy', 2), isTrue);
      QuranDownloadLock.release('ar.alafasy', 2);
      expect(QuranDownloadLock.isBusy('ar.alafasy', 2), isFalse);
      expect(QuranDownloadLock.tryAcquire('ar.alafasy', 2), isTrue);
    });

    test('قارئ آخر أو سورة أخرى لا يتعارضان', () {
      expect(QuranDownloadLock.tryAcquire('ar.alafasy', 2), isTrue);
      expect(QuranDownloadLock.tryAcquire('ar.alafasy', 3), isTrue);
      expect(QuranDownloadLock.tryAcquire('ar.hudhaify', 2), isTrue);
    });
  });

  group('تنسيق الأحجام', () {
    test('وحدات مفهومة للعرض', () {
      expect(formatBytes(0), '0 KB');
      expect(formatBytes(512), '512 B');
      expect(formatBytes(2048), '2.0 KB');
      expect(formatBytes(1024 * 1024 * 5), '5.0 MB');
      expect(formatBytes(1024 * 1024 * 1024 * 2), '2.00 GB');
    });
  });
}
