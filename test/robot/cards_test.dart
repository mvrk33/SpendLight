/// Two credit cards, a phone on card EMI and three loans, through the pages only.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/quick_entry.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import 'somebody.dart';

const _draws = bool.fromEnvironment('DRAW');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  testWidgets('cards and loans', (tester) async {
    debugDisableShadows = !_draws;
    final me = Somebody(tester, folder: 'cards', draws: _draws);
    await me.begin(Day(2027, 1, 1));
    await me.tap('Start without an account');
    await me.type('150000');
    await me.tap('Next');
    await me.tap('Rent');
    await me.type('20000');
    await me.tap('Next');
    await me.tap('Not now');
    // 1,50,000 less 20,000.
    var book = 130000;
    me.compare(book);
    // Three loans, and a phone bought on the EMI of a card.
    for (final (name, emi, rate, owed) in [
      ('Home loan', '32000', '8.5', '2800000'),
      ('Personal loan', '9000', '14', '180000'),
      ('Gold loan', '5000', '11', '60000'),
      ('Phone on HDFC', '2500', '0', '27500'),
    ]) {
      await me.tap('Loans');
      // Straight to the only loan there is, which leads on to another one.
      if (name == 'Personal loan') await me.tap('More');
      if (!me.sees('Save')) await me.tap('Add a loan');
      await me.fill('Name', name);
      await me.fill('EMI', emi);
      await me.fill('Interest rate a year', rate);
      await me.fill('Still owed', owed);
      await me.tap('Save');
      await me.home();
      book -= int.parse(emi);
      me.compare(book);
    }
    await me.tap('Loans');
    me.look('four loans');
    await me.shoot('loans');
    await me.home();
    // The two cards as bills, which are planned with what they usually are.
    for (final (name, amount) in [
      ('HDFC card', '15000'), ('ICICI card', '8000'), //
    ]) {
      await me.tap('Coming up', last: true);
      await me.tap('Add a bill');
      await me.type(name);
      await me.fill('Amount', amount);
      await me.tap('Category');
      await me.tap('Card bill');
      me.look('card as a bill');
      await me.tap('Save');
      await me.home();
      book -= int.parse(amount);
      me.compare(book);
    }
    await me.shoot('two-cards');
    // Bought with the first card, and logged at once.
    await me.tap('Add expense');
    await me.type('groceries 6000');
    await me.tap('Save');
    await me.wait();
    await me.home();
    book -= 6000;
    me.compare(book);
    // Pays the whole HDFC bill of 15,000, with the groceries and the EMI in it.
    await me.goOn(Day(2027, 1, 20));
    await me.home();
    await me.tap('HDFC card');
    me.look('paying the card');
    await me.shoot('pay-card');
    await me.tap('Paid');
    me.look('paid chosen');
    await me.tap('Save');
    me.look('card paid');
    await me.home();
    me.note('left ${me.left()}, book with everything twice $book');
    // The receipt of the other card comes in from the payment app.
    me.quick.inbox['r'] = SharedReceipt(
      id: 'r',
      amount: 740000,
      note: 'Card bill ICICI Bank',
      isCardBill: true,
      day: Day(2027, 1, 20),
      at: 1,
    );
    me.quick.tell();
    await me.rest();
    me.look('receipt of ICICI');
    me.note('left ${me.left()}');
    await me.home();
    me.look('home after the receipt');
    // February and March: everything is ticked.
    for (final (month, name) in [(2, 'February'), (3, 'March')]) {
      me.note('--- $name');
      await me.goOn(Day(2027, month, 2));
      await me.home();
      await me.tap('Set up $name');
      await me.tap('Start fresh');
      await me.tap('Start $name');
      await me.home();
      await me.tap('Coming up', last: true);
      for (final loan in [
        'Home loan', 'Personal loan', 'Gold loan', 'Phone on HDFC', //
      ]) {
        await me.tap('Mark $loan as paid');
        await me.wait();
      }
      await me.home();
      // 1,50,000 less 91,500 of bills and EMIs.
      me.compare(58500);
      me.quick.inbox['r$month'] = SharedReceipt(
        id: 'r$month',
        amount: 1210000,
        // Once with the name of the bill, and once as another app writes it.
        note: month == 2 ? 'Card bill HDFC Bank' : 'Card bill Example Bank',
        isCardBill: true,
        day: Day(2027, month, 2),
        at: month,
      );
      me.quick.tell();
      await me.rest();
      // The bill of 15,000 was 12,100. Without the name of a card nobody can know
      // which one it was, so it is an expense until the user says so.
      me.compare(month == 2 ? 61400 : 46400);
    }
    await me.home();
    await me.tap('Loans');
    me.look('loans in March');
    await me.shoot('loans-march');
    for (final loan in [
      'Home loan', 'Personal loan', 'Gold loan', 'Phone on HDFC', //
    ]) {
      await me.home();
      await me.tap('Loans');
      await me.tap(loan, last: true);
      me.look('page of $loan');
    }
    // The gold loan is paid back at once.
    await me.home();
    await me.tap('Loans');
    await me.tap('Gold loan', last: true);
    await me.tap('Paid extra');
    me.look('extra');
    await me.shoot('extra');
    expect(
      me.notes.where(
        (n) =>
            n.contains('WRONG') ||
            n.contains('BROKEN') ||
            n.contains('no field'),
      ),
      isEmpty,
    );
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
