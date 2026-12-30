import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/payment_receipt.dart';

/// Laid out like real ones. All names and numbers are made up.
const phonePe = '''
Transaction Successful
07:10 pm on 27 Dec 2026
Paid to
SB
SRI BALAJI STORES
₹1,840
ABC1234567@examplebank
Transfer Details
PhonePe Transaction ID
T2612270000000000000000
Debited from
XXXXX1234
₹1,840
UTR: 123456789012
Powered by
UPI''';

const longName = '''
Transaction Successful
10:15 am on 27 Dec 2026
Paid to
Green Valley Fruit And Vegetable
₹300
GV
shop
shopqr000abc@examplepay
Transfer Details
Debited from
₹300
UTR: 123456789013''';

const googlePay = '''
AK
To Anil K
+91 ••••• •0000
₹2,500
Pay again
Completed
4 Dec 2025, 5:20 pm
Example Bank 0000
UPI reference number
123456789014
To: ANIL KUMAR
••••00-1@examplebank on Google Pay
From: SOME BODY (Example Bank)
••••00-4@examplebank on Google Pay
Google transaction ID
AbCdEf_123''';

const asked = '''
S
STREAMING PLUS requested money from you
₹1,750
Plan topup
Completed
28 Apr 2026, 8:05 am
Payment of ₹1,750 completed
UPI reference number
123456789015
To: STREAMING PLUS
••••plus@examplepay''';

const failed = '''
To Anil Kumar
₹1,450
Payment failed
27 Apr 2026, 1:40 pm
Payment started
₹1,450 not debited
UPI reference number
123456789016
To: Anil Kumar''';

const powerBill = '''
amazon pay
Electricity bill payment successful
Thank you. Your payment will be updated within 24 hrs
₹1,520
Paid for
1234567890123
Example Power Distribution Corporation
Paid from
Example Bank Credit Card
**0000
Operator reference no
ABC123
Order ID
400-0000000-0000001
Date and time
6 Dec 2026,1:00 PM
Payment details
Bill amount
₹1,520
Convenience fee
₹5
Order total
₹1,525''';

const recharge = '''
amazon pay
Mobile recharge successful
To check the status, dial 000. Any plan of Rs. 349 or above
₹799
Paid for
Jio
9000000000
Jio, Example State
Paid from
Example Bank Credit Card
Order ID
400-0000000-0000002
25 Dec 2026, 3:15 PM
Convenience fee
₹0''';

const order = '''
amazon pay
Ordered successfully
₹18,240.35
Ordered
a
Phone X1 |6GB+128GB | Fres + 1 more item
Paid from
Example Bank Credit Card
Order ID
400-0000000-0000003,
400-0000000-0000004
Date and time
28 Dec 2026, 10:20 AM''';

const cardBill = '''
1:50
transaction detail
AMOUNT
PAYMENT SUCCESSFUL
₹42,000
payment received
19 DEC 8:50 AM
paid using upi
deposited to card
Example Bank has confirmed your
payment and will consider 19
protected by CRED guarantee
order id
AB00C00D00E1
utr
A1B2C3D4E5F6G7H8J9K0000000000000''';

final today = Day(2026, 12, 30);

PaymentReceipt? read(String text, {Day? on}) =>
    readReceipt(text.split('\n'), today: on ?? today);

