/// Draws every screen of the app, and what it can look like, to
/// `build/previews`, with sample data, real fonts and shadows, so a design can
/// be looked at without a phone.
///
/// Run with: flutter test tool/preview_test.dart
/// Add --plain-name "month in dark" for a single part.
///
/// Add --dart-define=README=true to renew the pictures in the README as well.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart'
    show
        FilledButton,
        InkWell,
        Locale,
        Scaffold,
        TextFormField,
        TextInputAction;
import 'package:spendlight/app/quick_add_app.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/about.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/domain/widget_cards.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/day_field.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/page_start.dart';

import '../test/app/pump_app.dart';
import '../test/app/quick_add_flow_test.dart' show FakeHost, usualSettings;
import '../test/data/cloud/fake_google.dart';
import '../test/data/memory_key_vault.dart';
import '../test/data/updates/fake_github.dart';
import '../test/data/updates/fake_installer.dart';
import '../test/data/updates/fake_updates.dart';
import 'preview/household.dart';
import 'preview/stage.dart';

export 'preview/stage.dart' show loadFonts;

const _pin = '135790';
const _password = 'seven quiet lamps';

/// A newer version with notes like those of a real one.
Map<String, Object?> _release({
  String version = '9.9.0',
  void Function(Map<String, Object?> asset)? changeAsset,
}) => releaseJson(
  version,
  changeAsset: (asset) {
    asset['size'] = 24868490;
    changeAsset?.call(asset);
  },
  change: (release) => release['body'] = '''
**It is still a pre-release:** keep a backup of anything you cannot lose.

## New

- **What is left, on your home screen.** Amounts stay hidden until you say otherwise.
- **Add without opening the app.** Hold its icon, or use the quick settings.
- **Loans and EMIs.** See when each one ends, and what paying extra saves.
- **Lent and borrowed.** Who owes you, whom you owe, and bills split with friends.
- **Search** through everything you logged.
- [Insights](https://example.com) show the month day by day.

### Smaller things

All of this is worked out on your phone, and nothing is sent anywhere for it.

## Install it

1. Download the file.
''',
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);

  scene('start', (stage) async {
    stage.device.biometrics = true;
    await stage.open(
      Household().db,
      isSetUp: false,
      cloud: const CloudConfig(
        projectId: 'demo',
        apiKey: 'key',
        webClientId: 'web',
      ),
    );
    await stage.shoot('welcome-google');
    await stage.open(Household().db, isSetUp: false);
    await stage.shoot('welcome');
    await stage.tap('Start without an account');
    await stage.shoot('salary-empty');
    await stage.write('60,000');
    await stage.shoot('salary');
    await stage.closeKeyboard();
    await stage.tap('Currency');
    await stage.shoot('currency');
    await stage.tapIcon('Close');
    await stage.tap('Month starts on');
    await stage.shoot('month-start');
    await stage.tapIcon('Close');
    await stage.tap('Next');
    await stage.shoot('bills-none');
    await stage.tap('Rent');
    await stage.write('18,000');
    await stage.shoot('bills-typing');
    await stage.closeKeyboard();
    await stage.tap('Internet');
    await stage.write('1,000');
    await stage.closeKeyboard();
    await stage.shoot('bills');
    await stage.tap('Next');
    await stage.shoot('protect');
    await stage.tap('Turn on the lock');
    await stage.shoot('pin');
    await typePin(stage.tester, '1357');
    await stage.shoot('pin-typing');
  });

  scene('lock', (stage) async {
    final home = Household();
    await home.live();
    await quickLock(stage.vault).setPin(
      _pin,
      const LockSettings(useBiometrics: true, delay: Duration(minutes: 1)),
    );
    stage.device.biometrics = true;
    await stage.open(home.db);
    await stage.shoot('locked');
    await typePin(stage.tester, '135');
    await stage.shoot('typing');
    await typePin(stage.tester, '000');
    await stage.shoot('wrong');
    for (var i = 0; i < 4; i++) {
      await typePin(stage.tester, '000001');
    }
    await stage.shoot('wait');
    stage.vault = MemoryKeyVault();
    await quickLock(stage.vault).setPin(
      _pin,
      const LockSettings(useBiometrics: false, delay: Duration(minutes: 1)),
    );
    stage.device.screenLock = false;
    await stage.open(home.db);
    await stage.tap('Forgot PIN?');
    await stage.shoot('forgot');
    await stage.open(home.db);
    await typePin(stage.tester, _pin);
    await stage.go('/settings');
    await stage.tap('App lock');
    await stage.shoot('confirm');
    await typePin(stage.tester, _pin);
    await stage.shoot('settings-on');
    leaveApp(stage.tester);
    await stage.tester.pump();
    await stage.shoot('cover');
    returnToApp(stage.tester);
    await stage.tester.pumpAndSettle();
  });

  scene('lock-settings', (stage) async {
    await stage.open(Household().db);
    await stage.go('/settings/lock');
    await stage.shoot('off');
    await stage.tap('Set a PIN');
    await stage.shoot('new-pin');
  });

  scene('recovery', (stage) async {
    for (final reason in UnreadableReason.values) {
      await stage.show(DatabaseUnreadable(reason, null));
      await stage.shoot(reason.name);
    }
    await stage.show(const DatabaseUnreadable(UnreadableReason.damaged, null));
    await stage.tap('Start fresh');
    await stage.shoot('start-fresh');
  });

  scene('month', (stage) async {
    final home = Household();
    await home.liveBefore(hasMonthlyShop: true);
    await home.live();
    await stage.open(home.db);
    await stage.shoot('question', readme: 'month');
    await stage.scroll(180);
    await stage.shoot('scrolled');
    await stage.shootEnd('end');
  });

  scene('month-lent', (stage) async {
    final home = Household();
    await home.live();
    await home.lend();
    await stage.open(home.db);
    await stage.shoot('month');
    await stage.go('/breakdown');
    await stage.shoot('breakdown');
  });

  scene('people', (stage) async {
    await stage.open(Household().db);
    await stage.go('/people');
    await stage.shoot('empty');
    await stage.go('/people/move/new?kind=lent');
    await stage.shoot('first');
    await stage.back();
    await stage.go('/people/move/new');
    await stage.shoot('either');
    await stage.back();

    final home = Household();
    await home.live();
    await home.shareWithFriends();
    await stage.open(home.db);
    await stage.shoot('month');
    await stage.go('/people');
    await stage.shoot('list', readme: 'people');
    await stage.shootEnd('list-end');
    await stage.go('/people/move/new?kind=borrowed');
    await stage.shoot('borrow');
    await stage.write('Meera', field: 0);
    await stage.write('500', field: 1);
    await stage.closeKeyboard();
    await stage.shoot('borrow-typed');
    await stage.shootEnd('borrow-end');
    await stage.back();
    await stage.scroll(-4000);
    await stage.tap('Ravi');
    await stage.shoot('person');
    await stage.shootEnd('person-end');
    await stage.scroll(-4000);
    // The button, and not the line in the history.
    await stage.tester.tap(find.text('Got back').first);
    await stage.rest();
    await stage.shoot('got-back');
    await stage.shootEnd('got-back-end');
    await stage.back();
    await stage.tapPart('Got back all');
    await stage.shoot('settled');
    await stage.clearMessages();
    await stage.tapIcon('More');
    await stage.shoot('menu');
    await stage.tap('Change the name');
    await stage.shoot('name');
    await stage.back();
    await stage.back();
    await stage.scroll(-4000);
    await stage.tap('Sam');
    await stage.shoot('person-owed');
  });

  scene('split', (stage) async {
    final home = Household();
    await home.useKeys();
    await home.live();
    final dinner = await home.shareWithFriends();
    await stage.open(home.db);
    await stage.go('/entry/new');
    await stage.typeAmount('1200');
    await stage.shoot('button');
    await stage.tapIcon('Split a bill');
    await stage.shoot('empty');
    await stage.tap('Anu');
    await stage.tap('Ravi');
    await stage.write('Kabir', field: 1);
    await stage.shoot('typing');
    await stage.closeKeyboard();
    await stage.tapIcon('Add this name');
    await stage.closeKeyboard();
    await stage.shoot('equal');
    await stage.shootEnd('equal-end');
    await stage.tap('Own amounts');
    await stage.tap('Done');
    await stage.shoot('own-missing');
    await stage.tap('Equal parts');
    await stage.tap('Done');
    await stage.shoot('chosen');
    await stage.tap('Eating out');
    await stage.tap('Save');
    await stage.shoot('saved');
    await stage.clearMessages();
    await stage.go('/entry/new');
    await stage.tapIcon('Split a bill');
    await stage.tap('A friend paid');
    await stage.write('900', field: 0);
    await stage.write('Sam', field: 1);
    await stage.closeKeyboard();
    await stage.tester.ensureVisible(find.byTooltip('One person more'));
    await stage.tapIcon('One person more');
    await stage.shoot('friend-paid');
    await stage.shootEnd('friend-paid-end');
    await stage.tap('Done');
    await stage.shoot('friend-paid-chosen');
    await stage.back();
    await SettingsStore(home.db).setEntryDraft(null);
    await stage.go('/entry/$dinner');
    await stage.shoot('edit');
    await stage.tap('Money back');
    await stage.closeKeyboard();
    await stage.shoot('money-back');
    await stage.back();
    await stage.go('/activity');
    await stage.shoot('activity');
  });

  // Everything that can be on a page at the same time.
  scene('together', (stage) async {
    final home = Household();
    await home.useKeys();
    final diwali = await home.liveWithEverything();
    await stage.open(home.db);
    await stage.shoot('month');
    for (final part in ['month-bills', 'month-more']) {
      if (await stage.scroll(420)) await stage.shoot(part);
    }
    await stage.shootEnd('month-end');
    await stage.go('/breakdown');
    await stage.shoot('breakdown');
    await stage.back();
    await stage.go('/bills');
    await stage.shoot('bills');
    await stage.shootEnd('bills-end');
    await stage.back();

    final gifts = (await home.occasions.one(diwali))!.costs[2];
    await stage.go('/entry/new?occasion=$diwali&cost=${gifts.id}');
    await stage.typeAmount('1200');
    await stage.shoot('add-goal');
    await stage.tapIcon('Split a bill');
    await stage.tap('Anu');
    await stage.tap('Ravi');
    await stage.closeKeyboard();
    await stage.tap('Done');
    await stage.shoot('add-all');
    await stage.write('Dinner with');
    await stage.shoot('add-note');
    await stage.write('Dinner with friends');
    await stage.closeKeyboard();
    await stage.shoot('add-hint');
    await stage.shootEnd('add-end');
    await stage.back();
    final dinner = (await home.ledger.month(
      home.april,
      home.calendar,
    )).entries.firstWhere((entry) => entry.note == 'Dinner');
    await home.occasions.place([dinner.id], (id: diwali, costId: gifts.id));
    await SettingsStore(home.db).setEntryDraft(null);
    await stage.go('/entry/${dinner.id}');
    await stage.shoot('edit');
    await stage.shootEnd('edit-end');
    await stage.back();

    await stage.go('/year');
    await stage.shoot('year');
    await stage.shootEnd('year-end');
    await stage.tap('Save as PDF');
    await stage.start('Save as PDF', until: 'File saved');
    File('build/previews/together/2027-${stage.look.name}.pdf')
        .writeAsBytesSync(stage.files.saved['spendlight-2027.pdf']!);
    await stage.scroll(-9000);
    if (stage.look.textScale == 1) {
      await stage.tapIcon('Show as tables');
      await stage.scroll(300);
      await stage.shoot('year-table');
    }
    await stage.back();

    // The bill of the loan, once it is paid.
    final car = (await home.ledger.month(
      home.april,
      home.calendar,
    )).fixed.firstWhere((bill) => bill.name == 'Car loan');
    await stage.go('/bills/item/${car.id}');
    await stage.shoot('emi');
    await stage.shootEnd('emi-end');
    await stage.tap('Delete');
    await stage.shoot('emi-delete');
  });

  scene('month-usual', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    await stage.shoot('outlook');
    await stage.go('/range');
    await stage.shoot('range');
    await stage.back();
    await stage.go('/breakdown');
    await stage.shoot('breakdown');
    await stage.back();
    await home.addGoals();
    await stage.rest();
    await stage.shoot('goals');
    await SettingsStore(home.db).changeMonthLayout(
      (layout) => layout.showing(MonthSection.limits, isShown: true),
    );
    await stage.rest();
    await stage.shootEnd('limits');
    await stage.scroll(-4000);
    await home.goals.setAside(
      {
        home.goalIds['Rainy day']!: 300000,
        home.goalIds['Goa trip']!: 360000,
        home.goalIds["Mum's birthday"]!: 166700,
        home.goalIds['New phone']!: 173300,
      },
      period: home.april,
      day: testToday,
    );
    await stage.rest();
    await stage.shoot('all-set-aside');
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.rest();
    await stage.shoot('hidden');
    await SettingsStore(home.db).setHideAmounts(false);
    await stage.tapIcon('Previous month');
    await stage.shoot('before');
    await stage.tapIcon('Next month');
    await stage.tapIcon('Next month');
    await stage.shoot('next');
  });

  scene('month-states', (stage) async {
    // The first day after the setup was skipped.
    await stage.open(Household().db);
    await stage.shoot('empty');

    // Nothing but a salary.
    var home = Household();
    await home.ledger.setSalary(
      6000000,
      period: home.april,
      onlyThisMonth: false,
    );
    await stage.open(home.db);
    await stage.shoot('salary-only');

    // More is gone than came in, and a goal could pay for it.
    home = Household();
    await home.live();
    await home.addGoals(hasLimits: false);
    await home.spend(3500000, testToday, 'fun', note: 'New sofa');
    await stage.open(home.db);
    await stage.shoot('over');
    await stage.tap('Cover this from a goal');
    await stage.shoot('cover');

    // A new month that waits to be set up.
    home = Household();
    await home.liveBefore();
    await stage.open(home.db);
    await stage.shoot('to-set-up');

    // Set up, but what March left is not decided.
    home = Household();
    await home.liveBefore();
    await home.copyToApril();
    await stage.open(home.db);
    await stage.shoot('leftover');
    await stage.go('/carry');
    await stage.shoot('leftover-choice');

    // The same payment once as a bill and once by hand.
    home = Household();
    await home.live();
    await home.spend(100000, testToday, 'utilities', note: 'Internet');
    await stage.open(home.db);
    await stage.shoot('counted-twice');
    await reachAndTap(
      stage.tester,
      find.bySemanticsLabel(RegExp('My salary has arrived')),
    );
    await stage.shoot('undo');
  });

  scene('money-sheets', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    for (final (path, name) in [
      ('/salary', 'salary'),
      ('/salary/status', 'salary-status'),
      ('/income/new', 'income'),
      ('/balance', 'balance'),
    ]) {
      await stage.go(path);
      await stage.shoot(name);
      if (name == 'balance') {
        await stage.write('20,000');
        await stage.shoot('balance-missing');
        await stage.closeKeyboard();
        await stage.shoot('balance-answer');
      }
      await stage.back();
    }
  });

  scene('add', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    await stage.go('/entry/new');
    await stage.shoot('usual');
    await stage.write('Petr');
    await stage.shoot('note');
    await stage.write('Petrol 500');
    await stage.shoot('found', readme: 'add');
    await stage.write('Kunafa 240');
    await stage.shoot('new-word');
    await stage.write('Shoes 1 250');
    await stage.shoot('unclear');
    await stage.write('Kunafa 240');
    await stage.tap('All');
    await stage.shoot('all');
    await stage.write('Petrol 500');
    await stage.closeKeyboard();
    await stage.tap('Today');
    await stage.shoot('day');
    await stage.tap('Cancel');
    await stage.tap('Save');
    await stage.shoot('saved');
  });

  // For those who prefer them.
  scene('add-keys', (stage) async {
    final home = Household();
    await home.useKeys();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    await stage.go('/entry/new');
    await stage.shoot('usual');
    await stage.typeAmount('180');
    await stage.shoot('typed');
    await stage.tester.tap(
      find.widgetWithText(FilledButton, 'Choose a category'),
    );
    await stage.rest();
    await stage.shoot('categories');
    await stage.write('Petr');
    await stage.shoot('note');
    await stage.write('Petrol');
    await stage.closeKeyboard();
    await stage.shoot('remembered');
    await stage.tester.tap(find.bySemanticsLabel('Choose date'));
    await stage.rest();
    await stage.shoot('day');
  });

  scene('add-more', (stage) async {
    final home = Household();
    await home.useKeys();
    await home.live();
    await home.addGoals(hasLimits: false);
    final shoes = await home.spend(245000, testToday, 'shopping', note: 'Coat');
    await stage.open(home.db);
    await stage.go('/entry/new');
    await stage.tapIcon('Pay from a goal');
    await stage.shoot('from-goal');
    await stage.tap('Goa trip');
    await stage.typeAmount('7500');
    await stage.shoot('goal-chosen');
    await stage.back();
    await SettingsStore(home.db).setEntryDraft(null);
    await stage.go('/entry/new');
    await stage.typeAmount('1000');
    await stage.shoot('is-a-bill');
    await stage.typeAmount('00');
    await stage.shoot('too-much');
    await stage.back();
    await SettingsStore(home.db).setEntryDraft(null);

    await stage.go('/entry/new');
    await stage.typeAmount('9000');
    await stage.tap('Card bill');
    await stage.tap('Save');
    await stage.shoot('card-bill');
    await stage.write('7,500');
    await stage.shoot('card-bill-typed');
    await stage.back();
    await stage.back();

    await stage.go('/entry/$shoes');
    await stage.shoot('edit');
    await stage.tap('Money back');
    await stage.shoot('money-back');
    await stage.back();

    await SettingsStore(home.db)
        .changeQuickEntry((now) => now.change(hasSaveButton: true));
    await SettingsStore(home.db).setEntryDraft(null);
    await stage.go('/entry/new');
    await stage.typeAmount('250');
    await stage.tap('Fun');
    await stage.shoot('save-button');
    await stage.tap('Save');
    await stage.shoot('saved');
  });

  scene('plan', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    await home.addGoals();
    await stage.open(home.db);
    await stage.tap('Plan');
    await stage.shoot('goals', readme: 'plan');
    await stage.scroll(420);
    await stage.shoot('scrolled');
    await stage.shootEnd('limits');
  });

  scene('plan-more', (stage) async {
    await stage.open(Household().db);
    await stage.go('/plan');
    await stage.shoot('empty');

    final home = Household();
    await home.liveBefore();
    await home.spend(
      1420000,
      Day(2026, 5, 31),
      'transport',
      note: 'Car insurance',
    );
    await home.live();
    await home.addGoals();
    await stage.open(home.db);
    await stage.go('/plan');
    await stage.scroll(330);
    await stage.shoot('yearly-cost');
    await stage.tap('Save for it');
    await stage.shoot('yearly-goal');
    await stage.back();
    for (final (path, name) in [
      ('/goals/new', 'goal-new'),
      ('/goals/amount', 'amount'),
      ('/goals/set-aside', 'set-aside'),
      ('/goals/take', 'take-out'),
      ('/budget', 'limits'),
      ('/budget/new-category', 'limit-new'),
      ('/budget/category/builtin-groceries', 'limit'),
    ]) {
      await stage.go(path);
      await stage.shoot(name);
      if (name == 'goal-new') {
        await stage.closeKeyboard();
        await stage.shoot('goal-new-whole');
        await stage.shootEnd('goal-new-end');
      }
      await stage.closeKeyboard();
      await stage.back();
    }
    await stage.go('/plan');
    await stage.tapPart('Set aside ₹10,000');
    await stage.tap('Set aside ₹10,000');
    await stage.shoot('done');
  });

  scene('occasion', (stage) async {
    final home = Household();
    await home.useKeys();
    await home.live();
    await home.addGoals();
    final diwali = await home.planDiwali();
    await stage.open(home.db);
    await stage.go('/occasions/item/$diwali');
    await stage.shoot('page', readme: 'event');
    await stage.scroll(420);
    await stage.shoot('scrolled');
    await stage.shootEnd('end');
    await stage.back();
    await stage.go('/entry/new');
    await stage.typeAmount('450');
    await stage.shoot('expense');
    await stage.tap('For Diwali?');
    await stage.shoot('expense-for');
    await stage.tap('Clothes');
    await stage.shoot('expense-chosen');
    await stage.back();

    // One that is over, but was never finished.
    final holi = await home.occasions.add(
      name: 'Holi',
      kind: OccasionKind.festival,
      start: Day(2027, 3, 22),
      budget: 500000,
    );
    await stage.go('/occasions/item/$holi');
    await stage.shoot('over');
  });

  scene('festivals', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    final (:diwali, :dasara, :rama) = await home.liveWithFestivals();
    await stage.open(home.db);
    await stage.shoot('month-top');
    await stage.scroll(300);
    await stage.shoot('month');
    await stage.go('/occasions');
    await stage.shoot('dates');
    await stage.shootEnd('dates-end');
    await stage.tap('Which festivals');
    await stage.shoot('whose');
    await stage.back();
    await stage.scroll(-9000);
    await stage.tap('2028');
    await stage.shoot('dates-2028');
    await stage.scroll(-9000);
    await stage.tap('2027');
    await stage.scrollTo('Diwali');
    await stage.tap('Diwali');
    await stage.shoot('again');
    await stage.shootEnd('again-end');
    await stage.tap('Gifts');
    await stage.shoot('again-amount');
    await stage.back();
    await stage.tap('Plan with \u20B914,200');
    await stage.shoot('planned');
    await stage.shootEnd('planned-end');
    await stage.back();
    await stage.go('/occasions');
    await stage.scroll(-9000);
    await stage.scrollTo('Godavari Pushkaralu');
    await stage.tap('Godavari Pushkaralu');
    await stage.shoot('new');
    await stage.shootEnd('new-end');
    await stage.write('12,000', field: 1);
    await stage.closeKeyboard();
    await stage.tap('Save');
    await stage.shoot('early');
    await stage.shootEnd('early-end');
    await stage.tapPart('Set aside');
    await stage.clearMessages();
    await stage.scroll(-9000);
    await stage.shoot('early-done');
    await stage.go('/occasions/item/$dasara');
    await stage.shoot('other-day');
    await stage.go('/occasions/item/$dasara/keep');
    await stage.closeKeyboard();
    await stage.shoot('keep');
    await stage.back();
    await stage.go('/occasions/new?like=$diwali');
    await stage.shoot('next');
    await stage.back();
    await stage.go('/plan');
    await stage.shootEnd('plan');
  });

  scene('occasion-more', (stage) async {
    await stage.open(Household().db);
    await stage.go('/plan');
    await stage.shootEnd('plan-none');
    await stage.tap('Plan a festival or a wedding');
    await stage.shoot('new');
    await stage.tap('Wedding');
    await stage.shoot('new-chosen');
    await stage.shootEnd('new-end');
    await stage.tap('Save');
    await stage.shoot('new-no-day');
    await reachAndTap(stage.tester, find.byType(DayField));
    await stage.tap('20');
    await stage.tap('OK');
    await stage.tap('Save');
    await stage.shoot('new-page');

    final home = Household();
    await home.liveBefore();
    await home.live();
    await home.addGoals();
    final diwali = await home.planDiwali();
    await stage.open(home.db);
    await stage.go('/plan');
    await stage.scroll(600);
    await stage.shoot('plan');
    await stage.go('/occasions/item/$diwali');
    final path = '/occasions/item/$diwali';
    final costs = (await home.occasions.one(diwali))!.costs;
    for (final (end, name) in [
      ('edit', 'edit'),
      ('cost/new', 'cost-new'),
      ('cost/${costs.first.id}', 'cost'),
      ('goal', 'goal'),
      ('pick', 'pick'),
      ('finish', 'finish'),
    ]) {
      await stage.go('$path/$end');
      if (name == 'pick') await stage.tapPart('Petrol');
      await stage.shoot(name);
      await stage.closeKeyboard();
      await stage.back();
    }
    await home.occasions.setDone(diwali, isDone: true);
    await stage.rest();
    await stage.shoot('done');
    await stage.shootEnd('done-end');
    await stage.tap('Plan the next one');
    await stage.shoot('next');
  });

  scene('goal', (stage) async {
    final home = Household();
    await home.live();
    await home.addGoals();
    final goals = home.goals;
    final others = [
      await goals.add(
        name: 'Washing machine',
        type: GoalType.need,
        target: 3200000,
        opening: 900000,
        date: Day(2027, 11, 1),
      ),
      await goals.add(
        name: 'Car insurance',
        type: GoalType.yearly,
        target: 1420000,
        opening: 700000,
        date: Day(2027, 9, 30),
        repeatMonths: 12,
      ),
      await goals.add(
        name: 'Headphones',
        type: GoalType.want,
        target: 800000,
        opening: 800000,
      ),
      await goals.add(name: 'Piano', type: GoalType.want, target: 6000000),
    ];
    await stage.open(home.db);
    await stage.go('/goals/item/${home.goalIds['Goa trip']}');
    await stage.shoot('trip');
    await stage.tapIcon('More');
    await stage.shoot('menu');
    await stage.tap('Edit goal');
    await stage.closeKeyboard();
    await stage.shoot('edit');
    await stage.back();
    await stage.shootEnd('trip-end');
    await stage.go('/goals/item/${home.goalIds['Goa trip']}/add');
    await stage.shoot('add');
    await stage.back();
    await stage.go('/goals/item/${home.goalIds['Goa trip']}/take');
    await stage.shoot('take');
    await stage.back();
    await stage.go('/goals/item/${home.goalIds['Goa trip']}/end');
    await stage.shoot('finish');
    await stage.back();
    await stage.back();
    for (final (name, id) in [
      ('emergency', home.goalIds['Rainy day']!),
      ('gift', home.goalIds["Mum's birthday"]!),
      ('want', home.goalIds['New phone']!),
      ('need', others[0]),
      ('yearly', others[1]),
      ('saved-in-full', others[2]),
      ('without-plan', others[3]),
    ]) {
      await stage.go('/goals/item/$id');
      await stage.shoot(name);
      await stage.back();
    }
    await goals.setState(others[3], GoalState.paused);
    await stage.go('/goals/item/${others[3]}');
    await stage.shoot('paused');
    await stage.back();
    await stage.go('/plan');
    await stage.shoot('many');
    await stage.shootEnd('many-end');
  });

  scene('insights', (stage) async {
    await stage.open(Household().db);
    await stage.go('/insights');
    await stage.shoot('empty');

    final home = Household();
    await home.liveBefore();
    await home.addGoals();
    for (final (ago, amount) in [
      (5, 900000),
      (4, 1100000),
      (3, 800000),
      (2, 650000),
      (1, 500000),
    ]) {
      final month = home.calendar.step(home.april, -ago);
      await home.goals.setAside(
        {home.goalIds['Rainy day']!: amount},
        period: month,
        day: month.start,
      );
    }
    await home.live();
    await stage.open(home.db);
    await stage.go('/insights');
    await stage.shoot('charts', readme: 'insights');
    await stage.shootEnd('end');
    await stage.scroll(-9000);
    // On a small phone it is a switch at the end. Large text has only tables.
    final hasIcon = stage.hasIcon('Show as tables');
    if (stage.look.textScale == 1) {
      hasIcon
          ? await stage.tapIcon('Show as tables')
          : await stage.tapPart('Show tables');
      await stage.scroll(-9000);
      await stage.shoot('tables');
      await stage.shootEnd('tables-end');
      await stage.scroll(-9000);
      hasIcon
          ? await stage.tapIcon('Show as charts')
          : await stage.tapPart('Show tables');
      await stage.scroll(-9000);
    }
    await stage.tapIcon('Previous month');
    await stage.shoot('march');
    await stage.go('/insights/category/builtin-transport');
    await stage.shoot('category');
    await stage.back();
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.rest();
    await stage.shoot('hidden');
  });

  scene('year', (stage) async {
    await stage.open(Household().db);
    await stage.go('/year');
    await stage.shoot('empty');

    final home = Household();
    await home.liveBefore(months: 15);
    await home.addGoals(hasLimits: false);
    await home.goals.setAside(
      {home.goalIds["Mum's birthday"]!: 500000},
      period: home.calendar.before(home.april),
      day: Day(2027, 3, 2),
    );
    await home.spend(
      3890000,
      Day(2026, 10, 18),
      'shopping',
      note: 'Fridge for Diwali',
    );
    await home.spend(1650000, Day(2027, 2, 6), 'health', note: 'Dentist');
    await home.live();
    await stage.open(home.db);
    await stage.go('/insights');
    await stage.scrollToEnd();
    await stage.shoot('link');
    await stage.go('/year');
    await stage.shoot('start', readme: 'year');
    for (final part in ['middle', 'lists', 'more']) {
      if (await stage.scroll(560)) await stage.shoot(part);
    }
    await stage.shootEnd('end');
    // Written at once, because time stands still in a test.
    void keepPdf(int year) =>
        File('build/previews/year/$year-${stage.look.name}.pdf')
            .writeAsBytesSync(stage.files.saved['spendlight-$year.pdf']!);
    await stage.tap('Save as PDF');
    await stage.start('Save as PDF', until: 'File saved');
    keepPdf(2027);
    await stage.scroll(-9000);
    await stage.tapIcon('Previous year');
    await stage.shoot('last-year');
    if (stage.look.textScale == 1) {
      await stage.tapIcon('Show as tables');
      await stage.scroll(420);
      await stage.shoot('tables');
      await stage.scroll(-9000);
      await stage.tapIcon('Show as charts');
    }
    await stage.scrollToEnd();
    await stage.tap('Save as PDF');
    await stage.shoot('warning');
    await stage.start('Save as PDF', until: 'File saved');
    keepPdf(2026);
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.scroll(-9000);
    await stage.shoot('hidden');
  });

  scene('activity', (stage) async {
    await stage.open(Household().db);
    await stage.go('/activity');
    await stage.shoot('empty');

    final home = Household();
    await home.liveBefore();
    await home.live();
    await home.addGoals();
    await stage.open(home.db);
    await stage.go('/activity');
    await stage.shoot('all');
    await stage.scroll(700);
    await stage.shoot('scrolled');
    await stage.back();
    await stage.go('/activity?search=1');
    await stage.shoot('search');
    await stage.write('petrol');
    await stage.shoot('found');
    await stage.write('zebra');
    await stage.closeKeyboard();
    await stage.shoot('nothing-found');
  });

  scene('bills', (stage) async {
    await stage.open(Household().db);
    await stage.go('/bills');
    await stage.shoot('empty');

    final home = Household();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    await stage.go('/bills');
    await stage.shoot('open');
    await stage.go('/bills/new');
    await stage.shoot('new');
    await stage.closeKeyboard();
    await stage.shoot('new-whole');
    await stage.back();
    final bills = (await home.ledger.month(home.april, home.calendar)).fixed;
    await stage.go('/bills/item/${bills[2].id}');
    await stage.shoot('edit');
    await stage.shootEnd('edit-end');
    await stage.back();
    await home.ledger.markSkipped(bills[4].id);
    for (final bill in bills.take(4)) {
      await home.ledger.markPaid(bill.id);
    }
    await stage.rest();
    await stage.shoot('all-paid');
  });

  scene('loans', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    await stage.go('/bills');
    await stage.shootEnd('bills-offer');
    final car = (await home.ledger.month(
      home.april,
      home.calendar,
    )).fixed.firstWhere((bill) => bill.name == 'Car loan');
    await stage.go('/loans/new?bill=${car.seriesId}');
    for (final (label, text) in [
      ('Interest rate a year', '9.25'),
      ('Still owed', '3,25,000'),
    ]) {
      final field = find.widgetWithText(TextFormField, label);
      await stage.tester.ensureVisible(field);
      await stage.tester.enterText(field, text);
      await stage.rest();
    }
    await stage.shoot('new');
    await stage.closeKeyboard();
    await stage.shoot('new-whole');
    await stage.shootEnd('new-end');
    await stage.back();

    // Two that could pay it, so nothing is chosen.
    final home2 = Household();
    await home2.live();
    await home2.ledger.addFixed(
      period: home2.april,
      calendar: home2.calendar,
      name: 'Home loan',
      planned: 1500000,
      categoryId: LoanStore.loanCategory,
      dueDay: 20,
    );
    await stage.open(home2.db);
    await stage.go('/loans/new');
    await stage.tap('Save');
    await stage.closeKeyboard();
    await stage.shoot('new-which');
    await reachAndTap(stage.tester, find.text('Bill for the EMI'));
    await stage.tap('Make a new bill');
    await stage.write('Home loan', field: 0);
    await stage.closeKeyboard();
    await stage.shoot('new-twin');
    await stage.back();
    await stage.open(home.db);

    final id = await home.addLoans();
    await stage.rest();
    await stage.shootEnd('bills');
    await stage.go('/bills/item/${car.id}');
    await stage.shootEnd('bill');
    await stage.back();
    await stage.go('/loans/item/$id');
    await stage.shoot('loan', readme: 'loan');
    await stage.scroll(430);
    await stage.shoot('loan-scrolled');
    await stage.scroll(430);
    await stage.shoot('loan-tried');
    await stage.shootEnd('loan-end');
    await stage.go('/loans/item/$id/extra');
    await stage.write('20,000');
    await stage.closeKeyboard();
    await stage.shoot('extra');
    await stage.back();
    await stage.go('/loans/item/$id/edit?balance');
    await stage.closeKeyboard();
    await stage.shoot('correct');
    await stage.back();
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.scroll(-9000);
    await stage.rest();
    await stage.shoot('hidden');
    await SettingsStore(home.db).setHideAmounts(false);
    await stage.back();

    final loans = LoanStore(home.db);
    for (final (name, figure, emi) in [
      ('never', 32500000, 200000),
      ('nothing-left', 0, 700000),
    ]) {
      final other = await loans.add(
        name: 'Home loan',
        figure: figure,
        asOf: testToday,
        rate: 925,
        payment: emi,
      );
      await stage.go('/loans/item/$other');
      await stage.shoot(name);
      if (figure == 0) {
        await loans.close(other, period: home.april);
        await stage.rest();
        await stage.shoot('paid-off');
      }
      await stage.back();
    }
  });

  scene('bills-seldom', (stage) async {
    final home = Household();
    await home.live();
    await home.addSeldomBills();
    await stage.open(home.db);
    await stage.shoot('month');
    await stage.go('/bills');
    await stage.shoot('list');
    await stage.tap('Maid');
    await stage.shoot('unfolded');
    await stage.shootEnd('later');
    await stage.tap('Water tax');
    await stage.shoot('not-due');
    await stage.shootEnd('not-due-end');
    await stage.back();
    await stage.go('/bills/new');
    await stage.write('Cook', field: 0);
    await stage.write('700', field: 1);
    await stage.closeKeyboard();
    await stage.tap('Every month');
    await stage.shoot('how-often');
    await stage.tap('Every 2 weeks');
    await stage.shoot('new');
    await stage.shootEnd('new-end');
    await stage.back();
    final maid = (await home.ledger.month(
      home.april,
      home.calendar,
    )).fixed.lastWhere((bill) => bill.name == 'Maid');
    await stage.go('/bills/item/${maid.id}');
    await stage.shoot('edit');
    await stage.shootEnd('edit-end');
    await stage.back();
    await stage.open(home.db);
    await stage.tapIcon('Next month');
    await stage.tap('Set up May');
    await stage.shoot('copy');
    await stage.shootEnd('copy-end');
  });

  scene('new-month', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    // Paid twice at another price than planned.
    final internet = (await home.ledger.month(
      home.april,
      home.calendar,
    )).fixed.firstWhere((bill) => bill.name == 'Internet');
    await home.ledger.markPaid(internet.id, actual: 109900);
    await stage.open(home.db);
    await stage.tapIcon('Next month');
    await stage.tap('Set up May');
    await stage.shoot('bills');
    await stage.tap('Car loan');
    await stage.tap('Use ₹1,099');
    await stage.shoot('changed');
    await stage.tapPart('₹2,500');
    await stage.shoot('amount');
    await stage.back();
    await stage.shootEnd('end');
    await stage.tap('Add a bill');
    await stage.write('Netflix', field: 0);
    await stage.write('649', field: 1);
    await stage.tap('Save');
    await stage.shootEnd('typed');

    final before = Household();
    await before.liveBefore(hasMonthlyShop: true);
    await stage.open(before.db);
    await stage.tap('Set up April');
    await stage.shoot('leftover');
    await stage.shootEnd('leftover-end');
  });

  scene('live', (stage) async {
    final home = Household();
    await home.live();
    final trip = await home.occasions.add(
      name: 'Goa trip',
      kind: OccasionKind.trip,
      start: Day(2027, 4, 11),
      end: Day(2027, 4, 14),
      budget: 300000,
    );
    await home.occasions.place(
      [await home.spend(125000, Day(2027, 4, 12), 'eatingOut', note: 'Lunch')],
      (id: trip, costId: null),
    );
    await stage.open(home.db);
    await stage.go('/occasions/item/$trip');
    await stage.shoot('page');
    await stage.go('/live/occasion/$trip');
    await stage.shoot('trip');
    await stage.shootEnd('trip-end');
    stage.live.isAllowed = false;
    await stage.tester.tap(
      find.widgetWithText(FilledButton, 'Keep it in view'),
    );
    await stage.rest();
    await stage.shoot('trip-blocked');
    stage.live.isAllowed = true;
    await stage.tester.tap(
      find.widgetWithText(FilledButton, 'Keep it in view'),
    );
    await stage.rest();
    await stage.shoot('page-in-view');
    await stage.go('/live/occasion/$trip');
    await stage.shoot('trip-in-view');
    await stage.back();
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.go('/live/occasion/$trip');
    await stage.shoot('trip-hidden');
    await stage.back();
    await SettingsStore(home.db).setHideAmounts(false);
    await stage.go('/budget');
    await stage.shoot('limits');
    await stage.tap('Shopping');
    await stage.write('2,000');
    await stage.shoot('shopping-typing');
    await stage.closeKeyboard();
    await stage.shoot('shopping');
    await stage.shootEnd('shopping-end');
  });

  scene('settings', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/settings');
    await stage.shoot('top', readme: 'settings');
    await stage.scroll(480);
    await stage.shoot('middle');
    await stage.shootEnd('end');
  });

  scene('settings-pages', (stage) async {
    final home = Household();
    await home.liveBefore();
    await home.live();
    await stage.open(home.db);
    for (final (path, name) in [
      ('/settings/month-start', 'month-start'),
      ('/settings/suggestions', 'suggestions'),
      ('/settings/look', 'look'),
      ('/settings/look/accent', 'accent'),
      ('/settings/look/background', 'background'),
      ('/settings/language', 'language'),
      ('/settings/month', 'month-screen'),
      ('/settings/adding', 'adding'),
      ('/settings/tabs', 'tabs'),
      ('/settings/about', 'about'),
      ('/settings/reminders', 'reminders-off'),
    ]) {
      await stage.go(path);
      await stage.shoot(name);
      await stage.shootEnd('$name-end');
      if (name == 'reminders-off') {
        await stage.scroll(-9000);
        await stage.tap('Remind me of bills');
        await stage.shoot('reminders-on');
        await stage.shootEnd('reminders-on-end');
      }
      await stage.back();
    }
  });

  scene('home-widget', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/settings/widget');
    await stage.shoot('hidden');
    await stage.shootEnd('hidden-end');
    await stage.scroll(-9000);
    await stage.tap('Show amounts');
    stage.homeWidget.change(isUsed: true);
    await stage.scroll(-9000);
    await stage.shoot('amounts');
    await stage.shootEnd('amounts-end');
    await stage.scroll(-9000);
    await SettingsStore(home.db).setHideAmounts(true);
    stage.homeWidget
      ..canAdd = false
      ..change(isUsed: false);
    await stage.rest();
    await stage.shoot('app-hides');
  });

  scene('widgets', (stage) async {
    final home = Household();
    await home.liveWithEverything();
    stage.homeWidget
      ..isUsed = true
      ..kinds = {WidgetKind.occasion, WidgetKind.bill}
      ..occasions = {7: ''};
    await stage.open(home.db);
    await stage.go('/settings/widget');
    await stage.shoot('list');
    await stage.scroll(560);
    await stage.shoot('list-end');
    for (final kind in [WidgetKind.bill, WidgetKind.goals, WidgetKind.week]) {
      await stage.go('/settings/widget/look/${kind.name}');
      await stage.shoot('look-${kind.name}');
      await stage.back();
    }
    await stage.go('/settings/widget/occasion?for=7');
    await stage.shoot('occasion');
  });

  scene('home-usual', (stage) async {
    final home = Household();
    await home.live();
    for (var i = 1; i <= 6; i++) {
      for (final (amount, category, note) in [
        (2000, 'eatingOut', 'Chai'),
        (6000, 'transport', 'Auto'),
        (5400, 'groceries', 'Milk'),
      ]) {
        await home.spend(
          amount,
          Day(2027, 4, 12).addDays(-i),
          category,
          note: note,
        );
      }
    }
    final settings = SettingsStore(home.db);
    await settings.setHomeAmounts(true);
    await settings.setHomeUsual(true);
    await quickLock(stage.vault).setPin(
      _pin,
      const LockSettings(useBiometrics: false, delay: Duration(minutes: 1)),
    );
    stage.homeWidget.isUsed = true;
    await stage.open(home.db);
    await typePin(stage.tester, _pin);
    await stage.go('/settings/widget');
    await stage.shoot('page');
    await stage.shootEnd('page-end');
  });

  scene('quick-sheet', (stage) async {
    final host = FakeHost(usualSettings);
    await stage.showSheet(QuickAddApp(host: host));
    await stage.shoot('empty');
    for (final (line, name) in [
      ('petrol 500', 'petrol'),
      ('kunafa 240', 'new-word'),
      ('chai 20 30', 'unclear'),
    ]) {
      await stage.write(line);
      await stage.shoot(name);
    }
    host.isAllowed = false;
    await stage.write('petrol 500');
    await stage.tester.testTextInput.receiveAction(TextInputAction.done);
    await stage.rest();
    await stage.shoot('failed');
  });

  scene('event-counter', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/settings/event-counter');
    await stage.shoot('off');
    await stage.shootEnd('off-end');
    await stage.scroll(-9000);
    await stage.tap('Share dates');
    await stage.scroll(-9000);
    await stage.tap('With amounts');
    await stage.scroll(-9000);
    await SettingsStore(home.db).setHideAmounts(true);
    await stage.rest();
    await stage.shoot('on-hidden');
    await SettingsStore(home.db).setHideAmounts(false);
    await stage.rest();
    await stage.shoot('on', readme: 'link-sharing');
    await stage.back();
    for (final (name, wish) in [
      (
        'occasion',
        {
          'what': 'occasion',
          'name': 'Diwali 2027',
          'day': '2027-10-29',
          'kind': 'festival',
          'eventId': 'd',
        },
      ),
      (
        'trip',
        {
          'what': 'occasion',
          'name': 'Goa trip',
          'day': '2027-05-12',
          'kind': 'trip',
          'eventId': 'g',
        },
      ),
      ('goal', {'what': 'goal', 'name': 'Gift for Anu', 'day': '2027-08-20'}),
      ('expense', {'what': 'expense', 'name': 'Birthday of Anu'}),
    ]) {
      stage.eventCounter.ask(wish);
      await stage.rest();
      await stage.shoot(
        'ask-$name',
        readme: name == 'trip' ? 'link-form' : null,
      );
      await stage.back();
    }
  });

  scene('updates', (stage) async {
    final home = Household();
    await home.live();
    final settings = SettingsStore(home.db);
    await settings.declineCheck(testToday);
    final phone = FakeInstaller(stage.folder.path);
    final feed = FakeUpdateFeed();
    var download = FakeUpdateDownload();
    Future<void> open() => stage.open(
      home.db,
      installer: phone,
      updateFeed: feed,
      updateDownload: download,
    );
    Future<void> start(String text) async {
      await stage.tester.tap(find.text(text).hitTestable().last);
      await stage.tester.pump();
    }

    await open();
    await stage.shoot('question');
    await stage.scroll(360);
    await stage.shoot('question-scrolled');
    await stage.scroll(-360);
    await stage.go('/settings/updates');
    await stage.shoot('never-looked');
    await stage.shootEnd('never-looked-end');
    await stage.tap('Check now');
    await stage.shoot('up-to-date');
    feed.releases = [_release(changeAsset: (asset) => asset.remove('digest'))];
    await stage.tap('Check now');
    await stage.shoot('not-for-this-phone');
    feed.problem = UpdateProblem.offline;
    await stage.tap('Check now');
    await stage.shoot('no-connection');
    feed
      ..problem = null
      ..releases = [_release()]
      ..gate = Completer();
    await start('Try again');
    await stage.shoot('looking', isStill: false);
    feed.gate!.complete();
    feed.gate = null;
    await stage.rest();
    await stage.shoot('found');
    await stage.shootEnd('found-end');
    await stage.scroll(-4000);

    /// From the offer to the install, on the page or on the large card.
    Future<void> shootSteps(String where) async {
      phone
        ..canInstall = false
        ..installCode = 'cancelled';
      await stage.tap('Update now');
      await stage.shoot('$where-permission');
      await stage.tap('Not now');
      phone.canInstall = true;
      download.gate = Completer();
      await stage.tap('Update now');
      await stage.shoot('$where-downloading');
      download.gate!.complete();
      download.gate = null;
      final question = Completer<void>();
      phone
        ..checking = Completer()
        ..whileInstalling = () => question.future;
      await stage.tester.pump();
      await stage.shoot('$where-checking', isStill: false);
      phone.checking!.complete();
      phone.checking = null;
      await stage.tester.pump();
      await stage.shoot('$where-installing', isStill: false);
      question.complete();
      phone.whileInstalling = null;
      await stage.rest();
      await stage.shoot('$where-downloaded');

      for (final (index, (code, name)) in [
        ('blocked', 'blocked'),
        ('storage', 'no-room'),
        ('conflict', 'conflict'),
        ('busy', 'busy'),
        ('failed', 'unexpected'),
        ('incompatible', 'incompatible'),
        ('wrongFile', 'wrong-file'),
      ].indexed) {
        phone.installCode = code;
        await stage.tap(index == 0 ? 'Install' : 'Try again');
        await stage.shoot('$where-$name');
      }
    }

    await shootSteps('page');
    await stage.tap('Check now');
    await stage.tap('Skip this version');
    await stage.shoot('skipped');
    await stage.back();
    await stage.go('/settings');
    await stage.shootEnd('settings');

    // The next day, with a yes and another version.
    await settings.setUpdates(true);
    await settings.changeUpdateMemory((_) => const UpdateMemory());
    await open();
    await stage.tester.pump(const Duration(seconds: 9));
    await stage.rest();
    await stage.shoot('new-version');
    await stage.scroll(360);
    await stage.shoot('new-version-scrolled');
    await stage.scroll(-360);

    // It comes by itself when the app is opened the next time.
    download = FakeUpdateDownload();
    await open();
    await stage.shoot('card');
    await stage.scroll(90);
    await stage.shoot('card-scrolled');
    await stage.shootEnd('card-end');
    await stage.scroll(-4000);
    await shootSteps('card');

    // After the update.
    await settings.changeUpdateMemory(
      (_) => UpdateMemory(found: _release(version: appVersion)),
    );
    await open();
    await stage.shoot('just-updated');
    await stage.shootEnd('just-updated-end');
    await settings.changeUpdateMemory((_) => UpdateMemory(found: _release()));

    // The Google backup is on, but its last one is old.
    stage.vault.secrets[CloudBackup.keyName] = Uint8List(40);
    stage.vault.secrets[CloudBackup.stateName] = utf8.encode(
      jsonEncode({
        'uid': 'anu',
        'email': 'anu@example.com',
        'refresh': 'r',
        'every': 'week',
        'lastId': 'a',
        'lastAt': '2027-04-01T04:00:00.000Z',
      }),
    );
    await stage.open(
      home.db,
      installer: phone,
      updateFeed: feed,
      updateDownload: download,
      cloud: const CloudConfig(
        projectId: 'demo',
        apiKey: 'key',
        webClientId: 'web',
      ),
    );
    await stage.shoot('card-backup-first');
    await stage.shootEnd('card-backup-first-end');
    await stage.back();
    await stage.go('/settings/updates');
    await stage.shoot('page-backup-first');
  });

  scene('categories', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/categories');
    await stage.shoot('all');
    await stage.shootEnd('end');
    await stage.go('/categories/new');
    await stage.shoot('new');
    await stage.closeKeyboard();
    await stage.shoot('new-whole');
    await stage.back();
    await stage.go('/categories/item/builtin-shopping');
    await stage.closeKeyboard();
    await stage.shoot('edit');
    await stage.tap('Delete category');
    await stage.shoot('delete');
  });

  scene('files', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/files');
    await stage.shoot('all');
    await stage.tap('Export as CSV');
    await stage.shoot('export');
    await stage.tap('Cancel');
    await stage.tap('Save a backup file');
    await stage.shoot('backup');
    await stage.write('01011990');
    await stage.write('other', field: 1);
    await stage.closeKeyboard();
    await stage.tap('Save a backup file');
    await stage.shoot('backup-wrong');
    for (final field in [0, 1]) {
      await stage.write(_password, field: field);
    }
    await stage.closeKeyboard();
    await stage.start('Save a backup file', until: 'Backup saved');
    await stage.shoot('backup-saved');

    await stage.clearMessages();
    await stage.go('/files/restore');
    await stage.shoot('restore');
    final backup = stage.files.saved.values.single;
    stage.files.next = (name: 'photo.jpg', bytes: Uint8List(900));
    await stage.tap('Choose a file');
    await stage.shoot('restore-refused');
    stage.files.next = (name: 'spendlight-2027-04-12.slbackup', bytes: backup);
    await stage.tap('Choose a file');
    await stage.shoot('restore-password');
    await stage.write('wrong password');
    await stage.start('Open', until: 'does not open this file');
    await stage.shoot('restore-wrong');
    await stage.write(_password);
    await stage.closeKeyboard();
    await stage.start('Open', until: 'In this backup');
    await stage.shoot('restore-found');
    await stage.back();
    await home.shareWithFriends();
    await stage.tester.pump(const Duration(seconds: 1));
    await stage.go('/files/restore');
    stage.files.next = (name: 'spendlight-2027-04-12.slbackup', bytes: backup);
    await stage.tap('Choose a file');
    await stage.write(_password);
    await stage.closeKeyboard();
    await stage.start('Open', until: 'In this backup');
    await stage.shoot('restore-less');
    await stage.start('Restore', until: 'Undo the restore');
    await stage.shoot('restored');
  });

  scene('import', (stage) async {
    await stage.open(Household().db);
    await stage.go('/files/import');
    await stage.shoot('pick');
    stage.files.next = (
      name: 'bank-april.csv',
      bytes: utf8.encode(
        'Date;Details;Amount\n'
        '13.04.2027;Supermarket;-1.250,50\n'
        '14.04.2027;Salary;30.000,00\n'
        '14.04.2027;Metro card;-500,00\n'
        'soon;?;-5,00\n',
      ),
    );
    await stage.tap('Choose a file');
    await stage.shoot('columns');
    await stage.shootEnd('check');
    await stage.tapPart('Import 3');
    await stage.shoot('done');
  });

  scene('cloud', (stage) async {
    // Tests are otherwise not allowed to connect to anything.
    HttpOverrides.global = null;
    final google = (await stage.tester.runAsync(FakeGoogle.start))!;
    google.now = DateTime.utc(2027, 4, 12, 4);
    try {
      final home = Household();
      await home.live();
      await stage.open(home.db);
      await stage.go('/files/cloud');
      await stage.shoot('not-in-this-build');

      Future<void> settle(String until) => settleForReal(
        stage.tester,
        () =>
            find.textContaining(until).evaluate().isNotEmpty &&
            find.byType(WorkingSign).evaluate().isEmpty,
      );
      Future<void> press(String text, String until) async {
        final button = find.text(text).last;
        await stage.tester.ensureVisible(button);
        await stage.tester.pump();
        await stage.tester.tap(button);
        await stage.tester.pump();
        await settle(until);
      }

      await stage.open(home.db, cloud: google.config);
      await stage.go('/files');
      await stage.shoot('files');
      await stage.tapPart('Turn on backup');
      await stage.shoot('sign-in');
      await press('Continue with Google', 'How should it open?');
      await stage.shoot('how');
      await stage.shootEnd('how-end');
      await stage.tap('Password');
      await press('Continue', 'Choose a backup password');
      await stage.shoot('password');
      for (final field in [0, 1]) {
        await stage.write(_password, field: field);
      }
      await stage.closeKeyboard();
      await stage.shoot('password-typed');
      await press('Turn on backup', 'Last backup');
      await stage.shoot('on');
      await stage.shootEnd('on-end');

      // Another phone has saved something of its own, and the sign-in is old.
      final state = CloudState.fromStored(
        jsonDecode(utf8.decode(stage.vault.secrets[CloudBackup.stateName]!)),
      );
      stage.vault.secrets[CloudBackup.stateName] = utf8.encode(
        jsonEncode({...state.toStored(), 'pause': 'shrunk'}),
      );
      google.acceptsRefresh = false;
      await stage.open(home.db, cloud: google.config);
      await stage.shoot('month-asks');
      await stage.tester.tap(find.textContaining('backup needs').first);
      await stage.tester.pump();
      await settle('sign in again');
      await stage.shoot('needs-you');
      await stage.shootEnd('needs-you-end');
      google.acceptsRefresh = true;

      // A new phone finds it.
      stage.vault = MemoryKeyVault();
      await stage.open(Household().db, isSetUp: false, cloud: google.config);
      await stage.shoot('new-phone');
      await press('Continue with Google', 'Enter your backup password');
      await stage.shoot('new-phone-password');
      await stage.write(_password);
      await stage.closeKeyboard();
      await press('Continue', '1 month');
      await stage.shoot('new-phone-found');
    } finally {
      await stage.tester.runAsync(google.stop);
    }
  });

  scene('cloud-pin', (stage) async {
    HttpOverrides.global = null;
    final google = (await stage.tester.runAsync(FakeGoogle.start))!;
    google.now = DateTime.utc(2027, 4, 12, 4);
    try {
      bool shows(String text) =>
          find.textContaining(text).evaluate().isNotEmpty &&
          find.byType(WorkingSign).evaluate().isEmpty;
      Future<void> settle(String until) =>
          settleForReal(stage.tester, () => shows(until));
      Future<void> press(String text, String until) async {
        final button = find.text(text).last;
        await stage.tester.ensureVisible(button);
        await stage.tester.pump();
        await stage.tester.tap(button);
        await stage.tester.pump();
        await settle(until);
      }

      Future<void> type(String digits, String until) async {
        for (final digit in digits.split('')) {
          final key = find.widgetWithText(InkWell, digit);
          await stage.tester.ensureVisible(key);
          await stage.tester.tap(key);
          await stage.tester.pump();
        }
        await settle(until);
      }

      Future<void> openCloud(String until) async {
        unawaited(
          GoRouter.of(stage.tester.element(find.byType(Scaffold).first))
              .push('/files/cloud'),
        );
        for (var i = 0; i < 4; i++) {
          await stage.tester.pump(const Duration(milliseconds: 50));
        }
        await settle(until);
      }

      final home = Household();
      await home.live();
      await stage.open(home.db, cloud: google.config);
      await openCloud('Continue with Google');
      await press('Continue with Google', 'How should it open?');
      await stage.tap('Continue');
      await stage.shoot('choose');
      await typePin(stage.tester, '4071');
      await type('4071', 'Last backup');
      await stage.shoot('on');
      await stage.shootEnd('on-end');
      final first = stage.vault;

      // A new phone.
      stage.vault = MemoryKeyVault();
      final next = Household();
      await stage.open(next.db, isSetUp: false, cloud: google.config);
      await press('Continue with Google', 'Your backup PIN');
      await type('407', 'Your backup PIN');
      await stage.shoot('new-phone');
      await type('2', 'Wrong PIN');
      await stage.shoot('new-phone-wrong');
      for (var i = 0; i < 9; i++) {
        await type('4072', 'Wrong PIN');
      }
      await settle('Try again in');
      await stage.shoot('new-phone-shut');
      await press('Forgot PIN?', 'You have no phone with it');
      await stage.shoot('forgot');
      await stage.shootEnd('forgot-end');
      await press('Ask for a new PIN', 'You asked for a new PIN');
      await stage.shoot('asked');
      final asking = stage.vault;

      // The phone with the backup hears of it.
      stage.vault = first;
      await stage.open(home.db, cloud: google.config);
      await openCloud('Somebody asked');
      await stage.shoot('notices');
      await stage.shootEnd('notices-end');

      google.now = google.now.add(const Duration(days: 3));
      stage.vault = asking;
      await stage.open(next.db, cloud: google.config);
      await openCloud('Your backup PIN');
      await press('You asked for a new PIN', 'The 3 days are over');
      await stage.shoot('ready');
      await stage.tester.ensureVisible(find.text('Choose a new PIN'));
      await stage.tester.pumpAndSettle();
      await stage.tester.tap(find.text('Choose a new PIN'));
      await stage.tester.pump();
      await settleForReal(
        stage.tester,
        () => find.text('Is this your backup?').evaluate().isNotEmpty,
      );
      await stage.shoot('yours');
    } finally {
      await stage.tester.runAsync(google.stop);
    }
  });

  scene('erase', (stage) async {
    final home = Household();
    await home.live();
    await stage.open(home.db);
    await stage.go('/erase');
    await stage.shoot('empty');
    await stage.write('DELETE');
    await stage.shoot('typing');
    await stage.closeKeyboard();
    await stage.shoot('ready');
  });

  scene('hindi', (stage) async {
    stage.language.chosen = 'hi';
    final home = Household(isHindi: true);
    await home.useKeys();
    await home.liveBefore();
    await home.live();
    await home.addGoals();
    await quickLock(stage.vault).setPin(
      _pin,
      const LockSettings(useBiometrics: true, delay: Duration(minutes: 1)),
    );
    stage.device.biometrics = true;
    await stage.open(home.db);
    await stage.shoot('lock');
    await typePin(stage.tester, '000001');
    await stage.shoot('wrong-pin');
    await typePin(stage.tester, _pin);
    await stage.rest();
    await stage.shoot('month');
    await stage.scroll(320);
    await stage.shoot('month-scrolled');
    await stage.shootEnd('month-end');
    await stage.go('/entry/new');
    await stage.shoot('add');
    await stage.typeAmount('180');
    await stage.write('पेट्रोल');
    await stage.closeKeyboard();
    await stage.shoot('add-typed');
    await stage.back();
    for (final (path, name) in [
      ('/plan', 'plan'),
      ('/bills', 'bills'),
      ('/bills/new', 'bill-new'),
      ('/settings', 'settings'),
      ('/settings/language', 'language'),
    ]) {
      await stage.go(path);
      await stage.shoot(name);
      if (await stage.scroll(480)) await stage.shoot('$name-middle');
      await stage.shootEnd('$name-end');
      await stage.back();
    }
  });

  scene('hindi-more', (stage) async {
    stage.language.chosen = 'hi';
    await stage.open(Household().db, isSetUp: false);
    await stage.shoot('welcome');
    await stage.tap('बिना खाते के शुरू करें');
    await stage.write('60,000');
    await stage.shoot('salary');
    await stage.closeKeyboard();
    await stage.tap('आगे');
    await stage.tap('किराया');
    await stage.write('18,000');
    await stage.closeKeyboard();
    await stage.shoot('bills');
    await stage.tap('आगे');
    await stage.shoot('protect');
    await stage.tap('लॉक चालू करें');
    await stage.shoot('pin');

    var home = Household(isHindi: true);
    await home.liveBefore();
    await stage.open(home.db);
    await stage.shoot('to-set-up');
    await stage.go('/new-month');
    await stage.shoot('new-month');
    await stage.shootEnd('new-month-end');

    home = Household(isHindi: true);
    await home.liveBefore();
    await home.live();
    await home.addGoals();
    await stage.open(home.db);
    for (final (path, name) in [
      ('/insights', 'report'),
      ('/activity', 'activity'),
      ('/goals/item/${home.goalIds['Goa trip']}', 'goal'),
      ('/breakdown', 'breakdown'),
      ('/range', 'range'),
      ('/balance', 'balance'),
      ('/budget', 'limits'),
      ('/categories', 'categories'),
      ('/files', 'files'),
      ('/settings/reminders', 'reminders'),
      ('/settings/suggestions', 'suggestions'),
      ('/settings/look', 'look'),
      ('/settings/look/accent', 'accent'),
      ('/settings/month', 'month-screen'),
      ('/settings/adding', 'adding'),
      ('/settings/tabs', 'tabs'),
      ('/settings/lock', 'app-lock'),
      ('/settings/about', 'about'),
      ('/erase', 'erase'),
    ]) {
      await stage.go(path);
      await stage.shoot(name);
      await stage.shootEnd('$name-end');
      await stage.back();
    }
  });

  // With the last expenses, and over the budget.
  scene('live-named', (stage) async {
    final home = Household();
    final calendar = MonthCalendar(const StartDay(1));
    final id = await home.occasions.add(
      name: 'Goa trip',
      kind: OccasionKind.trip,
      start: testToday,
      end: testToday.addDays(3),
      budget: 300000,
      costs: const [
        (name: 'Hotel', categoryId: 'builtin-home', planned: 400000),
      ],
    );
    Future<void> spend(String note, int amount, String category) =>
        home.ledger.addEntry(
          amount: amount,
          day: testToday,
          calendar: calendar,
          categoryId: 'builtin-$category',
          note: note,
          occasion: (id: id, costId: null),
        );
    await spend('Taxi', 30000, 'transport');
    await spend('Lunch at the beach', 95000, 'eatingOut');
    await stage.open(home.db);
    await stage.go('/live/occasion/$id');
    await stage.tap('Show the last expenses');
    await stage.shoot('trip-named');
    await spend('Boat', 200000, 'fun');
    await stage.rest();
    await stage.shoot('trip-over');
  });

  // Names of festivals are long in some languages, beside a number of days.
  for (final language in spokenLanguages) {
    if (language == 'en') continue;
    scene('festivals-$language', looks: const [Look.light, Look.small], (
      stage,
    ) async {
      stage.language.chosen = language;
      final home = Household(texts: lookupTexts(Locale(language)));
      await home.live();
      final (:diwali, :dasara, rama: _) = await home.liveWithFestivals();
      await stage.open(home.db);
      await stage.scroll(320);
      await stage.shoot('month');
      for (final (path, name) in [
        ('/occasions', 'dates'),
        ('/occasions/whose', 'whose'),
        ('/occasions/again?like=$diwali', 'again'),
        ('/occasions/item/$dasara', 'other-day'),
        ('/occasions/item/$dasara/save', 'early'),
        ('/occasions/item/$dasara/keep', 'keep'),
      ]) {
        await stage.go(path);
        await stage.closeKeyboard();
        await stage.shoot(name);
        await stage.back();
      }
      // A goal from before the budget was raised.
      await home.occasions.addGoal(
        dasara,
        () => home.goals.add(
          name: 'Dasara',
          type: GoalType.want,
          target: 300000,
          opening: 50000,
        ),
      );
      await stage.go('/occasions/item/$dasara/save');
      await stage.shoot('early-goal');
    });
  }

  // The other languages, as far as their texts are there. Hindi stands above
  // for all of them, so these show what differs: letters and long words.
  for (final language in spokenLanguages) {
    if (language == 'en' || language == 'hi') continue;
    scene('language-$language', (stage) async {
      stage.language.chosen = language;
      final texts = lookupTexts(Locale(language));
      final home = Household(texts: texts);
      await home.liveBefore();
      await home.live();
      await home.addGoals();
      await stage.open(home.db);
      await stage.shoot('month');
      await stage.shootEnd('month-end');
      await stage.go('/entry/new');
      await stage.shoot('add');
      await stage.write('${texts.lineExample.split(' ').first} 180');
      await stage.shoot('add-typed');
      await stage.write('Kunafa 180');
      await stage.shoot('add-new');
      await stage.closeKeyboard();
      await stage.back();
      await stage.go('/settings/language');
      await stage.shoot('language');
    });
  }
}
