import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// اختبارات ربط (static wiring) — تحرس **مكان** استدعاءات الواجهة في الكود
/// الفعلي، لأن سلوك F11/F13 على الجهاز لا يمكن إثباته هنا.
///
/// ليست بديلًا عن اختبار الجهاز: هي حارس انحدار يمنع إعادة كسر الربط
/// (مثل عودة `_showInfo` في بطاقة المفضلة، أو تسجيل العادة عند فتح القارئ).
void main() {
  late String mainDart;
  late String moreScreen;

  setUpAll(() {
    mainDart = File('lib/main.dart').readAsStringSync();
    moreScreen = File('lib/screens/more_screen.dart').readAsStringSync();
  });

  group('F11 — بطاقة «المفضلة» تفتح شاشة حقيقية', () {
    test('MoreHubScreen يمرّر مصدر المفضلة إلى شاشة المفضلة', () {
      expect(moreScreen.contains("import 'favorites_screen.dart';"), isTrue);
      expect(moreScreen.contains('FavoritesScreen('), isTrue);
      expect(moreScreen.contains('favoritesProvider'), isTrue);
    });

    test('مسارات المفضلة كلها تستخدم الشاشة واحدة (لا نسخة مكرّرة)', () {
      // النسخة القديمة داخل main.dart حُذفت؛ الشاشة الموحّدة تُستدعى من درج
      // «المزيد» ومن تبويب «المزيد» معًا.
      expect(mainDart.contains('_buildFavoritesTab'), isFalse);
      expect(RegExp(r'FavoritesScreen\(').allMatches(mainDart).length, 1);
      expect(RegExp(r'FavoritesScreen\(').allMatches(moreScreen).length, 1);
    });

    test('التطبيق يمرّر المفضلة الفعلية من حالة الأذكار (بلا نسخة مهيأة جديدة)',
        () {
      expect(mainDart.contains('favoritesProvider:'), isTrue);
      expect(
        mainDart.contains(
            's.azkarList.where((ZikrItem z) => z.favorite).toList()'),
        isTrue,
      );
      // الإزالة تحفظ الحالة عبر المسار الموجود نفسه ولا تحذف الذكر.
      expect(mainDart.contains('onRemoveFavorite:'), isTrue);
      expect(
        mainDart.contains('setFavoriteAndSave(item, value: false)'),
        isTrue,
      );
      // لا مساس بمفتاح التخزين ولا بإعادة التهيئة.
      expect(mainDart.contains("remove('azkarState')"), isFalse);
    });

    test('شاشة المفضلة الجديدة تقرأ من الحالة ولا تخزّن نسخة خاصة', () {
      final favorites =
          File('lib/screens/favorites_screen.dart').readAsStringSync();
      expect(favorites.contains('widget.itemsProvider()'), isTrue);
      expect(favorites.contains('onRemoveFavorite'), isTrue);
      expect(favorites.contains('SharedPreferences'), isFalse);
    });
  });

  group('F13 — تسجيل عادة اليوم من حدث الاكتمال فقط', () {
    test('التسجيل مربوط بمنطق خالص قابل للاختبار', () {
      expect(mainDart.contains('DailyTaskCompletion.isCategoryComplete'), isTrue);
      expect(mainDart.contains('DailyTaskCompletion.plan'), isTrue);
      expect(mainDart.contains('DailyTaskUpdate'), isTrue);
      expect(mainDart.contains('DailyTaskCompletion.flagKeyFor'), isTrue);
    });

    test('استدعاء تسجيل الاكتمال يقع داخل فرع اكتمال الفئة', () {
      final int justFinished =
          mainDart.indexOf('final justFinished = item.count == item.target;');
      final int allDoneCheck = mainDart.indexOf(
          'final bool allDone =\n                                      DailyTaskCompletion.isCategoryComplete(');
      final int allDoneBranch =
          mainDart.indexOf('if (allDone) {', allDoneCheck);
      final int call = mainDart.indexOf('s.recordCategoryCompletion(');

      expect(justFinished, greaterThan(0));
      expect(allDoneCheck, greaterThan(justFinished));
      expect(allDoneBranch, greaterThan(allDoneCheck));
      expect(call, greaterThan(allDoneBranch));
      // الاستدعاء داخل نفس الفرع: بلا فاصل منطقي بين الشرط والاستدعاء.
      expect(call - allDoneBranch, lessThan(400));

      // لا استدعاء آخر خارج هذا الموقع.
      expect(
        RegExp(r's\.recordCategoryCompletion\(').allMatches(mainDart).length,
        1,
      );
    });

    test('لا تسجيل عند فتح القارئ أو فتح الفئة (initState/الفتح)', () {
      final int open = mainDart.indexOf('void _openCategoryReader(');
      expect(open, greaterThan(0));
      final String openBody =
          mainDart.substring(open, mainDart.indexOf('AzkarReaderScreen(', open));
      expect(openBody.contains('recordCategoryCompletion'), isFalse);
      expect(openBody.contains('recordDailyActivity'), isFalse);

      final int readerState = mainDart.indexOf('class _AzkarReaderScreenState');
      final int build = mainDart.indexOf('Widget build(', readerState);
      final String lifecycle = mainDart.substring(readerState, build);
      expect(lifecycle.contains('recordCategoryCompletion'), isFalse);
      expect(lifecycle.contains('recordDailyActivity'), isFalse);
    });

    test('تمرير الفئة المسجَّلة هو فئة القارئ نفسها', () {
      final int call = mainDart.indexOf('s.recordCategoryCompletion(');
      final String after = mainDart.substring(call, call + 120);
      expect(after.contains('widget.category'), isTrue);
    });

    test('مفاتيح العادة والتاريخ تُكتب في التخزين (بلا مفاتيح جديدة)', () {
      expect(mainDart.contains("p.setBool('taskMorningDone', taskMorningDone)"), isTrue);
      expect(mainDart.contains("p.setBool('taskEveningDone', taskEveningDone)"), isTrue);
      expect(mainDart.contains("p.setBool('taskSleepDone', taskSleepDone)"), isTrue);
      expect(mainDart.contains("p.setString('tasksDate', tasksDate)"), isTrue);
      // الحفظ اليومي يستخدم المفاتيح الموجودة فقط.
      expect(
        RegExp(r"setBool\('task[A-Za-z]+Done'").allMatches(mainDart).length,
        greaterThanOrEqualTo(3),
      );
    });

    test('إنجاز العادة لا يستدعي المواظبة ولا يلمس حقولها', () {
      final int start = mainDart
          .indexOf('  void recordCategoryCompletion(String category) {');
      expect(start, greaterThan(0));
      final int end =
          mainDart.indexOf('  Future<bool> saveFavoritesNow()', start);
      expect(end, greaterThan(start));
      final String body = mainDart.substring(start, end);

      expect(body.contains('recordDailyActivity'), isFalse,
          reason: 'لا يجوز توسيع تعريف المواظبة من مسار إنجاز العادة');
      expect(body.contains('currentStreak'), isFalse);
      expect(body.contains('bestStreak'), isFalse);
      expect(body.contains('lastActiveDate'), isFalse);
      expect(body.contains('saveAllState'), isFalse,
          reason: 'الحفظ الشامل يكتب المواظبة؛ يُكتب مفاتيح المهام فقط');
      // يكتب مفاتيح المهام الموجودة فقط.
      expect(body.contains("setBool('taskMorningDone'"), isTrue);
      expect(body.contains("setBool('taskEveningDone'"), isTrue);
      expect(body.contains("setBool('taskSleepDone'"), isTrue);
      expect(body.contains("setString('tasksDate'"), isTrue);
      // لا يوجد أي تمرير لتصنيف إلى المواظبة في التطبيق كله.
      expect(mainDart.contains('completedCategory'), isFalse);

      // الفئة بلا عادة تُفحص **قبل** أي تعديل على tasksDate أو تصفير الأعلام.
      final int guard = body.indexOf('if (currentKey == null) return;');
      final int firstMutation = body.indexOf('tasksDate = today;');
      expect(guard, greaterThan(0));
      expect(firstMutation, greaterThan(guard),
          reason: 'لا تغيير في tasksDate قبل التأكد أن للفئة عادة');
    });

    test('مسار المواظبة القديم (ختم السور) كما هو', () {
      // سورة الملك/الكهف تضبط علمها ثم تُحدّث المواظبة بالطريقة القديمة.
      final int surah =
          mainDart.indexOf('if (surahNum == 67) s.taskMulkDone = true;');
      expect(surah, greaterThan(0));
      final String around = mainDart.substring(surah, surah + 320);
      expect(around.contains('s.taskKahfDone = true;'), isTrue);
      expect(around.contains('s.recordDailyActivity();'), isTrue);
      // المواظبة نفسها بلا وسيط وبلا منطق عادات داخلها.
      final int def = mainDart.indexOf('  void recordDailyActivity() {');
      expect(def, greaterThan(0));
      final String streakBody =
          mainDart.substring(def, mainDart.indexOf('saveAllState();', def));
      expect(streakBody.contains('currentStreak += 1'), isTrue);
      expect(streakBody.contains('bestStreak = currentStreak'), isTrue);
      expect(streakBody.contains('lastActiveDate = today'), isTrue);
      expect(streakBody.contains('taskMorningDone'), isFalse);
      expect(streakBody.contains('taskEveningDone'), isFalse);
      expect(streakBody.contains('taskSleepDone'), isFalse);
    });

    test('المواظبة تُستدعى من مسار ختم السور فقط', () {
      expect(
        RegExp(r's\.recordDailyActivity\(').allMatches(mainDart).length,
        1,
        reason: 'لا مسار جديد يغيّر المواظبة',
      );
    });
  });

  group('F12 — لا زر نجمة بلا وصف دلالي', () {
    test('القارئ يستخدم الزر الموحّد ذا الوصف المتغيّر', () {
      expect(mainDart.contains('FavoriteStarButton('), isTrue);
      expect(mainDart.contains("import 'widgets/favorite_star_button.dart';"),
          isTrue);
      expect(mainDart.contains('إضافة إلى المفضلة'), isTrue);
      expect(mainDart.contains('إزالة من المفضلة'), isTrue);
    });

    test('الزر الموحّد يضع الوصف في شجرة الوصول مع حالة التبديل', () {
      final star =
          File('lib/widgets/favorite_star_button.dart').readAsStringSync();
      expect(star.contains('Semantics('), isTrue);
      expect(star.contains('toggled:'), isTrue);
      expect(star.contains('label: label'), isTrue);
      expect(star.contains('tooltip:'), isTrue);
      expect(star.contains('currentLabel'), isTrue);
    });
  });

  group('F11 — الحفظ الفوري للمفضلة في الكود الفعلي', () {
    test('التطبيق يوفّر حفظًا فوريًا بانتظار الكتابة ويعيد نجاحها', () {
      expect(mainDart.contains('Future<bool> saveFavoritesNow()'), isTrue);
      expect(mainDart.contains('FavoritesStore.saveNow(widget.prefs, azkarList)'),
          isTrue);
      expect(mainDart.contains('final bool ok = await saveFavoritesNow();'), isTrue);
      final store =
          File('lib/services/favorites_store.dart').readAsStringSync();
      expect(store.contains('static Future<bool> saveWith('), isTrue);
      expect(store.contains('saveWith(items, prefs.setString)'), isTrue);
      expect(store.contains("'azkarState'"), isTrue);
    });

    test('النجمة في القارئ تُظهر رسالة خفيفة عند الفشل (بلا نافذة منبثقة)', () {
      final int star = mainDart.indexOf('FavoriteStarButton(');
      expect(star, greaterThan(0));
      final String block = mainDart.substring(star, star + 1800);
      expect(block.contains('ScaffoldMessenger.of(context)'), isTrue);
      expect(block.contains('تعذّر حفظ التغيير، حاول مرة أخرى'), isTrue);
      expect(block.contains('SnackBar('), isTrue);
      // بلا نافذة منبثقة/حوار في مسار النجمة.
      expect(block.contains('showDialog'), isFalse);
      expect(block.contains('AlertDialog'), isFalse);
      // التراجع قبل الرسالة: الحالة السابقة تُعاد ثم تُعرض الرسالة.
      expect(block.contains('setFavoriteAndSave'), isTrue);
      expect(block.contains('if (!ok)'), isTrue);
    });

    test('الحفظ المؤجّل يقرأ الحالة وقت المؤقّت (لا يكتب حالة قديمة)', () {
      final int light = mainDart.indexOf('  void saveLightState() {');
      expect(light, greaterThan(0));
      final int end = mainDart.indexOf('  void saveAzkarEditsOnly()', light);
      final String body = mainDart.substring(light, end);
      final int timer = body.indexOf('Timer(const Duration(milliseconds: 450)');
      final int encode = body.indexOf('jsonEncode(azkarList');
      expect(timer, greaterThan(0));
      expect(encode, greaterThan(timer),
          reason: 'ترميز azkarState داخل رد نداء المؤقّت: يقرأ الذاكرة وقت التنفيذ');
      // المسار المؤجّل لا يستدعي الحفظ الفوري ولا العكس.
      expect(body.contains('saveFavoritesNow'), isFalse);
      expect(body.contains('FavoritesStore'), isFalse);
    });

    test('النجمة في القارئ تستخدم المسار الذي يتراجع عند فشل الحفظ', () {
      final int star = mainDart.indexOf('FavoriteStarButton(');
      final int call = mainDart.indexOf('s.setFavoriteAndSave(', star);
      expect(star, greaterThan(0));
      expect(call, greaterThan(star));
      expect(call - star, lessThan(1200));
      // التراجع نفسه موجود في دالة الحالة.
      final int setter = mainDart.indexOf(
          'Future<bool> setFavoriteAndSave(ZikrItem item, {required bool value}) async {');
      expect(setter, greaterThan(0));
      final String body = mainDart.substring(
          setter, mainDart.indexOf('return ok;', setter));
      expect(body.contains('if (!ok)'), isTrue);
      expect(body.contains('item.favorite = previous;'), isTrue);
      expect(body.contains('setState'), isTrue);
    });

    test('إزالة المفضلة في الشاشة والدرج تستخدم الحفظ الفوري', () {
      expect(
        RegExp(r'await s\.setFavoriteAndSave\(').allMatches(mainDart).length,
        greaterThanOrEqualTo(3),
        reason: 'النجمة + تبويب المزيد + الدرج',
      );
      final favorites =
          File('lib/screens/favorites_screen.dart').readAsStringSync();
      // الشاشة تنتظر انتهاء الحفظ قبل اعتبار الإزالة منتهية.
      expect(favorites.contains('await widget.onRemoveFavorite(item)'), isTrue);
      expect(
        favorites.contains('Future<bool> Function(ZikrItem item) onRemoveFavorite'),
        isTrue,
      );
      // فشل الحفظ: لا إخفاء للعنصر + إبلاغ المستخدم.
      expect(favorites.contains('if (!ok && mounted)'), isTrue);
      expect(favorites.contains('تعذّر حفظ التغيير'), isTrue);
    });

    test('بقية الحفظ (العدادات/التسبيح) لم تصبح فورية', () {
      final int light = mainDart.indexOf('  void saveLightState() {');
      expect(light, greaterThan(0));
      final String body = mainDart.substring(light, light + 700);
      expect(body.contains('Timer(const Duration(milliseconds: 450)'), isTrue);
      expect(body.contains('await'), isFalse);
    });
  });
}
