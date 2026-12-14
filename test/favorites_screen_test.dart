import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/data/azkar_data.dart';
import 'package:azkari/screens/favorites_screen.dart';

ZikrItem zikr({
  int id = 1,
  String text = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
  String source = 'رواه مسلم',
}) =>
    ZikrItem(
      id: id,
      category: 'morning',
      categoryLabel: 'أذكار الصباح',
      text: text,
      source: source,
      target: 3,
      favorite: true,
    );

Widget harness({
  required List<ZikrItem> Function() provider,
  required Future<bool> Function(ZikrItem) onRemove,
  String lang = 'ar',
}) {
  return MaterialApp(
    home: FavoritesScreen(
      itemsProvider: provider,
      onRemoveFavorite: onRemove,
      lang: lang,
      isDarkMode: true,
      fontScale: 1.0,
    ),
  );
}

void main() {
  testWidgets('F11 — تظهر الأذكار المفضلة المحفوظة فعلًا', (tester) async {
    final saved = <ZikrItem>[
      zikr(id: 11, text: 'ذكر محفوظ أول', source: 'مصدر أول'),
      zikr(id: 22, text: 'ذكر محفوظ ثانٍ', source: 'مصدر ثانٍ'),
    ];
    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
    ));
    await tester.pumpAndSettle();

    expect(find.text('ذكر محفوظ أول'), findsOneWidget);
    expect(find.text('ذكر محفوظ ثانٍ'), findsOneWidget);
    expect(find.text('مصدر أول'), findsOneWidget);
    expect(find.text('لا توجد أذكار مفضلة بعد'), findsNothing);
  });

  testWidgets('F11 — تظهر الحالة الفارغة عند عدم وجود مفضلة (بلا فقدان بيانات)',
      (tester) async {
    final saved = <ZikrItem>[zikr(id: 33)]..first.favorite = false;
    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
    ));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد أذكار مفضلة بعد'), findsOneWidget);
    // لا حذف ولا إعادة تهيئة: العنصر ما زال في المصدر.
    expect(saved.length, 1);
    expect(saved.first.favorite, isFalse);
  });

  testWidgets('F11 — الإزالة تُمرَّر للخارج وتحدّث القائمة دون حذف الذكر',
      (tester) async {
    final saved = <ZikrItem>[
      zikr(id: 11, text: 'ذكر محفوظ أول'),
      zikr(id: 22, text: 'ذكر محفوظ ثانٍ'),
    ];
    final removed = <ZikrItem>[];

    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (item) async {
        removed.add(item);
        item.favorite = false; // نفس ما ينفّذه التطبيق (احتفاظ بالذكر)
        return true;
      },
    ));
    await tester.pumpAndSettle();
    expect(find.byType(IconButton), findsNWidgets(2));

    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-11')),
      matching: find.byType(IconButton),
    ));
    await tester.pumpAndSettle();

    expect(removed.length, 1);
    expect(removed.single.id, 11);
    expect(find.text('ذكر محفوظ أول'), findsNothing);
    expect(find.text('ذكر محفوظ ثانٍ'), findsOneWidget);
    // الذكر لم يُحذف من المصدر، فقط أُزيل تفضيله.
    expect(saved.length, 2);
    expect(saved.first.favorite, isFalse);
  });

  testWidgets('F11 — القائمة تُقرأ من المصدر عند كل بناء (لا نسخة قديمة)',
      (tester) async {
    final saved = <ZikrItem>[zikr(id: 44, text: 'ذكر أضيف لاحقًا')]
      ..first.favorite = false;

    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
    ));
    await tester.pumpAndSettle();
    expect(find.text('ذكر أضيف لاحقًا'), findsNothing);

    // محاكاة إضافة تفضيل من مكان آخر في التطبيق ثم إعادة البناء.
    saved.first.favorite = true;
    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
    ));
    await tester.pumpAndSettle();
    expect(find.text('ذكر أضيف لاحقًا'), findsOneWidget);
  });

  testWidgets('F11 — كل زر إزالة يحمل وصفًا دلاليًا', (tester) async {
    final saved = <ZikrItem>[zikr(id: 11)];
    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
    ));
    await tester.pumpAndSettle();

    expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
  });

  testWidgets('F11 — الترجمة الإنجليزية تعمل', (tester) async {
    final saved = <ZikrItem>[zikr(id: 11, text: 'Saved zikr')];
    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (_) async => true,
      lang: 'en',
    ));
    await tester.pumpAndSettle();

    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Saved zikr'), findsOneWidget);
  });

  testWidgets('F11 — الإزالة لا تُعتبر منتهية قبل اكتمال الحفظ',
      (tester) async {
    final saved = <ZikrItem>[zikr(id: 11, text: 'ذكر محفوظ أول')];
    final Completer<void> saveFinished = Completer<void>();

    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (item) async {
        await saveFinished.future; // محاكاة كتابة بطيئة في التخزين
        item.favorite = false;
        return true;
      },
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-11')),
      matching: find.byType(IconButton),
    ));
    await tester.pump();

    // أثناء الحفظ: العنصر ما زال ظاهرًا، والزر معطّل ومؤشّر تقدّم ظاهر.
    expect(find.text('ذكر محفوظ أول'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final IconButton button = tester.widget<IconButton>(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-11')),
      matching: find.byType(IconButton),
    ));
    expect(button.onPressed, isNull);

    // الضغط مرة أخرى أثناء الحفظ لا يُنفّذ إزالة ثانية.
    await tester.tap(find.byType(IconButton), warnIfMissed: false);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    saveFinished.complete();
    await tester.pumpAndSettle();
    expect(find.text('ذكر محفوظ أول'), findsNothing);
    expect(find.text('لا توجد أذكار مفضلة بعد'), findsOneWidget);
  });

  testWidgets('F11 — فشل الحفظ: العنصر يبقى مفضلًا ولا يختفي', (tester) async {
    final saved = <ZikrItem>[zikr(id: 11, text: 'ذكر محفوظ أول')];

    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      // فشل حفظ: الذاكرة تعود للحالة السابقة كما يفعل التطبيق.
      onRemove: (item) async {
        item.favorite = false;
        final bool ok = false;
        if (!ok) item.favorite = true; // تراجع
        return ok;
      },
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-11')),
      matching: find.byType(IconButton),
    ));
    await tester.pumpAndSettle();

    // لم تُحذف ولم تختفِ: ما زالت مفضلة وظاهرة، ورسالة الخطأ ظاهرة.
    expect(find.text('ذكر محفوظ أول'), findsOneWidget);
    expect(saved.single.favorite, isTrue);
    expect(find.textContaining('تعذّر حفظ التغيير'), findsOneWidget);
    // الزر عاد قابلًا للضغط بعد انتهاء المحاولة.
    final IconButton button = tester.widget<IconButton>(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-11')),
      matching: find.byType(IconButton),
    ));
    expect(button.onPressed, isNotNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('F11 — نجاح الحفظ: العنصر يختفي بلا رسالة خطأ', (tester) async {
    final saved = <ZikrItem>[zikr(id: 12, text: 'ذكر محفوظ ثانٍ')];

    await tester.pumpWidget(harness(
      provider: () => saved.where((z) => z.favorite).toList(),
      onRemove: (item) async {
        item.favorite = false;
        return true;
      },
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byKey(const ValueKey<String>('favorite-12')),
      matching: find.byType(IconButton),
    ));
    await tester.pumpAndSettle();

    expect(find.text('ذكر محفوظ ثانٍ'), findsNothing);
    expect(find.textContaining('تعذّر حفظ التغيير'), findsNothing);
  });
}
