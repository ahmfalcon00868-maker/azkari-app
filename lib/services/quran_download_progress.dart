/// تقدّم تنزيل سورة — حساب حقيقي من الملفات المتحقَّق منها، لا مؤقّت تقديري.
///
/// القواعد:
/// 1. النسبة = عدد الآيات التي **تحقّق** حفظها / عدد آيات السورة.
/// 2. كل آية تُحتسب مرة واحدة فقط (استكمال تنزيل متوقّف لا يضاعف العدّ).
/// 3. الاكتمال (100%) لا يتحقّق إلا إذا حُفظت كل الآيات بنجاح.
library;

class SurahDownloadProgress {
  SurahDownloadProgress({required this.totalAyahs})
      : assert(totalAyahs >= 0, 'عدد آيات سالب');

  /// عدد آيات السورة (المقام).
  final int totalAyahs;

  final Set<int> _counted = <int>{};

  /// عدد الآيات الجاهزة (بما فيها الموجودة سابقًا بحجم صالح).
  int get doneAyahs => _counted.length;

  bool get isComplete => totalAyahs > 0 && _counted.length == totalAyahs;

  /// 0.0 → 1.0
  double get value =>
      totalAyahs == 0 ? 0.0 : (_counted.length / totalAyahs).clamp(0.0, 1.0);

  /// 0 → 100 (مقرّبة لأسفل حتى لا تُعرض 100% قبل الاكتمال الفعلي).
  int get percent => (value * 100).floor();

  bool hasCounted(int ayahNumber) => _counted.contains(ayahNumber);

  /// تُسجّل آية جاهزة. تعيد `true` لو كانت جديدة (تغيّرت النسبة).
  bool markDone(int ayahNumber) => _counted.add(ayahNumber);

  /// يُفرّغ العدّ (لبناء الحالة من الملفات الفعلية مرة أخرى).
  void reset() => _counted.clear();

  /// آيات لم تنجح بعد (للتشخيص ولاختبار الانقطاع).
  List<int> get missingAyahs => <int>[
        for (var a = 1; a <= totalAyahs; a++)
          if (!_counted.contains(a)) a,
      ];
}

/// قفل بسيط يمنع تنزيلين متعارضين للسورة والقارئ نفسيهما (داخل التطبيق).
class QuranDownloadLock {
  QuranDownloadLock._();

  static final Set<String> _active = <String>{};

  static String keyFor(String reciterId, int surah) => '$reciterId#s$surah';

  static bool isBusy(String reciterId, int surah) =>
      _active.contains(keyFor(reciterId, surah));

  /// يعيد `true` لو حصل على القفل، و`false` لو التنزيل جارٍ بالفعل.
  static bool tryAcquire(String reciterId, int surah) =>
      _active.add(keyFor(reciterId, surah));

  static void release(String reciterId, int surah) =>
      _active.remove(keyFor(reciterId, surah));

  /// للاختبارات فقط.
  static void resetForTests() => _active.clear();
}

/// تنسيق حجم الملف للعرض (بلا تبعية على الواجهة، قابل للاختبار).
String formatBytes(int bytes) {
  if (bytes <= 0) return '0 KB';
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024.0;
  if (kb < 1024) return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  final mb = kb / 1024.0;
  if (mb < 1024) return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  return '${(mb / 1024.0).toStringAsFixed(2)} GB';
}
