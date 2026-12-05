import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:azkari/widgets/favorite_star_button.dart';

Widget harness({required bool isFavorite, VoidCallback? onPressed}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: FavoriteStarButton(
          isFavorite: isFavorite,
          onPressed: onPressed ?? () {},
          addLabel: 'إضافة إلى المفضلة',
          removeLabel: 'إزالة من المفضلة',
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('F12 — عند عدم التفضيل: وصف «إضافة إلى المفضلة»', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(isFavorite: false));
    await tester.pumpAndSettle();

    expect(find.byTooltip('إضافة إلى المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إزالة من المفضلة'), findsNothing);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    handle.dispose();
  });

  testWidgets('F12 — عند التفضيل: الوصف يتغيّر إلى «إزالة من المفضلة»',
      (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(harness(isFavorite: true));
    await tester.pumpAndSettle();

    expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إزالة من المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    handle.dispose();
  });

  testWidgets('F12 — الوصف يتبدّل فعليًا بعد الضغط (زر واحد، حالتان)',
      (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    bool favorite = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return FavoriteStarButton(
                isFavorite: favorite,
                addLabel: 'إضافة إلى المفضلة',
                removeLabel: 'إزالة من المفضلة',
                onPressed: () => setState(() => favorite = !favorite),
              );
            },
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsOneWidget);

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(favorite, isTrue);
    expect(find.bySemanticsLabel('إزالة من المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsNothing);

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(favorite, isFalse);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('F12 — عقدة الوصول: زر + وصف + إجراء نقر + حالة تبديل غير محددة',
      (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    var taps = 0;

    await tester.pumpWidget(harness(
      isFavorite: false,
      onPressed: () => taps += 1,
    ));
    await tester.pumpAndSettle();

    final SemanticsData data = _nodeData(tester, 'إضافة إلى المفضلة');
    expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.hasFlag(SemanticsFlag.hasToggledState), isTrue);
    expect(data.hasFlag(SemanticsFlag.isToggled), isFalse);

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('F12 — عقدة الوصول: الحالة «محدد» عند التفضيل', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    await tester.pumpWidget(harness(isFavorite: true));
    await tester.pumpAndSettle();

    final SemanticsData data = _nodeData(tester, 'إزالة من المفضلة');
    expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
    expect(data.hasFlag(SemanticsFlag.hasToggledState), isTrue);
    expect(data.hasFlag(SemanticsFlag.isToggled), isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);

    handle.dispose();
  });
}

/// يبحث في شجرة الوصول عن عقدة بوصف معيّن ويعيد بياناتها.
SemanticsData _nodeData(WidgetTester tester, String label) {
  final SemanticsOwner owner = tester.binding.pipelineOwner.semanticsOwner!;
  SemanticsData? found;
  void visit(SemanticsNode node) {
    final SemanticsData data = node.getSemanticsData();
    if (data.label == label) found = data;
    node.visitChildren((SemanticsNode child) {
      visit(child);
      return true;
    });
  }

  visit(owner.rootSemanticsNode!);
  expect(found, isNotNull, reason: 'لا توجد عقدة وصول بوصف «$label»');
  return found!;
}
