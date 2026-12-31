import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texts
/// returned by `Texts.of(context)`.
///
/// Applications need to include `Texts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texts.localizationsDelegates,
///   supportedLocales: Texts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Texts.supportedLocales
/// property.
abstract class Texts {
  Texts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texts of(BuildContext context) {
    return Localizations.of<Texts>(context, Texts)!;
  }

  static const LocalizationsDelegate<Texts> delegate = _TextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Spendlight'**
  String get appName;

  /// No description provided for @tabMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get tabMonth;

  /// No description provided for @tabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get tabPlan;

  /// No description provided for @tabInsights.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get tabInsights;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @insightsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare yet'**
  String get insightsEmptyTitle;

  /// No description provided for @insightsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Once you have logged some spending, this shows where it went.'**
  String get insightsEmptyBody;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeBlack.
  ///
  /// In en, this message translates to:
  /// **'True black'**
  String get themeBlack;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted on this phone. Spendlight has no ads and no tracking.'**
  String get privacyNote;

  /// No description provided for @recoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data did not open'**
  String get recoveryTitle;

  /// No description provided for @recoverySafe.
  ///
  /// In en, this message translates to:
  /// **'It is still on this phone and nothing has been changed.'**
  String get recoverySafe;

  /// No description provided for @recoveryKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The phone did not release the key that protects it. This can be temporary. Try again, or restart the phone first.'**
  String get recoveryKeyUnavailable;

  /// No description provided for @recoveryKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The key that protects it is missing from this phone. This also happens after moving to a new phone.'**
  String get recoveryKeyMissing;

  /// No description provided for @recoveryDamaged.
  ///
  /// In en, this message translates to:
  /// **'The file may be damaged.'**
  String get recoveryDamaged;

  /// No description provided for @recoveryNoRoom.
  ///
  /// In en, this message translates to:
  /// **'The phone did not let Spendlight save. Usually its storage is full. Your data is fine. Make some room and try again.'**
  String get recoveryNoRoom;

  /// No description provided for @recoveryNewer.
  ///
  /// In en, this message translates to:
  /// **'It was saved by a newer version of Spendlight. Update the app to open it.'**
  String get recoveryNewer;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @readFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'That could not be opened'**
  String get readFailedTitle;

  /// No description provided for @readFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is still there. Try again, or close the app and open it once more.'**
  String get readFailedBody;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get startFresh;

  /// No description provided for @startFreshTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with an empty app?'**
  String get startFreshTitle;

  /// No description provided for @startFreshBody.
  ///
  /// In en, this message translates to:
  /// **'Your old data stays on this phone in case it can be opened later, but the app will not show it.'**
  String get startFreshBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get add;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dateRange(String from, String to);

  /// No description provided for @leftToSpend.
  ///
  /// In en, this message translates to:
  /// **'Left to spend'**
  String get leftToSpend;

  /// No description provided for @overPlan.
  ///
  /// In en, this message translates to:
  /// **'Over your plan'**
  String get overPlan;

  /// No description provided for @spentSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent so far'**
  String spentSoFar(String amount);

  /// No description provided for @leftAtEnd.
  ///
  /// In en, this message translates to:
  /// **'Left at the end'**
  String get leftAtEnd;

  /// No description provided for @leftPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned to be left'**
  String get leftPlanned;

  /// No description provided for @perDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day for {days, plural, =1{1 day} other{{days} days}}'**
  String perDay(String amount, int days);

  /// No description provided for @perDayLast.
  ///
  /// In en, this message translates to:
  /// **'Today is the last day of this month'**
  String get perDayLast;

  /// No description provided for @salaryNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not in yet'**
  String get salaryNotIn;

  /// No description provided for @addSalaryHint.
  ///
  /// In en, this message translates to:
  /// **'Add your salary to see what is left to spend.'**
  String get addSalaryHint;

  /// No description provided for @addSalary.
  ///
  /// In en, this message translates to:
  /// **'Add salary'**
  String get addSalary;

  /// No description provided for @partFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get partFixed;

  /// No description provided for @partSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get partSpent;

  /// No description provided for @beamFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed {amount}'**
  String beamFixed(String amount);

  /// No description provided for @beamGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals {amount}'**
  String beamGoals(String amount);

  /// No description provided for @beamSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount}'**
  String beamSpent(String amount);

  /// No description provided for @beamLeft.
  ///
  /// In en, this message translates to:
  /// **'Left {amount}'**
  String beamLeft(String amount);

  /// No description provided for @beamOver.
  ///
  /// In en, this message translates to:
  /// **'Over {amount}'**
  String beamOver(String amount);

  /// No description provided for @seeBreakdown.
  ///
  /// In en, this message translates to:
  /// **'See how this is worked out'**
  String get seeBreakdown;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @fixedNone.
  ///
  /// In en, this message translates to:
  /// **'Rent, EMIs, fees and other bills that come again.'**
  String get fixedNone;

  /// No description provided for @fixedAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Everything is paid.'**
  String get fixedAllPaid;

  /// No description provided for @toPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String toPay(String amount);

  /// No description provided for @allBills.
  ///
  /// In en, this message translates to:
  /// **'All bills'**
  String get allBills;

  /// No description provided for @stillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get stillOpen;

  /// No description provided for @payButton.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get payButton;

  /// No description provided for @dueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get dueThisMonth;

  /// No description provided for @addBill.
  ///
  /// In en, this message translates to:
  /// **'Add a bill'**
  String get addBill;

  /// No description provided for @editBill.
  ///
  /// In en, this message translates to:
  /// **'Edit bill'**
  String get editBill;

  /// No description provided for @billsOpen.
  ///
  /// In en, this message translates to:
  /// **'Still to pay in {month}'**
  String billsOpen(String month);

  /// No description provided for @billsAllPaid.
  ///
  /// In en, this message translates to:
  /// **'All paid for {month}'**
  String billsAllPaid(String month);

  /// When every bill of the month is skipped.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pay in {month}'**
  String billsNoneOpen(String month);

  /// No description provided for @billsPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {whole} paid'**
  String billsPaidOf(String paid, String whole);

  /// No description provided for @billsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String billsCount(int count);

  /// No description provided for @billsNone.
  ///
  /// In en, this message translates to:
  /// **'No bills in {month}'**
  String billsNone(String month);

  /// No description provided for @fixedMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more to pay} other{{count} more to pay}}'**
  String fixedMore(int count);

  /// No description provided for @markPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark {name} as paid'**
  String markPaid(String name);

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @paidPlanned.
  ///
  /// In en, this message translates to:
  /// **'Paid, planned {amount}'**
  String paidPlanned(String amount);

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped this month'**
  String get skipped;

  /// No description provided for @noDueDay.
  ///
  /// In en, this message translates to:
  /// **'No due day'**
  String get noDueDay;

  /// No description provided for @billRepeat.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get billRepeat;

  /// No description provided for @repeatWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every week} other{Every {count} weeks}}'**
  String repeatWeeks(int count);

  /// No description provided for @repeatMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String repeatMonths(int count);

  /// No description provided for @repeatYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatYear;

  /// No description provided for @nextPayment.
  ///
  /// In en, this message translates to:
  /// **'Next payment'**
  String get nextPayment;

  /// No description provided for @amountEach.
  ///
  /// In en, this message translates to:
  /// **'Amount each time'**
  String get amountEach;

  /// No description provided for @billTogether.
  ///
  /// In en, this message translates to:
  /// **'{count} payments in {month}, {amount} together'**
  String billTogether(int count, String month, String amount);

  /// No description provided for @billThen.
  ///
  /// In en, this message translates to:
  /// **'After that on {date}'**
  String billThen(String date);

  /// No description provided for @billNotIn.
  ///
  /// In en, this message translates to:
  /// **'Not due in {month}. It shows up in the month it is due.'**
  String billNotIn(String month);

  /// No description provided for @billOver.
  ///
  /// In en, this message translates to:
  /// **'The last payment is before this day, so nothing more is due.'**
  String get billOver;

  /// No description provided for @paymentOf.
  ///
  /// In en, this message translates to:
  /// **'Payment of {date}'**
  String paymentOf(String date);

  /// No description provided for @deletePayment.
  ///
  /// In en, this message translates to:
  /// **'Delete this payment'**
  String get deletePayment;

  /// No description provided for @deletedPayment.
  ///
  /// In en, this message translates to:
  /// **'{name} of {date} deleted'**
  String deletedPayment(String name, String date);

  /// No description provided for @endBill.
  ///
  /// In en, this message translates to:
  /// **'End this bill'**
  String get endBill;

  /// No description provided for @billEnded.
  ///
  /// In en, this message translates to:
  /// **'{name} has ended'**
  String billEnded(String name);

  /// No description provided for @billsLater.
  ///
  /// In en, this message translates to:
  /// **'Not in {month}'**
  String billsLater(String month);

  /// No description provided for @billEach.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String billEach(String amount);

  /// No description provided for @billPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {count} paid'**
  String billPaidOf(int paid, int count);

  /// No description provided for @billNext.
  ///
  /// In en, this message translates to:
  /// **'next on {date}'**
  String billNext(String date);

  /// No description provided for @billMore.
  ///
  /// In en, this message translates to:
  /// **'{date}, {count} more'**
  String billMore(String date, int count);

  /// No description provided for @billCopies.
  ///
  /// In en, this message translates to:
  /// **'{count} payments, {amount} together'**
  String billCopies(int count, String amount);

  /// No description provided for @endedOthers.
  ///
  /// In en, this message translates to:
  /// **'{names} ended.'**
  String endedOthers(String names);

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get statusOpen;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get statusSkipped;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @spendingNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged this month'**
  String get spendingNone;

  /// No description provided for @spendingNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + when you spend something.'**
  String get spendingNoneHint;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get pickDate;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @actualAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount you paid'**
  String get actualAmount;

  /// No description provided for @plannedAmount.
  ///
  /// In en, this message translates to:
  /// **'Planned amount'**
  String get plannedAmount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @dueDay.
  ///
  /// In en, this message translates to:
  /// **'Due day of the month'**
  String get dueDay;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount, for example {example}'**
  String amountInvalid(String example);

  /// No description provided for @nameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get nameMissing;

  /// No description provided for @salaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get salaryTitle;

  /// No description provided for @salaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Take-home pay'**
  String get salaryLabel;

  /// No description provided for @fromThisMonth.
  ///
  /// In en, this message translates to:
  /// **'From {month} on'**
  String fromThisMonth(String month);

  /// No description provided for @onlyThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{month} only'**
  String onlyThisMonth(String month);

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Fixed once you have entered an amount'**
  String get currencyLocked;

  /// No description provided for @savedExpense.
  ///
  /// In en, this message translates to:
  /// **'{amount} for {category} saved'**
  String savedExpense(String amount, String category);

  /// No description provided for @savedExpenseIn.
  ///
  /// In en, this message translates to:
  /// **'{amount} for {category} saved in {month}'**
  String savedExpenseIn(String amount, String category, String month);

  /// No description provided for @deletedExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted'**
  String get deletedExpense;

  /// No description provided for @deletedFixed.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String deletedFixed(String name);

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpense;

  /// No description provided for @saveAsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Tap to save, as planned for {cost}'**
  String saveAsPlanned(String cost);

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Tap a category to save'**
  String get chooseCategory;

  /// No description provided for @eraseDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get eraseDigit;

  /// No description provided for @goesToMonth.
  ///
  /// In en, this message translates to:
  /// **'This will be saved in {month}'**
  String goesToMonth(String month);

  /// No description provided for @deletePaidTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is already paid'**
  String deletePaidTitle(String name);

  /// No description provided for @deletePaidBody.
  ///
  /// In en, this message translates to:
  /// **'Keep the {amount} in your spending, or remove the payment too?'**
  String deletePaidBody(String amount);

  /// No description provided for @deletePaidChecked.
  ///
  /// In en, this message translates to:
  /// **'A balance check counts on this payment of {amount}, so it cannot be kept as spending. Remove the payment too?'**
  String deletePaidChecked(String amount);

  /// No description provided for @deletePaidLoan.
  ///
  /// In en, this message translates to:
  /// **'Either way it no longer counts for your loan, so more is owed there again.'**
  String get deletePaidLoan;

  /// No description provided for @keepAsSpending.
  ///
  /// In en, this message translates to:
  /// **'Keep as spending'**
  String get keepAsSpending;

  /// No description provided for @removePayment.
  ///
  /// In en, this message translates to:
  /// **'Remove payment too'**
  String get removePayment;

  /// No description provided for @breakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'How this is worked out'**
  String get breakdownTitle;

  /// No description provided for @lineLent.
  ///
  /// In en, this message translates to:
  /// **'Lent and borrowed'**
  String get lineLent;

  /// No description provided for @lineSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get lineSalary;

  /// No description provided for @lineSalaryExpected.
  ///
  /// In en, this message translates to:
  /// **'Salary, not received yet'**
  String get lineSalaryExpected;

  /// No description provided for @lineExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra income'**
  String get lineExtra;

  /// No description provided for @lineFixedPaid.
  ///
  /// In en, this message translates to:
  /// **'Bills, paid'**
  String get lineFixedPaid;

  /// No description provided for @lineFixedOpen.
  ///
  /// In en, this message translates to:
  /// **'Bills, still to pay'**
  String get lineFixedOpen;

  /// No description provided for @lineGoals.
  ///
  /// In en, this message translates to:
  /// **'Set aside for goals'**
  String get lineGoals;

  /// No description provided for @lineSpent.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get lineSpent;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'That could not be saved. Nothing was changed, so you can try again.'**
  String get saveFailed;

  /// No description provided for @categoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryGroceries;

  /// No description provided for @categoryEatingOut.
  ///
  /// In en, this message translates to:
  /// **'Eating out'**
  String get categoryEatingOut;

  /// No description provided for @categoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get categoryTransport;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get categoryHome;

  /// No description provided for @categoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get categoryUtilities;

  /// No description provided for @categoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get categoryHealth;

  /// No description provided for @categoryFun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get categoryFun;

  /// No description provided for @categoryFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get categoryFamily;

  /// No description provided for @categoryGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get categoryGifts;

  /// No description provided for @categoryLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get categoryLoans;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @twoMonths.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String twoMonths(String first, String second);

  /// No description provided for @setUpMonth.
  ///
  /// In en, this message translates to:
  /// **'Set up {month}'**
  String setUpMonth(String month);

  /// No description provided for @setUpHint.
  ///
  /// In en, this message translates to:
  /// **'Copy your bills from {month} to see what is left.'**
  String setUpHint(String month);

  /// No description provided for @startEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start empty'**
  String get startEmpty;

  /// No description provided for @newMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up {month}'**
  String newMonthTitle(String month);

  /// No description provided for @leftAfterSetup.
  ///
  /// In en, this message translates to:
  /// **'Left to spend in {month}'**
  String leftAfterSetup(String month);

  /// No description provided for @shortAfterSetup.
  ///
  /// In en, this message translates to:
  /// **'Short with this plan'**
  String get shortAfterSetup;

  /// No description provided for @copyFrom.
  ///
  /// In en, this message translates to:
  /// **'Copy from'**
  String get copyFrom;

  /// No description provided for @copyFromMonth.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String copyFromMonth(String month);

  /// No description provided for @billsToCopy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to copy} =1{1 bill to copy} other{{count} bills to copy}}'**
  String billsToCopy(int count);

