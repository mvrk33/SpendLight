import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/text_styles.dart';

import 'show.dart';

void main() {
  const icons = [AppIcon.gauge, AppIcon.flag, AppIcon.bars, AppIcon.history];
  final add = find.byTooltip('Add expense');

  Widget page(
    List<String> names, {
    int selected = 0,
    bool isLeftHanded = false,
    ValueChanged<int>? onSelected,
    VoidCallback? onAdd,
    VoidCallback? onRow,
  }) => Scaffold(
    extendBody: true,
    body: Builder(
      builder: (context) => ListView(
        padding: EdgeInsets.only(bottom: roomBelow(context)),
        children: [
          for (var i = 0; i < 30; i++)
            InkWell(
              onTap: onRow,
              child: SizedBox(height: 60, child: Text('Row $i')),
            ),
        ],
      ),
    ),
    bottomNavigationBar: NavBar(
      tabs: [
        for (final (index, name) in names.indexed)
          (icon: icons[index], name: name),
      ],
      selected: selected,
      onSelected: onSelected ?? (_) {},
      onAdd: onAdd ?? () {},
      isLeftHanded: isLeftHanded,
    ),
  );

  const three = ['Month', 'Plan', 'Insights'];
  const four = [...three, 'Activity'];

  // Before the font is there: thin letters are too faint in the small picture
  // that contrast is measured on.
  testWidgets('is accessible', (tester) async {
    for (final isDark in [true, false]) {
      for (final (names, width, scale) in [
        (three, 390.0, 1.0),
        (four, 320.0, 2.0),
        (['Month'], 320.0, 2.0),
      ]) {
        await show(
          tester,
          page(names),
          width: width,
          textScale: scale,
          isDark: isDark,
        );
        await expectAccessible(tester);
      }
    }
  });

  group('with the real font', () {
    // How wide the names are decides how the bar is laid out.
    setUpAll(
      () =>
          (FontLoader(fontName)..addFont(
                File('assets/fonts/AnekLatin.ttf')
                    .readAsBytes()
                    .then(ByteData.sublistView),
              ))
              .load(),
    );

    testWidgets('lies where the design has it', (tester) async {
      await show(tester, page(three));
      expect(
        tester.getRect(add),
        const Rect.fromLTWH(390 - 20 - 64, 844 - 18 - 64, 64, 64),
      );
      final first = tester.getRect(find.widgetWithText(InkWell, 'Month'));
      expect(first.top, 844 - 18 - 64 + 5);
      expect(first.height, 54);
      expect(first.left, 25);
    });

    testWidgets('keeps clear of the buttons of the phone', (tester) async {
      await show(tester, page(three), bottom: 48);
      expect(tester.getRect(add).bottom, 844 - 48);
    });

    testWidgets('says what was tapped, and nothing below it is', (
      tester,
    ) async {
      final chosen = <int>[];
      var added = 0;
      var rows = 0;
      await show(
        tester,
        page(
          three,
          onSelected: chosen.add,
          onAdd: () => added++,
          onRow: () => rows++,
        ),
      );
      await tester.tap(find.text('Insights'));
      await tester.tap(add);
      // Between the tabs and Add, and below them.
      await tester.tapAt(const Offset(300, 844 - 50));
      await tester.tapAt(const Offset(200, 844 - 8));
      expect((chosen.single, added, rows), (2, 1, 0));
      // Where the page fades out it can still be pressed.
      await tester.tapAt(const Offset(200, 844 - 90));
      expect(rows, 1);
    });

    testWidgets('leaves room for the last line of the page', (tester) async {
      await show(tester, page(three));
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.widgetWithText(InkWell, 'Row 29')).bottom,
        lessThanOrEqualTo(tester.getRect(add).top - 20),
      );
    });

    testWidgets('changes sides for the left hand, also from right to left', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await show(tester, page(three), direction: direction);
        expect(tester.getCenter(add).dx, greaterThan(300));
        await show(
          tester,
          page(three, isLeftHanded: true),
          direction: direction,
        );
        expect(tester.getCenter(add).dx, lessThan(90));
      }
    });

    testWidgets('the first tab comes first in right to left text', (
      tester,
    ) async {
      await show(tester, page(three), direction: TextDirection.rtl);
      expect(
        tester.getCenter(find.text('Month')).dx,
        greaterThan(tester.getCenter(find.text('Plan')).dx),
      );
      // The pill as well.
      final pill = tester.getRect(
        find.descendant(
          of: find.byType(AnimatedAlign),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(pill.contains(tester.getCenter(find.text('Month'))), isTrue);
    });

    testWidgets('Month alone needs no tabs', (tester) async {
      var added = 0;
      await show(tester, page(['Month'], onAdd: () => added++));
      expect(find.text('Month'), findsNothing);
      await tester.tap(find.text('Add expense'));
      expect(added, 1);
    });

    testWidgets('tells screen readers which tab is open', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, page(three, selected: 1));
      final node = tester.getSemantics(find.text('Plan'));
      expect(node.label, 'Plan\nTab 2 of 3');
      expect(node.flagsCollection.isSelected, Tristate.isTrue);
      expect(node.role, SemanticsRole.tab);
      semantics.dispose();
    });

    testWidgets('names stay inside their tabs', (tester) async {
      for (final names in [three, four]) {
        for (final width in [320.0, 360.0, 390.0, 1200.0]) {
          for (final scale in [1.0, 1.3, 2.0]) {
            await show(
              tester,
              page(names, selected: names.length - 1),
              width: width,
              textScale: scale,
            );
            expect(tester.takeException(), isNull);
            for (final name in names) {
              final text = find.text(name);
              final tab = tester.getRect(find.widgetWithText(InkWell, name));
              expect(tab.contains(tester.getRect(text).topLeft), isTrue);
              expect(
                tester.getSize(text).width,
                lessThanOrEqualTo(tab.width - 4),
                reason: '$name at $width and $scale',
              );
            }
          }
        }
      }
    });
  });
}
