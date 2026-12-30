/// The large family once more, with months that start by themselves, a second
/// salary that is entered once, and two cards.
library;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import 'somebody.dart';

const _draws = bool.fromEnvironment('DRAW');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  testWidgets('months that start by themselves', (tester) async {
    debugDisableShadows = !_draws;
    final me = Somebody(
      tester,
      folder: 'again',
      draws: _draws,
      startsMonths: true,
    );
    await me.begin(Day(2027, 1, 1));
    await me.tap('Start without an account');
    await me.type('125000');
    await me.tap('Next');
    await me.tap('Rent');
    await me.type('25000');
    await me.tap('Next');
    await me.tap('Not now');
    var book = 100000;
    me.compare(book);
    // The second salary, from the button that everybody finds.
    await me.tap('Add expense');
    await me.tap('Received');
    me.look('received');
    await me.shoot('received');
    await me.fill('Amount', '45000');
    await me.fill('What is it for?', 'Wife salary');
    await me.tap('Every month');
    await me.tap('Save');
    await me.home();
    book += 45000;
    me.compare(book);
    // A phone on the EMI of a card, and two cards.
    await me.tap('Loans');
    await me.fill('Name', 'Phone on HDFC');
    await me.fill('EMI', '2500');
    await me.fill('Interest rate a year', '0');
    await me.fill('Still owed', '27500');
    await me.tap('Save');
    await me.home();
    for (final (name, amount) in [
      ('HDFC card', '12000'), ('ICICI card', '8000'), //
    ]) {
      await me.tap('Coming up', last: true);
      await me.tap('Add a bill');
      await me.type(name);
      await me.fill('Amount', amount);
      await me.tap('Category');
      await me.tap('Card bill');
      await me.tap('Save');
      await me.home();
    }
    book -= 2500 + 12000 + 8000;
    me.compare(book);
    await me.goOn(Day(2027, 1, 28));
    await me.tap('Add expense');
    await me.type('kirana 6000');
    await me.tap('Save');
    await me.home();
    book -= 6000;
    me.compare(book);

    // February is there without doing anything.
    await me.goOn(Day(2027, 2, 1));
    await me.home();
    me.look('February by itself');
    await me.shoot('february');
    const month = 125000 + 45000 - 25000 - 2500 - 12000 - 8000;
    me.compare(month);
    await me.tap('All fine');
    me.look('after All fine');
    await me.shoot('old-bills');
    await me.tap('All paid');
    await me.wait();
    me.look('after All paid');
    await me.tap('Decide');
    me.look('carry');
    await me.tapPart('Bring it into');
    await me.home();
    book += month;
    me.compare(book);
    // HDFC wants 15,000, with the kirana and the EMI in it.
    await me.tap('HDFC card');
    me.look('due');
    await me.type('15000');
    await me.tap('kirana');
    await me.shoot('due');
    me.look('due with kirana');
    await me.tap('Save');
    await me.home();
    // 6,500 in place of last month's 12,000.
    book += 12000 - 6500;
    me.compare(book);

    // March is never opened.
    await me.goOn(Day(2027, 4, 9));
    await me.home();
    me.look('April');
    await me.shoot('april');
    me.compare(month + 12000 - 6500);
    expect(
      me.notes.where((n) => n.contains('WRONG') || n.contains('BROKEN')),
      isEmpty,
    );
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
