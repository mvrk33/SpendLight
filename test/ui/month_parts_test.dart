import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/ui/coming_up.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/ledger.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/section_header.dart';

import '../../tool/preview_test.dart' show loadFonts;
import 'sample_month.dart';
import 'show.dart';

void main() {
  setUpAll(loadFonts);

  final rupees = MoneyFormat('INR', const Locale('en', 'IN'));
  final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);
  late List<String> taps;
  setUp(() => taps = []);

  Widget page({
    MonthSummary? summary,
    MoneyFormat? format,
    bool isDone = false,
  }) => HeroPage(
    title: 'April 2027',
    folded: FoldedLamp(
      summary: summary ?? sampleMonth(),
      format: format ?? rupees,
    ),
    hero: Ledger(
      summary: summary ?? sampleMonth(),
      format: format ?? rupees,
      onFixed: () => taps.add('fixed'),
      onGoals: () => taps.add('goals'),
      onSpent: () => taps.add('spent'),
      onSetAside: () => taps.add('set aside'),
      outlook: (
        lead: 'If it goes like your last 4 months:',
        text: '₹3,000 to ₹9,500 left at the end',
        amounts: '₹3,000 to ₹9,500',
        onTap: () => taps.add('outlook'),
      ),
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Section(
          header: SectionHeader(
            title: 'Coming up',
            link: 'All bills',
            onLink: () => taps.add('all'),
          ),
          child: ComingUpStrip(
            children: [
              for (final name in ['Internet', 'Electricity'])
                ComingUpTile(
                  icon: AppIcon.wifi,
                  name: name,
                  details: '15 April',
                  amount: rupees(154325050),
                  action: 'Mark paid',
                  actionLabel: 'Mark $name as paid',
                  isDone: isDone,
                  onAction: () => taps.add('paid $name'),
                  onTap: () => taps.add('open $name'),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  for (final isDark in [true, false]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('all parts can be reached and read: $isDark, $scale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await show(
          tester,
          page(),
          width: 320,
          height: 1400,
          textScale: scale,
          isDark: isDark,
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }

  testWidgets('every part of the ledger opens something', (tester) async {
    await show(tester, page());
    for (final text in ['₹32,000', 'Set aside', '₹4,589.50']) {
      await tester.tap(find.text(text));
    }
    await tester.tap(find.textContaining('left at the end'));
    expect(taps, ['fixed', 'set aside', 'spent', 'outlook']);

    taps.clear();
    await show(tester, page(summary: sampleMonth(goals: 1000000)));
    expect(find.text('Set aside'), findsNothing);
    await tester.tap(find.text('₹10,000'));
    expect(taps, ['goals']);
  });

  testWidgets('money that was lent has a line only when there is any', (
    tester,
  ) async {
    await show(tester, page());
    expect(find.text('Lent and borrowed'), findsNothing);
    for (final scale in [1.0, 2.0]) {
      for (final (lent, amount) in [
        (500000, '\u20b95,000'),
        (-1234567850, '\u2212\u20b91,23,45,678.50'),
      ]) {
        await show(
          tester,
          page(summary: sampleMonth(lent: lent)),
          width: 320,
          height: 1400,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Lent and borrowed'), findsOneWidget);
        expect(find.text(amount), findsOneWidget);
      }
    }
  });

  testWidgets('hidden amounts stay hidden', (tester) async {
    await show(tester, page(format: hidden, summary: sampleMonth(goals: 5)));
    expect(find.textContaining('32,000'), findsNothing);
    expect(find.textContaining('23,'), findsNothing);
  });

  testWidgets('a bill opens, and its button does its own thing', (
    tester,
  ) async {
    await show(tester, page());
    await tester.tap(find.text('Internet'));
    await tester.tap(find.text('Mark paid').first);
    expect(taps, ['open Internet', 'paid Internet']);

    taps.clear();
    await show(tester, page(isDone: true));
    expect(findIcon(AppIcon.check), findsNWidgets(2));
  });

  testWidgets('a link can be pressed down to the card and a little over it', (
    tester,
  ) async {
    await show(tester, page());
    final link = tester.getRect(
      find.ancestor(
        of: find.text('All bills'),
        matching: find.byType(TextButton),
      ),
    );
    expect(link.height, 48);
    expect(
      tester.getTopLeft(find.byType(ComingUpStrip)).dy,
      tester.getTopLeft(find.byType(Section)).dy + 41,
    );
    await tester.tapAt(link.bottomCenter - const Offset(0, 2));
    expect(taps, ['all']);
  });
}
