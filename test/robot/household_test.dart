/// The head of a family with two pays sets the app up and says whom things are
/// for, through the pages only.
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

  testWidgets('two pays, bills of one\'s own and a family', (tester) async {
    debugDisableShadows = !_draws;
    final me = Somebody(
      tester,
      folder: 'household',
      draws: _draws,
      startsMonths: true,
    );
    await me.begin(Day(2027, 1, 1));
    await me.tap('Start without an account');
    await me.type('125000');
    await me.tap('Next');
    await me.tap('Another pay');
    await me.fill('Name', 'Priya salary');
    await me.fill('Amount', '45000');
    await me.shoot('another-pay');
    await me.tap('Save');
    await me.tap('Your own bill');
    await me.fill('Name', 'Papa insurance');
    await me.fill('Amount', '9000');
    await me.tap('How often');
    me.look('how often');
    await me.tap('Every 3 months');
    await me.shoot('own-bill');
    await me.tap('Save');
    await me.tap('Your own bill');
    await me.fill('Name', 'Milk');
    await me.fill('Amount', '3000');
    await me.tap('Save');
    await me.shoot('bills');
    me.look('bills');
    await me.tap('School fees');
    await me.type('18000');
    await me.tap('Every month', last: true);
    await me.tap('Every 3 months');
    await me.shoot('school');
    await me.tap('Next');
    me.look('after the bills');
    await me.shoot('last-step');
    await me.tap('Not now');
    var book = 125000 + 45000 - 9000 - 3000 - 18000;
    me.compare(book);
    await me.shoot('home');

    // The family, in the settings.
    await me.tap('Settings');
    await me.tap('Family');
    await me.shoot('no-family');
    for (final name in ['Papa', 'Maa', 'Priya', 'Diya']) {
      await me.tap('Add somebody');
      await me.type(name);
      await me.tap('Save');
    }
    me.look('family');
    await me.shoot('family');
    await me.home();

    for (final (line, amount) in [
      ('medicine papa 640', 640),
      ('diya school bag 1200', 1200),
      ('kirana 4200', 4200),
      ('petrol 500', 500),
    ]) {
      await me.tap('Add expense');
      await me.type(line);
      if (amount == 640) await me.shoot('for-papa');
      await me.tap('Save');
      await me.home();
      book -= amount;
      me.compare(book);
    }
    // The insurance is Papa's.
    await me.tap('Papa insurance');
    me.look('a bill');
    await me.shoot('bill');
    await me.home();

    await me.tap('Spending', last: true);
    await me.tap('For whom');
    me.look('for whom');
    await me.shoot('for-whom');
    await me.tap('Papa');
    me.look('papa');
    await me.shoot('papa');
    await me.back();
    await me.tap('Everyone');
    me.look('everyone');
    await me.home();

    // The next month: the bills of every month, both pays, and one card.
    await me.goOn(Day(2027, 2, 1));
    await me.home();
    me.look('February');
    await me.shoot('february');
    const month = 125000 + 45000 - 3000;
    me.compare(month);
    await me.tap('It is paid');
    await me.tapPart('Add to');
    await me.home();
    me.look('after the card');
    expect(me.seesPart('has started'), isFalse);
    await me.shoot('february-done');
    me.compare(book + month);
    // The insurance and the school come again in April.
    for (final day in [Day(2027, 3, 1), Day(2027, 4, 1)]) {
      await me.goOn(day);
      await me.home();
      me.look('$day');
      me.compare(day.month == 4 ? month - 27000 : month);
    }
    expect(
      me.notes.where(
        (n) =>
            n.contains('WRONG') || n.contains('BROKEN') || n.contains('STUCK'),
      ),
      isEmpty,
    );
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 5)));
}
