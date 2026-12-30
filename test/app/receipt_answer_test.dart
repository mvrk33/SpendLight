import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/app/receipt_answer.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/l10n/app_localizations.dart';

/// All names and numbers are made up.
const paid = [
  'Transaction Successful',
  '07:10 pm on 27 Dec 2026',
  'Paid to',
  'SRI BALAJI STORES',
  '₹1,840',
  'Debited from',
  '₹1,840',
  'UTR: 123456789012',
];

void main() {
  const locale = Locale('en', 'IN');
  final texts = lookupTexts(locale);
  ReceiptAnswer answer(List<String> lines, {bool isLocked = false}) =>
      answerFor(
        lines,
        texts: texts,
        locale: locale,
        now: DateTime(2026, 12, 30, 9),
        isLocked: isLocked,
      );
  List<String> but(String from, String to) => [
    for (final line in paid) line.replaceAll(from, to),
  ];

  test('a payment is added, or waits for the lock, and says so', () {
    final open = answer(paid);
    expect(open.title, '₹1,840, Sri Balaji Stores');
    expect(open.body, 'Added');
    expect(open.isOnlyIfWanted, isFalse);
    expect(open.entry!.amount, 184000);
    expect(open.entry!.note, 'Sri Balaji Stores');
    expect(open.entry!.day, Day(2026, 12, 27));
    expect(
      answer(paid, isLocked: true).body,
      'Received. Unlock Spendlight to add it.',
    );
  });

  test('the same payment has the same ID, whichever app shares it', () {
    final first = answer(paid).entry!;
    final again = answer([
      'To: SRI BALAJI STORES',
      '₹1,840',
      'Completed',
      '27 Dec 2026, 8:24 pm',
      'UPI reference number',
      '123456789012',
    ]).entry!;
    expect(again.id, first.id);
    final other = answer(but('123456789012', '123456789013')).entry!;
    expect(other.id, isNot(first.id));
    // Without a number nobody can tell.
    final none = but('UTR: 123456789012', '');
    expect(answer(none).entry!.id, isNot(answer(none).entry!.id));
  });

  test('nothing is added that was not paid or not read for sure', () {
    expect(answer(but('Successful', 'Failed')).entry, isNull);
    expect(answer(but('Successful', 'Failed')).body, texts.receiptFailed);
    expect(answer(but('Paid to', 'Received from')).body, texts.receiptCameIn);
    expect(answer(but('₹', '7')).entry, isNull);
    expect(answer(but('₹', '7')).title, texts.receiptUnclear);
    expect(answer(['Happy birthday']).entry, isNull);
  });

  test('what was paid by credit card is only added if wanted', () {
    final byCard = answer([
      'Mobile recharge successful',
      '₹799',
      'Paid for',
      '9000000000',
      'Jio, Example State',
      'Paid from',
      'Example Bank Credit Card',
      'Order ID',
      '400-0000000-0000002',
      '25 Dec 2026',
    ]);
    expect(byCard.title, '₹799, Mobile recharge');
    expect(byCard.isOnlyIfWanted, isTrue);
    expect(byCard.entry, isNotNull);
    expect(byCard.body, texts.receiptByCard);
  });

  test('the bill of a card is a bill, and a day to come is today', () {
    final bill = answer([
      'PAYMENT SUCCESSFUL',
      '₹42,000',
      'deposited to card',
      'Example Bank has confirmed your',
      '19 Dec',
    ]).entry!;
    expect(bill.isCardBill, isTrue);
    expect(bill.note, 'Card bill Example Bank');
    expect(answer(but('27 Dec', '31 Dec')).entry!.day, Day(2026, 12, 30));
  });

  test('comes out of the inbox as it went in', () {
    final entry = answer(paid).entry!;
    final read = FromHome.fromJson(jsonDecode(jsonEncode(entry.toJson())));
    expect(read, isA<SharedReceipt>());
    expect((read! as SharedReceipt).toJson(), entry.toJson());
  });

  test('capitals become a name', () {
    expect(tidyName('NOVA MEDICALS'), 'Nova Medicals');
    expect(tidyName('SBI LIFE'), 'SBI Life');
    expect(tidyName('iTunes Store'), 'iTunes Store');
  });
}
