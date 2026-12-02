import '../data/azkar_data.dart';

/// قرار «هل نسجّل إنجاز العادة اليومية؟» — منطق خالص بلا واجهة ولا تخزين،
/// حتى يُختبر مباشرة (F13).
///
/// القواعد الملزمة:
/// 1. لا إنجاز عند فتح الفئة أو مجرد زيارة القارئ — فقط عند اكتمالها.
/// 2. «الاكتمال» = كل عناصر الفئة بلغت هدفها (`count >= target`) وعنصر واحد على الأقل.
/// 3. التسجيل مرة واحدة لكل فئة في اليوم (علامة العادة تمنع التكرار).
class DailyTaskCompletion {
  const DailyTaskCompletion._();

  /// فئة القارئ ⇒ مفتاح العادة اليومية في `SharedPreferences`.
  ///
  /// الفئات غير المذكورة (صلاة، نوم، استيقاظ…) تُحدّث المواظبة لكن ليس لها
  /// صف عادة في «المهام اليومية».
  static const Map<String, String> flagByCategory = <String, String>{
    'morning': 'taskMorningDone',
    'evening': 'taskEveningDone',
    'sleep': 'taskSleepDone',
  };

  static String? flagKeyFor(String category) =>
      flagByCategory[category.trim().toLowerCase()];

  /// هل اكتملت كل أذكار الفئة؟
  static bool isCategoryComplete(Iterable<ZikrItem> items) {
    final List<ZikrItem> list = items.toList(growable: false);
    if (list.isEmpty) return false;
    return list.every((ZikrItem z) => z.count >= z.target);
  }

  /// التسجيل مسموح فقط عند الاكتمال ولمرة واحدة (في اليوم نفسه).
  static bool shouldRecord({
    required bool allDone,
    required bool alreadyRecorded,
  }) =>
      allDone && !alreadyRecorded;

  /// خطة تحديث «المهام اليومية» عند اكتمال فئة.
  ///
  /// **لا تحتوي أي حقل مواظبة** (سلسلة/أفضل سلسلة/آخر نشاط): إنجاز العادة
  /// منفصل تمامًا عن المواظبة، ولا يغيّر أيًّا منها.
  static DailyTaskUpdate plan({
    required String category,
    required String tasksDate,
    required String today,
    required bool alreadyRecorded,
  }) {
    final String? key = flagKeyFor(category);
    if (key == null) {
      // فئة بلا عادة: لا كتابة، ولا تصفير، ولا تغيير في tasksDate
      // حتى لو كان التاريخ مختلفًا عن اليوم.
      return const DailyTaskUpdate();
    }
    final bool newDay = tasksDate != today;
    final bool recordedToday = !newDay && alreadyRecorded;
    final bool writesFlag =
        shouldRecord(allDone: true, alreadyRecorded: recordedToday);
    return DailyTaskUpdate(
      flagKey: writesFlag ? key : null,
      newDay: newDay,
      dateToPersist: newDay ? today : null,
    );
  }
}

/// ما يجب كتابته في التخزين بعد اكتمال فئة — مفاتيح المهام فقط.
class DailyTaskUpdate {
  const DailyTaskUpdate({
    this.flagKey,
    this.newDay = false,
    this.dateToPersist,
  });

  /// مفتاح العادة المراد ضبطه، أو `null` إن لم يكن هناك ما يُكتب.
  final String? flagKey;

  /// هل بدأ يوم جديد (يلزم تصفير صف المهام)؟
  final bool newDay;

  /// التاريخ الجديد الذي يُكتب في `tasksDate` (فقط عند تغيّر اليوم).
  final String? dateToPersist;

  bool get writesFlag => flagKey != null;
}
