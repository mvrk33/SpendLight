import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/limit_bar.dart';
import 'package:spendlight/ui/charts/plan_blocks.dart';
import 'package:spendlight/ui/charts/chart_parts.dart';
import 'package:spendlight/ui/charts/money_blocks.dart';
import 'package:spendlight/ui/drawing.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/palette.dart';

import '../../../tool/preview_test.dart' show loadFonts;
import '../show.dart' show findIcon;
import 'chart_samples.dart';

void main() {
  // The widths of the real letters decide what fits.
  setUpAll(loadFonts);

  test('sizes follow the amounts, but none is below its smallest', () {
    expect(sizesFor(100, [3, 1], [10, 10]), [75, 25]);
    expect(sizesFor(100, [97, 2, 1], [10, 10, 10]), [80, 10, 10]);
    // Raising one can push another below its own.
    final sizes = sizesFor(100, [70, 18, 12], [10, 17, 30]);
    expect(sizes[2], 30);
    expect(sizes[1], 17);
    expect(sizes.reduce((a, b) => a + b), closeTo(100, 1e-9));
  });

  for (final palette in [Palette.night, Palette.day]) {
    for (final (width, size) in [(390.0, 1.0), (320.0, 1.0), (320.0, 2.0)]) {
      testWidgets('everybody can reach the charts: '
          '${palette.brightness.name}, $width wide, text $size', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        setSize(tester, width, 4200);
        await tester.pumpWidget(
          chartPage(everything(), palette: palette, textSize: size),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  }

  testWidgets('nothing overflows in any size, width or direction', (
    tester,
  ) async {
    for (final width in [320.0, 360.0, 600.0]) {
      for (final size in [1.0, 1.15, 1.3, 1.5, 2.0]) {
        for (final direction in TextDirection.values) {
          for (final asTable in [false, true]) {
            setSize(tester, width, 4600);
            await tester.pumpWidget(
              chartPage(
                everything(asTable: asTable),
                textSize: size,
                isBold: true,
                direction: direction,
              ),
            );
            expect(tester.takeException(), isNull);
          }
        }
      }
    }
  });

  testWidgets('hidden amounts give nothing away', (tester) async {
    final handle = tester.ensureSemantics();
    setSize(tester, 390, 1400);
    await tester.pumpWidget(chartPage(everything(money: hidden)));
    expect(find.textContaining('₹'), findsNothing);
    expect(
      find.text('Charts are hidden together with your amounts.'),
      findsNWidgets(3),
    );
    expect(find.bySemanticsLabel('Rainy day, Amount hidden'), findsOneWidget);
    // All goals look as large as each other, also the one that gets less.
    final widths = {
      for (final icon
          in find
              .descendant(
                of: find.byType(PlanBlocks),
                matching: find.byType(InkWell),
              )
              .evaluate())
        (icon.size!.width * 10).round(),
    };
    expect(widths, hasLength(1));
    // And no bar beside the dots.
    expect(
      find.descendant(
        of: find.byType(LimitBar),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.size.height == 10,
        ),
      ),
      findsNothing,
    );
    handle.dispose();
  });

  group('the blocks', () {
    testWidgets('are as large as their money', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(chartPage(card(blocks(aprilMonth))));
      expect(find.text('49%'), findsOneWidget);
      expect(find.text('3 more'), findsOneWidget);
      expect(find.text('₹2,139.50'), findsOneWidget);
      double areaOf(String name) {
        final size = tester.getSize(
          find.ancestor(of: find.text(name), matching: find.byType(InkWell)),
        );
        return size.width * size.height;
      }

      expect(areaOf('Home'), greaterThan(areaOf('Loans')));
      expect(areaOf('Loans'), greaterThan(areaOf('Utilities')));
      expect(areaOf('Utilities'), closeTo(areaOf('Family'), 40));
      expect(areaOf('Utilities'), greaterThan(areaOf('Groceries')));
      expect(areaOf('Home') / areaOf('Loans'), closeTo(18 / 7, 0.25));
    });

    testWidgets('open their category', (tester) async {
      final opened = <String?>[];
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(card(blocks(aprilMonth, onOpen: opened.add))),
      );
      await tester.tap(find.text('Home'));
      await tester.tap(find.text('Family'));
      expect(opened, ['home', 'family']);
    });

    testWidgets('list the small categories on request', (tester) async {
      final handle = tester.ensureSemantics();
      setSize(tester, 390, 800);
      await tester.pumpWidget(chartPage(card(blocks(aprilMonth))));
      expect(find.text('Shopping'), findsNothing);
      await tester.tap(find.text('3 more'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping'), findsOneWidget);
      expect(find.text('₹1,249'), findsOneWidget);
      expect(find.text('₹710'), findsOneWidget);
      expect(find.text('₹180.50'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('3 more, ₹2,139.50')),
        isSemantics(isButton: true, isExpanded: true, hasExpandedState: true),
      );
      await tester.tap(find.text('3 more'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping'), findsNothing);
      handle.dispose();
    });

    testWidgets('put the rest last, however much it is', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(
          card(
            blocks(
              monthOf(
                april,
                entries: [
                  for (final (i, id) in order.indexed)
                    spend(100000 - i * 1000, april.start, category: id),
                ],
              ),
            ),
          ),
        ),
      );
      double bottomOf(Finder text) => tester
          .getRect(find.ancestor(of: text, matching: find.byType(InkWell)))
          .bottom;
      final end = tester.getRect(find.byType(MoneyBlocks)).bottom;
      expect(bottomOf(find.textContaining(' more')), closeTo(end, 1));
    });

    testWidgets('are said in full', (tester) async {
      final handle = tester.ensureSemantics();
      setSize(tester, 390, 800);
      await tester.pumpWidget(chartPage(card(blocks(aprilMonth))));
      for (final label in [
        'Home, ₹18,000, 49%',
        'Loans, ₹7,000',
        'Utilities, ₹3,500, ₹3,500 not paid yet',
        'Bills not paid yet, ₹7,000',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      handle.dispose();
    });

    testWidgets('are a list with large text, with every category', (
      tester,
    ) async {
      setSize(tester, 320, 2400);
      await tester.pumpWidget(chartPage(card(blocks(aprilMonth)), textSize: 2));
      expect(find.textContaining('more'), findsNothing);
      expect(find.byType(ChartRow), findsNWidgets(8));
    });

    testWidgets('are fewer or a list where amounts would not fit', (
      tester,
    ) async {
      final rich = monthOf(
        april,
        entries: [
          for (final (i, id) in order.indexed)
            spend(98765432150 - i, april.start, category: id),
        ],
      );
      for (final width in [320.0, 390.0]) {
        setSize(tester, width, 1200);
        await tester.pumpWidget(chartPage(card(blocks(rich))));
        expect(tester.takeException(), isNull);
        expect(find.textContaining('₹98,76,54,321'), findsWidgets);
      }
    });

    testWidgets('show what nobody logged and what came back', (tester) async {
      setSize(tester, 390, 900);
      final month = monthOf(
        april,
        check: BalanceCheck(inHand: 2000000, day: today, at: 5),
        entries: [
          spend(1500000, april.start),
          spend(
            30000,
            april.start,
            category: 'shopping',
            kind: EntryKind.moneyBack,
          ),
        ],
      );
      await tester.pumpWidget(chartPage(card(blocks(month))));
      expect(find.text('Not logged'), findsOneWidget);
      expect(find.text('More came back than was spent'), findsOneWidget);
      expect(find.text('−₹300'), findsOneWidget);

      await tester.pumpWidget(chartPage(card(blocks(month, asTable: true))));
      expect(find.text('Spending you did not log'), findsOneWidget);
    });

    testWidgets('a single category or none at all', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(
          card(blocks(monthOf(april, entries: [spend(100, april.start)]))),
        ),
      );
      expect(find.text('100%'), findsOneWidget);
      await tester.pumpWidget(chartPage(card(blocks(monthOf(april)))));
      expect(find.byType(InkWell), findsNothing);
    });
  });

  group('day by day', () {
    testWidgets('compares the same number of finished days', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(card(dayByDay(aprilMonth, marchMonth))),
      );
      expect(
        find.text('First 11 days: ₹4,499.50. March had ₹3,342.18.'),
        findsOneWidget,
      );
    });

    testWidgets('names the days when they differ', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(card(dayByDay(marchMonth, sixMonths[3]))),
      );
      expect(
        find.text('All 31 days: ₹8,115. February had ₹28,200 in 28 days.'),
        findsOneWidget,
      );
    });

    testWidgets('says nothing about the month before when that is not fair', (
      tester,
    ) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(
          card(
            dayByDay(
              monthOf(april, entries: [spend(5000, april.start)]),
              marchMonth,
              on: april.start.addDays(1),
            ),
          ),
        ),
      );
      expect(find.text('So far: ₹50'), findsOneWidget);
      expect(find.textContaining('March'), findsNothing);
    });

    testWidgets('is a table with large text', (tester) async {
      setSize(tester, 320, 1600);
      await tester.pumpWidget(
        chartPage(card(dayByDay(aprilMonth, marchMonth)), textSize: 2),
      );
      expect(find.text('First 7 days of April'), findsOneWidget);
      expect(find.text('March: ₹2,130'), findsOneWidget);
    });
  });

  group('six months', () {
    testWidgets('are said month by month and chosen with a tap', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final chosen = <int>[];
      setSize(tester, 390, 800);
      await tester.pumpWidget(chartPage(card(columns(onChosen: chosen.add))));
      final last = find.bySemanticsLabel(
        'April 2027, so far. Needs ₹34,630.50. Wants ₹1,959. Savings ₹0. '
        '₹10,000 planned',
      );
      expect(
        tester.getSemantics(last),
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      await tester.tap(find.bySemanticsLabel(RegExp('^November 2026')));
      expect(chosen, [0]);
      handle.dispose();
    });

    testWidgets('can still be tapped on a narrow phone', (tester) async {
      final chosen = <int>[];
      setSize(tester, 320, 800);
      await tester.pumpWidget(chartPage(card(columns(onChosen: chosen.add))));
      await tester.tap(find.text('Jan'), warnIfMissed: false);
      expect(chosen, [2]);
    });

    testWidgets('tell an unfinished month from a full one', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(chartPage(card(columns())));
      const outline = 'An outline is a month that is not complete.';
      expect(find.text(outline), findsNothing);
      await tester.pumpWidget(
        chartPage(
          card(
            columns(
              months: [
                monthOf(
                  calendar.step(april, -5),
                  fixed: [bill(2000000, 'home')],
                ),
                ...sixMonths.sublist(1),
              ],
            ),
          ),
        ),
      );
      expect(find.text(outline), findsOneWidget);
    });

    testWidgets('one month alone is told in words', (tester) async {
      setSize(tester, 390, 800);
      await tester.pumpWidget(
        chartPage(
          card(
            columns(
              months: [
                for (var i = 5; i > 0; i--) monthOf(calendar.step(april, -i)),
                aprilMonth,
              ],
            ),
          ),
        ),
      );
      expect(find.text('Needs, wants and savings'), findsOneWidget);
      expect(find.text('₹34,630.50'), findsOneWidget);
    });
  });

  group('the plan', () {
    testWidgets('gives each goal its share and opens it', (tester) async {
      var opened = false;
      setSize(tester, 390, 400);
      await tester.pumpWidget(
        chartPage(
          plan([
            part('A', 100000),
            part('B', 300000, onTap: () => opened = true),
          ]),
        ),
      );
      double widthOf(String text) => tester
          .getSize(
            find.ancestor(of: find.text(text), matching: find.byType(InkWell)),
          )
          .width;
      expect(widthOf('₹3,000') / widthOf('₹1,000'), closeTo(3, 0.05));
      await tester.tap(find.text('₹3,000'));
      expect(opened, isTrue);
    });

    testWidgets('folds the goals that do not fit', (tester) async {
      final handle = tester.ensureSemantics();
      setSize(tester, 320, 400);
      await tester.pumpWidget(
        chartPage(plan([for (var i = 1; i <= 7; i++) part('Goal $i', 100000)])),
      );
      expect(find.text('4 more'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Goal 4, ₹1,000.*Goal 7, ₹1,000')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('leaves out goals without money, and shows what is free', (
      tester,
    ) async {
      setSize(tester, 390, 400);
      await tester.pumpWidget(
        chartPage(plan([part('A', 100000), part('B', 0)], unused: 50000)),
      );
      expect(findIcon(AppIcon.plane), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('₹500'), findsOneWidget);
      await tester.pumpWidget(chartPage(plan([part('B', 0)])));
      expect(find.byType(InkWell), findsNothing);
    });
  });

  testWidgets('a limit is said in one go', (tester) async {
    final handle = tester.ensureSemantics();
    setSize(tester, 390, 400);
    await tester.pumpWidget(
      chartPage(
        LimitBar(
          name: 'Needs',
          amount: 3463050,
          limit: 3000000,
          tint: MoneyTint.need,
          format: format,
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Needs\s+₹34,630.50 of ₹30,000')),
      findsOneWidget,
    );
    handle.dispose();
  });
}
