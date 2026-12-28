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
    String text = '',
  }) async {
    amount = TextEditingController(text: text);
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

  testWidgets('no handle hangs below an amount that is there already', (
    tester,
  ) async {
    await pump(tester, text: '60,000');
    final field = tester.state<EditableTextState>(find.byType(EditableText));
    expect(field.widget.focusNode.hasFocus, isTrue);
    expect(amount.selection, const TextSelection.collapsed(offset: 6));
    expect(field.widget.showSelectionHandles, isFalse);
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

  /// Types [keys] one after the other. `<` deletes, and the result has a `|`
  /// where the cursor is.
  String type(
    String keys, {
    String currency = 'INR',
    Locale locale = const Locale('en', 'IN'),
    TextEditingValue from = TextEditingValue.empty,
  }) {
    final grouping = AmountGrouping(MoneyFormat(currency, locale));
    var value = from;
    for (final key in keys.split('')) {
      final at = value.selection.extentOffset < 0
          ? value.text.length
          : value.selection.extentOffset;
      final before = value.text.substring(0, at);
      final next = key == '<'
          ? before.substring(0, before.length - 1)
          : before + key;
      value = grouping.formatEditUpdate(
        value,
        TextEditingValue(
          text: next + value.text.substring(at),
          selection: TextSelection.collapsed(offset: next.length),
        ),
      );
    }
    final at = value.selection.extentOffset;
    return '${value.text.substring(0, at)}|${value.text.substring(at)}';
  }

  test('marks follow the digits as they are typed and deleted', () {
    expect(type('1000000'), '10,00,000|');
    expect(type('125000<'), '12,500|');
    expect(type('12500.5'), '12,500.5|');
    expect(
      type('1234567', currency: 'USD', locale: const Locale('en', 'US')),
      '1,234,567|',
    );
    expect(
      type('1250,5', currency: 'EUR', locale: const Locale('de', 'DE')),
      '1.250,5|',
    );
  });

  test('the cursor stays at its digit', () {
    TextEditingValue at(int offset) => TextEditingValue(
      text: '12,500',
      selection: TextSelection.collapsed(offset: offset),
    );
    expect(type('9', from: at(1)), '1,9|2,500');
    expect(type('<', from: at(2)), '1|,500');
    // Deleting a mark only moves the cursor past it.
    expect(type('<', from: at(3)), '12|,500');
    expect(type('<<', from: at(3)), '1|,500');
  });

  test('a mark someone types may be a decimal and is left alone', () {
    expect(type('12,5'), '12,5|');
    expect(type('12,50'), '12,50|');
    expect(
      type('1.5', currency: 'JPY', locale: const Locale('ja', 'JP')),
      '1.5|',
    );
    expect(type('-50'), '-50|');
    expect(type('-1250'), '-1,250|');
  });

  test('regions with their own digits get them too', () {
    expect(
      type('1250', currency: 'EGP', locale: const Locale('ar', 'EG')),
      '١٬٢٥٠|',
    );
  });
}
