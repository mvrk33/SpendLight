import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/app_page.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/pin_pad.dart';
import 'package:spendlight/ui/sheet.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';

import 'show.dart';

void main() {
  group('the keypad', () {
    testWidgets('taps between two keys count as well', (tester) async {
      final typed = <String>[];
      await show(
        tester,
        Scaffold(
          body: Keypad(decimal: '.', onPress: typed.add),
        ),
      );
      final one = tester.getRect(find.widgetWithText(InkWell, '1'));
      expect(one.height, 51);
      await tester.tapAt(one.centerRight + const Offset(2, 0));
      await tester.tapAt(one.bottomCenter + const Offset(0, 4));
      await tester.tap(find.widgetWithText(InkWell, '.'));
      await tester.tap(findIcon(AppIcon.backspace));
      expect(typed, ['1', '4', '.', '<']);
    });

    testWidgets('digits keep their order from right to left', (tester) async {
      await show(
        tester,
        Scaffold(
          body: Keypad(decimal: '.', onPress: (_) {}),
        ),
        direction: TextDirection.rtl,
      );
      expect(
        tester.getCenter(find.text('1')).dx,
        lessThan(tester.getCenter(find.text('3')).dx),
      );
    });

    testWidgets('is accessible, also while nothing can be typed', (
      tester,
    ) async {
      for (final isDark in [true, false]) {
        for (final scale in [1.0, 2.0]) {
          for (final onPress in [(String _) {}, null]) {
            await show(
              tester,
              Scaffold(
                body: Keypad(decimal: '.', onPress: onPress),
              ),
              width: 320,
              height: 600,
              textScale: scale,
              isDark: isDark,
            );
            await expectAccessible(tester);
          }
        }
      }
    });
  });

  group('the PIN pad', () {
    Widget pad({
      String? message,
      ValueChanged<int>? onTyped,
      VoidCallback? onBiometrics,
      Future<void> Function(String)? onEntered,
    }) => Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: PinPad(
            message: message,
            onTyped: onTyped,
            onBiometrics: onBiometrics,
            onEntered: onEntered ?? (_) async {},
          ),
        ),
      ),
    );

    List<BoxDecoration> dots(WidgetTester tester) => [
      for (final dot in tester.widgetList<AnimatedContainer>(
        find.byType(AnimatedContainer),
      ))
        dot.decoration! as BoxDecoration,
    ];

    testWidgets('the dots fill as digits are typed', (tester) async {
      for (final isDark in [true, false]) {
        final counts = <int>[];
        await show(tester, pad(onTyped: counts.add), isDark: isDark);
        for (final digit in ['1', '2', '3']) {
          await tester.tap(find.text(digit));
        }
        await tester.tap(findIcon(AppIcon.backspace));
        await tester.pumpAndSettle();
        expect(counts, [1, 2, 3, 2]);
        expect(dots(tester).where((d) => d.color!.a == 1), hasLength(2));
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a wrong PIN shakes the dots, but not with less movement', (
      tester,
    ) async {
      for (final isCalm in [false, true]) {
        String? message;
        await show(
          tester,
          StatefulBuilder(
            builder: (context, setState) => pad(
              message: message,
              onEntered: (_) async => setState(() => message = 'Wrong PIN'),
            ),
          ),
          isCalm: isCalm,
        );
        final dot = find.byType(AnimatedContainer).first;
        final still = tester.getCenter(dot).dx;
        for (final digit in '135790'.split('')) {
          await tester.tap(find.text(digit));
          await tester.pump();
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        expect(find.text('Wrong PIN'), findsOneWidget);
        expect(tester.getCenter(dot).dx, isCalm ? still : isNot(still));
        await tester.pumpAndSettle();
        expect(tester.getCenter(dot).dx, still);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('offers the fingerprint only where it can be used', (
      tester,
    ) async {
      await show(tester, pad());
      expect(findIcon(AppIcon.fingerprint), findsNothing);
      var asked = 0;
      await show(tester, pad(onBiometrics: () => asked++));
      await tester.tap(find.bySemanticsLabel('Use fingerprint or face'));
      expect(asked, 1);
    });

    testWidgets('is accessible', (tester) async {
      for (final isDark in [true, false]) {
        await show(
          tester,
          pad(message: 'Wrong PIN. 3 tries left.', onBiometrics: () {}),
          width: 320,
          height: 700,
          textScale: 2,
          isDark: isDark,
        );
        await expectAccessible(tester);
      }
    });
  });

  group('sheets', () {
    /// Like the router: the sheet is one of its pages.
    Widget withSheet(SheetPage sheet) {
      final pages = ValueNotifier<List<Page<void>>>([
        const AppPage(child: Scaffold(body: Text('Below'))),
        sheet,
      ]);
      return ValueListenableBuilder(
        valueListenable: pages,
        builder: (context, shown, _) => Navigator(
          pages: shown,
          onDidRemovePage: (page) => pages.value = [
            for (final p in shown)
              if (p != page) p,
          ],
        ),
      );
    }

    SheetPage usual({int lines = 20}) => SheetPage(
      child: SheetBody(
        title: 'Money for goals each month',
        button: FilledButton(onPressed: () {}, child: const Text('Save')),
        children: [
          const TextField(decoration: InputDecoration(labelText: 'Amount')),
          for (var i = 0; i < lines; i++) Text('Line $i'),
        ],
      ),
    );

    testWidgets('keep the title and the button in sight', (tester) async {
      await show(tester, withSheet(usual()), bottom: 48);
      await tester.drag(find.text('Line 5'), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close').hitTestable(), findsOneWidget);
      final save = tester.getRect(find.byType(FilledButton));
      expect(save.bottom, 844 - 48);
      final title = tester.getRect(find.text('Money for goals each month'));
      expect(title.center.dx, moreOrLessEquals(195, epsilon: 0.5));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(SheetBody), findsNothing);
      expect(find.text('Below'), findsOneWidget);
    });

    testWidgets('a field keeps the keyboard where there is little room', (
      tester,
    ) async {
      await show(tester, withSheet(usual()), width: 844, height: 390);
      await tester.showKeyboard(find.byType(TextField));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
    });

    testWidgets('a full one reaches behind the clock and knows its height', (
      tester,
    ) async {
      late double top;
      await show(
        tester,
        withSheet(
          SheetPage(
            isFull: true,
            child: Builder(
              builder: (context) {
                top = MediaQuery.paddingOf(context).top;
                return const Column(
                  children: [
                    Spacer(),
                    SheetPanel(
                      child: SizedBox(height: 300, width: double.infinity),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      expect(top, 40);
      expect(tester.getRect(find.byType(SheetPanel)).bottom, 844);
      expect(tester.getSize(find.byType(SheetPanel)).height, 312);
    });

    testWidgets('fade in their place with less movement', (tester) async {
      await show(tester, const SizedBox(), isCalm: true);
      await tester.pumpWidget(const SizedBox());
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          theme: themeFor(Palette.day),
          localizationsDelegates: Texts.localizationsDelegates,
          navigatorKey: key,
          home: const Scaffold(),
        ),
      );
      for (final (page, content) in [
        (usual(), find.byType(SheetBody)),
        (const AppPage(child: Text('Page')), find.text('Page')),
      ]) {
        key.currentState!.push(page.createRoute(key.currentContext!));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        final place = tester.getRect(content);
        final fade = tester.widget<FadeTransition>(
          find
              .ancestor(of: content, matching: find.byType(FadeTransition))
              .first,
        );
        expect(fade.opacity.value, moreOrLessEquals(0.5, epsilon: 0.1));
        await tester.pump(const Duration(milliseconds: 70));
        expect(tester.getRect(content), place);
        expect(fade.opacity.value, 1);
        key.currentState!.pop();
        await tester.pumpAndSettle();
        expect(content, findsNothing);
      }
    });

    testWidgets('are accessible', (tester) async {
      for (final isDark in [true, false]) {
        for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
          await show(
            tester,
            // With more, one ends right above the button, whose colours would
            // then be taken for those of the text.
            withSheet(usual(lines: 3)),
            width: width,
            textScale: scale,
            isDark: isDark,
          );
          await expectAccessible(tester);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  });
}
