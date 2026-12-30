import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/ui/coming_up.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/lamp.dart';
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
    isFlooded: true,
    hero: Lamp(
      summary: summary ?? sampleMonth(),
      format: format ?? rupees,
      period: sampleApril,
      today: Day(2027, 4, 12),
      onTap: () => taps.add('left'),
      onHide: () => taps.add('hide'),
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

  testWidgets('what is left opens, and can be hidden', (tester) async {
    for (final scale in [1.0, 2.0]) {
      taps.clear();
      await show(
        tester,
        page(summary: sampleMonth(goals: 1000000)),
        height: 1400,
        textScale: scale,
      );
      await tester.tap(find.text('Left to spend'));
      await tester.tap(find.byTooltip('Hide amounts'));
      expect(taps, ['left', 'hide']);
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
    await tester.tap(find.bySemanticsLabel('Mark Internet as paid'));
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
