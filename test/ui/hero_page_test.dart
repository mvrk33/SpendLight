import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/cards.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/hero_page.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget page, {
    Palette palette = Palette.day,
    bool isStill = false,
  }) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(palette),
        localizationsDelegates: Texts.localizationsDelegates,
        locale: dateRegions.first,
        supportedLocales: dateRegions,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: isStill),
          child: child!,
        ),
        home: page,
      ),
    );
  }

  Widget rows(int count) => SliverList.builder(
    itemCount: count,
    itemBuilder: (context, index) =>
        SizedBox(height: 60, child: Text('Row $index')),
  );

  HeroPage page({Widget? card, Widget? folded}) => HeroPage(
    title: 'April',
    hero: const SizedBox(height: 300, child: Text('In the hero')),
    folded: folded,
    overlapping: card,
    slivers: [rows(30)],
  );

  testWidgets('only the hero is blue, in both themes', (tester) async {
    for (final palette in [Palette.day, Palette.night]) {
      await pump(tester, page(), palette: palette);
      // The colours of a theme cross over to those of the next.
      await tester.pumpAndSettle();
      Palette at(String text) => Palette.of(tester.element(find.text(text)));
      expect(at('April'), palette);
      expect(at('In the hero'), palette.hero);
      expect(at('Row 0'), palette);
      // The clock stands on the page, so it is dark on a light one.
      expect(
        SystemChrome.latestStyle!.statusBarIconBrightness,
        palette.isDark ? Brightness.light : Brightness.dark,
      );
    }
  });

  testWidgets('the title stays while the rest scrolls below it', (
    tester,
  ) async {
    await pump(tester, page());
    final title = tester.getTopLeft(find.text('April'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('April')), title);
    expect(find.text('In the hero').hitTestable(), findsNothing);
  });

  testWidgets('tells what follows the finger how far the hero has gone', (
    tester,
  ) async {
    late ValueListenable<double> fold;
    await pump(
      tester,
      HeroPage(
        title: 'April',
        hero: Builder(
          builder: (context) {
            fold = HeroPage.foldOf(context);
            return const SizedBox(height: 300);
          },
        ),
        space: 0,
        folded: const SizedBox(height: 50, child: Text('Short')),
        slivers: [rows(30)],
      ),
    );
    final list = find.byType(CustomScrollView);
    final scroll = tester.state<ScrollableState>(
      find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    // Around the hero its card has 4 + 14 above and 16 below. Only the title row
    // and the short form are left after 334 - 50.
    for (final (offset, expected) in [
      (142.0, 0.5),
      (284.0, 1.0),
      (600.0, 1.0),
      (0.0, 0.0),
    ]) {
      scroll.position.jumpTo(offset);
      await tester.pump();
      expect(fold.value, expected);
    }
  });

  testWidgets('the short form comes out below the title', (tester) async {
    await pump(
      tester,
      page(folded: const SizedBox(height: 40, child: Text('S'))),
    );
    expect(find.text('S'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    // The status bar and the title row are 40 and 60 high.
    expect(tester.getTopLeft(find.text('S')).dy, 100);
  });

  testWidgets('the short form is never left half hidden', (tester) async {
    await pump(
      tester,
      page(folded: const SizedBox(height: 40, child: Text('S'))),
    );
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    for (var offset = 0.0; offset < 400; offset += 20) {
      scroll.position.jumpTo(offset);
      await tester.pumpAndSettle();
      // Not there at all, or all the way out below the title row.
      if (find.text('S').evaluate().isNotEmpty) {
        expect(tester.getTopLeft(find.text('S')).dy, 100);
      }
    }
  });

  testWidgets('a camera at one side does not move the page off the middle', (
    tester,
  ) async {
    await pump(
      tester,
      HeroPage(
        title: 'April',
        footer: FilledButton(onPressed: () {}, child: const Text('Start')),
        slivers: const [
          SliverToBoxAdapter(child: SizedBox(height: 60, child: Placeholder())),
        ],
      ),
    );
    tester.view
      ..physicalSize = const Size(740, 360)
      ..padding = const FakeViewPadding(left: 48);
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(Placeholder));
    expect((row.left, row.right), (48, 692));
    expect(tester.getCenter(find.byType(FilledButton)).dx, row.center.dx);
    expect(tester.getTopLeft(find.text('April')).dx, 48 + 22);
  });

  testWidgets('a card folds away, and at once without motion', (tester) async {
    const card = SurfaceCard(child: SizedBox(height: 80, child: Text('Card')));
    double firstRow() => tester.getTopLeft(find.text('Row 0')).dy;

    await pump(tester, page(card: card));
    final open = firstRow();
    await pump(tester, page());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Card'), findsOneWidget);
    expect(firstRow(), lessThan(open));
    await tester.pumpAndSettle();
    expect(find.text('Card'), findsNothing);
    final closed = firstRow();

    await pump(tester, page(card: card), isStill: true);
    expect(firstRow(), open);
    await pump(tester, page(), isStill: true);
    expect(firstRow(), closed);
    expect(find.text('Card'), findsNothing);
  });

  testWidgets('can be left when something is below it', (tester) async {
    await pump(tester, page());
    expect(find.byTooltip('Back'), findsNothing);
    Navigator.of(tester.element(find.text('April')))
        .push(MaterialPageRoute<void>(builder: (_) => page()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('the end of the page stays clear of the buttons', (tester) async {
    await pump(
      tester,
      HeroPage(
        title: 'April',
        footer: FilledButton(onPressed: () {}, child: const Text('Start')),
        slivers: [rows(20)],
      ),
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.text('Row 19')).dy,
      lessThan(tester.getTopLeft(find.byType(FilledButton)).dy),
    );
  });

  testWidgets('a lifted button stays above the keyboard', (tester) async {
    HeroPage page({required bool lifts}) => HeroPage(
      title: 'Colour',
      liftsFooter: lifts,
      footer: FilledButton(onPressed: () {}, child: const Text('Save')),
      slivers: const [SliverToBoxAdapter(child: TextField())],
    );
    double end() => tester.getBottomLeft(find.byType(FilledButton)).dy;

    await pump(tester, page(lifts: true));
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(end(), lessThanOrEqualTo(640 - 260));
    // Moving the button must not close the keyboard again.
    expect(
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );

    await pump(tester, page(lifts: false));
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pumpAndSettle();
    expect(end(), greaterThan(640 - 260));
  });

  testWidgets('can be pulled down', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await pump(tester, page());
    final title = tester.getTopLeft(find.text('April'));
    final finger = await tester.startGesture(const Offset(160, 300));
    await finger.moveBy(const Offset(0, 40));
    await finger.moveBy(const Offset(0, 200));
    await tester.pump();
    // The row with the title is held, so the clock keeps its ground.
    expect(tester.getTopLeft(find.text('April')), title);
    expect(tester.getTopLeft(find.text('In the hero')).dy, greaterThan(200));
    await finger.up();
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  });
}
