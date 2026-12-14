import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس توصيل: تقدم تنزيل حقيقي في شاشة التلاوة + إدارة تنزيلات واضحة،
/// وحذف مقيّد بسورة/قارئ واحد بلا أي حذف تلقائي.
void main() {
  late String reader;
  late String manager;
  late String indexService;

  setUpAll(() {
    reader = File('lib/screens/quran_screen.dart').readAsStringSync();
    manager =
        File('lib/screens/quran_downloads_manager_screen.dart').readAsStringSync();
    indexService =
        File('lib/services/quran_download_index.dart').readAsStringSync();
  });

  group('تقدم التنزيل في شاشة التلاوة', () {
    test('دائرة حتمية بقيمة حقيقية ونسبة أسفلها', () {
      expect(reader.contains('_SurahDownloadProgressBadge'), isTrue);
      expect(reader.contains('value: progress.value'), isTrue);
      expect(reader.contains("'\$percent%'"), isTrue);
      expect(
        reader.contains('if (_downloadProgress != null)'),
        isTrue,
        reason: 'الدائرة تظهر أسفل زر التنزيل فقط أثناء/بعد المحاولة',
      );
    });

    test('النسبة من عدّ الملفات المتحقَّق منها لا من مؤقت', () {
      expect(
        reader.contains(
            'final saved = await file.exists() &&\n            await file.length() >= QuranDownloads.kMinUsableBytes;'),
        isTrue,
      );
      expect(reader.contains('progress.markDone(numInSurah)'), isTrue);
      expect(reader.contains('SurahDownloadProgress(totalAyahs: _ayahs.length)'),
          isTrue);
      // لا مؤقت تقديري ولا نسبة مصطنعة.
      expect(RegExp(r'percent\s*=\s*\d').hasMatch(reader), isFalse);
    });

    test('لا 100% ولا اكتمال إلا بعد نجاح كل الآيات', () {
      expect(reader.contains('if (mounted && progress.isComplete)'), isTrue);
      expect(reader.contains('throw Exception(\'HTTP \${res.statusCode}\')'), isTrue,
          reason: 'فشل أي آية يُسقط المحاولة فلا تكتمل');
    });

    test('قفل يمنع تنزيلين متعارضين لنفس السورة والقارئ', () {
      expect(reader.contains('QuranDownloadLock.tryAcquire(reciterId, surahNumber)'),
          isTrue);
      expect(reader.contains('QuranDownloadLock.release(reciterId, surahNumber)'),
          isTrue);
    });

    test('شاشة التلاوة لا تحذف أي ملف', () {
      expect(RegExp(r'\.delete\(').hasMatch(reader), isFalse);
    });
  });

  group('إدارة التنزيلات', () {
    test('الحالة من الملفات الفعلية بنفس جدول الأعداد', () {
      expect(manager.contains('QuranDownloadIndex.scan'), isTrue);
      expect(manager.contains('kQuranAyahCounts'), isTrue);
    });

    test('عرض القراء والسور والحجم', () {
      expect(manager.contains('recitersWithDownloads'), isTrue);
      expect(manager.contains('surahsWithFiles'), isTrue);
      expect(manager.contains('formatBytes('), isTrue);
      expect(manager.contains('completeSurahCount'), isTrue);
    });

    test('حذف بتأكيد ثم إعادة مسح فورية', () {
      expect(manager.contains("ValueKey('confirm-delete-surah')"), isTrue);
      expect(manager.contains('await showDialog<bool>'), isTrue);
      expect(manager.contains('QuranDownloads.deleteSurahFiles'), isTrue);
      final callAt = manager.indexOf('QuranDownloads.deleteSurahFiles');
      final reloadAt = manager.indexOf('await _reload();', callAt);
      expect(reloadAt, greaterThan(callAt), reason: 'إعادة المسح بعد الحذف');
      expect(manager.contains('widget.onChanged?.call();'), isTrue);
    });

    test('الوصول من شاشة القرآن لا من شاشة التلاوة', () {
      expect(reader.contains("ValueKey('open-downloads-manager')"), isTrue);
      expect(reader.contains('QuranDownloadsManagerScreen('), isTrue);
      // الزر مُضاف قبل زر تحميل الجميع داخل AppBar الشاشة الرئيسية.
      final home = reader.indexOf('class _QuranHomeScreenState');
      final readerClass = reader.indexOf('class _SurahReaderScreenState');
      final managerBtn = reader.indexOf("ValueKey('open-downloads-manager')");
      expect(managerBtn, greaterThan(home));
      expect(managerBtn, lessThan(readerClass));
    });

    test('الحذف في الخدمة مقيّد بالبادئة الصحيحة ولا حذف آخر', () {
      expect(indexService.contains('surahFilePattern'), isTrue);
      expect(
        RegExp(r'\.delete\(').allMatches(indexService).length,
        1,
        reason: 'موضع حذف واحد فقط في الخدمة (بعد التأكد من مطابقة الاسم)',
      );
      expect(indexService.contains('QuranDeleteReport'), isTrue);
    });
  });

  group('الصلاة على النبي أثناء التلاوة', () {
    test('لا صوت للذكر أثناء التلاوة، والتلاوة لا تُلمس', () {
      final main = File('lib/main.dart').readAsStringSync();
      expect(main.contains('QuranPlaybackGate.reminderSoundAllowed'), isTrue);
      expect(main.contains('services/quran_playback_gate.dart'), isTrue);
    });
  });
}
