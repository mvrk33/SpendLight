/// A year in a large family, through the pages only.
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

  testWidgets('a year in a large family', (tester) async {
    debugDisableShadows = !_draws;
    final me = Somebody(tester, draws: _draws);
    await me.begin(Day(2027, 1, 1));
    await me.tap('Start without an account');
    await me.type('125000');
    await me.tap('Next');
    for (final (bill, amount) in [
      ('Rent', '25000'), ('Electricity', '3500'), ('Internet', '999'), //
      ('Phone', '1200'), ('School fees', '15000'), ('Family support', '8000'),
      ('Help at home', '6000'),
    ]) {
      await me.tap(bill);
      await me.type(amount);
    }
    await me.shoot('bills');
    await me.tap('Next');
    await me.tap('Not now');
    me.look('home');
    await me.shoot('home');
    // January
    await me.goOn(Day(2027, 1, 2));
    Future<void> spend(String line, [String? category]) async {
      await me.tap('Add expense');
      await me.type(line);
      if (category != null && !await me.tap(category)) await me.tap('All');
      await me.tap('Save');
      me.look('after $line');
    }

    await spend('milk 60');
    await spend('sabzi 350');
    await spend('kirana 4200');
    await me.wait();
    await me.home();
    await me.tapPart('kirana');
    me.look('expense');
    await me.tap('Delete');
    me.look('deleted');
    await me.tap('Undo');
    await me.wait();
    await me.tap('Coming up');
    me.look('coming up');
    await me.tap('School fees');
    await me.tap('How often');
    await me.tap('Every 3 months');
    me.look('school');
    await me.tap('Next payment');
    me.look('day');
    await me.shoot('day');
    await me.back();
    await me.tap('Save');
    await me.tap('Add a bill');
    me.look('new bill');
    await me.type('LIC premium');
    await me.fill('Amount', '24000');
    await me.tap('How often');
    await me.tap('Every year');
    me.look('yearly');
    await me.shoot('yearly');
    await me.tap('Save');
    me.look('after LIC');
    // Pays what is due, the salary comes, and the second one.
    await me.goOn(Day(2027, 1, 5));
    await me.home();
    await me.tap('My salary has arrived');
    await me.wait();
    await me.tap('Mark Rent as paid');
    me.look('rent paid');
    await me.tap('₹36,691');
    me.look('worked out');
    await me.tap('Add extra income');
    await me.type('45000');
    await me.fill('What is it for?', 'Wife salary');
    await me.tap('Save');
    await me.back();
    await me.wait();
    me.look('two incomes');
    await me.home();
    // The LIC premium is due in March.
    await me.tap('LIC premium');
    me.look('LIC');
    await me.tap('Next payment');
    await me.tap('Next month');
    await me.tap('Next month');
    await me.tap('15');
    await me.tap('OK');
    await me.tap('Save');
    await me.home();
    me.look('LIC in March');
    // A car on EMI.
    await me.tap('Loans');
    await me.fill('Name', 'Car');
    await me.fill('EMI', '14500');
    await me.fill('Interest rate a year', '9.5');
    await me.fill('Still owed', '410000');
    me.look('loan filled');
    await me.shoot('loan');
    await me.tap('Save');
    await me.home();
    me.look('home with loan');
    await me.tap('Coming up');
    me.look('bills with loan');
    await me.tap('Car');
    me.look('car bill');
    await me.home();
    // Lent to a brother, and a dinner that is split.
    await me.tap('Split');
    await me.tap('Lent');
    await me.type('Ravi');
    await me.fill('Amount', '10000');
    await me.tap('Save');
    await me.home();
    me.look('after lending');
    await me.tap('Plan');
    await me.tap('Choose an amount');
    me.look('goals amount');
    await me.shoot('goals');
    await me.home();
    await me.tap('Plan');
    await me.tapPart('What are you saving for');
    me.look('goal');
    await me.home();
    await me.goOn(Day(2027, 1, 20));
    await me.home();
    for (final bill in ['School fees', 'Electricity', 'Internet', 'Phone']) {
      if (me.sees('Mark $bill as paid')) {
        await me.tap('Mark $bill as paid');
        await me.wait();
      }
    }
    me.look('20 January');
    await me.goOn(Day(2027, 2, 1));
    await me.tap('Set up February');
    me.look('set up');
    await me.shoot('set-up');
    await me.tap('Bring it into February');
    await me.tap('Start February');
    me.look('February');
    await me.home();
    // The first goal.
    await me.tap('Plan');
    await me.tap('Choose an amount');
    await me.type('10000');
    await me.tap('Save');
    me.look('plan with goals');
    await me.tap('Add goal');
    me.look('goal');
    await me.shoot('goal');
    await me.tap('Trip');
    await me.fill('Name', 'Family trip');
    await me.fill('How much do you need?', '60000');
    await me.tap('Save');
    me.look('goal saved');
    await me.shoot('plan');
    await me.home();
    // A dinner with friends.
    await me.tap('Add expense');
    await me.type('dinner 2400');
    await me.tap('Split a bill');
    me.look('split');
    await me.fill('Name of a friend', 'Suresh');
    await me.tap('Done');
    me.look('split done');
    await me.tap('Save');
    me.look('split saved');
    await me.wait();
    await me.home();
    // Shoes that go back to the shop.
    await spend('shoes 1800');
    await me.wait();
    await me.tapPart('shoes');
    await me.tap('Money back');
    me.look('money back');
    await me.tap('Save');
    me.look('money back saved');
    await me.home();
    // Limits.
    await me.tap('Set limits');
    await me.fill('Needs', '60000');
    await me.fill('Wants', '20000');
    await me.tap('Save');
    me.look('limits saved');
    await me.home();
    me.look('home with limits');
    // March: the date is forgotten once, and the wedding of a cousin.
    await me.goOn(Day(2027, 3, 3));
    me.look('3 March');
    await me.tap('Set up March');
    me.look('set up');
    await me.tap('Bring it into March');
    await me.tap('Start March');
    await me.home();
    me.look('March');
    await me.tap('Events');
    me.look('events');
    await me.tap('Add event');
    await me.tap('Wedding');
    me.look('wedding');
    await me.fill('Name', 'Priya wedding');
    await me.tap('First day');
    await me.tap('20');
    await me.tap('OK');
    await me.fill('Budget', '50000');
    await me.tap('Save');
    me.look('wedding saved');
    await me.shoot('wedding');
    await me.goOn(Day(2027, 3, 12));
    await me.tap('Add expense');
    await me.type('saree 12000');
    me.look('saree, for the wedding?');
    await me.tap('Save');
    await me.home();
    // The brother gives some of it back.
    await me.tap('Ravi');
    me.look('Ravi');
    await me.home();
    // Pays everything that is open, one by one.
    Future<void> payAll() async {
      await me.home();
      if (me.sees('My salary has arrived')) {
        await me.tap('My salary has arrived');
        await me.wait();
      }
      await me.tap('Coming up');
      for (final bill in [
        'Car', 'Rent', 'Electricity', 'Internet', 'Phone', 'School fees', //
        'Family support', 'Help at home', 'LIC premium',
      ]) {
        if (find.byTooltip('Mark $bill as paid').evaluate().isEmpty &&
            !await me.reachText('Mark $bill as paid')) {
          continue;
        }
        await me.tap('Mark $bill as paid');
        await me.wait();
      }
      await me.home();
    }

    await payAll();
    me.look('all paid');
    await me.goOn(Day(2027, 4, 1));
    await me.tap('Set up April');
    await me.tap('Bring it into April');
    await me.tap('Start April');
    await me.home();
    // A raise, and more rent from now on.
    await me.tap('Rent');
    await me.fill('Amount', '27000');
    await me.tap('Save');
    // 1,25,000 and 1,64,393 brought over, 76,199 of bills, 10,000 for goals.
    var book = 125000 + 164393 - 76199 - 10000;
    me.compare(book);

    Future<void> buy(String line, int amount, [String? category]) async {
      await me.tap('Add expense');
      await me.type(line);
      if (category != null) {
        if (!me.sees(category)) await me.tap('All');
        await me.tap(category);
      }
      await me.tap('Save');
      await me.wait();
      book -= amount;
      await me.home();
      me.compare(book);
    }

    Future<void> secondSalary() async {
      await me.tap(me.page()[me.page().indexOf('Left to spend') + 1]);
      await me.tap('Add extra income');
      await me.type('45000');
      await me.fill('What is it for?', 'Wife salary');
      await me.tap('Save');
      await me.back();
      await me.wait();
      await me.home();
      book += 45000;
      me.compare(book);
    }

    await secondSalary();
    await buy('kirana 6200', 6200);
    await payAll();
    me.compare(book);
    const names = [
      '', 'January', 'February', 'March', 'April', 'May', 'June', 'July', //
      'August', 'September', 'October', 'November', 'December',
    ];
    for (var month = 5; month <= 12; month++) {
      await me.goOn(Day(2027, month, 1));
      await me.home();
      if (!await me.tap('Set up ${names[month]}')) break;
      await me.tap('Bring it into ${names[month]}');
      await me.tap('Start ${names[month]}');
      await me.wait();
      await me.home();
      // The same bills, and school fees every third month. The goal is full after
      // six months of 10,000.
      book += 125000 - 61199;
      if (month == 7 || month == 10) book -= 15000;
      if (month < 9) book -= 10000;
      me.compare(book);
      await secondSalary();
      for (final (line, amount) in [
        ('milk 1800', 1800), ('kirana 6400', 6400), ('petrol 2500', 2500), //
        ('medicine papa 900', 900), ('tuition 3000', 3000),
      ]) {
        await me.goOn(Day(2027, month, 3 + book % 9));
        await buy(line, amount);
      }
      await payAll();
      me.compare(book);
    }
    me.look('December');
    // The end of the year: looks around, changes and deletes.
    await me.tapPart('You get back');
    me.look('friends');
    await me.tap('Ravi');
    me.look('Ravi');
    await me.shoot('ravi');
    await me.tap('Got back');
    await me.fill('Amount', '4000');
    await me.tap('Save');
    me.look('Ravi gave 4000');
    await me.home();
    await me.tap('Loans');
    me.look('loan at the end');
    await me.shoot('loan-end');
    await me.home();
    await me.tap('Plan');
    me.look('plan at the end');
    await me.shoot('plan-end');
    await me.tapPart('Family trip');
    me.look('goal at the end');
    await me.shoot('goal-end');
    await me.home();
    await me.tap('Spending', last: true);
    me.look('spending');
    await me.shoot('spending');
    await me.tapPart('Year in review');
    me.look('year');
    await me.shoot('year');
    await me.home();
    await me.tap('Search');
    await me.type('petrol');
    me.look('search');
    await me.shoot('search');
    await me.home();
    await me.tap('Settings');
    me.look('settings');
    await me.tap('Categories');
    await me.tap('Add category');
    await me.type('Personal care');
    await me.tap('Save');
    me.look('categories');
    await me.tapPart('Groceries');
    await me.tap('Delete category');
    me.look('delete groceries');
    await me.shoot('delete-category');
    await me.tap('Cancel');
    await me.home();
    // The wrong amount for the second salary.
    await me.tapPart('Wife salary');
    me.look('income');
    await me.shoot('income');
    await me.home();
    await me.tap('Coming up');
    await me.tap('Internet');
    me.look('paid bill');
    await me.tap('Delete');
    me.look('delete a paid bill');
    await me.shoot('delete-bill');
    await me.back();
    await me.home();
    await me.tap('Events');
    await me.tapPart('Priya wedding');
    me.look('wedding at the end');
    await me.shoot('wedding-end');
    await me.home();
    await me.tap('Settings');
    await me.tap('Month starts on');
    await me.tap('25');
    me.look('month starts');
    await me.tap('Save');
    await me.home();
    me.look('after the 25th');
    await me.shoot('after-start');
    await me.tap('Previous month');
    me.look('month before');
    // Nobody got stuck on the way with a sum that is wrong or a page that broke.
    expect(
      me.notes.where((n) => n.contains('WRONG') || n.contains('BROKEN')),
      isEmpty,
    );
    debugDisableShadows = true;
  }, timeout: const Timeout(Duration(minutes: 9)));
}
