// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'Month';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabInsights => 'Insights';

  @override
  String get settings => 'Settings';

  @override
  String get planEmptyTitle => 'Plan what comes next';

  @override
  String get planEmptyBody =>
      'Trips, gifts, needs and wants will be ranked here, most important first.';

  @override
  String get insightsEmptyTitle => 'Nothing to compare yet';

  @override
  String get insightsEmptyBody =>
      'Once you have logged some spending, this shows where it went.';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeBlack => 'True black';

  @override
  String get privacyNote =>
      'Your data is encrypted on this phone. Spendlight has no ads and no tracking.';

  @override
  String get recoveryTitle => 'Your data could not be opened';

  @override
  String get recoverySafe =>
      'It is still on this phone and nothing has been changed.';

  @override
  String get recoveryKeyUnavailable =>
      'The phone did not release the key that protects it. This can be temporary. Try again, or restart the phone first.';

  @override
  String get recoveryKeyMissing =>
      'The key that protects it is missing from this phone.';

  @override
  String get recoveryDamaged => 'The file may be damaged.';

  @override
  String get recoveryNewer =>
      'It was saved by a newer version of Spendlight. Update the app to open it.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get startFresh => 'Start fresh';

  @override
  String get startFreshTitle => 'Start with an empty app?';

  @override
  String get startFreshBody =>
      'Your old data stays on this phone in case it can be opened later, but the app will not show it.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get undo => 'Undo';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add expense';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String dateRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get leftToSpend => 'Left to spend';

  @override
  String get overPlan => 'Over your plan';

  @override
  String get spentThisMonth => 'Spent this month';

  @override
  String get leftAtEnd => 'Left at the end';

  @override
  String get leftPlanned => 'Planned to be left';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$amount a day for $_temp0';
  }

  @override
  String get perDayLast => 'Today is the last day of this month';

  @override
  String get salaryNotReceived => 'Includes salary not received yet';

  @override
  String get addSalaryHint => 'Add your salary to see what is left to spend.';

  @override
  String get addSalary => 'Add salary';

  @override
  String beamFixed(String amount) {
    return 'Fixed $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'Goals $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'Spent $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'Left $amount';
  }

  @override
  String beamOver(String amount) {
    return 'Over $amount';
  }

  @override
  String get seeBreakdown => 'See how this is worked out';

  @override
  String get fixedExpenses => 'Fixed expenses';

  @override
  String get seeAll => 'See all';

  @override
  String get fixedNone => 'Rent, bills, loans: add what you pay every month.';

  @override
  String get addFixed => 'Add fixed expense';

  @override
  String get editFixed => 'Edit fixed expense';

  @override
  String get fixedAllPaid => 'Everything is paid.';

  @override
  String fixedPaidOf(String paid, String open) {
    return '$paid paid, $open still to pay';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more to pay',
      one: '1 more to pay',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'Mark $name as paid';
  }

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get paid => 'Paid';

  @override
  String paidPlanned(String amount) {
    return 'Paid, planned $amount';
  }

  @override
  String get skipped => 'Skipped this month';

  @override
  String get noDueDay => 'No due day';

  @override
  String get statusOpen => 'To pay';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get spending => 'Spending';

  @override
  String get spendingNone =>
      'Nothing logged this month. Tap Add when you spend something.';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get pickDate => 'Choose date';

  @override
  String get name => 'Name';

  @override
  String get amount => 'Amount';

  @override
  String get actualAmount => 'Amount you paid';

  @override
  String get category => 'Category';

  @override
  String get dueDay => 'Due day of the month';

  @override
  String get note => 'Note';

  @override
  String amountInvalid(String example) {
    return 'Enter an amount, for example $example';
  }

  @override
  String get nameMissing => 'Enter a name';

  @override
  String get salaryTitle => 'Monthly salary';

  @override
  String get salaryLabel => 'Take-home pay';

  @override
  String fromThisMonth(String month) {
    return 'From $month on';
  }

  @override
  String onlyThisMonth(String month) {
    return '$month only';
  }

  @override
  String get currency => 'Currency';

  @override
  String get currencyLocked => 'Fixed once you have entered an amount';

  @override
  String savedExpense(String amount, String category) {
    return '$amount for $category saved';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$amount for $category saved in $month';
  }

  @override
  String get deletedExpense => 'Expense deleted';

  @override
  String deletedFixed(String name) {
    return '$name deleted';
  }

  @override
  String get editExpense => 'Edit expense';

  @override
  String get chooseCategory => 'Tap a category to save';

  @override
  String get eraseDigit => 'Delete last digit';

  @override
  String goesToMonth(String month) {
    return 'This will be saved in $month';
  }

  @override
  String deletePaidTitle(String name) {
    return '$name is already paid';
  }

  @override
  String deletePaidBody(String amount) {
    return 'Keep the $amount in your spending, or remove the payment too?';
  }

  @override
  String get keepAsSpending => 'Keep as spending';

  @override
  String get removePayment => 'Remove payment too';

  @override
  String get breakdownTitle => 'How this is worked out';

  @override
  String get lineSalary => 'Salary';

  @override
  String get lineSalaryExpected => 'Salary, not received yet';

  @override
  String get lineExtra => 'Extra income';

  @override
  String get lineFixedPaid => 'Fixed expenses, paid';

  @override
  String get lineFixedOpen => 'Fixed expenses, still to pay';

  @override
  String get lineGoals => 'Set aside for goals';

  @override
  String get lineSpent => 'Spending';

  @override
  String get change => 'Change';

  @override
  String get saveFailed =>
      'That could not be saved. Your entry is still here, so try again.';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryEatingOut => 'Eating out';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryHome => 'Home';

  @override
  String get categoryUtilities => 'Utilities';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryFun => 'Fun';

  @override
  String get categoryFamily => 'Family';

  @override
  String get categoryGifts => 'Gifts';

  @override
  String get categoryLoans => 'Loans';

  @override
  String get categoryOther => 'Other';
}
