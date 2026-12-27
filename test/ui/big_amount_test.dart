import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/money_format.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/theme.dart';

void main() {
  final rupees = MoneyFormat('INR', const Locale('en', 'IN'));

  Future<void> show(WidgetTester tester, Widget amount, {double width = 390}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: themeFor(Palette.day),
          localizationsDelegates: Texts.localizationsDelegates,
          home: Center(
            child: SizedBox(width: width, child: amount),
          ),
        ),
      );

  /// What is written, with the size of each piece.
  List<(String, double)> pieces(WidgetTester tester) {
    final found = <(String, double)>[];
    void read(InlineSpan span, TextStyle? outer) {
      final style = outer?.merge(span.style) ?? span.style;
      if (span is! TextSpan) return;
      if (span.text case final text?) {
        found.add((text, double.parse(style!.fontSize!.toStringAsFixed(1))));
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        read(child, style);
      }
    }

    read(tester.widget<RichText>(find.byType(RichText)).text, null);
    return found;
  }

  testWidgets('the sign and the paise are smaller than the number', (
    tester,
  ) async {
    await show(tester, BigAmount(2341050, format: rupees));
    expect(pieces(tester), [('₹', 33.6), ('23,410', 42), ('.50', 22.7)]);
    expect(find.bySemanticsLabel('₹23,410.50'), findsOneWidget);

    await show(tester, BigAmount(-50000, format: rupees));
    expect(pieces(tester).map((p) => p.$1).join(), rupees(-50000));
  });

  for (final (currency, locale) in [
    ('JPY', const Locale('ja', 'JP')),
    ('KWD', const Locale('en', 'KW')),
    ('KWD', const Locale('ar', 'KW')),
    ('EUR', const Locale('de', 'DE')),
    ('CHF', const Locale('de', 'CH')),
    ('INR', const Locale('hi', 'IN')),
    ('IRR', const Locale('fa', 'IR')),
  ]) {
    testWidgets('$currency in $locale is written as everywhere else', (
      tester,
    ) async {
      final format = MoneyFormat(currency, locale);
      for (final amount in [0, 7, 123456789, -123450]) {
        await show(tester, BigAmount(amount, format: format));
        expect(pieces(tester).map((p) => p.$1).join(), format(amount));
      }
    });
  }

  testWidgets('from ten lakh the short form has no paise, but says them', (
    tester,
  ) async {
    await show(tester, BigAmount(99999950, format: rupees, isShort: true));
    expect(pieces(tester).last.$1, '.50');
    await show(tester, BigAmount(123456789, format: rupees, isShort: true));
    expect(pieces(tester).last.$1, '12,34,567');
    expect(find.bySemanticsLabel('₹12,34,567.89'), findsOneWidget);
  });

  testWidgets('shrinks instead of being cut off', (tester) async {
    await show(tester, BigAmount(9999999999999, format: rupees), width: 200);
    expect(tester.getSize(find.byType(BigAmount)).width, 200);
    expect(tester.getRect(find.byType(RichText)).width, closeTo(200, 0.1));
  });

  testWidgets('hidden amounts are dots and say so', (tester) async {
    final hidden = MoneyFormat('INR', const Locale('en', 'IN'), isHidden: true);
    await show(tester, BigAmount(2341050, format: hidden));
    expect(find.text(hiddenAmount), findsOneWidget);
    expect(find.bySemanticsLabel('Amount hidden'), findsOneWidget);

    // What is being typed has to be seen.
    await show(tester, BigAmount.typed('180', format: hidden));
    expect(find.bySemanticsLabel('₹180'), findsOneWidget);
  });

  testWidgets('shows what is typed, also half a decimal', (tester) async {
    for (final (typed, shown) in [
      ('', '₹0'),
      ('1250', '₹1,250'),
      ('12.', '₹12.'),
      ('12.5', '₹12.5'),
    ]) {
      await show(tester, BigAmount.typed(typed, format: rupees));
      expect(pieces(tester).map((p) => p.$1).join(), shown);
    }
  });

  testWidgets('a screen reader hears the whole while it counts up', (
    tester,
  ) async {
    await show(tester, BigAmount(2341050, format: rupees, counted: 0.5));
    expect(pieces(tester).map((p) => p.$1).join(), '₹11,705.50');
    expect(find.bySemanticsLabel('₹23,410.50'), findsOneWidget);
  });
}
