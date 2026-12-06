import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/screens/quran_screen.dart';

/// حماية من الانحدار: القراء الذين لا يوجد لهم مصدر صوت موثوق يبقون ظاهرين
/// في القائمة بوسم «غير متاح مؤقتًا»، ولا يُستبدل صوتهم بقارئ آخر.
/// المصدر: docs/audit/RECITER_ALQASIM.md و docs/audit/RECITER_MUSTAFA_ISMAIL.md
void main() {
  test('القارئان غير المتاحين مؤقتًا فقط هما القاسم ومصطفى إسماعيل', () {
    final unavailable =
        kReciters.where((r) => r.temporarilyUnavailable).map((r) => r.id).toSet();
    expect(unavailable, {'ar.abdulmuhsinalqasim', 'ar.mustafaismail'});
  });

  test('بقية القراء متاحون ولا يتأثرون', () {
    final available = kReciters.where((r) => !r.temporarilyUnavailable);
    expect(available.length, kReciters.length - 2);
    for (final id in ['ar.hudhaify', 'ar.alafasy', 'ar.abubakrshatri', 'ar.yassinaljazaery']) {
      expect(available.any((r) => r.id == id), isTrue, reason: id);
    }
  });

  test('كل قارئ متاح له مجلد EveryAyah غير فارغ', () {
    for (final r in kReciters.where((r) => !r.temporarilyUnavailable)) {
      expect(r.everyAyahFolder.trim().isNotEmpty, isTrue, reason: r.id);
    }
  });
}
