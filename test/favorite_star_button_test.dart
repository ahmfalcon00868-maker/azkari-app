import 'package:flutter/material.dart';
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
    await tester.pumpWidget(harness(isFavorite: false));
    await tester.pumpAndSettle();

    expect(find.byTooltip('إضافة إلى المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إزالة من المفضلة'), findsNothing);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
  });

  testWidgets('F12 — عند التفضيل: الوصف يتغيّر إلى «إزالة من المفضلة»',
      (tester) async {
    await tester.pumpWidget(harness(isFavorite: true));
    await tester.pumpAndSettle();

    expect(find.byTooltip('إزالة من المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إزالة من المفضلة'), findsOneWidget);
    expect(find.bySemanticsLabel('إضافة إلى المفضلة'), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('F12 — الوصف يتبدّل فعليًا بعد الضغط (زر واحد، حالتان)',
      (tester) async {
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
  });

  testWidgets('F12 — الزر يظهر في شجرة الوصول كزر قابل للنقر بحالة تبديل',
      (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final SemanticsTester semantics = SemanticsTester(tester);
    var taps = 0;

    await tester.pumpWidget(harness(
      isFavorite: false,
      onPressed: () => taps += 1,
    ));
    await tester.pumpAndSettle();

    expect(
      semantics,
      includesNodeWith(
        label: 'إضافة إلى المفضلة',
        flags: <SemanticsFlag>[
          SemanticsFlag.isButton,
          SemanticsFlag.hasToggledState,
        ],
        actions: <SemanticsAction>[SemanticsAction.tap],
      ),
    );

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(taps, 1);

    semantics.dispose();
    handle.dispose();
  });

  testWidgets('F12 — عند التفضيل تكون حالة التبديل «محدد»', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final SemanticsTester semantics = SemanticsTester(tester);

    await tester.pumpWidget(harness(isFavorite: true));
    await tester.pumpAndSettle();

    expect(
      semantics,
      includesNodeWith(
        label: 'إزالة من المفضلة',
        flags: <SemanticsFlag>[
          SemanticsFlag.isButton,
          SemanticsFlag.hasToggledState,
          SemanticsFlag.isToggled,
        ],
      ),
    );

    semantics.dispose();
    handle.dispose();
  });
}
