import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/money_format.dart';

void main() {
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
  });

  test('regions with their own digits are left alone', () {
    expect(
      type('1250', currency: 'EGP', locale: const Locale('ar', 'EG')),
      '1250|',
    );
  });
}
