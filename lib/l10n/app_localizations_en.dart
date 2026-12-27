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
      'The key that protects it is missing from this phone. This also happens after moving to a new phone.';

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
      'That could not be saved. Nothing was changed, so you can try again.';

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

  @override
  String twoMonths(String first, String second) {
    return '$first and $second';
  }

  @override
  String setUpMonth(String month) {
    return 'Set up $month';
  }

  @override
  String setUpHint(String month) {
    return 'Copy your fixed expenses from $month to see what is left to spend.';
  }

  @override
  String get startEmpty => 'Start empty';

  @override
  String newMonthTitle(String month) {
    return 'Set up $month';
  }

  @override
  String get leftAfterSetup => 'Left to spend with this plan';

  @override
  String get shortAfterSetup => 'Short with this plan';

  @override
  String get copyFrom => 'Copy from';

  @override
  String get selectAll => 'Select all';

  @override
  String get selectNone => 'Select none';

  @override
  String get alreadyAdded => 'Already added';

  @override
  String endedNote(String names, String amount) {
    return '$names ended, which frees $amount a month.';
  }

  @override
  String useActual(String amount) {
    return 'Use $amount, what you paid';
  }

  @override
  String editAmountOf(String name) {
    return 'Change amount for $name';
  }

  @override
  String startMonth(String month) {
    return 'Start $month';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count fixed expenses',
      one: 'Add 1 fixed expense',
      zero: 'Nothing to add',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month is ready with $count fixed expenses',
      one: '$month is ready with 1 fixed expense',
      zero: '$month is ready',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'Copy from another month';

  @override
  String endedLeft(String month, String amount) {
    return '$month ended with $amount left';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month ended $amount over';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month has changed and now ends with $amount left';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month has changed and now ends $amount over';
  }

  @override
  String carryLeft(String month) {
    return 'Bring it into $month';
  }

  @override
  String carryOver(String month) {
    return 'Start $month lower';
  }

  @override
  String get carryFresh => 'Start fresh';

  @override
  String get decide => 'Decide';

  @override
  String get lineCarryLeft => 'Brought over from last month';

  @override
  String get lineCarryOver => 'Overspent last month';

  @override
  String get salaryStatus => 'Has your salary arrived?';

  @override
  String get salaryArrived => 'Yes, it has arrived';

  @override
  String get salaryWaiting => 'Not yet, but expected';

  @override
  String get salaryWaitingHint => 'Counted in what is left to spend';

  @override
  String get salaryLate => 'It is late';

  @override
  String get salaryLateHint => 'Left out until it arrives';

  @override
  String get salaryLateNote => 'Your salary is late, so it is not counted';

  @override
  String get addIncome => 'Add extra income';

  @override
  String get editIncome => 'Edit extra income';

  @override
  String get extraIncome => 'Extra income';

  @override
  String get incomeLabel => 'What is it for?';

  @override
  String get monthStart => 'Month starts on';

  @override
  String monthStartDay(int day) {
    return 'Day $day';
  }

  @override
  String get monthStartLast => 'Last day of the month';

  @override
  String get monthStartHint =>
      'Choose your payday to see what is left until the next one.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month will run from $from to $to. Earlier months stay as they are.';
  }

  @override
  String get monthStartBlocked =>
      'You have already saved something in a later month, so the start day cannot change now.';

  @override
  String get lastPayment => 'Last payment month';

  @override
  String get noLastPayment => 'No end date';

  @override
  String endedEven(String month) {
    return '$month has changed and now has nothing left over';
  }

  @override
  String carryNothing(String month) {
    return 'Bring nothing into $month';
  }

  @override
  String get choiceSaved => 'Choice saved';

  @override
  String get salaryStatusSaved => 'Salary status saved';

  @override
  String get salaryStatusChange => 'Change whether your salary has arrived';

  @override
  String markedUnpaid(String name) {
    return '$name is unpaid again';
  }

  @override
  String get extraPayments =>
      'These fall once more in the longer month and will be added:';

  @override
  String monthStartWait(String date) {
    return 'This month is already longer because of an earlier change. You can change the start day again from $date.';
  }

  @override
  String get monthStartLaterDays =>
      'Something is already saved for days after the new end of this month, so the start day cannot change now.';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String get lockTitle => 'Spendlight is locked';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get useBiometrics => 'Use fingerprint or face';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get pinWrong => 'That PIN is not right';

  @override
  String get unlockReason => 'Unlock Spendlight';

  @override
  String get lockBroken =>
      'The phone could not read your PIN. Use the phone\'s own screen lock to set a new one. Your data is safe.';

  @override
  String get useScreenLock => 'Use the phone\'s screen lock';

  @override
  String get resetReason =>
      'Show that this is your phone, then choose a new PIN';

  @override
  String get noScreenLockTitle => 'The PIN cannot be reset';

  @override
  String get noScreenLockBody =>
      'This phone has no screen lock, so there is no other way to show that it is yours. You can keep trying, or erase everything and start again.';

  @override
  String get choosePin => 'Choose a 6-digit PIN';

  @override
  String get repeatPin => 'Enter it once more';

  @override
  String get pinsDiffer => 'The two PINs were different. Choose one again.';

  @override
  String get pinEasy => 'That PIN is easy to guess. Choose another one.';

  @override
  String get appLock => 'App lock';

  @override
  String get lockOff => 'Off';

  @override
  String get lockOn => 'On';

  @override
  String get lockIntro =>
      'Ask for a PIN before showing your money. Your data is always encrypted, with or without a lock.';

  @override
  String get setPin => 'Set a PIN';

  @override
  String get changePin => 'Change PIN';

  @override
  String get turnOffLock => 'Turn off app lock';

  @override
  String get forgottenNote =>
      'If you forget the PIN, you can reset it with this phone\'s own screen lock.';

  @override
  String get noScreenLockNote =>
      'This phone has no screen lock. If you forget the PIN, the only way in is to erase everything.';

  @override
  String get biometricsHint => 'The PIN always works too';

  @override
  String get lockAfter => 'Lock after leaving the app';

  @override
  String get lockNow => 'Immediately';

  @override
  String get lockMinute => '1 minute';

  @override
  String get lockFive => '5 minutes';

  @override
  String get confirmTitle => 'Enter your PIN to continue';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get hideAmountsHint => 'Shows dots instead of amounts';

  @override
  String get categories => 'Categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get need => 'Need';

  @override
  String get want => 'Want';

  @override
  String get icon => 'Icon';

  @override
  String get archive => 'Archive';

  @override
  String get unarchive => 'Use again';

  @override
  String get archived => 'Archived';

  @override
  String get archivedNote =>
      'Archived categories keep their past expenses but are no longer offered.';

  @override
  String get lastCategory => 'Keep at least one category in use.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String get erase => 'Delete everything';

  @override
  String get eraseHint => 'Removes all data from this phone';

  @override
  String get eraseTitle => 'Delete everything?';

  @override
  String get eraseBody =>
      'This removes every amount, expense, setting and your PIN from this phone. It cannot be undone, and there is no copy anywhere else.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseFailed => 'Not everything could be deleted. Try again.';

  @override
  String get setupSalaryTitle => 'What do you take home each month?';

  @override
  String get setupSalaryBody =>
      'An estimate is fine. You can change it at any time.';

  @override
  String get setupBillsTitle => 'What do you pay every month?';

  @override
  String get setupBillsBody =>
      'Tap what applies and enter the amount. Each new month starts with this list.';

  @override
  String get setupLockTitle => 'Keep it private';

  @override
  String get setupStart => 'Start';

  @override
  String get notNow => 'Not now';

  @override
  String get setupAmountMissing =>
      'Enter the amount, or tap the name again to remove it';

  @override
  String get billRent => 'Rent';

  @override
  String get billHomeLoan => 'Home loan';

  @override
  String get billElectricity => 'Electricity';

  @override
  String get billWater => 'Water';

  @override
  String get billInternet => 'Internet';

  @override
  String get billPhone => 'Phone';

  @override
  String get billInsurance => 'Insurance';

  @override
  String get billSchool => 'School fees';

  @override
  String get billFamily => 'Family support';

  @override
  String get billLoan => 'Loan';

  @override
  String get billSubscriptions => 'Subscriptions';

  @override
  String get billHelp => 'Help at home';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tries left before a pause',
      one: '1 try left before a pause',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'Too many tries. Wait $time.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$typed of $total digits entered';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses use it. Move them to:',
      one: '1 expense uses it. Move it to:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'Type $word to confirm';
  }

  @override
  String setupStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String leftSoFar(String amount) {
    return '$amount left to spend so far';
  }

  @override
  String shortSoFar(String amount) {
    return '$amount more than your pay';
  }

  @override
  String get categoryCash => 'Cash';

  @override
  String get categoryCardBill => 'Card bill';

  @override
  String get notSorted => 'Not sorted';

  @override
  String get moneyBack => 'Money back';

  @override
  String get moneyBackHint =>
      'For a refund, or a friend paying their share. It lowers your spending and is never counted as income.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'No more than $amount can come back for this expense.';
  }

  @override
  String cameBack(String amount) {
    return '$amount came back';
  }

  @override
  String get expenseTooSmall =>
      'More than that has already come back for this expense.';

  @override
  String get deletedWithBack => 'Expense and its money back deleted';

  @override
  String get cardTitle => 'How much of this is already logged?';

  @override
  String get cardBody =>
      'Purchases you logged when you made them are already counted. Only the rest is added.';

  @override
  String get cardLogged => 'Already logged';

  @override
  String get cardNothing =>
      'Nothing to add, because all of it is already logged';

  @override
  String cashSaved(String amount) {
    return '$amount in cash saved. Do not log what you buy with it as well.';
  }

  @override
  String get balanceTitle => 'What do you have now?';

  @override
  String get balanceBody =>
      'Count your bank account and cash, without savings. Leave out cash you already logged under Cash. Take away what you owe on cards, unless that card bill is one of your fixed expenses.';

  @override
  String get balanceSalary => 'My salary has arrived';

  @override
  String get balanceBills => 'Have any of these been paid?';

  @override
  String get balanceInHand => 'Money you have';

  @override
  String balanceMissing(String amount) {
    return '$amount is missing. It will be counted as spending you did not log.';
  }

  @override
  String balanceExtra(String amount) {
    return '$amount more than expected. It will be added as a correction, not as income.';
  }

  @override
  String get balanceExact => 'That matches exactly.';

  @override
  String get balanceSaved => 'Balance checked';

  @override
  String get balanceRemove => 'Remove the balance check';

  @override
  String get balanceRemoved => 'Balance check removed';

  @override
  String get balanceDecideFirst =>
      'Decide about this first, because it is part of the money you have.';

  @override
  String get balanceOffer => 'Missed a few entries?';

  @override
  String get balanceOfferBody =>
      'Enter what you have now, and the rest is worked out for you.';

  @override
  String get dismiss => 'Not now';

  @override
  String get checkBalance => 'Check against what you have';

  @override
  String get lineUntracked => 'Spending you did not log';

  @override
  String get lineAdjustment => 'Correction from a balance check';

  @override
  String paidWhenTitle(String name) {
    return 'When did you pay $name?';
  }

  @override
  String paidWhenBody(String date) {
    return 'You checked your balance on $date. If it was paid before that, the money is already counted.';
  }

  @override
  String get paidBefore => 'Before the check';

  @override
  String get paidAfter => 'After it';

  @override
  String get files => 'Backup and files';

  @override
  String get filesHint => 'Save, restore, import and export';

  @override
  String get fileSaved => 'File saved';

  @override
  String get fileFailed => 'That did not work. Nothing was changed.';

  @override
  String get backupFile => 'Backup file';

  @override
  String get backupFileBody =>
      'Holds everything, encrypted with a password you choose. You can keep it anywhere.';

  @override
  String get backupSave => 'Save a backup file';

  @override
  String get backupOpen => 'Check or restore a file';

  @override
  String get backupSaved =>
      'Backup saved. Use \"Check or restore a file\" to make sure it opens.';

  @override
  String get backupPasswordBody =>
      'Choose a password for this file. Nobody can recover it, so without it the backup is lost.';

  @override
  String get password => 'Password';

  @override
  String get passwordHint =>
      'Several unrelated words are strong and easy to remember';

  @override
  String get passwordRepeat => 'Password once more';

  @override
  String get passwordDiffers => 'The two passwords are different';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get encrypting => 'Encrypting…';

  @override
  String get opening => 'Opening…';

  @override
  String get restore => 'Restore';

  @override
  String get restorePick => 'Choose a file';

  @override
  String get restorePickOther => 'Choose another file';

  @override
  String get restorePickBody =>
      'Choose a backup file made by Spendlight. You will see what is in it before anything changes.';

  @override
  String get restoreOpen => 'Open';

  @override
  String get restoreWrongPassword =>
      'That password does not open this file. If you are sure it is right, the file is damaged.';

  @override
  String get restoreNewer =>
      'This backup was made by a newer version of Spendlight. Update the app first.';

  @override
  String get restoreNotOurs => 'This is not a complete Spendlight backup.';

  @override
  String get restoreFailed =>
      'The backup could not be restored. Nothing was changed.';

  @override
  String get restoreFound => 'In this backup';

  @override
  String get restoreHere => 'On this phone now';

  @override
  String get restoreReplaces =>
      'Restoring replaces what is on this phone. You can undo it for 30 days.';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreUndo => 'Undo the last restore';

  @override
  String get restoreUndoBody =>
      'This brings back what was on this phone before. Anything entered since the restore is lost.';

  @override
  String get restoreUndone => 'Restore undone';

  @override
  String get haveBackup => 'I have a backup';

  @override
  String get csv => 'Spreadsheet file (CSV)';

  @override
  String get csvBody =>
      'For use in other programs. It holds your months, bills and entries, but not themes or categories you have not used.';

  @override
  String get csvExport => 'Export as CSV';

  @override
  String get csvImport => 'Import a CSV file';

  @override
  String get csvWarning =>
      'This file is not encrypted. Anyone who gets it can read it.';

  @override
  String get importPickBody =>
      'Choose a file exported from Spendlight, a bank or another app.';

  @override
  String get importOwn =>
      'This file was exported from Spendlight. Anything that is already here is left as it is.';

  @override
  String get importColumns => 'What do the columns mean?';

  @override
  String get importNone => 'Not in this file';

  @override
  String get importDate => 'Date';

  @override
  String get importOrder => 'Dates are written';

  @override
  String get importDayFirst => 'Day, month, year';

  @override
  String get importMonthFirst => 'Month, day, year';

  @override
  String get importYearFirst => 'Year, month, day';

  @override
  String get importSpent => 'Money you spent is';

  @override
  String get importNegative => 'Negative';

  @override
  String get importPositive => 'Positive';

  @override
  String get importAll => 'Everything in this file';

  @override
  String get importDecimal => 'Amounts look like';

  @override
  String get importHeader => 'The first row holds column names';

  @override
  String get importNeeds => 'Choose the date and amount columns to go on.';

  @override
  String get importUnreadable => 'This file could not be read as a CSV file.';

  @override
  String get importTooLarge => 'This file is too large.';

  @override
  String get importOtherMonths =>
      'In this file, months start on another day than here. Set the same start day first, or restore a backup file instead.';

  @override
  String passwordShort(int count) {
    return 'Use at least $count characters';
  }

  @override
  String restoreSummary(String date, int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries expenses',
      one: '1 expense',
    );
    return 'Saved $date. $_temp0, $_temp1.';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months',
      one: '1 month',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries expenses',
      one: '1 expense',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String restoreUndoFrom(String date) {
    return 'Undo the restore of $date';
  }

  @override
  String importColumn(int number) {
    return 'Column $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return '$valid to import, $duplicates already here, $rejected unreadable';
  }

  @override
  String importBadDate(int line) {
    return 'Line $line: no readable date';
  }

  @override
  String importBadAmount(int line) {
    return 'Line $line: no readable amount';
  }

  @override
  String importMoreRejected(int count) {
    return 'And $count more';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count entries',
      one: 'Import 1 entry',
      zero: 'Nothing to import',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries imported',
      one: '1 entry imported',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$added added, $skipped were already here';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'This file is in $currency, which is not the currency used here.';
  }

  @override
  String importBadLine(int line) {
    return 'Line $line of this file could not be read. Nothing was imported.';
  }

  @override
  String balanceBillsBefore(String month) {
    return 'And these from $month?';
  }

  @override
  String get balanceFinished =>
      'This month is over, so its balance can no longer be checked.';

  @override
  String get salaryWhenTitle => 'When did your salary arrive?';

  @override
  String salaryWhenBody(String date) {
    return 'You checked your balance on $date. If the money was already there, it has been counted.';
  }

  @override
  String get arrivedBefore => 'Before the check';

  @override
  String get arrivedAfter => 'After it';

  @override
  String get spentWhenTitle => 'Did you spend this before your balance check?';

  @override
  String get spentWhenBody =>
      'Money was missing when you checked. If this was part of it, it is already counted.';

  @override
  String get spentBefore => 'Yes, before';

  @override
  String get spentAfter => 'No, after';

  @override
  String get cardBillHint =>
      'Enter only what you do not log when you buy it. Logged purchases are already counted.';
}
