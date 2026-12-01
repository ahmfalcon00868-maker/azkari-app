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
      expect(mainDart.contains('item.favorite = false;'), isTrue);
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
      expect(mainDart.contains('DailyTaskCompletion.shouldRecord'), isTrue);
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

    test('لا يستدعي التسجيل بالتصنيف إلا من المسار المُصلَح', () {
      expect(
        RegExp(r'recordDailyActivity\(completedCategory:')
            .allMatches(mainDart)
            .length,
        1,
        reason: 'التمرير بالتصنيف يجب أن يكون من داخل recordCategoryCompletion فقط',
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
}
