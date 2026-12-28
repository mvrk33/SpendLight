import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/beam.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/surfaces.dart';
import 'package:spendlight/ui/theme.dart';

import 'sample_month.dart';

void main() {
  // The letters of the test font are so wide that every amount would get the
  // straight bar.
  setUpAll(() async {
    final font = File('assets/fonts/AnekLatin.ttf').readAsBytes();
    await (FontLoader('Anek')..addFont(font.then(ByteData.sublistView))).load();
  });

  final rupees = MoneyFormat('INR', const Locale('en', 'IN'));
  final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);
  final today = Day(2027, 4, 12);

  Lamp month(
    MonthSummary summary, {
    MoneyFormat? format,
    Day? on,
    VoidCallback? onTap,
    bool lightsUp = false,
  }) => Lamp(
    summary: summary,
    format: format ?? rupees,
    period: sampleApril,
    today: on ?? today,
    onTap: onTap ?? () {},
    onAddSalary: () {},
    lightsUp: lightsUp,
  );

  /// In a hero, as on a page.
  Future<void> show(
    WidgetTester tester,
    Lamp lamp, {
    Palette palette = Palette.night,
    double width = 390,
    double scale = 1,
    bool settles = true,
    bool isStill = false,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(palette),
        localizationsDelegates: Texts.localizationsDelegates,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: isStill,
            ),
            child: Directionality(
              textDirection: direction,
              child: Scaffold(
                body: CustomPaint(
                  painter: PagePainter(palette),
                  child: CustomPaint(
                    painter: HeroPainter(palette),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 96, bottom: 40),
                      child: HeroColours(child: lamp),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (settles) await tester.pumpAndSettle();
  }

  String spoken(WidgetTester tester) {
    final all = StringBuffer();
    void read(SemanticsNode node) {
      all.writeln(node.label);
      node.visitChildren((child) {
        read(child);
        return true;
      });
    }

    read(tester.getSemantics(find.byType(Lamp)));
    return '$all';
  }

  testWidgets('never says that more is left than there was to use', (
    tester,
  ) async {
    MonthSummary after({List<GoalMove> moves = const [], int back = 0}) =>
        MonthSummary.of(
          MonthInput(
            period: sampleApril,
            salary: 6000000,
            goalMoves: moves,
            entries: [
              if (back > 0)
                Entry(
                  id: 'back',
                  kind: EntryKind.moneyBack,
                  amount: back,
                  day: today,
                ),
            ],
          ),
          today: today,
        );
    const taken = GoalMove(kind: GoalMoveKind.takeOut, amount: 1000000);
    for (final (summary, left, whole) in [
      (after(moves: [taken]), '₹70,000', 'of ₹70,000 this month'),
      (after(back: 50000), '₹60,500', 'of ₹60,500 this month'),
      (after(), '₹60,000', 'of ₹60,000 salary'),
    ]) {
      await show(tester, month(summary));
      expect(find.text(left), findsOneWidget);
      expect(find.text(whole), findsOneWidget);
    }
  });

  testWidgets('shows what is left, for each day and of which salary', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await show(tester, month(sampleMonth(), onTap: () => taps++));
    await tester.tap(find.text('Left to spend'));
    expect(taps, 1);
    expect(
      tester.getSemantics(find.text('Left to spend')),
      isSemantics(
        label:
            'Left to spend\n₹23,410.50\n₹1,236 a day for 19 days\n'
            'of ₹60,000 salary',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(tester.getSize(find.byType(Lamp)), const Size(390, 214));
    handle.dispose();
  });

  final states = {
    'the usual month': month(sampleMonth()),
    'goals': month(sampleMonth(goals: 1000000)),
    'over the plan': month(sampleMonth(spent: 3250000)),
    'no salary': month(sampleMonth(salary: null)),
    'hidden': month(sampleMonth(), format: hidden),
    'nothing used': month(sampleMonth(fixed: 0, spent: 0)),
    'ten lakh': month(sampleMonth(salary: 126600000)),
    'half': Lamp.half(
      summary: sampleMonth(spent: 0),
      format: rupees,
      label: 'Left to spend in May',
    ),
    'half without salary': Lamp.half(
      summary: sampleMonth(salary: null),
      format: rupees,
      label: 'Left to spend in May',
      onAddSalary: () {},
    ),
  };
  for (final MapEntry(key: name, value: lamp) in states.entries) {
    testWidgets('$name works on every phone', (tester) async {
      final handle = tester.ensureSemantics();
      for (final palette in [Palette.night, Palette.day]) {
        for (final (width, scale) in [
          (390.0, 1.0),
          (320.0, 1.0),
          (320.0, 1.3),
          (320.0, 2.0),
          (800.0, 1.0),
        ]) {
          await show(
            tester,
            lamp,
            palette: palette,
            width: width,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
      }
      handle.dispose();
    });
  }

  testWidgets('every day of the month has its place', (tester) async {
    for (final width in [390.0, 360.0, 320.0]) {
      for (var day = 1; day <= 30; day++) {
        final on = Day(2027, 4, day);
        await show(
          tester,
          month(sampleMonth(today: on), on: on),
          width: width,
        );
        expect(tester.takeException(), isNull);
      }
    }
    expect(find.text('Today is the last day of this month'), findsOneWidget);
  });

  testWidgets('other months are not divided by days', (tester) async {
    final june = Day(2027, 6, 1);
    await show(tester, month(sampleMonth(today: june), on: june));
    expect(find.text('Left at the end'), findsOneWidget);
    expect(find.textContaining('a day'), findsNothing);

    final march = Day(2027, 3, 1);
    await show(tester, month(sampleMonth(today: march), on: march));
    expect(find.text('Planned to be left'), findsOneWidget);
  });

  testWidgets('says in words that it is over the plan', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, month(sampleMonth(spent: 3250000)));
    expect(spoken(tester), contains('Over your plan\n₹4,500'));
    expect(find.textContaining('a day'), findsNothing);
    handle.dispose();
  });

  testWidgets('without a salary it asks for one', (tester) async {
    await show(tester, month(sampleMonth(salary: null)));
    expect(find.text('Add salary'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
  });

  testWidgets('hidden amounts are nowhere', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, month(sampleMonth(), format: hidden));
    expect(spoken(tester), contains('Amount hidden a day for 19 days'));
    expect(spoken(tester), isNot(contains('₹')));
    expect(find.textContaining('₹'), findsNothing);
    handle.dispose();
  });

  testWidgets('large texts and crores get the straight bar', (tester) async {
    await show(tester, month(sampleMonth()));
    expect(find.byType(Beam), findsNothing);
    await show(tester, month(sampleMonth()), scale: 2);
    expect(find.byType(Beam), findsOneWidget);
    await show(tester, month(sampleMonth(salary: 999999999900)));
    expect(find.byType(Beam), findsOneWidget);
  });

  testWidgets('turns on once, and at once without motion', (tester) async {
    final lamp = month(sampleMonth(), lightsUp: true);
    await show(tester, lamp, settles: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isTrue);
    expect(find.textContaining('23,410', findRichText: true), findsNothing);
    await tester.pumpAndSettle();
    expect(find.textContaining('23,410', findRichText: true), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await show(tester, lamp, settles: false, isStill: true);
    expect(find.textContaining('23,410', findRichText: true), findsOneWidget);
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('moves when an expense is added, and reads from the right', (
    tester,
  ) async {
    await show(tester, month(sampleMonth()), direction: TextDirection.rtl);
    await show(
      tester,
      month(sampleMonth(spent: 3250000)),
      direction: TextDirection.rtl,
      settles: false,
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.takeException(), isNull);
    }
  });
}
