import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/services/quran_download_index.dart';

/// خريطة قصيرة للاختبار: ثلاث سور فقط بأعداد آيات حقيقية.
const Map<int, int> kTestExpected = <int, int>{
  1: 7, // الفاتحة
  2: 286, // البقرة
  112: 4, // الإخلاص
};

/// يبني ملفات صالحة لسورة كاملة لقارئ معيّن.
List<AyahFile> fullSurah(String reciterId, int surah, int bytes) {
  final expected = kTestExpected[surah] ?? 0;
  return <AyahFile>[
    for (var a = 1; a <= expected; a++)
      AyahFile(reciterId: reciterId, surah: surah, ayah: a, bytes: bytes),
  ];
}

AyahFile one(String reciterId, int surah, int ayah, {int bytes = 16384}) =>
    AyahFile(reciterId: reciterId, surah: surah, ayah: ayah, bytes: bytes);

void main() {
  group('بناء الفهرس من الملفات الفعلية', () {
    test('السورة لا تُعدّ محمّلة إذا نقصت آية واحدة', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384).take(6), // 6 من 7
      ];
      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
      expect(index.hasSurah('r1', 1), isFalse);
      expect(index.coverageOf('r1')!.ayahCountFor(1), 6);
    });

    test('ملف أصغر من 8KB يُعدّ غير صالح (الحجم وحده ليس دليلًا، لكنه شرط)', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384).take(6),
        one('r1', 1, 7, bytes: 6144), // أكبر من 1KB وأصغر من 8KB
      ];
      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
      expect(index.hasSurah('r1', 1), isFalse);
      expect(QuranDownloads.kMinUsableBytes, 8192);
    });

    test('الملف التالف (أصغر من الحد) لا يُحتسب', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384).take(6),
        one('r1', 1, 7, bytes: 0), // تالف
      ];
      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
      expect(index.hasSurah('r1', 1), isFalse);
    });

    test('السورة تكتمل فقط عند وجود كل آياتها بملفات صالحة', () {
      final index = QuranDownloadIndex.fromFiles(
        fullSurah('r1', 1, 16384),
        expectedAyahs: kTestExpected,
      );
      expect(index.hasSurah('r1', 1), isTrue);
      expect(index.completeSurahCount('r1'), 1);
    });

    test('«كل السور محمّلة» تُحسب من اكتمال كل السور وليس من عدّاد', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384),
        ...fullSurah('r1', 2, 16384),
        ...fullSurah('r1', 112, 16384),
      ];
      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
      expect(index.hasFullQuran('r1'), isTrue);
      expect(index.completeSurahCount('r1'), 3);
    });

    test('قارئ بسورتين فقط ليس «كل السور محمّلة»', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384),
        ...fullSurah('r1', 2, 16384),
      ];
      final index = QuranDownloadIndex.fromFiles(files, expectedAyahs: kTestExpected);
      expect(index.hasFullQuran('r1'), isFalse);
    });
  });

  group('ترتيب قائمة القراء', () {
    late QuranDownloadIndex index;
    setUp(() {
      index = QuranDownloadIndex.fromFiles(
        <AyahFile>[
          ...fullSurah('hasCurrent', 2, 16384),
          ...fullSurah('hasOther', 1, 16384),
          one('broken', 2, 1, bytes: 10),
        ],
        expectedAyahs: kTestExpected,
      );
    });

    test('الدرجات الثلاث بالترتيب المطلوب', () {
      expect(tierOf(index, 'hasCurrent', 2), ReciterTier.currentSurahDownloaded);
      expect(tierOf(index, 'hasOther', 2), ReciterTier.otherSurahsDownloaded);
      expect(tierOf(index, 'none', 2), ReciterTier.notDownloaded);
    });

    test('الترتيب: السورة الحالية ← سور أخرى ← الباقي، مع ثبات داخل كل درجة', () {
      final reciters = <Map<String, String>>[
        {'id': 'none1'},
        {'id': 'hasOther'},
        {'id': 'hasCurrent'},
        {'id': 'none2'},
      ];
      final ordered = orderRecitersForSurah<Map<String, String>>(
        reciters: reciters,
        idOf: (r) => r['id']!,
        surah: 2,
        index: index,
      );
      expect(
        ordered.map((r) => r['id']).toList(),
        <String>['hasCurrent', 'hasOther', 'none1', 'none2'],
      );
    });

    test('الترتيب متسق عند تكرار الحساب (نفس النتيجة دائمًا)', () {
      final reciters = <String>['a', 'b', 'c', 'd', 'e'];
      final first = orderRecitersForSurah<String>(
        reciters: reciters,
        idOf: (r) => r,
        surah: 1,
        index: index,
      );
      final second = orderRecitersForSurah<String>(
        reciters: reciters,
        idOf: (r) => r,
        surah: 1,
        index: index,
      );
      expect(first, second);
    });

    test('الشارات: كل القرآن / السورة / سور أخرى / لا شيء', () {
      expect(badgeFor(index, 'hasCurrent', 2), ReciterBadge.currentSurah);
      expect(badgeFor(index, 'hasOther', 2), ReciterBadge.otherSurahs);
      expect(badgeFor(index, 'none', 2), ReciterBadge.none);
      expect(badgeFor(index, 'broken', 2), ReciterBadge.none);
    });
  });

  group('قرار التشغيل والتبديل', () {
    late QuranDownloadIndex index;
    const String selected = 'chosen';
    const String previous = 'lastOk';
    const String other = 'otherLocal';
    final List<String> pickerOrder = <String>[other, previous, selected];

    setUp(() {
      index = QuranDownloadIndex.fromFiles(
        <AyahFile>[
          ...fullSurah(previous, 2, 16384),
          ...fullSurah(other, 2, 16384),
        ],
        expectedAyahs: kTestExpected,
      );
    });

    test('1) القارئ المختار يملك السورة + بلا إنترنت ⇒ تشغيل محلي', () {
      final d = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: previous,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: previous,
      );
      expect(d.reason, PlaybackReason.downloaded);
      expect(d.reciterId, previous);
    });

    test('4) اختيار قارئ غير محمّل مع وجود قارئ سابق صالح ⇒ تبديل بعد إشعار', () {
      final d = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: previous,
      );
      expect(d.reason, PlaybackReason.lastSuccessfulReciter);
      expect(d.reciterId, previous);
      expect(d.showNotice, isTrue);
    });

    test('5) لا سابق صالح ⇒ أول قارئ في القائمة يملك السورة', () {
      final d = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: null,
      );
      expect(d.reason, PlaybackReason.firstReciterWithSurah);
      expect(d.reciterId, other);
      expect(d.showNotice, isTrue);
    });

    test('السابق الصالح يسبق «أول قارئ» في القائمة', () {
      final d = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: previous,
      );
      expect(d.reciterId, previous);
    });

    test('لا نسخة محلية + صوت يعمل الآن ⇒ لا نقطع التلاوة', () {
      final d = PlaybackPolicy.decide(
        surah: 1, // غير محمّلة لأي قارئ
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        currentlyPlayingReciterId: previous,
        currentlyPlayingSurah: 2,
      );
      expect(d.reason, PlaybackReason.keepCurrentPlaying);
      expect(d.canPlay, isFalse);
      expect(d.requiresStoppingCurrent, isFalse);
    });

    test('لا نسخة محلية ولا شيء يعمل ⇒ رسالة «غير متاحة دون إنترنت»', () {
      final d = PlaybackPolicy.decide(
        surah: 1,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
      );
      expect(d.reason, PlaybackReason.noLocalCopy);
      expect(d.canPlay, isFalse);
      expect(d.showNotice, isTrue);
    });

    test('التبديل لا يطلب إيقاف الصوت إلا عند وجود بديل صالح', () {
      final withAlt = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: previous,
        currentlyPlayingReciterId: other,
        currentlyPlayingSurah: 2,
      );
      expect(withAlt.canPlay, isTrue);
      expect(withAlt.requiresStoppingCurrent, isTrue);

      final withoutAlt = PlaybackPolicy.decide(
        surah: 1,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        currentlyPlayingReciterId: other,
        currentlyPlayingSurah: 2,
      );
      expect(withoutAlt.canPlay, isFalse);
      expect(withoutAlt.requiresStoppingCurrent, isFalse);
    });

    test('8) عودة الاتصال ⇒ بثّ عادي بلا ادّعاء تنزيل', () {
      final d = PlaybackPolicy.decide(
        surah: 1,
        selectedReciterId: selected,
        index: index,
        pickerOrder: pickerOrder,
        online: true,
      );
      expect(d.reason, PlaybackReason.streaming);
      expect(d.reciterId, selected);
    });

    test('10) نفس القارئ ونفس السورة يعملان الآن ⇒ لا إعادة تشغيل (بلا صوت مزدوج)', () {
      final d = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: previous,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        currentlyPlayingReciterId: previous,
        currentlyPlayingSurah: 2,
      );
      expect(d.reason, PlaybackReason.alreadyPlaying);
      expect(d.showNotice, isFalse);
    });

    test('9) التنقل بين السور يحفظ «آخر قارئ ناجح» ولا يغيّره', () {
      final s2 = PlaybackPolicy.decide(
        surah: 2,
        selectedReciterId: previous,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
      );
      expect(s2.reciterId, previous);

      final s1 = PlaybackPolicy.decide(
        surah: 1,
        selectedReciterId: previous,
        index: index,
        pickerOrder: pickerOrder,
        online: false,
        lastSuccessfulReciterId: previous,
      );
      expect(s1.reason, PlaybackReason.noLocalCopy);
    });
  });

  group('المسح الفعلي من القرص', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('azkari_dl_');
    });
    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    Future<void> writeSurah(String reciter, int surah) async {
      final expected = kTestExpected[surah]!;
      for (var a = 1; a <= expected; a++) {
        final f = File('${dir.path}/${QuranDownloads.filePrefix}${reciter}_s${surah}_a$a.mp3');
        await f.writeAsBytes(List<int>.filled(16384, 0));
      }
    }

    test('ملفات صالحة ⇒ السورة محمّلة', () async {
      await writeSurah('r1', 1);
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kTestExpected,
      );
      expect(index.hasSurah('r1', 1), isTrue);
    });

    test('6) حذف ملف بعد «اكتمال التنزيل» ⇒ لم تعد محمّلة', () async {
      await writeSurah('r1', 1);
      final before = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kTestExpected,
      );
      expect(before.hasSurah('r1', 1), isTrue);

      await File('${dir.path}/${QuranDownloads.filePrefix}r1_s1_a4.mp3').delete();
      final after = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kTestExpected,
      );
      expect(after.hasSurah('r1', 1), isFalse);
    });

    test('7) ملف ناقص (صفر بايت) ⇒ السورة غير مكتملة', () async {
      await writeSurah('r1', 1);
      final f = File('${dir.path}/${QuranDownloads.filePrefix}r1_s1_a2.mp3');
      await f.writeAsBytes(<int>[]);
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kTestExpected,
      );
      expect(index.hasSurah('r1', 1), isFalse);
    });

    test('ملفات لا تخصّ الفهرس تُتجاهل بلا انهيار', () async {
      await File('${dir.path}/random.txt').writeAsString('x');
      await File('${dir.path}/azkari_ayah_r1_s1.mp3').writeAsBytes(List<int>.filled(16384, 0));
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kTestExpected,
      );
      expect(index.recitersWithDownloads.isEmpty, isTrue);
    });

    test('مجلد غير موجود ⇒ فهرس فارغ بلا استثناء', () async {
      final missing = Directory('${dir.path}/nope');
      final index = await QuranDownloadIndex.scan(
        directory: missing,
        expectedAyahs: kTestExpected,
      );
      expect(index.recitersWithDownloads.isEmpty, isTrue);
    });
  });
  group('جدول أعداد الآيات الثابت', () {
    test('١١٤ سورة ومجموعها ٦٢٣٦ آية', () {
      expect(kQuranAyahCounts.length, 114);
      expect(kQuranAyahCounts.keys.reduce((a, b) => a > b ? a : b), 114);
      expect(kQuranAyahCounts.values.fold<int>(0, (a, b) => a + b), 6236);
      expect(kQuranAyahCounts[1], 7);
      expect(kQuranAyahCounts[2], 286);
      expect(kQuranAyahCounts[36], 83);
      expect(kQuranAyahCounts[112], 4);
      expect(kQuranAyahCounts[114], 6);
    });

    test('الفهرس يعمل بجدول ثابت بلا أصول محمّلة في الذاكرة', () {
      final index = QuranDownloadIndex.fromFiles(
        fullSurah('r1', 1, 16384),
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.hasSurah('r1', 1), isTrue, reason: 'الفاتحة ٧ آيات');
      expect(index.hasFullQuran('r1'), isFalse);
      expect(index.coverageOf('r1')!.completeSurahCount, 1);
    });

    test('سورة البقرة لا تُعدّ محمّلة بـ ٢٨٥ آية', () {
      final files = <AyahFile>[
        for (var a = 1; a <= 285; a++)
          AyahFile(reciterId: 'r1', surah: 2, ayah: a, bytes: 16384),
      ];
      final index = QuranDownloadIndex.fromFiles(
        files,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.hasSurah('r1', 2), isFalse);
      expect(index.coverageOf('r1')!.ayahCountFor(2), 285);
    });
  });
  group('أحجام التنزيلات (للعرض في إدارة التنزيلات)', () {
    test('مجموع الحجم لكل سورة وكل قارئ', () {
      final files = <AyahFile>[
        ...fullSurah('r1', 1, 16384), // 7 × 16384
        ...fullSurah('r1', 112, 8192), // 4 × 8192
        one('r2', 1, 1, bytes: 9000),
      ];
      final index = QuranDownloadIndex.fromFiles(
        files,
        expectedAyahs: kQuranAyahCounts,
      );
      final r1 = index.coverageOf('r1')!;
      expect(r1.bytesFor(1), 7 * 16384);
      expect(r1.bytesFor(112), 4 * 8192);
      expect(r1.totalBytes, 7 * 16384 + 4 * 8192);
      expect(index.coverageOf('r2')!.totalBytes, 9000);
      expect(index.coverageOf('r2')!.completeSurahCount, 0);
    });
  });

  group('حذف تنزيل سورة (بطلب صريح فقط)', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('azkari_del_');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    Future<File> put(String reciter, int surah, int ayah, {int bytes = 16384}) {
      final f = File('${dir.path}/azkari_ayah_${reciter}_s${surah}_a$ayah.mp3');
      return f.writeAsBytes(List<int>.filled(bytes, 0));
    }

    test('يحذف سورة قارئ واحد فقط ويترك الباقي سليمًا', () async {
      for (var a = 1; a <= 7; a++) {
        await put('r1', 1, a);
      }
      await put('r1', 2, 1);
      await put('r2', 1, 1);
      await File('${dir.path}/random.txt').writeAsString('x');

      final report = await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: 'r1',
        surah: 1,
      );
      expect(report.deletedFiles, 7);
      expect(report.failedFiles, 0);
      expect(report.freedBytes, 7 * 16384);
      expect(report.success, isTrue);

      final left = await dir.list().map((e) => e.uri.pathSegments.last).toList();
      expect(left.contains('azkari_ayah_r1_s2_a1.mp3'), isTrue);
      expect(left.contains('azkari_ayah_r2_s1_a1.mp3'), isTrue);
      expect(left.contains('random.txt'), isTrue);
      expect(left.where((n) => n.contains('_r1_s1_')).isEmpty, isTrue);
    });

    test('حذف سورة غير موجودة: لا شيء يُحذف ولا استثناء', () async {
      await put('r1', 1, 1);
      final report = await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: 'r9',
        surah: 9,
      );
      expect(report.deletedFiles, 0);
      expect(report.deletedAnything, isFalse);
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.coverageOf('r1')!.ayahCountFor(1), 1);
    });

    test('حذف سورة ناقصة يحذف ملفاتها المتبقية فقط', () async {
      await put('r1', 3, 1);
      await put('r1', 3, 2);
      await put('r1', 4, 1);
      final report = await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: 'r1',
        surah: 3,
      );
      expect(report.deletedFiles, 2);
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.coverageOf('r1')!.ayahCountFor(4), 1);
    });

    test('بعد الحذف: السورة تختفي من الفهرس وتُعاد الشارات للصحيح', () async {
      for (var a = 1; a <= 7; a++) {
        await put('r1', 1, a);
      }
      var index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.hasSurah('r1', 1), isTrue);
      expect(index.completeSurahCount('r1'), 1);

      await QuranDownloads.deleteSurahFiles(
        directory: dir,
        reciterId: 'r1',
        surah: 1,
      );
      index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.hasSurah('r1', 1), isFalse);
      expect(index.completeSurahCount('r1'), 0);
      expect(index.recitersWithDownloads.isEmpty, isTrue);
    });

    test('حذف ملف آية واحد فقط ⇒ السورة لم تعد مكتملة', () async {
      for (var a = 1; a <= 7; a++) {
        await put('r3', 1, a);
      }
      await File('${dir.path}/azkari_ayah_r3_s1_a4.mp3').delete();
      final index = await QuranDownloadIndex.scan(
        directory: dir,
        expectedAyahs: kQuranAyahCounts,
      );
      expect(index.hasSurah('r3', 1), isFalse);
      expect(index.coverageOf('r3')!.ayahCountFor(1), 6);
      expect(index.coverageOf('r3')!.incompleteSurahs.contains(1), isTrue);
    });

    test('مجلد غير موجود: تقرير فارغ بلا استثناء', () async {
      final report = await QuranDownloads.deleteSurahFiles(
        directory: Directory('${dir.path}/nope'),
        reciterId: 'r1',
        surah: 1,
      );
      expect(report.deletedFiles, 0);
      expect(report.failedFiles, 0);
    });
  });
}
