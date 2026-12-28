/// Draws every shared part of the look to `build/gallery`, with made-up data and
/// real fonts, in dark and light. `month` is the whole Month page put together.
///
/// Run with: flutter test tool/gallery_test.dart
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_steps.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/amount_stepper.dart';
import 'package:spendlight/ui/beam.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/cards.dart';
import 'package:spendlight/ui/category_look.dart';
import 'package:spendlight/ui/charts/plan_blocks.dart';
import 'package:spendlight/ui/coming_up.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/day_choice.dart';
import 'package:spendlight/ui/empty_state.dart';
import 'package:spendlight/ui/goal_art.dart';
import 'package:spendlight/ui/fact_row.dart';
import 'package:spendlight/ui/goal_chart.dart';
import 'package:spendlight/ui/goal_picture.dart';
import 'package:spendlight/ui/goal_scene.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/lamp_colours.dart';
import 'package:spendlight/ui/ledger.dart';
import 'package:spendlight/ui/limit_bar.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/money_text.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/pill_choice.dart';
import 'package:spendlight/ui/pill.dart';
import 'package:spendlight/ui/pin_pad.dart';
import 'package:spendlight/ui/section_header.dart';
import 'package:spendlight/ui/sheet.dart';
import 'package:spendlight/ui/suggestion_card.dart';
import 'package:spendlight/ui/surfaces.dart';
import 'package:spendlight/ui/text_styles.dart';
import 'package:spendlight/ui/theme.dart';

import '../test/ui/charts/chart_samples.dart' as charts;
import '../test/ui/sample_month.dart';
import 'preview_test.dart' show loadFonts;

final _money = MoneyFormat('INR', const Locale('en', 'IN'));
final _today = Day(2027, 4, 12);

void _nothing() {}

Widget _icon(AppIcon icon, String name) =>
    IconButton(onPressed: _nothing, icon: LineIcon(icon), tooltip: name);

/// A page of the bar, by its place there.
Widget _tab(int place, Widget page) => Scaffold(
  extendBody: true,
  body: page,
  bottomNavigationBar: NavBar(
    tabs: const [
      (icon: AppIcon.gauge, name: 'Month'),
      (icon: AppIcon.flag, name: 'Plan'),
      (icon: AppIcon.bars, name: 'Insights'),
    ],
    selected: place,
    onSelected: (_) {},
    onAdd: _nothing,
  ),
);

