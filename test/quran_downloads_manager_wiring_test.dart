import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس توصيل: التنزيل يجري في محرّك مشترك مستقل عن الشاشة، والحالة تظهر
/// بالتساوي في شاشة التلاوة ومدير التنزيلات، والحذف مقيّد بسورة/قارئ واحد.
void main() {
  late String reader;
  late String manager;
  late String indexService;
  late String engine;

  setUpAll(() {
    reader = File('lib/screens/quran_screen.dart').readAsStringSync();
    manager =
        File('lib/screens/quran_downloads_manager_screen.dart').readAsStringSync();
    indexService =
        File('lib/services/quran_download_index.dart').readAsStringSync();
    engine = File('lib/services/quran_download_engine.dart').readAsStringSync();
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

    test('شاشة التلاوة تعتمد المحرّك المشترك بلا حلقة تنزيل خاصة', () {
      expect(reader.contains('engine.startOrResume('), isTrue);
      expect(reader.contains('QuranDownloadEngine.instance'), isTrue);
      expect(reader.contains('urlFor: _ayahAudioUrl'), isTrue);
      expect(reader.contains('QuranDownloadStatus.completed'), isTrue,
          reason: 'الشارة تتبع حالة المحرّك نفسها');
      expect(
        reader.contains(
            'QuranDownloadEngine.instance.addListener(_onDownloadEngineChanged)'),
        isTrue,
      );
      expect(
        reader.contains('QuranDownloadsManagerScreen('),
        isTrue,
        reason: 'مدير التنزيلات متاح من الشاشة الرئيسية للقرآن',
      );
      // لم تبق فصول تنزيل/كتابة ملفات داخل الشاشة.
      expect(reader.contains('final saved = await file.exists()'), isFalse);
    });

    test('النسبة من عدّ الآيات المتحقَّق منها لا من مؤقت', () {
      expect(engine.contains('task.progress.markDone(ayah)'), isTrue);
      expect(
        engine.contains(
            'await file.length() >= QuranDownloads.kMinUsableBytes'),
        isTrue,
        reason: 'الملف المبتور لا يُحتسب',
      );
      // لا نسبة مصطنعة ولا مؤقت تقديري.
      expect(RegExp(r'percent\s*=\s*\d').hasMatch(reader), isFalse);
      expect(RegExp(r'percent\s*=\s*\d').hasMatch(engine), isFalse);
    });

    test('لا 100% ولا اكتمال إلا بعد سلامة كل الآيات', () {
      expect(engine.contains('} else if (task.progress.isComplete) {'), isTrue);
      expect(
        engine.contains('bytes.length < QuranDownloads.kMinUsableBytes'),
        isTrue,
        reason: 'ملف صغير/تالف من المصدر يُسقط المحاولة',
      );
      expect(
        engine.contains('if (task.status == QuranDownloadStatus.completed) {'),
        isTrue,
        reason: 'سقوط ملف يجعل الحالة غير مكتملة عند إعادة المسح',
      );
    });

    test('قفل يمنع تنزيلين متعارضين لنفس السورة والقارئ', () {
      expect(
        engine.contains('QuranDownloadLock.tryAcquire(task.reciterId, task.surah)'),
        isTrue,
      );
      expect(
        engine.contains('QuranDownloadLock.release(task.reciterId, task.surah)'),
        isTrue,
      );
      expect(
        engine.contains("final existing = _tasks[key];"),
        isTrue,
        reason: 'نفس (قارئ، سورة) لا يحصل على مهمتين',
      );
    });

    test('شاشة التلاوة لا تحذف أي ملف', () {
      expect(RegExp(r'\.delete\(').hasMatch(reader), isFalse);
    });

    test('فتح السورة لا يشغّل ولا ينزّل تلقائيًا', () {
      expect(reader.contains('this.startPlayback = false'), isTrue);
      expect(reader.contains('if (widget.startPlayback)'), isTrue);
      final managerBtn = reader.indexOf("ValueKey('open-downloads-manager')");
      final openBlock = reader.substring(managerBtn, managerBtn + 700);
      expect(openBlock.contains('_downloadSurahAudio'), isFalse);
      expect(openBlock.contains('startPlayback'), isFalse);
    });
  });

  group('محرّك التنزيل (الاستمرار والتحكم)', () {
    test('التنزيل مستقل عن الشاشة ويكمل عند مغادرتها', () {
      expect(engine.contains('class QuranDownloadEngine extends ChangeNotifier'),
          isTrue);
      expect(engine.contains('static QuranDownloadEngine instance'), isTrue);
      // لا أي مرجع لواجهة/شاشة في المحرّك.
      expect(engine.contains('Widget'), isFalse);
      expect(engine.contains('BuildContext'), isFalse);
    });

    test('الإيقاف المؤقت لا يحذف، والاستئناف يكمل المفقود', () {
      expect(engine.contains('void pause('), isTrue);
      expect(engine.contains('void pauseAll()'), isTrue);
      expect(engine.contains('void resumeAll('), isTrue);
      expect(RegExp(r'\.delete\(').hasMatch(engine), isFalse,
          reason: 'المحرّك لا يحذف ملفات أثناء الإيقاف أو الاستئناف');
      expect(
        engine.contains('final valid = await file.exists() &&'),
        isTrue,
        reason: 'الموجود السليم يُتخطى فلا يُعاد تحميله',
      );
    });

    test('حالة محفوظة بين التشغيلات وليست دليل اكتمال', () {
      expect(engine.contains('String exportJson()'), isTrue);
      expect(engine.contains('void restoreFromJson('), isTrue);
      expect(engine.contains('future.refreshFromDisk'), isFalse);
      // المهمة المستعادة تُقرأ كـ«متوقفة» لا كـ«مكتملة» (السجل ليس دليلًا).
      final fromJsonAt = engine.indexOf('static QuranDownloadTask? fromJson(');
      final fromJsonBody = engine.substring(
          fromJsonAt, engine.indexOf('/// دالة تنزيل بايتات آية', fromJsonAt));
      expect(fromJsonBody.contains('QuranDownloadStatus.paused'), isTrue);
      expect(fromJsonBody.contains('QuranDownloadStatus.completed'), isFalse,
          reason: 'لا تُستعاد مهمة على أنها مكتملة من سجل محفوظ');
      expect(engine.contains('Future<void> refreshFromDisk('), isTrue);
    });

    test('كتابة ذرية: لا يُحتسب ملف نصف مكتوب', () {
      expect(engine.contains(".part"), isTrue);
      expect(engine.contains('await part.rename(task.pathFor(ayah))'), isTrue);
    });
  });

  group('إدارة التنزيلات', () {
    test('الحالة من الملفات الفعلية بنفس جدول الأعداد', () {
      expect(manager.contains('QuranDownloadIndex.scan'), isTrue);
      expect(manager.contains('kQuranAyahCounts'), isTrue);
      expect(manager.contains('refreshFromDisk(task, notify: false)'), isTrue);
    });

    test('عرض القراء والسور والحجم والنسبة وحالة واضحة', () {
      expect(manager.contains('recitersWithDownloads'), isTrue);
      expect(manager.contains('surahsWithFiles'), isTrue);
      expect(manager.contains('formatBytes('), isTrue);
      expect(manager.contains('سورة مكتملة'), isTrue);
      expect(manager.contains('CircularProgressIndicator('), isTrue);
      expect(manager.contains("'\$done / \$total"), isTrue,
          reason: '120 / 286 آية');
      expect(manager.contains('جارٍ التنزيل'), isTrue);
      expect(manager.contains('متوقف مؤقتًا'), isTrue);
      expect(manager.contains('مكتمل ✓'), isTrue);
    });

    test('أزرار التحكم لكل سورة + إيقاف/استئناف الكل', () {
      expect(manager.contains("ValueKey('pause-surah-"), isTrue);
      expect(manager.contains("ValueKey('resume-surah-"), isTrue);
      expect(manager.contains("ValueKey('pause-all-downloads')"), isTrue);
      expect(manager.contains("ValueKey('resume-all-downloads')"), isTrue);
      expect(manager.contains("ValueKey('menu-surah-"), isTrue);
    });

    test('النقر القصير يفتح السورة بلا تشغيل، والضغط المطول يفتح القائمة', () {
      expect(manager.contains('onTap: () => _openSurah(reciterId, surah)'),
          isTrue);
      expect(manager.contains('onLongPress: () => _showSurahMenu(reciterId, surah)'),
          isTrue);
      final openAt = manager.indexOf('Future<void> _openSurah(');
      final openBody = manager.substring(openAt, openAt + 1600);
      expect(openBody.contains('startPlayback: startPlayback'), isTrue);
      expect(openBody.contains('_startDownload'), isFalse,
          reason: 'فتح السورة لا يبدأ تنزيلًا');
    });

    test('قائمة الضغط المطول تعرض الخيارات حسب الحالة بلا تكرار', () {
      expect(manager.contains("ValueKey('menu-play-now')"), isTrue);
      expect(manager.contains("ValueKey('menu-download-now')"), isTrue);
      expect(manager.contains("ValueKey('menu-pause')"), isTrue);
      expect(manager.contains("ValueKey('menu-resume')"), isTrue);
      expect(manager.contains("ValueKey('menu-retry')"), isTrue);
      expect(manager.contains("ValueKey('menu-verify')"), isTrue);
      expect(manager.contains("ValueKey('menu-info')"), isTrue);
      expect(manager.contains("ValueKey('menu-delete')"), isTrue);
      // منيو الحذف يظهر فقط عند وجود ملفات، والتنزيل يختفي عند الاكتمال.
      expect(manager.contains('if (!complete)'), isTrue);
      expect(manager.contains('if (running)'), isTrue);
      // لا تكرار: النسبة والحالة على البطاقة، والقائمة بلا نسبة.
      final menuAt = manager.indexOf('Future<void> _showSurahMenu(');
      final menuEnd = manager.indexOf('Future<void> _openSurah(', menuAt);
      final menuBody = manager.substring(menuAt, menuEnd);
      expect(menuBody.contains('%'), isFalse);
    });

    test('حذف بتأكيد صريح ثم إعادة مسح فورية', () {
      expect(manager.contains("ValueKey('confirm-delete-surah')"), isTrue);
      expect(manager.contains('await showDialog<bool>'), isTrue);
      expect(manager.contains('QuranDownloads.deleteSurahFiles'), isTrue);
      final callAt = manager.indexOf('QuranDownloads.deleteSurahFiles');
      final reloadAt = manager.indexOf('await _reload(showSpinner: false);', callAt);
      expect(reloadAt, greaterThan(callAt), reason: 'إعادة المسح بعد الحذف');
      expect(manager.contains('widget.onChanged?.call();'), isTrue);
      expect(manager.contains('_engine.forget(reciterId, surah)'), isTrue);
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

    test('الوصول من شاشة القرآن لا من شاشة التلاوة', () {
      expect(reader.contains("ValueKey('open-downloads-manager')"), isTrue);
      final home = reader.indexOf('class _QuranHomeScreenState');
      final readerClass = reader.indexOf('class _SurahReaderScreenState');
      final managerBtn = reader.indexOf("ValueKey('open-downloads-manager')");
      expect(managerBtn, greaterThan(home));
      expect(managerBtn, lessThan(readerClass));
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
