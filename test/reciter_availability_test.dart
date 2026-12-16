import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/screens/quran_screen.dart';

/// حماية من الانحدار: القراء الذين لا يوجد لهم مصدر صوت موثوق يبقون ظاهرين
/// في القائمة بوسم «غير متاح مؤقتًا»، ولا يُستبدل صوتهم بقارئ آخر.
/// المصدر: docs/audit/RECITER_ALQASIM.md و docs/audit/RECITER_MUSTAFA_ISMAIL.md
void main() {
  test('القراء غير المتاحين مؤقتًا هم القاسم ومصطفى إسماعيل والجزائري فقط', () {
    final unavailable =
        kReciters.where((r) => r.temporarilyUnavailable).map((r) => r.id).toSet();
    expect(unavailable, {
      'ar.abdulmuhsinalqasim',
      'ar.mustafaismail',
      'ar.yassinaljazaery',
    });
  });

  test('بقية القراء متاحون ولا يتأثرون', () {
    final available = kReciters.where((r) => !r.temporarilyUnavailable);
    expect(available.length, kReciters.length - 3);
    for (final id in ['ar.hudhaify', 'ar.alafasy', 'ar.abubakrshatri', 'ar.husary']) {
      expect(available.any((r) => r.id == id), isTrue, reason: id);
    }
  });

  test('كل قارئ متاح له مجلد EveryAyah غير فارغ', () {
    for (final r in kReciters.where((r) => !r.temporarilyUnavailable)) {
      expect(r.everyAyahFolder.trim().isNotEmpty, isTrue, reason: r.id);
    }
  });

  _shatriPathTests();
}

/// حماية مسار صوت الشاطري: المجلد الصحيح على EveryAyah هو «Shaatree».
/// المصدر: docs/audit/AUDIO_PROBE.md (Shaatree = 3/3 · Shatri = 404×3).
void _shatriPathTests() {
  group('مسار أبو بكر الشاطري', () {
    QuranReciter shatri() =>
        kReciters.firstWhere((r) => r.id == 'ar.abubakrshatri');

    test('المجلد الصحيح مضمّن في القائمة', () {
      expect(shatri().everyAyahFolder, 'Abu_Bakr_Ash-Shaatree_128kbps');
    });

    test('لا وجود للإملاء الخاطئ القديم في أي قارئ', () {
      expect(
        kReciters.any((r) => r.everyAyahFolder == 'Abu_Bakr_Ash-Shatri_128kbps'),
        isFalse,
      );
    });

    test('رابط الآية يُبنى بالصيغة الصحيحة SSSAAA.mp3', () {
      expect(
        everyAyahAyahUrl(shatri(), 1, 1),
        'https://everyayah.com/data/Abu_Bakr_Ash-Shaatree_128kbps/001001.mp3',
      );
      expect(
        everyAyahAyahUrl(shatri(), 2, 255),
        'https://everyayah.com/data/Abu_Bakr_Ash-Shaatree_128kbps/002255.mp3',
      );
      expect(
        everyAyahAyahUrl(shatri(), 114, 6),
        'https://everyayah.com/data/Abu_Bakr_Ash-Shaatree_128kbps/114006.mp3',
      );
    });

    test('الشاطري متاح (ليس موسومًا كغير متاح)', () {
      expect(shatri().temporarilyUnavailable, isFalse);
    });
  });

  group('عدم تأثر بقية القراء', () {
    // لقطات مرجعية: يجب ألا تتغير مهما عُدّل قارئ آخر.
    const expected = {
      'ar.hudhaify': 'Hudhaify_128kbps',
      'ar.alafasy': 'Alafasy_128kbps',
      'ar.husary': 'Husary_128kbps',
      'ar.abdulbasitmurattal': 'Abdul_Basit_Murattal_192kbps',
      'ar.minshawi': 'Minshawy_Murattal_128kbps',
      'ar.yassinaljazaery': 'Yassin_Al_Jazaery_64kbps', // موسوم لكن المجلد مُبقى للأرشيف
      'ar.abdulmuhsinalqasim': 'Abdul_Muhsin_Al_Qasim_192kbps',
      'ar.mustafaismail': 'Mustafa_Ismail_48kbps',
    };

    expected.forEach((id, folder) {
      test('$id يحتفظ بمجلده $folder', () {
        final r = kReciters.firstWhere((x) => x.id == id);
        expect(r.everyAyahFolder, folder);
      });
    });

    test('أرقام الروابط تبقى ثلاثية الخانات لكل القراء', () {
      final re = RegExp(r'^https://everyayah\.com/data/[^/]+/\d{6}\.mp3$');
      for (final r in kReciters) {
        expect(re.hasMatch(everyAyahAyahUrl(r, 1, 1)), isTrue, reason: r.id);
        expect(re.hasMatch(everyAyahAyahUrl(r, 114, 6)), isTrue, reason: r.id);
      }
    });

    test('عدد القراء ثابت عند 33', () {
      expect(kReciters.length, 33);
    });
  });
}
