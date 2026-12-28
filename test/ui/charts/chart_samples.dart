import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/category_look.dart';
import 'package:spendlight/ui/charts/day_by_day.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/limit_bar.dart';
import 'package:spendlight/ui/charts/money_blocks.dart';
import 'package:spendlight/ui/charts/plan_blocks.dart';
import 'package:spendlight/ui/charts/six_months.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/surfaces.dart';
import 'package:spendlight/ui/theme.dart';

/// The month of the design: April 2027, on the 12th.
final today = Day(2027, 4, 12);
final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(today);
final march = calendar.before(april);
final format = MoneyFormat('INR', const Locale('en', 'IN'));
final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);

Entry spend(
  int amount,
  Day day, {
  String? category = 'groceries',
  Bucket? bucket = Bucket.need,
  EntryKind kind = EntryKind.expense,
}) => Entry(
  id: '$day$amount$category',
  kind: kind,
  amount: amount,
  day: day,
  categoryId: category,
  bucket: bucket,
);

FixedItem bill(
  int amount,
  String category, {
  bool isPaid = true,
  Bucket bucket = Bucket.need,
}) => FixedItem(
  id: '$category$amount',
  name: category,
  planned: amount,
  categoryId: category,
  bucket: bucket,
  status: isPaid ? FixedStatus.paid : FixedStatus.open,
);

InsightMonth monthOf(
  Period period, {
  List<FixedItem> fixed = const [],
  List<Entry> entries = const [],
  int saved = 0,
  BalanceCheck? check,
}) => InsightMonth(
  period: period,
  summary: MonthSummary.of(
    MonthInput(
      period: period,
      salary: 6000000,
      salaryState: SalaryState.received,
      fixed: fixed,
      entries: entries,
      check: check,
      goalMoves: [
        if (saved > 0)
          GoalMove(
            kind: GoalMoveKind.setAside,
            amount: saved,
            day: period.start,
          ),
      ],
    ),
    today: today,
  ),
  isEmpty: fixed.isEmpty && entries.isEmpty && saved == 0,
  needsSetup: false,
  hasSpending: entries.isNotEmpty,
);

final aprilBills = [
  bill(1800000, 'home'),
  bill(700000, 'loans'),
  bill(100000, 'utilities', isPaid: false),
  bill(250000, 'utilities', isPaid: false),
  bill(350000, 'family', isPaid: false),
];

final aprilMonth = monthOf(
  april,
  fixed: aprilBills,
  entries: [
    spend(245000, Day(2027, 4, 3)),
    spend(62000, Day(2027, 4, 9), category: 'eatingOut', bucket: Bucket.want),
    spend(18050, Day(2027, 4, 10), category: 'transport'),
    spend(124900, Day(2027, 4, 11), category: 'shopping', bucket: Bucket.want),
    spend(9000, today, category: 'eatingOut', bucket: Bucket.want),
  ],
);

/// Adds up to what March had in the design, day by day.
final marchMonth = monthOf(
  march,
  fixed: [bill(1400000, 'home')],
  saved: 610000,
  entries: [
    for (final (day, amount, bucket) in [
      (1, 48000, Bucket.need),
      (4, 71000, Bucket.need),
      (7, 94000, Bucket.want),
      (10, 121218, Bucket.want),
      (13, 45782, Bucket.need),
      (16, 76000, Bucket.need),
      (19, 100000, Bucket.want),
      (22, 122000, Bucket.need),
      (25, 57000, Bucket.need),
      (28, 76500, Bucket.want),
    ])
      spend(amount, march.start.addDays(day - 1), bucket: bucket),
  ],
);

/// November to April.
final sixMonths = [
  for (final (back, needs, wants, saved) in [
    (5, 2535000, 390000, 960000),
    (4, 2500000, 460000, 860000),
    (3, 2390000, 390000, 790000),
    (2, 2250000, 570000, 680000),
    (1, 2215000, 460000, 610000),
  ])
    monthOf(
      calendar.step(april, -back),
      saved: saved,
      entries: [
        spend(needs, calendar.step(april, -back).start),
        spend(
          wants,
          calendar.step(april, -back).start.addDays(3),
          bucket: Bucket.want,
        ),
      ],
    ),
  aprilMonth,
];

