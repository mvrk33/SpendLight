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
  String get tabInsights => 'Spending';

  @override
  String get settings => 'Settings';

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
  String get recoveryTitle => 'Your data did not open';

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
  String get recoveryNoRoom =>
      'The phone did not let Spendlight save. Usually its storage is full. Your data is fine. Make some room and try again.';

  @override
  String get recoveryNewer =>
      'It was saved by a newer version of Spendlight. Update the app to open it.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get readFailedTitle => 'That could not be opened';

  @override
  String get readFailedBody =>
      'Your data is still there. Try again, or close the app and open it once more.';

  @override
  String get working => 'Working';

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
  String spentSoFar(String amount) {
    return '$amount spent so far';
  }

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
  String get salaryNotIn => 'Not in yet';

  @override
  String get addSalaryHint => 'Add your salary to see what is left to spend.';

  @override
  String get addSalary => 'Add salary';

  @override
  String get partFixed => 'Fixed';

  @override
  String get partSpent => 'Spent';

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
  String get seeAll => 'See all';

  @override
  String get fixedNone => 'Rent, EMIs, fees and other bills that come again.';

  @override
  String get fixedAllPaid => 'Everything is paid.';

  @override
  String toPay(String amount) {
    return '$amount to pay';
  }

  @override
  String get allBills => 'All bills';

  @override
  String get stillOpen => 'Still open';

  @override
  String get payButton => 'Mark paid';

  @override
  String get dueThisMonth => 'This month';

  @override
  String get addBill => 'Add a bill';

  @override
  String get editBill => 'Edit bill';

  @override
  String billsOpen(String month) {
    return 'Still to pay in $month';
  }

  @override
  String billsAllPaid(String month) {
    return 'All paid for $month';
  }

  @override
  String billsNoneOpen(String month) {
    return 'Nothing to pay in $month';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$paid of $whole paid';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return 'No bills in $month';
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
  String get billRepeat => 'How often';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Every week',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'Every year';

  @override
  String get nextPayment => 'Next payment';

  @override
  String get amountEach => 'Amount each time';

  @override
  String billTogether(int count, String month, String amount) {
    return '$count payments in $month, $amount together';
  }

  @override
  String billThen(String date) {
    return 'After that on $date';
  }

  @override
  String billNotIn(String month) {
    return 'Not due in $month. It shows up in the month it is due.';
  }

  @override
  String get billOver =>
      'The last payment is before this day, so nothing more is due.';

  @override
  String paymentOf(String date) {
    return 'Payment of $date';
  }

  @override
  String get deletePayment => 'Delete this payment';

  @override
  String deletedPayment(String name, String date) {
    return '$name of $date deleted';
  }

  @override
  String get endBill => 'End this bill';

  @override
  String billEnded(String name) {
    return '$name has ended';
  }

  @override
  String billsLater(String month) {
    return 'Not in $month';
  }

  @override
  String billEach(String amount) {
    return '$amount each';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$paid of $count paid';
  }

  @override
  String billNext(String date) {
    return 'next on $date';
  }

  @override
  String billMore(String date, int count) {
    return '$date, $count more';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count payments, $amount together';
  }

  @override
  String endedOthers(String names) {
    return '$names ended.';
  }

  @override
  String get statusOpen => 'To pay';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusSkipped => 'Skipped';

  @override
  String get spending => 'Spending';

  @override
  String get spendingNone => 'Nothing logged this month';

  @override
  String get spendingNoneHint => 'Tap + when you spend something.';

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
  String get plannedAmount => 'Planned amount';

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
  String saveAsPlanned(String cost) {
    return 'Tap to save, as planned for $cost';
  }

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
  String deletePaidChecked(String amount) {
    return 'A balance check counts on this payment of $amount, so it cannot be kept as spending. Remove the payment too?';
  }

  @override
  String get deletePaidLoan =>
      'Either way it no longer counts for your loan, so more is owed there again.';

  @override
  String get keepAsSpending => 'Keep as spending';

  @override
  String get removePayment => 'Remove payment too';

  @override
  String get breakdownTitle => 'How this is worked out';

  @override
  String get lineLent => 'Lent and borrowed';

  @override
  String get lineSalary => 'Salary';

  @override
  String get lineSalaryExpected => 'Salary, not received yet';

  @override
  String get lineExtra => 'Extra income';

  @override
  String get lineFixedPaid => 'Bills, paid';

  @override
  String get lineFixedOpen => 'Bills, still to pay';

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
    return 'Copy your bills from $month to see what is left.';
  }

  @override
  String get startEmpty => 'Start empty';

  @override
  String newMonthTitle(String month) {
    return 'Set up $month';
  }

  @override
  String leftAfterSetup(String month) {
    return 'Left to spend in $month';
  }

  @override
  String get shortAfterSetup => 'Short with this plan';

  @override
  String get copyFrom => 'Copy from';

  @override
  String copyFromMonth(String month) {
    return 'From $month';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills to copy',
      one: '1 bill to copy',
      zero: 'Nothing to copy',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return '$chosen of $count bills to copy';
  }

  @override
  String get selectAll => 'Turn all on';

  @override
  String get selectNone => 'Turn all off';

  @override
  String billsAlready(String month) {
    return 'Already in $month';
  }

  @override
  String billsNew(String month) {
    return 'New in $month';
  }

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
      other: 'Add $count bills',
      one: 'Add 1 bill',
      zero: 'Nothing to add',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month is ready with $count bills',
      one: '$month is ready with 1 bill',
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
  String get salaryIsComing => 'Not yet';

  @override
  String get salaryIsLate => 'Late';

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
  String get salaryNotCounted => 'Late, left out';

  @override
  String get salaryIsIn => 'It\'s in';

  @override
  String get salaryIsInLabel => 'My salary has arrived';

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
  String get loansTitle => 'Loans';

  @override
  String get loanAdd => 'Add a loan';

  @override
  String get loanEdit => 'Edit loan';

  @override
  String get loansHint =>
      'See what you still owe, when it ends, and what paying extra would save.';

  @override
  String get loanGone => 'This loan is no longer here.';

  @override
  String get loanBankCounts =>
      'Spendlight only estimates. Banks may count days or charge fees, so the statement of your bank is what counts.';

  @override
  String loanEndsAbout(String month) {
    return 'Ends about $month';
  }

  @override
  String get loanNeverEnds => 'This EMI never pays it off';

  @override
  String loanNeverEndsBody(String amount) {
    return 'The interest is about $amount a month. The EMI has to be more than that, or the loan never ends.';
  }

  @override
  String get loanTooFar => 'Takes more than 100 years';

  @override
  String get loanTooFarBody =>
      'With this EMI hardly anything comes off the loan. Check the EMI and the interest rate.';

  @override
  String get loanNothingLeft => 'Nothing left to pay';

  @override
  String loanPaidOffOn(String month) {
    return 'Paid off in $month';
  }

  @override
  String get loanOwed => 'Still owed, about';

  @override
  String loanOwedUnpaid(String amount) {
    return '$amount was still owed by this count.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'of $amount borrowed';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more EMIs',
      one: '1 more EMI',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'Interest still to pay, about';

  @override
  String loanRateShown(String rate) {
    return 'At $rate% a year';
  }

  @override
  String get loanNoInterest => 'Without interest';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'Next one on $date';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'Next one on $date. The bill says $amount.';
  }

  @override
  String get loanChart => 'What you still owe';

  @override
  String loanChartSpoken(String amount, String month) {
    return '$amount now, and nothing after $month';
  }

  @override
  String get loanChartNow => 'As now';

  @override
  String get loanChartExtra => 'With extra';

  @override
  String get loanFinish => 'Paid off';

  @override
  String loanFinishTitle(String name) {
    return 'Is $name paid off?';
  }

  @override
  String get loanFinishBody =>
      'It then moves to the end of your loans. Do this once your bank says that nothing is owed.';

  @override
  String loanFinishBill(String name) {
    return 'The bill $name is not copied to new months any more.';
  }

  @override
  String get loanFinishGo => 'It is paid off';

  @override
  String loanFinished(String name) {
    return '$name is paid off';
  }

  @override
  String get loanReopen => 'Not paid off yet';

  @override
  String get loanNothingLeftBody =>
      'If your bank says the same, mark this loan as paid off.';

  @override
  String get loanRemove => 'Remove loan';

  @override
  String loanRemoved(String name) {
    return '$name removed. Its bill and expenses stay.';
  }

  @override
  String get loanBillEndTitle => 'End the bill with the loan?';

  @override
  String loanBillEndNone(String name, String month) {
    return 'The bill $name has no last payment yet. By this count it is in $month.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return 'The last payment of the bill $name is set to $now. By this count it is in $month.';
  }

  @override
  String loanBillEndGo(String month) {
    return 'Set to $month';
  }

  @override
  String loanBillEndSet(String month) {
    return 'Last payment set to $month';
  }

  @override
  String get loanNoBillTitle => 'No bill pays this loan';

  @override
  String get loanNoBillBody =>
      'So your EMIs do not lower it here. Only extra payments and corrections do.';

  @override
  String get loanChooseBill => 'Choose a bill';

  @override
  String get loanWhatIf => 'What if I pay extra?';

  @override
  String get loanOnce => 'Once, now';

  @override
  String get loanMonthly => 'Every month';

  @override
  String get loanExtraAmount => 'Extra amount';

  @override
  String get loanSooner => 'Same EMI';

  @override
  String get loanSmaller => 'Same end';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ends $count months earlier',
      one: 'Ends 1 month earlier',
    );
    return '$_temp0, about $month';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'Still ends about $month';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'About $amount less interest';
  }

  @override
  String get loanSavedNoInterest => 'No less interest';

  @override
  String loanSmallerEmi(String amount) {
    return 'The EMI goes down to about $amount';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'The EMI goes down a little each month, first to about $amount';
  }

  @override
  String get loanAllPaid => 'That pays off the whole loan';

  @override
  String get loanWhatIfHint => 'Only to try out. Nothing is saved.';

  @override
  String get loanWhatIfBank =>
      'Ask your bank first: some charge a fee, and some choose for you whether the EMI or the end stays the same.';

  @override
  String get loanExtra => 'Paid extra';

  @override
  String get loanExtraBody =>
      'It is saved once, as an expense in the category Loans, and lowers what you owe.';

  @override
  String get loanExtraSaved => 'Extra payment saved';

  @override
  String loanOwedAfter(String amount) {
    return 'Still owed after this: about $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'That is more than the $amount still owed by this count.';
  }

  @override
  String get loanCorrect => 'Correct the balance';

  @override
  String get loanCorrectBody =>
      'Take it from a statement or the app of your bank.';

  @override
  String get loanCorrected => 'Balance corrected';

  @override
  String get loanBalance => 'Still owed';

  @override
  String get loanAsOf => 'Owed on';

  @override
  String get loanAsOfHint => 'With every EMI up to this day already paid.';

  @override
  String get loanAsOfOld =>
      'With every EMI up to this day already paid. Later ones count when their bills in Spendlight are ticked as paid.';

  @override
  String get loanRate => 'Interest rate a year';

  @override
  String get loanRateHint => '0 for a no-cost EMI';

  @override
  String loanRateInvalid(String example) {
    return 'Enter a rate, for example $example';
  }

  @override
  String get loanRateChanged =>
      'Has your bank changed the rate? Then enter what is owed now as well, so that the months before keep the old rate.';

  @override
  String get loanOriginal => 'First borrowed';

  @override
  String get notNeeded => 'Not needed';

  @override
  String get loanBill => 'Bill for the EMI';

  @override
  String get loanBillNew => 'Make a new bill';

  @override
  String get loanBillNone => 'No bill';

  @override
  String get loanBillHint =>
      'Tick it as paid each month, and the loan goes down by itself.';

  @override
  String loanBillLater(String month) {
    return 'To make a new bill for it, set up $month first.';
  }

  @override
  String get loanBillMissing => 'Choose which bill pays it.';

  @override
  String loanBillTwin(String name) {
    return 'You already have the bill $name. If it pays this loan, choose it above, or the EMI counts twice.';
  }

  @override
  String get loanBillTaken =>
      'This bill already pays another loan. Choose another one.';

  @override
  String get loanDueDay => 'EMI day of the month';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, until about $month. About $amount of interest.';
  }

  @override
  String loanPaidSince(String date) {
    return 'Paid since $date';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: $amount off the loan, $interest interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: less than the $interest of interest';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: all of it off the loan';
  }

  @override
  String loanOfBill(String name) {
    return 'Pays $name';
  }

  @override
  String get loanForBill => 'See when this loan ends';

  @override
  String get billPaysLoan => 'This bill pays a loan, so it comes every month.';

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
  String markedUnpaid(String name) {
    return '$name is unpaid again';
  }

  @override
  String get extraPayments =>
      'These also fall in the longer month and will be added:';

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
  String get lockTitle => 'Welcome back';

  @override
  String get lockNote => 'Always encrypted on this phone';

  @override
  String get enterPin => 'Enter your PIN';

  @override
  String get useBiometrics => 'Use fingerprint or face';

  @override
  String get forgotPin => 'Forgot PIN?';

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String get unlockReason => 'Unlock Spendlight';

  @override
  String get lockBrokenTitle => 'Your PIN needs a reset';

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
  String choosePin(int digits) {
    return 'Choose a $digits-digit PIN';
  }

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
  String get lockIsOn => 'Your PIN is needed to open Spendlight';

  @override
  String get lockIsOff => 'Anyone with this phone can open Spendlight';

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
  String get biometricsToo => 'Your fingerprint or face will open it too.';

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
  String get confirmTitle => 'Enter your PIN to continue';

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
  String get categoriesHint => 'In this order when you add an expense.';

  @override
  String get lastCategory => 'Keep at least one category in use.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get deleteCategory => 'Delete category';

  @override
  String deleteNamed(String name) {
    return 'Delete $name?';
  }

  @override
  String get erase => 'Delete everything';

  @override
  String get eraseHint => 'Removes all data from this phone';

  @override
  String get eraseBody =>
      'This removes every amount, expense, setting and your PIN from this phone. It cannot be undone.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'What stays';

  @override
  String get eraseFailed => 'Not everything could be deleted. Try again.';

  @override
  String get welcomeTitle => 'Know what is left';

  @override
  String get welcomeBody => 'Your salary, bills and goals in one place';

  @override
  String get welcomeNote => 'No ads and no tracking';

  @override
  String get setupSalaryTitle => 'What do you take home each month?';

  @override
  String get setupSalaryBody => 'An estimate is fine.';

  @override
  String get setupBillsTitle => 'What do you pay every month?';

  @override
  String get setupBillsBody => 'Tap what applies and enter the amount.';

  @override
  String get setupStart => 'Start';

  @override
  String get notNow => 'Not now';

  @override
  String get billRent => 'Rent';

  @override
  String get billHomeLoan => 'Home loan EMI';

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
  String get billLoan => 'Loan or EMI';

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
  String get setupLeft => 'Left to spend so far';

  @override
  String get setupOver => 'More than your pay';

  @override
  String setupBillAmount(String name) {
    return 'Amount for $name';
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
  String get cardTitle => 'How much is logged?';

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
      'Count your bank account and cash, without savings. Leave out cash logged under Cash. Take away what you owe on cards, unless the card bill is one of your bills here.';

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
  String get backupRestore => 'Restore a backup';

  @override
  String get backupSaved =>
      'Backup saved. Use \"Check or restore a file\" to make sure it opens.';

  @override
  String get backupPasswordBody =>
      'Choose a password for this file. Nobody can recover it, so without it the backup is lost.';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Several unrelated words work best';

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
  String get restoreLookFirst =>
      'You will see what is in it before anything changes.';

  @override
  String get restoreStepFile => 'The backup file';

  @override
  String get restoreStepPassword => 'Its password';

  @override
  String get restoreStepLook => 'See what is in it';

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
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count loans',
      one: '1 loan',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people in Lent and borrowed',
      one: '1 person in Lent and borrowed',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '1 event',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'Restoring replaces what is on this phone. You can undo it for 30 days.';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreUndo => 'Undo the restore';

  @override
  String get restoreUndoBody =>
      'This brings back what was on this phone before. Anything entered since the restore is lost.';

  @override
  String get restoreUndone => 'Restore undone';

  @override
  String get csv => 'Spreadsheet file (CSV)';

  @override
  String get csvBody =>
      'For use in other programs. It holds your months, bills, entries, goals, loans, events, and money lent or borrowed, but not limits, themes or categories you have not used.';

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
  String get importStepFile => 'The file';

  @override
  String get importStepColumns => 'What its columns mean';

  @override
  String get importStepCheck => 'Check it, then import';

  @override
  String get importNew => 'To import';

  @override
  String get importHere => 'Already here';

  @override
  String get importBad => 'Unreadable';

  @override
  String get importFirst => 'The first entries';

  @override
  String get importNow => 'Import';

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
  String get importBrokenOff =>
      'The import was interrupted and nothing was added. Try again.';

  @override
  String get importOtherMonths =>
      'In this file, months start on another day than here. Set the same start day first, or restore a backup file instead.';

  @override
  String restoreSaved(String date) {
    return 'Saved: $date';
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
    return '$_temp0, $_temp1';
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
  String importNoAmount(int line) {
    return 'Line $line: no amount in this column';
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
  String get gaveWhenTitle =>
      'Did you give this money before your balance check?';

  @override
  String get movedWhenTitle =>
      'Did you move this money before your balance check?';

  @override
  String get cameWhenTitle => 'Did this money come before your balance check?';

  @override
  String get cameWhenBody =>
      'You had more than expected when you checked. If this was part of it, it is already counted.';

  @override
  String get spentBefore => 'Yes, before';

  @override
  String get spentAfter => 'No, after';

  @override
  String get cardBillHint =>
      'Enter only what you do not log when you buy it. Logged purchases are already counted.';

  @override
  String get undoFailed => 'That could not be undone.';

  @override
  String get goalNeed => 'Need';

  @override
  String get goalWant => 'Want';

  @override
  String get goalGift => 'Gift';

  @override
  String get goalTrip => 'Trip';

  @override
  String get goalEmergency => 'Emergency fund';

  @override
  String get goalYearly => 'Yearly cost';

  @override
  String get goalFinished => 'Finished';

  @override
  String get goalPaused => 'Paused';

  @override
  String get goalReached => 'Saved in full';

  @override
  String get goalReachedHow => 'Choose \"Pay from a goal\" when you spend it.';

  @override
  String get goalNoPlan => 'No date or monthly amount yet';

  @override
  String goalNoMoney(String amount) {
    return 'Needs $amount a month, but no money is planned for it yet';
  }

  @override
  String goalReadyIn(String month) {
    return 'Ready in $month';
  }

  @override
  String goalTooLate(String month, String date) {
    return 'Ready in $month, but you need it by $date';
  }

  @override
  String goalTooLateShort(String month) {
    return 'Ready in $month, too late';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$amount of $total';
  }

  @override
  String goalShare(String amount) {
    return '$amount this month';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return '$amount this month, but it needs $needed';
  }

  @override
  String get goalAdd => 'Add goal';

  @override
  String get goalEdit => 'Edit goal';

  @override
  String get moveTop => 'Move to the top';

  @override
  String get moveBottom => 'Move to the bottom';

  @override
  String get goalsReordered => 'Order changed';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finished goals',
      one: '1 finished goal',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'The monthly amount ends at $name';
  }

  @override
  String get goalsEmpty => 'What are you saving for?';

  @override
  String get goalsEmptyBody =>
      'A trip, a gift, a rainy day. Put the most important goal first, and the monthly amount is shared out in that order.';

  @override
  String goalsLeaves(String amount, String month) {
    return 'Leaves $amount to spend in $month';
  }

  @override
  String goalsAllSet(String amount) {
    return '$amount set aside this month';
  }

  @override
  String get goalThisMonth => 'this month';

  @override
  String get goalThisMonthDone => 'set aside';

  @override
  String goalNeedsNow(String amount) {
    return 'needs $amount';
  }

  @override
  String get goalsTitle => 'Goals';

  @override
  String get goalsAmountNone => 'Choose how much goes to goals each month.';

  @override
  String get goalsAmountChoose => 'Choose an amount';

  @override
  String get goalsAmountTitle => 'For goals each month';

  @override
  String get goalsAmountBody =>
      'This is a plan. Money only counts as set aside when you say so.';

  @override
  String get goalsAmountLabel => 'Amount a month';

  @override
  String get paceGentle => 'Gentle';

  @override
  String get paceSteady => 'Steady';

  @override
  String get paceStrong => 'Strong';

  @override
  String get paceNote => '10%, 20% or 35% of what your bills leave.';

  @override
  String setAsideAmount(String amount) {
    return 'Set aside $amount';
  }

  @override
  String get setAsideTitle => 'Set aside for goals';

  @override
  String goalsWaiting(String amount) {
    return 'Set aside $amount for goals';
  }

  @override
  String get occasionsTitle => 'Festivals and events';

  @override
  String get occasionAdd => 'Add event';

  @override
  String get occasionEdit => 'Edit event';

  @override
  String get occasionsEmpty => 'Plan a festival or a wedding';

  @override
  String get occasionsEmptyBody => 'One budget with its own list of costs.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finished events',
      one: '1 finished event',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'This event is no longer here.';

  @override
  String get occasionDiwali => 'Diwali';

  @override
  String get occasionEid => 'Eid';

  @override
  String get occasionChristmas => 'Christmas';

  @override
  String get occasionDurgaPuja => 'Durga Puja';

  @override
  String get occasionOnam => 'Onam';

  @override
  String get occasionPongal => 'Pongal';

  @override
  String get occasionWedding => 'Wedding';

  @override
  String get occasionHousewarming => 'Housewarming';

  @override
  String get occasionBirthday => 'Birthday';

  @override
  String get occasionTrip => 'Trip';

  @override
  String get occasionOther => 'Something else';

  @override
  String get occasionWhat => 'What is it?';

  @override
  String get occasionBudget => 'Budget';

  @override
  String get occasionBudgetHidden =>
      'While amounts are hidden, the budget of last time does not come along.';

  @override
  String get occasionStart => 'First day';

  @override
  String get occasionStartMissing => 'Choose the day it begins.';

  @override
  String get occasionEnd => 'Last day';

  @override
  String get occasionCostsPick => 'Costs to begin with';

  @override
  String get occasionCostsPickHint =>
      'Tap one to leave it out. You can add your own later, and amounts too.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count costs come along, as you planned them last time.',
      one: '1 cost comes along, as you planned it last time.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'Keep the name, and you see beside them what you really paid.';

  @override
  String get occasionDateMoves =>
      'Many festivals fall on another day each year, so check the date.';

  @override
  String get occasionOnlyGroups =>
      'This only groups what you spend. It never changes what is left this month.';

  @override
  String get costClothes => 'Clothes';

  @override
  String get costSweets => 'Sweets and snacks';

  @override
  String get costGifts => 'Gifts';

  @override
  String get costLights => 'Lights and decorations';

  @override
  String get costDecorations => 'Decorations';

  @override
  String get costFlowers => 'Flowers';

  @override
  String get costPujaItems => 'Puja items';

  @override
  String get costCrackers => 'Crackers';

  @override
  String get costCleaning => 'Cleaning and painting';

  @override
  String get costHelpers => 'Gifts for house help';

  @override
  String get costTravel => 'Travel';

  @override
  String get costFeast => 'Festive meal';

  @override
  String get costEidi => 'Eidi';

  @override
  String get costCharity => 'Charity';

  @override
  String get costTree => 'Tree and decorations';

  @override
  String get costCake => 'Cake';

  @override
  String get costPandal => 'Puja contribution';

  @override
  String get costEatingOut => 'Eating out';

  @override
  String get costPotAndRice => 'Pot, rice and sugarcane';

  @override
  String get costHall => 'Hall';

  @override
  String get costCatering => 'Food and catering';

  @override
  String get costJewellery => 'Jewellery';

  @override
  String get costPhotos => 'Photos and video';

  @override
  String get costInvitations => 'Invitations';

  @override
  String get costPriest => 'Priest and ceremony';

  @override
  String get costMusic => 'Music';

  @override
  String get costMakeUp => 'Make-up and mehndi';

  @override
  String get costGuestStay => 'Rooms and travel for guests';

  @override
  String get costReturnGifts => 'Return gifts';

  @override
  String get costFurniture => 'Things for the new home';

  @override
  String get costTickets => 'Tickets';

  @override
  String get costStay => 'Hotel or stay';

  @override
  String get costLocalTravel => 'Getting around';

  @override
  String get costSights => 'Things to do';

  @override
  String get costSouvenirs => 'Shopping and souvenirs';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days to go',
      one: 'Tomorrow',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return 'Day $day of $count';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ended $count days ago',
      one: 'Ended yesterday',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'Spent so far';

  @override
  String get occasionSpentAll => 'Spent in all';

  @override
  String occasionOfBudget(String amount) {
    return 'of $amount budget';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'of $amount planned';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$amount spent of $total';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount spent';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'If the rest costs what you planned, $amount of the budget will be free.';
  }

  @override
  String get occasionWillFit =>
      'If the rest costs what you planned, it fits the budget exactly.';

  @override
  String occasionWillOver(String amount) {
    return 'If the rest costs what you planned, it will be $amount over the budget.';
  }

  @override
  String occasionSpare(String amount) {
    return '$amount of the budget is still free';
  }

  @override
  String occasionIsOver(String amount) {
    return '$amount over the budget';
  }

  @override
  String occasionUnder(String amount) {
    return '$amount under the budget';
  }

  @override
  String get occasionExact => 'Exactly the budget';

  @override
  String get occasionPlanned => 'Planned in all';

  @override
  String get occasionStillOpen => 'Still open';

  @override
  String get occasionElsewhere => 'Other expenses';

  @override
  String get occasionElsewhereHint => 'Not for one of the costs above';

  @override
  String get occasionCosts => 'Costs';

  @override
  String get occasionCostAdd => 'Add cost';

  @override
  String get occasionCostNew => 'New cost';

  @override
  String get occasionCostEdit => 'Edit cost';

  @override
  String get occasionCostsNone =>
      'List what you will need, such as clothes or food. Amounts can wait.';

  @override
  String occasionCostSettle(String name) {
    return '$name: nothing more to pay';
  }

  @override
  String occasionCostSpend(String name) {
    return 'Add an expense for $name';
  }

  @override
  String get occasionCostPlan => 'Planned';

  @override
  String get occasionCostNoAmount => 'No amount yet';

  @override
  String occasionCostOpen(String amount) {
    return '$amount still open';
  }

  @override
  String occasionCostOver(String amount) {
    return '$amount more than planned';
  }

  @override
  String occasionCostUnder(String amount) {
    return '$amount less than planned';
  }

  @override
  String get occasionCostExact => 'As planned';

  @override
  String get occasionCostPaid => 'Paid';

  @override
  String get occasionCostNothing => 'Nothing paid';

  @override
  String occasionCostLast(String amount) {
    return '$amount last time';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'Last time you paid $amount for it.';
  }

  @override
  String get occasionCostUseLast => 'Plan the same';

  @override
  String occasionCostSoFar(String amount) {
    return 'Paid so far: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: settled';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: open again';
  }

  @override
  String occasionCostDeleted(String name) {
    return '$name removed. What you paid for it still counts here.';
  }

  @override
  String occasionCostRemoved(String name) {
    return '$name removed';
  }

  @override
  String get occasionExpenses => 'Expenses';

  @override
  String get occasionExpensesNone => 'No expenses yet';

  @override
  String get occasionExpensesNoneBody =>
      'What you add from here is listed here and counts for its cost.';

  @override
  String get occasionPick => 'Choose earlier ones';

  @override
  String get occasionPickTitle => 'Choose expenses';

  @override
  String get occasionPickFor => 'What were they for?';

  @override
  String get occasionPickHint =>
      'You can search for notes, categories and amounts.';

  @override
  String get occasionPickNone =>
      'Every expense belongs to an event already, or there is none yet.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count expenses',
      one: 'Add 1 expense',
      zero: 'Choose expenses',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses added',
      one: '1 expense added',
    );
    return '$_temp0 to $name';
  }

  @override
  String get occasionWhole => 'The event as a whole';

  @override
  String get occasionSaving => 'Saving up';

  @override
  String get occasionSave => 'Save up for it';

  @override
  String get occasionSaveBody =>
      'A goal gets a little each month and can pay for these expenses.';

  @override
  String get occasionGoalNew => 'Make a new goal';

  @override
  String get occasionGoalNone => 'No goal';

  @override
  String get occasionGoalChange => 'Choose another goal';

  @override
  String occasionGoalSet(String goal, String name) {
    return '$goal now saves for $name';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'No goal saves for $name any more';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '$amount is still in the goal $name. You decide on its page what happens with it.';
  }

  @override
  String occasionOver(String name) {
    return 'Is $name over?';
  }

  @override
  String get occasionOverBody => 'Finish it to see what it cost in the end.';

  @override
  String get occasionFinish => 'Finish this event';

  @override
  String get occasionFinishShort => 'Finish';

  @override
  String occasionFinishTitle(String name) {
    return 'Finish $name';
  }

  @override
  String get occasionFinishBody =>
      'It stays here to look at, and helps you plan the next one.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count costs are not settled yet.',
      one: '1 cost is not settled yet.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'Most of it went to';

  @override
  String occasionDone(String name) {
    return '$name: finished';
  }

  @override
  String get occasionReopen => 'Open again';

  @override
  String occasionReopened(String name) {
    return '$name: open again';
  }

  @override
  String get occasionNext => 'Plan the next one';

  @override
  String get occasionDelete => 'Remove this event';

  @override
  String occasionDeleted(String name) {
    return '$name removed. Its expenses are still there.';
  }

  @override
  String occasionForOne(String name) {
    return 'For $name?';
  }

  @override
  String get occasionForAny => 'For an event?';

  @override
  String occasionFor(String name) {
    return 'For $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'For $name: $cost';
  }

  @override
  String get occasionAsk => 'What is it for?';

  @override
  String get occasionNotFor => 'Not for an event';

  @override
  String get goalCover => 'Cover this from a goal';

  @override
  String get goalTarget => 'How much do you need?';

  @override
  String get goalOpening => 'Already saved, if any';

  @override
  String get goalPace => 'How do you want to save?';

  @override
  String get goalByDate => 'By a date';

  @override
  String get goalDate => 'Ready by';

  @override
  String get goalByMonth => 'Each month';

  @override
  String get goalLater => 'Later';

  @override
  String get goalMonthly => 'Amount a month';

  @override
  String get goalRepeat => 'Comes again';

  @override
  String everyMonths(int count) {
    return 'Every $count months';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'That is $amount a month, ready in $month.';
  }

  @override
  String get goalNoBank => 'Spendlight only keeps count. It moves no money.';

  @override
  String get goalInIt => 'In this goal now';

  @override
  String goalHolds(String amount) {
    return '$amount in it now';
  }

  @override
  String get goalSoFar => 'Set aside so far';

  @override
  String goalOf(String amount) {
    return 'of $amount';
  }

  @override
  String get goalAMonth => 'a month';

  @override
  String get goalLess => 'Less each month';

  @override
  String get goalMore => 'More each month';

  @override
  String goalPaceSaved(String amount) {
    return 'Now $amount a month';
  }

  @override
  String goalNeededBy(String date) {
    return 'You need it by $date';
  }

  @override
  String goalGets(String amount) {
    return 'It gets $amount this month';
  }

  @override
  String get goalPausedBody => 'No money is planned for it.';

  @override
  String get goalSpentOn => 'Spent on this';

  @override
  String get goalKept => 'Kept for a bill';

  @override
  String get goalNext => 'Plan the next one';

  @override
  String goalNextFor(String date) {
    return 'A new one, ready by $date';
  }

  @override
  String get goalAddMoney => 'Add money';

  @override
  String get goalTakeOut => 'Take money out';

  @override
  String get goalTakeOutShort => 'Take out';

  @override
  String get goalPause => 'Pause this goal';

  @override
  String get goalResume => 'Resume this goal';

  @override
  String get goalEnd => 'End this goal';

  @override
  String goalEnded(String name) {
    return '$name: ended';
  }

  @override
  String get goalHistory => 'History';

  @override
  String get goalChartNow => 'Now';

  @override
  String get goalSetAside => 'Set aside';

  @override
  String takeOutAmount(String amount) {
    return 'Take out $amount';
  }

  @override
  String saveAmount(String amount) {
    return 'Save $amount';
  }

  @override
  String get goalTakenOut => 'Taken out';

  @override
  String get goalPurchase => 'Purchase';

  @override
  String get goalMoveSpent =>
      'This money is no longer in the goal, or is kept for a bill, so this line has to stay.';

  @override
  String get goalMoveRemoved => 'Removed from the history';

  @override
  String get goalMoneyFreed => 'The money is back in this month';

  @override
  String get goalMoneyAdded => 'Set aside';

  @override
  String goalFree(String amount) {
    return 'Take out the remaining $amount';
  }

  @override
  String get goalNotEnough => 'There is not that much in the goal.';

  @override
  String get goalFrom => 'Take it from';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'Left to spend after this: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return 'Where should the $amount go?';
  }

  @override
  String get goalEndMonth => 'Back into this month';

  @override
  String goalEndOther(String name) {
    return 'To $name';
  }

  @override
  String get goalEndKeep => 'Keep it saved';

  @override
  String get needs => 'Needs';

  @override
  String get wants => 'Wants';

  @override
  String get savings => 'Savings';

  @override
  String budgetTitle(String month) {
    return '$month\'s limits';
  }

  @override
  String get budgetChange => 'Change limits';

  @override
  String get budgetSet => 'Set limits';

  @override
  String get budgetCategory => 'Limit a category';

  @override
  String get budgetBody =>
      'Limits are a guide. They are shown in Plan and never change what is left to spend.';

  @override
  String get budgetFromMine => 'From last month';

  @override
  String get budgetNoLimits => 'No limits';

  @override
  String budgetNeedsLow(String amount) {
    return 'Your bills for needs alone are $amount, which is more than this.';
  }

  @override
  String get budgetSavingsNote =>
      'Savings is the same amount as the one for goals each month.';

  @override
  String get budgetLimit => 'Limit a month';

  @override
  String get budgetRemove => 'Remove this limit';

  @override
  String percentOfPay(int percent) {
    return '$percent% of your salary';
  }

  @override
  String get payFrom => 'Pay from';

  @override
  String get payFromMonth => 'This month\'s money';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'The goal pays $goal. The other $rest comes from this month.';
  }

  @override
  String get goalPaysOnce =>
      'Only for this month. Copies are paid from the month again.';

  @override
  String fromGoal(String amount) {
    return '$amount from a goal';
  }

  @override
  String paidFromGoals(String amount) {
    return 'Goals paid another $amount. That was counted when it was set aside.';
  }

  @override
  String leftToGoal(String name) {
    return 'Put it into $name';
  }

  @override
  String get incomeFor => 'Where should it go?';

  @override
  String get incomeForMonth => 'This month';

  @override
  String balanceWithGoals(String amount) {
    return 'This includes the $amount I have for goals';
  }

  @override
  String get everyYear => 'Every year';

  @override
  String get everyTwoYears => 'Every 2 years';

  @override
  String goalNeedsMonthly(String amount) {
    return 'Needs $amount a month';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'That is $amount a month. After saving, choose how much goes to goals each month to see when it is ready.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'That is $amount a month, but the goals above it use up the monthly amount.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'That is $amount a month. With the amount you have for goals now, it is ready in $month.';
  }

  @override
  String get goalsNoSalary =>
      'Goals wait for this month\'s salary. It is missing or marked as late.';

  @override
  String get goalsNothingLeft =>
      'Bills take everything this month, so nothing is left for goals.';

  @override
  String goalsLittleLeft(String amount) {
    return 'After bills, only $amount is left for goals this month.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, still to pay';
  }

  @override
  String get goalGone => 'This goal is no longer here.';

  @override
  String get goalNextBody =>
      'This goal ends, and a new one starts for the next time.';

  @override
  String goalNextBodyDate(String date) {
    return 'This goal ends, and a new one starts for $date.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'The $amount still in it moves along.';
  }

  @override
  String get goalNextGo => 'Start it';

  @override
  String get goalNextDone => 'The next one has started';

  @override
  String get paceNeeded => 'What your goals need';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount goes back into $goal, because that paid for it. What is left to spend stays the same.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount goes back into $goal, because that paid for it first. Only the rest lowers this month\'s spending.';
  }

  @override
  String intoGoal(String amount) {
    return '$amount into a goal';
  }

  @override
  String get debtLent => 'Lent';

  @override
  String get debtGotBack => 'Got back';

  @override
  String get debtBorrowed => 'Borrowed';

  @override
  String get debtPaidBack => 'Paid back';

  @override
  String get debtFromBefore => 'from before';

  @override
  String get debtToGetBack => 'You get back';

  @override
  String get debtToPayBack => 'You owe';

  @override
  String debtGetBackAmount(String amount) {
    return 'You get back $amount';
  }

  @override
  String debtOweAmount(String amount) {
    return 'You owe $amount';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name owes you';
  }

  @override
  String debtYouOwe(String name) {
    return 'You owe $name';
  }

  @override
  String get debtAllSettled => 'Nothing is open';

  @override
  String get debtSettled => 'Settled';

  @override
  String get debtEmptyTitle => 'Nothing lent, nothing borrowed';

  @override
  String get debtEmptyBody =>
      'Write down what you lend to a friend, or borrow from one. You only type a name. Spendlight never looks at your contacts.';

  @override
  String get debtRule =>
      'Money you lend is taken from what is left to spend, but it is not spending. When you get it back, it is there again.';

  @override
  String get debtRuleBorrowed =>
      'Money you borrow is added to what is left to spend, but it is not income. When you pay it back, it leaves again.';

  @override
  String get debtPersonGone => 'This person is no longer in your list.';

  @override
  String debtAllBack(String amount) {
    return 'Got back all $amount';
  }

  @override
  String debtAllPaid(String amount) {
    return 'Paid back all $amount';
  }

  @override
  String debtSettledWith(String name) {
    return 'Settled with $name';
  }

  @override
  String get debtCopy => 'Copy a message';

  @override
  String get debtCopied => 'Copied. Paste it in any chat.';

  @override
  String debtMessage(String amount) {
    return 'You owe me $amount';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'You owe me $amount for $reason';
  }

  @override
  String get debtRename => 'Change the name';

  @override
  String get debtRemovePerson => 'Take out of the list';

  @override
  String debtPersonRemoved(String name) {
    return '$name is no longer in the list';
  }

  @override
  String debtNotSettled(String name) {
    return 'Something is open again, so $name stays in the list.';
  }

  @override
  String get debtNameTaken => 'Somebody else has this name already';

  @override
  String get debtNameHelper => 'Just type it. Your contacts are never read.';

  @override
  String get debtNote => 'What for?';

  @override
  String get debtWhat => 'What happened';

  @override
  String get debtBefore => 'From before';

  @override
  String get debtBeforeHint =>
      'It was owed already, so what is left this month stays the same.';

  @override
  String debtLentHint(String amount) {
    return '$amount less is left to spend until you get it back. It is not spending.';
  }

  @override
  String debtGotBackHint(String amount) {
    return '$amount more is left to spend. It was yours before, so it is not income.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return '$amount more is left to spend until you pay it back. It is not income.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return '$amount less is left to spend. You only had it for a while, so it is not spending.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return '$name then owes you $amount.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'You then owe $name $amount.';
  }

  @override
  String debtThenSettled(String name) {
    return 'Nothing is open with $name then.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': '$amount lent to $name',
      'gotBack': '$amount back from $name',
      'borrowed': '$amount borrowed from $name',
      'other': '$amount paid back to $name',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'Split a bill';

  @override
  String get splitYourShare => 'Your share';

  @override
  String get splitWhole => 'The whole bill';

  @override
  String get splitIPaid => 'I paid';

  @override
  String get splitSomeonePaid => 'A friend paid';

  @override
  String get splitWhoPaid => 'Who paid?';

  @override
  String get splitName => 'Name of a friend';

  @override
  String get splitAdd => 'Add this name';

  @override
  String splitTakeOut(String name) {
    return 'Take out $name';
  }

  @override
  String get splitEqual => 'Equal parts';

  @override
  String get splitOwn => 'Own amounts';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'You are one of them';

  @override
  String get splitFewer => 'One person less';

  @override
  String get splitMore => 'One person more';

  @override
  String get splitYourPart => 'Your part';

  @override
  String splitLentHint(String own, String lent) {
    return 'Only your $own is spending. The other $lent is lent, and is there again when they pay you back.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'Your $own is spending, and you owe it to $name. What is left goes down when you pay it back.';
  }

  @override
  String get splitNeedsName => 'Add who shares the bill with you.';

  @override
  String get splitNeedsPayer => 'Enter who paid.';

  @override
  String get splitTooMuch =>
      'The parts of the others are too large. Nothing of the bill is left for you.';

  @override
  String get splitTooSmall => 'This bill is too small to split.';

  @override
  String get splitStop => 'Do not split';

  @override
  String get splitOnlyLend => 'Only lend or borrow';

  @override
  String splitPaidFor(String names) {
    return 'You paid for $names';
  }

  @override
  String splitPaidBy(String name) {
    return '$name paid';
  }

  @override
  String splitShares(String own, String lent) {
    return 'Your share $own, lent $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. $amount lent.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. You owe $name $amount.';
  }

  @override
  String get splitDeleted => 'Expense deleted, and what was owed for it';

  @override
  String get splitDeletedPaid =>
      'Expense deleted. What was paid back for it is still under “Lent and borrowed”.';

  @override
  String get splitMoneyBack =>
      'For a refund of your own share. It lowers your spending. When a friend pays you back, tap their name under “Lent and borrowed” instead.';

  @override
  String incomeInGoal(String goal) {
    return 'This was set aside for $goal. If you change or delete it, the goal changes too.';
  }

  @override
  String get importGoalShort =>
      'Together with what is here now, a goal would have paid more than it holds. Nothing was imported.';

  @override
  String get goalVeryLong => 'At this pace it takes more than 50 years.';

  @override
  String get reminders => 'Bill reminders';

  @override
  String get remindersTurnOn => 'Remind me of bills';

  @override
  String get remindersHint =>
      'Your phone shows them, also while Spendlight is locked.';

  @override
  String get remindersOffTitle => 'No bill slips by';

  @override
  String get remindersOffBody =>
      'Get a reminder the day before one is due, or whenever suits you.';

  @override
  String get remindersBlocked =>
      'Your phone does not let Spendlight show notifications, so reminders cannot arrive.';

  @override
  String get remindersStopped =>
      'Your phone stops Spendlight in the background, so reminders will not arrive.';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get reminderNone => 'No bills to remind you of right now.';

  @override
  String reminderNext(String date, String time) {
    return 'Next reminder: $date, around $time';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills have no due day, so they get no reminder',
      one: '1 bill has no due day, so it gets no reminder',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'How long before the due day';

  @override
  String get onTheDay => 'On the day';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return 'Around $time';
  }

  @override
  String get remindersTimeHint =>
      'To save battery, your phone may show it a little later.';

  @override
  String get remindersNewMonth => 'Also remind me to set up a new month';

  @override
  String get remindersShow => 'What a reminder shows';

  @override
  String get remindersCount => 'Only how many bills';

  @override
  String get remindersNames => 'Their names';

  @override
  String get remindersAmounts => 'Names and amounts';

  @override
  String get remindersCountNote =>
      'To show this while Spendlight is locked, your phone keeps the number of bills and their dates outside the encrypted data.';

  @override
  String get remindersAppHides =>
      '\"Hide amounts\" is on under Settings, so reminders show only the names.';

  @override
  String get remindersNamesNote =>
      'To show this while Spendlight is locked, your phone keeps it outside the encrypted data. Other people may see it on your screen.';

  @override
  String get remindersMissing => 'Reminders not arriving?';

  @override
  String get remindersMissingBody =>
      'Some phones stop apps that are not in use, which also stops reminders. In the settings of your phone, let Spendlight start by itself and use the battery without limits. Reminders also need you to open Spendlight at least once every two months.';

  @override
  String get reminderTest => 'Send a test reminder';

  @override
  String get reminderTestTitle => 'Test reminder';

  @override
  String get reminderTestBody => 'Bill reminders can reach you.';

  @override
  String get reminderTestSent =>
      'Close Spendlight now. The test arrives in a minute or two.';

  @override
  String get reminderHidden => 'You have a reminder';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0 due $date';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$count bills due from $first to $last';
  }

  @override
  String get reminderOpen => 'Open Spendlight for the details.';

  @override
  String reminderMore(int count) {
    return '$count more';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count are paid automatically. Keep enough money in your account.',
      one: '1 is paid automatically. Keep enough money in your account.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month is ready to be set up.';
  }

  @override
  String get reminderSetUpBody => 'Copy your bills from last month.';

  @override
  String get reminderLast => 'Open Spendlight to keep getting reminders';

  @override
  String get reminderLastBody =>
      'The bills of the coming months are not planned yet.';

  @override
  String get remindersOffer => 'Get a reminder before bills are due?';

  @override
  String get remindersChoose => 'Choose reminders';

  @override
  String get remindersNo => 'No thanks';

  @override
  String wasDue(String date) {
    return 'Was due $date';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderToPay => 'Remind me to pay';

  @override
  String get reminderPaidAutomatically => 'Paid automatically';

  @override
  String get reminderOff => 'No reminder';

  @override
  String get reminderAutomaticHint =>
      'For UPI AutoPay, EMIs and standing orders. You are reminded a day or more before, to have enough money in the account. Mark it as paid yourself.';

  @override
  String get noCategory => 'No category';

  @override
  String get insightsHidden => 'Charts are hidden together with your amounts.';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String insightsNothing(String month) {
    return 'Nothing entered for $month.';
  }

  @override
  String insightsSoFar(String month) {
    return 'Bills and spending, $month so far';
  }

  @override
  String insightsWhole(String month) {
    return 'Bills and spending, $month';
  }

  @override
  String get insightsAsTables => 'Show as tables';

  @override
  String get insightsAsCharts => 'Show as charts';

  @override
  String insightsGoals(String amount) {
    return 'Goals paid another $amount, which is not in here.';
  }

  @override
  String get insightsUntracked => 'From your balance check';

  @override
  String get insightsNegative => 'More came back than was spent';

  @override
  String get paceNoUntracked =>
      'Spending you did not log is not included either.';

  @override
  String get paceNoGoals => 'What goals paid is not included.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'So far: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'First $count days of $month',
      one: 'First day of $month',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'You started partway through $month, so there is nothing fair to compare with yet.';
  }

  @override
  String get insightsTrend => 'Six months';

  @override
  String get insightsGroups => 'Needs, wants and savings';

  @override
  String get insightsTables => 'Show tables instead of charts';

  @override
  String get stateEmpty => 'nothing saved';

  @override
  String get stateSoFar => 'so far';

  @override
  String get stateNotSetUp => 'bills not added';

  @override
  String statePartway(String date) {
    return 'from $date';
  }

  @override
  String get stateNothingLogged => 'no spending logged';

  @override
  String openMonth(String month) {
    return 'Open $month';
  }

  @override
  String get dueDayShort => 'Due day';

  @override
  String get trendOutline => 'An outline is a month that is not complete.';

  @override
  String get trendGroups =>
      'Categories count as needs or wants the way they are set now.';

  @override
  String chartMore(int count) {
    return '$count more';
  }

  @override
  String get yearReview => 'Year in review';

  @override
  String get yearReviewHint =>
      'A whole year on one page, which you can save as a PDF';

  @override
  String get yearPrevious => 'Previous year';

  @override
  String get yearNext => 'Next year';

  @override
  String get yearCost => 'Bills and spending';

  @override
  String get yearCostSoFar => 'Bills and spending so far';

  @override
  String yearEmptyTitle(String year) {
    return 'Nothing to show for $year yet';
  }

  @override
  String get yearEmptyBody =>
      'Once a month of this year has bills or spending, it is added up here.';

  @override
  String get yearMoneyIn => 'Money in';

  @override
  String get yearSetAside => 'Set aside';

  @override
  String get yearTakenOut => 'Taken back out of goals';

  @override
  String get yearLeft => 'Left over';

  @override
  String get yearLeftSoFar => 'Left so far';

  @override
  String get yearShort => 'More than came in';

  @override
  String get yearCarry =>
      'What one month passed on to the next is counted only once.';

  @override
  String yearBroughtIn(String amount) {
    return '$amount of the money in was left over from before.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'The money in is $amount lower, because that was overspent before.';
  }

  @override
  String yearUntracked(String amount) {
    return '$amount of the spending was not logged. Balance checks found it.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months are not counted, because their bills were not added.',
      one: '$months is not counted, because its bills were not added.',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months are not complete, because not all spending was logged.',
      one: '$months is not complete, because not all spending was logged.',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'Month by month';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'Most expensive month: $month with $amount.';
  }

  @override
  String get yearCategories => 'Where it went';

  @override
  String get yearExpenses => 'Biggest single expenses';

  @override
  String get yearExpensesHint => 'Bills are not in this list.';

  @override
  String yearCompared(String year) {
    return 'Compared with $year';
  }

  @override
  String yearComparedMonths(String months) {
    return 'Only the months that are complete in both years: $months.';
  }

  @override
  String get yearNotCompared =>
      'Not yet possible in a fair way. It needs three months that are complete in both years.';

  @override
  String yearWas(String now, String before) {
    return '$now, was $before';
  }

  @override
  String get yearSame => 'No change';

  @override
  String get yearDearer => 'Bills that went up';

  @override
  String get yearDearerHint =>
      'Only bills with a fixed price. Those that change every time are left out.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$now since $month, was $before';
  }

  @override
  String get yearGoals => 'Goals that got all their money';

  @override
  String get yearTotal => 'Total';

  @override
  String get yearPdf => 'Save as PDF';

  @override
  String get yearPdfHint => 'To print or to keep, in light colours';

  @override
  String yearPdfPage(int page, int count) {
    return 'Page $page of $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'Bills not paid yet, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount not paid yet';
  }

  @override
  String get chartNotLogged => 'Not logged';

  @override
  String get chartEveryday => 'Everyday spending';

  @override
  String get chartNoBills => 'Bills not included';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'First $count days',
      one: 'First day',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'All $count days: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month had $amount.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month had $amount in $count days.';
  }

  @override
  String chartPlanned(String amount) {
    return '$amount planned';
  }

  @override
  String chartPlannedMore(String amount) {
    return '$amount more planned';
  }

  @override
  String get chartFree => 'Free';

  @override
  String get remindersOnBlocked => 'On, but blocked by your phone';

  @override
  String get homeWidget => 'Widgets';

  @override
  String get homeWidgetAmountsOn => 'Shows amounts';

  @override
  String get homeWidgetAmountsOff => 'Amounts hidden';

  @override
  String get homeWidgetLater => 'Open Spendlight';

  @override
  String get homeWidgetHidden => 'Amounts are hidden';

  @override
  String get homeWidgetAdd => 'Add to home screen';

  @override
  String get homeWidgetIsThere =>
      'It is on your home screen. Hold it there to change its size.';

  @override
  String get homeWidgetByHand =>
      'To add it, hold an empty place on your home screen, choose Widgets, and then Spendlight.';

  @override
  String get homeWidgetShow => 'Show amounts';

  @override
  String get homeWidgetShowHint =>
      'Amounts and names, also while Spendlight is locked';

  @override
  String get homeWidgetHiddenNote =>
      'Without amounts, widgets show dots instead, and no names.';

  @override
  String get homeWidgetWarning =>
      'With amounts on, anybody who sees your home screen sees them, also while Spendlight is locked. They are then kept outside your encrypted data.';

  @override
  String get homeWidgetAppHides =>
      '\"Hide amounts\" is on under Settings, so the widget hides them as well.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'Shares dates';

  @override
  String get eventCounterOff => 'Shares nothing';

  @override
  String get eventCounterDates => 'Share dates';

  @override
  String get eventCounterDatesHint =>
      'Bills, loans and goals, and budgets for its events';

  @override
  String get eventCounterAmounts => 'With amounts';

  @override
  String get eventCounterAmountsHint => 'What is due, planned and spent';

  @override
  String get eventCounterSees =>
      'Event Counter then sees the name of each bill, loan and goal, and the day it is due, ends or should be ready. It also sees the names of budgets you made here for its events.';

  @override
  String get eventCounterWarning =>
      'It can show all this without the PIN of Spendlight. It is then kept in a small file outside your encrypted data.';

  @override
  String get eventCounterForms =>
      'Also with sharing off, Event Counter can open a form here that is filled in with a name and a day. Nothing is saved until you tap Save, and it is not told what you do.';

  @override
  String get eventCounterAppHides =>
      '\"Hide amounts\" is on under Settings, so Event Counter sees none.';

  @override
  String get quickAddMore => 'More ways to add an expense';

  @override
  String get quickAddIcon => 'From the app icon';

  @override
  String get quickAddIconHint =>
      'Hold the Spendlight icon and choose \"Add expense\".';

  @override
  String get quickAddTile => 'From the quick settings';

  @override
  String get quickAddTileHint =>
      'Pull down the quick settings of your phone, edit the tiles, and add \"Add expense\".';

  @override
  String get quickAddLock => 'Your PIN still comes first';

  @override
  String get quickAddLockHint =>
      'If Spendlight is locked, unlock it and the page for the expense opens.';

  @override
  String insightsNoSpending(String month) {
    return 'No bills or spending in $month.';
  }

  @override
  String backToMonth(String month) {
    return 'Back to $month';
  }

  @override
  String get welcomeGoogle => 'Keeps an encrypted backup of your money';

  @override
  String get haveBackupFile => 'I have a backup file';

  @override
  String get safeNone => 'No backup yet';

  @override
  String get goalGiveMore => 'Give more';

  @override
  String get safeBody =>
      'If this phone is lost, everything on it is gone. A backup brings it back.';

  @override
  String get safeGoogle => 'Back up with Google';

  @override
  String get shortcutSplit => 'Split';

  @override
  String get shortcutEvents => 'Events';

  @override
  String get tabBills => 'Bills';

  @override
  String get tabActivity => 'Activity';

  @override
  String get activityEmptyTitle => 'Nothing here yet';

  @override
  String get activityEmptyBody =>
      'Expenses, paid bills, money for goals, and money lent or borrowed appear here, from all months.';

  @override
  String get billPaid => 'Paid bill';

  @override
  String billFor(String month) {
    return 'Bill for $month';
  }

  @override
  String moveItem(String name) {
    return 'Move $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: now $position of $count';
  }

  @override
  String get tabs => 'Tabs';

  @override
  String get tabsShown => 'At the bottom';

  @override
  String get tabsRoom => 'Home, and up to three more';

  @override
  String get tabsMonthHint => 'Always comes first';

  @override
  String get tabsBillsHint => 'Rent, EMIs and other bills that come again';

  @override
  String tabsRemove(String name) {
    return 'Take $name out';
  }

  @override
  String tabsAdd(String name) {
    return 'Add $name';
  }

  @override
  String get tabsOthers => 'Not at the bottom';

  @override
  String get tabsOthersHint => 'You can still open these from Settings.';

  @override
  String get tabsFull =>
      'Three fit beside Home. Take one out to add another. You can always open these from Settings.';

  @override
  String get layoutUsual => 'Back to the usual layout';

  @override
  String get layoutReset => 'The usual layout is back';

  @override
  String get layoutIsUsual => 'The usual layout';

  @override
  String get layoutIsOwn => 'Your own layout';

  @override
  String get monthLayout => 'Home page';

  @override
  String get arrangePage => 'Arrange this page';

  @override
  String get sectionTop => 'Left to spend, and anything to decide';

  @override
  String get sectionTopHint => 'Always at the top';

  @override
  String get sectionGoals => 'Money for goals';

  @override
  String get sectionGoalsHint =>
      'Shows while this month\'s part is not set aside';

  @override
  String get sectionBillsHint => 'The next bills to pay';

  @override
  String get sectionLimits => 'Limits';

  @override
  String get sectionLimitsHint => 'What you used of each limit';

  @override
  String get sectionSpendingHint => 'What you logged this month';

  @override
  String get limitsNone => 'No limits yet.';

  @override
  String showAll(int count) {
    return 'Show all $count';
  }

  @override
  String get seeAllActivity => 'See all activity';

  @override
  String get quickEntry => 'Adding expenses';

  @override
  String get quickEntrySaving => 'To save an expense';

  @override
  String get quickEntryTap => 'Tap a category';

  @override
  String get quickEntryButton => 'Use a Save button';

  @override
  String get quickEntryColumns => 'How many side by side';

  @override
  String get quickEntryTwoFit =>
      'With your text size, two categories fit side by side.';

  @override
  String get quickEntryOrder => 'Change their order';

  @override
  String get quickEntryFields => 'Fields';

  @override
  String get quickEntryFieldsHint =>
      'A hidden field is behind the three dots, and shows by itself when it matters.';

  @override
  String get date => 'Date';

  @override
  String get payFromGoal => 'Pay from a goal';

  @override
  String get quickEntryHand => 'One hand';

  @override
  String get leftHanded => 'For the left hand';

  @override
  String get leftHandedHint => 'Puts + and the erase key on the left';

  @override
  String get more => 'More';

  @override
  String get pickCategory => 'Choose a category';

  @override
  String amountLeft(String amount) {
    return '$amount left';
  }

  @override
  String leftBefore(String amount) {
    return '$amount left before this';
  }

  @override
  String get typeAmount => 'Type an amount, then tap a category';

  @override
  String get newCategory => 'New';

  @override
  String paidFrom(String goal) {
    return 'Paid from $goal';
  }

  @override
  String get goalPaysAll => 'The goal pays all of it.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, and $rest from this month';
  }

  @override
  String cardAdds(String amount) {
    return 'Adds $amount';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count side by side',
      one: '1 side by side',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'Your months';

  @override
  String get settingsLook => 'Look and layout';

  @override
  String get settingsPrivacy => 'Privacy and data';

  @override
  String get look => 'Theme and colours';

  @override
  String get themeBlackHint =>
      'In the dark, the page is fully black. This saves battery on some screens.';

  @override
  String get strongText => 'Stronger text';

  @override
  String get strongTextHint => 'Makes small grey text easier to read';

  @override
  String get accent => 'Buttons and selections';

  @override
  String get backgrounds => 'Background';

  @override
  String get backgroundsBlack =>
      'With true black, the page stays black in the dark. This colours sheets and lines.';

  @override
  String get colourOwn => 'Your own';

  @override
  String get coloursOriginal => 'Back to the original colours';

  @override
  String get coloursChanged => 'Colours changed';

  @override
  String get colourInk => 'Blue';

  @override
  String get colourTeal => 'Teal';

  @override
  String get colourViolet => 'Violet';

  @override
  String get colourPlum => 'Plum';

  @override
  String get colourLeaf => 'Leaf';

  @override
  String get colourSlate => 'Slate';

  @override
  String get colourLamplight => 'Cool blue';

  @override
  String get colourGrey => 'Grey';

  @override
  String get colourSea => 'Sea';

  @override
  String get colourSage => 'Sage';

  @override
  String get colourLilac => 'Lilac';

  @override
  String get colourRose => 'Rose';

  @override
  String get hueBrown => 'Brown';

  @override
  String get hueOlive => 'Olive';

  @override
  String get huePink => 'Pink';

  @override
  String get hueRed => 'Red';

  @override
  String get hueOrange => 'Orange';

  @override
  String get hueYellow => 'Yellow';

  @override
  String get hueLime => 'Lime';

  @override
  String get hueGreen => 'Green';

  @override
  String get hueTeal => 'Teal';

  @override
  String get hueSky => 'Sky blue';

  @override
  String get hueBlue => 'Blue';

  @override
  String get hueViolet => 'Violet';

  @override
  String get huePurple => 'Purple';

  @override
  String hueGreyish(String name) {
    return 'Greyish $name';
  }

  @override
  String colourHue(String name) {
    return 'Colour: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'Strength: $percent%';
  }

  @override
  String get colourCode => 'Colour code';

  @override
  String get colourCodeHint => 'If you have one, such as 2F6B5E';

  @override
  String get colourCodeWrong => 'Use 6 letters and numbers, such as 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'Shown as $light in light and $dark in dark, so that everything can be read.';
  }

  @override
  String get colourLikeAvailable =>
      'That is too close to the colour for money you still have. Using the nearest one that works.';

  @override
  String get colourLikeOver =>
      'That is too close to the colour for going over. Using the nearest one that works.';

  @override
  String get colourPreview => 'Example of how the app will look';

  @override
  String get colourExample => 'This is how text and buttons look.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'Shown as $light in light and $dark in dark. A page is always very light or very dark.';
  }

  @override
  String get cloud => 'Google backup';

  @override
  String get cloudBody =>
      'A copy in the cloud, so that a new phone can get everything back.';

  @override
  String get cloudOff => 'Off';

  @override
  String get cloudNotHere => 'Not set up in this build of the app';

  @override
  String get cloudIntro =>
      'Keeps an encrypted copy of everything in Google\'s cloud. A new phone gets it back with your Google account and a backup PIN or password.';

  @override
  String get cloudIntroLockTitle => 'Encrypted on this phone';

  @override
  String get cloudIntroLock =>
      'Your names, amounts and notes leave this phone only encrypted. With a password, not even the people who run this backup can open them. With a PIN they could.';

  @override
  String get cloudIntroSeenTitle => 'What can be seen';

  @override
  String get cloudIntroSeen =>
      'They can see your Google name, picture and email address, when you sign in and back up, and how large a backup is.';

  @override
  String get cloudIntroLostTitle => 'Remember what you choose';

  @override
  String get cloudIntroLost =>
      'A new phone needs it to open your backup. Nobody can recover a forgotten password. A forgotten PIN can be replaced after 3 days.';

  @override
  String get cloudIntroRestore =>
      'Sign in with the Google account you used for the backup. You will see what is in it before anything changes.';

  @override
  String get cloudSignIn => 'Continue with Google';

  @override
  String get cloudSignInAgain => 'Sign in again';

  @override
  String get cloudNobody => 'Signing in was not finished. Try again.';

  @override
  String get cloudOtherAccount => 'Use another account';

  @override
  String get cloudNone => 'There is no backup for this Google account.';

  @override
  String get cloudChoose => 'Choose a backup password';

  @override
  String get cloudChooseBody =>
      'You need it on a new phone. Write it down and keep it somewhere safe. Nobody can recover it.';

  @override
  String get cloudPassword => 'Backup password';

  @override
  String get cloudPasswordWeak =>
      'Use at least 10 characters, 5 of them different, and not only numbers';

  @override
  String get cloudStart => 'Turn on backup';

  @override
  String get cloudEnter => 'Enter your backup password';

  @override
  String get cloudEnterBody =>
      'The one you chose when you turned the backup on, or the latest one if you have changed it since.';

  @override
  String get cloudUnlock => 'Continue';

  @override
  String get cloudWrong => 'That is not the right backup password.';

  @override
  String get cloudForgot => 'I forgot the password';

  @override
  String get cloudForgotBody =>
      'The backup in the cloud cannot be opened without its password. You can delete it and start a new one. If another phone still has the backup turned on, choose a new password there instead.';

  @override
  String get cloudNow => 'Back up now';

  @override
  String get cloudSaving => 'Backing up';

  @override
  String get cloudNever => 'No backup yet';

  @override
  String get cloudLastTitle => 'Last backup';

  @override
  String get cloudUnchanged => 'Nothing has changed since then.';

  @override
  String get cloudEvery => 'Back up by itself';

  @override
  String get cloudEveryBody =>
      'While you use the app, and only when something has changed.';

  @override
  String get cloudEveryDay => 'Every day';

  @override
  String get cloudEveryWeek => 'Every week';

  @override
  String get cloudEveryNever => 'Never';

  @override
  String get cloudCopies => 'Backups';

  @override
  String get cloudCopiesBody =>
      'Tap one to open it and see what is in it. Nothing changes until you choose Restore.';

  @override
  String get cloudCopiesNone => 'There are no backups yet.';

  @override
  String get cloudCopyGone =>
      'A newer backup has taken its place. Choose again.';

  @override
  String get cloudCopyDamaged =>
      'This backup could not be opened. Choose another one.';

  @override
  String get cloudChange => 'Change the backup password';

  @override
  String get cloudNewPassword => 'New password';

  @override
  String get cloudChanged => 'Backup password changed';

  @override
  String get cloudChangeOpens =>
      'All your backups then open with the new one, and no longer with the old one.';

  @override
  String get cloudChangeKnown =>
      'If somebody else knows the old one, delete the cloud backup and start a new one instead.';

  @override
  String get cloudTurnOff => 'Turn off on this phone';

  @override
  String get cloudTurnOffBody =>
      'This phone makes no more backups. What is in the cloud stays, and you can turn it on again with your backup PIN or password.';

  @override
  String get cloudDelete => 'Delete the cloud backup';

  @override
  String get cloudDeleteBody =>
      'This deletes every backup of this Google account from the cloud, for all your phones. What is on this phone stays. Google asks you to sign in once more first.';

  @override
  String get cloudDeleted => 'Cloud backup deleted';

  @override
  String get cloudNeedsYou => 'Your backup needs your attention';

  @override
  String get cloudLastToday => 'Last backup today';

  @override
  String get cloudShrunk =>
      'This phone has far fewer records than your last backup, so it was not backed up. If something is missing, open an earlier backup. If this is right, back up as it is.';

  @override
  String get cloudShrunkGo => 'Back up as it is';

  @override
  String get cloudOtherPhone =>
      'The latest backup is not from this phone. Open it to restore it here, or keep what is on this phone and back that up. They cannot be combined.';

  @override
  String get cloudOtherPhoneGo => 'Keep what is on this phone';

  @override
  String get cloudGone =>
      'The backup was deleted, or started again on another phone. Nothing is being backed up from this phone.';

  @override
  String get cloudGoneGo => 'Set it up again';

  @override
  String get cloudOffline => 'No connection. Check the internet and try again.';

  @override
  String get cloudAsksAgain =>
      'Google asks you to sign in again before the next backup.';

  @override
  String get cloudBusy =>
      'The backup service has reached its limit for now. Everything on this phone is safe. Try again tomorrow.';

  @override
  String get cloudChangedElsewhere =>
      'Another phone used the backup at the same moment. Try again.';

  @override
  String get cloudRefused =>
      'Google does not accept this version of the app for backups. Everything on this phone is safe.';

  @override
  String get cloudTemporary =>
      'Google has a problem right now. Try again later.';

  @override
  String get cloudTooLarge =>
      'This is too large for the cloud backup. Save a backup file instead.';

  @override
  String get cloudHasOlder =>
      'This Google account already has backups. Open one to restore it here, or keep what is on this phone and back that up. They cannot be combined.';

  @override
  String get cloudNoSignIn =>
      'Google could not sign you in. Check the internet and that this phone has a Google account, then try again.';

  @override
  String get cloudUnsurePassword =>
      'The connection broke at a bad moment. The old or the new password may count now. Change it once more, and only then write it down.';

  @override
  String get cloudWrongAccount =>
      'That is another Google account. To change it, turn off the backup on this phone first.';

  @override
  String get cloudFailed => 'That did not work. Try again.';

  @override
  String get cloudSeeWhat => 'See what to do';

  @override
  String cloudLastWhen(String moment) {
    return 'Last backup: $moment';
  }

  @override
  String momentToday(String time) {
    return 'Today, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get fromGoogle => 'Get it from Google';

  @override
  String get eraseFilesStay =>
      'Backup files you have saved stay where they are.';

  @override
  String get eraseCloudStays =>
      'Your backups in the cloud stay, and so do backup files. To delete the cloud backup too, do that first under Backup and files.';

  @override
  String cloudLast(String date) {
    return 'Last backup $date';
  }

  @override
  String get about => 'About Spendlight';

  @override
  String get aboutBody =>
      'A private monthly money planner. Free and open source, with no ads, no tracking and no account needed.';

  @override
  String get aboutAdvice =>
      'Spendlight helps you keep track. It does not give financial advice.';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutPrivacyHint => 'What is kept where, and who can see it';

  @override
  String get aboutSource => 'Source code';

  @override
  String get aboutSourceHint =>
      'Anyone may read, use and improve it (MIT licence)';

  @override
  String get aboutProblem => 'Report a problem or an idea';

  @override
  String get aboutProblemHint =>
      'Everyone can read what you write there. Leave out your amounts.';

  @override
  String get aboutSecurity => 'Report a security problem';

  @override
  String get aboutLicences => 'Licences of what it is built with';

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get opensBrowser => 'Opens the browser';

  @override
  String get language => 'Language';

  @override
  String get languageIntro =>
      'The app speaks the language you choose, also on the lock screen, in reminders and on the home screen. What you typed yourself stays as it is.';

  @override
  String get languageIsNew =>
      'The translations are new, and no native speaker has checked them yet. Some words may sound odd or be wrong. Dates and amounts follow the region of your phone.';

  @override
  String get languageReport => 'Report a wrong word';

  @override
  String get setAsideNow => 'Set aside';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'Show that it is you';

  @override
  String get deviceAuthHint => 'With your fingerprint, face or screen lock';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get amountHidden => 'Amount hidden';

  @override
  String get suggestionNo => 'No';

  @override
  String get suggestionStop => 'Stop these';

  @override
  String get suggestionStopLabel => 'Stop suggestions like this one';

  @override
  String get pinAgain => 'You can enter your PIN again now';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconCar => 'Car';

  @override
  String get iconFuel => 'Fuel';

  @override
  String get iconTravel => 'Travel';

  @override
  String get iconClothes => 'Clothes';

  @override
  String get iconPhone => 'Phone';

  @override
  String get iconFitness => 'Fitness';

  @override
  String get iconEducation => 'Education';

  @override
  String get iconChildren => 'Children';

  @override
  String get iconPets => 'Pets';

  @override
  String get iconGiving => 'Giving';

  @override
  String get iconGames => 'Games';

  @override
  String get iconSubscriptions => 'Subscriptions';

  @override
  String get iconWork => 'Work';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get suggestionsIntro =>
      'Worked out on this phone from what you entered. No amount is saved or changed until you tap.';

  @override
  String get suggestionsOnPhone => 'Worked out on this phone';

  @override
  String get suggestionsAllOn => 'All on';

  @override
  String get suggestionsAllOff => 'All off';

  @override
  String suggestionsSomeOn(int count) {
    return '$count on';
  }

  @override
  String get suggestionsAdding => 'When you add an expense';

  @override
  String get suggestionsAhead => 'Looking ahead';

  @override
  String get suggestUsualHint => 'Ready to add with one tap';

  @override
  String get suggestNotesHint => 'Fills in notes and picks their category';

  @override
  String get suggestBillsHint => 'Asks when an expense looks like a bill';

  @override
  String get suggestTwiceHint => 'Tells you when the same one is already there';

  @override
  String get suggestLeavesHint => 'Shows it before you save';

  @override
  String get suggestRangeHint => 'A likely range, from your last months';

  @override
  String get suggestMonthlyHint => 'Offers to make them bills';

  @override
  String get suggestAmountsHint =>
      'Offers what you really paid when you copy bills';

  @override
  String get suggestYearlyHint => 'Reminds you to save for them';

  @override
  String get suggestUsual => 'Your usual expenses';

  @override
  String get suggestNotes => 'Categories and notes';

  @override
  String get suggestBills => 'Bills counted twice';

  @override
  String get suggestTwice => 'Expenses added twice';

  @override
  String get suggestLeaves => 'What an expense leaves';

  @override
  String get suggestRange => 'How the month may end';

  @override
  String get suggestMonthly => 'Expenses that come again';

  @override
  String get suggestAmounts => 'Bill amounts';

  @override
  String get suggestYearly => 'Yearly costs';

  @override
  String get suggestionsStop => 'Stop these';

  @override
  String get suggestionsStopAll => 'Stop suggestions';

  @override
  String get suggestionsStopped => 'You will not see these any more.';

  @override
  String get suggestionsAskAgain => 'Ask again about everything I said No to';

  @override
  String get suggestionsAsksAgain => 'Spendlight may ask about these again.';

  @override
  String get stopUsual => 'Stop showing usual expenses';

  @override
  String get stopCategories => 'Stop suggesting categories';

  @override
  String get stopNotes => 'Stop suggesting notes';

  @override
  String get stopBills => 'Stop asking about bills';

  @override
  String get usual => 'Usual';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'Because you added this on $days days in the last $within days.';
  }

  @override
  String get usualHide => 'Hide this one';

  @override
  String billTick(String name) {
    return 'Tick $name';
  }

  @override
  String billTickHint(String date) {
    return 'Bill due $date, already counted';
  }

  @override
  String get billTickHintNoDate => 'Open bill, already counted';

  @override
  String billTicked(String name) {
    return '$name: Paid';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. You also added this at $time.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. The same is already there for that day.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. $name for $amount is ticked as paid.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return 'You added $amount for $category on $date. Was that the $bill bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return 'You added $amount for $category on $date. Was that the $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'Because the bill of $amount is still open, so both are counted.';
  }

  @override
  String get countedTwiceYes => 'Yes, same payment';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: Paid. The separate expense is removed.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '$note was $category the last $count times';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '$note was mostly $category';
  }

  @override
  String noteWord(String word) {
    return 'Because of the word $word';
  }

  @override
  String noteNotFor(String note) {
    return 'Not for $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more $note expenses this month are in $from',
      one: '1 more $note expense this month is in $from',
    );
    return 'Moved to $to. $_temp0.';
  }

  @override
  String movedMoreIn(
    String to,
    int count,
    String note,
    String month,
    String from,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more $note expenses in $month are in $from',
      one: '1 more $note expense in $month is in $from',
    );
    return 'Moved to $to. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move them too',
      one: 'Move it too',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count moved to $to';
  }

  @override
  String leaves(String amount) {
    return 'Leaves $amount';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'about $perDay a day from tomorrow';
  }

  @override
  String leavesTooMuch(String amount) {
    return '$amount more than is left';
  }

  @override
  String leavesGoalPays(String goal) {
    return '$goal pays this. Nothing leaves this month.';
  }

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Search notes, bills or amounts';

  @override
  String get searchOften => 'Often';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count found',
      one: '1 found',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. Last time: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. Last time: $date';
  }

  @override
  String searchNothing(String text) {
    return 'Nothing found for “$text”';
  }

  @override
  String get searchNothingHint =>
      'A few letters are enough. You can also search for a category or a month.';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchOver => 'over';

  @override
  String get searchUnder => 'under';

  @override
  String get addAgain => 'Add again today';

  @override
  String useAmount(String amount) {
    return 'Use $amount';
  }

  @override
  String get amountSameTwice => 'You paid this the last 2 times';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'The middle of your last 3: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'It was that last $month';
  }

  @override
  String get alsoPaid => 'You also paid';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'Added by hand 3 months in a row';

  @override
  String monthly(String name, String amount, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': '1st',
      '2': '2nd',
      '3': '3rd',
      '21': '21st',
      '22': '22nd',
      '23': '23rd',
      '31': '31st',
      'other': '${day}th',
    });
    return '$name, about $amount around the $_temp0. Make it a bill?';
  }

  @override
  String get monthlyReason => 'Because you added this 3 months in a row.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, about $amount every $count months. Make it a bill?';
  }

  @override
  String seldomReason(int count) {
    return 'Because you added this every $count months, 3 times in a row.';
  }

  @override
  String get monthlyYes => 'Make it a bill';

  @override
  String monthlyDone(String name) {
    return '$name is now a bill. What is left stays the same.';
  }

  @override
  String rangeLatest(int count) {
    return 'If it goes like your last $count months:';
  }

  @override
  String rangeEarlier(int count) {
    return 'If it goes like $count earlier months:';
  }

  @override
  String rangeLeft(String low, String high) {
    return '$low to $high left at the end';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return 'from $over over to $left left';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low to $high over';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'In the last $days days of those months you spent $low to $high. Your open bills are already taken off.';
  }

  @override
  String rangeGoals(String amount) {
    return 'This is before the $amount you plan for goals.';
  }

  @override
  String get rangeStop => 'Stop showing this';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. Save a little each month for the next one?';
  }

  @override
  String get yearlyPaidReason =>
      'Because insurance, fees and taxes often come again.';

  @override
  String get yearlySave => 'Save for it';

  @override
  String get comingUp => 'Coming up';

  @override
  String coming(String name, String date, String amount) {
    return '$name may come around $date. It was $amount last year.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name may come around $date. It was $amount last time.';
  }

  @override
  String comingReason(String month) {
    return 'Because you paid this in $month last year.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'Because you paid this in $month this year.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'Because you paid this in $month in the last 2 years.';
  }

  @override
  String get comingNo => 'Not this year';

  @override
  String comingNoTo(String name) {
    return 'Not this year: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'Save for $name';
  }

  @override
  String get updates => 'Updates';

  @override
  String get updatesNewSign => 'NEW VERSION';

  @override
  String get updatesJustNow => 'JUST UPDATED';

  @override
  String get updatesChanged => 'Here is what changed';

  @override
  String get updatesContinue => 'Continue';

  @override
  String updatesHave(String version, int megabytes) {
    return 'You have $version · $megabytes MB';
  }

  @override
  String get updatesNow => 'Update now';

  @override
  String get updatesDone => 'Ready to install';

  @override
  String get updatesNew => 'New version';

  @override
  String get updatesAsk => 'May Spendlight look for updates?';

  @override
  String get updatesAskBody =>
      'About once a day it asks GitHub for the newest version. GitHub then sees the internet address of your phone, as with any visit. Nothing about you or your money is sent.';

  @override
  String get updatesYes => 'Yes';

  @override
  String get updatesNo => 'No';

  @override
  String get updatesAnswered =>
      'You can change this in Settings, under Updates.';

  @override
  String updatesFound(String version) {
    return 'Version $version is here';
  }

  @override
  String get updatesStays =>
      'An update only replaces the app. Your data stays.';

  @override
  String get updatesSee => 'What is new';

  @override
  String get updatesSkip => 'Skip this version';

  @override
  String get updatesSkipped =>
      'You skipped this version, so Home does not mention it.';

  @override
  String get updatesInstall => 'Install';

  @override
  String get updatesNewest => 'You have the newest version';

  @override
  String get updatesNever => 'Spendlight has not looked for a newer one yet.';

  @override
  String updatesLooked(String moment) {
    return 'Last looked: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'Version $version has no file for this phone';
  }

  @override
  String get updatesNotForPhoneBody => 'You can keep using the one you have.';

  @override
  String get updatesCheck => 'Check now';

  @override
  String get updatesLooking => 'Looking for a newer version';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$received of $megabytes MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent percent downloaded';
  }

  @override
  String get updatesMeanwhile =>
      'You can use Spendlight meanwhile. Keep it open until this is done.';

  @override
  String get updatesChecking => 'Checking the file';

  @override
  String get updatesCheckingBody =>
      'It has to be complete and come from Spendlight.';

  @override
  String get updatesAllow => 'Your phone has to allow this first';

  @override
  String get updatesAllowBody =>
      'On the next page, let Spendlight install apps, which it only does for its own updates, and then come back.';

  @override
  String updatesInstalling(String version) {
    return 'Installing version $version';
  }

  @override
  String get updatesInstallingBody =>
      'Your phone asks you before it installs. Spendlight then closes, and your data stays.';

  @override
  String get updatesOnGitHub => 'More on GitHub';

  @override
  String get updatesNoNotes => 'There are no notes for this version.';

  @override
  String get updatesTurnOn => 'Look for updates';

  @override
  String get updatesTurnOnHint => 'About once a day, while the app is open';

  @override
  String get updatesPrivacy =>
      'Updates come from GitHub, which then sees the internet address of your phone, as with any visit. Nothing about you or your money is sent.';

  @override
  String get updatesBackup => 'Save a backup first';

  @override
  String get updatesBackupHint =>
      'There is no Google backup from the last week';

  @override
  String get updatesElsewhere =>
      'This copy of Spendlight does not look for updates. New versions come from where you installed it.';

  @override
  String get updatesOffline =>
      'No connection. Check the internet and try again.';

  @override
  String get updatesTooOften =>
      'GitHub has had too many questions from this network. Try again in an hour.';

  @override
  String get updatesUnexpected => 'That did not work. Try again later.';

  @override
  String get updatesWrongFile =>
      'The file was damaged or not from Spendlight, so it was deleted. Nothing was installed. Try again.';

  @override
  String get updatesNoRoom =>
      'There is not enough room on this phone. Free some, then try again.';

  @override
  String get updatesBlocked =>
      'Your phone did not install it. Try again. If somebody else manages this phone, ask them.';

  @override
  String get updatesConflict =>
      'Your phone says that this version does not go with the one you have. Your data is safe. Do not remove the app, because that deletes your data. Please report this from the page About Spendlight.';

  @override
  String get updatesIncompatible =>
      'This version does not work on this phone, so its file was deleted. You can keep using the one you have.';

  @override
  String get updatesBusy =>
      'Your phone is still busy with the last try. Wait a minute, then try again.';

  @override
  String get settingsAbout => 'About';

  @override
  String get live => 'Spending in view';

  @override
  String get liveKeep => 'Keep it in view';

  @override
  String get liveKeepHint => 'A notification with what is spent';

  @override
  String get liveOn => 'In view now';

  @override
  String get liveOnHint => 'In view now. Tap to end it';

  @override
  String liveToday(String name) {
    return '$name, today';
  }

  @override
  String liveSpent(String spent) {
    return '$spent spent';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$spent of $budget spent';
  }

  @override
  String get liveEnd => 'End';

  @override
  String get liveShopping => 'Shopping';

  @override
  String get liveShoppingHint => 'A limit just for now';

  @override
  String get liveShoppingBody =>
      'Expenses you add from now on count against it. Your other limits stay as they are.';

  @override
  String get liveLimit => 'Limit for now';

  @override
  String get liveShows =>
      'A notification shows this while you use other apps, also while Spendlight is locked. Anybody who sees your screen can read it. It is then kept outside your encrypted data.';

  @override
  String liveEndsAfter(String date) {
    return 'It ends when you tap End or swipe it away, and by itself after $date.';
  }

  @override
  String get liveEndsTonight =>
      'It ends when you tap End or swipe it away, and by itself at midnight.';

  @override
  String get liveLock => 'Show on the lock screen';

  @override
  String get liveLockHint =>
      'Otherwise it is not there while your phone is locked';

  @override
  String get liveReplaces => 'This ends what is in view now.';

  @override
  String get liveAppHides =>
      '\"Hide amounts\" is on under Settings, so no amounts are shown.';

  @override
  String get liveBlocked =>
      'Your phone does not let Spendlight show this. Allow notifications in its settings, then try again.';

  @override
  String get liveOver => 'This is over, so there is nothing to keep in view.';

  @override
  String get numberKeys => 'Number keys';

  @override
  String get typeLine => 'Type in one line';

  @override
  String get lineExample => 'chai 20';

  @override
  String get lineLabel => 'What you bought and the amount';

  @override
  String get lineUsual => 'Tap to add at once';

  @override
  String get lineOther => 'Another category?';

  @override
  String get lineNewWord =>
      'New word. Tap its category to save, it is remembered.';

  @override
  String get lineNeedsAmount => 'Add the amount to save it';

  @override
  String lineUnclear(String sign) {
    return 'Which number is the amount? Write $sign before it.';
  }

  @override
  String get allCategories => 'All';

  @override
  String get split => 'Split';

  @override
  String get startWithout => 'Start without an account';

  @override
  String get lastStep => 'Last step';

  @override
  String get protectTitle => 'Protect your money';

  @override
  String get protectBody =>
      'We recommend a lock for this app. Only you see your amounts.';

  @override
  String get fingerprintOrFace => 'Fingerprint or face';

  @override
  String get fingerprintHint => 'Opens at a touch';

  @override
  String digitPin(int digits) {
    return '$digits-digit PIN';
  }

  @override
  String get digitPinHint => 'For when the finger does not work';

  @override
  String get turnOnLock => 'Turn on the lock';

  @override
  String get touchOrPin => 'Touch the sensor or enter your PIN';

  @override
  String get homeUsual => 'Show what you buy often';

  @override
  String get homeUsualHint =>
      'Up to three things with their names and prices, for one tap';

  @override
  String get homeWithoutPin => 'Add without the PIN';

  @override
  String get homeWithoutPinHint =>
      'Anybody who has this phone unlocked can then add expenses here, but not open Spendlight';

  @override
  String get homeAdded => 'Added';

  @override
  String homeAddedWhat(String what) {
    return '$what added';
  }

  @override
  String get homeWaiting => 'Left, without the new ones';

  @override
  String get homeAddHow => 'Type what and how much';

  @override
  String get homeAddPick => 'Tap its category to save it';

  @override
  String homeAddOn(String category) {
    return '$category, today';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses added',
      one: '1 expense added',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'An expense from your home screen could not be read. Please add it again.';

  @override
  String liveWaiting(String text) {
    return '$text, without the new ones';
  }

  @override
  String get cloudHow => 'How should it open?';

  @override
  String get cloudHowBody => 'You need it once on each new phone.';

  @override
  String get cloudHowRow => 'How it opens';

  @override
  String get cloudPinEasy => 'Easy to remember';

  @override
  String get cloudPinOpens => 'Opens with your Google account and this PIN';

  @override
  String get cloudPinLost => 'Forgotten? You can reset it in the app';

  @override
  String get cloudPinSeen =>
      'The people who run the backup could in theory open it';

  @override
  String get cloudPinPhones =>
      'Update Spendlight on your other phones first. An older version cannot warn you when somebody asks for a new PIN.';

  @override
  String get cloudPasswordStrong => 'The strongest';

  @override
  String get cloudPasswordOnly => 'Nobody can open it without the password';

  @override
  String get cloudPasswordLost => 'Forgotten means lost, nobody can reset it';

  @override
  String get cloudOnlyPassword =>
      'Only a password is possible right now. Try again another day.';

  @override
  String get cloudPin => 'Your backup PIN';

  @override
  String cloudPinBody(int digits) {
    return 'The $digits digits you chose for the backup';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Too many wrong PINs. Try again in $hours hours.',
      one: 'Too many wrong PINs. Try again in 1 hour.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      'There were 30 wrong PINs. This one opens nothing any more, so you need a new PIN.';

  @override
  String cloudPinBusy(String time) {
    return 'Another phone is trying to open the backup. Wait $time.';
  }

  @override
  String get cloudPinBusyOften =>
      'Another phone keeps trying to open the backup. Come back later.';

  @override
  String get cloudBusyLock =>
      'Another phone is trying to open the backup. Try again in 2 minutes.';

  @override
  String get cloudPinForgot => 'Forgot the backup PIN';

  @override
  String get cloudHasPhone => 'You still have a phone with it';

  @override
  String cloudHasPhoneBody(String path) {
    return 'On that phone: $path. The old PIN is not needed, only your finger or the PIN of the app.';
  }

  @override
  String get cloudNoPhone => 'You have no phone with it';

  @override
  String get cloudNoPhoneBody =>
      'Ask for a new PIN here. You can choose it after 3 days.';

  @override
  String get cloudNoPhoneTold =>
      'Until then your other phones with this backup are told, and can stop it.';

  @override
  String get cloudAskPin => 'Ask for a new PIN';

  @override
  String get cloudShutNote =>
      'After 10 wrong PINs the backup stays shut for a day.';

  @override
  String get cloudAsked => 'You asked for a new PIN';

  @override
  String cloudAskedFrom(String moment) {
    return 'You can choose it from: $moment';
  }

  @override
  String get cloudAskedReady =>
      'The 3 days are over. First you see what is in the backup, then you choose a new PIN.';

  @override
  String get cloudChoosePin => 'Choose a new PIN';

  @override
  String get cloudAskedStopped =>
      'Another phone with this backup has stopped it. You can ask again.';

  @override
  String cloudAskedOther(String moment) {
    return 'Another phone is already waiting for a new PIN. It asked: $moment. If you ask here, that phone has to start again.';
  }

  @override
  String get cloudAskedReplaced =>
      'Another phone has asked for a new PIN since, so your 3 days no longer count.';

  @override
  String get cloudAskedOver =>
      'Somebody has chosen a new PIN since you asked. If it was you, go back and enter that one.';

  @override
  String get cloudIsYours => 'Is this your backup?';

  @override
  String get cloudIsYoursBody =>
      'Look at the dates and numbers. Somebody else with your Google account could have put another backup here.';

  @override
  String get cloudIsMine => 'Yes, it is mine';

  @override
  String get cloudNotMine => 'No, it is not';

  @override
  String get cloudOpensNothing =>
      'There is no backup that this opens. Delete the cloud backup and start a new one.';

  @override
  String get cloudNewPin => 'Backup PIN';

  @override
  String get cloudPinChanged => 'Backup PIN set';

  @override
  String get cloudUnsurePin =>
      'The connection broke at a bad moment. The old or the new PIN may count now. Try again when you are online.';

  @override
  String get cloudUnchecked => 'Your new PIN is not checked yet';

  @override
  String get cloudUncheckedBody =>
      'This phone could not try whether it opens the backup. Keep the old PIN or password in mind until then.';

  @override
  String get cloudCheckNow => 'Check now';

  @override
  String get cloudPinFailed =>
      'The new PIN does not open the backup. Choose another PIN or a password now, or no new phone can open it.';

  @override
  String get cloudPinUndone =>
      'The PIN could not be set. Your backup password still counts.';

  @override
  String get cloudPinTaken =>
      'Somebody else tried this PIN at the same moment, so it is not safe. Choose a different one.';

  @override
  String get cloudForeign =>
      'The PIN of the backup was set by somebody without your key. Choose your own to take it away.';

  @override
  String get cloudForeignGo => 'Take the other lock away';

  @override
  String get cloudForeignBody =>
      'The PIN that counts now was set without the key of your backup, so not by a phone that has it. This phone can take it away and set yours. Your backups stay. Change the password of your Google account as well.';

  @override
  String get cloudWish => 'Somebody asked for a new backup PIN';

  @override
  String cloudWishBody(String asked, String due) {
    return 'Asked: $asked\nOpens your backup from: $due\nIf that was not you, stop it and change the password of your Google account.';
  }

  @override
  String get cloudWishStop => 'Stop it';

  @override
  String get cloudWishStopped => 'Stopped. The PIN stays as it is.';

  @override
  String get cloudOther => 'The backup opens in another way now';

  @override
  String get cloudOtherBody =>
      'Its PIN or password was changed on another phone. Was that you?';

  @override
  String get cloudOtherYes => 'Yes, that was me';

  @override
  String get cloudOtherNo => 'No, choose a new one';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wrong PINs were entered',
      one: '1 wrong PIN was entered',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'On another phone that wanted to open your backup. If that was not you, change the PIN.';

  @override
  String get occasionsAll => 'All dates';

  @override
  String occasionsAllBody(String year) {
    return 'Festivals and your events, up to $year';
  }

  @override
  String get festivalsFilled => 'The dates come by themselves';

  @override
  String get festivalsFilledBody =>
      'From the same checked list as Event Counter';

  @override
  String get festivalsWhose => 'Which festivals';

  @override
  String get festivalsWhoseBody =>
      'Choose whose festivals are listed. What you plan yourself always is.';

  @override
  String get festivalsNobody => 'None';

  @override
  String get festivalsNothing =>
      'Choose whose festivals you keep, or add an event of your own.';

  @override
  String get festivalPlan => 'Plan';

  @override
  String get festivalSave => 'Save for it';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount planned';
  }

  @override
  String festivalAround(String date) {
    return 'around $date';
  }

  @override
  String festivalExpected(String date) {
    return '$date, expected';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'Last time you spent';

  @override
  String get againTitle => 'Plan the same again?';

  @override
  String againWith(String amount) {
    return 'Plan with $amount';
  }

  @override
  String get againPlain => 'Plan these';

  @override
  String get againEmpty => 'Start empty';

  @override
  String get againNothing => 'Nothing paid last time';

  @override
  String againOffer(String amount) {
    return 'Last time you spent $amount. You can change every line.';
  }

  @override
  String get againEdit => 'Change the name or days';

  @override
  String againDone(String name) {
    return '$name: planned';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$amount a month until $month';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months, this one included.',
      one: 'Only this month is left for it.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'It comes once in $years years, so it is good to begin now.';
  }

  @override
  String get earlyNoBudget => 'Choose a budget first';

  @override
  String get earlyNoBudgetBody =>
      'The app never makes up an amount. From your budget it works out how much to set aside each month.';

  @override
  String get earlyBudget => 'Choose a budget';

  @override
  String get earlyChange => 'Change the amount';

  @override
  String earlySetAside(String amount, String month) {
    return 'Set aside $amount for $month';
  }

  @override
  String earlyDone(String month) {
    return 'This is done for $month.';
  }

  @override
  String get earlyOtherGoal => 'Use a goal you have';

  @override
  String earlyGoalLess(String amount) {
    return 'The goal is still for $amount';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'This event needs $amount.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'Make it $amount';
  }

  @override
  String get earlySaved => 'Saved so far';

  @override
  String get monthFestivals => 'Festivals this month';

  @override
  String monthFestivalsIn(String month) {
    return 'Festivals in $month';
  }

  @override
  String get sectionFestivals => 'Festivals';

  @override
  String get sectionFestivalsHint =>
      'What you plan, and what is kept aside for it';

  @override
  String get festivalKept => 'kept aside';

  @override
  String get festivalKeep => 'Keep aside';

  @override
  String get festivalLikeLast => 'like last time?';

  @override
  String get festivalsKeptNote => 'The festivals are kept aside already';

  @override
  String keepTitle(String name) {
    return 'Keep aside for $name';
  }

  @override
  String get keepBody =>
      'It goes into a goal for this event, so it is no longer left to spend this month.';

  @override
  String keepAmount(String amount) {
    return 'Keep $amount aside';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name is on $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name is expected on $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'You planned it for $date. Move it to the right day?';
  }

  @override
  String get festivalMoveDo => 'Move it';

  @override
  String get festivalMoveKeep => 'Keep my date';

  @override
  String festivalMoved(String name, String date) {
    return '$name: now on $date';
  }

  @override
  String get festivalDayKnown =>
      'The day comes from the checked list of festivals.';

  @override
  String get festivalDayExpected =>
      'This day is expected and not announced yet, so it can still change.';

  @override
  String festivalDayOpen(String date) {
    return 'Only this is known so far: $date. Begin with a day, you can move it later.';
  }

  @override
  String get suggestFestivals => 'Help with festivals';

  @override
  String get suggestFestivalsHint =>
      'What you spent last time, money to keep aside, and the right day';

  @override
  String get festivalsOfTelugu => 'Telugu';

  @override
  String get festivalsOfTamil => 'Tamil';

  @override
  String get festivalsOfKannada => 'Kannada';

  @override
  String get festivalsOfMalayalam => 'Malayalam';

  @override
  String get festivalsOfMarathi => 'Marathi';

  @override
  String get festivalsOfBengali => 'Bengali';

  @override
  String get festivalsOfHindi => 'Hindi';

  @override
  String get festivalsOfSikh => 'Sikh';

  @override
  String get festivalsOfIslam => 'Islam';

  @override
  String get festivalsOfChristian => 'Christian';

  @override
  String get festivalsOfBuddhist => 'Buddhist';

  @override
  String get festivalsOfJain => 'Jain';

  @override
  String get festivalsOfIndia => 'All of India';

  @override
  String get festivalsOfWorld => 'Around the world';

  @override
  String get festivalUgadi => 'Ugadi';

  @override
  String get festivalGudiPadwa => 'Gudi Padwa';

  @override
  String get festivalRamaNavami => 'Rama Navami';

  @override
  String get festivalMahavirJayanti => 'Mahavir Jayanti';

  @override
  String get festivalAkshayaTritiya => 'Akshaya Tritiya';

  @override
  String get festivalBuddhaPurnima => 'Buddha Purnima';

  @override
  String get festivalRathYatra => 'Rath Yatra';

  @override
  String get festivalBonalu => 'Bonalu';

  @override
  String get festivalVaralakshmiVratam => 'Varalakshmi Vratam';

  @override
  String get festivalRakshaBandhan => 'Raksha Bandhan';

  @override
  String get festivalJanmashtami => 'Janmashtami';

  @override
  String get festivalHartalikaTeej => 'Hartalika Teej';

  @override
  String get festivalGaneshChaturthi => 'Ganesh Chaturthi';

  @override
  String get festivalBathukamma => 'Bathukamma';

  @override
  String get festivalNavratri => 'Navratri';

  @override
  String get festivalDurgaPuja => 'Durga Puja';

  @override
  String get festivalDasara => 'Dasara';

  @override
  String get festivalKarwaChauth => 'Karwa Chauth';

  @override
  String get festivalDiwali => 'Diwali';

  @override
  String get festivalBhaiDooj => 'Bhai Dooj';

  @override
  String get festivalChhathPuja => 'Chhath Puja';

  @override
  String get festivalGuruNanakJayanti => 'Guru Nanak Jayanti';

  @override
  String get festivalGuruGobindSinghJayanti => 'Guru Gobind Singh Jayanti';

  @override
  String get festivalVasantPanchami => 'Vasant Panchami';

  @override
  String get festivalMahaShivaratri => 'Maha Shivaratri';

  @override
  String get festivalHoli => 'Holi';

  @override
  String get festivalSankranti => 'Sankranti';

  @override
  String get festivalPongal => 'Pongal';

  @override
  String get festivalTamilNewYear => 'Tamil New Year';

  @override
  String get festivalVishu => 'Vishu';

  @override
  String get festivalVaisakhi => 'Vaisakhi';

  @override
  String get festivalPohelaBoishakh => 'Pohela Boishakh';

  @override
  String get festivalOnam => 'Onam';

  @override
  String get festivalRamadan => 'Ramadan';

  @override
  String get festivalEidAlFitr => 'Eid al-Fitr';

  @override
  String get festivalEidAlAdha => 'Eid al-Adha';

  @override
  String get festivalAshura => 'Muharram';

  @override
  String get festivalMilad => 'Milad un-Nabi';

  @override
  String get festivalGoodFriday => 'Good Friday';

  @override
  String get festivalEaster => 'Easter';

  @override
  String get festivalLunarNewYear => 'Lunar New Year';

  @override
  String get festivalHanukkah => 'Hanukkah';

  @override
  String get festivalParsiNewYear => 'Parsi New Year';

  @override
  String get festivalMothersDay => 'Mother\'s Day';

  @override
  String get festivalFathersDay => 'Father\'s Day';

  @override
  String get festivalNewYear => 'New Year';

  @override
  String get festivalRepublicDay => 'Republic Day';

  @override
  String get festivalValentinesDay => 'Valentine\'s Day';

  @override
  String get festivalWomensDay => 'Women\'s Day';

  @override
  String get festivalAmbedkarJayanti => 'Ambedkar Jayanti';

  @override
  String get festivalMaharashtraDay => 'Maharashtra Day';

  @override
  String get festivalTelanganaDay => 'Telangana Formation Day';

  @override
  String get festivalIndependenceDay => 'Independence Day';

  @override
  String get festivalTeachersDay => 'Teachers\' Day';

  @override
  String get festivalKannadaRajyotsava => 'Kannada Rajyotsava';

  @override
  String get festivalKeralaPiravi => 'Kerala Piravi';

  @override
  String get festivalChildrensDay => 'Children\'s Day';

  @override
  String get festivalChristmas => 'Christmas';

  @override
  String get festivalMedaramJatara => 'Medaram Jatara';

  @override
  String get festivalMahamaham => 'Mahamaham';

  @override
  String get festivalMahamastakabhisheka => 'Mahamastakabhisheka';

  @override
  String get festivalKumbhHaridwar => 'Kumbh Mela, Haridwar';

  @override
  String get festivalKumbhNashik => 'Kumbh Mela, Nashik';

  @override
  String get festivalKumbhPrayagraj => 'Kumbh Mela, Prayagraj';

  @override
  String get festivalKumbhUjjain => 'Kumbh Mela, Ujjain';

  @override
  String get festivalPushkaraluBhima => 'Bhima Pushkaralu';

  @override
  String get festivalPushkaraluGanga => 'Ganga Pushkaralu';

  @override
  String get festivalPushkaraluGodavari => 'Godavari Pushkaralu';

  @override
  String get festivalPushkaraluKaveri => 'Kaveri Pushkaralu';

  @override
  String get festivalPushkaraluKrishna => 'Krishna Pushkaralu';

  @override
  String get festivalPushkaraluNarmada => 'Narmada Pushkaralu';

  @override
  String get festivalPushkaraluPranahita => 'Pranahita Pushkaralu';

  @override
  String get festivalPushkaraluPushkaravahini => 'Pushkaravahini Pushkaralu';

  @override
  String get festivalPushkaraluSaraswati => 'Saraswati Pushkaralu';

  @override
  String get festivalPushkaraluSindhu => 'Sindhu Pushkaralu';

  @override
  String get festivalPushkaraluTungabhadra => 'Tungabhadra Pushkaralu';

  @override
  String get festivalPushkaraluYamuna => 'Yamuna Pushkaralu';

  @override
  String liveOf(String budget) {
    return 'of $budget';
  }

  @override
  String get liveSpentWord => 'spent';

  @override
  String liveOverBy(String amount) {
    return 'over by $amount';
  }

  @override
  String liveNext(String cost) {
    return 'Next: $cost';
  }

  @override
  String get liveDetails => 'Show the last expenses';

  @override
  String get liveDetailsHint => 'Up to three, with names and amounts';

  @override
  String get liveDetailsNextHint =>
      'Up to three, with names and amounts, and the next cost';

  @override
  String get liveWaitingRest => 'Without the new ones';

  @override
  String get widgetAdd => 'Add';

  @override
  String get widgetTodayAbout => 'What you can still spend';

  @override
  String get widgetBill => 'Next bill';

  @override
  String get widgetBillAbout => 'Mark it as paid right there';

  @override
  String get widgetQuick => 'Quick add';

  @override
  String get widgetQuickAbout => 'Four usual kinds of spending';

  @override
  String get widgetGoalsAbout => 'How far each one is';

  @override
  String get widgetOccasion => 'Festival or trip';

  @override
  String get widgetOccasionAbout => 'The days left and the budget';

  @override
  String get widgetWeek => 'This week';

  @override
  String get widgetWeekAbout => 'Seven days as small bars';

  @override
  String get widgetFestivals => 'Festivals this month';

  @override
  String get widgetFestivalsAbout => 'With their days and budgets';

  @override
  String get widgetWhere => 'Where it went';

  @override
  String get widgetWhereAbout => 'What you spent the most on';

  @override
  String widgetWhereIn(String month) {
    return 'Where it went in $month';
  }

  @override
  String get widgetSplit => 'Split';

  @override
  String get widgetSplitAbout => 'Who owes whom';

  @override
  String get widgetLoan => 'Loan';

  @override
  String get widgetLoanAbout => 'What is left of it';

  @override
  String get widgetSlim => 'Slim bar';

  @override
  String get widgetSlimAbout => 'What is left, for a full home screen';

  @override
  String get widgetTapToSee => 'Tap to see it';

  @override
  String widgetLeftOf(String amount) {
    return 'left of $amount';
  }

  @override
  String get widgetOverToday => 'Over for today';

  @override
  String get widgetBillNone => 'No open bill';

  @override
  String get widgetPaidAsk => 'Is it paid?';

  @override
  String get widgetGotIt => 'Got it';

  @override
  String get widgetGotAsk => 'Did you get it?';

  @override
  String get widgetGaveAsk => 'Did you pay it back?';

  @override
  String get widgetWaits => 'Counts once you open Spendlight';

  @override
  String get widgetUncounted => 'Without the new ones';

  @override
  String get widgetGoalsNone => 'No goal yet';

  @override
  String get widgetOccasionNone => 'Nothing planned yet';

  @override
  String get widgetPlan => 'Plan';

  @override
  String get widgetSplitNone => 'Nobody owes anything';

  @override
  String get widgetLoanNone => 'No loan';

  @override
  String widgetLoanNext(String date) {
    return 'Next on $date';
  }

  @override
  String get widgetWhich => 'Which one should it show?';

  @override
  String get widgetNextOne => 'The next one';

  @override
  String get widgetNextOneHint => 'Changes by itself when one is over';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things saved',
      one: '1 thing saved',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'Backup is on';

  @override
  String get cloudNoneTitle => 'No backup here yet';

  @override
  String get cloudLooking => 'Looking for your backup';

  @override
  String get linkAsk => 'Show this in Event Counter?';

  @override
  String get linkAskBody =>
      'It then shows your budgets beside your events, and the days of your bills, loans and goals. It can show them without your PIN. You can change this under Settings.';

  @override
  String get linkAskAll => 'Yes, with amounts';

  @override
  String get linkAskDates => 'Only names and days';

  @override
  String get linkAskNo => 'Do not show';

  @override
  String get receiptWaits => 'Received. Unlock Spendlight to add it.';

  @override
  String get receiptFailed => 'The payment failed, so nothing was added.';

  @override
  String get receiptCameIn =>
      'This is money you received, so it was not added.';

  @override
  String get receiptUnclear => 'The amount could not be read for sure';

  @override
  String get receiptUnclearBody => 'Open Spendlight and enter it yourself.';

  @override
  String get receiptByCard =>
      'Paid by credit card. It comes with your card bill, so it was not added.';

  @override
  String get receiptCount => 'Add it anyway';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'Added';

  @override
  String get billOnce => 'Once';

  @override
  String get billTimes => 'How many times';

  @override
  String billTimesCount(int count) {
    return '$count times';
  }

  @override
  String get billTimesOpen => 'Until I end it';

  @override
  String get addPaid => 'Paid';

  @override
  String get addPlanned => 'To pay';

  @override
  String get planPayment => 'Plan a payment';

  @override
  String get paysBill => 'Pays a bill';

  @override
  String get paysBillWhich => 'Which bill was this?';

  @override
  String paysBillBody(String name) {
    return 'It is then ticked off. The next time you share a receipt of $name, that happens by itself.';
  }

  @override
  String get goalDelete => 'Delete this goal';

  @override
  String get goalDeleteBody =>
      'For a goal that was a mistake. Its history goes with it, and what was set aside for it is back in the months it came from.';

  @override
  String goalDeleted(String name) {
    return '$name deleted';
  }

  @override
  String get goalDeletePaid =>
      'Something was paid from this goal, so it can only be ended.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabComing => 'Coming up';

  @override
  String paceUnder(String amount) {
    return '$amount under plan';
  }

  @override
  String paceOver(String amount) {
    return '$amount over plan';
  }

  @override
  String get stillSpend => 'What you can still spend';

  @override
  String amountOver(String amount) {
    return '$amount over';
  }

  @override
  String get friends => 'Friends';

  @override
  String get friendsNone => 'Share a bill with friends';

  @override
  String get friendsHint => 'A dinner, a trip or petrol, and who owes whom';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0 for $amount before your next pay';
  }

  @override
  String get comingNone => 'Nothing more to pay before your next pay';

  @override
  String get planPay => 'Your pay';

  @override
  String get planPayments => 'Bills';

  @override
  String get planLater => 'For later';

  @override
  String get planAllPlaced => 'Every rupee has a place';

  @override
  String planFree(String amount) {
    return '$amount is not planned yet';
  }

  @override
  String planTooMuch(String amount) {
    return '$amount more than you have';
  }

  @override
  String planSoFar(String amount) {
    return '$amount spent so far';
  }

  @override
  String get lineNewChoose => 'New word: choose its category';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsAllowed => 'Allowed on this phone';

  @override
  String get notificationsBlocked => 'Off on this phone. Tap to allow them.';

  @override
  String get receiptsSetting => 'Shared receipts';

  @override
  String get receiptsSettingHint =>
      'Share a payment screenshot with Spendlight, and it says what was added';

  @override
  String linkPlanned(String name) {
    return '$name is planned';
  }

  @override
  String get linkBack => 'To Event Counter';

  @override
  String get saveSoon => 'To put aside this month';

  @override
  String saveBy(String date) {
    return 'Needed by $date';
  }

  @override
  String get receiptKnown => 'It was added before, so nothing changed.';

  @override
  String get addReceived => 'Received';

  @override
  String get dueChoose => 'Choose';

  @override
  String get incomeRepeats => 'Every month';

  @override
  String get incomeRepeatsHint => 'Added by itself when a month starts';

  @override
  String get autoMonths => 'Start months by themselves';

  @override
  String get autoMonthsHint => 'With the bills of the month before';

  @override
  String monthBegan(String month) {
    return '$month has started with last month\'s bills';
  }

  @override
  String get monthBeganHint => 'Change the amounts that are different now.';

  @override
  String get monthBeganLook => 'See the bills';

  @override
  String get monthBeganOk => 'All fine';

  @override
  String oldBills(String month, String names) {
    return 'Not ticked in $month: $names';
  }

  @override
  String get oldBillsHint =>
      'Were they paid? A loan only goes down once its EMI is ticked.';

  @override
  String get oldBillsPaid => 'All paid';

  @override
  String get oldBillsLook => 'Look at them';

  @override
  String get cardDueAsk => 'Enter this month\'s due';

  @override
  String get cardDue => 'This month\'s due';

  @override
  String get cardDueWhole => 'The whole due on the card';

  @override
  String get cardDueTick =>
      'Tick what is part of this card bill. It already counts, so it is taken off.';

  @override
  String cardDueCounts(String amount) {
    return '$amount counts as this bill';
  }

  @override
  String get cardDueTooMuch => 'What is ticked is more than the due.';

  @override
  String cardDueLast(String amount) {
    return 'Last month: $amount';
  }

  @override
  String get categoryCare => 'Personal care';

  @override
  String incomeAgain(String name) {
    return '$name came last month too.';
  }

  @override
  String get incomeAgainYes => 'Add it every month';

  @override
  String get family => 'Family';

  @override
  String get familyHint => 'Who the money is spent for';

  @override
  String get familyEmpty => 'Who is in your family?';

  @override
  String get familyEmptyBody =>
      'Add them once, and see what each of them costs a month.';

  @override
  String get familyAdd => 'Add somebody';

  @override
  String familyRemoved(String name) {
    return '$name removed. What was for them is for everyone now.';
  }

  @override
  String get everyone => 'Everyone';

  @override
  String get forWhom => 'Who is it for?';

  @override
  String get insightsWhat => 'What for';

  @override
  String get insightsWhom => 'For whom';

  @override
  String memberMonth(String name, String month) {
    return 'For $name in $month';
  }

  @override
  String memberLess(String amount, String month) {
    return '$amount less than in $month';
  }

  @override
  String memberMore(String amount, String month) {
    return '$amount more than in $month';
  }

  @override
  String memberNothing(String month) {
    return 'Nothing yet in $month';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to start $month',
      one: '1 thing to start $month',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0 this month, $amount';
  }

  @override
  String startOld(String month) {
    return 'Not ticked in $month';
  }

  @override
  String get startOldPaid => 'It is paid';

  @override
  String startLeft(String amount) {
    return '$amount left over';
  }

  @override
  String startOver(String amount) {
    return '$amount too much';
  }

  @override
  String startFrom(String month) {
    return 'From $month';
  }

  @override
  String startAdd(String month) {
    return 'Add to $month';
  }

  @override
  String startTake(String month) {
    return 'Take from $month';
  }

  @override
  String get startDue => 'What is due this month?';

  @override
  String get startEnter => 'Enter';

  @override
  String get setupMoney => 'Money in';

  @override
  String get setupPay => 'Your pay';

  @override
  String get setupMorePay => 'Another pay';

  @override
  String get setupOwnBill => 'Your own bill';

  @override
  String get lampIn => 'Money in';

  @override
  String get lampOut => 'Money out, with bills';

  @override
  String get overMore => 'More went out than came in';

  @override
  String get planUnsorted => 'Card bills and cash';

  @override
  String countedTwicePaid(String amount) {
    return 'Because the bill of $amount is ticked as paid too, so both are counted.';
  }

  @override
  String get entryFor => 'For';

  @override
  String entryBefore(String name) {
    return '$name before';
  }

  @override
  String get entryChange => 'Change the amount';

  @override
  String get addAgainShort => 'Add again';
}