void main() {
  test('PhonePe', () {
    final receipt = read(phonePe)!;
    expect(receipt.state, ReceiptState.paid);
    expect(receipt.amount, 184000);
    expect(receipt.payee, 'SRI BALAJI STORES');
    expect(receipt.address, 'ABC1234567@examplebank');
    expect(receipt.payeeKey, 'abc1234567@examplebank');
    expect(receipt.day, Day(2026, 12, 27));
    expect(receipt.reference, '123456789012');
    expect(receipt.isReady, isTrue);
  });

  test('a name on two lines, with the amount beside it', () {
    final receipt = read(longName)!;
    expect(receipt.payee, 'Green Valley Fruit And Vegetable shop');
    expect(receipt.amount, 30000);
    expect(receipt.address, 'shopqr000abc@examplepay');
  });

  test('Google Pay, where a part of the ID is hidden', () {
    final receipt = read(googlePay)!;
    expect(receipt.payee, 'ANIL KUMAR');
    expect(receipt.address, isNull);
    expect(receipt.payeeKey, 'name:anil kumar');
    expect(receipt.amount, 250000);
    expect(receipt.day, Day(2025, 12, 4));
    expect(receipt.reference, '123456789014');
    expect(receipt.isReady, isTrue);
  });

  test('a request that was paid', () {
    final receipt = read(asked)!;
    expect(receipt.payee, 'STREAMING PLUS');
    expect(receipt.amount, 175000);
    expect(receipt.isReady, isTrue);
  });

  test('a bill is known by its customer number, and the total counts', () {
    final receipt = read(powerBill)!;
    expect(receipt.purpose, 'Electricity bill');
    expect(receipt.payee, 'Example Power Distribution Corporation');
    expect(receipt.payeeKey, '1234567890123');
    expect(receipt.amount, 152500);
    expect(receipt.reference, '400-0000000-0000001');
    expect(receipt.isReady, isTrue);
  });

  test('a recharge, with other amounts in the small print', () {
    final receipt = read(recharge)!;
    expect(receipt.purpose, 'Mobile recharge');
    expect(receipt.payee, 'Jio');
    expect(receipt.account, '9000000000');
    expect(receipt.amount, 79900);
    expect(receipt.isReady, isTrue);
  });

  test('an order', () {
    final receipt = read(order)!;
    expect(receipt.payee, 'Amazon');
    expect(receipt.purpose, 'Phone X1');
    expect(receipt.amount, 1824035);
    expect(receipt.reference, '400-0000000-0000003');
    expect(receipt.isReady, isTrue);
  });

  test('what was paid with a credit card is said', () {
    for (final text in [powerBill, recharge, order]) {
      expect(read(text)!.isByCard, isTrue);
    }
    for (final text in [phonePe, googlePay, cardBill]) {
      expect(read(text)!.isByCard, isFalse);
    }
    final debit = powerBill.replaceFirst('Credit Card', 'Debit Card');
    expect(read(debit)!.isByCard, isFalse);
  });

  test('the bill of a card is recognised', () {
    final receipt = read(cardBill)!;
    expect(receipt.isCardBill, isTrue);
    expect(receipt.payee, 'Example Bank');
    expect(receipt.amount, 4200000);
    expect(receipt.day, Day(2026, 12, 19));
    expect(read(cardBill, on: Day(2027, 1, 2))!.day, Day(2026, 12, 19));
    expect(read(powerBill)!.isCardBill, isFalse);
  });

  test('what failed, waits or came in is never saved by itself', () {
    expect(read(failed)!.state, ReceiptState.failed);
    expect(read(failed)!.isReady, isFalse);
    final waiting = phonePe.replaceFirst('Successful', 'Pending');
    expect(read(waiting)!.isReady, isFalse);
    final received = phonePe.replaceFirst('Paid to', 'Received from');
    expect(read(received)!.state, ReceiptState.received);
    expect(read(received)!.isReady, isFalse);
  });

  test('is not sure of two amounts, or of one without its sign', () {
    final two = read(phonePe.replaceFirst('₹1,840', '₹1,960'))!;
    expect(two.isSure, isFalse);
    expect(two.isReady, isFalse);
    // The sign can look like a digit.
    final none = read(phonePe.replaceAll('₹', '3'))!;
    expect(none.amount, 3184000);
    expect(none.isSure, isFalse);
    expect(none.isReady, isFalse);
    // Another one has its sign, and counts.
    final one = read(phonePe.replaceFirst('₹', '3'))!;
    expect(one.amount, 184000);
    expect(one.isReady, isTrue);
  });

  test('paise, lakhs and other signs', () {
    int? amount(String text) =>
        read(phonePe.replaceAll('₹1,840', text))!.amount;
    expect(amount('₹1,25,000'), 12500000);
    expect(amount('₹99.50'), 9950);
    expect(amount('Rs. 450'), 45000);
    expect(amount('₹ 450.5'), 45050);
  });

  test('other pictures are no receipts', () {
    expect(read('Happy birthday\nCake ₹500'), isNull);
    expect(read(''), isNull);
  });
}
