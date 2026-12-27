import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/money_format.dart';

import 'show.dart';

void main() {
  late TextEditingController amount;

  Future<MoneyFormat> pump(
    WidgetTester tester, {
    String currency = 'INR',
    Locale locale = const Locale('en', 'IN'),
    bool isLarge = false,
  }) async {
    amount = TextEditingController();
    addTearDown(amount.dispose);
    final format = MoneyFormat(currency, locale);
    await show(
      tester,
      Scaffold(
        body: AmountField(
          controller: amount,
          format: format,
          label: 'Amount',
          spokenLabel: 'Amount for Rent',
          hasMarks: true,
          isLarge: isLarge,
          autofocus: true,
        ),
      ),
    );
    return format;
  }

  /// Types or deletes at the cursor, one key at a time, as on a phone.
  Future<void> press(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      final now = amount.value;
      final at = now.selection.extentOffset < 0
          ? now.text.length
          : now.selection.extentOffset;
      final isDelete = key == '<';
      if (isDelete && at == 0) continue;
      final before = now.text.substring(0, isDelete ? at - 1 : at);
      final typed = isDelete ? before : before + key;
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: typed + now.text.substring(at),
          selection: TextSelection.collapsed(offset: typed.length),
        ),
      );
      await tester.pump();
    }
  }

  testWidgets('an amount gets its marks while it is typed and deleted', (
    tester,
  ) async {
    final format = await pump(tester);
    await press(tester, '1234567');
    expect(amount.text, '12,34,567');
    expect(format.parse(amount.text), 123456700);
    await press(tester, '<<');
    expect(amount.text, '12,345');
    await press(tester, '.5');
    expect(amount.text, '12,345.5');
    expect(format.parse(amount.text), 1234550);
    await press(tester, '<<<<<<<<<');
    expect(amount.text, '');
  });

  testWidgets('deleting in the middle never stops at a mark', (tester) async {
    await pump(tester);
    await press(tester, '12500');
    amount.selection = const TextSelection.collapsed(offset: 3);
    // The mark goes first, but comes back, and the digit before it is next.
    await press(tester, '<<');
    expect(amount.text, '1,500');
    expect(amount.selection.extentOffset, 1);
  });

  testWidgets('a mark that somebody types is never taken for another amount', (
    tester,
  ) async {
    final format = await pump(tester);
    // Decimals with a comma, as many people write them.
    await press(tester, '12,50');
    expect(amount.text, '12,50');
    expect(format.parse(amount.text), 1250);
    await tester.enterText(find.byType(TextFormField), '');
    await tester.enterText(find.byType(TextFormField), '60,000');
    expect(format.parse(amount.text), 6000000);
  });

  testWidgets('each region gets its own marks', (tester) async {
    for (final (currency, locale, text) in [
      ('EUR', const Locale('de', 'DE'), '1.234.567'),
      ('USD', const Locale('en', 'US'), '1,234,567'),
      ('JPY', const Locale('en', 'IN'), '12,34,567'),
    ]) {
      final format = await pump(tester, currency: currency, locale: locale);
      await press(tester, '1234567');
      expect(amount.text, text);
      expect(format.parse(amount.text), 1234567 * format.wholeUnit);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a screen reader hears whose amount it is', (tester) async {
    final handle = tester.ensureSemantics();
    for (final isLarge in [false, true]) {
      await pump(tester, isLarge: isLarge);
      expect(find.text('Amount'), findsOneWidget);
      expect(find.semantics.byLabel(RegExp('Amount for Rent')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });
}
