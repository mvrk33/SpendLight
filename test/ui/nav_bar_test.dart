import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import 'show.dart';

void main() {
  const icons = [AppIcon.wallet, AppIcon.plane, AppIcon.calendar, AppIcon.grid];
  final add = find.byTooltip('Add expense');

  Widget page(
    List<String> names, {
    int selected = 0,
    bool isLeftHanded = false,
    ValueChanged<int>? onSelected,
    VoidCallback? onAdd,
    VoidCallback? onRow,
    int rows = 30,
  }) => Scaffold(
    extendBody: true,
    body: Builder(
      builder: (context) => ListView(
        padding: EdgeInsets.only(bottom: roomBelow(context)),
        children: [
          for (var i = 0; i < rows; i++)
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

  const three = ['Month', 'Plan', 'More'];
  const four = ['Month', 'Plan', 'Insights', 'More'];

  // Before the font is there: thin letters are too faint in the small picture
  // that contrast is measured on.
  testWidgets('is accessible', (tester) async {
    for (final isDark in [true, false]) {
      for (final (names, width, scale) in [
        (three, 390.0, 1.0),
        (four, 320.0, 2.0),
      ]) {
        await show(
          tester,
          // Not beneath the bar, where only half of a letter may be seen.
          page(names, rows: 5),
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
    setUpAll(loadFonts);

    testWidgets('lies where the design has it', (tester) async {
      await show(tester, page(four));
      // Above the lower edge, with Add in the middle.
      expect(
        tester.getRect(add),
        const Rect.fromLTWH(195 - 22, 844 - 62 + 9, 46, 46),
      );
      final first = tester.getRect(find.widgetWithText(InkWell, 'Month'));
      final last = tester.getRect(find.widgetWithText(InkWell, 'More'));
      expect(first.left, 390 - last.right);
      expect(first.height, greaterThanOrEqualTo(48));
      expect(last.bottom, lessThanOrEqualTo(844));
    });

    testWidgets('keeps clear of the buttons of the phone', (tester) async {
      await show(tester, page(three), bottom: 48);
      expect(tester.getRect(add).bottom, 844 - 48 - 7);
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
      await tester.tap(find.text('More'));
      await tester.tap(add);
      expect((chosen.single, added, rows), (2, 1, 0));
      // Above the bar the page can still be pressed.
      await tester.tapAt(const Offset(200, 844 - 110));
      expect(rows, 1);
    });

    testWidgets('leaves room for the last line of the page', (tester) async {
      await show(tester, page(three));
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.widgetWithText(InkWell, 'Row 29')).bottom,
        lessThanOrEqualTo(tester.getRect(add).top),
      );
    });

    testWidgets('Add moves under the left thumb', (tester) async {
      for (final direction in TextDirection.values) {
        await show(tester, page(four), direction: direction);
        expect(tester.getCenter(add).dx, closeTo(195, 1));
      }
      await show(tester, page(four, isLeftHanded: true));
      expect(tester.getCenter(add).dx, lessThan(90));
    });

    testWidgets('the first tab comes first in right to left text', (
      tester,
    ) async {
      await show(tester, page(three), direction: TextDirection.rtl);
      expect(
        tester.getCenter(find.text('Month')).dx,
        greaterThan(tester.getCenter(find.text('Plan')).dx),
      );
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
