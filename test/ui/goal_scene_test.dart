import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_plan.dart';
import 'package:spendlight/domain/goal_steps.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/goal_art.dart';
import 'package:spendlight/ui/goal_chart.dart';
import 'package:spendlight/ui/goal_picture.dart';
import 'package:spendlight/ui/goal_scene.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/money_text.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/text_styles.dart';
import 'package:spendlight/ui/theme.dart';

final _calendar = MonthCalendar(const StartDay(1));
final _april = _calendar.withId('2027-04');

// Made once: another theme, even an equal one, would start a fade.
final _themes = {
  for (final palette in [Palette.night, Palette.day])
    palette: themeFor(palette),
};

MoneyFormat _format({bool isHidden = false}) =>
    MoneyFormat('INR', const Locale('en'), isHidden: isHidden);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Palette palette = Palette.night,
  double textSize = 1,
  double width = 390,
  bool isStill = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: _themes[palette],
      localizationsDelegates: Texts.localizationsDelegates,
      locale: dateRegions.first,
      supportedLocales: dateRegions,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textSize),
          disableAnimations: isStill,
        ),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: child is GoalPage
          ? child
          : Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

Widget _scene({
  GoalArt art = GoalArt.trip,
  int saved = 600000,
  int target = 2400000,
  bool isHidden = false,
  Widget? card,
}) {
  final format = _format(isHidden: isHidden);
  return GoalPage(
    title: 'Goa trip',
    art: art,
    saved: saved,
    target: target,
    format: format,
    card: card,
    slivers: const [SliverToBoxAdapter(child: SizedBox(height: 1200))],
    amounts: Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set aside so far', style: TextStyles.of(context).label),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: MoneyText(
              format(saved),
              style: TextStyles.of(context).goalMoney,
            ),
          ),
          MoneyText('of ${format(target)}'),
        ],
      ),
    ),
  );
}

/// The painted ground below the title row.
final _ground = find.byWidgetPredicate(
  (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_ScrollingGround',
);

Widget _chart({
  int saved = 600000,
  int target = 2400000,
  int monthly = 360000,
  bool isHidden = false,
}) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 34),
  child: GoalChart(
    saved: saved,
    format: _format(isHidden: isHidden),
    steps: goalSteps(
      saved: saved,
      target: target,
      missing: [
        for (
          var rest = target - saved;
          monthly > 0 && rest > 0;
          rest -= monthly
        )
          math.max(rest - monthly, 0),
      ],
      first: _april,
      calendar: _calendar,
    ),
  ),
);

/// The heights of the bars, in order.
List<double> _bars(WidgetTester tester) => [
  for (final box in tester.renderObjectList<RenderCustomPaint>(
    find.descendant(
      of: find.byType(GoalChart),
      matching: find.byType(CustomPaint),
    ),
  ))
    box.size.height,
];

/// The pixels of the scene without its texts.
Future<({ByteData bytes, int width})> _painting(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.ancestor(of: _ground, matching: find.byType(RepaintBoundary)).first,
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final width = image.width;
    image.dispose();
    return (bytes: bytes!, width: width);
  }))!;
}

/// The lowest contrast that [ink] has on any pixel of [area].
double _worst(({ByteData bytes, int width}) image, Rect area, Color ink) {
  var brightest = 0.0;
  for (var y = area.top.ceil(); y < area.bottom; y += 2) {
    for (var x = area.left.ceil(); x < area.right; x += 2) {
      final at = (y * image.width + x) * 4;
      final light = Color.fromARGB(
        255,
        image.bytes.getUint8(at),
        image.bytes.getUint8(at + 1),
        image.bytes.getUint8(at + 2),
      ).computeLuminance();
      brightest = math.max(brightest, light);
    }
  }
  return (ink.computeLuminance() + 0.05) / (brightest + 0.05);
}

