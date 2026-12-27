import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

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
  /// **'Insights'**
  String get tabInsights;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @planEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan what comes next'**
  String get planEmptyTitle;

  /// No description provided for @planEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Trips, gifts, needs and wants will be ranked here, most important first.'**
  String get planEmptyBody;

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
  /// **'Your data could not be opened'**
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

  /// No description provided for @spentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get spentThisMonth;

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

  /// No description provided for @salaryNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Includes salary not received yet'**
  String get salaryNotReceived;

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

  /// No description provided for @fixedExpenses.
  ///
  /// In en, this message translates to:
  /// **'Fixed expenses'**
  String get fixedExpenses;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @fixedNone.
  ///
  /// In en, this message translates to:
  /// **'Rent, bills, loans: add what you pay every month.'**
  String get fixedNone;

  /// No description provided for @addFixed.
  ///
  /// In en, this message translates to:
  /// **'Add fixed expense'**
  String get addFixed;

  /// No description provided for @editFixed.
  ///
  /// In en, this message translates to:
  /// **'Edit fixed expense'**
  String get editFixed;

  /// No description provided for @fixedAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Everything is paid.'**
  String get fixedAllPaid;

  /// No description provided for @fixedPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{paid} paid, {open} still to pay'**
  String fixedPaidOf(String paid, String open);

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
  /// **'Nothing logged this month. Tap Add when you spend something.'**
  String get spendingNone;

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
  /// **'Fixed expenses, paid'**
  String get lineFixedPaid;

  /// No description provided for @lineFixedOpen.
  ///
  /// In en, this message translates to:
  /// **'Fixed expenses, still to pay'**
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
  /// **'Copy your fixed expenses from {month} to see what is left to spend.'**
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
  /// **'Left to spend with this plan'**
  String get leftAfterSetup;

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

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get selectNone;

  /// No description provided for @alreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get alreadyAdded;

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
  /// **'{count, plural, =0{Nothing to add} =1{Add 1 fixed expense} other{Add {count} fixed expenses}}'**
  String addCount(int count);

  /// No description provided for @monthStarted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{{month} is ready} =1{{month} is ready with 1 fixed expense} other{{month} is ready with {count} fixed expenses}}'**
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

  /// No description provided for @salaryLateNote.
  ///
  /// In en, this message translates to:
  /// **'Your salary is late, so it is not counted'**
  String get salaryLateNote;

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

  /// No description provided for @salaryStatusChange.
  ///
  /// In en, this message translates to:
  /// **'Change whether your salary has arrived'**
  String get salaryStatusChange;

  /// No description provided for @markedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{name} is unpaid again'**
  String markedUnpaid(String name);

  /// No description provided for @extraPayments.
  ///
  /// In en, this message translates to:
  /// **'These fall once more in the longer month and will be added:'**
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
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TextsEn();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
