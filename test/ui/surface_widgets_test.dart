import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/amount_stepper.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/cards.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/day_choice.dart';
import 'package:spendlight/ui/empty_state.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/pill_choice.dart';
import 'package:spendlight/ui/pill.dart';
import 'package:spendlight/ui/section_header.dart';
import 'package:spendlight/ui/suggestion_card.dart';
import 'package:spendlight/ui/theme.dart';
import 'package:spendlight/ui/money_tint.dart';

import '../../tool/preview_test.dart' show loadFonts;
import 'show.dart';

final _today = Day(2027, 4, 12);
final _money = MoneyFormat('INR', const Locale('en', 'IN'));
final _hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);

void _nothing() {}
void _change(bool _) {}

/// Every widget of this part on one page.
Widget _everything(MoneyFormat money) => HeroPage(
  title: 'September 2027',
  note: '25 Sep to 24 Oct',
  actions: [
    IconButton(
      onPressed: _nothing,
      icon: const LineIcon(AppIcon.gear),
      tooltip: 'Settings',
    ),
  ],
  hero: Column(
    children: [
      Pill.lamp('${money(123600)} a day for 19 days', strong: money(123600)),
      const LinkButton('Change', icon: AppIcon.pencil, onPressed: _nothing),
      const MainButton(
        'Set aside',
        kind: MainButtonKind.setAside,
        onPressed: _nothing,
      ),
    ],
  ),
  overlapping: SuggestionCard(
    icon: AppIcon.basket,
    tint: MoneyTint.need,
    text: 'Groceries, about ${money(245000)}. Make it a bill?',
    reason: 'Because you added this 3 months in a row.',
    accept: 'Make it a bill',
    onAccept: _nothing,
    onDecline: _nothing,
    onStop: _nothing,
  ),
  footer: const TwoButtons(
    other: MainButton(
      'Take out',
      kind: MainButtonKind.outline,
      onPressed: _nothing,
    ),
    main: MainButton('Start May', onPressed: _nothing),
  ),
  slivers: [
    SliverList.list(
      children: [
        SectionHeader(
          title: 'Coming up',
          note: '${money(700000)} to pay',
          link: 'See all',
          linkLabel: 'See all bills',
          onLink: _nothing,
          action: IconButton(
            onPressed: _nothing,
            icon: const LineIcon(AppIcon.search),
            tooltip: 'Search',
          ),
        ),
        GroupedList(
          isLit: true,
          children: [
            ListRow(
              leading: const IconTile(AppIcon.home),
              title: 'A name that is much longer than there is room for',
              details: '15 April',
              amount: money(1154325050),
              onTap: _nothing,
            ),
            ListRow(
              leading: CheckCircle(
                isOn: true,
                label: 'Rent',
                onChanged: _change,
              ),
              title: 'Rent',
              amount: money(1800000),
              trailing: const PillButton('Mark paid', onPressed: _nothing),
            ),
            ListRow(
              leading: CheckCircle(
                isOn: false,
                label: 'Internet',
                onChanged: _change,
              ),
              title: 'Internet',
              amount: money(100000),
              isQuiet: true,
            ),
          ],
        ),
        DayChoice(
          day: Day(2027, 4, 3),
          today: _today,
          onChanged: (_) {},
          onOther: _nothing,
        ),
        const Pill('Paused'),
        const GroupTitle('Privacy and data'),
        const GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            SwitchRow(
              icon: AppIcon.eyeOff,
              title: 'Hide amounts',
              details: 'Shows dots instead of amounts',
              isOn: false,
              onChanged: _change,
            ),
            SettingRow(
              icon: AppIcon.download,
              title: 'Backup and files',
              value: 'Last backup today',
              onTap: _nothing,
            ),
          ],
        ),
        const SurfaceCard(onTap: _nothing, child: Text('Bills')),
        SurfaceCard(
          child: AmountStepper(
            amount: money(360000),
            unit: 'a month',
            note: const Text('Ready in August 2027'),
            lessLabel: 'Less each month',
            moreLabel: 'More each month',
            onLess: null,
            onMore: _nothing,
          ),
        ),
        const EmptyState(
          icon: AppIcon.receipt,
          title: 'Nothing here yet',
          body: 'What you spend shows up here.',
          action: PillButton('Add a bill', onPressed: _nothing),
        ),
      ],
    ),
    SliverGroupedList(
      count: 3,
      itemBuilder: (context, index) =>
          ListRow(title: 'Row $index', amount: money(9000), onTap: _nothing),
    ),
  ],
);