const order = [
  'groceries',
  'eatingOut',
  'transport',
  'shopping',
  'home',
  'utilities',
  'family',
  'loans',
];

AppIcon iconOf(String? id) => categoryIcon(builtIn: id);

/// One chart on a card or, with [isHero], in a hero, as on its page.
Widget chartPage(
  Widget chart, {
  Palette palette = Palette.night,
  double textSize = 1,
  bool isBold = false,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: themeFor(palette),
  localizationsDelegates: Texts.localizationsDelegates,
  locale: dateRegions.first,
  supportedLocales: dateRegions,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textSize), boldText: isBold),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(body: SingleChildScrollView(child: chart)),
);

Widget blocks(
  InsightMonth month, {
  MoneyFormat? money,
  bool asTable = false,
  ValueChanged<String?>? onOpen,
}) => Builder(
  builder: (context) => MoneyBlocks(
    summary: month.summary,
    order: order,
    nameOf: (id) => id == null
        ? Texts.of(context).noCategory
        : categoryName(Texts.of(context), builtIn: id),
    iconOf: iconOf,
    format: money ?? format,
    asTable: asTable,
    onOpen: onOpen ?? (_) {},
  ),
);

Widget dayByDay(
  InsightMonth month,
  InsightMonth before, {
  Day? on,
  MoneyFormat? money,
  bool asTable = false,
}) => DayByDay(
  month: month,
  before: before,
  today: on ?? today,
  firstLogged: null,
  format: money ?? format,
  asTable: asTable,
);

Widget columns({
  List<InsightMonth>? months,
  ValueChanged<int>? onChosen,
  MoneyFormat? money,
  bool asTable = false,
}) => SixMonths(
  months: months ?? sixMonths,
  chosen: 5,
  today: today,
  firstLogged: null,
  oldest: (months ?? sixMonths).first.period,
  format: money ?? format,
  onChosen: onChosen ?? (_) {},
  planned: 1000000,
  asTable: asTable,
);

PlanPart part(
  String name,
  int amount, {
  bool isShort = false,
  VoidCallback? onTap,
}) => (
  name: name,
  icon: AppIcon.plane,
  amount: amount,
  isShort: isShort,
  onTap: onTap ?? () {},
);

Widget plan(List<PlanPart> parts, {MoneyFormat? money, int unused = 0}) =>
    Builder(
      builder: (context) => CustomPaint(
        painter: HeroPainter(Palette.of(context)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: HeroColours(
            child: PlanBlocks(
              parts: parts,
              format: money ?? format,
              unused: unused,
            ),
          ),
        ),
      ),
    );

final fourGoals = [
  part('Rainy day', 300000),
  part('Goa trip', 360000),
  part('Gift', 166700),
  part('New phone', 173300, isShort: true),
];

Widget card(Widget child) => Builder(
  builder: (context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
    padding: const EdgeInsets.all(12),
    decoration: Palette.of(context).cardBox(),
    child: child,
  ),
);

Widget everything({MoneyFormat? money, bool asTable = false}) => Builder(
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      plan(fourGoals, money: money, unused: 200000),
      card(blocks(aprilMonth, money: money, asTable: asTable)),
      card(dayByDay(aprilMonth, marchMonth, money: money, asTable: asTable)),
      card(columns(money: money, asTable: asTable)),
      card(
        Column(
          children: [
            LimitBar(
              name: 'Needs',
              amount: 3463050,
              limit: 3000000,
              tint: MoneyTint.need,
              format: money ?? format,
              onTap: () {},
            ),
            LimitBar(
              name: 'Wants',
              amount: 195900,
              limit: 1800000,
              tint: MoneyTint.want,
              format: money ?? format,
            ),
          ],
        ),
      ),
    ],
  ),
);

void setSize(WidgetTester tester, double width, double height) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}
