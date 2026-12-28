import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/year_review.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/category_look.dart';
import 'package:spendlight/ui/charts/chart_parts.dart';
import 'package:spendlight/ui/charts/year_categories.dart';
import 'package:spendlight/ui/charts/year_months.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/palette.dart';

import '../../../tool/preview_test.dart' show loadFonts;
import 'chart_samples.dart';

/// January to April. In March more came back than was spent on something.
final _review = YearReview.of(
  year: 2027,
  months: [
    for (final month in sixMonths.sublist(2, 4)) month,
    monthOf(
      march,
      fixed: [bill(1400000, 'home')],
      saved: 610000,
      entries: [
        for (final (index, id) in order.indexed)
          spend(20000 * (index + 1), Day(2027, 3, 2 + index), category: id),
        spend(5000, Day(2027, 3, 20), category: 'gifts'),
        spend(
          9000,
          Day(2027, 3, 21),
          category: 'fun',
          kind: EntryKind.moneyBack,
        ),
      ],
      check: BalanceCheck(inHand: 2000000, day: Day(2027, 3, 31), at: 1),
    ),
    aprilMonth,
  ],
  before: const <InsightMonth>[],
  today: today,
  firstLogged: null,
);

Widget _charts({MoneyFormat? money, bool asTable = false, int? most}) =>
    Builder(
      builder: (context) => Column(
        children: [
          card(
            YearMonths(
              months: _review.months,
              firstLogged: null,
              format: money ?? format,
              asTable: asTable,
            ),
          ),
          card(
            YearCategories(
              totals: _review.totals,
              order: order,
              lookOf: (id) => (
                name: categoryName(Texts.of(context), builtIn: id),
                icon: iconOf(id),
                tint: MoneyTint.need,
              ),
              format: money ?? format,
              asTable: asTable,
              most: most,
            ),
          ),
        ],
      ),
    );

void main() {
  setUpAll(loadFonts);

  testWidgets('nothing overflows in any size, width or direction', (
    tester,
  ) async {
    for (final width in [320.0, 390.0, 700.0]) {
      for (final size in [1.0, 1.3, 2.0]) {
        for (final direction in TextDirection.values) {
          for (final asTable in [false, true]) {
            setSize(tester, width, 6000);
            await tester.pumpWidget(
              chartPage(
                _charts(asTable: asTable),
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

  testWidgets('each month is told in words', (tester) async {
    final handle = tester.ensureSemantics();
    setSize(tester, 390, 2000);
    await tester.pumpWidget(chartPage(_charts()));
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^April 2027, so far\. Money in ₹60,000\. Bills ₹32,000\. '
          r'Spending ₹4,589\.50\. Set aside ₹0\. Left over ₹23,410\.50$',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('small categories unfold, or share a row on paper', (
    tester,
  ) async {
    setSize(tester, 390, 4000);
    await tester.pumpWidget(chartPage(_charts()));
    expect(find.text('Gifts'), findsNothing);
    await tester.tap(find.textContaining('Show all'));
    await tester.pump();
    expect(find.text('Gifts'), findsOneWidget);
    expect(find.text('Spending you did not log'), findsOneWidget);
    expect(find.text('More came back than was spent'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(chartPage(_charts(most: 5)));
    expect(find.textContaining('Show all'), findsNothing);
    expect(find.text('6 more'), findsOneWidget);
  });

  testWidgets('hidden amounts give nothing away', (tester) async {
    setSize(tester, 390, 2000);
    await tester.pumpWidget(chartPage(_charts(money: hidden)));
    expect(find.byType(HiddenChart), findsNWidgets(2));
    expect(find.text('Home'), findsNothing);
  });

  for (final palette in [Palette.night, Palette.day, Palette.black]) {
    testWidgets('all words can be read, ${palette.background}', (tester) async {
      final handle = tester.ensureSemantics();
      setSize(tester, 600, 3000);
      await tester.pumpWidget(chartPage(_charts(), palette: palette));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('months are named in a few words', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      chartPage(
        Builder(
          builder: (inner) {
            context = inner;
            return const SizedBox();
          },
        ),
      ),
    );
    List<Period> months(List<int> numbers) => [
      for (final number in numbers) calendar.containing(Day(2027, number, 1)),
    ];
    expect(monthList(context, months([1, 2, 3, 6])), 'Jan\u2013Mar, Jun');
    expect(monthList(context, months([4, 5])), 'Apr, May');
    expect(yearName(context, 2027), '2027');
    expect(monthLetter(context, 9), 'S');
  });
}
