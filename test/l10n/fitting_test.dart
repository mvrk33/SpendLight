import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/month/decisions.dart';
import 'package:spendlight/features/new_month/bill_row.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/card_stack.dart';
import 'package:spendlight/ui/cards.dart';
import 'package:spendlight/ui/chip_label.dart';
import 'package:spendlight/ui/goal_look.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/lamp_page.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/money_card.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/money_tint.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/tab_look.dart';
import 'package:spendlight/ui/text_styles.dart';
import 'package:spendlight/ui/theme.dart';

import '../ui/sample_month.dart';
import '../ui/show.dart' show findIcon;
import 'arb_checks.dart';

/// Whether the words of every language have room on the smallest phone. In the
/// real fonts, because the ones for tests have letters of one width.
void main() {
  setUpAll(() async {
    for (final font in {
      fontName,
      for (final script in Script.values) ...script.fonts,
    }) {
      final loader = FontLoader(font);
      for (final file in fontFiles(font)) {
        loader.addFont(File(file).readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  });

  // Every word on a large button. Those with an amount or a name in it are left
  // to the pictures of the pages.
  final onButtons = {
    for (final file in Directory('lib/features').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        for (final button in RegExp(
          r'MainButton\(([^;]*?)onPressed',
        ).allMatches(file.readAsStringSync()))
          for (final key in RegExp(
            r'texts\.(\w+)\b(?!\()',
          ).allMatches(button[1]!))
            key[1]!,
  };

  Future<void> show(
    WidgetTester tester,
    String language,
    Widget child,
    double scale, {
    double width = 320,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 640);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Palette.day, script: Script.of(language)),
        locale: appLocale(chosen: language, country: 'IN'),
        localizationsDelegates: Texts.localizationsDelegates,
        supportedLocales: [appLocale(chosen: language, country: 'IN')],
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The words that are cut, or broken within a word.
  List<String> tooLong(WidgetTester tester) => [
    for (final text in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    ))
      if (text.didExceedMaxLines ||
          text.getMinIntrinsicWidth(double.infinity) > text.size.width + 0.5)
        text.text.toPlainText(),
  ];

  test('there are buttons to check', () {
    expect(onButtons, containsAll(['save', 'next', 'cancel', 'setupStart']));
    expect(textsOf('en').keys, containsAll(onButtons));
  });

  final sizes = [
    for (final width in [320.0, 390.0])
      for (final scale in [1.0, 1.3, 2.0]) (width, scale),
  ];

  for (final language in spokenLanguages) {
    testWidgets('large buttons have room in $language', (tester) async {
      // A text that is still missing is shown in English.
      final texts = {...textsOf('en'), ...textsOf(language)};
      for (final scale in [1.0, 1.3, 2.0]) {
        await show(
          tester,
          language,
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  for (final key in onButtons)
                    MainButton(texts[key]!, onPressed: () {}),
                ],
              ),
            ),
          ),
          scale,
        );
        expect(find.byType(MainButton), findsNWidgets(onButtons.length));
        expect(tooLong(tester), isEmpty, reason: 'at $scale');
        // More lines than these would hardly look like a button.
        final most = switch (scale) {
          1 => 2,
          1.3 => 3,
          _ => 4,
        };
        expect(
          [
            for (final text in tester.renderObjectList<RenderParagraph>(
              find.byType(RichText),
            ))
              if (text.size.height >
                  (most + 0.5) * text.getMaxIntrinsicHeight(double.infinity))
                text.text.toPlainText(),
          ],
          isEmpty,
          reason: 'at $scale',
        );
      }
    });

    testWidgets('two buttons beside each other have room in $language', (
      tester,
    ) async {
      final texts = lookupTexts(Locale(language));
      for (final (other, main) in [
        (texts.cancel, texts.restore),
        (texts.debtBorrowed, texts.debtLent),
        (texts.goalTakeOutShort, texts.goalAdd),
        (texts.cancel, texts.saveAmount('₹1,25,000')),
      ]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          await show(
            tester,
            language,
            Scaffold(
              body: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    TwoButtons(
                      other: MainButton(other, onPressed: () {}),
                      main: MainButton(main, onPressed: () {}),
                    ),
                  ],
                ),
              ),
            ),
            scale,
          );
          expect(tooLong(tester), isEmpty, reason: 'at $scale');
        }
      }
    });

    testWidgets('the title row of the lock step has room in $language', (
      tester,
    ) async {
      final texts = lookupTexts(Locale(language));
      for (final scale in [1.0, 1.3, 2.0, 3.0]) {
        await show(
          tester,
          language,
          LampPage(
            title: texts.setupLockTitle,
            bar: LampBar(
              title: texts.setupStep(3, 4),
              onBack: () {},
              backLabel: texts.back,
              action: LinkButton(texts.notNow, onPressed: () {}),
            ),
          ),
          scale,
        );
        // Nothing is wider than the row, and the title can still be read.
        expect(tester.takeException(), isNull, reason: 'at $scale');
        final title = tester.getRect(
          find.ancestor(
            of: find.text(texts.setupStep(3, 4)),
            matching: find.byType(FittedBox),
          ),
        );
        expect(title.width, greaterThan(35), reason: 'at $scale');
      }
    });

    testWidgets('the bar has room in $language', (tester) async {
      final texts = lookupTexts(Locale(language));
      for (final scale in [1.0, 2.0]) {
        await show(
          tester,
          language,
          Scaffold(
            bottomNavigationBar: NavBar(
              tabs: [
                (icon: tabIcon(AppTab.plan), name: texts.tabMonth),
                for (final tab in AppTab.values.take(3))
                  (icon: tabIcon(tab), name: tabName(texts, tab)),
              ],
              selected: 0,
              onSelected: (_) {},
              onAdd: () {},
            ),
          ),
          scale,
        );
        expect(tooLong(tester), isEmpty, reason: 'at $scale');
      }
    });

    testWidgets('the cards of the month have room in $language', (
      tester,
    ) async {
      final texts = lookupTexts(Locale(language));
      final format = MoneyFormat('INR', const Locale('en', 'IN'));
      for (final (width, scale) in [...sizes, (800.0, 1.0)]) {
        for (final spent in [458950, 12345678]) {
          await show(
            tester,
            language,
            Scaffold(
              body: SingleChildScrollView(
                child: CardStack(
                  front: Lamp(
                    summary: sampleMonth(spent: spent, salary: 25000000),
                    format: format,
                    period: sampleApril,
                    today: Day(2027, 4, 12),
                    onTap: () {},
                    onHide: () {},
                  ),
                  behind: [
                    (
                      icon: AppIcon.plane,
                      name: texts.goalsTitle,
                      amount: texts.ofAmount('₹10,000', '₹10,000'),
                      colour: CardColours.goals,
                      onTap: null,
                    ),
                    (
                      icon: AppIcon.calendar,
                      name: texts.tabBills,
                      amount: texts.toPay('₹20,500'),
                      colour: CardColours.bills,
                      onTap: null,
                    ),
                  ],
                ),
              ),
            ),
            scale,
            width: width,
          );
          final reason = '$width at $scale';
          expect(tester.takeException(), isNull, reason: reason);
          expect(tooLong(tester), isEmpty, reason: reason);
          // Nothing lies under the eye or the wallet. On a tablet that is also
          // what is left for a day.
          final label = tester.getRect(find.text(texts.leftToSpend));
          final number = tester.getRect(
            find.descendant(
              of: find.byType(BigAmount),
              matching: find.byType(RichText),
            ),
          );
          final eye = tester.getRect(
            find.descendant(
              of: find.byType(IconButton),
              matching: find.byType(LineIcon),
            ),
          );
          final words = [
            label,
            number,
            if (spent == 458950)
              tester.getRect(
                find.text(
                  texts.perDay(
                    format.roughly(
                      sampleMonth(spent: spent, salary: 25000000).perDay!,
                    ),
                    19,
                  ),
                  findRichText: true,
                ),
              ),
          ];
          for (final word in [label, ...words.skip(2)]) {
            expect(word.overlaps(eye), isFalse, reason: reason);
          }
          final wallet = findIcon(AppIcon.wallet);
          if (wallet.evaluate().isNotEmpty) {
            for (final word in words) {
              expect(
                word.overlaps(tester.getRect(wallet)),
                isFalse,
                reason: reason,
              );
            }
          }
          // The amounts of the other cards hardly get smaller.
          final amount = find.descendant(
            of: find.text(texts.toPay('₹20,500')),
            matching: find.byType(RichText),
          );
          expect(
            tester.getRect(amount).width / tester.getSize(amount).width,
            greaterThan(0.79),
            reason: reason,
          );
        }
      }
    });

    testWidgets('a better amount for a bill has room in $language', (
      tester,
    ) async {
      final texts = lookupTexts(Locale(language));
      for (final (width, scale) in sizes) {
        await show(
          tester,
          language,
          Scaffold(
            body: GroupedList(
              children: [
                BillRow(
                  name: texts.billInternet,
                  details: '15 Apr',
                  icon: AppIcon.wifi,
                  tint: MoneyTint.need,
                  amount: '₹1,000',
                  isOn: true,
                  onChanged: (_) {},
                  onEdit: () {},
                  offer: Offer(
                    action: texts.useAmount('₹1,099'),
                    reason: texts.amountSameTwice,
                    onTap: () {},
                  ),
                ),
              ],
            ),
          ),
          scale,
          width: width,
        );
        final reason = '$width at $scale';
        expect(tooLong(tester), isEmpty, reason: reason);
        if (scale > 1.3) continue;
        // Not a column of single letters beside the button.
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(texts.amountSameTwice),
            matching: find.byType(RichText),
          ),
        );
        expect(
          words.size.height,
          lessThan(3.5 * words.getMaxIntrinsicHeight(double.infinity)),
          reason: reason,
        );
      }
    });

    testWidgets('what waits on the Month screen has room in $language', (
      tester,
    ) async {
      for (final (width, scale) in sizes) {
        await show(
          tester,
          language,
          const ProviderScope(
            child: Scaffold(
              body: SingleChildScrollView(child: BackupDecision()),
            ),
          ),
          scale,
          width: width,
        );
        expect(tooLong(tester), isEmpty, reason: '$width at $scale');
      }
    });

    testWidgets('chips and switches have room in $language', (tester) async {
      final texts = lookupTexts(Locale(language));
      for (final (width, scale) in sizes) {
        await show(
          tester,
          language,
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      children: [
                        for (final type in GoalType.values)
                          ChoiceChip(
                            avatar: const LineIcon(AppIcon.flag, size: 20),
                            label: ChipLabel(goalTypeName(texts, type)),
                            selected: false,
                            onSelected: (_) {},
                          ),
                      ],
                    ),
                  ),
                  GroupedList(
                    children: [
                      SwitchRow(
                        icon: AppIcon.bell,
                        title: texts.remindersTurnOn,
                        details: texts.remindersHint,
                        isOn: true,
                        onChanged: (_) {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          scale,
          width: width,
        );
        expect(tooLong(tester), isEmpty, reason: '$width at $scale');
      }
    });
  }
}