Widget _month({
  bool hasSuggestion = false,
  bool isLarge = false,
  MonthSummary? summary,
}) {
  final month = summary ?? sampleMonth();
  return _tab(
    0,
    HeroPage(
      title: isLarge ? 'Apr 2027' : 'April 2027',
      actions: [
        if (!isLarge) _icon(AppIcon.previous, 'Previous month'),
        if (!isLarge) _icon(AppIcon.next, 'Next month'),
        _icon(AppIcon.gear, 'Settings'),
      ],
      folded: FoldedLamp(summary: month, format: _money),
      hero: Column(
        children: [
          Lamp(
            summary: month,
            format: _money,
            period: sampleApril,
            today: _today,
            onTap: _nothing,
            onAddSalary: _nothing,
          ),
          if (isLarge) const SizedBox(height: 22),
          Ledger(
            summary: month,
            format: _money,
            onFixed: _nothing,
            onSpent: _nothing,
            onSetAside: _nothing,
            outlook: hasSuggestion || isLarge
                ? null
                : (
                    lead: 'If it goes like your last 4 months:',
                    text: '₹3,000 to ₹9,500 left at the end',
                    amounts: '₹3,000 to ₹9,500',
                    onTap: _nothing,
                  ),
          ),
        ],
      ),
      overlapping: !hasSuggestion ? null : _suggestion,
      slivers: [
        SliverList.list(
          children: [
            Section(
              header: const SectionHeader(
                title: 'Coming up',
                note: '₹7,000 to pay',
                link: 'All bills',
                onLink: _nothing,
              ),
              child: const ComingUpStrip(
                children: [
                  ComingUpTile(
                    icon: AppIcon.wallet,
                    tint: MoneyTint.saving,
                    name: 'Salary',
                    details: 'Not in yet',
                    amount: '₹60,000',
                    action: "It's in",
                    onAction: _nothing,
                  ),
                  ComingUpTile(
                    icon: AppIcon.wifi,
                    name: 'Internet',
                    details: '15 April',
                    amount: '₹1,000',
                    action: 'Mark paid',
                    onAction: _nothing,
                  ),
                  ComingUpTile(
                    icon: AppIcon.bolt,
                    name: 'Electricity',
                    details: '18 April',
                    amount: '₹2,500',
                    action: 'Mark paid',
                    onAction: _nothing,
                  ),
                ],
              ),
            ),
            Section(
              header: SectionHeader(
                title: 'Spending',
                action: _icon(AppIcon.search, 'Search'),
                link: 'See all',
                onLink: _nothing,
              ),
              child: const GroupedList(
                children: [
                  ListRow(
                    leading: IconTile(AppIcon.cup, tint: MoneyTint.want),
                    title: 'Coffee with Anu',
                    details: 'Today, eating out',
                    amount: '₹90',
                    onTap: _nothing,
                  ),
                  ListRow(
                    leading: IconTile(AppIcon.bag, tint: MoneyTint.want),
                    title: 'Running shoes',
                    details: 'Yesterday, shopping',
                    amount: '₹1,249',
                    onTap: _nothing,
                  ),
                  ListRow(
                    leading: IconTile(AppIcon.basket, tint: MoneyTint.need),
                    title: 'Monthly groceries',
                    details: '3 April, groceries',
                    amount: '₹2,450',
                    onTap: _nothing,
                  ),
                  ListRow(
                    leading: IconTile(AppIcon.cash),
                    title: 'Cash',
                    details: '2 April',
                    amount: '₹800.50',
                    onTap: _nothing,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

const _suggestion = SuggestionCard(
  icon: AppIcon.basket,
  tint: MoneyTint.need,
  text:
      'Monthly groceries, about ₹2,450 around the 3rd. Make it a fixed '
      'expense?',
  reason: 'Because you added this 3 months in a row.',
  accept: 'Make it a bill',
  onAccept: _nothing,
  onDecline: _nothing,
  onStop: _nothing,
);

Widget _add() => Builder(
  builder: (context) => ColoredBox(
    color: Palette.of(context).background,
    child: Material(
      type: MaterialType.transparency,
      child: CustomPaint(
        painter: PagePainter(Palette.of(context).hero),
        child: Column(
          children: [
            HeroColours(
              child: SafeArea(
                bottom: false,
                child: Builder(
                  builder: (context) => Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: SheetTitle('Add expense'),
                      ),
                      SizedBox(
                        height: 86,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: BigAmount.typed(
                                '180',
                                format: _money,
                                style: TextStyles.of(context).typedMoney,
                              ),
                            ),
                            const SizedBox(width: 7),
                            const DecoratedBox(
                              decoration: ShapeDecoration(
                                color: LampColours.cursor,
                                shape: StadiumBorder(),
                              ),
                              child: SizedBox(width: 3, height: 54),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Beam(
                          summary: sampleMonth(spent: 476950),
                          format: _money,
                          typed: 18000,
                          hasLegend: false,
                          hasHalo: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MoneyText(
                        'Leaves ₹23,230.50',
                        strong: const ['₹23,230.50'],
                        style: TextStyles.of(context).label
                            .copyWith(fontSize: 18, height: 23 / 18),
                      ),
                      MoneyText(
                        'about ₹1,290 a day from tomorrow',
                        strong: const ['₹1,290'],
                        style: TextStyles.of(context).bodySoft,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: SheetPanel(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          DayChoice(
                            day: _today,
                            today: _today,
                            onChanged: (_) {},
                            onOther: _nothing,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 52),
                    Wrap(
                      runSpacing: 5,
                      children: [
                        for (final (key, tint) in const [
                          ('groceries', MoneyTint.need),
                          ('eatingOut', MoneyTint.want),
                          ('transport', MoneyTint.need),
                          ('shopping', MoneyTint.want),
                          ('home', MoneyTint.need),
                          ('utilities', MoneyTint.need),
                          ('health', MoneyTint.need),
                          ('fun', MoneyTint.want),
                          ('family', MoneyTint.need),
                          ('gifts', MoneyTint.want),
                          ('loans', MoneyTint.need),
                          ('cash', MoneyTint.neutral),
                          ('cardBill', MoneyTint.neutral),
                          ('other', MoneyTint.neutral),
                          ('new', MoneyTint.neutral),
                        ])
                          SizedBox(
                            width: 74,
                            height: 67,
                            child: Column(
                              spacing: 3,
                              children: [
                                key == 'new'
                                    ? const NewTile()
                                    : IconTile.category(
                                        categoryIcon(builtIn: key),
                                        tint: tint,
                                      ),
                                Builder(
                                  builder: (context) => Text(
                                    key == 'new'
                                        ? 'New'
                                        : categoryName(
                                            Texts.of(context),
                                            builtIn: key,
                                          ),
                                    style: TextStyles.of(context).categoryName,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(11, 0, 11, 21),
                      child: Keypad(decimal: '.', onPress: (_) {}),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

Widget _plan() => _tab(
  1,
  HeroPage(
    title: 'Plan',
    actions: [_icon(AppIcon.gear, 'Settings')],
    hero: Builder(
      builder: (context) {
        final styles = TextStyles.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('For goals each month', style: styles.label),
                    Row(
                      children: [
                        Expanded(child: BigAmount(1000000, format: _money)),
                        const LinkButton(
                          'Change',
                          icon: AppIcon.pencil,
                          onPressed: _nothing,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              PlanBlocks(
                format: _money,
                parts: [
                  for (final (name, icon, amount, isShort) in const [
                    ('Rainy day', AppIcon.umbrella, 300000, false),
                    ('Goa trip', AppIcon.plane, 360000, false),
                    ("Mum's birthday", AppIcon.gift, 166700, false),
                    ('New phone', AppIcon.phone, 173300, true),
                  ])
                    (
                      name: name,
                      icon: icon,
                      amount: amount,
                      isShort: isShort,
                      onTap: _nothing,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const MainButton(
                'Set aside ₹10,000',
                kind: MainButtonKind.setAside,
                onPressed: _nothing,
              ),
              const SizedBox(height: 9),
              MoneyText(
                'Leaves ₹13,410.50 to spend in April',
                strong: const ['₹13,410.50'],
                style: styles.bodySoft,
              ),
              const SizedBox(height: 6),
            ],
          ),
        );
      },
    ),
    slivers: [
      SliverList.list(
        children: [
          Section(
            header: const SectionHeader(
              title: 'Goals',
              link: 'Add goal',
              linkIcon: AppIcon.plus,
              onLink: _nothing,
            ),
            child: SurfaceCard(
              padding: const EdgeInsetsDirectional.fromSTEB(13, 5, 5, 5),
              child: Column(
                children: [
                  for (final (i, (art, name, saved, target, ready, share, note))
                      in const [
                        (
                          GoalArt.rain,
                          'Rainy day',
                          2000000,
                          9000000,
                          'March 2029',
                          '₹3,000',
                          'this month',
                        ),
                        (
                          GoalArt.trip,
                          'Goa trip',
                          600000,
                          2400000,
                          'August 2027',
                          '₹3,600',
                          'this month',
                        ),
                        (
                          GoalArt.gift,
                          "Mum's birthday",
                          0,
                          500000,
                          'June 2027',
                          '₹1,667',
                          'this month',
                        ),
                        (
                          GoalArt.phone,
                          'New phone',
                          0,
                          4500000,
                          'March 2028',
                          '₹1,733',
                          'needs ₹5,000',
                        ),
                      ].indexed)
                    GoalStop(
                      art: art,
                      saved: saved,
                      target: target,
                      format: _money,
                      place: i,
                      above: i == 0
                          ? GoalLink.none
                          : i == 3
                          ? GoalLink.dotted
                          : GoalLink.full,
                      below: i == 3
                          ? GoalLink.none
                          : i == 2
                          ? GoalLink.dotted
                          : GoalLink.full,
                      child: Builder(
                        builder: (context) {
                          final styles = TextStyles.of(context);
                          return Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: styles.rowTitle),
                                    Text(
                                      '${_money(saved)} of ${_money(target)}',
                                      style: styles.rowDetail,
                                    ),
                                    Text(
                                      'Ready $ready',
                                      style: styles.rowDetail,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(share, style: styles.fieldMoney),
                                  Text(note, style: styles.rowDetail),
                                ],
                              ),
                              SizedBox(
                                width: 28,
                                height: 48,
                                child: LineIcon(
                                  AppIcon.grip,
                                  size: 20,
                                  stroke: 2.6,
                                  color: Palette.of(context).quiet,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          Section(
            header: const SectionHeader(
              title: "April's limits",
              link: 'Change',
              opensPage: false,
              onLink: _nothing,
            ),
            child: SurfaceCard(
              padding: const EdgeInsets.fromLTRB(17, 7, 17, 9),
              child: Column(
                children: [
                  LimitBar(
                    name: 'Needs',
                    amount: 3463050,
                    limit: 3000000,
                    tint: MoneyTint.need,
                    format: _money,
                  ),
                  LimitBar(
                    name: 'Wants',
                    amount: 195900,
                    limit: 1800000,
                    tint: MoneyTint.want,
                    format: _money,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  ),
);

Widget _insights() => _tab(
  2,
  HeroPage(
    title: 'Insights',
    actions: [
      _icon(AppIcon.previous, 'Previous month'),
      _icon(AppIcon.table, 'Show as tables'),
      _icon(AppIcon.gear, 'Settings'),
    ],
    hero: Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bills and spending, April so far',
              style: TextStyles.of(context).label,
            ),
            BigAmount(3658950, format: _money),
          ],
        ),
      ),
    ),
    overlap: 66,
    cardGap: 6,
    overlapping: SurfaceCard(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 11),
      child: charts.blocks(charts.aprilMonth),
    ),
    slivers: [
      SliverList.list(
        children: [
          for (final chart in [
            charts.dayByDay(charts.aprilMonth, charts.marchMonth),
            charts.columns(),
          ])
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 11),
                child: chart,
              ),
            ),
        ],
      ),
    ],
  ),
);

Widget _newMonth() => HeroPage(
  title: 'Set up May',
  hero: Column(
    children: [
      Lamp.half(
        summary: sampleMonth(spent: 0),
        format: _money,
        label: 'Left to spend in May',
      ),
      const SizedBox(height: 9),
      Builder(
        builder: (context) {
          final style = TextStyles.of(context).bodySoft;
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 9,
            children: [
              MoneyText(
                'Salary ₹60,000',
                strong: const ['₹60,000'],
                style: style,
              ),
              const Text('\u2212'),
              const PartKey(BeamPart.fixed),
              MoneyText(
                'Fixed ₹32,000',
                strong: const ['₹32,000'],
                style: style,
              ),
            ],
          );
        },
      ),
    ],
  ),
  space: 24,
  footer: const MainButton('Start May', height: 56, onPressed: _nothing),
  slivers: [
    SliverList.list(
      children: [
        Section(
          header: const SectionHeader(
            title: '5 bills to copy',
            link: 'Turn all off',
            opensPage: false,
            onLink: _nothing,
          ),
          child: GroupedList(
            isLit: true,
            lineStart: 106,
            children: [
              for (final (icon, name, day, amount, isOn) in const [
                (AppIcon.home, 'Rent', '5 May', '₹18,000', true),
                (AppIcon.car, 'Car loan', '10 May', '₹7,000', true),
                (AppIcon.wifi, 'Internet', '15 May', '₹1,000', false),
              ])
                ListRow(
                  padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
                  leading: Row(
                    spacing: 3,
                    children: [
                      CheckCircle(isOn: isOn, label: name, onChanged: (_) {}),
                      IconTile(icon, tint: MoneyTint.need),
                    ],
                  ),
                  title: name,
                  details: day,
                  amount: amount,
                  isQuiet: !isOn,
                ),
            ],
          ),
        ),
      ],
    ),
  ],
);

Widget _goal() => GoalPage(
  title: 'Goa trip',
  art: GoalArt.trip,
  saved: 600000,
  target: 2400000,
  format: _money,
  actions: [_icon(AppIcon.more, 'More')],
  amounts: Builder(
    builder: (context) {
      final styles = TextStyles.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set aside so far', style: styles.label),
          BigAmount(600000, format: _money, style: styles.goalMoney),
          MoneyText(
            'of ₹24,000',
            strong: const ['₹24,000'],
            style: styles.body.copyWith(fontSize: 17),
          ),
        ],
      );
    },
  ),
  card: SurfaceCard(
    child: Column(
      children: [
        AmountStepper(
          amount: '₹3,600',
          unit: 'a month',
          note: Builder(
            builder: (context) => Text.rich(
              TextSpan(
                text: 'Ready in ',
                children: [
                  TextSpan(
                    text: 'August 2027',
                    style: TextStyle(
                      color: Palette.of(context).savingInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          lessLabel: 'Less each month',
          moreLabel: 'More each month',
          onLess: _nothing,
          onMore: _nothing,
        ),
        const SizedBox(height: 14),
        GoalChart(
          saved: 600000,
          format: _money,
          steps: goalSteps(
            saved: 600000,
            target: 2400000,
            missing: const [1440000, 1080000, 720000, 360000, 0],
            first: sampleApril,
            calendar: MonthCalendar(const StartDay(1)),
          ),
        ),
      ],
    ),
  ),
  footer: const TwoButtons(
    other: MainButton(
      'Take out',
      kind: MainButtonKind.outline,
      height: 56,
      onPressed: _nothing,
    ),
    main: MainButton(
      'Set aside ₹3,600',
      kind: MainButtonKind.setAside,
      height: 56,
      onPressed: _nothing,
    ),
  ),
  slivers: [
    SliverList.list(
      children: const [
        Section(
          header: SectionHeader(
            title: 'Money in',
            link: 'See all',
            onLink: _nothing,
          ),
          child: GroupedList(
            children: [
              ListRow(
                leading: IconTile(AppIcon.plus, tint: MoneyTint.saving),
                title: 'Set aside',
                details: '28 March',
                amount: '₹3,600',
              ),
              ListRow(
                leading: IconTile(AppIcon.plus, tint: MoneyTint.saving),
                title: 'Set aside',
                details: '27 February',
                amount: '₹2,400',
              ),
            ],
          ),
        ),
      ],
    ),
  ],
);

Widget _settings() => HeroPage(
  title: 'Settings',
  space: 30,
  hero: Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: Row(
      spacing: 10,
      children: [
        for (final (icon, name, details) in const [
          (AppIcon.list, 'Bills', '5 each month'),
          (AppIcon.search, 'Activity', 'Find anything'),
        ])
          Expanded(
            child: SurfaceCard(
              radius: Radii.tile,
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              onTap: _nothing,
              child: Builder(
                builder: (context) => Row(
                  spacing: 11,
                  children: [
                    IconTile(icon, tint: MoneyTint.need),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: TextStyles.of(context).rowTitle),
                          Text(
                            details,
                            style: TextStyles.of(context).rowDetail,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  ),
  slivers: [
    SliverList.list(
      children: [
        const GroupTitle('Your months'),
        const GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            SettingRow(
              icon: AppIcon.calendar,
              title: 'Month starts on',
              value: 'Day 1',
              onTap: _nothing,
            ),
            SettingRow(
              icon: AppIcon.grid,
              title: 'Categories',
              value: '14',
              onTap: _nothing,
            ),
            SettingRow(
              icon: AppIcon.bell,
              title: 'Bill reminders',
              value: 'On',
              onTap: _nothing,
            ),
          ],
        ),
        const GroupTitle('Privacy and data'),
        GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            const SettingRow(
              icon: AppIcon.lock,
              title: 'App lock',
              value: 'On',
              onTap: _nothing,
            ),
            for (final isOn in [false, true])
              SwitchRow(
                icon: AppIcon.eyeOff,
                title: 'Hide amounts',
                details: 'Shows dots instead of amounts',
                isOn: isOn,
                onChanged: (_) {},
              ),
          ],
        ),
        const SizedBox(height: 14),
        const Center(child: Pill('Paused')),
        const SizedBox(height: 14),
        const GroupedList(
          children: [
            FactRow(
              AppIcon.lock,
              title: 'Only you can read it',
              'It is encrypted on this phone, with a password that only you '
              'know.',
            ),
          ],
        ),
        const EmptyState(
          icon: AppIcon.receipt,
          title: 'No bills yet',
          body: 'Bills you add are copied to every new month.',
          action: PillButton('Add a bill', onPressed: _nothing),
        ),
      ],
    ),
  ],
);

Widget _pin() => Builder(
  builder: (context) => HeroColours(
    child: Material(
      color: LockColours.page[1],
      child: Center(
        child: PinPad(onEntered: (_) async {}, onBiometrics: _nothing),
      ),
    ),
  ),
);

Widget _sheet() => Builder(
  builder: (context) => ColoredBox(
    color: Palette.of(context).background,
    child: Align(
      alignment: Alignment.bottomCenter,
      child: SheetPanel(
        child: SheetBody(
          title: 'Change limits',
          button: const MainButton('Save', onPressed: _nothing),
          children: [
            const TextField(decoration: InputDecoration(labelText: 'Needs')),
            const TextField(decoration: InputDecoration(labelText: 'Wants')),
            for (final isMain in [false, true])
              AmountField(
                controller: TextEditingController(text: '1,25,000'),
                format: _money,
                label: 'Amount',
                isMain: isMain,
              ),
            PillChoice(
              choices: const [
                (0, 'By a date'),
                (1, 'Each month'),
                (2, 'Later'),
              ],
              chosen: 0,
              onChanged: (_) {},
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final (name, isOn) in [
                  ('Chai ₹20', false),
                  ('Auto', true),
                ])
                  ChoiceChip(
                    label: Text(name),
                    selected: isOn,
                    onSelected: (_) {},
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFonts);

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget page, {
    double textSize = 1,
    double width = 390,
    double height = 844,
    double scrolled = 0,
    bool hasBack = false,
  }) async {
    debugDisableShadows = false;
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 44);
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final palette in [Palette.night, Palette.day]) {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          theme: themeFor(palette),
          localizationsDelegates: Texts.localizationsDelegates,
          locale: dateRegions.first,
          supportedLocales: dateRegions,
          // Below another page, so that it has a way back, or on its own.
          initialRoute: hasBack ? '/page' : '/',
          routes: {
            '/': (_) => hasBack ? const Scaffold() : page,
            '/page': (_) => page,
          },
        ),
      );
      await tester.pumpAndSettle();
      if (scrolled > 0) {
        tester
            .state<ScrollableState>(
              find
                  .descendant(
                    of: find.byType(CustomScrollView),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position
            .jumpTo(scrolled);
        await tester.pumpAndSettle();
      }
      final view = tester.binding.renderViews.first;
      final layer = view.debugLayer! as OffsetLayer;
      await tester.runAsync(() async {
        final image = await layer.toImage(view.paintBounds, pixelRatio: 2);
        final png = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final file = File('build/gallery/$name-${palette.brightness.name}.png');
        await file.create(recursive: true);
        await file.writeAsBytes(png!.buffer.asUint8List());
      });
    }
    debugDisableShadows = true;
  }

  for (final (name, page) in [
    ('new-month', _newMonth()),
    ('goal', _goal()),
    ('settings', _settings()),
  ]) {
    testWidgets(name, (tester) => shoot(tester, name, page, hasBack: true));
  }

  for (final (name, page) in [
    ('month', _month()),
    ('month-suggestion', _month(hasSuggestion: true)),
    ('add', _add()),
    ('plan', _plan()),
    ('insights', _insights()),
    ('pin', _pin()),
    ('sheet', _sheet()),
  ]) {
    testWidgets(name, (tester) => shoot(tester, name, page));
  }

  testWidgets('month while it scrolls', (tester) async {
    await shoot(tester, 'month-half', _month(), scrolled: 150);
    await shoot(tester, 'month-gone', _month(), scrolled: 330, height: 640);
    await shoot(
      tester,
      'goal-gone',
      _goal(),
      scrolled: 230,
      height: 600,
      hasBack: true,
    );
    await shoot(
      tester,
      'goal-half',
      _goal(),
      scrolled: 130,
      height: 600,
      hasBack: true,
    );
  });

  testWidgets('month in other states', (tester) async {
    await shoot(
      tester,
      'month-over',
      _month(summary: sampleMonth(spent: 3250000)),
    );
    await shoot(
      tester,
      'month-goals',
      _month(summary: sampleMonth(goals: 1000000)),
    );
    await shoot(
      tester,
      'month-large',
      _month(isLarge: true),
      textSize: 2,
      height: 1400,
    );
    await shoot(tester, 'month-small', _month(), width: 320, height: 720);
  });
}
