import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/beam.dart';
import 'package:spendlight/ui/limit_bar.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';
import 'package:spendlight/ui/money_tint.dart';

import 'sample_month.dart';

void main() {
  final rupees = MoneyFormat('INR', const Locale('en', 'IN'));
  final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);

  group('the parts', () {
    double total(List<double> sizes) => sizes.fold(0, (a, b) => a + b);

    test('are as long as their share of the money', () {
      final sizes = MoneyParts.of(sampleMonth()).sizes(600, smallest: 7);
      expect(sizes, [
        closeTo(320, 0.01),
        0,
        0,
        closeTo(45.9, 0.01),
        0,
        closeTo(234.1, 0.01),
      ]);
    });

    test('are never too small to see, and still fill the bar', () {
      final sizes = MoneyParts.of(
        sampleMonth(goals: 100, spent: 200, lent: 100),
        typed: 100,
      ).sizes(300, smallest: 7);
      expect(sizes.sublist(1, 5), [7, 7, 7, 7]);
      expect(total(sizes), closeTo(300, 0.01));
    });

    test('what was lent has its place, and borrowed money adds room', () {
      final lent = MoneyParts.of(sampleMonth(lent: 600000))
          .sizes(600, smallest: 7);
      expect(lent[BeamPart.lent.index], closeTo(60, 0.01));
      expect(lent[BeamPart.left.index], closeTo(174.1, 0.01));
      expect(total(lent), closeTo(600, 0.01));
      final borrowed = MoneyParts.of(sampleMonth(lent: -600000));
      expect(borrowed.presenceOf(BeamPart.lent), 0);
      expect(total(borrowed.sizes(600, smallest: 7)), closeTo(600, 0.01));
    });

    test('what is typed stands apart from what else was spent', () {
      final before = MoneyParts.of(sampleMonth()).sizes(600, smallest: 7);
      final typed = MoneyParts.of(
        sampleMonth(spent: 958950),
        typed: 500000,
      ).sizes(600, smallest: 7);
      expect(typed[BeamPart.typed.index], closeTo(50, 0.01));
      expect(
        typed[BeamPart.spent.index],
        closeTo(before[BeamPart.spent.index], 0.01),
      );
      expect(typed[BeamPart.left.index], closeTo(before.last - 50, 0.01));
      expect(typed.first, closeTo(before.first, 0.01));

      final tooMuch = MoneyParts.of(
        sampleMonth(spent: 5458950),
        typed: 5000000,
      );
      expect(tooMuch.presenceOf(BeamPart.left), 0);
    });

    test('leave no gold when more is used than there is', () {
      final parts = MoneyParts.of(sampleMonth(spent: 3250000));
      expect(parts.presenceOf(BeamPart.left), 0);
      expect(parts.showsTrack, isFalse);
      expect(total(parts.sizes(300, smallest: 7)), closeTo(300, 0.01));
    });

    test('give nothing away without a salary or while hidden', () {
      expect(MoneyParts.of(sampleMonth(salary: null)), MoneyParts.none);
      expect(MoneyParts.of(sampleMonth(), isHidden: true), MoneyParts.none);
      expect(MoneyParts.none.showsTrack, isTrue);
    });

    test('money back does not make a part negative', () {
      final parts = MoneyParts.of(sampleMonth(fixed: 0, spent: 0));
      expect(parts.sizes(300, smallest: 7), [0, 0, 0, 0, 0, 300]);
    });

    test('a new part grows out of nothing', () {
      final tween = MoneyPartsTween(end: MoneyParts.of(sampleMonth()))
        ..begin = MoneyParts.none;
      final early = tween.lerp(0.1).sizes(300, smallest: 7);
      expect(total(early), closeTo(30, 0.01));
      expect(tween.lerp(0.1).showsTrack, isTrue);
    });
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Palette palette = Palette.night,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(palette),
        localizationsDelegates: Texts.localizationsDelegates,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          child: Directionality(
            textDirection: direction,
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final palette in [Palette.day, Palette.night, Palette.black]) {
    testWidgets('the legend says the amounts in ${palette.background}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(
        tester,
        Beam(summary: sampleMonth(goals: 300000), format: rupees),
        palette: palette,
        scale: 2,
      );
      for (final text in [
        'Fixed ₹32,000',
        'Goals ₹3,000',
        'Spent ₹4,589.50',
        'Left ₹20,410.50',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('the legend adds up with money that was lent', (tester) async {
    await show(
      tester,
      Beam(summary: sampleMonth(lent: 500000), format: rupees),
    );
    expect(find.text('Lent and borrowed \u20b95,000'), findsOneWidget);
    expect(find.text('Left \u20b918,410.50'), findsOneWidget);
    await show(tester, Beam(summary: sampleMonth(), format: rupees));
    expect(find.textContaining('Lent'), findsNothing);
  });

  testWidgets('says in words that it is over the plan', (tester) async {
    await show(
      tester,
      Beam(summary: sampleMonth(spent: 3250000), format: rupees),
    );
    expect(find.text('Over ₹4,500'), findsOneWidget);
    expect(find.textContaining('Left'), findsNothing);
    expect(find.textContaining('Goals'), findsNothing);
  });

  testWidgets('hidden amounts are said to be hidden', (tester) async {
    await show(tester, Beam(summary: sampleMonth(), format: hidden));
    expect(find.bySemanticsLabel('Left Amount hidden'), findsOneWidget);
  });

  testWidgets('without the legend it is only the bar', (tester) async {
    await show(
      tester,
      Beam(summary: sampleMonth(), format: rupees, typed: 1, hasLegend: false),
      direction: TextDirection.rtl,
    );
    expect(tester.getSize(find.byType(Beam)), const Size(320, Beam.height));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('a limit can be used, reached, passed or nothing', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          for (final tint in MoneyTint.values)
            for (final (share, isOver) in [
              (-1.0, false),
              (0.0, false),
              (0.001, false),
              (1.0, true),
              (1.0001, true),
              (900.0, true),
            ])
              PatternBar(tint: tint, share: share, isOver: isOver),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
