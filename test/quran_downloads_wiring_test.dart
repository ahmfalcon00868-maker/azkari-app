import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// حارس توصيل: يمنع أن يعود المشغّل إلى «الفحص بالوجود» أو أن يضيع أي ربط
/// أُضيف لفهرس التنزيلات والتبديل الذكي.
///
/// هذا اختبار نصّي مقصود: لا يمكن محاكاة just_audio + ملفات حقيقية في وحدة
/// اختبار، لكن يمكن ضمان أن نقاط الوصل موجودة فعلًا في الكود.
void main() {
  late String src;

  setUpAll(() {
    src = File('lib/screens/quran_screen.dart').readAsStringSync();
  });

  test('الشاشة تستورد فهرس التنزيلات', () {
    expect(
      src.contains("import '../services/quran_download_index.dart';"),
      isTrue,
      reason: 'يجب استيراد quran_download_index.dart',
    );
  });

  test('فحص الاكتمال يعتمد على الفهرس لا على وجود الملف فقط', () {
    expect(src.contains('index.hasSurah(_reciterId, _surahNumber)'), isTrue);
    // النمط القديم (حلقة وجود ملفات) يجب ألا يعود داخل _checkAudioCache.
    final start = src.indexOf('Future<void> _checkAudioCache() async {');
    expect(start, greaterThan(0));
    final body = src.substring(start, start + 1400);
    expect(body.contains('_ensureDownloadIndex'), isTrue);
  });

  test('قرار التشغيل يُحسب قبل أي إيقاف في الدالتين', () {
    final single = src.indexOf('_playSingleAyah(');
    final singleGuard = src.indexOf('if (!await _preparePlaybackTarget()) return;');
    expect(single, greaterThan(0));
    expect(singleGuard, greaterThan(single));

    final full = src.indexOf('Future<void> _playFromAyah(');
    final fullGuard = src.indexOf(
      'if (!await _preparePlaybackTarget()) return;',
      full,
    );
    expect(full, greaterThan(0));
    expect(fullGuard, greaterThan(full));
  });

  test('«آخر قارئ ناجح» يُكتب من دالة التأكيد فقط', () {
    expect(
      RegExp(r'setString\(_kLastSuccessfulReciterKey').allMatches(src).length,
      1,
      reason: 'يجب ألا يُكتب المفتاح إلا بعد تأكيد التشغيل',
    );
    expect(src.contains('_confirmAndRememberSuccess(_reciterId)'), isTrue);
    // لا كتابة للمفتاح داخل معالج اختيار القارئ.
    final pickerStart = src.indexOf('Future<void> _openReciterPicker() async {');
    final pickerEnd = src.indexOf('_checkAudioCache();', pickerStart);
    final pickerBody = src.substring(pickerStart, pickerEnd + 20);
    expect(pickerBody.contains('_kLastSuccessfulReciterKey'), isFalse);
  });

  test('قائمة القراء مرتّبة حسب التنزيل مع شارات', () {
    expect(src.contains('orderRecitersForSurah<QuranReciter>'), isTrue);
    expect(src.contains('badgeFor(index, r.id, _surahNumber)'), isTrue);
    expect(src.contains('_downloadBadgeWidget(badge, savedCount)'), isTrue);
    expect(src.contains('_reciterSubtitle(r, badge, savedCount)'), isTrue);
  });

  test('الفهرس يُعاد بناؤه عند فتح القائمة وبعد اكتمال التنزيل', () {
    expect(
      src.contains('await _ensureDownloadIndex(force: true);'),
      isTrue,
      reason: 'فتح القائمة يجب أن يمسح القرص من جديد',
    );
    expect(
      RegExp(r'_refreshDownloadIndex\(\);').allMatches(src).length,
      greaterThanOrEqualTo(2),
      reason: 'initState + بعد اكتمال التنزيل',
    );
  });

  test('لا حذف لأي ملف صوت في الشاشة (حماية تنزيلات المستخدم)', () {
    expect(RegExp(r'\.delete\(').hasMatch(src), isFalse);
  });

  test('مرجع الاكتمال لا يعتمد على تحميل الأصول', () {
    expect(src.contains('{...kQuranAyahCounts}'), isTrue);
  });

  test('حد الحجم 8KB ومهلة التبديل 900ms', () {
    final indexSrc =
        File('lib/services/quran_download_index.dart').readAsStringSync();
    expect(indexSrc.contains('kMinUsableBytes = 8192'), isTrue);
    expect(
      src.contains('_kOfflineSwitchDelay = Duration(milliseconds: 900)'),
      isTrue,
    );
  });
}
