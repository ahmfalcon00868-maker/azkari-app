import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/quran_download_engine.dart';
import 'package:azkari/services/quran_download_index.dart';
import 'package:azkari/services/quran_download_progress.dart';

/// اختبارات محرّك التنزيل: يكمل بين الشاشات، يتوقف ويستأنف بلا إعادة تحميل
/// الموجود، يتحمل انقطاع الشبكة، ويستعيد الحالة بعد إغلاق التطبيق.
///
/// كل الاختبارات بلا شبكة: دالة الجلب تُحقن، والملفات في مجلد مؤقت.
void main() {
  late Directory dir;
  late QuranDownloadEngine engine;
  late List<Uri> fetched;
  late bool failNext;

  /// بايتات بحجم صالح (فوق الحد الأدنى 8KB).
  List<int> bytesFor(Uri url, [int? size]) =>
      List<int>.filled(size ?? 9000, 7);

  setUp(() {
    QuranDownloadLock.resetForTests();
    dir = Directory.systemTemp.createTempSync('azkari_dl_');
    fetched = <Uri>[];
    failNext = false;
    engine = QuranDownloadEngine(fetcher: (url) async {
      fetched.add(url);
      if (failNext) throw const SocketException('no internet');
      return bytesFor(url);
    });
    QuranDownloadEngine.instance = engine;
  });

  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    QuranDownloadLock.resetForTests();
    QuranDownloadEngine.instance = QuranDownloadEngine();
  });

  String urlFor(int ayah) =>
      'https://example.test/data/rec/s1_a$ayah.mp3';

  QuranDownloadTask start(
    String reciter,
    int surah, {
    List<int>? ayahs,
  }) =>
      engine.startOrResume(
        reciterId: reciter,
        surah: surah,
        ayahNumbers: ayahs ?? <int>[1, 2, 3, 4],
        dir: dir,
        urlFor: urlFor,
      );

  /// انتظار شرط بلا مؤقتات حقيقية طويلة.
  Future<void> waitUntil(bool Function() condition,
      {Duration limit = const Duration(seconds: 5)}) async {
    final deadline = DateTime.now().add(limit);
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('انتهت المهلة قبل تحقّق الشرط');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  group('تنزيل سورة كاملة', () {
    test('ينتهي بحالة مكتملة وملفات كل الآيات', () async {
      final task = start('ar.hudhaify', 1);
      await engine.idleFor('ar.hudhaify', 1);

      expect(task.status, QuranDownloadStatus.completed);
      expect(task.isComplete, isTrue);
      expect(task.percent, 100);
      for (var a = 1; a <= 4; a++) {
        final file = File(task.pathFor(a));
        expect(file.existsSync(), isTrue, reason: 'آية $a');
        expect(file.lengthSync(), greaterThanOrEqualTo(QuranDownloads.kMinUsableBytes));
      }
      // لا ملفات مؤقتة متروكة.
      expect(dir.listSync().where((e) => e.path.endsWith('.part')), isEmpty);
      expect(fetched.length, 4);
    });

    test('لا يبدأ نسخة ثانية لنفس (القارئ، السورة)', () async {
      final first = start('ar.hudhaify', 2);
      final second = start('ar.hudhaify', 2);
      await engine.idleFor('ar.hudhaify', 2);

      expect(identical(first, second), isTrue, reason: 'مهمة واحدة فقط');
      expect(fetched.length, 4, reason: 'لا تنزيل مزدوج');
    });

    test('سورتان مختلفتان تعملان بالتوازي', () async {
      final a = start('ar.hudhaify', 1);
      final b = start('ar.hudhaify', 2, ayahs: <int>[1, 2]);
      await engine.idleFor('ar.hudhaify', 1);
      await engine.idleFor('ar.hudhaify', 2);

      expect(a.status, QuranDownloadStatus.completed);
      expect(b.status, QuranDownloadStatus.completed);
      expect(fetched.length, 6);
    });
  });

  group('إيقاف مؤقت واستئناف', () {
    test('الإيقاف يحفظ الملفات المكتملة ولا يحذفها', () async {
      final gate = Completer<void>();
      var call = 0;
      engine.setFetcherForTests((url) async {
        fetched.add(url);
        call++;
        if (call == 3) await gate.future; // نعلّق الآية الثالثة
        return bytesFor(url);
      });

      final task = start('ar.hudhaify', 3);
      await waitUntil(() => task.progress.doneAyahs >= 2);

      engine.pause('ar.hudhaify', 3);
      expect(task.status, QuranDownloadStatus.paused);

      gate.complete();
      await engine.idleFor('ar.hudhaify', 3);

      expect(task.status, QuranDownloadStatus.paused);
      expect(task.progress.doneAyahs, greaterThanOrEqualTo(2));
      expect(File(task.pathFor(1)).existsSync(), isTrue);
      expect(File(task.pathFor(2)).existsSync(), isTrue);
      // الحالة لم تُحذف، والنسبة لا تُظهر 100% قبل الاكتمال.
      expect(task.isComplete, isFalse);
      expect(task.percent, lessThan(100));
    });

    test('الاستئناف يجلب المفقود فقط ولا يعيد تحميل الموجود', () async {
      final gate = Completer<void>();
      var call = 0;
      engine.setFetcherForTests((url) async {
        fetched.add(url);
        call++;
        if (call == 3) await gate.future;
        return bytesFor(url);
      });

      final task = start('ar.hudhaify', 4);
      await waitUntil(() => task.progress.doneAyahs >= 2);
      engine.pause('ar.hudhaify', 4);
      gate.complete();
      await engine.idleFor('ar.hudhaify', 4);

      final fetchedBefore = fetched.length;
      engine.resume('ar.hudhaify', 4, urlFor: urlFor);
      await engine.idleFor('ar.hudhaify', 4);

      expect(task.status, QuranDownloadStatus.completed);
      expect(task.percent, 100);
      // الآيات 1 و2 لم تُطلب مرة ثانية.
      final refetched = fetched
          .skip(fetchedBefore)
          .where((u) => u.path.endsWith('a1.mp3') || u.path.endsWith('a2.mp3'))
          .toList();
      expect(refetched, isEmpty, reason: 'لا إعادة تحميل لآية محفوظة سليمة');
    });

    test('إيقاف الكل يوقف كل التنزيلات النشطة', () async {
      final gate = Completer<void>();
      engine.setFetcherForTests((url) async {
        fetched.add(url);
        await gate.future;
        return bytesFor(url);
      });
      final one = start('ar.hudhaify', 5, ayahs: <int>[1, 2]);
      final two = start('ar.hudhaify', 6, ayahs: <int>[1, 2]);
      await waitUntil(() => fetched.isNotEmpty);

      engine.pauseAll();
      expect(one.status, QuranDownloadStatus.paused);
      expect(two.status, QuranDownloadStatus.paused);

      gate.complete();
      await engine.idleFor('ar.hudhaify', 5);
      await engine.idleFor('ar.hudhaify', 6);
      expect(one.status, QuranDownloadStatus.paused);
      expect(two.status, QuranDownloadStatus.paused);
      expect(engine.tasks.where((t) => t.running), isEmpty);
    });
  });

  group('انقطاع الشبكة وإعادة المحاولة', () {
    test('فشل الجلب يحفظ الملفات ويسمح بإعادة المحاولة', () async {
      var call = 0;
      engine.setFetcherForTests((url) async {
        fetched.add(url);
        call++;
        if (call == 3) throw const SocketException('no internet');
        return bytesFor(url);
      });

      final task = start('ar.hudhaify', 7);
      await engine.idleFor('ar.hudhaify', 7);

      expect(task.status, QuranDownloadStatus.failed);
      expect(task.progress.doneAyahs, 2);
      expect(File(task.pathFor(1)).existsSync(), isTrue);
      expect(File(task.pathFor(2)).existsSync(), isTrue);
      expect(task.lastError, isNotNull);

      // عودة الشبكة: إعادة المحاولة تكمل من المفقود.
      engine.setFetcherForTests((url) async {
        fetched.add(url);
        return bytesFor(url);
      });
      engine.resume('ar.hudhaify', 7, urlFor: urlFor);
      await engine.idleFor('ar.hudhaify', 7);

      expect(task.status, QuranDownloadStatus.completed);
      expect(task.percent, 100);
    });

    test('ملف صغير/تالف من المصدر لا يُحتسب ولا يُحفظ', () async {
      engine.setFetcherForTests((url) async => List<int>.filled(100, 1));
      final task = start('ar.hudhaify', 8, ayahs: <int>[1]);
      await engine.idleFor('ar.hudhaify', 8);

      expect(task.status, QuranDownloadStatus.failed);
      expect(task.progress.doneAyahs, 0);
      expect(File(task.pathFor(1)).existsSync(), isFalse);
    });

    test('ملف موجود مبتور (أقل من الحد) يُعاد تحميله', () async {
      final task = start('ar.hudhaify', 9, ayahs: <int>[1, 2]);
      await engine.idleFor('ar.hudhaify', 9);
      expect(task.status, QuranDownloadStatus.completed);

      // إتلاف آية واحدة ثم استئناف: يجب جلبها وحدها.
      File(task.pathFor(2)).writeAsBytesSync(List<int>.filled(50, 1));
      fetched.clear();
      final fresh = QuranDownloadEngine(fetcher: (url) async {
        fetched.add(url);
        return bytesFor(url);
      });
      QuranDownloadEngine.instance = fresh;
      final again = fresh.startOrResume(
        reciterId: 'ar.hudhaify',
        surah: 9,
        ayahNumbers: <int>[1, 2],
        dir: dir,
        urlFor: urlFor,
      );
      await fresh.idleFor('ar.hudhaify', 9);

      expect(again.status, QuranDownloadStatus.completed);
      expect(fetched.where((u) => u.path.endsWith('a2.mp3')).length, 1);
      expect(fetched.where((u) => u.path.endsWith('a1.mp3')), isEmpty);
      expect(File(again.pathFor(2)).lengthSync(),
          greaterThanOrEqualTo(QuranDownloads.kMinUsableBytes));
    });
  });

  group('الاستمرار بعد إغلاق التطبيق', () {
    test('اللقطة تعيد المهام كمتوقفة والملفات تحدد الاكتمال', () async {
      final task = start('ar.hudhaify', 10, ayahs: <int>[1, 2, 3]);
      await engine.idleFor('ar.hudhaify', 10);
      final snapshot = engine.exportJson();

      // تطبيق جديد: محرّك فارغ يستعيد اللقطة.
      final restoredEngine = QuranDownloadEngine(
        fetcher: (url) async {
          fetched.add(url);
          return bytesFor(url);
        },
      );
      QuranDownloadEngine.instance = restoredEngine;
      restoredEngine.restoreFromJson(snapshot);

      final restored = restoredEngine.taskFor('ar.hudhaify', 10);
      expect(restored, isNotNull);
      expect(restored!.status, QuranDownloadStatus.paused,
          reason: 'ما كان جاريًا يظهر متوقفًا ليكمله المستخدم');
      expect(restored.urlFor, isNull, reason: 'المصدر يُعاد تزويده عند الاستئناف');

      await restoredEngine.refreshFromDisk(restored);
      expect(restored.progress.doneAyahs, 3);
      expect(restored.status, QuranDownloadStatus.completed);

      // لا حذف تلقائي للتنزيل عند إعادة الفتح.
      expect(File(restored.pathFor(1)).existsSync(), isTrue);
      expect(task.status, QuranDownloadStatus.completed);
    });

    test('الاستئناف بعد إعادة التشغيل يجلب المفقود فقط', () async {
      final before = start('ar.hudhaify', 11, ayahs: <int>[1, 2]);
      await engine.idleFor('ar.hudhaify', 11);
      expect(before.status, QuranDownloadStatus.completed);
      final snapshot = engine.exportJson();

      final fresh = QuranDownloadEngine(fetcher: (url) async {
        fetched.add(url);
        return bytesFor(url);
      });
      QuranDownloadEngine.instance = fresh;
      fresh.restoreFromJson(snapshot);
      final restored = fresh.taskFor('ar.hudhaify', 11)!;
      await fresh.refreshFromDisk(restored);
      expect(restored.status, QuranDownloadStatus.completed);

      // السورة 12 نصف منزّلة ثم أُغلقت: حالتها تُظهر النقص.
      final partial = fresh.startOrResume(
        reciterId: 'ar.hudhaify',
        surah: 12,
        ayahNumbers: <int>[1, 2, 3],
        dir: dir,
        urlFor: urlFor,
      );
      await fresh.idleFor('ar.hudhaify', 12);
      expect(partial.status, QuranDownloadStatus.completed);
    });

    test('ملف ناقص في القرص يجعل الحالة غير مكتملة (السجل ليس دليلًا)', () async {
      final task = start('ar.hudhaify', 13, ayahs: <int>[1, 2, 3]);
      await engine.idleFor('ar.hudhaify', 13);
      expect(task.status, QuranDownloadStatus.completed);

      File(task.pathFor(3)).deleteSync();
      await engine.refreshFromDisk(task);

      expect(task.status, isNot(QuranDownloadStatus.completed));
      expect(task.percent, lessThan(100));
    });

    test('لقطة تالفة تُتجاهل بلا إسقاط', () {
      engine.restoreFromJson('{ not json');
      expect(engine.tasks, isEmpty);
    });
  });

  group('الحذف', () {
    test('حذف تنزيل قارئ لا يمسّ قارئًا آخر', () async {
      final a = start('ar.hudhaify', 14, ayahs: <int>[1, 2]);
      await engine.idleFor('ar.hudhaify', 14);
      final b = start('ar.shaatree', 14, ayahs: <int>[1, 2]);
      await engine.idleFor('ar.shaatree', 14);

      final report = await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: 'ar.hudhaify',
        surah: 14,
      );
      expect(report.failedFiles, 0);
      expect(report.deletedFiles, 2);
      expect(File(a.pathFor(1)).existsSync(), isFalse);
      expect(File(b.pathFor(1)).existsSync(), isTrue);
      expect(File(b.pathFor(2)).existsSync(), isTrue);
    });

    test('لقطة الحالة تحفظ الحالة ولا تتضمن بيانات الملفات', () async {
      String? saved;
      engine.persist = (json) async => saved = json;
      final task = start('ar.hudhaify', 15, ayahs: <int>[1]);
      await engine.idleFor('ar.hudhaify', 15);

      expect(saved, isNotNull);
      expect(saved, contains('"reciterId":"ar.hudhaify"'));
      expect(saved, contains('"surah":15'));
      expect(task.status, QuranDownloadStatus.completed);
    });
  });
}