  /// While some of them are turned off.
  ///
  /// In en, this message translates to:
  /// **'{chosen} of {count} bills to copy'**
  String billsToCopySome(int chosen, int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Turn all on'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Turn all off'**
  String get selectNone;

  /// Above the bills that a month has before others are copied.
  ///
  /// In en, this message translates to:
  /// **'Already in {month}'**
  String billsAlready(String month);

  /// Above the bills that were typed while a month is set up.
  ///
  /// In en, this message translates to:
  /// **'New in {month}'**
  String billsNew(String month);

  /// No description provided for @endedNote.
  ///
  /// In en, this message translates to:
  /// **'{names} ended, which frees {amount} a month.'**
  String endedNote(String names, String amount);

  /// No description provided for @useActual.
  ///
  /// In en, this message translates to:
  /// **'Use {amount}, what you paid'**
  String useActual(String amount);

  /// No description provided for @editAmountOf.
  ///
  /// In en, this message translates to:
  /// **'Change amount for {name}'**
  String editAmountOf(String name);

  /// No description provided for @startMonth.
  ///
  /// In en, this message translates to:
  /// **'Start {month}'**
  String startMonth(String month);

  /// No description provided for @addCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to add} =1{Add 1 bill} other{Add {count} bills}}'**
  String addCount(int count);

  /// No description provided for @monthStarted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{{month} is ready} =1{{month} is ready with 1 bill} other{{month} is ready with {count} bills}}'**
  String monthStarted(int count, String month);

  /// No description provided for @copyFromAnother.
  ///
  /// In en, this message translates to:
  /// **'Copy from another month'**
  String get copyFromAnother;

  /// No description provided for @endedLeft.
  ///
  /// In en, this message translates to:
  /// **'{month} ended with {amount} left'**
  String endedLeft(String month, String amount);

  /// No description provided for @endedOver.
  ///
  /// In en, this message translates to:
  /// **'{month} ended {amount} over'**
  String endedOver(String month, String amount);

  /// No description provided for @carryChangedLeft.
  ///
  /// In en, this message translates to:
  /// **'{month} has changed and now ends with {amount} left'**
  String carryChangedLeft(String month, String amount);

  /// No description provided for @carryChangedOver.
  ///
  /// In en, this message translates to:
  /// **'{month} has changed and now ends {amount} over'**
  String carryChangedOver(String month, String amount);

  /// No description provided for @carryLeft.
  ///
  /// In en, this message translates to:
  /// **'Bring it into {month}'**
  String carryLeft(String month);

  /// No description provided for @carryOver.
  ///
  /// In en, this message translates to:
  /// **'Start {month} lower'**
  String carryOver(String month);

  /// No description provided for @carryFresh.
  ///
  /// In en, this message translates to:
  /// **'Start fresh'**
  String get carryFresh;

  /// No description provided for @decide.
  ///
  /// In en, this message translates to:
  /// **'Decide'**
  String get decide;

  /// No description provided for @lineCarryLeft.
  ///
  /// In en, this message translates to:
  /// **'Brought over from last month'**
  String get lineCarryLeft;

  /// No description provided for @lineCarryOver.
  ///
  /// In en, this message translates to:
  /// **'Overspent last month'**
  String get lineCarryOver;

  /// No description provided for @salaryIsComing.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get salaryIsComing;

  /// No description provided for @salaryIsLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get salaryIsLate;

  /// No description provided for @salaryStatus.
  ///
  /// In en, this message translates to:
  /// **'Has your salary arrived?'**
  String get salaryStatus;

  /// No description provided for @salaryArrived.
  ///
  /// In en, this message translates to:
  /// **'Yes, it has arrived'**
  String get salaryArrived;

  /// No description provided for @salaryWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not yet, but expected'**
  String get salaryWaiting;

  /// No description provided for @salaryWaitingHint.
  ///
  /// In en, this message translates to:
  /// **'Counted in what is left to spend'**
  String get salaryWaitingHint;

  /// No description provided for @salaryLate.
  ///
  /// In en, this message translates to:
  /// **'It is late'**
  String get salaryLate;

  /// No description provided for @salaryLateHint.
  ///
  /// In en, this message translates to:
  /// **'Left out until it arrives'**
  String get salaryLateHint;

  /// No description provided for @salaryNotCounted.
  ///
  /// In en, this message translates to:
  /// **'Late, left out'**
  String get salaryNotCounted;

  /// No description provided for @salaryIsIn.
  ///
  /// In en, this message translates to:
  /// **'It\'s in'**
  String get salaryIsIn;

  /// No description provided for @salaryIsInLabel.
  ///
  /// In en, this message translates to:
  /// **'My salary has arrived'**
  String get salaryIsInLabel;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add extra income'**
  String get addIncome;

  /// No description provided for @editIncome.
  ///
  /// In en, this message translates to:
  /// **'Edit extra income'**
  String get editIncome;

  /// No description provided for @extraIncome.
  ///
  /// In en, this message translates to:
  /// **'Extra income'**
  String get extraIncome;

  /// No description provided for @incomeLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get incomeLabel;

  /// No description provided for @monthStart.
  ///
  /// In en, this message translates to:
  /// **'Month starts on'**
  String get monthStart;

  /// No description provided for @monthStartDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String monthStartDay(int day);

  /// No description provided for @monthStartLast.
  ///
  /// In en, this message translates to:
  /// **'Last day of the month'**
  String get monthStartLast;

  /// No description provided for @monthStartHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your payday to see what is left until the next one.'**
  String get monthStartHint;

  /// No description provided for @monthStartPreview.
  ///
  /// In en, this message translates to:
  /// **'{month} will run from {from} to {to}. Earlier months stay as they are.'**
  String monthStartPreview(String month, String from, String to);

  /// No description provided for @monthStartBlocked.
  ///
  /// In en, this message translates to:
  /// **'You have already saved something in a later month, so the start day cannot change now.'**
  String get monthStartBlocked;

  /// No description provided for @lastPayment.
  ///
  /// In en, this message translates to:
  /// **'Last payment month'**
  String get lastPayment;

  /// No description provided for @loansTitle.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loansTitle;

  /// No description provided for @loanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a loan'**
  String get loanAdd;

  /// No description provided for @loanEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit loan'**
  String get loanEdit;

  /// No description provided for @loansHint.
  ///
  /// In en, this message translates to:
  /// **'See what you still owe, when it ends, and what paying extra would save.'**
  String get loansHint;

  /// No description provided for @loanGone.
  ///
  /// In en, this message translates to:
  /// **'This loan is no longer here.'**
  String get loanGone;

  /// No description provided for @loanBankCounts.
  ///
  /// In en, this message translates to:
  /// **'Spendlight only estimates. Banks may count days or charge fees, so the statement of your bank is what counts.'**
  String get loanBankCounts;

  /// No description provided for @loanEndsAbout.
  ///
  /// In en, this message translates to:
  /// **'Ends about {month}'**
  String loanEndsAbout(String month);

  /// No description provided for @loanNeverEnds.
  ///
  /// In en, this message translates to:
  /// **'This EMI never pays it off'**
  String get loanNeverEnds;

  /// No description provided for @loanNeverEndsBody.
  ///
  /// In en, this message translates to:
  /// **'The interest is about {amount} a month. The EMI has to be more than that, or the loan never ends.'**
  String loanNeverEndsBody(String amount);

  /// No description provided for @loanTooFar.
  ///
  /// In en, this message translates to:
  /// **'Takes more than 100 years'**
  String get loanTooFar;

  /// No description provided for @loanTooFarBody.
  ///
  /// In en, this message translates to:
  /// **'With this EMI hardly anything comes off the loan. Check the EMI and the interest rate.'**
  String get loanTooFarBody;

  /// No description provided for @loanNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to pay'**
  String get loanNothingLeft;

  /// No description provided for @loanPaidOffOn.
  ///
  /// In en, this message translates to:
  /// **'Paid off in {month}'**
  String loanPaidOffOn(String month);

  /// No description provided for @loanOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed, about'**
  String get loanOwed;

  /// No description provided for @loanOwedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{amount} was still owed by this count.'**
  String loanOwedUnpaid(String amount);

  /// No description provided for @loanOfBorrowed.
  ///
  /// In en, this message translates to:
  /// **'of {amount} borrowed'**
  String loanOfBorrowed(String amount);

  /// No description provided for @loanEmisLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more EMI} other{{count} more EMIs}}'**
  String loanEmisLeft(int count);

  /// No description provided for @loanInterestLeft.
  ///
  /// In en, this message translates to:
  /// **'Interest still to pay, about'**
  String get loanInterestLeft;

  /// No description provided for @loanRateShown.
  ///
  /// In en, this message translates to:
  /// **'At {rate}% a year'**
  String loanRateShown(String rate);

  /// No description provided for @loanNoInterest.
  ///
  /// In en, this message translates to:
  /// **'Without interest'**
  String get loanNoInterest;

  /// No description provided for @loanEmi.
  ///
  /// In en, this message translates to:
  /// **'EMI'**
  String get loanEmi;

  /// No description provided for @loanNextEmi.
  ///
  /// In en, this message translates to:
  /// **'Next one on {date}'**
  String loanNextEmi(String date);

  /// No description provided for @loanNextEmiBill.
  ///
  /// In en, this message translates to:
  /// **'Next one on {date}. The bill says {amount}.'**
  String loanNextEmiBill(String date, String amount);

  /// No description provided for @loanChart.
  ///
  /// In en, this message translates to:
  /// **'What you still owe'**
  String get loanChart;

  /// No description provided for @loanChartSpoken.
  ///
  /// In en, this message translates to:
  /// **'{amount} now, and nothing after {month}'**
  String loanChartSpoken(String amount, String month);

  /// No description provided for @loanChartNow.
  ///
  /// In en, this message translates to:
  /// **'As now'**
  String get loanChartNow;

  /// No description provided for @loanChartExtra.
  ///
  /// In en, this message translates to:
  /// **'With extra'**
  String get loanChartExtra;

  /// No description provided for @loanFinish.
  ///
  /// In en, this message translates to:
  /// **'Paid off'**
  String get loanFinish;

  /// No description provided for @loanFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Is {name} paid off?'**
  String loanFinishTitle(String name);

  /// No description provided for @loanFinishBody.
  ///
  /// In en, this message translates to:
  /// **'It then moves to the end of your loans. Do this once your bank says that nothing is owed.'**
  String get loanFinishBody;

  /// No description provided for @loanFinishBill.
  ///
  /// In en, this message translates to:
  /// **'The bill {name} is not copied to new months any more.'**
  String loanFinishBill(String name);

  /// No description provided for @loanFinishGo.
  ///
  /// In en, this message translates to:
  /// **'It is paid off'**
  String get loanFinishGo;

  /// No description provided for @loanFinished.
  ///
  /// In en, this message translates to:
  /// **'{name} is paid off'**
  String loanFinished(String name);

  /// No description provided for @loanReopen.
  ///
  /// In en, this message translates to:
  /// **'Not paid off yet'**
  String get loanReopen;

  /// No description provided for @loanNothingLeftBody.
  ///
  /// In en, this message translates to:
  /// **'If your bank says the same, mark this loan as paid off.'**
  String get loanNothingLeftBody;

  /// No description provided for @loanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove loan'**
  String get loanRemove;

  /// No description provided for @loanRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed. Its bill and expenses stay.'**
  String loanRemoved(String name);

  /// No description provided for @loanBillEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End the bill with the loan?'**
  String get loanBillEndTitle;

  /// No description provided for @loanBillEndNone.
  ///
  /// In en, this message translates to:
  /// **'The bill {name} has no last payment yet. By this count it is in {month}.'**
  String loanBillEndNone(String name, String month);

  /// No description provided for @loanBillEndOther.
  ///
  /// In en, this message translates to:
  /// **'The last payment of the bill {name} is set to {now}. By this count it is in {month}.'**
  String loanBillEndOther(String name, String now, String month);

  /// No description provided for @loanBillEndGo.
  ///
  /// In en, this message translates to:
  /// **'Set to {month}'**
  String loanBillEndGo(String month);

  /// No description provided for @loanBillEndSet.
  ///
  /// In en, this message translates to:
  /// **'Last payment set to {month}'**
  String loanBillEndSet(String month);

  /// No description provided for @loanNoBillTitle.
  ///
  /// In en, this message translates to:
  /// **'No bill pays this loan'**
  String get loanNoBillTitle;

  /// No description provided for @loanNoBillBody.
  ///
  /// In en, this message translates to:
  /// **'So your EMIs do not lower it here. Only extra payments and corrections do.'**
  String get loanNoBillBody;

  /// No description provided for @loanChooseBill.
  ///
  /// In en, this message translates to:
  /// **'Choose a bill'**
  String get loanChooseBill;

  /// No description provided for @loanWhatIf.
  ///
  /// In en, this message translates to:
  /// **'What if I pay extra?'**
  String get loanWhatIf;

  /// No description provided for @loanOnce.
  ///
  /// In en, this message translates to:
  /// **'Once, now'**
  String get loanOnce;

  /// No description provided for @loanMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get loanMonthly;

  /// No description provided for @loanExtraAmount.
  ///
  /// In en, this message translates to:
  /// **'Extra amount'**
  String get loanExtraAmount;

  /// No description provided for @loanSooner.
  ///
  /// In en, this message translates to:
  /// **'Same EMI'**
  String get loanSooner;

  /// No description provided for @loanSmaller.
  ///
  /// In en, this message translates to:
  /// **'Same end'**
  String get loanSmaller;

  /// No description provided for @loanSavedMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ends 1 month earlier} other{Ends {count} months earlier}}, about {month}'**
  String loanSavedMonths(int count, String month);

  /// No description provided for @loanSavedNoMonths.
  ///
  /// In en, this message translates to:
  /// **'Still ends about {month}'**
  String loanSavedNoMonths(String month);

  /// No description provided for @loanSavedInterest.
  ///
  /// In en, this message translates to:
  /// **'About {amount} less interest'**
  String loanSavedInterest(String amount);

  /// No description provided for @loanSavedNoInterest.
  ///
  /// In en, this message translates to:
  /// **'No less interest'**
  String get loanSavedNoInterest;

  /// No description provided for @loanSmallerEmi.
  ///
  /// In en, this message translates to:
  /// **'The EMI goes down to about {amount}'**
  String loanSmallerEmi(String amount);

  /// No description provided for @loanSmallerEmis.
  ///
  /// In en, this message translates to:
  /// **'The EMI goes down a little each month, first to about {amount}'**
  String loanSmallerEmis(String amount);

  /// No description provided for @loanAllPaid.
  ///
  /// In en, this message translates to:
  /// **'That pays off the whole loan'**
  String get loanAllPaid;

  /// No description provided for @loanWhatIfHint.
  ///
  /// In en, this message translates to:
  /// **'Only to try out. Nothing is saved.'**
  String get loanWhatIfHint;

  /// No description provided for @loanWhatIfBank.
  ///
  /// In en, this message translates to:
  /// **'Ask your bank first: some charge a fee, and some choose for you whether the EMI or the end stays the same.'**
  String get loanWhatIfBank;

  /// No description provided for @loanExtra.
  ///
  /// In en, this message translates to:
  /// **'Paid extra'**
  String get loanExtra;

  /// No description provided for @loanExtraBody.
  ///
  /// In en, this message translates to:
  /// **'It is saved once, as an expense in the category Loans, and lowers what you owe.'**
  String get loanExtraBody;

  /// No description provided for @loanExtraSaved.
  ///
  /// In en, this message translates to:
  /// **'Extra payment saved'**
  String get loanExtraSaved;

  /// No description provided for @loanOwedAfter.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this: about {amount}'**
  String loanOwedAfter(String amount);

  /// No description provided for @loanExtraMore.
  ///
  /// In en, this message translates to:
  /// **'That is more than the {amount} still owed by this count.'**
  String loanExtraMore(String amount);

  /// No description provided for @loanCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the balance'**
  String get loanCorrect;

  /// No description provided for @loanCorrectBody.
  ///
  /// In en, this message translates to:
  /// **'Take it from a statement or the app of your bank.'**
  String get loanCorrectBody;

  /// No description provided for @loanCorrected.
  ///
  /// In en, this message translates to:
  /// **'Balance corrected'**
  String get loanCorrected;

  /// No description provided for @loanBalance.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get loanBalance;

  /// No description provided for @loanAsOf.
  ///
  /// In en, this message translates to:
  /// **'Owed on'**
  String get loanAsOf;

  /// No description provided for @loanAsOfHint.
  ///
  /// In en, this message translates to:
  /// **'With every EMI up to this day already paid.'**
  String get loanAsOfHint;

  /// No description provided for @loanAsOfOld.
  ///
  /// In en, this message translates to:
  /// **'With every EMI up to this day already paid. Later ones count when their bills in Spendlight are ticked as paid.'**
  String get loanAsOfOld;

  /// No description provided for @loanRate.
  ///
  /// In en, this message translates to:
  /// **'Interest rate a year'**
  String get loanRate;

  /// No description provided for @loanRateHint.
  ///
  /// In en, this message translates to:
  /// **'0 for a no-cost EMI'**
  String get loanRateHint;

  /// No description provided for @loanRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate, for example {example}'**
  String loanRateInvalid(String example);

  /// No description provided for @loanRateChanged.
  ///
  /// In en, this message translates to:
  /// **'Has your bank changed the rate? Then enter what is owed now as well, so that the months before keep the old rate.'**
  String get loanRateChanged;

  /// No description provided for @loanOriginal.
  ///
  /// In en, this message translates to:
  /// **'First borrowed'**
  String get loanOriginal;

  /// No description provided for @notNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get notNeeded;

  /// No description provided for @loanBill.
  ///
  /// In en, this message translates to:
  /// **'Bill for the EMI'**
  String get loanBill;

  /// No description provided for @loanBillNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new bill'**
  String get loanBillNew;

  /// No description provided for @loanBillNone.
  ///
  /// In en, this message translates to:
  /// **'No bill'**
  String get loanBillNone;

  /// No description provided for @loanBillHint.
  ///
  /// In en, this message translates to:
  /// **'Tick it as paid each month, and the loan goes down by itself.'**
  String get loanBillHint;

  /// No description provided for @loanBillLater.
  ///
  /// In en, this message translates to:
  /// **'To make a new bill for it, set up {month} first.'**
  String loanBillLater(String month);

  /// No description provided for @loanBillMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose which bill pays it.'**
  String get loanBillMissing;

  /// No description provided for @loanBillTwin.
  ///
  /// In en, this message translates to:
  /// **'You already have the bill {name}. If it pays this loan, choose it above, or the EMI counts twice.'**
  String loanBillTwin(String name);

  /// No description provided for @loanBillTaken.
  ///
  /// In en, this message translates to:
  /// **'This bill already pays another loan. Choose another one.'**
  String get loanBillTaken;

  /// No description provided for @loanDueDay.
  ///
  /// In en, this message translates to:
  /// **'EMI day of the month'**
  String get loanDueDay;

  /// No description provided for @loanEffect.
  ///
  /// In en, this message translates to:
  /// **'{emis}, until about {month}. About {amount} of interest.'**
  String loanEffect(String emis, String month, String amount);

  /// No description provided for @loanPaidSince.
  ///
  /// In en, this message translates to:
  /// **'Paid since {date}'**
  String loanPaidSince(String date);

  /// No description provided for @loanStepEmi.
  ///
  /// In en, this message translates to:
  /// **'{date}: {amount} off the loan, {interest} interest'**
  String loanStepEmi(String date, String amount, String interest);

  /// No description provided for @loanStepGrew.
  ///
  /// In en, this message translates to:
  /// **'{date}: less than the {interest} of interest'**
  String loanStepGrew(String date, String interest);

  /// No description provided for @loanStepExtra.
  ///
  /// In en, this message translates to:
  /// **'{date}: all of it off the loan'**
  String loanStepExtra(String date);

  /// No description provided for @loanOfBill.
  ///
  /// In en, this message translates to:
  /// **'Pays {name}'**
  String loanOfBill(String name);

  /// No description provided for @loanForBill.
  ///
  /// In en, this message translates to:
  /// **'See when this loan ends'**
  String get loanForBill;

  /// No description provided for @billPaysLoan.
  ///
  /// In en, this message translates to:
  /// **'This bill pays a loan, so it comes every month.'**
  String get billPaysLoan;

  /// No description provided for @noLastPayment.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get noLastPayment;

  /// No description provided for @endedEven.
  ///
  /// In en, this message translates to:
  /// **'{month} has changed and now has nothing left over'**
  String endedEven(String month);

  /// No description provided for @carryNothing.
  ///
  /// In en, this message translates to:
  /// **'Bring nothing into {month}'**
  String carryNothing(String month);

  /// No description provided for @choiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Choice saved'**
  String get choiceSaved;

  /// No description provided for @salaryStatusSaved.
  ///
  /// In en, this message translates to:
  /// **'Salary status saved'**
  String get salaryStatusSaved;

  /// No description provided for @markedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{name} is unpaid again'**
  String markedUnpaid(String name);

  /// No description provided for @extraPayments.
  ///
  /// In en, this message translates to:
  /// **'These also fall in the longer month and will be added:'**
  String get extraPayments;

  /// No description provided for @monthStartWait.
  ///
  /// In en, this message translates to:
  /// **'This month is already longer because of an earlier change. You can change the start day again from {date}.'**
  String monthStartWait(String date);

  /// No description provided for @monthStartLaterDays.
  ///
  /// In en, this message translates to:
  /// **'Something is already saved for days after the new end of this month, so the start day cannot change now.'**
  String get monthStartLaterDays;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get lockTitle;

  /// No description provided for @lockNote.
  ///
  /// In en, this message translates to:
  /// **'Always encrypted on this phone'**
  String get lockNote;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get enterPin;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint or face'**
  String get useBiometrics;

  /// No description provided for @forgotPin.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get forgotPin;

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Spendlight'**
  String get unlockReason;

  /// No description provided for @lockBrokenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your PIN needs a reset'**
  String get lockBrokenTitle;

  /// No description provided for @lockBroken.
  ///
  /// In en, this message translates to:
  /// **'The phone could not read your PIN. Use the phone\'s own screen lock to set a new one. Your data is safe.'**
  String get lockBroken;

  /// No description provided for @useScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Use the phone\'s screen lock'**
  String get useScreenLock;

  /// No description provided for @resetReason.
  ///
  /// In en, this message translates to:
  /// **'Show that this is your phone, then choose a new PIN'**
  String get resetReason;

  /// No description provided for @noScreenLockTitle.
  ///
  /// In en, this message translates to:
  /// **'The PIN cannot be reset'**
  String get noScreenLockTitle;

  /// No description provided for @noScreenLockBody.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock, so there is no other way to show that it is yours. You can keep trying, or erase everything and start again.'**
  String get noScreenLockBody;

  /// No description provided for @choosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a {digits}-digit PIN'**
  String choosePin(int digits);

  /// No description provided for @repeatPin.
  ///
  /// In en, this message translates to:
  /// **'Enter it once more'**
  String get repeatPin;

  /// No description provided for @pinsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The two PINs were different. Choose one again.'**
  String get pinsDiffer;

  /// No description provided for @pinEasy.
  ///
  /// In en, this message translates to:
  /// **'That PIN is easy to guess. Choose another one.'**
  String get pinEasy;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @lockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lockOff;

  /// No description provided for @lockOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get lockOn;

  /// No description provided for @lockIsOn.
  ///
  /// In en, this message translates to:
  /// **'Your PIN is needed to open Spendlight'**
  String get lockIsOn;

  /// No description provided for @lockIsOff.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this phone can open Spendlight'**
  String get lockIsOff;

  /// No description provided for @lockIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask for a PIN before showing your money. Your data is always encrypted, with or without a lock.'**
  String get lockIntro;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN'**
  String get setPin;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @turnOffLock.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock'**
  String get turnOffLock;

  /// No description provided for @forgottenNote.
  ///
  /// In en, this message translates to:
  /// **'If you forget the PIN, you can reset it with this phone\'s own screen lock.'**
  String get forgottenNote;

  /// No description provided for @noScreenLockNote.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock. If you forget the PIN, the only way in is to erase everything.'**
  String get noScreenLockNote;

  /// No description provided for @biometricsToo.
  ///
  /// In en, this message translates to:
  /// **'Your fingerprint or face will open it too.'**
  String get biometricsToo;

  /// No description provided for @biometricsHint.
  ///
  /// In en, this message translates to:
  /// **'The PIN always works too'**
  String get biometricsHint;

  /// No description provided for @lockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after leaving the app'**
  String get lockAfter;

  /// No description provided for @lockNow.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockNow;

  /// No description provided for @lockMinute.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get lockMinute;

  /// No description provided for @lockFive.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get lockFive;

  /// No description provided for @confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN to continue'**
  String get confirmTitle;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @hideAmountsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows dots instead of amounts'**
  String get hideAmountsHint;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get editCategory;

  /// No description provided for @need.
  ///
  /// In en, this message translates to:
  /// **'Need'**
  String get need;

  /// No description provided for @want.
  ///
  /// In en, this message translates to:
  /// **'Want'**
  String get want;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Use again'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @archivedNote.
  ///
  /// In en, this message translates to:
  /// **'Archived categories keep their past expenses but are no longer offered.'**
  String get archivedNote;

  /// No description provided for @categoriesHint.
  ///
  /// In en, this message translates to:
  /// **'In this order when you add an expense.'**
  String get categoriesHint;

  /// No description provided for @lastCategory.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one category in use.'**
  String get lastCategory;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get deleteCategory;

  /// No description provided for @deleteNamed.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteNamed(String name);

  /// No description provided for @erase.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get erase;

  /// No description provided for @eraseHint.
  ///
  /// In en, this message translates to:
  /// **'Removes all data from this phone'**
  String get eraseHint;

  /// No description provided for @eraseBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every amount, expense, setting and your PIN from this phone. It cannot be undone.'**
  String get eraseBody;

  /// No description provided for @eraseWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get eraseWord;

  /// No description provided for @eraseStays.
  ///
  /// In en, this message translates to:
  /// **'What stays'**
  String get eraseStays;

  /// No description provided for @eraseFailed.
  ///
  /// In en, this message translates to:
  /// **'Not everything could be deleted. Try again.'**
  String get eraseFailed;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Know what is left'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Your salary, bills and goals in one place'**
  String get welcomeBody;

  /// No description provided for @welcomeNote.
  ///
  /// In en, this message translates to:
  /// **'No ads and no tracking'**
  String get welcomeNote;

  /// No description provided for @setupSalaryTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you take home each month?'**
  String get setupSalaryTitle;

  /// No description provided for @setupSalaryBody.
  ///
  /// In en, this message translates to:
  /// **'An estimate is fine.'**
  String get setupSalaryBody;

  /// No description provided for @setupBillsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you pay every month?'**
  String get setupBillsTitle;

  /// No description provided for @setupBillsBody.
  ///
  /// In en, this message translates to:
  /// **'Tap what applies and enter the amount.'**
  String get setupBillsBody;

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @billRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get billRent;

  /// No description provided for @billHomeLoan.
  ///
  /// In en, this message translates to:
  /// **'Home loan EMI'**
  String get billHomeLoan;

  /// No description provided for @billElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get billElectricity;

  /// No description provided for @billWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get billWater;

  /// No description provided for @billInternet.
  ///
  /// In en, this message translates to:
  /// **'Internet'**
  String get billInternet;

  /// No description provided for @billPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get billPhone;

  /// No description provided for @billInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get billInsurance;

  /// No description provided for @billSchool.
  ///
  /// In en, this message translates to:
  /// **'School fees'**
  String get billSchool;

  /// No description provided for @billFamily.
  ///
  /// In en, this message translates to:
  /// **'Family support'**
  String get billFamily;

  /// No description provided for @billLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan or EMI'**
  String get billLoan;

  /// No description provided for @billSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get billSubscriptions;

  /// No description provided for @billHelp.
  ///
  /// In en, this message translates to:
  /// **'Help at home'**
  String get billHelp;

  /// No description provided for @pinTriesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 try left before a pause} other{{count} tries left before a pause}}'**
  String pinTriesLeft(int count);

  /// No description provided for @pinWait.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait {time}.'**
  String pinWait(String time);

  /// No description provided for @pinProgress.
  ///
  /// In en, this message translates to:
  /// **'{typed} of {total} digits entered'**
  String pinProgress(int typed, int total);

  /// No description provided for @categoryInUse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense uses it. Move it to:} other{{count} expenses use it. Move them to:}}'**
  String categoryInUse(int count);

  /// No description provided for @eraseType.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String eraseType(String word);

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String setupStep(int step, int total);

  /// No description provided for @leftSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} left to spend so far'**
  String leftSoFar(String amount);

  /// No description provided for @setupLeft.
  ///
  /// In en, this message translates to:
  /// **'Left to spend so far'**
  String get setupLeft;

  /// No description provided for @setupOver.
  ///
  /// In en, this message translates to:
  /// **'More than your pay'**
  String get setupOver;

  /// No description provided for @setupBillAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount for {name}'**
  String setupBillAmount(String name);

  /// No description provided for @categoryCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get categoryCash;

  /// No description provided for @categoryCardBill.
  ///
  /// In en, this message translates to:
  /// **'Card bill'**
  String get categoryCardBill;

  /// No description provided for @notSorted.
  ///
  /// In en, this message translates to:
  /// **'Not sorted'**
  String get notSorted;

  /// No description provided for @moneyBack.
  ///
  /// In en, this message translates to:
  /// **'Money back'**
  String get moneyBack;

  /// No description provided for @moneyBackHint.
  ///
  /// In en, this message translates to:
  /// **'For a refund, or a friend paying their share. It lowers your spending and is never counted as income.'**
  String get moneyBackHint;

  /// No description provided for @moneyBackTooMuch.
  ///
  /// In en, this message translates to:
  /// **'No more than {amount} can come back for this expense.'**
  String moneyBackTooMuch(String amount);

  /// No description provided for @cameBack.
  ///
  /// In en, this message translates to:
  /// **'{amount} came back'**
  String cameBack(String amount);

  /// No description provided for @expenseTooSmall.
  ///
  /// In en, this message translates to:
  /// **'More than that has already come back for this expense.'**
  String get expenseTooSmall;

  /// No description provided for @deletedWithBack.
  ///
  /// In en, this message translates to:
  /// **'Expense and its money back deleted'**
  String get deletedWithBack;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'How much is logged?'**
  String get cardTitle;

  /// No description provided for @cardBody.
  ///
  /// In en, this message translates to:
  /// **'Purchases you logged when you made them are already counted. Only the rest is added.'**
  String get cardBody;

  /// No description provided for @cardLogged.
  ///
  /// In en, this message translates to:
  /// **'Already logged'**
  String get cardLogged;

  /// No description provided for @cardNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to add, because all of it is already logged'**
  String get cardNothing;

  /// No description provided for @cashSaved.
  ///
  /// In en, this message translates to:
  /// **'{amount} in cash saved. Do not log what you buy with it as well.'**
  String cashSaved(String amount);

  /// No description provided for @balanceTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you have now?'**
  String get balanceTitle;

  /// No description provided for @balanceBody.
  ///
  /// In en, this message translates to:
  /// **'Count your bank account and cash, without savings. Leave out cash logged under Cash. Take away what you owe on cards, unless the card bill is one of your bills here.'**
  String get balanceBody;

  /// No description provided for @balanceSalary.
  ///
  /// In en, this message translates to:
  /// **'My salary has arrived'**
  String get balanceSalary;

  /// No description provided for @balanceBills.
  ///
  /// In en, this message translates to:
  /// **'Have any of these been paid?'**
  String get balanceBills;

  /// No description provided for @balanceInHand.
  ///
  /// In en, this message translates to:
  /// **'Money you have'**
  String get balanceInHand;

  /// No description provided for @balanceMissing.
  ///
  /// In en, this message translates to:
  /// **'{amount} is missing. It will be counted as spending you did not log.'**
  String balanceMissing(String amount);

  /// No description provided for @balanceExtra.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than expected. It will be added as a correction, not as income.'**
  String balanceExtra(String amount);

  /// No description provided for @balanceExact.
  ///
  /// In en, this message translates to:
  /// **'That matches exactly.'**
  String get balanceExact;

  /// No description provided for @balanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Balance checked'**
  String get balanceSaved;

  /// No description provided for @balanceRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the balance check'**
  String get balanceRemove;

  /// No description provided for @balanceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Balance check removed'**
  String get balanceRemoved;

  /// No description provided for @balanceDecideFirst.
  ///
  /// In en, this message translates to:
  /// **'Decide about this first, because it is part of the money you have.'**
  String get balanceDecideFirst;

  /// No description provided for @balanceOffer.
  ///
  /// In en, this message translates to:
  /// **'Missed a few entries?'**
  String get balanceOffer;

  /// No description provided for @balanceOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Enter what you have now, and the rest is worked out for you.'**
  String get balanceOfferBody;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get dismiss;

  /// No description provided for @checkBalance.
  ///
  /// In en, this message translates to:
  /// **'Check against what you have'**
  String get checkBalance;

  /// No description provided for @lineUntracked.
  ///
  /// In en, this message translates to:
  /// **'Spending you did not log'**
  String get lineUntracked;

  /// No description provided for @lineAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Correction from a balance check'**
  String get lineAdjustment;

  /// No description provided for @paidWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'When did you pay {name}?'**
  String paidWhenTitle(String name);

  /// No description provided for @paidWhenBody.
  ///
  /// In en, this message translates to:
  /// **'You checked your balance on {date}. If it was paid before that, the money is already counted.'**
  String paidWhenBody(String date);

  /// No description provided for @paidBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the check'**
  String get paidBefore;

  /// No description provided for @paidAfter.
  ///
  /// In en, this message translates to:
  /// **'After it'**
  String get paidAfter;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Backup and files'**
  String get files;

  /// No description provided for @filesHint.
  ///
  /// In en, this message translates to:
  /// **'Save, restore, import and export'**
  String get filesHint;

  /// No description provided for @fileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get fileSaved;

  /// No description provided for @fileFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Nothing was changed.'**
  String get fileFailed;

  /// No description provided for @backupFile.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get backupFile;

  /// No description provided for @backupFileBody.
  ///
  /// In en, this message translates to:
  /// **'Holds everything, encrypted with a password you choose. You can keep it anywhere.'**
  String get backupFileBody;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save a backup file'**
  String get backupSave;

  /// No description provided for @backupOpen.
  ///
  /// In en, this message translates to:
  /// **'Check or restore a file'**
  String get backupOpen;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved. Use \"Check or restore a file\" to make sure it opens.'**
  String get backupSaved;

  /// No description provided for @backupPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a password for this file. Nobody can recover it, so without it the backup is lost.'**
  String get backupPasswordBody;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Several unrelated words work best'**
  String get passwordHint;

  /// No description provided for @passwordRepeat.
  ///
  /// In en, this message translates to:
  /// **'Password once more'**
  String get passwordRepeat;

  /// No description provided for @passwordDiffers.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are different'**
  String get passwordDiffers;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @encrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting…'**
  String get encrypting;

  /// No description provided for @opening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get opening;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @restorePick.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get restorePick;

  /// No description provided for @restorePickOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get restorePickOther;

  /// No description provided for @restorePickBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file made by Spendlight. You will see what is in it before anything changes.'**
  String get restorePickBody;

  /// No description provided for @restoreLookFirst.
  ///
  /// In en, this message translates to:
  /// **'You will see what is in it before anything changes.'**
  String get restoreLookFirst;

  /// No description provided for @restoreStepFile.
  ///
  /// In en, this message translates to:
  /// **'The backup file'**
  String get restoreStepFile;

  /// No description provided for @restoreStepPassword.
  ///
  /// In en, this message translates to:
  /// **'Its password'**
  String get restoreStepPassword;

  /// No description provided for @restoreStepLook.
  ///
  /// In en, this message translates to:
  /// **'See what is in it'**
  String get restoreStepLook;

  /// No description provided for @restoreOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get restoreOpen;

  /// No description provided for @restoreWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password does not open this file. If you are sure it is right, the file is damaged.'**
  String get restoreWrongPassword;

  /// No description provided for @restoreNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Spendlight. Update the app first.'**
  String get restoreNewer;

  /// No description provided for @restoreNotOurs.
  ///
  /// In en, this message translates to:
  /// **'This is not a complete Spendlight backup.'**
  String get restoreNotOurs;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be restored. Nothing was changed.'**
  String get restoreFailed;

  /// No description provided for @restoreFound.
  ///
  /// In en, this message translates to:
  /// **'In this backup'**
  String get restoreFound;

  /// No description provided for @restoreHere.
  ///
  /// In en, this message translates to:
  /// **'On this phone now'**
  String get restoreHere;

  /// No description provided for @restoreLoans.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 loan} other{{count} loans}}'**
  String restoreLoans(int count);

  /// No description provided for @restorePeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person in Lent and borrowed} other{{count} people in Lent and borrowed}}'**
  String restorePeople(int count);

  /// No description provided for @restoreEvents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 event} other{{count} events}}'**
  String restoreEvents(int count);

  /// No description provided for @restoreReplaces.
  ///
  /// In en, this message translates to:
  /// **'Restoring replaces what is on this phone. You can undo it for 30 days.'**
  String get restoreReplaces;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the restore'**
  String get restoreUndo;

  /// No description provided for @restoreUndoBody.
  ///
  /// In en, this message translates to:
  /// **'This brings back what was on this phone before. Anything entered since the restore is lost.'**
  String get restoreUndoBody;

  /// No description provided for @restoreUndone.
  ///
  /// In en, this message translates to:
  /// **'Restore undone'**
  String get restoreUndone;

  /// No description provided for @csv.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet file (CSV)'**
  String get csv;

  /// No description provided for @csvBody.
  ///
  /// In en, this message translates to:
  /// **'For use in other programs. It holds your months, bills, entries, goals, loans, events, and money lent or borrowed, but not limits, themes or categories you have not used.'**
  String get csvBody;

  /// No description provided for @csvExport.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get csvExport;

  /// No description provided for @csvImport.
  ///
  /// In en, this message translates to:
  /// **'Import a CSV file'**
  String get csvImport;

  /// No description provided for @csvWarning.
  ///
  /// In en, this message translates to:
  /// **'This file is not encrypted. Anyone who gets it can read it.'**
  String get csvWarning;

  /// No description provided for @importPickBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a file exported from Spendlight, a bank or another app.'**
  String get importPickBody;

  /// No description provided for @importStepFile.
  ///
  /// In en, this message translates to:
  /// **'The file'**
  String get importStepFile;

  /// No description provided for @importStepColumns.
  ///
  /// In en, this message translates to:
  /// **'What its columns mean'**
  String get importStepColumns;

  /// No description provided for @importStepCheck.
  ///
  /// In en, this message translates to:
  /// **'Check it, then import'**
  String get importStepCheck;

  /// No description provided for @importNew.
  ///
  /// In en, this message translates to:
  /// **'To import'**
  String get importNew;

  /// No description provided for @importHere.
  ///
  /// In en, this message translates to:
  /// **'Already here'**
  String get importHere;

  /// No description provided for @importBad.
  ///
  /// In en, this message translates to:
  /// **'Unreadable'**
  String get importBad;

  /// No description provided for @importFirst.
  ///
  /// In en, this message translates to:
  /// **'The first entries'**
  String get importFirst;

  /// No description provided for @importNow.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importNow;

  /// No description provided for @importOwn.
  ///
  /// In en, this message translates to:
  /// **'This file was exported from Spendlight. Anything that is already here is left as it is.'**
  String get importOwn;

  /// No description provided for @importColumns.
  ///
  /// In en, this message translates to:
  /// **'What do the columns mean?'**
  String get importColumns;

  /// No description provided for @importNone.
  ///
  /// In en, this message translates to:
  /// **'Not in this file'**
  String get importNone;

  /// No description provided for @importDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importDate;

  /// No description provided for @importOrder.
  ///
  /// In en, this message translates to:
  /// **'Dates are written'**
  String get importOrder;

  /// No description provided for @importDayFirst.
  ///
  /// In en, this message translates to:
  /// **'Day, month, year'**
  String get importDayFirst;

  /// No description provided for @importMonthFirst.
  ///
  /// In en, this message translates to:
  /// **'Month, day, year'**
  String get importMonthFirst;

  /// No description provided for @importYearFirst.
  ///
  /// In en, this message translates to:
  /// **'Year, month, day'**
  String get importYearFirst;

  /// No description provided for @importSpent.
  ///
  /// In en, this message translates to:
  /// **'Money you spent is'**
  String get importSpent;

  /// No description provided for @importNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get importNegative;

  /// No description provided for @importPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get importPositive;

  /// No description provided for @importAll.
  ///
  /// In en, this message translates to:
  /// **'Everything in this file'**
  String get importAll;

  /// No description provided for @importDecimal.
  ///
  /// In en, this message translates to:
  /// **'Amounts look like'**
  String get importDecimal;

  /// No description provided for @importHeader.
  ///
  /// In en, this message translates to:
  /// **'The first row holds column names'**
  String get importHeader;

  /// No description provided for @importNeeds.
  ///
  /// In en, this message translates to:
  /// **'Choose the date and amount columns to go on.'**
  String get importNeeds;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as a CSV file.'**
  String get importUnreadable;

  /// No description provided for @importTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large.'**
  String get importTooLarge;

  /// No description provided for @importBrokenOff.
  ///
  /// In en, this message translates to:
  /// **'The import was interrupted and nothing was added. Try again.'**
  String get importBrokenOff;

  /// No description provided for @importOtherMonths.
  ///
  /// In en, this message translates to:
  /// **'In this file, months start on another day than here. Set the same start day first, or restore a backup file instead.'**
  String get importOtherMonths;

  /// No description provided for @restoreSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved: {date}'**
  String restoreSaved(String date);

  /// No description provided for @restoreHereSummary.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{1 month} other{{months} months}}, {entries, plural, =1{1 expense} other{{entries} expenses}}'**
  String restoreHereSummary(int months, int entries);

  /// No description provided for @importColumn.
  ///
  /// In en, this message translates to:
  /// **'Column {number}'**
  String importColumn(int number);

  /// No description provided for @importCounts.
  ///
  /// In en, this message translates to:
  /// **'{valid} to import, {duplicates} already here, {rejected} unreadable'**
  String importCounts(int valid, int duplicates, int rejected);

  /// No description provided for @importBadDate.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: no readable date'**
  String importBadDate(int line);

  /// No description provided for @importBadAmount.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: no readable amount'**
  String importBadAmount(int line);

  /// No description provided for @importNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: no amount in this column'**
  String importNoAmount(int line);

  /// No description provided for @importMoreRejected.
  ///
  /// In en, this message translates to:
  /// **'And {count} more'**
  String importMoreRejected(int count);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1 entry} other{Import {count} entries}}'**
  String importButton(int count);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry imported} other{{count} entries imported}}'**
  String importDone(int count);

  /// No description provided for @importOwnDone.
  ///
  /// In en, this message translates to:
  /// **'{added} added, {skipped} were already here'**
  String importOwnDone(int added, int skipped);

  /// No description provided for @importOtherCurrency.
  ///
  /// In en, this message translates to:
  /// **'This file is in {currency}, which is not the currency used here.'**
  String importOtherCurrency(String currency);

  /// No description provided for @importBadLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line} of this file could not be read. Nothing was imported.'**
  String importBadLine(int line);

  /// No description provided for @balanceBillsBefore.
  ///
  /// In en, this message translates to:
  /// **'And these from {month}?'**
  String balanceBillsBefore(String month);

  /// No description provided for @balanceFinished.
  ///
  /// In en, this message translates to:
  /// **'This month is over, so its balance can no longer be checked.'**
  String get balanceFinished;

  /// No description provided for @salaryWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'When did your salary arrive?'**
  String get salaryWhenTitle;

  /// No description provided for @salaryWhenBody.
  ///
  /// In en, this message translates to:
  /// **'You checked your balance on {date}. If the money was already there, it has been counted.'**
  String salaryWhenBody(String date);

  /// No description provided for @arrivedBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the check'**
  String get arrivedBefore;

  /// No description provided for @arrivedAfter.
  ///
  /// In en, this message translates to:
  /// **'After it'**
  String get arrivedAfter;

  /// No description provided for @spentWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you spend this before your balance check?'**
  String get spentWhenTitle;

  /// No description provided for @spentWhenBody.
  ///
  /// In en, this message translates to:
  /// **'Money was missing when you checked. If this was part of it, it is already counted.'**
  String get spentWhenBody;

  /// No description provided for @gaveWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you give this money before your balance check?'**
  String get gaveWhenTitle;

  /// No description provided for @movedWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you move this money before your balance check?'**
  String get movedWhenTitle;

  /// No description provided for @cameWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Did this money come before your balance check?'**
  String get cameWhenTitle;

  /// No description provided for @cameWhenBody.
  ///
  /// In en, this message translates to:
  /// **'You had more than expected when you checked. If this was part of it, it is already counted.'**
  String get cameWhenBody;

  /// No description provided for @spentBefore.
  ///
  /// In en, this message translates to:
  /// **'Yes, before'**
  String get spentBefore;

  /// No description provided for @spentAfter.
  ///
  /// In en, this message translates to:
  /// **'No, after'**
  String get spentAfter;

  /// No description provided for @cardBillHint.
  ///
  /// In en, this message translates to:
  /// **'Enter only what you do not log when you buy it. Logged purchases are already counted.'**
  String get cardBillHint;

  /// No description provided for @undoFailed.
  ///
  /// In en, this message translates to:
  /// **'That could not be undone.'**
  String get undoFailed;

  /// No description provided for @goalNeed.
  ///
  /// In en, this message translates to:
  /// **'Need'**
  String get goalNeed;

  /// No description provided for @goalWant.
  ///
  /// In en, this message translates to:
  /// **'Want'**
  String get goalWant;

  /// No description provided for @goalGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get goalGift;

  /// No description provided for @goalTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get goalTrip;

  /// No description provided for @goalEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency fund'**
  String get goalEmergency;

  /// No description provided for @goalYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly cost'**
  String get goalYearly;

  /// No description provided for @goalFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get goalFinished;

  /// No description provided for @goalPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get goalPaused;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Saved in full'**
  String get goalReached;

  /// No description provided for @goalReachedHow.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Pay from a goal\" when you spend it.'**
  String get goalReachedHow;

  /// No description provided for @goalNoPlan.
  ///
  /// In en, this message translates to:
  /// **'No date or monthly amount yet'**
  String get goalNoPlan;

  /// No description provided for @goalNoMoney.
  ///
  /// In en, this message translates to:
  /// **'Needs {amount} a month, but no money is planned for it yet'**
  String goalNoMoney(String amount);

  /// No description provided for @goalReadyIn.
  ///
  /// In en, this message translates to:
  /// **'Ready in {month}'**
  String goalReadyIn(String month);

  /// No description provided for @goalTooLate.
  ///
  /// In en, this message translates to:
  /// **'Ready in {month}, but you need it by {date}'**
  String goalTooLate(String month, String date);

  /// No description provided for @goalTooLateShort.
  ///
  /// In en, this message translates to:
  /// **'Ready in {month}, too late'**
  String goalTooLateShort(String month);

  /// No description provided for @ofAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} of {total}'**
  String ofAmount(String amount, String total);

  /// No description provided for @goalShare.
  ///
  /// In en, this message translates to:
  /// **'{amount} this month'**
  String goalShare(String amount);

  /// No description provided for @goalShareShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} this month, but it needs {needed}'**
  String goalShareShort(String amount, String needed);

  /// No description provided for @goalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalAdd;

  /// No description provided for @goalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalEdit;

  /// No description provided for @moveTop.
  ///
  /// In en, this message translates to:
  /// **'Move to the top'**
  String get moveTop;

  /// No description provided for @moveBottom.
  ///
  /// In en, this message translates to:
  /// **'Move to the bottom'**
  String get moveBottom;

  /// No description provided for @goalsReordered.
  ///
  /// In en, this message translates to:
  /// **'Order changed'**
  String get goalsReordered;

  /// No description provided for @goalsFinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 finished goal} other{{count} finished goals}}'**
  String goalsFinished(int count);

  /// No description provided for @goalsRunOut.
  ///
  /// In en, this message translates to:
  /// **'The monthly amount ends at {name}'**
  String goalsRunOut(String name);

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'What are you saving for?'**
  String get goalsEmpty;

  /// No description provided for @goalsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'A trip, a gift, a rainy day. Put the most important goal first, and the monthly amount is shared out in that order.'**
  String get goalsEmptyBody;

  /// No description provided for @goalsLeaves.
  ///
  /// In en, this message translates to:
  /// **'Leaves {amount} to spend in {month}'**
  String goalsLeaves(String amount, String month);

  /// No description provided for @goalsAllSet.
  ///
  /// In en, this message translates to:
  /// **'{amount} set aside this month'**
  String goalsAllSet(String amount);

  /// No description provided for @goalThisMonth.
  ///
  /// In en, this message translates to:
  /// **'this month'**
  String get goalThisMonth;

  /// No description provided for @goalThisMonthDone.
  ///
  /// In en, this message translates to:
  /// **'set aside'**
  String get goalThisMonthDone;

  /// No description provided for @goalNeedsNow.
  ///
  /// In en, this message translates to:
  /// **'needs {amount}'**
  String goalNeedsNow(String amount);

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// No description provided for @goalsAmountNone.
  ///
  /// In en, this message translates to:
  /// **'Choose how much goes to goals each month.'**
  String get goalsAmountNone;

  /// No description provided for @goalsAmountChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose an amount'**
  String get goalsAmountChoose;

  /// No description provided for @goalsAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'For goals each month'**
  String get goalsAmountTitle;

  /// No description provided for @goalsAmountBody.
  ///
  /// In en, this message translates to:
  /// **'This is a plan. Money only counts as set aside when you say so.'**
  String get goalsAmountBody;

  /// No description provided for @goalsAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount a month'**
  String get goalsAmountLabel;

  /// No description provided for @paceGentle.
  ///
  /// In en, this message translates to:
  /// **'Gentle'**
  String get paceGentle;

  /// No description provided for @paceSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get paceSteady;

  /// No description provided for @paceStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get paceStrong;

  /// No description provided for @paceNote.
  ///
  /// In en, this message translates to:
  /// **'10%, 20% or 35% of what your bills leave.'**
  String get paceNote;

  /// No description provided for @setAsideAmount.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount}'**
  String setAsideAmount(String amount);

  /// No description provided for @setAsideTitle.
  ///
  /// In en, this message translates to:
  /// **'Set aside for goals'**
  String get setAsideTitle;

  /// No description provided for @goalsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} for goals'**
  String goalsWaiting(String amount);

  /// No description provided for @occasionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals and events'**
  String get occasionsTitle;

  /// No description provided for @occasionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add event'**
  String get occasionAdd;

  /// No description provided for @occasionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get occasionEdit;

  /// No description provided for @occasionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Plan a festival or a wedding'**
  String get occasionsEmpty;

  /// No description provided for @occasionsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'One budget with its own list of costs.'**
  String get occasionsEmptyBody;

  /// No description provided for @occasionsFinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 finished event} other{{count} finished events}}'**
  String occasionsFinished(int count);

  /// No description provided for @occasionGone.
  ///
  /// In en, this message translates to:
  /// **'This event is no longer here.'**
  String get occasionGone;

  /// No description provided for @occasionDiwali.
  ///
  /// In en, this message translates to:
  /// **'Diwali'**
  String get occasionDiwali;

  /// No description provided for @occasionEid.
  ///
  /// In en, this message translates to:
  /// **'Eid'**
  String get occasionEid;

  /// No description provided for @occasionChristmas.
  ///
  /// In en, this message translates to:
  /// **'Christmas'**
  String get occasionChristmas;

  /// No description provided for @occasionDurgaPuja.
  ///
  /// In en, this message translates to:
  /// **'Durga Puja'**
  String get occasionDurgaPuja;

  /// No description provided for @occasionOnam.
  ///
  /// In en, this message translates to:
  /// **'Onam'**
  String get occasionOnam;

  /// No description provided for @occasionPongal.
  ///
  /// In en, this message translates to:
  /// **'Pongal'**
  String get occasionPongal;

  /// No description provided for @occasionWedding.
  ///
  /// In en, this message translates to:
  /// **'Wedding'**
  String get occasionWedding;

  /// No description provided for @occasionHousewarming.
  ///
  /// In en, this message translates to:
  /// **'Housewarming'**
  String get occasionHousewarming;

  /// No description provided for @occasionBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get occasionBirthday;

  /// No description provided for @occasionTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip'**
  String get occasionTrip;

  /// No description provided for @occasionOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get occasionOther;

  /// No description provided for @occasionWhat.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get occasionWhat;

  /// No description provided for @occasionBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get occasionBudget;

  /// No description provided for @occasionBudgetHidden.
  ///
  /// In en, this message translates to:
  /// **'While amounts are hidden, the budget of last time does not come along.'**
  String get occasionBudgetHidden;

  /// No description provided for @occasionStart.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get occasionStart;

  /// No description provided for @occasionStartMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the day it begins.'**
  String get occasionStartMissing;

  /// No description provided for @occasionEnd.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get occasionEnd;

  /// No description provided for @occasionCostsPick.
  ///
  /// In en, this message translates to:
  /// **'Costs to begin with'**
  String get occasionCostsPick;

  /// No description provided for @occasionCostsPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap one to leave it out. You can add your own later, and amounts too.'**
  String get occasionCostsPickHint;

  /// No description provided for @occasionCostsCopied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cost comes along, as you planned it last time.} other{{count} costs come along, as you planned them last time.}}'**
  String occasionCostsCopied(int count);

  /// No description provided for @occasionCostsPaid.
  ///
  /// In en, this message translates to:
  /// **'Keep the name, and you see beside them what you really paid.'**
  String get occasionCostsPaid;

  /// No description provided for @occasionDateMoves.
  ///
  /// In en, this message translates to:
  /// **'Many festivals fall on another day each year, so check the date.'**
  String get occasionDateMoves;

  /// No description provided for @occasionOnlyGroups.
  ///
  /// In en, this message translates to:
  /// **'This only groups what you spend. It never changes what is left this month.'**
  String get occasionOnlyGroups;

  /// No description provided for @costClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get costClothes;

  /// No description provided for @costSweets.
  ///
  /// In en, this message translates to:
  /// **'Sweets and snacks'**
  String get costSweets;

  /// No description provided for @costGifts.
  ///
  /// In en, this message translates to:
  /// **'Gifts'**
  String get costGifts;

  /// No description provided for @costLights.
  ///
  /// In en, this message translates to:
  /// **'Lights and decorations'**
  String get costLights;

  /// No description provided for @costDecorations.
  ///
  /// In en, this message translates to:
  /// **'Decorations'**
  String get costDecorations;

  /// No description provided for @costFlowers.
  ///
  /// In en, this message translates to:
  /// **'Flowers'**
  String get costFlowers;

  /// No description provided for @costPujaItems.
  ///
  /// In en, this message translates to:
  /// **'Puja items'**
  String get costPujaItems;

  /// No description provided for @costCrackers.
  ///
  /// In en, this message translates to:
  /// **'Crackers'**
  String get costCrackers;

  /// No description provided for @costCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and painting'**
  String get costCleaning;

  /// No description provided for @costHelpers.
  ///
  /// In en, this message translates to:
  /// **'Gifts for house help'**
  String get costHelpers;

  /// No description provided for @costTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get costTravel;

  /// No description provided for @costFeast.
  ///
  /// In en, this message translates to:
  /// **'Festive meal'**
  String get costFeast;

  /// No description provided for @costEidi.
  ///
  /// In en, this message translates to:
  /// **'Eidi'**
  String get costEidi;

  /// No description provided for @costCharity.
  ///
  /// In en, this message translates to:
  /// **'Charity'**
  String get costCharity;

  /// No description provided for @costTree.
  ///
  /// In en, this message translates to:
  /// **'Tree and decorations'**
  String get costTree;

  /// No description provided for @costCake.
  ///
  /// In en, this message translates to:
  /// **'Cake'**
  String get costCake;

  /// No description provided for @costPandal.
  ///
  /// In en, this message translates to:
  /// **'Puja contribution'**
  String get costPandal;

  /// No description provided for @costEatingOut.
  ///
  /// In en, this message translates to:
  /// **'Eating out'**
  String get costEatingOut;

  /// No description provided for @costPotAndRice.
  ///
  /// In en, this message translates to:
  /// **'Pot, rice and sugarcane'**
  String get costPotAndRice;

  /// No description provided for @costHall.
  ///
  /// In en, this message translates to:
  /// **'Hall'**
  String get costHall;

  /// No description provided for @costCatering.
  ///
  /// In en, this message translates to:
  /// **'Food and catering'**
  String get costCatering;

  /// No description provided for @costJewellery.
  ///
  /// In en, this message translates to:
  /// **'Jewellery'**
  String get costJewellery;

  /// No description provided for @costPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos and video'**
  String get costPhotos;

  /// No description provided for @costInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get costInvitations;

  /// No description provided for @costPriest.
  ///
  /// In en, this message translates to:
  /// **'Priest and ceremony'**
  String get costPriest;

  /// No description provided for @costMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get costMusic;

  /// No description provided for @costMakeUp.
  ///
  /// In en, this message translates to:
  /// **'Make-up and mehndi'**
  String get costMakeUp;

  /// No description provided for @costGuestStay.
  ///
  /// In en, this message translates to:
  /// **'Rooms and travel for guests'**
  String get costGuestStay;

  /// No description provided for @costReturnGifts.
  ///
  /// In en, this message translates to:
  /// **'Return gifts'**
  String get costReturnGifts;

  /// No description provided for @costFurniture.
  ///
  /// In en, this message translates to:
  /// **'Things for the new home'**
  String get costFurniture;

  /// No description provided for @costTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get costTickets;

  /// No description provided for @costStay.
  ///
  /// In en, this message translates to:
  /// **'Hotel or stay'**
  String get costStay;

  /// No description provided for @costLocalTravel.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get costLocalTravel;

  /// No description provided for @costSights.
  ///
  /// In en, this message translates to:
  /// **'Things to do'**
  String get costSights;

  /// No description provided for @costSouvenirs.
  ///
  /// In en, this message translates to:
  /// **'Shopping and souvenirs'**
  String get costSouvenirs;

  /// No description provided for @occasionDaysToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Tomorrow} other{{count} days to go}}'**
  String occasionDaysToGo(int count);

  /// No description provided for @occasionDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {count}'**
  String occasionDayOf(int day, int count);

  /// No description provided for @occasionDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Ended yesterday} other{Ended {count} days ago}}'**
  String occasionDaysAgo(int count);

  /// No description provided for @occasionSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent so far'**
  String get occasionSpent;

  /// No description provided for @occasionSpentAll.
  ///
  /// In en, this message translates to:
  /// **'Spent in all'**
  String get occasionSpentAll;

  /// No description provided for @occasionOfBudget.
  ///
  /// In en, this message translates to:
  /// **'of {amount} budget'**
  String occasionOfBudget(String amount);

  /// No description provided for @occasionOfPlanned.
  ///
  /// In en, this message translates to:
  /// **'of {amount} planned'**
  String occasionOfPlanned(String amount);

  /// No description provided for @occasionSpentOf.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent of {total}'**
  String occasionSpentOf(String amount, String total);

  /// No description provided for @occasionSpentOnly.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent'**
  String occasionSpentOnly(String amount);

  /// No description provided for @occasionWillSpare.
  ///
  /// In en, this message translates to:
  /// **'If the rest costs what you planned, {amount} of the budget will be free.'**
  String occasionWillSpare(String amount);

  /// No description provided for @occasionWillFit.
  ///
  /// In en, this message translates to:
  /// **'If the rest costs what you planned, it fits the budget exactly.'**
  String get occasionWillFit;

  /// No description provided for @occasionWillOver.
  ///
  /// In en, this message translates to:
  /// **'If the rest costs what you planned, it will be {amount} over the budget.'**
  String occasionWillOver(String amount);

  /// No description provided for @occasionSpare.
  ///
  /// In en, this message translates to:
  /// **'{amount} of the budget is still free'**
  String occasionSpare(String amount);

  /// No description provided for @occasionIsOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over the budget'**
  String occasionIsOver(String amount);

  /// No description provided for @occasionUnder.
  ///
  /// In en, this message translates to:
  /// **'{amount} under the budget'**
  String occasionUnder(String amount);

  /// No description provided for @occasionExact.
  ///
  /// In en, this message translates to:
  /// **'Exactly the budget'**
  String get occasionExact;

  /// No description provided for @occasionPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned in all'**
  String get occasionPlanned;

  /// No description provided for @occasionStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get occasionStillOpen;

  /// No description provided for @occasionElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Other expenses'**
  String get occasionElsewhere;

  /// No description provided for @occasionElsewhereHint.
  ///
  /// In en, this message translates to:
  /// **'Not for one of the costs above'**
  String get occasionElsewhereHint;

  /// No description provided for @occasionCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get occasionCosts;

  /// No description provided for @occasionCostAdd.
  ///
  /// In en, this message translates to:
  /// **'Add cost'**
  String get occasionCostAdd;

  /// No description provided for @occasionCostNew.
  ///
  /// In en, this message translates to:
  /// **'New cost'**
  String get occasionCostNew;

  /// No description provided for @occasionCostEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit cost'**
  String get occasionCostEdit;

  /// No description provided for @occasionCostsNone.
  ///
  /// In en, this message translates to:
  /// **'List what you will need, such as clothes or food. Amounts can wait.'**
  String get occasionCostsNone;

  /// No description provided for @occasionCostSettle.
  ///
  /// In en, this message translates to:
  /// **'{name}: nothing more to pay'**
  String occasionCostSettle(String name);

  /// No description provided for @occasionCostSpend.
  ///
  /// In en, this message translates to:
  /// **'Add an expense for {name}'**
  String occasionCostSpend(String name);

  /// No description provided for @occasionCostPlan.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get occasionCostPlan;

  /// No description provided for @occasionCostNoAmount.
  ///
  /// In en, this message translates to:
  /// **'No amount yet'**
  String get occasionCostNoAmount;

  /// No description provided for @occasionCostOpen.
  ///
  /// In en, this message translates to:
  /// **'{amount} still open'**
  String occasionCostOpen(String amount);

  /// No description provided for @occasionCostOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than planned'**
  String occasionCostOver(String amount);

  /// No description provided for @occasionCostUnder.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than planned'**
  String occasionCostUnder(String amount);

  /// No description provided for @occasionCostExact.
  ///
  /// In en, this message translates to:
  /// **'As planned'**
  String get occasionCostExact;

  /// No description provided for @occasionCostPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get occasionCostPaid;

  /// No description provided for @occasionCostNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid'**
  String get occasionCostNothing;

  /// No description provided for @occasionCostLast.
  ///
  /// In en, this message translates to:
  /// **'{amount} last time'**
  String occasionCostLast(String amount);

  /// No description provided for @occasionCostLastPaid.
  ///
  /// In en, this message translates to:
  /// **'Last time you paid {amount} for it.'**
  String occasionCostLastPaid(String amount);

  /// No description provided for @occasionCostUseLast.
  ///
  /// In en, this message translates to:
  /// **'Plan the same'**
  String get occasionCostUseLast;

  /// No description provided for @occasionCostSoFar.
  ///
  /// In en, this message translates to:
  /// **'Paid so far: {amount}'**
  String occasionCostSoFar(String amount);

  /// No description provided for @occasionCostSettled.
  ///
  /// In en, this message translates to:
  /// **'{name}: settled'**
  String occasionCostSettled(String name);

  /// No description provided for @occasionCostReopened.
  ///
  /// In en, this message translates to:
  /// **'{name}: open again'**
  String occasionCostReopened(String name);

  /// No description provided for @occasionCostDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} removed. What you paid for it still counts here.'**
  String occasionCostDeleted(String name);

  /// No description provided for @occasionCostRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String occasionCostRemoved(String name);

  /// No description provided for @occasionExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get occasionExpenses;

  /// No description provided for @occasionExpensesNone.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get occasionExpensesNone;

  /// No description provided for @occasionExpensesNoneBody.
  ///
  /// In en, this message translates to:
  /// **'What you add from here is listed here and counts for its cost.'**
  String get occasionExpensesNoneBody;

  /// No description provided for @occasionPick.
  ///
  /// In en, this message translates to:
  /// **'Choose earlier ones'**
  String get occasionPick;

  /// No description provided for @occasionPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose expenses'**
  String get occasionPickTitle;

  /// No description provided for @occasionPickFor.
  ///
  /// In en, this message translates to:
  /// **'What were they for?'**
  String get occasionPickFor;

  /// No description provided for @occasionPickHint.
  ///
  /// In en, this message translates to:
  /// **'You can search for notes, categories and amounts.'**
  String get occasionPickHint;

  /// No description provided for @occasionPickNone.
  ///
  /// In en, this message translates to:
  /// **'Every expense belongs to an event already, or there is none yet.'**
  String get occasionPickNone;

  /// No description provided for @occasionPickAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose expenses} =1{Add 1 expense} other{Add {count} expenses}}'**
  String occasionPickAdd(int count);

  /// No description provided for @occasionPicked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense added} other{{count} expenses added}} to {name}'**
  String occasionPicked(int count, String name);

  /// No description provided for @occasionWhole.
  ///
  /// In en, this message translates to:
  /// **'The event as a whole'**
  String get occasionWhole;

  /// No description provided for @occasionSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving up'**
  String get occasionSaving;

  /// No description provided for @occasionSave.
  ///
  /// In en, this message translates to:
  /// **'Save up for it'**
  String get occasionSave;

  /// No description provided for @occasionSaveBody.
  ///
  /// In en, this message translates to:
  /// **'A goal gets a little each month and can pay for these expenses.'**
  String get occasionSaveBody;

  /// No description provided for @occasionGoalNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new goal'**
  String get occasionGoalNew;

  /// No description provided for @occasionGoalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get occasionGoalNone;

  /// No description provided for @occasionGoalChange.
  ///
  /// In en, this message translates to:
  /// **'Choose another goal'**
  String get occasionGoalChange;

  /// No description provided for @occasionGoalSet.
  ///
  /// In en, this message translates to:
  /// **'{goal} now saves for {name}'**
  String occasionGoalSet(String goal, String name);

  /// No description provided for @occasionGoalUnset.
  ///
  /// In en, this message translates to:
  /// **'No goal saves for {name} any more'**
  String occasionGoalUnset(String name);

  /// No description provided for @occasionGoalLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} is still in the goal {name}. You decide on its page what happens with it.'**
  String occasionGoalLeft(String amount, String name);

  /// No description provided for @occasionOver.
  ///
  /// In en, this message translates to:
  /// **'Is {name} over?'**
  String occasionOver(String name);

  /// No description provided for @occasionOverBody.
  ///
  /// In en, this message translates to:
  /// **'Finish it to see what it cost in the end.'**
  String get occasionOverBody;

  /// No description provided for @occasionFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish this event'**
  String get occasionFinish;

  /// No description provided for @occasionFinishShort.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get occasionFinishShort;

  /// No description provided for @occasionFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish {name}'**
  String occasionFinishTitle(String name);

  /// No description provided for @occasionFinishBody.
  ///
  /// In en, this message translates to:
  /// **'It stays here to look at, and helps you plan the next one.'**
  String get occasionFinishBody;

  /// No description provided for @occasionFinishOpen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cost is not settled yet.} other{{count} costs are not settled yet.}}'**
  String occasionFinishOpen(int count);

  /// No description provided for @occasionMost.
  ///
  /// In en, this message translates to:
  /// **'Most of it went to'**
  String get occasionMost;

  /// No description provided for @occasionDone.
  ///
  /// In en, this message translates to:
  /// **'{name}: finished'**
  String occasionDone(String name);

  /// No description provided for @occasionReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get occasionReopen;

  /// No description provided for @occasionReopened.
  ///
  /// In en, this message translates to:
  /// **'{name}: open again'**
  String occasionReopened(String name);

  /// No description provided for @occasionNext.
  ///
  /// In en, this message translates to:
  /// **'Plan the next one'**
  String get occasionNext;

  /// No description provided for @occasionDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove this event'**
  String get occasionDelete;

  /// No description provided for @occasionDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} removed. Its expenses are still there.'**
  String occasionDeleted(String name);

  /// No description provided for @occasionForOne.
  ///
  /// In en, this message translates to:
  /// **'For {name}?'**
  String occasionForOne(String name);

  /// No description provided for @occasionForAny.
  ///
  /// In en, this message translates to:
  /// **'For an event?'**
  String get occasionForAny;

  /// No description provided for @occasionFor.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String occasionFor(String name);

  /// No description provided for @occasionForCost.
  ///
  /// In en, this message translates to:
  /// **'For {name}: {cost}'**
  String occasionForCost(String name, String cost);

  /// No description provided for @occasionAsk.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get occasionAsk;

  /// No description provided for @occasionNotFor.
  ///
  /// In en, this message translates to:
  /// **'Not for an event'**
  String get occasionNotFor;

  /// No description provided for @goalCover.
  ///
  /// In en, this message translates to:
  /// **'Cover this from a goal'**
  String get goalCover;

  /// No description provided for @goalTarget.
  ///
  /// In en, this message translates to:
  /// **'How much do you need?'**
  String get goalTarget;

  /// No description provided for @goalOpening.
  ///
  /// In en, this message translates to:
  /// **'Already saved, if any'**
  String get goalOpening;

  /// No description provided for @goalPace.
  ///
  /// In en, this message translates to:
  /// **'How do you want to save?'**
  String get goalPace;

  /// No description provided for @goalByDate.
  ///
  /// In en, this message translates to:
  /// **'By a date'**
  String get goalByDate;

  /// No description provided for @goalDate.
  ///
  /// In en, this message translates to:
  /// **'Ready by'**
  String get goalDate;

  /// No description provided for @goalByMonth.
  ///
  /// In en, this message translates to:
  /// **'Each month'**
  String get goalByMonth;

  /// No description provided for @goalLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get goalLater;

  /// No description provided for @goalMonthly.
  ///
  /// In en, this message translates to:
  /// **'Amount a month'**
  String get goalMonthly;

  /// No description provided for @goalRepeat.
  ///
  /// In en, this message translates to:
  /// **'Comes again'**
  String get goalRepeat;

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String everyMonths(int count);

  /// No description provided for @goalEffect.
  ///
  /// In en, this message translates to:
  /// **'That is {amount} a month, ready in {month}.'**
  String goalEffect(String amount, String month);

  /// No description provided for @goalNoBank.
  ///
  /// In en, this message translates to:
  /// **'Spendlight only keeps count. It moves no money.'**
  String get goalNoBank;

  /// No description provided for @goalInIt.
  ///
  /// In en, this message translates to:
  /// **'In this goal now'**
  String get goalInIt;

  /// No description provided for @goalHolds.
  ///
  /// In en, this message translates to:
  /// **'{amount} in it now'**
  String goalHolds(String amount);

  /// No description provided for @goalSoFar.
  ///
  /// In en, this message translates to:
  /// **'Set aside so far'**
  String get goalSoFar;

  /// No description provided for @goalOf.
  ///
  /// In en, this message translates to:
  /// **'of {amount}'**
  String goalOf(String amount);

  /// No description provided for @goalAMonth.
  ///
  /// In en, this message translates to:
  /// **'a month'**
  String get goalAMonth;

  /// No description provided for @goalLess.
  ///
  /// In en, this message translates to:
  /// **'Less each month'**
  String get goalLess;

  /// No description provided for @goalMore.
  ///
  /// In en, this message translates to:
  /// **'More each month'**
  String get goalMore;

  /// No description provided for @goalPaceSaved.
  ///
  /// In en, this message translates to:
  /// **'Now {amount} a month'**
  String goalPaceSaved(String amount);

  /// No description provided for @goalNeededBy.
  ///
  /// In en, this message translates to:
  /// **'You need it by {date}'**
  String goalNeededBy(String date);

  /// No description provided for @goalGets.
  ///
  /// In en, this message translates to:
  /// **'It gets {amount} this month'**
  String goalGets(String amount);

  /// No description provided for @goalPausedBody.
  ///
  /// In en, this message translates to:
  /// **'No money is planned for it.'**
  String get goalPausedBody;

  /// No description provided for @goalSpentOn.
  ///
  /// In en, this message translates to:
  /// **'Spent on this'**
  String get goalSpentOn;

  /// No description provided for @goalKept.
  ///
  /// In en, this message translates to:
  /// **'Kept for a bill'**
  String get goalKept;

  /// No description provided for @goalNext.
  ///
  /// In en, this message translates to:
  /// **'Plan the next one'**
  String get goalNext;

  /// No description provided for @goalNextFor.
  ///
  /// In en, this message translates to:
  /// **'A new one, ready by {date}'**
  String goalNextFor(String date);

  /// No description provided for @goalAddMoney.
  ///
  /// In en, this message translates to:
  /// **'Add money'**
  String get goalAddMoney;

  /// No description provided for @goalTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take money out'**
  String get goalTakeOut;

  /// No description provided for @goalTakeOutShort.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get goalTakeOutShort;

  /// No description provided for @goalPause.
  ///
  /// In en, this message translates to:
  /// **'Pause this goal'**
  String get goalPause;

  /// No description provided for @goalResume.
  ///
  /// In en, this message translates to:
  /// **'Resume this goal'**
  String get goalResume;

  /// No description provided for @goalEnd.
  ///
  /// In en, this message translates to:
  /// **'End this goal'**
  String get goalEnd;

  /// No description provided for @goalEnded.
  ///
  /// In en, this message translates to:
  /// **'{name}: ended'**
  String goalEnded(String name);

  /// No description provided for @goalHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get goalHistory;

  /// No description provided for @goalChartNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get goalChartNow;

  /// No description provided for @goalSetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get goalSetAside;

  /// No description provided for @takeOutAmount.
  ///
  /// In en, this message translates to:
  /// **'Take out {amount}'**
  String takeOutAmount(String amount);

  /// No description provided for @saveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount}'**
  String saveAmount(String amount);

  /// No description provided for @goalTakenOut.
  ///
  /// In en, this message translates to:
  /// **'Taken out'**
  String get goalTakenOut;

  /// No description provided for @goalPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get goalPurchase;

  /// No description provided for @goalMoveSpent.
  ///
  /// In en, this message translates to:
  /// **'This money is no longer in the goal, or is kept for a bill, so this line has to stay.'**
  String get goalMoveSpent;

  /// No description provided for @goalMoveRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the history'**
  String get goalMoveRemoved;

  /// No description provided for @goalMoneyFreed.
  ///
  /// In en, this message translates to:
  /// **'The money is back in this month'**
  String get goalMoneyFreed;

  /// No description provided for @goalMoneyAdded.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get goalMoneyAdded;

  /// No description provided for @goalFree.
  ///
  /// In en, this message translates to:
  /// **'Take out the remaining {amount}'**
  String goalFree(String amount);

  /// No description provided for @goalNotEnough.
  ///
  /// In en, this message translates to:
  /// **'There is not that much in the goal.'**
  String get goalNotEnough;

  /// No description provided for @goalFrom.
  ///
  /// In en, this message translates to:
  /// **'Take it from'**
  String get goalFrom;

  /// No description provided for @goalWithAmount.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}'**
  String goalWithAmount(String name, String amount);

  /// No description provided for @goalLeftAfter.
  ///
  /// In en, this message translates to:
  /// **'Left to spend after this: {amount}'**
  String goalLeftAfter(String amount);

  /// No description provided for @goalEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should the {amount} go?'**
  String goalEndTitle(String amount);

  /// No description provided for @goalEndMonth.
  ///
  /// In en, this message translates to:
  /// **'Back into this month'**
  String get goalEndMonth;

  /// No description provided for @goalEndOther.
  ///
  /// In en, this message translates to:
  /// **'To {name}'**
  String goalEndOther(String name);

  /// No description provided for @goalEndKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it saved'**
  String get goalEndKeep;

  /// No description provided for @needs.
  ///
  /// In en, this message translates to:
  /// **'Needs'**
  String get needs;

  /// No description provided for @wants.
  ///
  /// In en, this message translates to:
  /// **'Wants'**
  String get wants;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @budgetTitle.
  ///
  /// In en, this message translates to:
  /// **'{month}\'s limits'**
  String budgetTitle(String month);

  /// No description provided for @budgetChange.
  ///
  /// In en, this message translates to:
  /// **'Change limits'**
  String get budgetChange;

  /// No description provided for @budgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set limits'**
  String get budgetSet;

  /// No description provided for @budgetCategory.
  ///
  /// In en, this message translates to:
  /// **'Limit a category'**
  String get budgetCategory;

  /// No description provided for @budgetBody.
  ///
  /// In en, this message translates to:
  /// **'Limits are a guide. They are shown in Plan and never change what is left to spend.'**
  String get budgetBody;

  /// No description provided for @budgetFromMine.
  ///
  /// In en, this message translates to:
  /// **'From last month'**
  String get budgetFromMine;

  /// No description provided for @budgetNoLimits.
  ///
  /// In en, this message translates to:
  /// **'No limits'**
  String get budgetNoLimits;

  /// No description provided for @budgetNeedsLow.
  ///
  /// In en, this message translates to:
  /// **'Your bills for needs alone are {amount}, which is more than this.'**
  String budgetNeedsLow(String amount);

  /// No description provided for @budgetSavingsNote.
  ///
  /// In en, this message translates to:
  /// **'Savings is the same amount as the one for goals each month.'**
  String get budgetSavingsNote;

  /// No description provided for @budgetLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit a month'**
  String get budgetLimit;

  /// No description provided for @budgetRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this limit'**
  String get budgetRemove;

  /// No description provided for @percentOfPay.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of your salary'**
  String percentOfPay(int percent);

  /// No description provided for @payFrom.
  ///
  /// In en, this message translates to:
  /// **'Pay from'**
  String get payFrom;

  /// No description provided for @payFromMonth.
  ///
  /// In en, this message translates to:
  /// **'This month\'s money'**
  String get payFromMonth;

  /// No description provided for @goalPaysPart.
  ///
  /// In en, this message translates to:
  /// **'The goal pays {goal}. The other {rest} comes from this month.'**
  String goalPaysPart(String goal, String rest);

  /// No description provided for @goalPaysOnce.
  ///
  /// In en, this message translates to:
  /// **'Only for this month. Copies are paid from the month again.'**
  String get goalPaysOnce;

  /// No description provided for @fromGoal.
  ///
  /// In en, this message translates to:
  /// **'{amount} from a goal'**
  String fromGoal(String amount);

  /// No description provided for @paidFromGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals paid another {amount}. That was counted when it was set aside.'**
  String paidFromGoals(String amount);

  /// No description provided for @leftToGoal.
  ///
  /// In en, this message translates to:
  /// **'Put it into {name}'**
  String leftToGoal(String name);

  /// No description provided for @incomeFor.
  ///
  /// In en, this message translates to:
  /// **'Where should it go?'**
  String get incomeFor;

  /// No description provided for @incomeForMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get incomeForMonth;

  /// No description provided for @balanceWithGoals.
  ///
  /// In en, this message translates to:
  /// **'This includes the {amount} I have for goals'**
  String balanceWithGoals(String amount);

  /// No description provided for @everyYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get everyYear;

  /// No description provided for @everyTwoYears.
  ///
  /// In en, this message translates to:
  /// **'Every 2 years'**
  String get everyTwoYears;

  /// No description provided for @goalNeedsMonthly.
  ///
  /// In en, this message translates to:
  /// **'Needs {amount} a month'**
  String goalNeedsMonthly(String amount);

  /// No description provided for @goalEffectAlone.
  ///
  /// In en, this message translates to:
  /// **'That is {amount} a month. After saving, choose how much goes to goals each month to see when it is ready.'**
  String goalEffectAlone(String amount);

  /// No description provided for @goalEffectNoRoom.
  ///
  /// In en, this message translates to:
  /// **'That is {amount} a month, but the goals above it use up the monthly amount.'**
  String goalEffectNoRoom(String amount);

  /// No description provided for @goalEffectShort.
  ///
  /// In en, this message translates to:
  /// **'That is {amount} a month. With the amount you have for goals now, it is ready in {month}.'**
  String goalEffectShort(String amount, String month);

  /// No description provided for @goalsNoSalary.
  ///
  /// In en, this message translates to:
  /// **'Goals wait for this month\'s salary. It is missing or marked as late.'**
  String get goalsNoSalary;

  /// No description provided for @goalsNothingLeft.
  ///
  /// In en, this message translates to:
  /// **'Bills take everything this month, so nothing is left for goals.'**
  String get goalsNothingLeft;

  /// No description provided for @goalsLittleLeft.
  ///
  /// In en, this message translates to:
  /// **'After bills, only {amount} is left for goals this month.'**
  String goalsLittleLeft(String amount);

  /// No description provided for @goalStillToPay.
  ///
  /// In en, this message translates to:
  /// **'{date}, still to pay'**
  String goalStillToPay(String date);

  /// No description provided for @goalGone.
  ///
  /// In en, this message translates to:
  /// **'This goal is no longer here.'**
  String get goalGone;

  /// No description provided for @goalNextBody.
  ///
  /// In en, this message translates to:
  /// **'This goal ends, and a new one starts for the next time.'**
  String get goalNextBody;

  /// No description provided for @goalNextBodyDate.
  ///
  /// In en, this message translates to:
  /// **'This goal ends, and a new one starts for {date}.'**
  String goalNextBodyDate(String date);

  /// No description provided for @goalNextMoney.
  ///
  /// In en, this message translates to:
  /// **'The {amount} still in it moves along.'**
  String goalNextMoney(String amount);

  /// No description provided for @goalNextGo.
  ///
  /// In en, this message translates to:
  /// **'Start it'**
  String get goalNextGo;

  /// No description provided for @goalNextDone.
  ///
  /// In en, this message translates to:
  /// **'The next one has started'**
  String get goalNextDone;

  /// No description provided for @paceNeeded.
  ///
  /// In en, this message translates to:
  /// **'What your goals need'**
  String get paceNeeded;

  /// No description provided for @moneyBackGoal.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back into {goal}, because that paid for it. What is left to spend stays the same.'**
  String moneyBackGoal(String amount, String goal);

  /// No description provided for @moneyBackPart.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back into {goal}, because that paid for it first. Only the rest lowers this month\'s spending.'**
  String moneyBackPart(String amount, String goal);

  /// No description provided for @intoGoal.
  ///
  /// In en, this message translates to:
  /// **'{amount} into a goal'**
  String intoGoal(String amount);

  /// No description provided for @debtLent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get debtLent;

  /// No description provided for @debtGotBack.
  ///
  /// In en, this message translates to:
  /// **'Got back'**
  String get debtGotBack;

  /// No description provided for @debtBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get debtBorrowed;

  /// No description provided for @debtPaidBack.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get debtPaidBack;

  /// In a list, after what was lent or borrowed. It was owed already when the app was first used.
  ///
  /// In en, this message translates to:
  /// **'from before'**
  String get debtFromBefore;

  /// No description provided for @debtToGetBack.
  ///
  /// In en, this message translates to:
  /// **'You get back'**
  String get debtToGetBack;

  /// No description provided for @debtToPayBack.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get debtToPayBack;

  /// No description provided for @debtGetBackAmount.
  ///
  /// In en, this message translates to:
  /// **'You get back {amount}'**
  String debtGetBackAmount(String amount);

  /// No description provided for @debtOweAmount.
  ///
  /// In en, this message translates to:
  /// **'You owe {amount}'**
  String debtOweAmount(String amount);

  /// No description provided for @debtWithPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String debtWithPeople(int count);

  /// No description provided for @debtOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you'**
  String debtOwesYou(String name);

  /// No description provided for @debtYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe {name}'**
  String debtYouOwe(String name);

  /// No description provided for @debtAllSettled.
  ///
  /// In en, this message translates to:
  /// **'Nothing is open'**
  String get debtAllSettled;

  /// Above the people with whom nothing is open any more.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get debtSettled;

  /// No description provided for @debtEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing lent, nothing borrowed'**
  String get debtEmptyTitle;

  /// No description provided for @debtEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Write down what you lend to a friend, or borrow from one. You only type a name. Spendlight never looks at your contacts.'**
  String get debtEmptyBody;

  /// No description provided for @debtRule.
  ///
  /// In en, this message translates to:
  /// **'Money you lend is taken from what is left to spend, but it is not spending. When you get it back, it is there again.'**
  String get debtRule;

  /// No description provided for @debtRuleBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Money you borrow is added to what is left to spend, but it is not income. When you pay it back, it leaves again.'**
  String get debtRuleBorrowed;

  /// No description provided for @debtPersonGone.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer in your list.'**
  String get debtPersonGone;

  /// No description provided for @debtAllBack.
  ///
  /// In en, this message translates to:
  /// **'Got back all {amount}'**
  String debtAllBack(String amount);

  /// No description provided for @debtAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid back all {amount}'**
  String debtAllPaid(String amount);

  /// No description provided for @debtSettledWith.
  ///
  /// In en, this message translates to:
  /// **'Settled with {name}'**
  String debtSettledWith(String name);

  /// No description provided for @debtCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy a message'**
  String get debtCopy;

  /// No description provided for @debtCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied. Paste it in any chat.'**
  String get debtCopied;

  /// A message to a friend.
  ///
  /// In en, this message translates to:
  /// **'You owe me {amount}'**
  String debtMessage(String amount);

  /// A message to a friend. The reason is a note of the user, such as Dinner.
  ///
  /// In en, this message translates to:
  /// **'You owe me {amount} for {reason}'**
  String debtMessageFor(String amount, String reason);

  /// No description provided for @debtRename.
  ///
  /// In en, this message translates to:
  /// **'Change the name'**
  String get debtRename;

  /// No description provided for @debtRemovePerson.
  ///
  /// In en, this message translates to:
  /// **'Take out of the list'**
  String get debtRemovePerson;

  /// No description provided for @debtPersonRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer in the list'**
  String debtPersonRemoved(String name);

  /// No description provided for @debtNotSettled.
  ///
  /// In en, this message translates to:
  /// **'Something is open again, so {name} stays in the list.'**
  String debtNotSettled(String name);

  /// No description provided for @debtNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Somebody else has this name already'**
  String get debtNameTaken;

  /// No description provided for @debtNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Just type it. Your contacts are never read.'**
  String get debtNameHelper;

  /// No description provided for @debtNote.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get debtNote;

  /// No description provided for @debtWhat.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get debtWhat;

  /// No description provided for @debtBefore.
  ///
  /// In en, this message translates to:
  /// **'From before'**
  String get debtBefore;

  /// No description provided for @debtBeforeHint.
  ///
  /// In en, this message translates to:
  /// **'It was owed already, so what is left this month stays the same.'**
  String get debtBeforeHint;

  /// No description provided for @debtLentHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} less is left to spend until you get it back. It is not spending.'**
  String debtLentHint(String amount);

  /// No description provided for @debtGotBackHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} more is left to spend. It was yours before, so it is not income.'**
  String debtGotBackHint(String amount);

  /// No description provided for @debtBorrowedHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} more is left to spend until you pay it back. It is not income.'**
  String debtBorrowedHint(String amount);

  /// No description provided for @debtPaidBackHint.
  ///
  /// In en, this message translates to:
  /// **'{amount} less is left to spend. You only had it for a while, so it is not spending.'**
  String debtPaidBackHint(String amount);

  /// No description provided for @debtThenOwesYou.
  ///
  /// In en, this message translates to:
  /// **'{name} then owes you {amount}.'**
  String debtThenOwesYou(String name, String amount);

  /// No description provided for @debtThenYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You then owe {name} {amount}.'**
  String debtThenYouOwe(String name, String amount);

  /// No description provided for @debtThenSettled.
  ///
  /// In en, this message translates to:
  /// **'Nothing is open with {name} then.'**
  String debtThenSettled(String name);

  /// The kinds are lent, gotBack, borrowed and paidBack. Keep these words as they are.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, lent{{amount} lent to {name}} gotBack{{amount} back from {name}} borrowed{{amount} borrowed from {name}} other{{amount} paid back to {name}}}'**
  String debtSaved(String kind, String amount, String name);

  /// No description provided for @splitBill.
  ///
  /// In en, this message translates to:
  /// **'Split a bill'**
  String get splitBill;

  /// In a list, after an expense that is only the user's part of a bill.
  ///
  /// In en, this message translates to:
  /// **'Your share'**
  String get splitYourShare;

  /// No description provided for @splitWhole.
  ///
  /// In en, this message translates to:
  /// **'The whole bill'**
  String get splitWhole;

  /// No description provided for @splitIPaid.
  ///
  /// In en, this message translates to:
  /// **'I paid'**
  String get splitIPaid;

  /// No description provided for @splitSomeonePaid.
  ///
  /// In en, this message translates to:
  /// **'A friend paid'**
  String get splitSomeonePaid;

  /// No description provided for @splitWhoPaid.
  ///
  /// In en, this message translates to:
  /// **'Who paid?'**
  String get splitWhoPaid;

  /// No description provided for @splitName.
  ///
  /// In en, this message translates to:
  /// **'Name of a friend'**
  String get splitName;

  /// No description provided for @splitAdd.
  ///
  /// In en, this message translates to:
  /// **'Add this name'**
  String get splitAdd;

  /// No description provided for @splitTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out {name}'**
  String splitTakeOut(String name);

  /// No description provided for @splitEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal parts'**
  String get splitEqual;

  /// No description provided for @splitOwn.
  ///
  /// In en, this message translates to:
  /// **'Own amounts'**
  String get splitOwn;

  /// No description provided for @splitPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String splitPeople(int count);

  /// No description provided for @splitPeopleNote.
  ///
  /// In en, this message translates to:
  /// **'You are one of them'**
  String get splitPeopleNote;

  /// No description provided for @splitFewer.
  ///
  /// In en, this message translates to:
  /// **'One person less'**
  String get splitFewer;

  /// No description provided for @splitMore.
  ///
  /// In en, this message translates to:
  /// **'One person more'**
  String get splitMore;

  /// No description provided for @splitYourPart.
  ///
  /// In en, this message translates to:
  /// **'Your part'**
  String get splitYourPart;

  /// No description provided for @splitLentHint.
  ///
  /// In en, this message translates to:
  /// **'Only your {own} is spending. The other {lent} is lent, and is there again when they pay you back.'**
  String splitLentHint(String own, String lent);

  /// No description provided for @splitOwedHint.
  ///
  /// In en, this message translates to:
  /// **'Your {own} is spending, and you owe it to {name}. What is left goes down when you pay it back.'**
  String splitOwedHint(String own, String name);

  /// No description provided for @splitNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Add who shares the bill with you.'**
  String get splitNeedsName;

  /// No description provided for @splitNeedsPayer.
  ///
  /// In en, this message translates to:
  /// **'Enter who paid.'**
  String get splitNeedsPayer;

  /// No description provided for @splitTooMuch.
  ///
  /// In en, this message translates to:
  /// **'The parts of the others are too large. Nothing of the bill is left for you.'**
  String get splitTooMuch;

  /// No description provided for @splitTooSmall.
  ///
  /// In en, this message translates to:
  /// **'This bill is too small to split.'**
  String get splitTooSmall;

  /// No description provided for @splitStop.
  ///
  /// In en, this message translates to:
  /// **'Do not split'**
  String get splitStop;

  /// No description provided for @splitOnlyLend.
  ///
  /// In en, this message translates to:
  /// **'Only lend or borrow'**
  String get splitOnlyLend;

  /// No description provided for @splitPaidFor.
  ///
  /// In en, this message translates to:
  /// **'You paid for {names}'**
  String splitPaidFor(String names);

  /// No description provided for @splitPaidBy.
  ///
  /// In en, this message translates to:
  /// **'{name} paid'**
  String splitPaidBy(String name);

  /// No description provided for @splitShares.
  ///
  /// In en, this message translates to:
  /// **'Your share {own}, lent {lent}'**
  String splitShares(String own, String lent);

  /// The first part is another message, such as: ₹300 for Eating out saved
  ///
  /// In en, this message translates to:
  /// **'{saved}. {amount} lent.'**
  String splitSavedLent(String saved, String amount);

  /// The first part is another message, such as: ₹300 for Eating out saved
  ///
  /// In en, this message translates to:
  /// **'{saved}. You owe {name} {amount}.'**
  String splitSavedOwed(String saved, String name, String amount);

  /// No description provided for @splitDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted, and what was owed for it'**
  String get splitDeleted;

  /// No description provided for @splitDeletedPaid.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted. What was paid back for it is still under “Lent and borrowed”.'**
  String get splitDeletedPaid;

  /// No description provided for @splitMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'For a refund of your own share. It lowers your spending. When a friend pays you back, tap their name under “Lent and borrowed” instead.'**
  String get splitMoneyBack;

  /// No description provided for @incomeInGoal.
  ///
  /// In en, this message translates to:
  /// **'This was set aside for {goal}. If you change or delete it, the goal changes too.'**
  String incomeInGoal(String goal);

  /// No description provided for @importGoalShort.
  ///
  /// In en, this message translates to:
  /// **'Together with what is here now, a goal would have paid more than it holds. Nothing was imported.'**
  String get importGoalShort;

  /// No description provided for @goalVeryLong.
  ///
  /// In en, this message translates to:
  /// **'At this pace it takes more than 50 years.'**
  String get goalVeryLong;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders'**
  String get reminders;

  /// No description provided for @remindersTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Remind me of bills'**
  String get remindersTurnOn;

  /// No description provided for @remindersHint.
  ///
  /// In en, this message translates to:
  /// **'Your phone shows them, also while Spendlight is locked.'**
  String get remindersHint;

  /// No description provided for @remindersOffTitle.
  ///
  /// In en, this message translates to:
  /// **'No bill slips by'**
  String get remindersOffTitle;

  /// No description provided for @remindersOffBody.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder the day before one is due, or whenever suits you.'**
  String get remindersOffBody;

  /// No description provided for @remindersBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone does not let Spendlight show notifications, so reminders cannot arrive.'**
  String get remindersBlocked;

  /// No description provided for @remindersStopped.
  ///
  /// In en, this message translates to:
  /// **'Your phone stops Spendlight in the background, so reminders will not arrive.'**
  String get remindersStopped;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @reminderNone.
  ///
  /// In en, this message translates to:
  /// **'No bills to remind you of right now.'**
  String get reminderNone;

  /// No description provided for @reminderNext.
  ///
  /// In en, this message translates to:
  /// **'Next reminder: {date}, around {time}'**
  String reminderNext(String date, String time);

  /// No description provided for @remindersNoDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill has no due day, so it gets no reminder} other{{count} bills have no due day, so they get no reminder}}'**
  String remindersNoDay(int count);

  /// No description provided for @remindersWhen.
  ///
  /// In en, this message translates to:
  /// **'How long before the due day'**
  String get remindersWhen;

  /// No description provided for @onTheDay.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get onTheDay;

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysShort(int count);

  /// No description provided for @daysBefore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{count} days before}}'**
  String daysBefore(int count);

  /// No description provided for @remindersTime.
  ///
  /// In en, this message translates to:
  /// **'Around {time}'**
  String remindersTime(String time);

  /// No description provided for @remindersTimeHint.
  ///
  /// In en, this message translates to:
  /// **'To save battery, your phone may show it a little later.'**
  String get remindersTimeHint;

  /// No description provided for @remindersNewMonth.
  ///
  /// In en, this message translates to:
  /// **'Also remind me to set up a new month'**
  String get remindersNewMonth;

  /// No description provided for @remindersShow.
  ///
  /// In en, this message translates to:
  /// **'What a reminder shows'**
  String get remindersShow;

  /// No description provided for @remindersCount.
  ///
  /// In en, this message translates to:
  /// **'Only how many bills'**
  String get remindersCount;

  /// No description provided for @remindersNames.
  ///
  /// In en, this message translates to:
  /// **'Their names'**
  String get remindersNames;

  /// No description provided for @remindersAmounts.
  ///
  /// In en, this message translates to:
  /// **'Names and amounts'**
  String get remindersAmounts;

  /// No description provided for @remindersCountNote.
  ///
  /// In en, this message translates to:
  /// **'To show this while Spendlight is locked, your phone keeps the number of bills and their dates outside the encrypted data.'**
  String get remindersCountNote;

  /// No description provided for @remindersAppHides.
  ///
  /// In en, this message translates to:
  /// **'\"Hide amounts\" is on under Settings, so reminders show only the names.'**
  String get remindersAppHides;

  /// No description provided for @remindersNamesNote.
  ///
  /// In en, this message translates to:
  /// **'To show this while Spendlight is locked, your phone keeps it outside the encrypted data. Other people may see it on your screen.'**
  String get remindersNamesNote;

  /// No description provided for @remindersMissing.
  ///
  /// In en, this message translates to:
  /// **'Reminders not arriving?'**
  String get remindersMissing;

  /// No description provided for @remindersMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps that are not in use, which also stops reminders. In the settings of your phone, let Spendlight start by itself and use the battery without limits. Reminders also need you to open Spendlight at least once every two months.'**
  String get remindersMissingBody;

  /// No description provided for @reminderTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get reminderTest;

  /// No description provided for @reminderTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder'**
  String get reminderTestTitle;

  /// No description provided for @reminderTestBody.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders can reach you.'**
  String get reminderTestBody;

  /// No description provided for @reminderTestSent.
  ///
  /// In en, this message translates to:
  /// **'Close Spendlight now. The test arrives in a minute or two.'**
  String get reminderTestSent;

  /// No description provided for @reminderHidden.
  ///
  /// In en, this message translates to:
  /// **'You have a reminder'**
  String get reminderHidden;

  /// No description provided for @reminderDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}} due {date}'**
  String reminderDue(int count, String date);

  /// No description provided for @reminderDueSeveral.
  ///
  /// In en, this message translates to:
  /// **'{count} bills due from {first} to {last}'**
  String reminderDueSeveral(int count, String first, String last);

  /// No description provided for @reminderOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Spendlight for the details.'**
  String get reminderOpen;

  /// No description provided for @reminderMore.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String reminderMore(int count);

  /// No description provided for @reminderAutomatic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 is paid automatically. Keep enough money in your account.} other{{count} are paid automatically. Keep enough money in your account.}}'**
  String reminderAutomatic(int count);

  /// No description provided for @reminderAlsoSetUp.
  ///
  /// In en, this message translates to:
  /// **'{month} is ready to be set up.'**
  String reminderAlsoSetUp(String month);

  /// No description provided for @reminderSetUpBody.
  ///
  /// In en, this message translates to:
  /// **'Copy your bills from last month.'**
  String get reminderSetUpBody;

  /// No description provided for @reminderLast.
  ///
  /// In en, this message translates to:
  /// **'Open Spendlight to keep getting reminders'**
  String get reminderLast;

  /// No description provided for @reminderLastBody.
  ///
  /// In en, this message translates to:
  /// **'The bills of the coming months are not planned yet.'**
  String get reminderLastBody;

  /// No description provided for @remindersOffer.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder before bills are due?'**
  String get remindersOffer;

  /// No description provided for @remindersChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose reminders'**
  String get remindersChoose;

  /// No description provided for @remindersNo.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get remindersNo;

  /// No description provided for @wasDue.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String wasDue(String date);

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderToPay.
  ///
  /// In en, this message translates to:
  /// **'Remind me to pay'**
  String get reminderToPay;

  /// No description provided for @reminderPaidAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Paid automatically'**
  String get reminderPaidAutomatically;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get reminderOff;

  /// No description provided for @reminderAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'For UPI AutoPay, EMIs and standing orders. You are reminded a day or more before, to have enough money in the account. Mark it as paid yourself.'**
  String get reminderAutomaticHint;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get noCategory;

  /// No description provided for @insightsHidden.
  ///
  /// In en, this message translates to:
  /// **'Charts are hidden together with your amounts.'**
  String get insightsHidden;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @insightsNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered for {month}.'**
  String insightsNothing(String month);

  /// No description provided for @insightsSoFar.
  ///
  /// In en, this message translates to:
  /// **'Bills and spending, {month} so far'**
  String insightsSoFar(String month);

  /// No description provided for @insightsWhole.
  ///
  /// In en, this message translates to:
  /// **'Bills and spending, {month}'**
  String insightsWhole(String month);

  /// No description provided for @insightsAsTables.
  ///
  /// In en, this message translates to:
  /// **'Show as tables'**
  String get insightsAsTables;

  /// No description provided for @insightsAsCharts.
  ///
  /// In en, this message translates to:
  /// **'Show as charts'**
  String get insightsAsCharts;

  /// No description provided for @insightsGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals paid another {amount}, which is not in here.'**
  String insightsGoals(String amount);

  /// No description provided for @insightsUntracked.
  ///
  /// In en, this message translates to:
  /// **'From your balance check'**
  String get insightsUntracked;

  /// No description provided for @insightsNegative.
  ///
  /// In en, this message translates to:
  /// **'More came back than was spent'**
  String get insightsNegative;

  /// No description provided for @paceNoUntracked.
  ///
  /// In en, this message translates to:
  /// **'Spending you did not log is not included either.'**
  String get paceNoUntracked;

  /// No description provided for @paceNoGoals.
  ///
  /// In en, this message translates to:
  /// **'What goals paid is not included.'**
  String get paceNoGoals;

  /// No description provided for @paceLine.
  ///
  /// In en, this message translates to:
  /// **'{what}: {amount}'**
  String paceLine(String what, String amount);

  /// No description provided for @paceSoFar.
  ///
  /// In en, this message translates to:
  /// **'So far: {amount}'**
  String paceSoFar(String amount);

  /// No description provided for @paceFirst.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{First day of {month}} other{First {count} days of {month}}}'**
  String paceFirst(int count, String month);

  /// No description provided for @pacePartway.
  ///
  /// In en, this message translates to:
  /// **'You started partway through {month}, so there is nothing fair to compare with yet.'**
  String pacePartway(String month);

  /// No description provided for @insightsTrend.
  ///
  /// In en, this message translates to:
  /// **'Six months'**
  String get insightsTrend;

  /// No description provided for @insightsGroups.
  ///
  /// In en, this message translates to:
  /// **'Needs, wants and savings'**
  String get insightsGroups;

  /// No description provided for @insightsTables.
  ///
  /// In en, this message translates to:
  /// **'Show tables instead of charts'**
  String get insightsTables;

  /// No description provided for @stateEmpty.
  ///
  /// In en, this message translates to:
  /// **'nothing saved'**
  String get stateEmpty;

  /// No description provided for @stateSoFar.
  ///
  /// In en, this message translates to:
  /// **'so far'**
  String get stateSoFar;

  /// No description provided for @stateNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'bills not added'**
  String get stateNotSetUp;

  /// No description provided for @statePartway.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String statePartway(String date);

  /// No description provided for @stateNothingLogged.
  ///
  /// In en, this message translates to:
  /// **'no spending logged'**
  String get stateNothingLogged;

  /// No description provided for @openMonth.
  ///
  /// In en, this message translates to:
  /// **'Open {month}'**
  String openMonth(String month);

  /// No description provided for @dueDayShort.
  ///
  /// In en, this message translates to:
  /// **'Due day'**
  String get dueDayShort;

  /// No description provided for @trendOutline.
  ///
  /// In en, this message translates to:
  /// **'An outline is a month that is not complete.'**
  String get trendOutline;

  /// No description provided for @trendGroups.
  ///
  /// In en, this message translates to:
  /// **'Categories count as needs or wants the way they are set now.'**
  String get trendGroups;

  /// No description provided for @chartMore.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String chartMore(int count);

  /// No description provided for @yearReview.
  ///
  /// In en, this message translates to:
  /// **'Year in review'**
  String get yearReview;

  /// No description provided for @yearReviewHint.
  ///
  /// In en, this message translates to:
  /// **'A whole year on one page, which you can save as a PDF'**
  String get yearReviewHint;

  /// No description provided for @yearPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get yearPrevious;

  /// No description provided for @yearNext.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get yearNext;

  /// No description provided for @yearCost.
  ///
  /// In en, this message translates to:
  /// **'Bills and spending'**
  String get yearCost;

  /// No description provided for @yearCostSoFar.
  ///
  /// In en, this message translates to:
  /// **'Bills and spending so far'**
  String get yearCostSoFar;

  /// No description provided for @yearEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show for {year} yet'**
  String yearEmptyTitle(String year);

  /// No description provided for @yearEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Once a month of this year has bills or spending, it is added up here.'**
  String get yearEmptyBody;

  /// No description provided for @yearMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get yearMoneyIn;

  /// No description provided for @yearSetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get yearSetAside;

  /// No description provided for @yearTakenOut.
  ///
  /// In en, this message translates to:
  /// **'Taken back out of goals'**
  String get yearTakenOut;

  /// No description provided for @yearLeft.
  ///
  /// In en, this message translates to:
  /// **'Left over'**
  String get yearLeft;

  /// No description provided for @yearLeftSoFar.
  ///
  /// In en, this message translates to:
  /// **'Left so far'**
  String get yearLeftSoFar;

  /// No description provided for @yearShort.
  ///
  /// In en, this message translates to:
  /// **'More than came in'**
  String get yearShort;

  /// No description provided for @yearCarry.
  ///
  /// In en, this message translates to:
  /// **'What one month passed on to the next is counted only once.'**
  String get yearCarry;

  /// No description provided for @yearBroughtIn.
  ///
  /// In en, this message translates to:
  /// **'{amount} of the money in was left over from before.'**
  String yearBroughtIn(String amount);

  /// No description provided for @yearOverspentBefore.
  ///
  /// In en, this message translates to:
  /// **'The money in is {amount} lower, because that was overspent before.'**
  String yearOverspentBefore(String amount);

  /// No description provided for @yearUntracked.
  ///
  /// In en, this message translates to:
  /// **'{amount} of the spending was not logged. Balance checks found it.'**
  String yearUntracked(String amount);

  /// No description provided for @yearLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{months} is not counted, because its bills were not added.} other{{months} are not counted, because their bills were not added.}}'**
  String yearLeftOut(int count, String months);

  /// No description provided for @yearPartial.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{months} is not complete, because not all spending was logged.} other{{months} are not complete, because not all spending was logged.}}'**
  String yearPartial(int count, String months);

  /// No description provided for @yearMonths.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get yearMonths;

  /// No description provided for @yearMostExpensive.
  ///
  /// In en, this message translates to:
  /// **'Most expensive month: {month} with {amount}.'**
  String yearMostExpensive(String month, String amount);

  /// No description provided for @yearCategories.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get yearCategories;

  /// No description provided for @yearExpenses.
  ///
  /// In en, this message translates to:
  /// **'Biggest single expenses'**
  String get yearExpenses;

  /// No description provided for @yearExpensesHint.
  ///
  /// In en, this message translates to:
  /// **'Bills are not in this list.'**
  String get yearExpensesHint;

  /// No description provided for @yearCompared.
  ///
  /// In en, this message translates to:
  /// **'Compared with {year}'**
  String yearCompared(String year);

  /// No description provided for @yearComparedMonths.
  ///
  /// In en, this message translates to:
  /// **'Only the months that are complete in both years: {months}.'**
  String yearComparedMonths(String months);

  /// No description provided for @yearNotCompared.
  ///
  /// In en, this message translates to:
  /// **'Not yet possible in a fair way. It needs three months that are complete in both years.'**
  String get yearNotCompared;

  /// No description provided for @yearWas.
  ///
  /// In en, this message translates to:
  /// **'{now}, was {before}'**
  String yearWas(String now, String before);

  /// No description provided for @yearSame.
  ///
  /// In en, this message translates to:
  /// **'No change'**
  String get yearSame;

  /// No description provided for @yearDearer.
  ///
  /// In en, this message translates to:
  /// **'Bills that went up'**
  String get yearDearer;

  /// No description provided for @yearDearerHint.
  ///
  /// In en, this message translates to:
  /// **'Only bills with a fixed price. Those that change every time are left out.'**
  String get yearDearerHint;

  /// No description provided for @yearDearerLine.
  ///
  /// In en, this message translates to:
  /// **'{now} since {month}, was {before}'**
  String yearDearerLine(String now, String month, String before);

  /// No description provided for @yearGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals that got all their money'**
  String get yearGoals;

  /// No description provided for @yearTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get yearTotal;

  /// No description provided for @yearPdf.
  ///
  /// In en, this message translates to:
  /// **'Save as PDF'**
  String get yearPdf;

  /// No description provided for @yearPdfHint.
  ///
  /// In en, this message translates to:
  /// **'To print or to keep, in light colours'**
  String get yearPdfHint;

  /// No description provided for @yearPdfPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {count}'**
  String yearPdfPage(int page, int count);

  /// No description provided for @chartBillsOpen.
  ///
  /// In en, this message translates to:
  /// **'Bills not paid yet, {amount}'**
  String chartBillsOpen(String amount);

  /// No description provided for @chartPartOpen.
  ///
  /// In en, this message translates to:
  /// **'{amount} not paid yet'**
  String chartPartOpen(String amount);

  /// No description provided for @chartNotLogged.
  ///
  /// In en, this message translates to:
  /// **'Not logged'**
  String get chartNotLogged;

  /// No description provided for @chartEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday spending'**
  String get chartEveryday;

  /// No description provided for @chartNoBills.
  ///
  /// In en, this message translates to:
  /// **'Bills not included'**
  String get chartNoBills;

  /// No description provided for @chartFirstDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{First day} other{First {count} days}}: {amount}.'**
  String chartFirstDays(int count, String amount);

  /// No description provided for @chartAllDays.
  ///
  /// In en, this message translates to:
  /// **'All {count} days: {amount}.'**
  String chartAllDays(int count, String amount);

  /// No description provided for @chartMonthHad.
  ///
  /// In en, this message translates to:
  /// **'{month} had {amount}.'**
  String chartMonthHad(String month, String amount);

  /// No description provided for @chartMonthHadIn.
  ///
  /// In en, this message translates to:
  /// **'{month} had {amount} in {count} days.'**
  String chartMonthHadIn(String month, String amount, int count);

  /// No description provided for @chartPlanned.
  ///
  /// In en, this message translates to:
  /// **'{amount} planned'**
  String chartPlanned(String amount);

  /// No description provided for @chartPlannedMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more planned'**
  String chartPlannedMore(String amount);

  /// No description provided for @chartFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get chartFree;

  /// No description provided for @remindersOnBlocked.
  ///
  /// In en, this message translates to:
  /// **'On, but blocked by your phone'**
  String get remindersOnBlocked;

  /// No description provided for @homeWidget.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get homeWidget;

  /// No description provided for @homeWidgetAmountsOn.
  ///
  /// In en, this message translates to:
  /// **'Shows amounts'**
  String get homeWidgetAmountsOn;

  /// No description provided for @homeWidgetAmountsOff.
  ///
  /// In en, this message translates to:
  /// **'Amounts hidden'**
  String get homeWidgetAmountsOff;

  /// All that the widget says once a new month has begun and the app was not opened yet
  ///
  /// In en, this message translates to:
  /// **'Open Spendlight'**
  String get homeWidgetLater;

  /// No description provided for @homeWidgetHidden.
  ///
  /// In en, this message translates to:
  /// **'Amounts are hidden'**
  String get homeWidgetHidden;

  /// No description provided for @homeWidgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get homeWidgetAdd;

  /// No description provided for @homeWidgetIsThere.
  ///
  /// In en, this message translates to:
  /// **'It is on your home screen. Hold it there to change its size.'**
  String get homeWidgetIsThere;

  /// No description provided for @homeWidgetByHand.
  ///
  /// In en, this message translates to:
  /// **'To add it, hold an empty place on your home screen, choose Widgets, and then Spendlight.'**
  String get homeWidgetByHand;

  /// No description provided for @homeWidgetShow.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get homeWidgetShow;

  /// No description provided for @homeWidgetShowHint.
  ///
  /// In en, this message translates to:
  /// **'Amounts and names, also while Spendlight is locked'**
  String get homeWidgetShowHint;

  /// No description provided for @homeWidgetHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'Without amounts, widgets show dots instead, and no names.'**
  String get homeWidgetHiddenNote;

  /// No description provided for @homeWidgetWarning.
  ///
  /// In en, this message translates to:
  /// **'With amounts on, anybody who sees your home screen sees them, also while Spendlight is locked. They are then kept outside your encrypted data.'**
  String get homeWidgetWarning;

  /// No description provided for @homeWidgetAppHides.
  ///
  /// In en, this message translates to:
  /// **'\"Hide amounts\" is on under Settings, so the widget hides them as well.'**
  String get homeWidgetAppHides;

  /// No description provided for @eventCounter.
  ///
  /// In en, this message translates to:
  /// **'Event Counter'**
  String get eventCounter;

  /// No description provided for @eventCounterOn.
  ///
  /// In en, this message translates to:
  /// **'Shares dates'**
  String get eventCounterOn;

  /// No description provided for @eventCounterOff.
  ///
  /// In en, this message translates to:
  /// **'Shares nothing'**
  String get eventCounterOff;

  /// No description provided for @eventCounterDates.
  ///
  /// In en, this message translates to:
  /// **'Share dates'**
  String get eventCounterDates;

  /// No description provided for @eventCounterDatesHint.
  ///
  /// In en, this message translates to:
  /// **'Bills, loans and goals, and budgets for its events'**
  String get eventCounterDatesHint;

  /// No description provided for @eventCounterAmounts.
  ///
  /// In en, this message translates to:
  /// **'With amounts'**
  String get eventCounterAmounts;

  /// No description provided for @eventCounterAmountsHint.
  ///
  /// In en, this message translates to:
  /// **'What is due, planned and spent'**
  String get eventCounterAmountsHint;

  /// No description provided for @eventCounterSees.
  ///
  /// In en, this message translates to:
  /// **'Event Counter then sees the name of each bill, loan and goal, and the day it is due, ends or should be ready. It also sees the names of budgets you made here for its events.'**
  String get eventCounterSees;

  /// No description provided for @eventCounterWarning.
  ///
  /// In en, this message translates to:
  /// **'It can show all this without the PIN of Spendlight. It is then kept in a small file outside your encrypted data.'**
  String get eventCounterWarning;

  /// No description provided for @eventCounterForms.
  ///
  /// In en, this message translates to:
  /// **'Also with sharing off, Event Counter can open a form here that is filled in with a name and a day. Nothing is saved until you tap Save, and it is not told what you do.'**
  String get eventCounterForms;

  /// No description provided for @eventCounterAppHides.
  ///
  /// In en, this message translates to:
  /// **'\"Hide amounts\" is on under Settings, so Event Counter sees none.'**
  String get eventCounterAppHides;

  /// No description provided for @quickAddMore.
  ///
  /// In en, this message translates to:
  /// **'More ways to add an expense'**
  String get quickAddMore;

  /// No description provided for @quickAddIcon.
  ///
  /// In en, this message translates to:
  /// **'From the app icon'**
  String get quickAddIcon;

  /// No description provided for @quickAddIconHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the Spendlight icon and choose \"Add expense\".'**
  String get quickAddIconHint;

  /// No description provided for @quickAddTile.
  ///
  /// In en, this message translates to:
  /// **'From the quick settings'**
  String get quickAddTile;

  /// No description provided for @quickAddTileHint.
  ///
  /// In en, this message translates to:
  /// **'Pull down the quick settings of your phone, edit the tiles, and add \"Add expense\".'**
  String get quickAddTileHint;

  /// No description provided for @quickAddLock.
  ///
  /// In en, this message translates to:
  /// **'Your PIN still comes first'**
  String get quickAddLock;

  /// No description provided for @quickAddLockHint.
  ///
  /// In en, this message translates to:
  /// **'If Spendlight is locked, unlock it and the page for the expense opens.'**
  String get quickAddLockHint;

  /// No description provided for @insightsNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No bills or spending in {month}.'**
  String insightsNoSpending(String month);

  /// No description provided for @backToMonth.
  ///
  /// In en, this message translates to:
  /// **'Back to {month}'**
  String backToMonth(String month);

  /// No description provided for @welcomeGoogle.
  ///
  /// In en, this message translates to:
  /// **'Keeps an encrypted backup of your money'**
  String get welcomeGoogle;

  /// No description provided for @haveBackupFile.
  ///
  /// In en, this message translates to:
  /// **'I have a backup file'**
  String get haveBackupFile;

  /// No description provided for @safeNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get safeNone;

  /// No description provided for @goalGiveMore.
  ///
  /// In en, this message translates to:
  /// **'Give more'**
  String get goalGiveMore;

  /// No description provided for @safeBody.
  ///
  /// In en, this message translates to:
  /// **'If this phone is lost, everything on it is gone. A backup brings it back.'**
  String get safeBody;

  /// No description provided for @safeGoogle.
  ///
  /// In en, this message translates to:
  /// **'Back up with Google'**
  String get safeGoogle;

  /// No description provided for @shortcutSplit.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get shortcutSplit;

  /// No description provided for @shortcutEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get shortcutEvents;

  /// No description provided for @tabBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get tabBills;

  /// No description provided for @tabActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get tabActivity;

  /// No description provided for @activityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get activityEmptyTitle;

  /// No description provided for @activityEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Expenses, paid bills, money for goals, and money lent or borrowed appear here, from all months.'**
  String get activityEmptyBody;

  /// No description provided for @billPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid bill'**
  String get billPaid;

  /// No description provided for @billFor.
  ///
  /// In en, this message translates to:
  /// **'Bill for {month}'**
  String billFor(String month);

  /// No description provided for @moveItem.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String moveItem(String name);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'{name}: now {position} of {count}'**
  String movedTo(String name, int position, int count);

  /// No description provided for @tabs.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get tabs;

  /// No description provided for @tabsShown.
  ///
  /// In en, this message translates to:
  /// **'At the bottom'**
  String get tabsShown;

  /// No description provided for @tabsRoom.
  ///
  /// In en, this message translates to:
  /// **'Home, and up to three more'**
  String get tabsRoom;

  /// No description provided for @tabsMonthHint.
  ///
  /// In en, this message translates to:
  /// **'Always comes first'**
  String get tabsMonthHint;

  /// No description provided for @tabsBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, EMIs and other bills that come again'**
  String get tabsBillsHint;

  /// No description provided for @tabsRemove.
  ///
  /// In en, this message translates to:
  /// **'Take {name} out'**
  String tabsRemove(String name);

  /// No description provided for @tabsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String tabsAdd(String name);

  /// No description provided for @tabsOthers.
  ///
  /// In en, this message translates to:
  /// **'Not at the bottom'**
  String get tabsOthers;

  /// No description provided for @tabsOthersHint.
  ///
  /// In en, this message translates to:
  /// **'You can still open these from Settings.'**
  String get tabsOthersHint;

  /// No description provided for @tabsFull.
  ///
  /// In en, this message translates to:
  /// **'Three fit beside Home. Take one out to add another. You can always open these from Settings.'**
  String get tabsFull;

  /// No description provided for @layoutUsual.
  ///
  /// In en, this message translates to:
  /// **'Back to the usual layout'**
  String get layoutUsual;

  /// No description provided for @layoutReset.
  ///
  /// In en, this message translates to:
  /// **'The usual layout is back'**
  String get layoutReset;

  /// No description provided for @layoutIsUsual.
  ///
  /// In en, this message translates to:
  /// **'The usual layout'**
  String get layoutIsUsual;

  /// No description provided for @layoutIsOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own layout'**
  String get layoutIsOwn;

  /// No description provided for @monthLayout.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get monthLayout;

  /// No description provided for @arrangePage.
  ///
  /// In en, this message translates to:
  /// **'Arrange this page'**
  String get arrangePage;

  /// No description provided for @sectionTop.
  ///
  /// In en, this message translates to:
  /// **'Left to spend, and anything to decide'**
  String get sectionTop;

  /// No description provided for @sectionTopHint.
  ///
  /// In en, this message translates to:
  /// **'Always at the top'**
  String get sectionTopHint;

  /// No description provided for @sectionGoals.
  ///
  /// In en, this message translates to:
  /// **'Money for goals'**
  String get sectionGoals;

  /// No description provided for @sectionGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows while this month\'s part is not set aside'**
  String get sectionGoalsHint;

  /// No description provided for @sectionBillsHint.
  ///
  /// In en, this message translates to:
  /// **'The next bills to pay'**
  String get sectionBillsHint;

  /// No description provided for @sectionLimits.
  ///
  /// In en, this message translates to:
  /// **'Limits'**
  String get sectionLimits;

  /// No description provided for @sectionLimitsHint.
  ///
  /// In en, this message translates to:
  /// **'What you used of each limit'**
  String get sectionLimitsHint;

  /// No description provided for @sectionSpendingHint.
  ///
  /// In en, this message translates to:
  /// **'What you logged this month'**
  String get sectionSpendingHint;

  /// No description provided for @limitsNone.
  ///
  /// In en, this message translates to:
  /// **'No limits yet.'**
  String get limitsNone;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String showAll(int count);

  /// No description provided for @seeAllActivity.
  ///
  /// In en, this message translates to:
  /// **'See all activity'**
  String get seeAllActivity;

  /// No description provided for @quickEntry.
  ///
  /// In en, this message translates to:
  /// **'Adding expenses'**
  String get quickEntry;

  /// No description provided for @quickEntrySaving.
  ///
  /// In en, this message translates to:
  /// **'To save an expense'**
  String get quickEntrySaving;

  /// No description provided for @quickEntryTap.
  ///
  /// In en, this message translates to:
  /// **'Tap a category'**
  String get quickEntryTap;

  /// No description provided for @quickEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Use a Save button'**
  String get quickEntryButton;

  /// No description provided for @quickEntryColumns.
  ///
  /// In en, this message translates to:
  /// **'How many side by side'**
  String get quickEntryColumns;

  /// No description provided for @quickEntryTwoFit.
  ///
  /// In en, this message translates to:
  /// **'With your text size, two categories fit side by side.'**
  String get quickEntryTwoFit;

  /// No description provided for @quickEntryOrder.
  ///
  /// In en, this message translates to:
  /// **'Change their order'**
  String get quickEntryOrder;

  /// No description provided for @quickEntryFields.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get quickEntryFields;

  /// No description provided for @quickEntryFieldsHint.
  ///
  /// In en, this message translates to:
  /// **'A hidden field is behind the three dots, and shows by itself when it matters.'**
  String get quickEntryFieldsHint;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @payFromGoal.
  ///
  /// In en, this message translates to:
  /// **'Pay from a goal'**
  String get payFromGoal;

  /// No description provided for @quickEntryHand.
  ///
  /// In en, this message translates to:
  /// **'One hand'**
  String get quickEntryHand;

  /// No description provided for @leftHanded.
  ///
  /// In en, this message translates to:
  /// **'For the left hand'**
  String get leftHanded;

  /// No description provided for @leftHandedHint.
  ///
  /// In en, this message translates to:
  /// **'Puts + and the erase key on the left'**
  String get leftHandedHint;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @pickCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get pickCategory;

  /// No description provided for @amountLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String amountLeft(String amount);

  /// No description provided for @leftBefore.
  ///
  /// In en, this message translates to:
  /// **'{amount} left before this'**
  String leftBefore(String amount);

  /// No description provided for @typeAmount.
  ///
  /// In en, this message translates to:
  /// **'Type an amount, then tap a category'**
  String get typeAmount;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newCategory;

  /// No description provided for @paidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from {goal}'**
  String paidFrom(String goal);

  /// No description provided for @goalPaysAll.
  ///
  /// In en, this message translates to:
  /// **'The goal pays all of it.'**
  String get goalPaysAll;

  /// Below: Paid from Goa trip
  ///
  /// In en, this message translates to:
  /// **'{goal}, and {rest} from this month'**
  String goalPaysShare(String goal, String rest);

  /// No description provided for @cardAdds.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount}'**
  String cardAdds(String amount);

  /// No description provided for @sideBySide.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 side by side} other{{count} side by side}}'**
  String sideBySide(int count);

  /// No description provided for @settingsMonths.
  ///
  /// In en, this message translates to:
  /// **'Your months'**
  String get settingsMonths;

  /// No description provided for @settingsLook.
  ///
  /// In en, this message translates to:
  /// **'Look and layout'**
  String get settingsLook;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get settingsPrivacy;

  /// No description provided for @look.
  ///
  /// In en, this message translates to:
  /// **'Theme and colours'**
  String get look;

  /// No description provided for @themeBlackHint.
  ///
  /// In en, this message translates to:
  /// **'In the dark, the page is fully black. This saves battery on some screens.'**
  String get themeBlackHint;

  /// No description provided for @strongText.
  ///
  /// In en, this message translates to:
  /// **'Stronger text'**
  String get strongText;

  /// No description provided for @strongTextHint.
  ///
  /// In en, this message translates to:
  /// **'Makes small grey text easier to read'**
  String get strongTextHint;

  /// No description provided for @accent.
  ///
  /// In en, this message translates to:
  /// **'Buttons and selections'**
  String get accent;

  /// No description provided for @backgrounds.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get backgrounds;

  /// No description provided for @backgroundsBlack.
  ///
  /// In en, this message translates to:
  /// **'With true black, the page stays black in the dark. This colours sheets and lines.'**
  String get backgroundsBlack;

  /// No description provided for @colourOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get colourOwn;

  /// No description provided for @coloursOriginal.
  ///
  /// In en, this message translates to:
  /// **'Back to the original colours'**
  String get coloursOriginal;

  /// No description provided for @coloursChanged.
  ///
  /// In en, this message translates to:
  /// **'Colours changed'**
  String get coloursChanged;

  /// No description provided for @colourInk.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colourInk;

  /// No description provided for @colourTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colourTeal;

  /// No description provided for @colourViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get colourViolet;

  /// No description provided for @colourPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get colourPlum;

  /// No description provided for @colourLeaf.
  ///
  /// In en, this message translates to:
  /// **'Leaf'**
  String get colourLeaf;

  /// No description provided for @colourSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get colourSlate;

  /// No description provided for @colourLamplight.
  ///
  /// In en, this message translates to:
  /// **'Cool blue'**
  String get colourLamplight;

  /// No description provided for @colourGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get colourGrey;

  /// No description provided for @colourSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get colourSea;

  /// No description provided for @colourSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get colourSage;

  /// No description provided for @colourLilac.
  ///
  /// In en, this message translates to:
  /// **'Lilac'**
  String get colourLilac;

  /// No description provided for @colourRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colourRose;

  /// No description provided for @hueBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get hueBrown;

  /// No description provided for @hueOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get hueOlive;

  /// No description provided for @huePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get huePink;

  /// No description provided for @hueRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get hueRed;

  /// No description provided for @hueOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get hueOrange;

  /// No description provided for @hueYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get hueYellow;

  /// No description provided for @hueLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get hueLime;

  /// No description provided for @hueGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get hueGreen;

  /// No description provided for @hueTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get hueTeal;

  /// No description provided for @hueSky.
  ///
  /// In en, this message translates to:
  /// **'Sky blue'**
  String get hueSky;

  /// No description provided for @hueBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get hueBlue;

  /// No description provided for @hueViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get hueViolet;

  /// No description provided for @huePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get huePurple;

  /// No description provided for @hueGreyish.
  ///
  /// In en, this message translates to:
  /// **'Greyish {name}'**
  String hueGreyish(String name);

  /// No description provided for @colourHue.
  ///
  /// In en, this message translates to:
  /// **'Colour: {name}'**
  String colourHue(String name);

  /// No description provided for @colourStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength: {percent}%'**
  String colourStrength(int percent);

  /// No description provided for @colourCode.
  ///
  /// In en, this message translates to:
  /// **'Colour code'**
  String get colourCode;

  /// No description provided for @colourCodeHint.
  ///
  /// In en, this message translates to:
  /// **'If you have one, such as 2F6B5E'**
  String get colourCodeHint;

  /// No description provided for @colourCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'Use 6 letters and numbers, such as 2F6B5E'**
  String get colourCodeWrong;

  /// No description provided for @colourShownAs.
  ///
  /// In en, this message translates to:
  /// **'Shown as {light} in light and {dark} in dark, so that everything can be read.'**
  String colourShownAs(String light, String dark);

  /// No description provided for @colourLikeAvailable.
  ///
  /// In en, this message translates to:
  /// **'That is too close to the colour for money you still have. Using the nearest one that works.'**
  String get colourLikeAvailable;

  /// No description provided for @colourLikeOver.
  ///
  /// In en, this message translates to:
  /// **'That is too close to the colour for going over. Using the nearest one that works.'**
  String get colourLikeOver;

  /// No description provided for @colourPreview.
  ///
  /// In en, this message translates to:
  /// **'Example of how the app will look'**
  String get colourPreview;

  /// No description provided for @colourExample.
  ///
  /// In en, this message translates to:
  /// **'This is how text and buttons look.'**
  String get colourExample;

  /// No description provided for @backgroundShownAs.
  ///
  /// In en, this message translates to:
  /// **'Shown as {light} in light and {dark} in dark. A page is always very light or very dark.'**
  String backgroundShownAs(String light, String dark);

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Google backup'**
  String get cloud;

  /// No description provided for @cloudBody.
  ///
  /// In en, this message translates to:
  /// **'A copy in the cloud, so that a new phone can get everything back.'**
  String get cloudBody;

  /// No description provided for @cloudOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get cloudOff;

  /// No description provided for @cloudNotHere.
  ///
  /// In en, this message translates to:
  /// **'Not set up in this build of the app'**
  String get cloudNotHere;

  /// No description provided for @cloudIntro.
  ///
  /// In en, this message translates to:
  /// **'Keeps an encrypted copy of everything in Google\'s cloud. A new phone gets it back with your Google account and a backup PIN or password.'**
  String get cloudIntro;

  /// No description provided for @cloudIntroLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted on this phone'**
  String get cloudIntroLockTitle;

  /// No description provided for @cloudIntroLock.
  ///
  /// In en, this message translates to:
  /// **'Your names, amounts and notes leave this phone only encrypted. With a password, not even the people who run this backup can open them. With a PIN they could.'**
  String get cloudIntroLock;

  /// No description provided for @cloudIntroSeenTitle.
  ///
  /// In en, this message translates to:
  /// **'What can be seen'**
  String get cloudIntroSeenTitle;

  /// No description provided for @cloudIntroSeen.
  ///
  /// In en, this message translates to:
  /// **'They can see your Google name, picture and email address, when you sign in and back up, and how large a backup is.'**
  String get cloudIntroSeen;

  /// No description provided for @cloudIntroLostTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember what you choose'**
  String get cloudIntroLostTitle;

  /// No description provided for @cloudIntroLost.
  ///
  /// In en, this message translates to:
  /// **'A new phone needs it to open your backup. Nobody can recover a forgotten password. A forgotten PIN can be replaced after 3 days.'**
  String get cloudIntroLost;

  /// No description provided for @cloudIntroRestore.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the Google account you used for the backup. You will see what is in it before anything changes.'**
  String get cloudIntroRestore;

  /// No description provided for @cloudSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get cloudSignIn;

  /// No description provided for @cloudSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get cloudSignInAgain;

  /// No description provided for @cloudNobody.
  ///
  /// In en, this message translates to:
  /// **'Signing in was not finished. Try again.'**
  String get cloudNobody;

  /// No description provided for @cloudOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get cloudOtherAccount;

  /// No description provided for @cloudNone.
  ///
  /// In en, this message translates to:
  /// **'There is no backup for this Google account.'**
  String get cloudNone;

  /// No description provided for @cloudChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup password'**
  String get cloudChoose;

  /// No description provided for @cloudChooseBody.
  ///
  /// In en, this message translates to:
  /// **'You need it on a new phone. Write it down and keep it somewhere safe. Nobody can recover it.'**
  String get cloudChooseBody;

  /// No description provided for @cloudPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get cloudPassword;

  /// No description provided for @cloudPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters, 5 of them different, and not only numbers'**
  String get cloudPasswordWeak;

  /// No description provided for @cloudStart.
  ///
  /// In en, this message translates to:
  /// **'Turn on backup'**
  String get cloudStart;

  /// No description provided for @cloudEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter your backup password'**
  String get cloudEnter;

  /// No description provided for @cloudEnterBody.
  ///
  /// In en, this message translates to:
  /// **'The one you chose when you turned the backup on, or the latest one if you have changed it since.'**
  String get cloudEnterBody;

  /// No description provided for @cloudUnlock.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cloudUnlock;

  /// No description provided for @cloudWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not the right backup password.'**
  String get cloudWrong;

  /// No description provided for @cloudForgot.
  ///
  /// In en, this message translates to:
  /// **'I forgot the password'**
  String get cloudForgot;

  /// No description provided for @cloudForgotBody.
  ///
  /// In en, this message translates to:
  /// **'The backup in the cloud cannot be opened without its password. You can delete it and start a new one. If another phone still has the backup turned on, choose a new password there instead.'**
  String get cloudForgotBody;

  /// No description provided for @cloudNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get cloudNow;

  /// No description provided for @cloudSaving.
  ///
  /// In en, this message translates to:
  /// **'Backing up'**
  String get cloudSaving;

  /// No description provided for @cloudNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get cloudNever;

  /// No description provided for @cloudLastTitle.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get cloudLastTitle;

  /// No description provided for @cloudUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing has changed since then.'**
  String get cloudUnchanged;

  /// No description provided for @cloudEvery.
  ///
  /// In en, this message translates to:
  /// **'Back up by itself'**
  String get cloudEvery;

  /// No description provided for @cloudEveryBody.
  ///
  /// In en, this message translates to:
  /// **'While you use the app, and only when something has changed.'**
  String get cloudEveryBody;

  /// No description provided for @cloudEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get cloudEveryDay;

  /// No description provided for @cloudEveryWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get cloudEveryWeek;

  /// No description provided for @cloudEveryNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get cloudEveryNever;

  /// No description provided for @cloudCopies.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get cloudCopies;

  /// No description provided for @cloudCopiesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap one to open it and see what is in it. Nothing changes until you choose Restore.'**
  String get cloudCopiesBody;

  /// No description provided for @cloudCopiesNone.
  ///
  /// In en, this message translates to:
  /// **'There are no backups yet.'**
  String get cloudCopiesNone;

  /// No description provided for @cloudCopyGone.
  ///
  /// In en, this message translates to:
  /// **'A newer backup has taken its place. Choose again.'**
  String get cloudCopyGone;

  /// No description provided for @cloudCopyDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be opened. Choose another one.'**
  String get cloudCopyDamaged;

  /// No description provided for @cloudChange.
  ///
  /// In en, this message translates to:
  /// **'Change the backup password'**
  String get cloudChange;

  /// No description provided for @cloudNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get cloudNewPassword;

  /// No description provided for @cloudChanged.
  ///
  /// In en, this message translates to:
  /// **'Backup password changed'**
  String get cloudChanged;

  /// No description provided for @cloudChangeOpens.
  ///
  /// In en, this message translates to:
  /// **'All your backups then open with the new one, and no longer with the old one.'**
  String get cloudChangeOpens;

  /// No description provided for @cloudChangeKnown.
  ///
  /// In en, this message translates to:
  /// **'If somebody else knows the old one, delete the cloud backup and start a new one instead.'**
  String get cloudChangeKnown;

  /// No description provided for @cloudTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off on this phone'**
  String get cloudTurnOff;

  /// No description provided for @cloudTurnOffBody.
  ///
  /// In en, this message translates to:
  /// **'This phone makes no more backups. What is in the cloud stays, and you can turn it on again with your backup PIN or password.'**
  String get cloudTurnOffBody;

  /// No description provided for @cloudDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the cloud backup'**
  String get cloudDelete;

  /// No description provided for @cloudDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes every backup of this Google account from the cloud, for all your phones. What is on this phone stays. Google asks you to sign in once more first.'**
  String get cloudDeleteBody;

  /// No description provided for @cloudDeleted.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup deleted'**
  String get cloudDeleted;

  /// No description provided for @cloudNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Your backup needs your attention'**
  String get cloudNeedsYou;

  /// No description provided for @cloudLastToday.
  ///
  /// In en, this message translates to:
  /// **'Last backup today'**
  String get cloudLastToday;

  /// No description provided for @cloudShrunk.
  ///
  /// In en, this message translates to:
  /// **'This phone has far fewer records than your last backup, so it was not backed up. If something is missing, open an earlier backup. If this is right, back up as it is.'**
  String get cloudShrunk;

  /// No description provided for @cloudShrunkGo.
  ///
  /// In en, this message translates to:
  /// **'Back up as it is'**
  String get cloudShrunkGo;

  /// No description provided for @cloudOtherPhone.
  ///
  /// In en, this message translates to:
  /// **'The latest backup is not from this phone. Open it to restore it here, or keep what is on this phone and back that up. They cannot be combined.'**
  String get cloudOtherPhone;

  /// No description provided for @cloudOtherPhoneGo.
  ///
  /// In en, this message translates to:
  /// **'Keep what is on this phone'**
  String get cloudOtherPhoneGo;

  /// No description provided for @cloudGone.
  ///
  /// In en, this message translates to:
  /// **'The backup was deleted, or started again on another phone. Nothing is being backed up from this phone.'**
  String get cloudGone;

  /// No description provided for @cloudGoneGo.
  ///
  /// In en, this message translates to:
  /// **'Set it up again'**
  String get cloudGoneGo;

  /// No description provided for @cloudOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the internet and try again.'**
  String get cloudOffline;

  /// No description provided for @cloudAsksAgain.
  ///
  /// In en, this message translates to:
  /// **'Google asks you to sign in again before the next backup.'**
  String get cloudAsksAgain;

  /// No description provided for @cloudBusy.
  ///
  /// In en, this message translates to:
  /// **'The backup service has reached its limit for now. Everything on this phone is safe. Try again tomorrow.'**
  String get cloudBusy;

  /// No description provided for @cloudChangedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Another phone used the backup at the same moment. Try again.'**
  String get cloudChangedElsewhere;

  /// No description provided for @cloudRefused.
  ///
  /// In en, this message translates to:
  /// **'Google does not accept this version of the app for backups. Everything on this phone is safe.'**
  String get cloudRefused;

  /// No description provided for @cloudTemporary.
  ///
  /// In en, this message translates to:
  /// **'Google has a problem right now. Try again later.'**
  String get cloudTemporary;

  /// No description provided for @cloudTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This is too large for the cloud backup. Save a backup file instead.'**
  String get cloudTooLarge;

  /// No description provided for @cloudHasOlder.
  ///
  /// In en, this message translates to:
  /// **'This Google account already has backups. Open one to restore it here, or keep what is on this phone and back that up. They cannot be combined.'**
  String get cloudHasOlder;

  /// No description provided for @cloudNoSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google could not sign you in. Check the internet and that this phone has a Google account, then try again.'**
  String get cloudNoSignIn;

  /// No description provided for @cloudUnsurePassword.
  ///
  /// In en, this message translates to:
  /// **'The connection broke at a bad moment. The old or the new password may count now. Change it once more, and only then write it down.'**
  String get cloudUnsurePassword;

  /// No description provided for @cloudWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'That is another Google account. To change it, turn off the backup on this phone first.'**
  String get cloudWrongAccount;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get cloudFailed;

  /// No description provided for @cloudSeeWhat.
  ///
  /// In en, this message translates to:
  /// **'See what to do'**
  String get cloudSeeWhat;

  /// No description provided for @cloudLastWhen.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {moment}'**
  String cloudLastWhen(String moment);

  /// No description provided for @momentToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String momentToday(String time);

  /// No description provided for @momentYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String momentYesterday(String time);

  /// No description provided for @fromGoogle.
  ///
  /// In en, this message translates to:
  /// **'Get it from Google'**
  String get fromGoogle;

  /// No description provided for @eraseFilesStay.
  ///
  /// In en, this message translates to:
  /// **'Backup files you have saved stay where they are.'**
  String get eraseFilesStay;

  /// No description provided for @eraseCloudStays.
  ///
  /// In en, this message translates to:
  /// **'Your backups in the cloud stay, and so do backup files. To delete the cloud backup too, do that first under Backup and files.'**
  String get eraseCloudStays;

  /// No description provided for @cloudLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup {date}'**
  String cloudLast(String date);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Spendlight'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A private monthly money planner. Free and open source, with no ads, no tracking and no account needed.'**
  String get aboutBody;

  /// No description provided for @aboutAdvice.
  ///
  /// In en, this message translates to:
  /// **'Spendlight helps you keep track. It does not give financial advice.'**
  String get aboutAdvice;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacy;

  /// No description provided for @aboutPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'What is kept where, and who can see it'**
  String get aboutPrivacyHint;

  /// No description provided for @aboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get aboutSource;

  /// No description provided for @aboutSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone may read, use and improve it (MIT licence)'**
  String get aboutSourceHint;

  /// No description provided for @aboutProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem or an idea'**
  String get aboutProblem;

  /// No description provided for @aboutProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone can read what you write there. Leave out your amounts.'**
  String get aboutProblemHint;

  /// No description provided for @aboutSecurity.
  ///
  /// In en, this message translates to:
  /// **'Report a security problem'**
  String get aboutSecurity;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences of what it is built with'**
  String get aboutLicences;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @opensBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opens the browser'**
  String get opensBrowser;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageIntro.
  ///
  /// In en, this message translates to:
  /// **'The app speaks the language you choose, also on the lock screen, in reminders and on the home screen. What you typed yourself stays as it is.'**
  String get languageIntro;

  /// No description provided for @languageIsNew.
  ///
  /// In en, this message translates to:
  /// **'The translations are new, and no native speaker has checked them yet. Some words may sound odd or be wrong. Dates and amounts follow the region of your phone.'**
  String get languageIsNew;

  /// No description provided for @languageReport.
  ///
  /// In en, this message translates to:
  /// **'Report a wrong word'**
  String get languageReport;

  /// On what sets money aside. What was set aside is goalSetAside, which is another word in most languages.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get setAsideNow;

  /// No description provided for @twoSentences.
  ///
  /// In en, this message translates to:
  /// **'{first}. {second}.'**
  String twoSentences(String first, String second);

  /// No description provided for @deviceAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Show that it is you'**
  String get deviceAuthTitle;

  /// No description provided for @deviceAuthHint.
  ///
  /// In en, this message translates to:
  /// **'With your fingerprint, face or screen lock'**
  String get deviceAuthHint;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @amountHidden.
  ///
  /// In en, this message translates to:
  /// **'Amount hidden'**
  String get amountHidden;

  /// No description provided for @suggestionNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get suggestionNo;

  /// No description provided for @suggestionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop these'**
  String get suggestionStop;

  /// No description provided for @suggestionStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop suggestions like this one'**
  String get suggestionStopLabel;

  /// No description provided for @pinAgain.
  ///
  /// In en, this message translates to:
  /// **'You can enter your PIN again now'**
  String get pinAgain;

  /// No description provided for @iconCoffee.
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get iconCoffee;

  /// No description provided for @iconCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get iconCar;

  /// No description provided for @iconFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get iconFuel;

  /// No description provided for @iconTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get iconTravel;

  /// No description provided for @iconClothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get iconClothes;

  /// No description provided for @iconPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get iconPhone;

  /// No description provided for @iconFitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get iconFitness;

  /// No description provided for @iconEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get iconEducation;

  /// No description provided for @iconChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get iconChildren;

  /// No description provided for @iconPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get iconPets;

  /// No description provided for @iconGiving.
  ///
  /// In en, this message translates to:
  /// **'Giving'**
  String get iconGiving;

  /// No description provided for @iconGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get iconGames;

  /// No description provided for @iconSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get iconSubscriptions;

  /// No description provided for @iconWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get iconWork;

  /// No description provided for @suggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get suggestions;

  /// No description provided for @suggestionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Worked out on this phone from what you entered. No amount is saved or changed until you tap.'**
  String get suggestionsIntro;

  /// No description provided for @suggestionsOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Worked out on this phone'**
  String get suggestionsOnPhone;

  /// No description provided for @suggestionsAllOn.
  ///
  /// In en, this message translates to:
  /// **'All on'**
  String get suggestionsAllOn;

  /// No description provided for @suggestionsAllOff.
  ///
  /// In en, this message translates to:
  /// **'All off'**
  String get suggestionsAllOff;

  /// No description provided for @suggestionsSomeOn.
  ///
  /// In en, this message translates to:
  /// **'{count} on'**
  String suggestionsSomeOn(int count);

  /// No description provided for @suggestionsAdding.
  ///
  /// In en, this message translates to:
  /// **'When you add an expense'**
  String get suggestionsAdding;

  /// No description provided for @suggestionsAhead.
  ///
  /// In en, this message translates to:
  /// **'Looking ahead'**
  String get suggestionsAhead;

  /// No description provided for @suggestUsualHint.
  ///
  /// In en, this message translates to:
  /// **'Ready to add with one tap'**
  String get suggestUsualHint;

  /// No description provided for @suggestNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Fills in notes and picks their category'**
  String get suggestNotesHint;

  /// No description provided for @suggestBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Asks when an expense looks like a bill'**
  String get suggestBillsHint;

  /// No description provided for @suggestTwiceHint.
  ///
  /// In en, this message translates to:
  /// **'Tells you when the same one is already there'**
  String get suggestTwiceHint;

  /// No description provided for @suggestLeavesHint.
  ///
  /// In en, this message translates to:
  /// **'Shows it before you save'**
  String get suggestLeavesHint;

  /// No description provided for @suggestRangeHint.
  ///
  /// In en, this message translates to:
  /// **'A likely range, from your last months'**
  String get suggestRangeHint;

  /// No description provided for @suggestMonthlyHint.
  ///
  /// In en, this message translates to:
  /// **'Offers to make them bills'**
  String get suggestMonthlyHint;

  /// No description provided for @suggestAmountsHint.
  ///
  /// In en, this message translates to:
  /// **'Offers what you really paid when you copy bills'**
  String get suggestAmountsHint;

  /// No description provided for @suggestYearlyHint.
  ///
  /// In en, this message translates to:
  /// **'Reminds you to save for them'**
  String get suggestYearlyHint;

  /// No description provided for @suggestUsual.
  ///
  /// In en, this message translates to:
  /// **'Your usual expenses'**
  String get suggestUsual;

  /// No description provided for @suggestNotes.
  ///
  /// In en, this message translates to:
  /// **'Categories and notes'**
  String get suggestNotes;

  /// No description provided for @suggestBills.
  ///
  /// In en, this message translates to:
  /// **'Bills counted twice'**
  String get suggestBills;

  /// No description provided for @suggestTwice.
  ///
  /// In en, this message translates to:
  /// **'Expenses added twice'**
  String get suggestTwice;

  /// No description provided for @suggestLeaves.
  ///
  /// In en, this message translates to:
  /// **'What an expense leaves'**
  String get suggestLeaves;

  /// No description provided for @suggestRange.
  ///
  /// In en, this message translates to:
  /// **'How the month may end'**
  String get suggestRange;

  /// No description provided for @suggestMonthly.
  ///
  /// In en, this message translates to:
  /// **'Expenses that come again'**
  String get suggestMonthly;

  /// No description provided for @suggestAmounts.
  ///
  /// In en, this message translates to:
  /// **'Bill amounts'**
  String get suggestAmounts;

  /// No description provided for @suggestYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly costs'**
  String get suggestYearly;

  /// No description provided for @suggestionsStop.
  ///
  /// In en, this message translates to:
  /// **'Stop these'**
  String get suggestionsStop;

  /// No description provided for @suggestionsStopAll.
  ///
  /// In en, this message translates to:
  /// **'Stop suggestions'**
  String get suggestionsStopAll;

  /// No description provided for @suggestionsStopped.
  ///
  /// In en, this message translates to:
  /// **'You will not see these any more.'**
  String get suggestionsStopped;

  /// No description provided for @suggestionsAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again about everything I said No to'**
  String get suggestionsAskAgain;

  /// No description provided for @suggestionsAsksAgain.
  ///
  /// In en, this message translates to:
  /// **'Spendlight may ask about these again.'**
  String get suggestionsAsksAgain;

  /// No description provided for @stopUsual.
  ///
  /// In en, this message translates to:
  /// **'Stop showing usual expenses'**
  String get stopUsual;

  /// No description provided for @stopCategories.
  ///
  /// In en, this message translates to:
  /// **'Stop suggesting categories'**
  String get stopCategories;

  /// No description provided for @stopNotes.
  ///
  /// In en, this message translates to:
  /// **'Stop suggesting notes'**
  String get stopNotes;

  /// No description provided for @stopBills.
  ///
  /// In en, this message translates to:
  /// **'Stop asking about bills'**
  String get stopBills;

  /// No description provided for @usual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get usual;

  /// No description provided for @usualWithAmount.
  ///
  /// In en, this message translates to:
  /// **'{name} {amount}'**
  String usualWithAmount(String name, String amount);

  /// No description provided for @usualReason.
  ///
  /// In en, this message translates to:
  /// **'Because you added this on {days} days in the last {within} days.'**
  String usualReason(int days, int within);

  /// No description provided for @usualHide.
  ///
  /// In en, this message translates to:
  /// **'Hide this one'**
  String get usualHide;

  /// No description provided for @billTick.
  ///
  /// In en, this message translates to:
  /// **'Tick {name}'**
  String billTick(String name);

  /// No description provided for @billTickHint.
  ///
  /// In en, this message translates to:
  /// **'Bill due {date}, already counted'**
  String billTickHint(String date);

  /// No description provided for @billTickHintNoDate.
  ///
  /// In en, this message translates to:
  /// **'Open bill, already counted'**
  String get billTickHintNoDate;

  /// No description provided for @billTicked.
  ///
  /// In en, this message translates to:
  /// **'{name}: Paid'**
  String billTicked(String name);

  /// {saved} is a sentence such as "₹450 for Groceries saved".
  ///
  /// In en, this message translates to:
  /// **'{saved}. You also added this at {time}.'**
  String savedAlsoAt(String saved, String time);

  /// No description provided for @savedAlreadyThere.
  ///
  /// In en, this message translates to:
  /// **'{saved}. The same is already there for that day.'**
  String savedAlreadyThere(String saved);

  /// No description provided for @savedBillPaid.
  ///
  /// In en, this message translates to:
  /// **'{saved}. {name} for {amount} is ticked as paid.'**
  String savedBillPaid(String saved, String name, String amount);

  /// No description provided for @countedTwice.
  ///
  /// In en, this message translates to:
  /// **'You added {amount} for {category} on {date}. Was that the {bill} bill?'**
  String countedTwice(String amount, String category, String date, String bill);

  /// For a name that already says that it is a bill.
  ///
  /// In en, this message translates to:
  /// **'You added {amount} for {category} on {date}. Was that the {bill}?'**
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  );

  /// No description provided for @countedTwiceReason.
  ///
  /// In en, this message translates to:
  /// **'Because the bill of {amount} is still open, so both are counted.'**
  String countedTwiceReason(String amount);

  /// No description provided for @countedTwiceYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, same payment'**
  String get countedTwiceYes;

  /// No description provided for @countedTwiceDone.
  ///
  /// In en, this message translates to:
  /// **'{bill}: Paid. The separate expense is removed.'**
  String countedTwiceDone(String bill);

  /// No description provided for @noteWasAlways.
  ///
  /// In en, this message translates to:
  /// **'{note} was {category} the last {count} times'**
  String noteWasAlways(String note, String category, int count);

  /// No description provided for @noteWasMostly.
  ///
  /// In en, this message translates to:
  /// **'{note} was mostly {category}'**
  String noteWasMostly(String note, String category);

  /// No description provided for @noteWord.
  ///
  /// In en, this message translates to:
  /// **'Because of the word {word}'**
  String noteWord(String word);

  /// No description provided for @noteNotFor.
  ///
  /// In en, this message translates to:
  /// **'Not for {note}'**
  String noteNotFor(String note);

  /// No description provided for @movedMore.
  ///
  /// In en, this message translates to:
  /// **'Moved to {to}. {count, plural, =1{1 more {note} expense this month is in {from}} other{{count} more {note} expenses this month are in {from}}}.'**
  String movedMore(String to, int count, String note, String from);

  /// For an expense of another month.
  ///
  /// In en, this message translates to:
  /// **'Moved to {to}. {count, plural, =1{1 more {note} expense in {month} is in {from}} other{{count} more {note} expenses in {month} are in {from}}}.'**
  String movedMoreIn(
    String to,
    int count,
    String note,
    String month,
    String from,
  );

  /// No description provided for @moveThemToo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Move it too} other{Move them too}}'**
  String moveThemToo(int count);

  /// No description provided for @movedTogether.
  ///
  /// In en, this message translates to:
  /// **'{count} moved to {to}'**
  String movedTogether(int count, String to);

  /// No description provided for @leaves.
  ///
  /// In en, this message translates to:
  /// **'Leaves {amount}'**
  String leaves(String amount);

  /// Stands below: Leaves 18,410
  ///
  /// In en, this message translates to:
  /// **'about {perDay} a day from tomorrow'**
  String leavesPerDay(String perDay);

  /// No description provided for @leavesTooMuch.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than is left'**
  String leavesTooMuch(String amount);

  /// No description provided for @leavesGoalPays.
  ///
  /// In en, this message translates to:
  /// **'{goal} pays this. Nothing leaves this month.'**
  String leavesGoalPays(String goal);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes, bills or amounts'**
  String get searchHint;

  /// No description provided for @searchOften.
  ///
  /// In en, this message translates to:
  /// **'Often'**
  String get searchOften;

  /// No description provided for @searchFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 found} other{{count} found}}'**
  String searchFound(int count);

  /// No description provided for @searchLast.
  ///
  /// In en, this message translates to:
  /// **'{found}. Last time: {date}, {amount}'**
  String searchLast(String found, String date, String amount);

  /// No description provided for @searchLastNoAmount.
  ///
  /// In en, this message translates to:
  /// **'{found}. Last time: {date}'**
  String searchLastNoAmount(String found, String date);

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{text}”'**
  String searchNothing(String text);

  /// No description provided for @searchNothingHint.
  ///
  /// In en, this message translates to:
  /// **'A few letters are enough. You can also search for a category or a month.'**
  String get searchNothingHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClear;

  /// What people type before an amount to find larger ones, as in "over 1000". Single words, with commas between them.
  ///
  /// In en, this message translates to:
  /// **'over'**
  String get searchOver;

  /// What people type before an amount to find smaller ones, as in "under 200". Single words, with commas between them.
  ///
  /// In en, this message translates to:
  /// **'under'**
  String get searchUnder;

  /// No description provided for @addAgain.
  ///
  /// In en, this message translates to:
  /// **'Add again today'**
  String get addAgain;

  /// No description provided for @useAmount.
  ///
  /// In en, this message translates to:
  /// **'Use {amount}'**
  String useAmount(String amount);

  /// No description provided for @amountSameTwice.
  ///
  /// In en, this message translates to:
  /// **'You paid this the last 2 times'**
  String get amountSameTwice;

  /// No description provided for @amountMiddle.
  ///
  /// In en, this message translates to:
  /// **'The middle of your last 3: {low}, {middle}, {high}'**
  String amountMiddle(String low, String middle, String high);

  /// No description provided for @amountSeason.
  ///
  /// In en, this message translates to:
  /// **'It was that last {month}'**
  String amountSeason(String month);

  /// No description provided for @alsoPaid.
  ///
  /// In en, this message translates to:
  /// **'You also paid'**
  String get alsoPaid;

  /// No description provided for @nameWithAmount.
  ///
  /// In en, this message translates to:
  /// **'{name} {amount}'**
  String nameWithAmount(String name, String amount);

  /// No description provided for @alsoPaidHint.
  ///
  /// In en, this message translates to:
  /// **'Added by hand 3 months in a row'**
  String get alsoPaidHint;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'{name}, about {amount} around the {day, select, 1{1st} 2{2nd} 3{3rd} 21{21st} 22{22nd} 23{23rd} 31{31st} other{{day}th}}. Make it a bill?'**
  String monthly(String name, String amount, String day);

  /// No description provided for @monthlyReason.
  ///
  /// In en, this message translates to:
  /// **'Because you added this 3 months in a row.'**
  String get monthlyReason;

  /// No description provided for @seldom.
  ///
  /// In en, this message translates to:
  /// **'{name}, about {amount} every {count} months. Make it a bill?'**
  String seldom(String name, String amount, int count);

  /// No description provided for @seldomReason.
  ///
  /// In en, this message translates to:
  /// **'Because you added this every {count} months, 3 times in a row.'**
  String seldomReason(int count);

  /// No description provided for @monthlyYes.
  ///
  /// In en, this message translates to:
  /// **'Make it a bill'**
  String get monthlyYes;

  /// No description provided for @monthlyDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is now a bill. What is left stays the same.'**
  String monthlyDone(String name);

  /// No description provided for @rangeLatest.
  ///
  /// In en, this message translates to:
  /// **'If it goes like your last {count} months:'**
  String rangeLatest(int count);

  /// No description provided for @rangeEarlier.
  ///
  /// In en, this message translates to:
  /// **'If it goes like {count} earlier months:'**
  String rangeEarlier(int count);

  /// No description provided for @rangeLeft.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high} left at the end'**
  String rangeLeft(String low, String high);

  /// No description provided for @rangeOverToLeft.
  ///
  /// In en, this message translates to:
  /// **'from {over} over to {left} left'**
  String rangeOverToLeft(String over, String left);

  /// No description provided for @rangeOver.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high} over'**
  String rangeOver(String low, String high);

  /// No description provided for @rangeSpent.
  ///
  /// In en, this message translates to:
  /// **'In the last {days} days of those months you spent {low} to {high}. Your open bills are already taken off.'**
  String rangeSpent(int days, String low, String high);

  /// No description provided for @rangeGoals.
  ///
  /// In en, this message translates to:
  /// **'This is before the {amount} you plan for goals.'**
  String rangeGoals(String amount);

  /// No description provided for @rangeStop.
  ///
  /// In en, this message translates to:
  /// **'Stop showing this'**
  String get rangeStop;

  /// No description provided for @yearlyPaid.
  ///
  /// In en, this message translates to:
  /// **'{name}, {amount}. Save a little each month for the next one?'**
  String yearlyPaid(String name, String amount);

  /// No description provided for @yearlyPaidReason.
  ///
  /// In en, this message translates to:
  /// **'Because insurance, fees and taxes often come again.'**
  String get yearlyPaidReason;

  /// No description provided for @yearlySave.
  ///
  /// In en, this message translates to:
  /// **'Save for it'**
  String get yearlySave;

  /// No description provided for @comingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get comingUp;

  /// No description provided for @coming.
  ///
  /// In en, this message translates to:
  /// **'{name} may come around {date}. It was {amount} last year.'**
  String coming(String name, String date, String amount);

  /// When it was last paid early in this same year.
  ///
  /// In en, this message translates to:
  /// **'{name} may come around {date}. It was {amount} last time.'**
  String comingThisYear(String name, String date, String amount);

  /// No description provided for @comingReason.
  ///
  /// In en, this message translates to:
  /// **'Because you paid this in {month} last year.'**
  String comingReason(String month);

  /// No description provided for @comingReasonThisYear.
  ///
  /// In en, this message translates to:
  /// **'Because you paid this in {month} this year.'**
  String comingReasonThisYear(String month);

  /// No description provided for @comingReasonTwice.
  ///
  /// In en, this message translates to:
  /// **'Because you paid this in {month} in the last 2 years.'**
  String comingReasonTwice(String month);

  /// No description provided for @comingNo.
  ///
  /// In en, this message translates to:
  /// **'Not this year'**
  String get comingNo;

  /// No description provided for @comingNoTo.
  ///
  /// In en, this message translates to:
  /// **'Not this year: {name}'**
  String comingNoTo(String name);

  /// No description provided for @comingSaveFor.
  ///
  /// In en, this message translates to:
  /// **'Save for {name}'**
  String comingSaveFor(String name);

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @updatesNewSign.
  ///
  /// In en, this message translates to:
  /// **'NEW VERSION'**
  String get updatesNewSign;

  /// No description provided for @updatesJustNow.
  ///
  /// In en, this message translates to:
  /// **'JUST UPDATED'**
  String get updatesJustNow;

  /// No description provided for @updatesChanged.
  ///
  /// In en, this message translates to:
  /// **'Here is what changed'**
  String get updatesChanged;

  /// No description provided for @updatesContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get updatesContinue;

  /// No description provided for @updatesHave.
  ///
  /// In en, this message translates to:
  /// **'You have {version} · {megabytes} MB'**
  String updatesHave(String version, int megabytes);

  /// No description provided for @updatesNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updatesNow;

  /// No description provided for @updatesDone.
  ///
  /// In en, this message translates to:
  /// **'Ready to install'**
  String get updatesDone;

  /// No description provided for @updatesNew.
  ///
  /// In en, this message translates to:
  /// **'New version'**
  String get updatesNew;

  /// No description provided for @updatesAsk.
  ///
  /// In en, this message translates to:
  /// **'May Spendlight look for updates?'**
  String get updatesAsk;

  /// No description provided for @updatesAskBody.
  ///
  /// In en, this message translates to:
  /// **'About once a day it asks GitHub for the newest version. GitHub then sees the internet address of your phone, as with any visit. Nothing about you or your money is sent.'**
  String get updatesAskBody;

  /// No description provided for @updatesYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get updatesYes;

  /// No description provided for @updatesNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get updatesNo;

  /// No description provided for @updatesAnswered.
  ///
  /// In en, this message translates to:
  /// **'You can change this in Settings, under Updates.'**
  String get updatesAnswered;

  /// No description provided for @updatesFound.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is here'**
  String updatesFound(String version);

  /// No description provided for @updatesStays.
  ///
  /// In en, this message translates to:
  /// **'An update only replaces the app. Your data stays.'**
  String get updatesStays;

  /// No description provided for @updatesSee.
  ///
  /// In en, this message translates to:
  /// **'What is new'**
  String get updatesSee;

  /// No description provided for @updatesSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this version'**
  String get updatesSkip;

  /// No description provided for @updatesSkipped.
  ///
  /// In en, this message translates to:
  /// **'You skipped this version, so Home does not mention it.'**
  String get updatesSkipped;

  /// No description provided for @updatesInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get updatesInstall;

  /// No description provided for @updatesNewest.
  ///
  /// In en, this message translates to:
  /// **'You have the newest version'**
  String get updatesNewest;

  /// No description provided for @updatesNever.
  ///
  /// In en, this message translates to:
  /// **'Spendlight has not looked for a newer one yet.'**
  String get updatesNever;

  /// No description provided for @updatesLooked.
  ///
  /// In en, this message translates to:
  /// **'Last looked: {moment}'**
  String updatesLooked(String moment);

  /// No description provided for @updatesNotForPhone.
  ///
  /// In en, this message translates to:
  /// **'Version {version} has no file for this phone'**
  String updatesNotForPhone(String version);

  /// No description provided for @updatesNotForPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep using the one you have.'**
  String get updatesNotForPhoneBody;

  /// No description provided for @updatesCheck.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get updatesCheck;

  /// No description provided for @updatesLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for a newer version'**
  String get updatesLooking;

  /// No description provided for @updatesReceived.
  ///
  /// In en, this message translates to:
  /// **'{received} of {megabytes} MB'**
  String updatesReceived(int received, int megabytes);

  /// No description provided for @updatesPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent} percent downloaded'**
  String updatesPercent(int percent);

  /// No description provided for @updatesMeanwhile.
  ///
  /// In en, this message translates to:
  /// **'You can use Spendlight meanwhile. Keep it open until this is done.'**
  String get updatesMeanwhile;

  /// No description provided for @updatesChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the file'**
  String get updatesChecking;

  /// No description provided for @updatesCheckingBody.
  ///
  /// In en, this message translates to:
  /// **'It has to be complete and come from Spendlight.'**
  String get updatesCheckingBody;

  /// No description provided for @updatesAllow.
  ///
  /// In en, this message translates to:
  /// **'Your phone has to allow this first'**
  String get updatesAllow;

  /// No description provided for @updatesAllowBody.
  ///
  /// In en, this message translates to:
  /// **'On the next page, let Spendlight install apps, which it only does for its own updates, and then come back.'**
  String get updatesAllowBody;

  /// No description provided for @updatesInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing version {version}'**
  String updatesInstalling(String version);

  /// No description provided for @updatesInstallingBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone asks you before it installs. Spendlight then closes, and your data stays.'**
  String get updatesInstallingBody;

  /// No description provided for @updatesOnGitHub.
  ///
  /// In en, this message translates to:
  /// **'More on GitHub'**
  String get updatesOnGitHub;

  /// No description provided for @updatesNoNotes.
  ///
  /// In en, this message translates to:
  /// **'There are no notes for this version.'**
  String get updatesNoNotes;

  /// No description provided for @updatesTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Look for updates'**
  String get updatesTurnOn;

  /// No description provided for @updatesTurnOnHint.
  ///
  /// In en, this message translates to:
  /// **'About once a day, while the app is open'**
  String get updatesTurnOnHint;

  /// No description provided for @updatesPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Updates come from GitHub, which then sees the internet address of your phone, as with any visit. Nothing about you or your money is sent.'**
  String get updatesPrivacy;

  /// No description provided for @updatesBackup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup first'**
  String get updatesBackup;

  /// No description provided for @updatesBackupHint.
  ///
  /// In en, this message translates to:
  /// **'There is no Google backup from the last week'**
  String get updatesBackupHint;

  /// No description provided for @updatesElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This copy of Spendlight does not look for updates. New versions come from where you installed it.'**
  String get updatesElsewhere;

  /// No description provided for @updatesOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check the internet and try again.'**
  String get updatesOffline;

  /// No description provided for @updatesTooOften.
  ///
  /// In en, this message translates to:
  /// **'GitHub has had too many questions from this network. Try again in an hour.'**
  String get updatesTooOften;

  /// No description provided for @updatesUnexpected.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again later.'**
  String get updatesUnexpected;

  /// No description provided for @updatesWrongFile.
  ///
  /// In en, this message translates to:
  /// **'The file was damaged or not from Spendlight, so it was deleted. Nothing was installed. Try again.'**
  String get updatesWrongFile;

  /// No description provided for @updatesNoRoom.
  ///
  /// In en, this message translates to:
  /// **'There is not enough room on this phone. Free some, then try again.'**
  String get updatesNoRoom;

  /// No description provided for @updatesBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone did not install it. Try again. If somebody else manages this phone, ask them.'**
  String get updatesBlocked;

  /// No description provided for @updatesConflict.
  ///
  /// In en, this message translates to:
  /// **'Your phone says that this version does not go with the one you have. Your data is safe. Do not remove the app, because that deletes your data. Please report this from the page About Spendlight.'**
  String get updatesConflict;

  /// No description provided for @updatesIncompatible.
  ///
  /// In en, this message translates to:
  /// **'This version does not work on this phone, so its file was deleted. You can keep using the one you have.'**
  String get updatesIncompatible;

  /// No description provided for @updatesBusy.
  ///
  /// In en, this message translates to:
  /// **'Your phone is still busy with the last try. Wait a minute, then try again.'**
  String get updatesBusy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// The name of these notifications in the settings of the phone
  ///
  /// In en, this message translates to:
  /// **'Spending in view'**
  String get live;

  /// No description provided for @liveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it in view'**
  String get liveKeep;

  /// No description provided for @liveKeepHint.
  ///
  /// In en, this message translates to:
  /// **'A notification with what is spent'**
  String get liveKeepHint;

  /// No description provided for @liveOn.
  ///
  /// In en, this message translates to:
  /// **'In view now'**
  String get liveOn;

  /// No description provided for @liveOnHint.
  ///
  /// In en, this message translates to:
  /// **'In view now. Tap to end it'**
  String get liveOnHint;

  /// The title of a notification: Shopping, today
  ///
  /// In en, this message translates to:
  /// **'{name}, today'**
  String liveToday(String name);

  /// No description provided for @liveSpent.
  ///
  /// In en, this message translates to:
  /// **'{spent} spent'**
  String liveSpent(String spent);

  /// ₹1,250 of ₹3,000 spent
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budget} spent'**
  String liveSpentOf(String spent, String budget);

  /// A short button that ends the notification
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get liveEnd;

  /// Going to the shops, with a limit just for now
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get liveShopping;

  /// No description provided for @liveShoppingHint.
  ///
  /// In en, this message translates to:
  /// **'A limit just for now'**
  String get liveShoppingHint;

  /// No description provided for @liveShoppingBody.
  ///
  /// In en, this message translates to:
  /// **'Expenses you add from now on count against it. Your other limits stay as they are.'**
  String get liveShoppingBody;

  /// No description provided for @liveLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit for now'**
  String get liveLimit;

  /// No description provided for @liveShows.
  ///
  /// In en, this message translates to:
  /// **'A notification shows this while you use other apps, also while Spendlight is locked. Anybody who sees your screen can read it. It is then kept outside your encrypted data.'**
  String get liveShows;

  /// No description provided for @liveEndsAfter.
  ///
  /// In en, this message translates to:
  /// **'It ends when you tap End or swipe it away, and by itself after {date}.'**
  String liveEndsAfter(String date);

  /// No description provided for @liveEndsTonight.
  ///
  /// In en, this message translates to:
  /// **'It ends when you tap End or swipe it away, and by itself at midnight.'**
  String get liveEndsTonight;

  /// No description provided for @liveLock.
  ///
  /// In en, this message translates to:
  /// **'Show on the lock screen'**
  String get liveLock;

  /// No description provided for @liveLockHint.
  ///
  /// In en, this message translates to:
  /// **'Otherwise it is not there while your phone is locked'**
  String get liveLockHint;

  /// No description provided for @liveReplaces.
  ///
  /// In en, this message translates to:
  /// **'This ends what is in view now.'**
  String get liveReplaces;

  /// No description provided for @liveAppHides.
  ///
  /// In en, this message translates to:
  /// **'\"Hide amounts\" is on under Settings, so no amounts are shown.'**
  String get liveAppHides;

  /// No description provided for @liveBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone does not let Spendlight show this. Allow notifications in its settings, then try again.'**
  String get liveBlocked;

  /// No description provided for @liveOver.
  ///
  /// In en, this message translates to:
  /// **'This is over, so there is nothing to keep in view.'**
  String get liveOver;

  /// No description provided for @numberKeys.
  ///
  /// In en, this message translates to:
  /// **'Number keys'**
  String get numberKeys;

  /// No description provided for @typeLine.
  ///
  /// In en, this message translates to:
  /// **'Type in one line'**
  String get typeLine;

  /// No description provided for @lineExample.
  ///
  /// In en, this message translates to:
  /// **'chai 20'**
  String get lineExample;

  /// No description provided for @lineLabel.
  ///
  /// In en, this message translates to:
  /// **'What you bought and the amount'**
  String get lineLabel;

  /// No description provided for @lineUsual.
  ///
  /// In en, this message translates to:
  /// **'Tap to add at once'**
  String get lineUsual;

  /// No description provided for @lineOther.
  ///
  /// In en, this message translates to:
  /// **'Another category?'**
  String get lineOther;

  /// No description provided for @lineNewWord.
  ///
  /// In en, this message translates to:
  /// **'New word. Tap its category to save, it is remembered.'**
  String get lineNewWord;

  /// No description provided for @lineNeedsAmount.
  ///
  /// In en, this message translates to:
  /// **'Add the amount to save it'**
  String get lineNeedsAmount;

  /// No description provided for @lineUnclear.
  ///
  /// In en, this message translates to:
  /// **'Which number is the amount? Write {sign} before it.'**
  String lineUnclear(String sign);

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @split.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split;

  /// No description provided for @startWithout.
  ///
  /// In en, this message translates to:
  /// **'Start without an account'**
  String get startWithout;

  /// No description provided for @lastStep.
  ///
  /// In en, this message translates to:
  /// **'Last step'**
  String get lastStep;

  /// No description provided for @protectTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your money'**
  String get protectTitle;

  /// No description provided for @protectBody.
  ///
  /// In en, this message translates to:
  /// **'We recommend a lock for this app. Only you see your amounts.'**
  String get protectBody;

  /// No description provided for @fingerprintOrFace.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face'**
  String get fingerprintOrFace;

  /// No description provided for @fingerprintHint.
  ///
  /// In en, this message translates to:
  /// **'Opens at a touch'**
  String get fingerprintHint;

  /// No description provided for @digitPin.
  ///
  /// In en, this message translates to:
  /// **'{digits}-digit PIN'**
  String digitPin(int digits);

  /// No description provided for @digitPinHint.
  ///
  /// In en, this message translates to:
  /// **'For when the finger does not work'**
  String get digitPinHint;

  /// No description provided for @turnOnLock.
  ///
  /// In en, this message translates to:
  /// **'Turn on the lock'**
  String get turnOnLock;

  /// No description provided for @touchOrPin.
  ///
  /// In en, this message translates to:
  /// **'Touch the sensor or enter your PIN'**
  String get touchOrPin;

  /// No description provided for @homeUsual.
  ///
  /// In en, this message translates to:
  /// **'Show what you buy often'**
  String get homeUsual;

  /// No description provided for @homeUsualHint.
  ///
  /// In en, this message translates to:
  /// **'Up to three things with their names and prices, for one tap'**
  String get homeUsualHint;

  /// No description provided for @homeWithoutPin.
  ///
  /// In en, this message translates to:
  /// **'Add without the PIN'**
  String get homeWithoutPin;

  /// No description provided for @homeWithoutPinHint.
  ///
  /// In en, this message translates to:
  /// **'Anybody who has this phone unlocked can then add expenses here, but not open Spendlight'**
  String get homeWithoutPinHint;

  /// No description provided for @homeAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get homeAdded;

  /// On the widget after a tap: Chai ₹20 added
  ///
  /// In en, this message translates to:
  /// **'{what} added'**
  String homeAddedWhat(String what);

  /// Above what is left to spend, while new expenses from the widget are not counted yet
  ///
  /// In en, this message translates to:
  /// **'Left, without the new ones'**
  String get homeWaiting;

  /// No description provided for @homeAddHow.
  ///
  /// In en, this message translates to:
  /// **'Type what and how much'**
  String get homeAddHow;

  /// No description provided for @homeAddPick.
  ///
  /// In en, this message translates to:
  /// **'Tap its category to save it'**
  String get homeAddPick;

  /// Transport, today
  ///
  /// In en, this message translates to:
  /// **'{category}, today'**
  String homeAddOn(String category);

  /// No description provided for @homeTaken.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 expense added} other{{count} expenses added}}'**
  String homeTaken(int count);

  /// No description provided for @homeLost.
  ///
  /// In en, this message translates to:
  /// **'An expense from your home screen could not be read. Please add it again.'**
  String get homeLost;

  /// While expenses from the widget wait: ₹450 of ₹2,000 spent, without the new ones
  ///
  /// In en, this message translates to:
  /// **'{text}, without the new ones'**
  String liveWaiting(String text);

  /// No description provided for @cloudHow.
  ///
  /// In en, this message translates to:
  /// **'How should it open?'**
  String get cloudHow;

  /// No description provided for @cloudHowBody.
  ///
  /// In en, this message translates to:
  /// **'You need it once on each new phone.'**
  String get cloudHowBody;

  /// No description provided for @cloudHowRow.
  ///
  /// In en, this message translates to:
  /// **'How it opens'**
  String get cloudHowRow;

  /// No description provided for @cloudPinEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy to remember'**
  String get cloudPinEasy;

  /// No description provided for @cloudPinOpens.
  ///
  /// In en, this message translates to:
  /// **'Opens with your Google account and this PIN'**
  String get cloudPinOpens;

  /// No description provided for @cloudPinLost.
  ///
  /// In en, this message translates to:
  /// **'Forgotten? You can reset it in the app'**
  String get cloudPinLost;

  /// No description provided for @cloudPinSeen.
  ///
  /// In en, this message translates to:
  /// **'The people who run the backup could in theory open it'**
  String get cloudPinSeen;

  /// No description provided for @cloudPinPhones.
  ///
  /// In en, this message translates to:
  /// **'Update Spendlight on your other phones first. An older version cannot warn you when somebody asks for a new PIN.'**
  String get cloudPinPhones;

  /// No description provided for @cloudPasswordStrong.
  ///
  /// In en, this message translates to:
  /// **'The strongest'**
  String get cloudPasswordStrong;

  /// No description provided for @cloudPasswordOnly.
  ///
  /// In en, this message translates to:
  /// **'Nobody can open it without the password'**
  String get cloudPasswordOnly;

  /// No description provided for @cloudPasswordLost.
  ///
  /// In en, this message translates to:
  /// **'Forgotten means lost, nobody can reset it'**
  String get cloudPasswordLost;

  /// No description provided for @cloudOnlyPassword.
  ///
  /// In en, this message translates to:
  /// **'Only a password is possible right now. Try again another day.'**
  String get cloudOnlyPassword;

  /// No description provided for @cloudPin.
  ///
  /// In en, this message translates to:
  /// **'Your backup PIN'**
  String get cloudPin;

  /// No description provided for @cloudPinBody.
  ///
  /// In en, this message translates to:
  /// **'The {digits} digits you chose for the backup'**
  String cloudPinBody(int digits);

  /// No description provided for @cloudPinShut.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Too many wrong PINs. Try again in 1 hour.} other{Too many wrong PINs. Try again in {hours} hours.}}'**
  String cloudPinShut(int hours);

  /// No description provided for @cloudPinUsedUp.
  ///
  /// In en, this message translates to:
  /// **'There were 30 wrong PINs. This one opens nothing any more, so you need a new PIN.'**
  String get cloudPinUsedUp;

  /// No description provided for @cloudPinBusy.
  ///
  /// In en, this message translates to:
  /// **'Another phone is trying to open the backup. Wait {time}.'**
  String cloudPinBusy(String time);

  /// No description provided for @cloudPinBusyOften.
  ///
  /// In en, this message translates to:
  /// **'Another phone keeps trying to open the backup. Come back later.'**
  String get cloudPinBusyOften;

  /// No description provided for @cloudBusyLock.
  ///
  /// In en, this message translates to:
  /// **'Another phone is trying to open the backup. Try again in 2 minutes.'**
  String get cloudBusyLock;

  /// No description provided for @cloudPinForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot the backup PIN'**
  String get cloudPinForgot;

  /// No description provided for @cloudHasPhone.
  ///
  /// In en, this message translates to:
  /// **'You still have a phone with it'**
  String get cloudHasPhone;

  /// No description provided for @cloudHasPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'On that phone: {path}. The old PIN is not needed, only your finger or the PIN of the app.'**
  String cloudHasPhoneBody(String path);

  /// No description provided for @cloudNoPhone.
  ///
  /// In en, this message translates to:
  /// **'You have no phone with it'**
  String get cloudNoPhone;

  /// No description provided for @cloudNoPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new PIN here. You can choose it after 3 days.'**
  String get cloudNoPhoneBody;

  /// No description provided for @cloudNoPhoneTold.
  ///
  /// In en, this message translates to:
  /// **'Until then your other phones with this backup are told, and can stop it.'**
  String get cloudNoPhoneTold;

  /// No description provided for @cloudAskPin.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new PIN'**
  String get cloudAskPin;

  /// No description provided for @cloudShutNote.
  ///
  /// In en, this message translates to:
  /// **'After 10 wrong PINs the backup stays shut for a day.'**
  String get cloudShutNote;

  /// No description provided for @cloudAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked for a new PIN'**
  String get cloudAsked;

  /// No description provided for @cloudAskedFrom.
  ///
  /// In en, this message translates to:
  /// **'You can choose it from: {moment}'**
  String cloudAskedFrom(String moment);

  /// No description provided for @cloudAskedReady.
  ///
  /// In en, this message translates to:
  /// **'The 3 days are over. First you see what is in the backup, then you choose a new PIN.'**
  String get cloudAskedReady;

  /// No description provided for @cloudChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a new PIN'**
  String get cloudChoosePin;

  /// No description provided for @cloudAskedStopped.
  ///
  /// In en, this message translates to:
  /// **'Another phone with this backup has stopped it. You can ask again.'**
  String get cloudAskedStopped;

  /// No description provided for @cloudAskedOther.
  ///
  /// In en, this message translates to:
  /// **'Another phone is already waiting for a new PIN. It asked: {moment}. If you ask here, that phone has to start again.'**
  String cloudAskedOther(String moment);

  /// No description provided for @cloudAskedReplaced.
  ///
  /// In en, this message translates to:
  /// **'Another phone has asked for a new PIN since, so your 3 days no longer count.'**
  String get cloudAskedReplaced;

  /// No description provided for @cloudAskedOver.
  ///
  /// In en, this message translates to:
  /// **'Somebody has chosen a new PIN since you asked. If it was you, go back and enter that one.'**
  String get cloudAskedOver;

  /// No description provided for @cloudIsYours.
  ///
  /// In en, this message translates to:
  /// **'Is this your backup?'**
  String get cloudIsYours;

  /// No description provided for @cloudIsYoursBody.
  ///
  /// In en, this message translates to:
  /// **'Look at the dates and numbers. Somebody else with your Google account could have put another backup here.'**
  String get cloudIsYoursBody;

  /// No description provided for @cloudIsMine.
  ///
  /// In en, this message translates to:
  /// **'Yes, it is mine'**
  String get cloudIsMine;

  /// No description provided for @cloudNotMine.
  ///
  /// In en, this message translates to:
  /// **'No, it is not'**
  String get cloudNotMine;

  /// No description provided for @cloudOpensNothing.
  ///
  /// In en, this message translates to:
  /// **'There is no backup that this opens. Delete the cloud backup and start a new one.'**
  String get cloudOpensNothing;

  /// No description provided for @cloudNewPin.
  ///
  /// In en, this message translates to:
  /// **'Backup PIN'**
  String get cloudNewPin;

  /// No description provided for @cloudPinChanged.
  ///
  /// In en, this message translates to:
  /// **'Backup PIN set'**
  String get cloudPinChanged;

  /// No description provided for @cloudUnsurePin.
  ///
  /// In en, this message translates to:
  /// **'The connection broke at a bad moment. The old or the new PIN may count now. Try again when you are online.'**
  String get cloudUnsurePin;

  /// No description provided for @cloudUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Your new PIN is not checked yet'**
  String get cloudUnchecked;

  /// No description provided for @cloudUncheckedBody.
  ///
  /// In en, this message translates to:
  /// **'This phone could not try whether it opens the backup. Keep the old PIN or password in mind until then.'**
  String get cloudUncheckedBody;

  /// No description provided for @cloudCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get cloudCheckNow;

  /// No description provided for @cloudPinFailed.
  ///
  /// In en, this message translates to:
  /// **'The new PIN does not open the backup. Choose another PIN or a password now, or no new phone can open it.'**
  String get cloudPinFailed;

  /// No description provided for @cloudPinUndone.
  ///
  /// In en, this message translates to:
  /// **'The PIN could not be set. Your backup password still counts.'**
  String get cloudPinUndone;

  /// No description provided for @cloudPinTaken.
  ///
  /// In en, this message translates to:
  /// **'Somebody else tried this PIN at the same moment, so it is not safe. Choose a different one.'**
  String get cloudPinTaken;

  /// No description provided for @cloudForeign.
  ///
  /// In en, this message translates to:
  /// **'The PIN of the backup was set by somebody without your key. Choose your own to take it away.'**
  String get cloudForeign;

  /// No description provided for @cloudForeignGo.
  ///
  /// In en, this message translates to:
  /// **'Take the other lock away'**
  String get cloudForeignGo;

  /// No description provided for @cloudForeignBody.
  ///
  /// In en, this message translates to:
  /// **'The PIN that counts now was set without the key of your backup, so not by a phone that has it. This phone can take it away and set yours. Your backups stay. Change the password of your Google account as well.'**
  String get cloudForeignBody;

  /// No description provided for @cloudWish.
  ///
  /// In en, this message translates to:
  /// **'Somebody asked for a new backup PIN'**
  String get cloudWish;

  /// No description provided for @cloudWishBody.
  ///
  /// In en, this message translates to:
  /// **'Asked: {asked}\nOpens your backup from: {due}\nIf that was not you, stop it and change the password of your Google account.'**
  String cloudWishBody(String asked, String due);

  /// No description provided for @cloudWishStop.
  ///
  /// In en, this message translates to:
  /// **'Stop it'**
  String get cloudWishStop;

  /// No description provided for @cloudWishStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. The PIN stays as it is.'**
  String get cloudWishStopped;

  /// No description provided for @cloudOther.
  ///
  /// In en, this message translates to:
  /// **'The backup opens in another way now'**
  String get cloudOther;

  /// No description provided for @cloudOtherBody.
  ///
  /// In en, this message translates to:
  /// **'Its PIN or password was changed on another phone. Was that you?'**
  String get cloudOtherBody;

  /// No description provided for @cloudOtherYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, that was me'**
  String get cloudOtherYes;

  /// No description provided for @cloudOtherNo.
  ///
  /// In en, this message translates to:
  /// **'No, choose a new one'**
  String get cloudOtherNo;

  /// No description provided for @cloudTries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 wrong PIN was entered} other{{count} wrong PINs were entered}}'**
  String cloudTries(int count);

  /// No description provided for @cloudTriesBody.
  ///
  /// In en, this message translates to:
  /// **'On another phone that wanted to open your backup. If that was not you, change the PIN.'**
  String get cloudTriesBody;

  /// No description provided for @occasionsAll.
  ///
  /// In en, this message translates to:
  /// **'All dates'**
  String get occasionsAll;

  /// No description provided for @occasionsAllBody.
  ///
  /// In en, this message translates to:
  /// **'Festivals and your events, up to {year}'**
  String occasionsAllBody(String year);

  /// No description provided for @festivalsFilled.
  ///
  /// In en, this message translates to:
  /// **'The dates come by themselves'**
  String get festivalsFilled;

  /// No description provided for @festivalsFilledBody.
  ///
  /// In en, this message translates to:
  /// **'From the same checked list as Event Counter'**
  String get festivalsFilledBody;

  /// No description provided for @festivalsWhose.
  ///
  /// In en, this message translates to:
  /// **'Which festivals'**
  String get festivalsWhose;

  /// No description provided for @festivalsWhoseBody.
  ///
  /// In en, this message translates to:
  /// **'Choose whose festivals are listed. What you plan yourself always is.'**
  String get festivalsWhoseBody;

  /// No description provided for @festivalsNobody.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get festivalsNobody;

  /// No description provided for @festivalsNothing.
  ///
  /// In en, this message translates to:
  /// **'Choose whose festivals you keep, or add an event of your own.'**
  String get festivalsNothing;

  /// No description provided for @festivalPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get festivalPlan;

  /// No description provided for @festivalSave.
  ///
  /// In en, this message translates to:
  /// **'Save for it'**
  String get festivalSave;

  /// No description provided for @festivalPlannedFor.
  ///
  /// In en, this message translates to:
  /// **'{amount} planned'**
  String festivalPlannedFor(String amount);

  /// No description provided for @festivalAround.
  ///
  /// In en, this message translates to:
  /// **'around {date}'**
  String festivalAround(String date);

  /// No description provided for @festivalExpected.
  ///
  /// In en, this message translates to:
  /// **'{date}, expected'**
  String festivalExpected(String date);

  /// No description provided for @festivalInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today} =1{Tomorrow} other{{count} days}}'**
  String festivalInDays(int count);

  /// No description provided for @occasionLastSpent.
  ///
  /// In en, this message translates to:
  /// **'Last time you spent'**
  String get occasionLastSpent;

  /// No description provided for @againTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan the same again?'**
  String get againTitle;

  /// No description provided for @againWith.
  ///
  /// In en, this message translates to:
  /// **'Plan with {amount}'**
  String againWith(String amount);

  /// No description provided for @againPlain.
  ///
  /// In en, this message translates to:
  /// **'Plan these'**
  String get againPlain;

  /// No description provided for @againEmpty.
  ///
  /// In en, this message translates to:
  /// **'Start empty'**
  String get againEmpty;

  /// No description provided for @againNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid last time'**
  String get againNothing;

  /// No description provided for @againOffer.
  ///
  /// In en, this message translates to:
  /// **'Last time you spent {amount}. You can change every line.'**
  String againOffer(String amount);

  /// No description provided for @againEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the name or days'**
  String get againEdit;

  /// No description provided for @againDone.
  ///
  /// In en, this message translates to:
  /// **'{name}: planned'**
  String againDone(String name);

  /// No description provided for @earlyMonthly.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month until {month}'**
  String earlyMonthly(String amount, String month);

  /// No description provided for @earlyMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only this month is left for it.} other{{count} months, this one included.}}'**
  String earlyMonths(int count);

  /// No description provided for @earlyRare.
  ///
  /// In en, this message translates to:
  /// **'It comes once in {years} years, so it is good to begin now.'**
  String earlyRare(int years);

  /// No description provided for @earlyNoBudget.
  ///
  /// In en, this message translates to:
  /// **'Choose a budget first'**
  String get earlyNoBudget;

  /// No description provided for @earlyNoBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'The app never makes up an amount. From your budget it works out how much to set aside each month.'**
  String get earlyNoBudgetBody;

  /// No description provided for @earlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Choose a budget'**
  String get earlyBudget;

  /// No description provided for @earlyChange.
  ///
  /// In en, this message translates to:
  /// **'Change the amount'**
  String get earlyChange;

  /// No description provided for @earlySetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside {amount} for {month}'**
  String earlySetAside(String amount, String month);

  /// No description provided for @earlyDone.
  ///
  /// In en, this message translates to:
  /// **'This is done for {month}.'**
  String earlyDone(String month);

  /// No description provided for @earlyOtherGoal.
  ///
  /// In en, this message translates to:
  /// **'Use a goal you have'**
  String get earlyOtherGoal;

  /// No description provided for @earlyGoalLess.
  ///
  /// In en, this message translates to:
  /// **'The goal is still for {amount}'**
  String earlyGoalLess(String amount);

  /// No description provided for @earlyGoalLessBody.
  ///
  /// In en, this message translates to:
  /// **'This event needs {amount}.'**
  String earlyGoalLessBody(String amount);

  /// No description provided for @earlyGoalRaise.
  ///
  /// In en, this message translates to:
  /// **'Make it {amount}'**
  String earlyGoalRaise(String amount);

  /// No description provided for @earlySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved so far'**
  String get earlySaved;

  /// No description provided for @monthFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals this month'**
  String get monthFestivals;

  /// No description provided for @monthFestivalsIn.
  ///
  /// In en, this message translates to:
  /// **'Festivals in {month}'**
  String monthFestivalsIn(String month);

  /// No description provided for @sectionFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get sectionFestivals;

  /// No description provided for @sectionFestivalsHint.
  ///
  /// In en, this message translates to:
  /// **'What you plan, and what is kept aside for it'**
  String get sectionFestivalsHint;

  /// No description provided for @festivalKept.
  ///
  /// In en, this message translates to:
  /// **'kept aside'**
  String get festivalKept;

  /// No description provided for @festivalKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep aside'**
  String get festivalKeep;

  /// No description provided for @festivalLikeLast.
  ///
  /// In en, this message translates to:
  /// **'like last time?'**
  String get festivalLikeLast;

  /// No description provided for @festivalsKeptNote.
  ///
  /// In en, this message translates to:
  /// **'The festivals are kept aside already'**
  String get festivalsKeptNote;

  /// No description provided for @keepTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep aside for {name}'**
  String keepTitle(String name);

  /// No description provided for @keepBody.
  ///
  /// In en, this message translates to:
  /// **'It goes into a goal for this event, so it is no longer left to spend this month.'**
  String get keepBody;

  /// No description provided for @keepAmount.
  ///
  /// In en, this message translates to:
  /// **'Keep {amount} aside'**
  String keepAmount(String amount);

  /// No description provided for @festivalMove.
  ///
  /// In en, this message translates to:
  /// **'{name} is on {date}'**
  String festivalMove(String name, String date);

  /// No description provided for @festivalMoveExpected.
  ///
  /// In en, this message translates to:
  /// **'{name} is expected on {date}'**
  String festivalMoveExpected(String name, String date);

  /// No description provided for @festivalMoveBody.
  ///
  /// In en, this message translates to:
  /// **'You planned it for {date}. Move it to the right day?'**
  String festivalMoveBody(String date);

  /// No description provided for @festivalMoveDo.
  ///
  /// In en, this message translates to:
  /// **'Move it'**
  String get festivalMoveDo;

  /// No description provided for @festivalMoveKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my date'**
  String get festivalMoveKeep;

  /// No description provided for @festivalMoved.
  ///
  /// In en, this message translates to:
  /// **'{name}: now on {date}'**
  String festivalMoved(String name, String date);

  /// No description provided for @festivalDayKnown.
  ///
  /// In en, this message translates to:
  /// **'The day comes from the checked list of festivals.'**
  String get festivalDayKnown;

  /// No description provided for @festivalDayExpected.
  ///
  /// In en, this message translates to:
  /// **'This day is expected and not announced yet, so it can still change.'**
  String get festivalDayExpected;

  /// No description provided for @festivalDayOpen.
  ///
  /// In en, this message translates to:
  /// **'Only this is known so far: {date}. Begin with a day, you can move it later.'**
  String festivalDayOpen(String date);

  /// No description provided for @suggestFestivals.
  ///
  /// In en, this message translates to:
  /// **'Help with festivals'**
  String get suggestFestivals;

  /// No description provided for @suggestFestivalsHint.
  ///
  /// In en, this message translates to:
  /// **'What you spent last time, money to keep aside, and the right day'**
  String get suggestFestivalsHint;

  /// No description provided for @festivalsOfTelugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get festivalsOfTelugu;

  /// No description provided for @festivalsOfTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get festivalsOfTamil;

  /// No description provided for @festivalsOfKannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get festivalsOfKannada;

  /// No description provided for @festivalsOfMalayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get festivalsOfMalayalam;

  /// No description provided for @festivalsOfMarathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get festivalsOfMarathi;

  /// No description provided for @festivalsOfBengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get festivalsOfBengali;

  /// No description provided for @festivalsOfHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get festivalsOfHindi;

  /// No description provided for @festivalsOfSikh.
  ///
  /// In en, this message translates to:
  /// **'Sikh'**
  String get festivalsOfSikh;

  /// No description provided for @festivalsOfIslam.
  ///
  /// In en, this message translates to:
  /// **'Islam'**
  String get festivalsOfIslam;

  /// No description provided for @festivalsOfChristian.
  ///
  /// In en, this message translates to:
  /// **'Christian'**
  String get festivalsOfChristian;

  /// No description provided for @festivalsOfBuddhist.
  ///
  /// In en, this message translates to:
  /// **'Buddhist'**
  String get festivalsOfBuddhist;

  /// No description provided for @festivalsOfJain.
  ///
  /// In en, this message translates to:
  /// **'Jain'**
  String get festivalsOfJain;

  /// No description provided for @festivalsOfIndia.
  ///
  /// In en, this message translates to:
  /// **'All of India'**
  String get festivalsOfIndia;

  /// No description provided for @festivalsOfWorld.
  ///
  /// In en, this message translates to:
  /// **'Around the world'**
  String get festivalsOfWorld;

  /// No description provided for @festivalUgadi.
  ///
  /// In en, this message translates to:
  /// **'Ugadi'**
  String get festivalUgadi;

  /// No description provided for @festivalGudiPadwa.
  ///
  /// In en, this message translates to:
  /// **'Gudi Padwa'**
  String get festivalGudiPadwa;

  /// No description provided for @festivalRamaNavami.
  ///
  /// In en, this message translates to:
  /// **'Rama Navami'**
  String get festivalRamaNavami;

  /// No description provided for @festivalMahavirJayanti.
  ///
  /// In en, this message translates to:
  /// **'Mahavir Jayanti'**
  String get festivalMahavirJayanti;

  /// No description provided for @festivalAkshayaTritiya.
  ///
  /// In en, this message translates to:
  /// **'Akshaya Tritiya'**
  String get festivalAkshayaTritiya;

  /// No description provided for @festivalBuddhaPurnima.
  ///
  /// In en, this message translates to:
  /// **'Buddha Purnima'**
  String get festivalBuddhaPurnima;

  /// No description provided for @festivalRathYatra.
  ///
  /// In en, this message translates to:
  /// **'Rath Yatra'**
  String get festivalRathYatra;

  /// No description provided for @festivalBonalu.
  ///
  /// In en, this message translates to:
  /// **'Bonalu'**
  String get festivalBonalu;

  /// No description provided for @festivalVaralakshmiVratam.
  ///
  /// In en, this message translates to:
  /// **'Varalakshmi Vratam'**
  String get festivalVaralakshmiVratam;

  /// No description provided for @festivalRakshaBandhan.
  ///
  /// In en, this message translates to:
  /// **'Raksha Bandhan'**
  String get festivalRakshaBandhan;

  /// No description provided for @festivalJanmashtami.
  ///
  /// In en, this message translates to:
  /// **'Janmashtami'**
  String get festivalJanmashtami;

  /// No description provided for @festivalHartalikaTeej.
  ///
  /// In en, this message translates to:
  /// **'Hartalika Teej'**
  String get festivalHartalikaTeej;

  /// No description provided for @festivalGaneshChaturthi.
  ///
  /// In en, this message translates to:
  /// **'Ganesh Chaturthi'**
  String get festivalGaneshChaturthi;

  /// No description provided for @festivalBathukamma.
  ///
  /// In en, this message translates to:
  /// **'Bathukamma'**
  String get festivalBathukamma;

  /// No description provided for @festivalNavratri.
  ///
  /// In en, this message translates to:
  /// **'Navratri'**
  String get festivalNavratri;

  /// No description provided for @festivalDurgaPuja.
  ///
  /// In en, this message translates to:
  /// **'Durga Puja'**
  String get festivalDurgaPuja;

  /// No description provided for @festivalDasara.
  ///
  /// In en, this message translates to:
  /// **'Dasara'**
  String get festivalDasara;

  /// No description provided for @festivalKarwaChauth.
  ///
  /// In en, this message translates to:
  /// **'Karwa Chauth'**
  String get festivalKarwaChauth;

  /// No description provided for @festivalDiwali.
  ///
  /// In en, this message translates to:
  /// **'Diwali'**
  String get festivalDiwali;

  /// No description provided for @festivalBhaiDooj.
  ///
  /// In en, this message translates to:
  /// **'Bhai Dooj'**
  String get festivalBhaiDooj;

  /// No description provided for @festivalChhathPuja.
  ///
  /// In en, this message translates to:
  /// **'Chhath Puja'**
  String get festivalChhathPuja;

  /// No description provided for @festivalGuruNanakJayanti.
  ///
  /// In en, this message translates to:
  /// **'Guru Nanak Jayanti'**
  String get festivalGuruNanakJayanti;

  /// No description provided for @festivalGuruGobindSinghJayanti.
  ///
  /// In en, this message translates to:
  /// **'Guru Gobind Singh Jayanti'**
  String get festivalGuruGobindSinghJayanti;

  /// No description provided for @festivalVasantPanchami.
  ///
  /// In en, this message translates to:
  /// **'Vasant Panchami'**
  String get festivalVasantPanchami;

  /// No description provided for @festivalMahaShivaratri.
  ///
  /// In en, this message translates to:
  /// **'Maha Shivaratri'**
  String get festivalMahaShivaratri;

  /// No description provided for @festivalHoli.
  ///
  /// In en, this message translates to:
  /// **'Holi'**
  String get festivalHoli;

  /// No description provided for @festivalSankranti.
  ///
  /// In en, this message translates to:
  /// **'Sankranti'**
  String get festivalSankranti;

  /// No description provided for @festivalPongal.
  ///
  /// In en, this message translates to:
  /// **'Pongal'**
  String get festivalPongal;

  /// No description provided for @festivalTamilNewYear.
  ///
  /// In en, this message translates to:
  /// **'Tamil New Year'**
  String get festivalTamilNewYear;

  /// No description provided for @festivalVishu.
  ///
  /// In en, this message translates to:
  /// **'Vishu'**
  String get festivalVishu;

  /// No description provided for @festivalVaisakhi.
  ///
  /// In en, this message translates to:
  /// **'Vaisakhi'**
  String get festivalVaisakhi;

  /// No description provided for @festivalPohelaBoishakh.
  ///
  /// In en, this message translates to:
  /// **'Pohela Boishakh'**
  String get festivalPohelaBoishakh;

  /// No description provided for @festivalOnam.
  ///
  /// In en, this message translates to:
  /// **'Onam'**
  String get festivalOnam;

  /// No description provided for @festivalRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get festivalRamadan;

  /// No description provided for @festivalEidAlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get festivalEidAlFitr;

  /// No description provided for @festivalEidAlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get festivalEidAlAdha;

  /// No description provided for @festivalAshura.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get festivalAshura;

  /// No description provided for @festivalMilad.
  ///
  /// In en, this message translates to:
  /// **'Milad un-Nabi'**
  String get festivalMilad;

  /// No description provided for @festivalGoodFriday.
  ///
  /// In en, this message translates to:
  /// **'Good Friday'**
  String get festivalGoodFriday;

  /// No description provided for @festivalEaster.
  ///
  /// In en, this message translates to:
  /// **'Easter'**
  String get festivalEaster;

  /// No description provided for @festivalLunarNewYear.
  ///
  /// In en, this message translates to:
  /// **'Lunar New Year'**
  String get festivalLunarNewYear;

  /// No description provided for @festivalHanukkah.
  ///
  /// In en, this message translates to:
  /// **'Hanukkah'**
  String get festivalHanukkah;

  /// No description provided for @festivalParsiNewYear.
  ///
  /// In en, this message translates to:
  /// **'Parsi New Year'**
  String get festivalParsiNewYear;

  /// No description provided for @festivalMothersDay.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s Day'**
  String get festivalMothersDay;

  /// No description provided for @festivalFathersDay.
  ///
  /// In en, this message translates to:
  /// **'Father\'s Day'**
  String get festivalFathersDay;

  /// No description provided for @festivalNewYear.
  ///
  /// In en, this message translates to:
  /// **'New Year'**
  String get festivalNewYear;

  /// No description provided for @festivalRepublicDay.
  ///
  /// In en, this message translates to:
  /// **'Republic Day'**
  String get festivalRepublicDay;

  /// No description provided for @festivalValentinesDay.
  ///
  /// In en, this message translates to:
  /// **'Valentine\'s Day'**
  String get festivalValentinesDay;

  /// No description provided for @festivalWomensDay.
  ///
  /// In en, this message translates to:
  /// **'Women\'s Day'**
  String get festivalWomensDay;

  /// No description provided for @festivalAmbedkarJayanti.
  ///
  /// In en, this message translates to:
  /// **'Ambedkar Jayanti'**
  String get festivalAmbedkarJayanti;

  /// No description provided for @festivalMaharashtraDay.
  ///
  /// In en, this message translates to:
  /// **'Maharashtra Day'**
  String get festivalMaharashtraDay;

  /// No description provided for @festivalTelanganaDay.
  ///
  /// In en, this message translates to:
  /// **'Telangana Formation Day'**
  String get festivalTelanganaDay;

  /// No description provided for @festivalIndependenceDay.
  ///
  /// In en, this message translates to:
  /// **'Independence Day'**
  String get festivalIndependenceDay;

  /// No description provided for @festivalTeachersDay.
  ///
  /// In en, this message translates to:
  /// **'Teachers\' Day'**
  String get festivalTeachersDay;

  /// No description provided for @festivalKannadaRajyotsava.
  ///
  /// In en, this message translates to:
  /// **'Kannada Rajyotsava'**
  String get festivalKannadaRajyotsava;

  /// No description provided for @festivalKeralaPiravi.
  ///
  /// In en, this message translates to:
  /// **'Kerala Piravi'**
  String get festivalKeralaPiravi;

  /// No description provided for @festivalChildrensDay.
  ///
  /// In en, this message translates to:
  /// **'Children\'s Day'**
  String get festivalChildrensDay;

  /// No description provided for @festivalChristmas.
  ///
  /// In en, this message translates to:
  /// **'Christmas'**
  String get festivalChristmas;

  /// No description provided for @festivalMedaramJatara.
  ///
  /// In en, this message translates to:
  /// **'Medaram Jatara'**
  String get festivalMedaramJatara;

  /// No description provided for @festivalMahamaham.
  ///
  /// In en, this message translates to:
  /// **'Mahamaham'**
  String get festivalMahamaham;

  /// No description provided for @festivalMahamastakabhisheka.
  ///
  /// In en, this message translates to:
  /// **'Mahamastakabhisheka'**
  String get festivalMahamastakabhisheka;

  /// No description provided for @festivalKumbhHaridwar.
  ///
  /// In en, this message translates to:
  /// **'Kumbh Mela, Haridwar'**
  String get festivalKumbhHaridwar;

  /// No description provided for @festivalKumbhNashik.
  ///
  /// In en, this message translates to:
  /// **'Kumbh Mela, Nashik'**
  String get festivalKumbhNashik;

  /// No description provided for @festivalKumbhPrayagraj.
  ///
  /// In en, this message translates to:
  /// **'Kumbh Mela, Prayagraj'**
  String get festivalKumbhPrayagraj;

  /// No description provided for @festivalKumbhUjjain.
  ///
  /// In en, this message translates to:
  /// **'Kumbh Mela, Ujjain'**
  String get festivalKumbhUjjain;

  /// No description provided for @festivalPushkaraluBhima.
  ///
  /// In en, this message translates to:
  /// **'Bhima Pushkaralu'**
  String get festivalPushkaraluBhima;

  /// No description provided for @festivalPushkaraluGanga.
  ///
  /// In en, this message translates to:
  /// **'Ganga Pushkaralu'**
  String get festivalPushkaraluGanga;

  /// No description provided for @festivalPushkaraluGodavari.
  ///
  /// In en, this message translates to:
  /// **'Godavari Pushkaralu'**
  String get festivalPushkaraluGodavari;

  /// No description provided for @festivalPushkaraluKaveri.
  ///
  /// In en, this message translates to:
  /// **'Kaveri Pushkaralu'**
  String get festivalPushkaraluKaveri;

  /// No description provided for @festivalPushkaraluKrishna.
  ///
  /// In en, this message translates to:
  /// **'Krishna Pushkaralu'**
  String get festivalPushkaraluKrishna;

  /// No description provided for @festivalPushkaraluNarmada.
  ///
  /// In en, this message translates to:
  /// **'Narmada Pushkaralu'**
  String get festivalPushkaraluNarmada;

  /// No description provided for @festivalPushkaraluPranahita.
  ///
  /// In en, this message translates to:
  /// **'Pranahita Pushkaralu'**
  String get festivalPushkaraluPranahita;

  /// No description provided for @festivalPushkaraluPushkaravahini.
  ///
  /// In en, this message translates to:
  /// **'Pushkaravahini Pushkaralu'**
  String get festivalPushkaraluPushkaravahini;

  /// No description provided for @festivalPushkaraluSaraswati.
  ///
  /// In en, this message translates to:
  /// **'Saraswati Pushkaralu'**
  String get festivalPushkaraluSaraswati;

  /// No description provided for @festivalPushkaraluSindhu.
  ///
  /// In en, this message translates to:
  /// **'Sindhu Pushkaralu'**
  String get festivalPushkaraluSindhu;

  /// No description provided for @festivalPushkaraluTungabhadra.
  ///
  /// In en, this message translates to:
  /// **'Tungabhadra Pushkaralu'**
  String get festivalPushkaraluTungabhadra;

  /// No description provided for @festivalPushkaraluYamuna.
  ///
  /// In en, this message translates to:
  /// **'Yamuna Pushkaralu'**
  String get festivalPushkaraluYamuna;

  /// Below a large amount that was spent: ₹1,240, of ₹2,000
  ///
  /// In en, this message translates to:
  /// **'of {budget}'**
  String liveOf(String budget);

  /// Below a large amount: ₹1,240, spent
  ///
  /// In en, this message translates to:
  /// **'spent'**
  String get liveSpentWord;

  /// More was spent than planned: over by ₹120
  ///
  /// In en, this message translates to:
  /// **'over by {amount}'**
  String liveOverBy(String amount);

  /// What still has to be paid: Next: Hotel
  ///
  /// In en, this message translates to:
  /// **'Next: {cost}'**
  String liveNext(String cost);

  /// No description provided for @liveDetails.
  ///
  /// In en, this message translates to:
  /// **'Show the last expenses'**
  String get liveDetails;

  /// No description provided for @liveDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Up to three, with names and amounts'**
  String get liveDetailsHint;

  /// No description provided for @liveDetailsNextHint.
  ///
  /// In en, this message translates to:
  /// **'Up to three, with names and amounts, and the next cost'**
  String get liveDetailsNextHint;

  /// The same on a line of its own, in place of ₹760 left, below ₹450 of ₹2,000
  ///
  /// In en, this message translates to:
  /// **'Without the new ones'**
  String get liveWaitingRest;

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get widgetAdd;

  /// No description provided for @widgetTodayAbout.
  ///
  /// In en, this message translates to:
  /// **'What you can still spend'**
  String get widgetTodayAbout;

  /// No description provided for @widgetBill.
  ///
  /// In en, this message translates to:
  /// **'Next bill'**
  String get widgetBill;

  /// No description provided for @widgetBillAbout.
  ///
  /// In en, this message translates to:
  /// **'Mark it as paid right there'**
  String get widgetBillAbout;

  /// No description provided for @widgetQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get widgetQuick;

  /// No description provided for @widgetQuickAbout.
  ///
  /// In en, this message translates to:
  /// **'Four usual kinds of spending'**
  String get widgetQuickAbout;

  /// No description provided for @widgetGoalsAbout.
  ///
  /// In en, this message translates to:
  /// **'How far each one is'**
  String get widgetGoalsAbout;

  /// No description provided for @widgetOccasion.
  ///
  /// In en, this message translates to:
  /// **'Festival or trip'**
  String get widgetOccasion;

  /// No description provided for @widgetOccasionAbout.
  ///
  /// In en, this message translates to:
  /// **'The days left and the budget'**
  String get widgetOccasionAbout;

  /// No description provided for @widgetWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get widgetWeek;

  /// No description provided for @widgetWeekAbout.
  ///
  /// In en, this message translates to:
  /// **'Seven days as small bars'**
  String get widgetWeekAbout;

  /// No description provided for @widgetFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals this month'**
  String get widgetFestivals;

  /// No description provided for @widgetFestivalsAbout.
  ///
  /// In en, this message translates to:
  /// **'With their days and budgets'**
  String get widgetFestivalsAbout;

  /// No description provided for @widgetWhere.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get widgetWhere;

  /// No description provided for @widgetWhereAbout.
  ///
  /// In en, this message translates to:
  /// **'What you spent the most on'**
  String get widgetWhereAbout;

  /// No description provided for @widgetWhereIn.
  ///
  /// In en, this message translates to:
  /// **'Where it went in {month}'**
  String widgetWhereIn(String month);

  /// The name of a widget that says who owes whom
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get widgetSplit;

  /// No description provided for @widgetSplitAbout.
  ///
  /// In en, this message translates to:
  /// **'Who owes whom'**
  String get widgetSplitAbout;

  /// No description provided for @widgetLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get widgetLoan;

  /// No description provided for @widgetLoanAbout.
  ///
  /// In en, this message translates to:
  /// **'What is left of it'**
  String get widgetLoanAbout;

  /// No description provided for @widgetSlim.
  ///
  /// In en, this message translates to:
  /// **'Slim bar'**
  String get widgetSlim;

  /// No description provided for @widgetSlimAbout.
  ///
  /// In en, this message translates to:
  /// **'What is left, for a full home screen'**
  String get widgetSlimAbout;

  /// No description provided for @widgetTapToSee.
  ///
  /// In en, this message translates to:
  /// **'Tap to see it'**
  String get widgetTapToSee;

  /// Below the amount that can still be spent today: ₹816, left of ₹1,236
  ///
  /// In en, this message translates to:
  /// **'left of {amount}'**
  String widgetLeftOf(String amount);

  /// No description provided for @widgetOverToday.
  ///
  /// In en, this message translates to:
  /// **'Over for today'**
  String get widgetOverToday;

  /// No description provided for @widgetBillNone.
  ///
  /// In en, this message translates to:
  /// **'No open bill'**
  String get widgetBillNone;

  /// No description provided for @widgetPaidAsk.
  ///
  /// In en, this message translates to:
  /// **'Is it paid?'**
  String get widgetPaidAsk;

  /// A button: money that somebody owed has come back
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get widgetGotIt;

  /// No description provided for @widgetGotAsk.
  ///
  /// In en, this message translates to:
  /// **'Did you get it?'**
  String get widgetGotAsk;

  /// No description provided for @widgetGaveAsk.
  ///
  /// In en, this message translates to:
  /// **'Did you pay it back?'**
  String get widgetGaveAsk;

  /// No description provided for @widgetWaits.
  ///
  /// In en, this message translates to:
  /// **'Counts once you open Spendlight'**
  String get widgetWaits;

  /// Below an amount, while what was added on the home screen is not counted yet
  ///
  /// In en, this message translates to:
  /// **'Without the new ones'**
  String get widgetUncounted;

  /// No description provided for @widgetGoalsNone.
  ///
  /// In en, this message translates to:
  /// **'No goal yet'**
  String get widgetGoalsNone;

  /// No description provided for @widgetOccasionNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get widgetOccasionNone;

  /// Beside a festival without a budget. A verb
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get widgetPlan;

  /// No description provided for @widgetSplitNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything'**
  String get widgetSplitNone;

  /// No description provided for @widgetLoanNone.
  ///
  /// In en, this message translates to:
  /// **'No loan'**
  String get widgetLoanNone;

  /// The next EMI, on 5 May
  ///
  /// In en, this message translates to:
  /// **'Next on {date}'**
  String widgetLoanNext(String date);

  /// No description provided for @widgetWhich.
  ///
  /// In en, this message translates to:
  /// **'Which one should it show?'**
  String get widgetWhich;

  /// No description provided for @widgetNextOne.
  ///
  /// In en, this message translates to:
  /// **'The next one'**
  String get widgetNextOne;

  /// No description provided for @widgetNextOneHint.
  ///
  /// In en, this message translates to:
  /// **'Changes by itself when one is over'**
  String get widgetNextOneHint;

  /// Expenses, bills that were paid and money that came back, together
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing saved} other{{count} things saved}}'**
  String homeTakenSeveral(int count);

  /// No description provided for @cloudBegun.
  ///
  /// In en, this message translates to:
  /// **'Backup is on'**
  String get cloudBegun;

  /// No description provided for @cloudNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No backup here yet'**
  String get cloudNoneTitle;

  /// No description provided for @cloudLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking for your backup'**
  String get cloudLooking;

  /// No description provided for @linkAsk.
  ///
  /// In en, this message translates to:
  /// **'Show this in Event Counter?'**
  String get linkAsk;

  /// No description provided for @linkAskBody.
  ///
  /// In en, this message translates to:
  /// **'It then shows your budgets beside your events, and the days of your bills, loans and goals. It can show them without your PIN. You can change this under Settings.'**
  String get linkAskBody;

  /// No description provided for @linkAskAll.
  ///
  /// In en, this message translates to:
  /// **'Yes, with amounts'**
  String get linkAskAll;

  /// No description provided for @linkAskDates.
  ///
  /// In en, this message translates to:
  /// **'Only names and days'**
  String get linkAskDates;

  /// No description provided for @linkAskNo.
  ///
  /// In en, this message translates to:
  /// **'Do not show'**
  String get linkAskNo;

  /// No description provided for @receiptWaits.
  ///
  /// In en, this message translates to:
  /// **'Received. Unlock Spendlight to add it.'**
  String get receiptWaits;

  /// No description provided for @receiptFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment failed, so nothing was added.'**
  String get receiptFailed;

  /// No description provided for @receiptCameIn.
  ///
  /// In en, this message translates to:
  /// **'This is money you received, so it was not added.'**
  String get receiptCameIn;

  /// No description provided for @receiptUnclear.
  ///
  /// In en, this message translates to:
  /// **'The amount could not be read for sure'**
  String get receiptUnclear;

  /// No description provided for @receiptUnclearBody.
  ///
  /// In en, this message translates to:
  /// **'Open Spendlight and enter it yourself.'**
  String get receiptUnclearBody;

  /// No description provided for @receiptByCard.
  ///
  /// In en, this message translates to:
  /// **'Paid by credit card. It comes with your card bill, so it was not added.'**
  String get receiptByCard;

  /// No description provided for @receiptCount.
  ///
  /// In en, this message translates to:
  /// **'Add it anyway'**
  String get receiptCount;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'{amount}, {name}'**
  String receiptTitle(String amount, String name);

  /// No description provided for @receiptAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get receiptAdded;

  /// No description provided for @billOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get billOnce;

  /// No description provided for @billTimes.
  ///
  /// In en, this message translates to:
  /// **'How many times'**
  String get billTimes;

  /// No description provided for @billTimesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String billTimesCount(int count);

  /// No description provided for @billTimesOpen.
  ///
  /// In en, this message translates to:
  /// **'Until I end it'**
  String get billTimesOpen;

  /// No description provided for @addPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get addPaid;

  /// No description provided for @addPlanned.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get addPlanned;

  /// No description provided for @planPayment.
  ///
  /// In en, this message translates to:
  /// **'Plan a payment'**
  String get planPayment;

  /// No description provided for @paysBill.
  ///
  /// In en, this message translates to:
  /// **'Pays a bill'**
  String get paysBill;

  /// No description provided for @paysBillWhich.
  ///
  /// In en, this message translates to:
  /// **'Which bill was this?'**
  String get paysBillWhich;

  /// No description provided for @paysBillBody.
  ///
  /// In en, this message translates to:
  /// **'It is then ticked off. The next time you share a receipt of {name}, that happens by itself.'**
  String paysBillBody(String name);

  /// No description provided for @goalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this goal'**
  String get goalDelete;

  /// No description provided for @goalDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'For a goal that was a mistake. Its history goes with it, and what was set aside for it is back in the months it came from.'**
  String get goalDeleteBody;

  /// No description provided for @goalDeleted.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted'**
  String goalDeleted(String name);

  /// No description provided for @goalDeletePaid.
  ///
  /// In en, this message translates to:
  /// **'Something was paid from this goal, so it can only be ended.'**
  String get goalDeletePaid;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabComing.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get tabComing;

  /// No description provided for @paceUnder.
  ///
  /// In en, this message translates to:
  /// **'{amount} under plan'**
  String paceUnder(String amount);

  /// No description provided for @paceOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over plan'**
  String paceOver(String amount);

  /// No description provided for @stillSpend.
  ///
  /// In en, this message translates to:
  /// **'What you can still spend'**
  String get stillSpend;

  /// No description provided for @amountOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} over'**
  String amountOver(String amount);

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @friendsNone.
  ///
  /// In en, this message translates to:
  /// **'Share a bill with friends'**
  String get friendsNone;

  /// No description provided for @friendsHint.
  ///
  /// In en, this message translates to:
  /// **'A dinner, a trip or petrol, and who owes whom'**
  String get friendsHint;

  /// No description provided for @comingSum.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}} for {amount} before your next pay'**
  String comingSum(int count, String amount);

  /// No description provided for @comingNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing more to pay before your next pay'**
  String get comingNone;

  /// No description provided for @planPay.
  ///
  /// In en, this message translates to:
  /// **'Your pay'**
  String get planPay;

  /// No description provided for @planPayments.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get planPayments;

  /// No description provided for @planLater.
  ///
  /// In en, this message translates to:
  /// **'For later'**
  String get planLater;

  /// No description provided for @planAllPlaced.
  ///
  /// In en, this message translates to:
  /// **'Every rupee has a place'**
  String get planAllPlaced;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'{amount} is not planned yet'**
  String planFree(String amount);

  /// No description provided for @planTooMuch.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than you have'**
  String planTooMuch(String amount);

  /// No description provided for @planSoFar.
  ///
  /// In en, this message translates to:
  /// **'{amount} spent so far'**
  String planSoFar(String amount);

  /// No description provided for @lineNewChoose.
  ///
  /// In en, this message translates to:
  /// **'New word: choose its category'**
  String get lineNewChoose;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed on this phone'**
  String get notificationsAllowed;

  /// No description provided for @notificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Off on this phone. Tap to allow them.'**
  String get notificationsBlocked;

  /// No description provided for @receiptsSetting.
  ///
  /// In en, this message translates to:
  /// **'Shared receipts'**
  String get receiptsSetting;

  /// No description provided for @receiptsSettingHint.
  ///
  /// In en, this message translates to:
  /// **'Share a payment screenshot with Spendlight, and it says what was added'**
  String get receiptsSettingHint;

  /// No description provided for @linkPlanned.
  ///
  /// In en, this message translates to:
  /// **'{name} is planned'**
  String linkPlanned(String name);

  /// No description provided for @linkBack.
  ///
  /// In en, this message translates to:
  /// **'To Event Counter'**
  String get linkBack;

  /// No description provided for @saveSoon.
  ///
  /// In en, this message translates to:
  /// **'To put aside this month'**
  String get saveSoon;

  /// No description provided for @saveBy.
  ///
  /// In en, this message translates to:
  /// **'Needed by {date}'**
  String saveBy(String date);

  /// No description provided for @receiptKnown.
  ///
  /// In en, this message translates to:
  /// **'It was added before, so nothing changed.'**
  String get receiptKnown;

  /// No description provided for @addReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get addReceived;

  /// No description provided for @dueChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get dueChoose;

  /// No description provided for @incomeRepeats.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get incomeRepeats;

  /// No description provided for @incomeRepeatsHint.
  ///
  /// In en, this message translates to:
  /// **'Added by itself when a month starts'**
  String get incomeRepeatsHint;

  /// No description provided for @autoMonths.
  ///
  /// In en, this message translates to:
  /// **'Start months by themselves'**
  String get autoMonths;

  /// No description provided for @autoMonthsHint.
  ///
  /// In en, this message translates to:
  /// **'With the bills of the month before'**
  String get autoMonthsHint;

  /// No description provided for @monthBegan.
  ///
  /// In en, this message translates to:
  /// **'{month} has started with last month\'s bills'**
  String monthBegan(String month);

  /// No description provided for @monthBeganHint.
  ///
  /// In en, this message translates to:
  /// **'Change the amounts that are different now.'**
  String get monthBeganHint;

  /// No description provided for @monthBeganLook.
  ///
  /// In en, this message translates to:
  /// **'See the bills'**
  String get monthBeganLook;

  /// No description provided for @monthBeganOk.
  ///
  /// In en, this message translates to:
  /// **'All fine'**
  String get monthBeganOk;

  /// No description provided for @oldBills.
  ///
  /// In en, this message translates to:
  /// **'Not ticked in {month}: {names}'**
  String oldBills(String month, String names);

  /// No description provided for @oldBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Were they paid? A loan only goes down once its EMI is ticked.'**
  String get oldBillsHint;

  /// No description provided for @oldBillsPaid.
  ///
  /// In en, this message translates to:
  /// **'All paid'**
  String get oldBillsPaid;

  /// No description provided for @oldBillsLook.
  ///
  /// In en, this message translates to:
  /// **'Look at them'**
  String get oldBillsLook;

  /// No description provided for @cardDueAsk.
  ///
  /// In en, this message translates to:
  /// **'Enter this month\'s due'**
  String get cardDueAsk;

  /// No description provided for @cardDue.
  ///
  /// In en, this message translates to:
  /// **'This month\'s due'**
  String get cardDue;

  /// No description provided for @cardDueWhole.
  ///
  /// In en, this message translates to:
  /// **'The whole due on the card'**
  String get cardDueWhole;

  /// No description provided for @cardDueTick.
  ///
  /// In en, this message translates to:
  /// **'Tick what is part of this card bill. It already counts, so it is taken off.'**
  String get cardDueTick;

  /// No description provided for @cardDueCounts.
  ///
  /// In en, this message translates to:
  /// **'{amount} counts as this bill'**
  String cardDueCounts(String amount);

  /// No description provided for @cardDueTooMuch.
  ///
  /// In en, this message translates to:
  /// **'What is ticked is more than the due.'**
  String get cardDueTooMuch;

  /// No description provided for @cardDueLast.
  ///
  /// In en, this message translates to:
  /// **'Last month: {amount}'**
  String cardDueLast(String amount);

  /// No description provided for @categoryCare.
  ///
  /// In en, this message translates to:
  /// **'Personal care'**
  String get categoryCare;

  /// No description provided for @incomeAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} came last month too.'**
  String incomeAgain(String name);

  /// No description provided for @incomeAgainYes.
  ///
  /// In en, this message translates to:
  /// **'Add it every month'**
  String get incomeAgainYes;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @familyHint.
  ///
  /// In en, this message translates to:
  /// **'Who the money is spent for'**
  String get familyHint;

  /// No description provided for @familyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Who is in your family?'**
  String get familyEmpty;

  /// No description provided for @familyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add them once, and see what each of them costs a month.'**
  String get familyEmptyBody;

  /// No description provided for @familyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add somebody'**
  String get familyAdd;

  /// No description provided for @familyRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed. What was for them is for everyone now.'**
  String familyRemoved(String name);

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @forWhom.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get forWhom;

  /// No description provided for @insightsWhat.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get insightsWhat;

  /// No description provided for @insightsWhom.
  ///
  /// In en, this message translates to:
  /// **'For whom'**
  String get insightsWhom;

  /// No description provided for @memberMonth.
  ///
  /// In en, this message translates to:
  /// **'For {name} in {month}'**
  String memberMonth(String name, String month);

  /// No description provided for @memberLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than in {month}'**
  String memberLess(String amount, String month);

  /// No description provided for @memberMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than in {month}'**
  String memberMore(String amount, String month);

  /// No description provided for @memberNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet in {month}'**
  String memberNothing(String month);

  /// No description provided for @startThings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to start {month}} other{{count} things to start {month}}}'**
  String startThings(int count, String month);

  /// No description provided for @startCame.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}} this month, {amount}'**
  String startCame(int count, String amount);

  /// No description provided for @startOld.
  ///
  /// In en, this message translates to:
  /// **'Not ticked in {month}'**
  String startOld(String month);

  /// No description provided for @startOldPaid.
  ///
  /// In en, this message translates to:
  /// **'It is paid'**
  String get startOldPaid;

  /// No description provided for @startLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left over'**
  String startLeft(String amount);

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} too much'**
  String startOver(String amount);

  /// No description provided for @startFrom.
  ///
  /// In en, this message translates to:
  /// **'From {month}'**
  String startFrom(String month);

  /// No description provided for @startAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to {month}'**
  String startAdd(String month);

  /// No description provided for @startTake.
  ///
  /// In en, this message translates to:
  /// **'Take from {month}'**
  String startTake(String month);

  /// No description provided for @startDue.
  ///
  /// In en, this message translates to:
  /// **'What is due this month?'**
  String get startDue;

  /// No description provided for @startEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get startEnter;

  /// No description provided for @setupMoney.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get setupMoney;

  /// No description provided for @setupPay.
  ///
  /// In en, this message translates to:
  /// **'Your pay'**
  String get setupPay;

  /// No description provided for @setupMorePay.
  ///
  /// In en, this message translates to:
  /// **'Another pay'**
  String get setupMorePay;

  /// No description provided for @setupOwnBill.
  ///
  /// In en, this message translates to:
  /// **'Your own bill'**
  String get setupOwnBill;

  /// No description provided for @lampIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get lampIn;

  /// No description provided for @lampOut.
  ///
  /// In en, this message translates to:
  /// **'Money out, with bills'**
  String get lampOut;

  /// No description provided for @overMore.
  ///
  /// In en, this message translates to:
  /// **'More went out than came in'**
  String get overMore;

  /// No description provided for @planUnsorted.
  ///
  /// In en, this message translates to:
  /// **'Card bills and cash'**
  String get planUnsorted;

  /// No description provided for @countedTwicePaid.
  ///
  /// In en, this message translates to:
  /// **'Because the bill of {amount} is ticked as paid too, so both are counted.'**
  String countedTwicePaid(String amount);

  /// No description provided for @entryFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get entryFor;

  /// No description provided for @entryBefore.
  ///
  /// In en, this message translates to:
  /// **'{name} before'**
  String entryBefore(String name);

  /// No description provided for @entryChange.
  ///
  /// In en, this message translates to:
  /// **'Change the amount'**
  String get entryChange;

  /// No description provided for @addAgainShort.
  ///
  /// In en, this message translates to:
  /// **'Add again'**
  String get addAgainShort;
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'pa',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return TextsBn();
    case 'en':
      return TextsEn();
    case 'gu':
      return TextsGu();
    case 'hi':
      return TextsHi();
    case 'kn':
      return TextsKn();
    case 'ml':
      return TextsMl();
    case 'mr':
      return TextsMr();
    case 'pa':
      return TextsPa();
    case 'ta':
      return TextsTa();
    case 'te':
      return TextsTe();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