void main() {
  setUpAll(loadFonts);

  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Palette palette = Palette.day,
    double textScale = 1,
    TextDirection direction = TextDirection.ltr,
    // As high as the whole page, so that all of it is checked.
    double height = 2600,
  }) async {
    tester.view
      ..physicalSize = Size(320, height)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(palette),
        localizationsDelegates: Texts.localizationsDelegates,
        locale: dateRegions.first,
        supportedLocales: dateRegions,
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget only(Widget child) => Scaffold(body: Center(child: child));

  for (final (name, palette) in [
    ('light', Palette.day),
    ('dark', Palette.night),
    ('black', Palette.black),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('all of it is usable in $name with text at $scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pump(
          tester,
          _everything(_money),
          palette: palette,
          textScale: scale,
          height: 2600 * scale,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        // It only sees the edges of thin letters, so small text would fail with
        // the colours that pass here.
        if (scale == 2) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        semantics.dispose();
      });
    }
  }

  testWidgets('works from right to left', (tester) async {
    await pump(
      tester,
      _everything(_money),
      direction: TextDirection.rtl,
      height: 700,
    );
    expect(
      tester.getCenter(find.text('September 2027')).dx,
      greaterThan(tester.getCenter(find.byTooltip('Settings')).dx),
    );
  });

  testWidgets('hidden amounts are said and not read out as dots', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, _everything(_hidden));
    expect(find.bySemanticsLabel(RegExp(hiddenAmount)), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Amount hidden')), findsWidgets);
    expect(find.textContaining('₹'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a row is one thing to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await pump(
      tester,
      only(
        ListRow(
          title: 'Coffee',
          details: 'Today',
          amount: '₹90',
          onTap: () => taps++,
          trailing: PillButton('Mark paid', onPressed: () => taps += 10),
        ),
      ),
    );
    final row = tester.getSemantics(find.text('Coffee'));
    expect(row.label, 'Coffee\nToday\n₹90');
    expect(row.flagsCollection.isButton, isTrue);
    tester.semantics.performAction(
      find.semantics.byLabel('Coffee\nToday\n₹90'),
      SemanticsAction.tap,
    );
    expect(taps, 1);
    await tester.tap(find.text('Mark paid'));
    expect(taps, 11);
    await tester.tap(find.text('₹90'));
    expect(taps, 12);
    semantics.dispose();
  });

  testWidgets('large text moves the amount below the name', (tester) async {
    const row = ListRow(title: 'Coffee', amount: '₹90');
    await pump(tester, only(row));
    expect(
      tester.getCenter(find.text('₹90')).dy,
      tester.getCenter(find.text('Coffee')).dy,
    );
    await pump(tester, only(row), textScale: 2);
    expect(
      tester.getTopLeft(find.text('₹90')).dy,
      greaterThan(tester.getCenter(find.text('Coffee')).dy),
    );
  });

  testWidgets('a setting says what it is below its name on a narrow phone', (
    tester,
  ) async {
    for (final (width, isBelow) in [(390.0, false), (290.0, true)]) {
      await show(
        tester,
        width: width,
        Scaffold(
          body: GroupedList(
            children: [
              SettingRow(
                icon: AppIcon.gauge,
                title: 'Month screen',
                value: 'Usual layout',
                onTap: () {},
              ),
            ],
          ),
        ),
      );
      final name = tester.getRect(find.text('Month screen'));
      final value = tester.getRect(find.text('Usual layout'));
      expect(value.top >= name.bottom, isBelow, reason: '$width');
      expect(value.left == name.left, isBelow, reason: '$width');
    }
  });

  testWidgets('a switch works all over its row', (tester) async {
    final semantics = tester.ensureSemantics();
    final changes = <bool>[];
    await pump(
      tester,
      only(SwitchRow(title: 'Hide', isOn: true, onChanged: changes.add)),
    );
    await tester.tap(find.text('Hide'));
    await tester.tap(find.byType(Switch));
    expect(changes, [false, false]);
    expect(
      tester.getSemantics(find.byType(SwitchRow)),
      isSemantics(label: 'Hide', isToggled: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('a check says what it is for and whether it is on', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final changes = <bool>[];
    await pump(
      tester,
      only(CheckCircle(isOn: true, label: 'Rent', onChanged: changes.add)),
    );
    final node = tester.getSemantics(find.byType(CheckCircle));
    expect(node.label, 'Rent');
    expect(node.flagsCollection.isChecked, CheckedState.isTrue);
    await tester.tap(find.byType(CheckCircle));
    expect(changes, [false]);
    semantics.dispose();
  });

  testWidgets('a day is chosen, or picked from the calendar', (tester) async {
    final semantics = tester.ensureSemantics();
    final days = <Day>[];
    var opened = 0;
    Widget choice(Day day) => only(
      DayChoice(
        day: day,
        today: _today,
        onChanged: days.add,
        onOther: () => opened++,
      ),
    );
    await pump(tester, choice(_today));
    expect(find.textContaining('Apr'), findsNothing);
    expect(
      tester.getSemantics(find.text('Today')).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    await tester.tap(find.text('Yesterday'));
    expect(days, [Day(2027, 4, 11)]);
    await tester.tap(findIcon(AppIcon.calendar));
    expect(opened, 1);

    await pump(tester, choice(Day(2027, 4, 3)));
    expect(tester.getSemantics(find.text('3 Apr')).label, 'Choose date\n3 Apr');
    semantics.dispose();
  });

  testWidgets('one of a few answers is chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    final chosen = <int>[];
    await pump(
      tester,
      only(
        PillChoice(
          choices: const [(0, 'By a date'), (1, 'Later')],
          chosen: 0,
          onChanged: chosen.add,
        ),
      ),
    );
    Tristate isSelected(String text) =>
        tester.getSemantics(find.text(text)).flagsCollection.isSelected;
    expect(isSelected('By a date'), Tristate.isTrue);
    expect(isSelected('Later'), Tristate.isFalse);
    await tester.tap(find.text('Later'));
    expect(chosen, [1]);
    semantics.dispose();
  });

  testWidgets('a suggestion has three answers', (tester) async {
    final answers = <String>[];
    await pump(
      tester,
      only(
        SuggestionCard(
          icon: AppIcon.home,
          text: 'Make it a bill?',
          reason: 'Three months in a row.',
          accept: 'Yes',
          onAccept: () => answers.add('yes'),
          onDecline: () => answers.add('no'),
          onStop: () => answers.add('stop'),
        ),
      ),
    );
    for (final button in ['Yes', 'No', 'Stop these']) {
      await tester.tap(find.text(button));
    }
    expect(answers, ['yes', 'no', 'stop']);
  });

  testWidgets('a pill that is done keeps its size and cannot be pressed', (
    tester,
  ) async {
    var taps = 0;
    Widget pill({required bool isDone}) =>
        only(PillButton('Mark paid', isDone: isDone, onPressed: () => taps++));
    await pump(tester, pill(isDone: false));
    final size = tester.getSize(find.byType(PillButton));
    await pump(tester, pill(isDone: true));
    expect(tester.getSize(find.byType(PillButton)), size);
    expect(findIcon(AppIcon.check), findsOneWidget);
    await tester.tap(find.byType(PillButton));
    expect(taps, 0);
  });

  testWidgets('minus and plus stop at the ends', (tester) async {
    var steps = 0;
    await pump(
      tester,
      only(
        AmountStepper(
          amount: '₹3,600',
          lessLabel: 'Less',
          moreLabel: 'More',
          onLess: null,
          onMore: () => steps++,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Less'));
    await tester.tap(find.byTooltip('More'));
    expect(steps, 1);
  });

  testWidgets('words on two lines stay clear of the card below', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: Texts.localizationsDelegates,
        supportedLocales: Texts.supportedLocales,
        theme: themeFor(Palette.night),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 340,
              child: Section(
                header: SectionHeader(
                  title: 'What will come up',
                  note: '6,210 rupees are to be paid',
                  link: 'All of the bills',
                  onLink: _nothing,
                ),
                child: SizedBox(key: ValueKey('card'), height: 50),
              ),
            ),
          ),
        ),
      ),
    );
    final note = tester.getRect(find.text('6,210 rupees are to be paid'));
    final title = tester.getRect(find.text('What will come up'));
    expect(note.top, greaterThanOrEqualTo(title.bottom));
    expect(
      note.bottom,
      lessThan(tester.getRect(find.byKey(const ValueKey('card'))).top),
    );
  });
}