Future<void> _expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  // How many bars fit depends on how wide the real figures are.
  setUpAll(() async {
    final font = File('assets/fonts/AnekLatin.ttf').readAsBytes();
    await (FontLoader(
      fontName,
    )..addFont(font.then(ByteData.sublistView))).load();
  });

  group('the picture of a goal', () {
    test('follows its type', () {
      expect(goalArt(GoalType.trip, 'New phone'), GoalArt.trip);
      expect(goalArt(GoalType.gift, ''), GoalArt.gift);
      expect(goalArt(GoalType.emergency, ''), GoalArt.rain);
      expect(goalArt(GoalType.yearly, 'Phone insurance'), GoalArt.yearly);
    });

    test('follows a clear word when the type can be anything', () {
      expect(goalArt(GoalType.want, 'New PHONE!'), GoalArt.phone);
      expect(goalArt(GoalType.need, 'Kitchen repair'), GoalArt.home);
      expect(goalArt(GoalType.want, 'Homework desk'), GoalArt.general);
      expect(goalArt(GoalType.need, ''), GoalArt.general);
    });
  });

  group('scene', () {
    // The guideline of Flutter compares the two most common colours, which says
    // nothing about a text on a painting. This looks at every pixel instead.
    for (final art in GoalArt.values) {
      testWidgets('texts are readable on ${art.name}', (tester) async {
        for (final (textSize, bottom) in [(1.0, 138.0), (2.0, 270.0)]) {
          for (final saved in [0, 600000, 1200000, 1800000, 2400000]) {
            await _pump(
              tester,
              _scene(art: art, saved: saved),
              textSize: textSize,
              isStill: true,
            );
            final place = tester.getRect(_ground);
            final end = textSize > 1 ? 368.0 : 390 * 0.6615 - 50;
            final texts = Rect.fromLTRB(22, 14, end, place.height - bottom);
            final label = Rect.fromLTRB(
              22,
              14,
              math.min(end, 22 + 160 * textSize),
              14 + 20 * textSize,
            );
            final image = await _painting(tester);
            final ink = Palette.night.ink;
            expect(_worst(image, texts, ink), greaterThan(4.5));
            expect(_worst(image, label, Palette.night.muted), greaterThan(4.5));
            if (textSize == 1) {
              final mark = tester
                  .getRect(find.text('₹24,000').first)
                  .translate(0, -place.top);
              expect(_worst(image, mark, Colors.white), greaterThan(4.5));
            }
          }
        }
      });
    }

    testWidgets('is as high as in the design', (tester) async {
      await _pump(
        tester,
        _scene(card: const SizedBox(key: Key('card'), height: 100)),
      );
      // 344 without the clock, which is 44 high there, and the card covers 38.
      expect(tester.getRect(find.byKey(const Key('card'))).top, 262);
    });

    for (final direction in TextDirection.values) {
      testWidgets('fits large text on a small phone, ${direction.name}', (
        tester,
      ) async {
        await _pump(
          tester,
          _scene(saved: 123456750, target: 987654300),
          textSize: 2,
          width: 320,
          direction: direction,
        );
        expect(tester.takeException(), isNull);
        // The amount has the full width, and its mark would only repeat it.
        expect(find.text('₹98,76,543'), findsNothing);
      });
    }

    testWidgets('keeps a long amount beside the light', (tester) async {
      await _pump(
        tester,
        _scene(saved: 123456750, target: 987654300),
        width: 320,
      );
      final amount = tester.getRect(find.byType(FittedBox).last);
      expect(amount.right, lessThan(320 * 0.6615 - 45));
      expect(
        tester.getRect(find.text('₹98,76,543')).left,
        greaterThan(320 * 0.6615),
      );
    });

    testWidgets('screen readers hear the amount once', (tester) async {
      await _pump(tester, _scene());
      expect(find.text('₹24,000'), findsOneWidget);
      expect(find.bySemanticsLabel('₹24,000'), findsNothing);
    });

    testWidgets('gives nothing away while amounts are hidden', (tester) async {
      await _pump(tester, _scene(isHidden: true));
      expect(find.textContaining('24,000'), findsNothing);
      expect(goalPart(12, 24, _format(isHidden: true)), 0);
      expect(goalPart(12, 24, _format()), 0.5);
      expect(goalPart(30, 24, _format()), 1);
      expect(goalPart(0, 0, _format()), 0);
    });

    testWidgets('the light climbs, unless motion is reduced', (tester) async {
      await _pump(tester, _scene());
      await _pump(tester, _scene(saved: 1200000));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();

      await _pump(tester, _scene(), isStill: true);
      await tester.pumpAndSettle();
      await _pump(tester, _scene(saved: 1200000), isStill: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('row', () {
    Widget rows({
      List<int> saved = const [20000, 6000],
      bool isHidden = false,
    }) => Column(
      children: [
        for (final (i, amount) in saved.indexed)
          GoalStop(
            art: GoalArt.values[i],
            saved: amount,
            target: 24000,
            format: _format(isHidden: isHidden),
            place: i,
            above: i == 0 ? GoalLink.none : GoalLink.dotted,
            below: i == 0 ? GoalLink.dotted : GoalLink.none,
            child: Text('Goal $i with a name of several words'),
          ),
      ],
    );

    testWidgets('is as high as in the design and grows with its text', (
      tester,
    ) async {
      await _pump(tester, rows());
      expect(tester.getSize(find.byType(GoalStop).first).height, 67);
      await _pump(tester, rows(), textSize: 2, width: 320);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(GoalStop).first).height,
        greaterThan(67),
      );
    });

    testWidgets('goals fill one after the other', (tester) async {
      await _pump(tester, rows());
      await _pump(tester, rows(saved: [21000, 9000]));
      await tester.pump(const Duration(milliseconds: 550));
      // The first is done, the second not yet.
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      await _pump(tester, rows(saved: [22000, 12000]), isStill: true);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('showing amounts again is not an event', (tester) async {
      await _pump(tester, rows(isHidden: true));
      await _pump(tester, rows());
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });

    test('the line is dotted before a goal that gets too little', () {
      GoalShare share(int amount) => GoalShare(
        id: 'a',
        needed: 5000,
        share: amount,
        suggested: amount,
        reachedIn: null,
      );
      expect(GoalLink.to(share(5000)), GoalLink.full);
      expect(GoalLink.to(share(1733)), GoalLink.dotted);
      expect(GoalLink.to(null), GoalLink.none);
    });
  });

  group('chart', () {
    testWidgets('shows every month and says it in words', (tester) async {
      await _pump(tester, _chart());
      final bars = _bars(tester);
      expect(bars, hasLength(6));
      expect(bars.first, 27.5);
      expect(bars.last, 110);
      expect(find.text('Aug'), findsOneWidget);
      expect(find.bySemanticsLabel('Now: ₹6,000'), findsOneWidget);
      expect(find.bySemanticsLabel('April 2027: ₹9,600'), findsOneWidget);
      expect(find.bySemanticsLabel('August 2027: ₹24,000'), findsOneWidget);
      expect(find.text('2027'), findsNothing);
    });

    testWidgets('leaves months out when there are many', (tester) async {
      await _pump(
        tester,
        _chart(saved: 2000000, target: 9000000, monthly: 300000),
      );
      expect(_bars(tester), hasLength(6));
      expect(find.text('Mar'), findsOneWidget);
      // The first month of each year says which.
      for (final year in ['2027', '2028', '2029']) {
        expect(find.text(year), findsOneWidget);
      }
      final bottoms = [
        for (final element
            in find
                .descendant(
                  of: find.byType(GoalChart),
                  matching: find.byType(CustomPaint),
                )
                .evaluate())
          tester
              .getBottomLeft(find.byElementPredicate((e) => e == element))
              .dy
              .round(),
      ];
      expect(bottoms.toSet(), hasLength(1));
    });

    testWidgets('hidden amounts all look the same', (tester) async {
      await _pump(tester, _chart(isHidden: true));
      expect(_bars(tester).toSet(), hasLength(1));
      expect(find.text(hiddenAmount), findsNWidgets(6));
      expect(
        find.bySemanticsLabel('Now: ${_hiddenWords(tester)}'),
        findsOneWidget,
      );
    });

    testWidgets('an empty goal still has its place', (tester) async {
      await _pump(tester, _chart(saved: 0));
      expect(_bars(tester).first, 4);
      expect(find.text('₹0'), findsOneWidget);
    });

    testWidgets('is not there when nothing is coming', (tester) async {
      await _pump(tester, _chart(monthly: 0));
      expect(_bars(tester), isEmpty);
    });

    for (final palette in [Palette.night, Palette.day]) {
      testWidgets('fits large text on a small phone, ${palette.isDark}', (
        tester,
      ) async {
        await _pump(
          tester,
          _chart(saved: 12050000, target: 1234567800, monthly: 3000000),
          palette: palette,
          textSize: 2,
          width: 320,
        );
        expect(tester.takeException(), isNull);
        expect(_bars(tester).length, greaterThanOrEqualTo(2));
        await _expectAccessible(tester);
      });
    }
  });
}

String _hiddenWords(WidgetTester tester) =>
    Texts.of(tester.element(find.byType(GoalChart))).amountHidden;
