import 'dart:io';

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
      for (final data in [icon.line, ?icon.solid]) {
        final inside = const Rect.fromLTRB(0, 0, 256, 256);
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
      ...['health', 'care', 'fitness', 'education', 'children', 'pets'],
      ...['family'],
      ...['gifts', 'giving', 'fun', 'games', 'subscriptions', 'loans'],
      ...['work', 'cash', 'cardBill', 'other'],
    ]);
    expect(categoryIcons.values.toSet(), hasLength(29));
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

  test('icons without a picture stand out from their tiles', () {
    for (final palette in [..._palettes.values, Palette.header]) {
      for (final tint in MoneyTint.values) {
        for (final tile in [
          palette.card,
          for (final below in [palette.card, palette.surface])
            Color.alphaBlend(palette.field, below),
        ]) {
          expect(
            contrast(tint.ink(palette), tile),
            greaterThan(4.5),
            reason: '$tint',
          );
        }
      }
    }
  });

  testWidgets('every picture that an icon asks for is there', (tester) async {
    final there = {
      for (final file in Directory('assets/icons3d').listSync())
        file.uri.pathSegments.last,
    };
    final asked = <String>{};
    for (final icon in AppIcon.values) {
      await show(tester, IconPicture(icon));
      for (final image in tester.widgetList<Image>(find.byType(Image))) {
        asked.add((image.image as AssetImage).assetName.split('/').last);
      }
    }
    expect(asked, there);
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
        style: PaintingStyle.fill,
      ),
    );

    await show(
      tester,
      const LineIcon(AppIcon.basket, size: 20, color: Color(0xFF445566)),
    );
    expect(tester.getSize(find.byType(LineIcon)), const Size.square(20));
    expect(find.byType(LineIcon), paints..path(color: const Color(0xFF445566)));
  });

  testWidgets('arrows turn around where people read from the right', (
    tester,
  ) async {
    /// How strong each dot is, row by row.
    Future<List<List<int>>> drawn(AppIcon icon, TextDirection direction) async {
      final key = GlobalKey();
      await show(
        tester,
        RepaintBoundary(key: key, child: LineIcon(icon)),
        direction: direction,
      );
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await box.toImage();
        final bytes = (await image.toByteData())!;
        final size = image.width;
        image.dispose();
        return [
          for (var y = 0; y < size; y++)
            [
              for (var x = 0; x < size; x++)
                bytes.getUint8((y * size + x) * 4 + 3),
            ],
        ];
      }))!;
    }

    for (final (icon, turns) in [
      (AppIcon.previous, true),
      (AppIcon.undo, true),
      (AppIcon.check, false),
    ]) {
      final plain = await drawn(icon, TextDirection.ltr);
      final turned = await drawn(icon, TextDirection.rtl);
      for (final (y, row) in plain.indexed) {
        final wanted = turns ? row.reversed.toList() : row;
        for (final (x, dot) in wanted.indexed) {
          expect(turned[y][x], closeTo(dot, 12), reason: '${icon.name} $x $y');
        }
      }
    }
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
      expect(tester.getSize(find.byType(IconTile).first).width, 40);
      expect(tester.getSize(find.byType(IconTile).at(1)).width, 50);
      expect(tester.getSize(find.byType(IconTile).last).width, 42);
      expect(tester.getSize(find.byType(NewTile)).width, 50);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
