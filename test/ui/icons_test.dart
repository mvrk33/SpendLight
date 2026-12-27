import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart' show unsortedCategories;
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/category_look.dart';
import 'package:spendlight/ui/colour_math.dart';
import 'package:spendlight/ui/goal_look.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/svg_path.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';

const _palettes = {
  'light': Palette.day,
  'dark': Palette.night,
  'black': Palette.black,
};

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Palette palette = Palette.night,
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: themeFor(palette),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: child)),
        ),
      ),
    ),
  );

  test('every icon can be read and stays on its square', () {
    for (final icon in AppIcon.values) {
      for (final (data, room) in [
        (icon.line, icon.stroke / 2),
        if (icon.fill case final fill?) (fill, 0.0),
      ]) {
        final inside = const Rect.fromLTRB(0, 0, 24, 24).deflate(room);
        final parts = svgPath(data).computeMetrics().toList();
        expect(parts, isNotEmpty, reason: icon.name);
        for (final part in parts) {
          for (var i = 0; i <= 50; i++) {
            final point = part
                .getTangentForOffset(part.length * i / 50)!
                .position;
            expect(
              inside.contains(point),
              isTrue,
              reason: '${icon.name} $point',
            );
          }
        }
      }
    }
  });

  test('a step that nobody knows is not drawn as something else', () {
    expect(() => svgPath('M1 1Q2 2 3 3'), throwsFormatException);
  });

  test('saved categories keep their icons', () {
    // Never change a name here. They are in the data on people's phones.
    expect(categoryIcons.keys, [
      ...['groceries', 'eatingOut', 'coffee', 'transport', 'car', 'fuel'],
      ...['travel', 'shopping', 'clothes', 'home', 'utilities', 'phone'],
      ...['health', 'fitness', 'education', 'children', 'pets', 'family'],
      ...['gifts', 'giving', 'fun', 'games', 'subscriptions', 'loans'],
      ...['work', 'cash', 'cardBill', 'other'],
    ]);
    expect(categoryIcons.values.toSet(), hasLength(28));
    expect(GoalType.values.map(goalIcon).toSet(), hasLength(6));
  });

  test('an own icon wins, and an unknown one becomes dots', () {
    expect(categoryIcon(icon: 'pets', builtIn: 'home'), AppIcon.paw);
    expect(categoryIcon(builtIn: 'home'), AppIcon.home);
    expect(categoryIcon(icon: 'from a newer version'), AppIcon.dots);
    expect(categoryIcon(), AppIcon.dots);
  });

  test('categories that can hold anything take no side', () {
    expect(categoryTint(bucket: Bucket.need), MoneyTint.need);
    expect(categoryTint(bucket: Bucket.want, builtIn: 'fun'), MoneyTint.want);
    expect(categoryTint(), MoneyTint.neutral);
    for (final key in {...unsortedCategories, 'other'}) {
      expect(
        categoryTint(bucket: Bucket.want, builtIn: key),
        MoneyTint.neutral,
        reason: key,
      );
    }
  });

  test('icons stand out from their tiles', () {
    for (final palette in _palettes.values) {
      for (final tint in MoneyTint.values) {
        final tile = Color.alphaBlend(tint.tile(palette), palette.card);
        expect(contrast(tint.ink(palette), tile), greaterThan(4.5));
      }
    }
  });

  testWidgets('size and colour come from what is around', (tester) async {
    await show(
      tester,
      const IconTheme(
        data: IconThemeData(size: 30, color: Color(0xFF112233), opacity: 0.5),
        child: LineIcon(AppIcon.plus),
      ),
    );
    expect(tester.getSize(find.byType(LineIcon)), const Size.square(30));
    expect(
      find.byType(LineIcon),
      paints..path(
        color: const Color(0xFF112233).withValues(alpha: 0.5),
        style: PaintingStyle.stroke,
      ),
    );

    await show(
      tester,
      const LineIcon(
        AppIcon.basket,
        size: 20,
        color: Color(0xFF445566),
        stroke: 2.5,
      ),
    );
    expect(tester.getSize(find.byType(LineIcon)), const Size.square(20));
    expect(
      find.byType(LineIcon),
      paints
        ..path(color: const Color(0xFF445566).withValues(alpha: 0.24))
        ..path(color: const Color(0xFF445566), strokeWidth: 2.5),
    );
  });

  testWidgets('arrows turn around where people read from the right', (
    tester,
  ) async {
    Future<OffsetLayer> drawn(AppIcon icon, TextDirection direction) async {
      await show(
        tester,
        RepaintBoundary(key: ValueKey(icon), child: LineIcon(icon)),
        direction: direction,
      );
      return tester
              .renderObject(find.byKey(ValueKey(icon)))
              // ignore: invalid_use_of_protected_member
              .layer!
          as OffsetLayer;
    }

    const square = Rect.fromLTRB(0, 0, 24, 24);
    Future<void> compare(AppIcon turned, AppIcon plain) async {
      final wanted = await drawn(plain, TextDirection.ltr);
      final image = await wanted.toImage(square);
      await drawn(turned, TextDirection.rtl);
      await expectLater(
        find.byKey(ValueKey(turned)),
        matchesReferenceImage(image),
      );
      image.dispose();
    }

    await compare(AppIcon.previous, AppIcon.next);
    await compare(AppIcon.next, AppIcon.previous);
    await compare(AppIcon.check, AppIcon.check);
  });

  testWidgets('screen readers hear a label once, or nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      const Column(
        children: [
          LineIcon(AppIcon.lock, label: 'Locked'),
          LineIcon(AppIcon.home),
          IconTile(AppIcon.home, tint: MoneyTint.need),
        ],
      ),
    );
    expect(find.bySemanticsLabel(RegExp('.+')), findsOne);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Locked')),
      isSemantics(label: 'Locked', isImage: true),
    );
    semantics.dispose();
  });

  for (final MapEntry(key: name, value: palette) in _palettes.entries) {
    testWidgets('tiles and buttons on a small phone with large text, $name', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await show(
        tester,
        palette: palette,
        textScale: 2,
        Column(
          children: [
            ListTile(
              leading: const IconTile(AppIcon.basket, tint: MoneyTint.need),
              title: const Text('Monthly groceries from the market'),
              trailing: IconButton(
                onPressed: () {},
                tooltip: 'Close',
                icon: const LineIcon(AppIcon.close),
              ),
            ),
            for (final tint in MoneyTint.values)
              IconTile.category(AppIcon.paw, tint: tint),
            const IconTile.category(AppIcon.dots, size: 42),
            const NewTile(),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      // Fixed, so that a list of names keeps its room.
      expect(tester.getSize(find.byType(IconTile).first).width, 38);
      expect(tester.getSize(find.byType(IconTile).at(1)).width, 46);
      expect(tester.getSize(find.byType(IconTile).last).width, 42);
      expect(tester.getSize(find.byType(NewTile)).width, 46);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
