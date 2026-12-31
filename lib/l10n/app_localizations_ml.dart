// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class TextsMl extends Texts {
  TextsMl([String locale = 'ml']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'മാസം';

  @override
  String get tabPlan => 'പ്ലാൻ';

  @override
  String get tabInsights => 'ചെലവ്';

  @override
  String get settings => 'സെറ്റിംഗ്‌സ്';

  @override
  String get insightsEmptyTitle => 'താരതമ്യം ചെയ്യാൻ ഇപ്പോൾ ഒന്നുമില്ല';

  @override
  String get insightsEmptyBody =>
      'കുറച്ച് ചെലവുകൾ ചേർത്തുകഴിഞ്ഞാൽ, പണം എവിടെ പോയെന്ന് ഇവിടെ കാണാം.';

  @override
  String get theme => 'തീം';

  @override
  String get themeSystem => 'ഫോണിലേതുപോലെ';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get themeBlack => 'പൂർണ്ണ കറുപ്പ്';

  @override
  String get privacyNote =>
      'നിങ്ങളുടെ ഡാറ്റ ഈ ഫോണിൽ എൻക്രിപ്റ്റ് ചെയ്തിരിക്കുന്നു. Spendlight-ൽ പരസ്യമില്ല, ട്രാക്കിംഗുമില്ല.';

  @override
  String get recoveryTitle => 'നിങ്ങളുടെ ഡാറ്റ തുറക്കാനായില്ല';

  @override
  String get recoverySafe =>
      'അത് ഇപ്പോഴും ഈ ഫോണിലുണ്ട്, അതിൽ ഒരു മാറ്റവും വന്നിട്ടില്ല.';

  @override
  String get recoveryKeyUnavailable =>
      'ഡാറ്റ സംരക്ഷിക്കുന്ന കീ ഫോൺ തന്നില്ല. ഇത് താൽക്കാലികമാകാം. വീണ്ടും ശ്രമിക്കൂ, അല്ലെങ്കിൽ ആദ്യം ഫോൺ റീസ്റ്റാർട്ട് ചെയ്യൂ.';

  @override
  String get recoveryKeyMissing =>
      'ഡാറ്റ സംരക്ഷിക്കുന്ന കീ ഈ ഫോണിൽ കാണാനില്ല. പുതിയ ഫോണിലേക്ക് മാറുമ്പോഴും ഇങ്ങനെ സംഭവിക്കാം.';

  @override
  String get recoveryDamaged => 'ഫയലിന് കേടുപറ്റിയിരിക്കാം.';

  @override
  String get recoveryNoRoom =>
      'സേവ് ചെയ്യാൻ ഫോൺ Spendlight-നെ അനുവദിച്ചില്ല. സാധാരണ സ്റ്റോറേജ് നിറയുമ്പോഴാണ് ഇങ്ങനെ വരുന്നത്. നിങ്ങളുടെ ഡാറ്റയ്ക്ക് കുഴപ്പമില്ല. കുറച്ച് സ്ഥലമുണ്ടാക്കി വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get recoveryNewer =>
      'ഇത് Spendlight-ന്റെ പുതിയ വേർഷനിൽ സേവ് ചെയ്തതാണ്. തുറക്കാൻ ആപ്പ് അപ്ഡേറ്റ് ചെയ്യൂ.';

  @override
  String get tryAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get readFailedTitle => 'അത് തുറക്കാനായില്ല';

  @override
  String get readFailedBody =>
      'നിങ്ങളുടെ ഡാറ്റ ഇപ്പോഴും അവിടെയുണ്ട്. വീണ്ടും ശ്രമിക്കൂ, അല്ലെങ്കിൽ ആപ്പ് ക്ലോസ് ചെയ്ത് ഒന്നുകൂടി തുറക്കൂ.';

  @override
  String get working => 'ചെയ്തുകൊണ്ടിരിക്കുന്നു';

  @override
  String get startFresh => 'പുതിയതായി തുടങ്ങുക';

  @override
  String get startFreshTitle => 'ഒന്നുമില്ലാത്ത ആപ്പിൽ തുടങ്ങണോ?';

  @override
  String get startFreshBody =>
      'പിന്നീട് തുറക്കാനായാലോ എന്ന് കരുതി പഴയ ഡാറ്റ ഈ ഫോണിൽത്തന്നെ ഉണ്ടാകും. പക്ഷേ ആപ്പ് അത് കാണിക്കില്ല.';

  @override
  String get cancel => 'വേണ്ട';

  @override
  String get close => 'ക്ലോസ് ചെയ്യുക';

  @override
  String get undo => 'പഴയപടിയാക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get delete => 'ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get add => 'ചെലവ് ചേർക്കുക';

  @override
  String get previousMonth => 'മുമ്പത്തെ മാസം';

  @override
  String get nextMonth => 'അടുത്ത മാസം';

  @override
  String dateRange(String from, String to) {
    return '$from മുതൽ $to വരെ';
  }

  @override
  String get leftToSpend => 'ചെലവാക്കാൻ ബാക്കി';

  @override
  String get overPlan => 'പ്ലാനിലും കൂടുതൽ';

  @override
  String spentSoFar(String amount) {
    return 'ഇതുവരെ ചെലവായത് $amount';
  }

  @override
  String get leftAtEnd => 'അവസാനം ബാക്കി';

  @override
  String get leftPlanned => 'പ്ലാൻ പ്രകാരം ബാക്കി';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days ദിവസത്തേക്ക്',
      one: '1 ദിവസത്തേക്ക്',
      zero: '$days ദിവസത്തേക്ക്',
    );
    return 'ദിവസം $amount വീതം, $_temp0';
  }

  @override
  String get perDayLast => 'ഇന്ന് ഈ മാസത്തെ അവസാന ദിവസമാണ്';

  @override
  String get salaryNotIn => 'ഇതുവരെ വന്നില്ല';

  @override
  String get addSalaryHint =>
      'ചെലവാക്കാൻ എത്ര ബാക്കിയുണ്ടെന്ന് കാണാൻ ശമ്പളം ചേർക്കൂ.';

  @override
  String get addSalary => 'ശമ്പളം ചേർക്കുക';

  @override
  String get partFixed => 'സ്ഥിരം';

  @override
  String get partSpent => 'ചെലവായത്';

  @override
  String beamFixed(String amount) {
    return 'സ്ഥിരം $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'ലക്ഷ്യങ്ങൾ $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'ചെലവായത് $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'ബാക്കി $amount';
  }

  @override
  String beamOver(String amount) {
    return 'കൂടുതൽ $amount';
  }

  @override
  String get seeBreakdown => 'ഇത് കണക്കാക്കിയത് എങ്ങനെയെന്ന് കാണുക';

  @override
  String get seeAll => 'എല്ലാം കാണുക';

  @override
  String get fixedNone =>
      'വാടക, EMI, ഫീസ് എന്നിങ്ങനെ വീണ്ടും വീണ്ടും വരുന്ന ബില്ലുകൾ.';

  @override
  String get fixedAllPaid => 'എല്ലാം അടച്ചു.';

  @override
  String toPay(String amount) {
    return '$amount അടയ്ക്കാനുണ്ട്';
  }

  @override
  String get allBills => 'എല്ലാ ബില്ലുകളും';

  @override
  String get stillOpen => 'അടയ്ക്കാനുള്ളത്';

  @override
  String get payButton => 'അടച്ചു';

  @override
  String get dueThisMonth => 'ഈ മാസം';

  @override
  String get addBill => 'ബിൽ ചേർക്കുക';

  @override
  String get editBill => 'ബിൽ മാറ്റുക';

  @override
  String billsOpen(String month) {
    return '$month മാസത്തിൽ അടയ്ക്കാനുള്ളത്';
  }

  @override
  String billsAllPaid(String month) {
    return '$month: എല്ലാം അടച്ചു';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month മാസത്തിൽ ഒന്നും അടയ്ക്കാനില്ല';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$whole-ൽ $paid അടച്ചു';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകൾ',
      one: '1 ബിൽ',
      zero: 'ബില്ലുകളില്ല',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month മാസത്തിൽ ബില്ലുകളില്ല';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഇനി $count എണ്ണം കൂടി അടയ്ക്കാനുണ്ട്',
      one: 'ഇനി 1 എണ്ണം കൂടി അടയ്ക്കാനുണ്ട്',
      zero: 'ഇനി ഒന്നും അടയ്ക്കാനില്ല',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'അടച്ചതായി ടിക്ക് ചെയ്യുക: $name';
  }

  @override
  String dueOn(String date) {
    return '$date-ന് അടയ്ക്കണം';
  }

  @override
  String get paid => 'അടച്ചു';

  @override
  String paidPlanned(String amount) {
    return 'അടച്ചു, പ്ലാൻ ചെയ്തത് $amount';
  }

  @override
  String get skipped => 'ഈ മാസം ഒഴിവാക്കി';

  @override
  String get noDueDay => 'അടയ്ക്കേണ്ട ദിവസം ചേർത്തിട്ടില്ല';

  @override
  String get billRepeat => 'എത്ര കൂടുമ്പോൾ';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ആഴ്ചയിലൊരിക്കൽ',
      one: 'എല്ലാ ആഴ്ചയും',
      zero: '$count ആഴ്ചയിലൊരിക്കൽ',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാസത്തിലൊരിക്കൽ',
      one: 'എല്ലാ മാസവും',
      zero: '$count മാസത്തിലൊരിക്കൽ',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'എല്ലാ വർഷവും';

  @override
  String get nextPayment => 'അടുത്ത തവണ അടയ്ക്കേണ്ടത്';

  @override
  String get amountEach => 'ഓരോ തവണത്തെയും തുക';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month മാസത്തിൽ $count തവണ, ആകെ $amount';
  }

  @override
  String billThen(String date) {
    return 'അതിനുശേഷം $date-ന്';
  }

  @override
  String billNotIn(String month) {
    return '$month മാസത്തിൽ അടയ്ക്കേണ്ട. അടയ്ക്കേണ്ട മാസത്തിൽ ഇത് കാണാം.';
  }

  @override
  String get billOver =>
      'അവസാന തവണ ഈ ദിവസത്തിന് മുമ്പാണ്, അതിനാൽ ഇനി ഒന്നും അടയ്ക്കാനില്ല.';

  @override
  String paymentOf(String date) {
    return '$date-ന് അടയ്ക്കേണ്ടത്';
  }

  @override
  String get deletePayment => 'ഈ തവണത്തേത് ഡിലീറ്റ് ചെയ്യുക';

  @override
  String deletedPayment(String name, String date) {
    return '$name: $date-ന് അടയ്ക്കേണ്ടത് ഡിലീറ്റ് ചെയ്തു';
  }

  @override
  String get endBill => 'ഈ ബിൽ അവസാനിപ്പിക്കുക';

  @override
  String billEnded(String name) {
    return '$name: അവസാനിപ്പിച്ചു';
  }

  @override
  String billsLater(String month) {
    return '$month മാസത്തിൽ ഇല്ലാത്തവ';
  }

  @override
  String billEach(String amount) {
    return 'ഓരോ തവണയും $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$count എണ്ണത്തിൽ $paid അടച്ചു';
  }

  @override
  String billNext(String date) {
    return 'അടുത്തത് $date-ന്';
  }

  @override
  String billMore(String date, int count) {
    return '$date, ഇനി $count കൂടി';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count തവണ, ആകെ $amount';
  }

  @override
  String endedOthers(String names) {
    return 'അവസാനിച്ചത്: $names.';
  }

  @override
  String get statusOpen => 'അടയ്ക്കാനുണ്ട്';

  @override
  String get statusPaid => 'അടച്ചു';

  @override
  String get statusSkipped => 'ഒഴിവാക്കി';

  @override
  String get spending => 'ചെലവ്';

  @override
  String get spendingNone => 'ഈ മാസം ഒന്നും ചേർത്തിട്ടില്ല';

  @override
  String get spendingNoneHint => 'എന്തെങ്കിലും ചെലവാക്കുമ്പോൾ + ടാപ്പ് ചെയ്യൂ.';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get yesterday => 'ഇന്നലെ';

  @override
  String get pickDate => 'തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get name => 'പേര്';

  @override
  String get amount => 'തുക';

  @override
  String get actualAmount => 'നിങ്ങൾ അടച്ച തുക';

  @override
  String get plannedAmount => 'പ്ലാൻ ചെയ്ത തുക';

  @override
  String get category => 'കാറ്റഗറി';

  @override
  String get dueDay => 'മാസത്തിൽ അടയ്ക്കേണ്ട ദിവസം';

  @override
  String get note => 'കുറിപ്പ്';

  @override
  String amountInvalid(String example) {
    return 'തുക ചേർക്കൂ, ഉദാഹരണത്തിന് $example';
  }

  @override
  String get nameMissing => 'പേര് ചേർക്കൂ';

  @override
  String get salaryTitle => 'മാസശമ്പളം';

  @override
  String get salaryLabel => 'കൈയിൽ കിട്ടുന്ന ശമ്പളം';

  @override
  String fromThisMonth(String month) {
    return '$month മുതൽ';
  }

  @override
  String onlyThisMonth(String month) {
    return '$month മാത്രം';
  }

  @override
  String get currency => 'കറൻസി';

  @override
  String get currencyLocked => 'ഒരു തുക ചേർത്തുകഴിഞ്ഞാൽ മാറ്റാനാവില്ല';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount സേവ് ചെയ്തു';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $month മാസത്തിൽ $amount സേവ് ചെയ്തു';
  }

  @override
  String get deletedExpense => 'ചെലവ് ഡിലീറ്റ് ചെയ്തു';

  @override
  String deletedFixed(String name) {
    return '$name: ഡിലീറ്റ് ചെയ്തു';
  }

  @override
  String get editExpense => 'ചെലവ് മാറ്റുക';

  @override
  String saveAsPlanned(String cost) {
    return '“$cost” എന്നതിന് പ്ലാൻ ചെയ്തതുപോലെ സേവ് ചെയ്യാൻ ടാപ്പ് ചെയ്യൂ';
  }

  @override
  String get chooseCategory => 'സേവ് ചെയ്യാൻ ഒരു കാറ്റഗറി ടാപ്പ് ചെയ്യൂ';

  @override
  String get eraseDigit => 'അവസാന അക്കം മായ്ക്കുക';

  @override
  String goesToMonth(String month) {
    return 'ഇത് $month മാസത്തിൽ സേവ് ചെയ്യും';
  }

  @override
  String deletePaidTitle(String name) {
    return '$name: ഇത് അടച്ചുകഴിഞ്ഞു';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount ചെലവിൽ നിലനിർത്തണോ, അതോ അടച്ചതും നീക്കണോ?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'ബാലൻസ് പരിശോധിച്ച കണക്കിൽ $amount അടച്ചത് ഉൾപ്പെട്ടിട്ടുണ്ട്, അതിനാൽ അത് ചെലവായി നിലനിർത്താനാവില്ല. അടച്ചതും നീക്കണോ?';
  }

  @override
  String get deletePaidLoan =>
      'ഏത് തിരഞ്ഞെടുത്താലും ഇത് ഇനി നിങ്ങളുടെ ലോണിൽ കണക്കാക്കില്ല, അതിനാൽ അവിടെ അടയ്ക്കാനുള്ള തുക വീണ്ടും കൂടും.';

  @override
  String get keepAsSpending => 'ചെലവായി നിലനിർത്തുക';

  @override
  String get removePayment => 'അടച്ചതും നീക്കുക';

  @override
  String get breakdownTitle => 'ഇത് കണക്കാക്കിയത് എങ്ങനെ';

  @override
  String get lineLent => 'കടം കൊടുത്തതും വാങ്ങിയതും';

  @override
  String get lineSalary => 'ശമ്പളം';

  @override
  String get lineSalaryExpected => 'ശമ്പളം, ഇതുവരെ കിട്ടിയില്ല';

  @override
  String get lineExtra => 'അധിക വരുമാനം';

  @override
  String get lineFixedPaid => 'ബില്ലുകൾ, അടച്ചത്';

  @override
  String get lineFixedOpen => 'ബില്ലുകൾ, അടയ്ക്കാനുള്ളത്';

  @override
  String get lineGoals => 'ലക്ഷ്യങ്ങൾക്കായി മാറ്റിവെച്ചത്';

  @override
  String get lineSpent => 'ചെലവ്';

  @override
  String get change => 'മാറ്റുക';

  @override
  String get saveFailed =>
      'അത് സേവ് ചെയ്യാനായില്ല. ഒന്നും മാറിയിട്ടില്ല, അതിനാൽ വീണ്ടും ശ്രമിക്കാം.';

  @override
  String get categoryGroceries => 'പലചരക്ക്';

  @override
  String get categoryEatingOut => 'പുറത്തെ ഭക്ഷണം';

  @override
  String get categoryTransport => 'യാത്ര';

  @override
  String get categoryShopping => 'ഷോപ്പിംഗ്';

  @override
  String get categoryHome => 'വീട്';

  @override
  String get categoryUtilities => 'കറന്റ്, വെള്ളം, ഗ്യാസ്';

  @override
  String get categoryHealth => 'ആരോഗ്യം';

  @override
  String get categoryFun => 'വിനോദം';

  @override
  String get categoryFamily => 'കുടുംബം';

  @override
  String get categoryGifts => 'സമ്മാനങ്ങൾ';

  @override
  String get categoryLoans => 'ലോണുകൾ';

  @override
  String get categoryOther => 'മറ്റുള്ളവ';

  @override
  String twoMonths(String first, String second) {
    return '$first, $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month തയ്യാറാക്കുക';
  }

  @override
  String setUpHint(String month) {
    return 'എത്ര ബാക്കിയുണ്ടെന്ന് കാണാൻ $month മാസത്തിലെ ബില്ലുകൾ പകർത്തൂ.';
  }

  @override
  String get startEmpty => 'ഒന്നുമില്ലാതെ തുടങ്ങുക';

  @override
  String newMonthTitle(String month) {
    return '$month തയ്യാറാക്കുക';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month മാസത്തിൽ ചെലവാക്കാൻ ബാക്കി';
  }

  @override
  String get shortAfterSetup => 'ഈ പ്ലാനിൽ കുറവ് വരുന്നത്';

  @override
  String get copyFrom => 'എവിടെ നിന്ന് പകർത്തണം';

  @override
  String copyFromMonth(String month) {
    return '$month മാസത്തിൽ നിന്ന്';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'പകർത്താൻ $count ബില്ലുകൾ',
      one: 'പകർത്താൻ 1 ബിൽ',
      zero: 'പകർത്താൻ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return '$count ബില്ലുകളിൽ $chosen എണ്ണം പകർത്തും';
  }

  @override
  String get selectAll => 'എല്ലാം ഓണാക്കുക';

  @override
  String get selectNone => 'എല്ലാം ഓഫാക്കുക';

  @override
  String billsAlready(String month) {
    return '$month മാസത്തിൽ ഇപ്പോഴുള്ളത്';
  }

  @override
  String billsNew(String month) {
    return '$month മാസത്തിൽ പുതിയത്';
  }

  @override
  String endedNote(String names, String amount) {
    return 'അവസാനിച്ചത്: $names. ഇനി മാസം $amount കൂടി കൈയിലുണ്ടാകും.';
  }

  @override
  String useActual(String amount) {
    return 'നിങ്ങൾ അടച്ച $amount ഉപയോഗിക്കുക';
  }

  @override
  String editAmountOf(String name) {
    return 'തുക മാറ്റുക: $name';
  }

  @override
  String startMonth(String month) {
    return '$month തുടങ്ങുക';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകൾ ചേർക്കുക',
      one: '1 ബിൽ ചേർക്കുക',
      zero: 'ചേർക്കാൻ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month തയ്യാറായി, $count ബില്ലുകളുണ്ട്',
      one: '$month തയ്യാറായി, 1 ബിൽ ഉണ്ട്',
      zero: '$month തയ്യാറായി',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'മറ്റൊരു മാസത്തിൽ നിന്ന് പകർത്തുക';

  @override
  String endedLeft(String month, String amount) {
    return '$month അവസാനിച്ചപ്പോൾ $amount ബാക്കിയുണ്ടായിരുന്നു';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month അവസാനിച്ചപ്പോൾ $amount കൂടുതൽ ചെലവായി';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month മാസത്തിൽ മാറ്റം വന്നു, ഇപ്പോൾ മാസാവസാനം $amount ബാക്കിയുണ്ട്';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month മാസത്തിൽ മാറ്റം വന്നു, ഇപ്പോൾ മാസാവസാനം $amount കൂടുതൽ ചെലവാണ്';
  }

  @override
  String carryLeft(String month) {
    return '$month മാസത്തിലേക്ക് കൊണ്ടുവരുക';
  }

  @override
  String carryOver(String month) {
    return '$month മാസത്തിൽ നിന്ന് കുറയ്ക്കുക';
  }

  @override
  String get carryFresh => 'പുതിയതായി തുടങ്ങുക';

  @override
  String get decide => 'തീരുമാനിക്കുക';

  @override
  String get lineCarryLeft => 'കഴിഞ്ഞ മാസത്തിൽ നിന്ന് കൊണ്ടുവന്നത്';

  @override
  String get lineCarryOver => 'കഴിഞ്ഞ മാസം കൂടുതൽ ചെലവായത്';

  @override
  String get salaryIsComing => 'ഇതുവരെ ഇല്ല';

  @override
  String get salaryIsLate => 'വൈകി';

  @override
  String get salaryStatus => 'ശമ്പളം വന്നോ?';

  @override
  String get salaryArrived => 'ഉവ്വ്, വന്നു';

  @override
  String get salaryWaiting => 'ഇല്ല, പക്ഷേ വരും';

  @override
  String get salaryWaitingHint => 'ചെലവാക്കാൻ ബാക്കിയുള്ളതിൽ കൂട്ടിയിട്ടുണ്ട്';

  @override
  String get salaryLate => 'വൈകുകയാണ്';

  @override
  String get salaryLateHint => 'വരുന്നതുവരെ കണക്കിൽ കൂട്ടില്ല';

  @override
  String get salaryNotCounted => 'വൈകി, കണക്കിൽ കൂട്ടിയിട്ടില്ല';

  @override
  String get salaryIsIn => 'വന്നു';

  @override
  String get salaryIsInLabel => 'എന്റെ ശമ്പളം വന്നു';

  @override
  String get addIncome => 'അധിക വരുമാനം ചേർക്കുക';

  @override
  String get editIncome => 'അധിക വരുമാനം മാറ്റുക';

  @override
  String get extraIncome => 'അധിക വരുമാനം';

  @override
  String get incomeLabel => 'ഇത് എന്തിന്റെ പണമാണ്?';

  @override
  String get monthStart => 'മാസം തുടങ്ങുന്നത്';

  @override
  String monthStartDay(int day) {
    return '$day-ആം തീയതി';
  }

  @override
  String get monthStartLast => 'മാസത്തിലെ അവസാന ദിവസം';

  @override
  String get monthStartHint =>
      'അടുത്ത ശമ്പളം വരെ എത്ര ബാക്കിയുണ്ടെന്ന് കാണാൻ ശമ്പളം കിട്ടുന്ന ദിവസം തിരഞ്ഞെടുക്കൂ.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month: $from മുതൽ $to വരെ ആയിരിക്കും. മുൻ മാസങ്ങൾക്ക് മാറ്റമില്ല.';
  }

  @override
  String get monthStartBlocked =>
      'പിന്നീടുള്ള ഒരു മാസത്തിൽ നിങ്ങൾ എന്തോ സേവ് ചെയ്തിട്ടുണ്ട്, അതിനാൽ തുടങ്ങുന്ന ദിവസം ഇപ്പോൾ മാറ്റാനാവില്ല.';

  @override
  String get lastPayment => 'അവസാനമായി അടയ്ക്കുന്ന മാസം';

  @override
  String get loansTitle => 'ലോണുകൾ';

  @override
  String get loanAdd => 'ലോൺ ചേർക്കുക';

  @override
  String get loanEdit => 'ലോൺ മാറ്റുക';

  @override
  String get loansHint =>
      'ഇനി എത്ര അടയ്ക്കാനുണ്ട്, എപ്പോൾ തീരും, കൂടുതൽ അടച്ചാൽ എത്ര ലാഭിക്കാം എന്നെല്ലാം കാണൂ.';

  @override
  String get loanGone => 'ഈ ലോൺ ഇപ്പോൾ ഇവിടെയില്ല.';

  @override
  String get loanBankCounts =>
      'Spendlight ഏകദേശ കണക്ക് മാത്രമാണ് കാണിക്കുന്നത്. ബാങ്കുകൾ ദിവസം കണക്കാക്കി പലിശ കൂട്ടുകയോ ഫീസ് ഈടാക്കുകയോ ചെയ്യാം, അതിനാൽ ബാങ്കിന്റെ സ്റ്റേറ്റ്മെന്റിലുള്ളതാണ് ശരിയായ കണക്ക്.';

  @override
  String loanEndsAbout(String month) {
    return 'ഏകദേശം $month മാസത്തിൽ തീരും';
  }

  @override
  String get loanNeverEnds => 'ഈ EMI കൊണ്ട് ലോൺ ഒരിക്കലും തീരില്ല';

  @override
  String loanNeverEndsBody(String amount) {
    return 'മാസം ഏകദേശം $amount പലിശയുണ്ട്. EMI അതിലും കൂടുതലായിരിക്കണം, അല്ലെങ്കിൽ ലോൺ ഒരിക്കലും തീരില്ല.';
  }

  @override
  String get loanTooFar => '100 വർഷത്തിലധികം എടുക്കും';

  @override
  String get loanTooFarBody =>
      'ഈ EMI കൊണ്ട് ലോൺ കാര്യമായി കുറയുന്നില്ല. EMI-യും പലിശ നിരക്കും ശരിയാണോ എന്ന് നോക്കൂ.';

  @override
  String get loanNothingLeft => 'ഇനി ഒന്നും അടയ്ക്കാനില്ല';

  @override
  String loanPaidOffOn(String month) {
    return '$month മാസത്തിൽ അടച്ചുതീർത്തു';
  }

  @override
  String get loanOwed => 'ഇനി അടയ്ക്കാനുള്ളത്, ഏകദേശം';

  @override
  String loanOwedUnpaid(String amount) {
    return 'ഈ കണക്കിൽ $amount കൂടി അടയ്ക്കാനുണ്ടായിരുന്നു.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'എടുത്ത $amount ലോണിൽ';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഇനി $count EMI കൂടി',
      one: 'ഇനി 1 EMI കൂടി',
      zero: 'ഇനി EMI ഇല്ല',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'ഇനി അടയ്ക്കാനുള്ള പലിശ, ഏകദേശം';

  @override
  String loanRateShown(String rate) {
    return 'വർഷം $rate% നിരക്കിൽ';
  }

  @override
  String get loanNoInterest => 'പലിശയില്ല';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'അടുത്തത് $date-ന്';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'അടുത്തത് $date-ന്. ബില്ലിലുള്ളത് $amount.';
  }

  @override
  String get loanChart => 'ഇനി അടയ്ക്കാനുള്ളത്';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'ഇപ്പോൾ $amount, $month കഴിഞ്ഞാൽ ഒന്നുമില്ല';
  }

  @override
  String get loanChartNow => 'ഇപ്പോഴത്തെപ്പോലെ';

  @override
  String get loanChartExtra => 'കൂടുതൽ അടച്ചാൽ';

  @override
  String get loanFinish => 'അടച്ചുതീർത്തു';

  @override
  String loanFinishTitle(String name) {
    return 'ലോൺ അടച്ചുതീർത്തോ: $name?';
  }

  @override
  String get loanFinishBody =>
      'അപ്പോൾ ഇത് ലോണുകളുടെ ഏറ്റവും താഴേക്ക് മാറും. ഇനി ഒന്നും അടയ്ക്കാനില്ലെന്ന് ബാങ്ക് പറഞ്ഞതിനുശേഷം മാത്രം ഇത് ചെയ്യൂ.';

  @override
  String loanFinishBill(String name) {
    return 'ഈ ബിൽ ഇനി പുതിയ മാസങ്ങളിലേക്ക് പകർത്തില്ല: $name.';
  }

  @override
  String get loanFinishGo => 'അതെ, അടച്ചുതീർത്തു';

  @override
  String loanFinished(String name) {
    return '$name: അടച്ചുതീർത്തു';
  }

  @override
  String get loanReopen => 'ഇതുവരെ അടച്ചുതീർത്തിട്ടില്ല';

  @override
  String get loanNothingLeftBody =>
      'ബാങ്കും ഇതുതന്നെ പറയുന്നെങ്കിൽ, ഈ ലോൺ അടച്ചുതീർത്തതായി ടിക്ക് ചെയ്യൂ.';

  @override
  String get loanRemove => 'ലോൺ നീക്കുക';

  @override
  String loanRemoved(String name) {
    return '$name: നീക്കി. ഇതിന്റെ ബില്ലും ചെലവുകളും അവിടെത്തന്നെയുണ്ട്.';
  }

  @override
  String get loanBillEndTitle => 'ലോണിനൊപ്പം ബില്ലും അവസാനിപ്പിക്കണോ?';

  @override
  String loanBillEndNone(String name, String month) {
    return 'ഈ ബില്ലിന് അവസാന മാസം ചേർത്തിട്ടില്ല: $name. ഈ കണക്കിൽ അത് $month ആണ്.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” എന്ന ബില്ലിന്റെ അവസാന മാസം ഇപ്പോൾ $now ആണ്. ഈ കണക്കിൽ അത് $month ആണ്.';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month ആക്കുക';
  }

  @override
  String loanBillEndSet(String month) {
    return 'അവസാന മാസം $month ആക്കി';
  }

  @override
  String get loanNoBillTitle => 'ഈ ലോൺ അടയ്ക്കുന്ന ബില്ലില്ല';

  @override
  String get loanNoBillBody =>
      'അതിനാൽ നിങ്ങളുടെ EMI അടച്ചാലും ഇവിടെ ലോൺ കുറയില്ല. കൂടുതൽ അടച്ചാലോ ബാലൻസ് തിരുത്തിയാലോ മാത്രമേ കുറയൂ.';

  @override
  String get loanChooseBill => 'ബിൽ തിരഞ്ഞെടുക്കുക';

  @override
  String get loanWhatIf => 'കൂടുതൽ അടച്ചാൽ എന്താകും?';

  @override
  String get loanOnce => 'ഇപ്പോൾ ഒറ്റത്തവണ';

  @override
  String get loanMonthly => 'എല്ലാ മാസവും';

  @override
  String get loanExtraAmount => 'കൂടുതൽ അടയ്ക്കുന്ന തുക';

  @override
  String get loanSooner => 'EMI അതുതന്നെ';

  @override
  String get loanSmaller => 'തീരുന്ന മാസം അതുതന്നെ';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count മാസം നേരത്തേ തീരും',
      one: '1 മാസം നേരത്തേ തീരും',
      zero: 'തീരുന്ന മാസത്തിന് മാറ്റമില്ല',
    );
    return '$_temp0, ഏകദേശം $month മാസത്തിൽ';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'ഏകദേശം $month മാസത്തിൽത്തന്നെ തീരും';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'പലിശ ഏകദേശം $amount കുറയും';
  }

  @override
  String get loanSavedNoInterest => 'പലിശ കുറയില്ല';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI ഏകദേശം $amount ആയി കുറയും';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI ഓരോ മാസവും അല്പം കുറയും, ആദ്യം ഏകദേശം $amount ആകും';
  }

  @override
  String get loanAllPaid => 'ഇതോടെ ലോൺ മുഴുവനും അടഞ്ഞുതീരും';

  @override
  String get loanWhatIfHint =>
      'ഇത് പരീക്ഷിച്ചുനോക്കാൻ മാത്രം. ഒന്നും സേവ് ചെയ്യില്ല.';

  @override
  String get loanWhatIfBank =>
      'ആദ്യം ബാങ്കിനോട് ചോദിക്കൂ: ചില ബാങ്കുകൾ ഫീസ് ഈടാക്കും. EMI ആണോ തീരുന്ന മാസമാണോ മാറാതെ നിൽക്കേണ്ടതെന്ന് ചില ബാങ്കുകൾ സ്വയം തീരുമാനിക്കും.';

  @override
  String get loanExtra => 'കൂടുതൽ അടച്ചത്';

  @override
  String get loanExtraBody =>
      'ഇത് “ലോണുകൾ” കാറ്റഗറിയിൽ ഒരു ചെലവായി ഒറ്റത്തവണ സേവ് ചെയ്യും. അടയ്ക്കാനുള്ള തുക അത്രയും കുറയും.';

  @override
  String get loanExtraSaved => 'കൂടുതൽ അടച്ചത് സേവ് ചെയ്തു';

  @override
  String loanOwedAfter(String amount) {
    return 'ഇതിനുശേഷം അടയ്ക്കാനുള്ളത്: ഏകദേശം $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'ഈ കണക്കിൽ അടയ്ക്കാനുള്ളത് $amount ആണ്, ഇത് അതിലും കൂടുതലാണ്.';
  }

  @override
  String get loanCorrect => 'ബാലൻസ് തിരുത്തുക';

  @override
  String get loanCorrectBody =>
      'ബാങ്കിന്റെ സ്റ്റേറ്റ്മെന്റിലോ ആപ്പിലോ നോക്കി ചേർക്കൂ.';

  @override
  String get loanCorrected => 'ബാലൻസ് തിരുത്തി';

  @override
  String get loanBalance => 'ഇനി അടയ്ക്കാനുള്ളത്';

  @override
  String get loanAsOf => 'ഏത് ദിവസത്തെ ബാലൻസ്';

  @override
  String get loanAsOfHint =>
      'ഈ ദിവസം വരെയുള്ള എല്ലാ EMI-യും അടച്ചുകഴിഞ്ഞുള്ളത്.';

  @override
  String get loanAsOfOld =>
      'ഈ ദിവസം വരെയുള്ള എല്ലാ EMI-യും അടച്ചുകഴിഞ്ഞുള്ളത്. അതിനുശേഷമുള്ളവ, Spendlight-ൽ അവയുടെ ബില്ലുകൾ അടച്ചതായി ടിക്ക് ചെയ്യുമ്പോൾ കണക്കിൽ വരും.';

  @override
  String get loanRate => 'വാർഷിക പലിശ നിരക്ക്';

  @override
  String get loanRateHint => 'നോ-കോസ്റ്റ് EMI ആണെങ്കിൽ 0';

  @override
  String loanRateInvalid(String example) {
    return 'നിരക്ക് ചേർക്കൂ, ഉദാഹരണത്തിന് $example';
  }

  @override
  String get loanRateChanged =>
      'ബാങ്ക് നിരക്ക് മാറ്റിയോ? എങ്കിൽ ഇപ്പോൾ അടയ്ക്കാനുള്ള തുകയും ചേർക്കൂ. അപ്പോൾ മുൻ മാസങ്ങൾക്ക് പഴയ നിരക്ക് തന്നെ നിൽക്കും.';

  @override
  String get loanOriginal => 'ആദ്യം എടുത്ത ലോൺ തുക';

  @override
  String get notNeeded => 'നിർബന്ധമില്ല';

  @override
  String get loanBill => 'EMI-യുടെ ബിൽ';

  @override
  String get loanBillNew => 'പുതിയ ബിൽ ഉണ്ടാക്കുക';

  @override
  String get loanBillNone => 'ബിൽ വേണ്ട';

  @override
  String get loanBillHint =>
      'എല്ലാ മാസവും ഇത് അടച്ചതായി ടിക്ക് ചെയ്താൽ ലോൺ തനിയെ കുറയും.';

  @override
  String loanBillLater(String month) {
    return 'ഇതിന് പുതിയ ബിൽ ഉണ്ടാക്കാൻ ആദ്യം $month തയ്യാറാക്കൂ.';
  }

  @override
  String get loanBillMissing => 'ഇത് അടയ്ക്കുന്ന ബിൽ ഏതെന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String loanBillTwin(String name) {
    return '“$name” എന്ന ബിൽ നിങ്ങൾക്ക് ഇപ്പോൾത്തന്നെയുണ്ട്. അത് ഈ ലോണിന്റേതാണെങ്കിൽ മുകളിൽ അത് തിരഞ്ഞെടുക്കൂ, അല്ലെങ്കിൽ EMI രണ്ടുതവണ കണക്കിൽ വരും.';
  }

  @override
  String get loanBillTaken =>
      'ഈ ബിൽ മറ്റൊരു ലോണിന്റേതാണ്. വേറൊന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get loanDueDay => 'മാസത്തിൽ EMI അടയ്ക്കുന്ന ദിവസം';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, ഏകദേശം $month വരെ. പലിശ ഏകദേശം $amount.';
  }

  @override
  String loanPaidSince(String date) {
    return '$date മുതൽ അടച്ചത്';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: ലോണിൽ $amount കുറഞ്ഞു, പലിശ $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: പലിശയായ $interest പോലും തികഞ്ഞില്ല';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: മുഴുവനും ലോണിൽ നിന്ന് കുറഞ്ഞു';
  }

  @override
  String loanOfBill(String name) {
    return 'ഇത് അടയ്ക്കുന്ന ലോൺ: $name';
  }

  @override
  String get loanForBill => 'ഈ ലോൺ എപ്പോൾ തീരുമെന്ന് കാണുക';

  @override
  String get billPaysLoan =>
      'ഈ ബിൽ ഒരു ലോണിന്റേതാണ്, അതിനാൽ ഇത് എല്ലാ മാസവും വരും.';

  @override
  String get noLastPayment => 'അവസാന മാസമില്ല';

  @override
  String endedEven(String month) {
    return '$month മാസത്തിൽ മാറ്റം വന്നു, ഇപ്പോൾ ഒന്നും ബാക്കിയില്ല';
  }

  @override
  String carryNothing(String month) {
    return '$month മാസത്തിലേക്ക് ഒന്നും കൊണ്ടുവരേണ്ട';
  }

  @override
  String get choiceSaved => 'തിരഞ്ഞെടുത്തത് സേവ് ചെയ്തു';

  @override
  String get salaryStatusSaved => 'ശമ്പളത്തിന്റെ വിവരം സേവ് ചെയ്തു';

  @override
  String markedUnpaid(String name) {
    return '$name: വീണ്ടും അടയ്ക്കാനുള്ളതാക്കി';
  }

  @override
  String get extraPayments => 'ഇവയും നീളം കൂടിയ മാസത്തിൽ വരുന്നതിനാൽ ചേർക്കും:';

  @override
  String monthStartWait(String date) {
    return 'മുമ്പ് വരുത്തിയ മാറ്റം കാരണം ഈ മാസത്തിന് ഇപ്പോൾത്തന്നെ നീളം കൂടുതലാണ്. തുടങ്ങുന്ന ദിവസം $date മുതൽ വീണ്ടും മാറ്റാം.';
  }

  @override
  String get monthStartLaterDays =>
      'ഈ മാസം പുതിയതായി അവസാനിക്കുന്ന ദിവസത്തിന് ശേഷമുള്ള ദിവസങ്ങളിൽ എന്തോ സേവ് ചെയ്തിട്ടുണ്ട്, അതിനാൽ തുടങ്ങുന്ന ദിവസം ഇപ്പോൾ മാറ്റാനാവില്ല.';

  @override
  String get next => 'അടുത്തത്';

  @override
  String get back => 'പിന്നോട്ട്';

  @override
  String get skip => 'ഒഴിവാക്കുക';

  @override
  String get done => 'ശരി';

  @override
  String get lockTitle => 'വീണ്ടും സ്വാഗതം';

  @override
  String get lockNote => 'ഈ ഫോണിൽ എപ്പോഴും എൻക്രിപ്റ്റ് ചെയ്തിരിക്കുന്നു';

  @override
  String get enterPin => 'നിങ്ങളുടെ PIN നൽകുക';

  @override
  String get useBiometrics => 'വിരലടയാളമോ മുഖമോ ഉപയോഗിക്കുക';

  @override
  String get forgotPin => 'PIN മറന്നോ?';

  @override
  String get pinWrong => 'PIN തെറ്റാണ്';

  @override
  String get unlockReason => 'Spendlight അൺലോക്ക് ചെയ്യുക';

  @override
  String get lockBrokenTitle => 'നിങ്ങളുടെ PIN റീസെറ്റ് ചെയ്യണം';

  @override
  String get lockBroken =>
      'ഫോണിന് നിങ്ങളുടെ PIN വായിക്കാനായില്ല. പുതിയത് സെറ്റ് ചെയ്യാൻ ഫോണിന്റെ സ്വന്തം സ്ക്രീൻ ലോക്ക് ഉപയോഗിക്കൂ. നിങ്ങളുടെ ഡാറ്റ സുരക്ഷിതമാണ്.';

  @override
  String get useScreenLock => 'ഫോണിന്റെ സ്ക്രീൻ ലോക്ക് ഉപയോഗിക്കുക';

  @override
  String get resetReason =>
      'ഇത് നിങ്ങളുടെ ഫോണാണെന്ന് കാണിച്ചശേഷം പുതിയ PIN തിരഞ്ഞെടുക്കൂ';

  @override
  String get noScreenLockTitle => 'PIN റീസെറ്റ് ചെയ്യാനാവില്ല';

  @override
  String get noScreenLockBody =>
      'ഈ ഫോണിന് സ്ക്രീൻ ലോക്ക് ഇല്ല, അതിനാൽ ഇത് നിങ്ങളുടേതാണെന്ന് കാണിക്കാൻ വേറെ വഴിയില്ല. വീണ്ടും ശ്രമിച്ചുകൊണ്ടിരിക്കാം, അല്ലെങ്കിൽ എല്ലാം ഡിലീറ്റ് ചെയ്ത് വീണ്ടും തുടങ്ങാം.';

  @override
  String choosePin(int digits) {
    return '$digits അക്ക PIN തിരഞ്ഞെടുക്കുക';
  }

  @override
  String get repeatPin => 'ഒന്നുകൂടി നൽകുക';

  @override
  String get pinsDiffer => 'രണ്ട് PIN-കളും ഒരുപോലെയല്ല. വീണ്ടും തിരഞ്ഞെടുക്കൂ.';

  @override
  String get pinEasy => 'ആ PIN എളുപ്പത്തിൽ ഊഹിക്കാം. വേറൊന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get appLock => 'ആപ്പ് ലോക്ക്';

  @override
  String get lockOff => 'ഓഫ്';

  @override
  String get lockOn => 'ഓൺ';

  @override
  String get lockIsOn => 'Spendlight തുറക്കാൻ നിങ്ങളുടെ PIN വേണം';

  @override
  String get lockIsOff => 'ഈ ഫോൺ കൈയിലുള്ള ആർക്കും Spendlight തുറക്കാം';

  @override
  String get lockIntro =>
      'നിങ്ങളുടെ പണത്തിന്റെ വിവരം കാണിക്കുന്നതിന് മുമ്പ് PIN ചോദിക്കും. ലോക്ക് ഉണ്ടെങ്കിലും ഇല്ലെങ്കിലും നിങ്ങളുടെ ഡാറ്റ എപ്പോഴും എൻക്രിപ്റ്റ് ചെയ്തിരിക്കും.';

  @override
  String get setPin => 'PIN സെറ്റ് ചെയ്യുക';

  @override
  String get changePin => 'PIN മാറ്റുക';

  @override
  String get turnOffLock => 'ആപ്പ് ലോക്ക് ഓഫാക്കുക';

  @override
  String get forgottenNote =>
      'PIN മറന്നാൽ ഈ ഫോണിന്റെ സ്വന്തം സ്ക്രീൻ ലോക്ക് ഉപയോഗിച്ച് റീസെറ്റ് ചെയ്യാം.';

  @override
  String get noScreenLockNote =>
      'ഈ ഫോണിന് സ്ക്രീൻ ലോക്ക് ഇല്ല. PIN മറന്നാൽ, എല്ലാം ഡിലീറ്റ് ചെയ്താൽ മാത്രമേ ആപ്പ് വീണ്ടും തുറക്കാനാകൂ.';

  @override
  String get biometricsToo =>
      'നിങ്ങളുടെ വിരലടയാളമോ മുഖമോ ഉപയോഗിച്ചും ഇത് തുറക്കാം.';

  @override
  String get biometricsHint => 'PIN എപ്പോഴും ഉപയോഗിക്കാം';

  @override
  String get lockAfter => 'ആപ്പിൽ നിന്ന് പുറത്തുപോയാൽ ലോക്ക് ചെയ്യുന്നത്';

  @override
  String get lockNow => 'ഉടൻ';

  @override
  String get lockMinute => '1 മിനിറ്റിന് ശേഷം';

  @override
  String get lockFive => '5 മിനിറ്റിന് ശേഷം';

  @override
  String get confirmTitle => 'തുടരാൻ നിങ്ങളുടെ PIN നൽകുക';

  @override
  String get hideAmounts => 'തുകകൾ മറയ്ക്കുക';

  @override
  String get hideAmountsHint => 'തുകകൾക്ക് പകരം കുത്തുകൾ കാണിക്കും';

  @override
  String get categories => 'കാറ്റഗറികൾ';

  @override
  String get addCategory => 'കാറ്റഗറി ചേർക്കുക';

  @override
  String get editCategory => 'കാറ്റഗറി മാറ്റുക';

  @override
  String get need => 'ആവശ്യം';

  @override
  String get want => 'ആഗ്രഹം';

  @override
  String get icon => 'ഐക്കൺ';

  @override
  String get archive => 'ആർക്കൈവ് ചെയ്യുക';

  @override
  String get unarchive => 'വീണ്ടും ഉപയോഗിക്കുക';

  @override
  String get archived => 'ആർക്കൈവ് ചെയ്തവ';

  @override
  String get archivedNote =>
      'ആർക്കൈവ് ചെയ്ത കാറ്റഗറികളിൽ പഴയ ചെലവുകൾ നിലനിൽക്കും, പക്ഷേ ഇനി തിരഞ്ഞെടുക്കാൻ അവ കാണിക്കില്ല.';

  @override
  String get categoriesHint => 'ചെലവ് ചേർക്കുമ്പോൾ ഈ ക്രമത്തിൽ കാണാം.';

  @override
  String get lastCategory => 'ഒരു കാറ്റഗറിയെങ്കിലും ഉപയോഗത്തിൽ വേണം.';

  @override
  String get moveUp => 'മുകളിലേക്ക് നീക്കുക';

  @override
  String get moveDown => 'താഴേക്ക് നീക്കുക';

  @override
  String get deleteCategory => 'കാറ്റഗറി ഡിലീറ്റ് ചെയ്യുക';

  @override
  String deleteNamed(String name) {
    return 'ഡിലീറ്റ് ചെയ്യണോ: $name?';
  }

  @override
  String get erase => 'എല്ലാം ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get eraseHint => 'ഈ ഫോണിലെ എല്ലാ ഡാറ്റയും ഡിലീറ്റ് ചെയ്യും';

  @override
  String get eraseBody =>
      'ഇത് എല്ലാ തുകകളും ചെലവുകളും സെറ്റിംഗ്‌സും നിങ്ങളുടെ PIN-ഉം ഈ ഫോണിൽ നിന്ന് ഡിലീറ്റ് ചെയ്യും. ഇത് പഴയപടിയാക്കാനാവില്ല.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'എന്തെല്ലാം നിലനിൽക്കും';

  @override
  String get eraseFailed => 'എല്ലാം ഡിലീറ്റ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get welcomeTitle => 'എത്ര ബാക്കിയുണ്ടെന്ന് അറിയൂ';

  @override
  String get welcomeBody =>
      'നിങ്ങളുടെ ശമ്പളവും ബില്ലുകളും ലക്ഷ്യങ്ങളും ഒരിടത്ത്';

  @override
  String get welcomeNote => 'പരസ്യമില്ല, ട്രാക്കിംഗ് ഇല്ല';

  @override
  String get setupSalaryTitle => 'മാസം എത്ര ശമ്പളം കൈയിൽ കിട്ടും?';

  @override
  String get setupSalaryBody => 'ഏകദേശ തുക മതി.';

  @override
  String get setupBillsTitle => 'എല്ലാ മാസവും എന്തെല്ലാം അടയ്ക്കണം?';

  @override
  String get setupBillsBody => 'നിങ്ങൾക്ക് ഉള്ളവ ടാപ്പ് ചെയ്ത് തുക ചേർക്കൂ.';

  @override
  String get setupStart => 'തുടങ്ങുക';

  @override
  String get notNow => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get billRent => 'വാടക';

  @override
  String get billHomeLoan => 'ഹോം ലോൺ EMI';

  @override
  String get billElectricity => 'കറന്റ് ബിൽ';

  @override
  String get billWater => 'വെള്ളം';

  @override
  String get billInternet => 'ഇന്റർനെറ്റ്';

  @override
  String get billPhone => 'ഫോൺ';

  @override
  String get billInsurance => 'ഇൻഷുറൻസ്';

  @override
  String get billSchool => 'സ്കൂൾ ഫീസ്';

  @override
  String get billFamily => 'വീട്ടിലേക്ക് അയയ്ക്കുന്നത്';

  @override
  String get billLoan => 'ലോൺ അല്ലെങ്കിൽ EMI';

  @override
  String get billSubscriptions => 'സബ്സ്ക്രിപ്ഷനുകൾ';

  @override
  String get billHelp => 'വീട്ടുജോലിക്കാർ';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'കാത്തിരിക്കേണ്ടിവരുന്നതിന് മുമ്പ് $count തവണ കൂടി ശ്രമിക്കാം',
      one: 'കാത്തിരിക്കേണ്ടിവരുന്നതിന് മുമ്പ് 1 തവണ കൂടി ശ്രമിക്കാം',
      zero: 'കുറച്ചുനേരം കാത്തിരിക്കണം',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'ഒരുപാട് തവണ ശ്രമിച്ചു. കാത്തിരിക്കൂ: $time.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$total അക്കങ്ങളിൽ $typed എണ്ണം നൽകി';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ചെലവുകൾ ഇത് ഉപയോഗിക്കുന്നു. അവ ഇവിടേക്ക് മാറ്റുക:',
      one: '1 ചെലവ് ഇത് ഉപയോഗിക്കുന്നു. അത് ഇവിടേക്ക് മാറ്റുക:',
      zero: 'ഒരു ചെലവും ഇത് ഉപയോഗിക്കുന്നില്ല. ഇവിടേക്ക് മാറ്റുക:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'ഉറപ്പാക്കാൻ $word എന്ന് ടൈപ്പ് ചെയ്യൂ';
  }

  @override
  String setupStep(int step, int total) {
    return 'ഘട്ടം $step / $total';
  }

  @override
  String leftSoFar(String amount) {
    return 'ഇതുവരെ ചെലവാക്കാൻ ബാക്കി $amount';
  }

  @override
  String get setupLeft => 'ഇതുവരെ ചെലവാക്കാൻ ബാക്കി';

  @override
  String get setupOver => 'ശമ്പളത്തിലും കൂടുതൽ';

  @override
  String setupBillAmount(String name) {
    return 'തുക: $name';
  }

  @override
  String get categoryCash => 'ക്യാഷ്';

  @override
  String get categoryCardBill => 'കാർഡ് ബിൽ';

  @override
  String get notSorted => 'തരംതിരിച്ചിട്ടില്ല';

  @override
  String get moneyBack => 'തിരികെ കിട്ടിയ പണം';

  @override
  String get moneyBackHint =>
      'റീഫണ്ട് കിട്ടുമ്പോഴോ സുഹൃത്ത് അവരുടെ പങ്ക് തരുമ്പോഴോ ഉപയോഗിക്കാം. ഇത് നിങ്ങളുടെ ചെലവ് കുറയ്ക്കും, വരുമാനമായി ഒരിക്കലും കണക്കാക്കില്ല.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'ഈ ചെലവിന് $amount-ൽ കൂടുതൽ തിരികെ കിട്ടില്ല.';
  }

  @override
  String cameBack(String amount) {
    return '$amount തിരികെ കിട്ടി';
  }

  @override
  String get expenseTooSmall =>
      'ഈ ചെലവിന് അതിലും കൂടുതൽ ഇതിനകം തിരികെ കിട്ടിയിട്ടുണ്ട്.';

  @override
  String get deletedWithBack => 'ചെലവും തിരികെ കിട്ടിയ പണവും ഡിലീറ്റ് ചെയ്തു';

  @override
  String get cardTitle => 'എത്ര ചേർത്തിട്ടുണ്ട്?';

  @override
  String get cardBody =>
      'വാങ്ങിയപ്പോൾത്തന്നെ നിങ്ങൾ ചേർത്തവ ഇതിനകം കണക്കിലുണ്ട്. ബാക്കി മാത്രമേ ചേർക്കൂ.';

  @override
  String get cardLogged => 'നേരത്തേ ചേർത്തത്';

  @override
  String get cardNothing =>
      'ചേർക്കാൻ ഒന്നുമില്ല, എല്ലാം നേരത്തേ ചേർത്തിട്ടുണ്ട്';

  @override
  String cashSaved(String amount) {
    return '$amount ക്യാഷായി സേവ് ചെയ്തു. അതുകൊണ്ട് വാങ്ങുന്നവ വീണ്ടും ചേർക്കേണ്ട.';
  }

  @override
  String get balanceTitle => 'ഇപ്പോൾ നിങ്ങളുടെ കൈയിൽ എത്രയുണ്ട്?';

  @override
  String get balanceBody =>
      'ബാങ്ക് അക്കൗണ്ടിലുള്ളതും കൈയിലുള്ള പണവും കൂട്ടൂ, സമ്പാദ്യം കൂട്ടേണ്ട. “ക്യാഷ്” എന്നതിൽ ചേർത്ത പണം ഒഴിവാക്കൂ. കാർഡിൽ അടയ്ക്കാനുള്ളത് കുറയ്ക്കൂ, എന്നാൽ കാർഡ് ബിൽ ഇവിടത്തെ ബില്ലുകളിൽ ഉണ്ടെങ്കിൽ കുറയ്ക്കേണ്ട.';

  @override
  String get balanceSalary => 'എന്റെ ശമ്പളം വന്നു';

  @override
  String get balanceBills => 'ഇവയിൽ ഏതെങ്കിലും അടച്ചോ?';

  @override
  String get balanceInHand => 'നിങ്ങളുടെ കൈയിലുള്ള പണം';

  @override
  String balanceMissing(String amount) {
    return '$amount കുറവുണ്ട്. നിങ്ങൾ ചേർക്കാത്ത ചെലവായി ഇത് കണക്കാക്കും.';
  }

  @override
  String balanceExtra(String amount) {
    return 'പ്രതീക്ഷിച്ചതിലും $amount കൂടുതലുണ്ട്. ഇത് വരുമാനമായല്ല, തിരുത്തലായി ചേർക്കും.';
  }

  @override
  String get balanceExact => 'കൃത്യമായി ഒത്തുവരുന്നു.';

  @override
  String get balanceSaved => 'ബാലൻസ് പരിശോധിച്ചു';

  @override
  String get balanceRemove => 'ബാലൻസ് പരിശോധന നീക്കുക';

  @override
  String get balanceRemoved => 'ബാലൻസ് പരിശോധന നീക്കി';

  @override
  String get balanceDecideFirst =>
      'ആദ്യം ഇത് തീരുമാനിക്കൂ, കാരണം ഇത് നിങ്ങളുടെ കൈയിലുള്ള പണത്തിന്റെ ഭാഗമാണ്.';

  @override
  String get balanceOffer => 'ചിലത് ചേർക്കാൻ വിട്ടുപോയോ?';

  @override
  String get balanceOfferBody =>
      'ഇപ്പോൾ കൈയിൽ എത്രയുണ്ടെന്ന് ചേർക്കൂ, ബാക്കി ആപ്പ് കണക്കാക്കും.';

  @override
  String get dismiss => 'ഇപ്പോൾ വേണ്ട';

  @override
  String get checkBalance => 'കൈയിലുള്ളതുമായി ഒത്തുനോക്കുക';

  @override
  String get lineUntracked => 'നിങ്ങൾ ചേർക്കാത്ത ചെലവ്';

  @override
  String get lineAdjustment => 'ബാലൻസ് പരിശോധനയിലെ തിരുത്തൽ';

  @override
  String paidWhenTitle(String name) {
    return 'ഇത് എപ്പോൾ അടച്ചു: $name?';
  }

  @override
  String paidWhenBody(String date) {
    return 'നിങ്ങൾ $date-ന് ബാലൻസ് പരിശോധിച്ചു. അതിന് മുമ്പ് അടച്ചതാണെങ്കിൽ ആ പണം ഇതിനകം കണക്കിലുണ്ട്.';
  }

  @override
  String get paidBefore => 'പരിശോധനയ്ക്ക് മുമ്പ്';

  @override
  String get paidAfter => 'അതിനുശേഷം';

  @override
  String get files => 'ബാക്കപ്പും ഫയലുകളും';

  @override
  String get filesHint => 'സേവ്, റീസ്റ്റോർ, ഇംപോർട്ട്, എക്സ്പോർട്ട്';

  @override
  String get fileSaved => 'ഫയൽ സേവ് ചെയ്തു';

  @override
  String get fileFailed => 'അത് നടന്നില്ല. ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get backupFile => 'ബാക്കപ്പ് ഫയൽ';

  @override
  String get backupFileBody =>
      'ഇതിൽ എല്ലാമുണ്ടാകും, നിങ്ങൾ തിരഞ്ഞെടുക്കുന്ന പാസ്‌വേഡ് കൊണ്ട് എൻക്രിപ്റ്റ് ചെയ്തിരിക്കും. എവിടെ വേണമെങ്കിലും സൂക്ഷിക്കാം.';

  @override
  String get backupSave => 'ബാക്കപ്പ് ഫയൽ സേവ് ചെയ്യുക';

  @override
  String get backupOpen => 'ഫയൽ പരിശോധിക്കുക, റീസ്റ്റോർ ചെയ്യുക';

  @override
  String get backupRestore => 'ബാക്കപ്പ് റീസ്റ്റോർ ചെയ്യുക';

  @override
  String get backupSaved =>
      'ബാക്കപ്പ് സേവ് ചെയ്തു. അത് തുറക്കുന്നുണ്ടെന്ന് ഉറപ്പാക്കാൻ “ഫയൽ പരിശോധിക്കുക, റീസ്റ്റോർ ചെയ്യുക” ഉപയോഗിക്കൂ.';

  @override
  String get backupPasswordBody =>
      'ഈ ഫയലിന് ഒരു പാസ്‌വേഡ് തിരഞ്ഞെടുക്കൂ. അത് വീണ്ടെടുക്കാൻ ആർക്കും കഴിയില്ല, അതിനാൽ പാസ്‌വേഡ് ഇല്ലെങ്കിൽ ബാക്കപ്പ് നഷ്ടമാകും.';

  @override
  String get password => 'പാസ്‌വേഡ്';

  @override
  String get passwordHint =>
      'തമ്മിൽ ബന്ധമില്ലാത്ത കുറച്ച് വാക്കുകളാണ് ഏറ്റവും നല്ലത്';

  @override
  String get passwordRepeat => 'പാസ്‌വേഡ് ഒന്നുകൂടി';

  @override
  String get passwordDiffers => 'രണ്ട് പാസ്‌വേഡുകളും ഒരുപോലെയല്ല';

  @override
  String get passwordShow => 'പാസ്‌വേഡ് കാണിക്കുക';

  @override
  String get passwordHide => 'പാസ്‌വേഡ് മറയ്ക്കുക';

  @override
  String get encrypting => 'എൻക്രിപ്റ്റ് ചെയ്യുന്നു…';

  @override
  String get opening => 'തുറക്കുന്നു…';

  @override
  String get restore => 'റീസ്റ്റോർ ചെയ്യുക';

  @override
  String get restorePick => 'ഫയൽ തിരഞ്ഞെടുക്കുക';

  @override
  String get restorePickOther => 'മറ്റൊരു ഫയൽ തിരഞ്ഞെടുക്കുക';

  @override
  String get restorePickBody =>
      'Spendlight ഉണ്ടാക്കിയ ഒരു ബാക്കപ്പ് ഫയൽ തിരഞ്ഞെടുക്കൂ. എന്തെങ്കിലും മാറുന്നതിന് മുമ്പ് അതിൽ എന്താണുള്ളതെന്ന് കാണാം.';

  @override
  String get restoreLookFirst =>
      'എന്തെങ്കിലും മാറുന്നതിന് മുമ്പ് അതിൽ എന്താണുള്ളതെന്ന് കാണാം.';

  @override
  String get restoreStepFile => 'ബാക്കപ്പ് ഫയൽ';

  @override
  String get restoreStepPassword => 'അതിന്റെ പാസ്‌വേഡ്';

  @override
  String get restoreStepLook => 'അതിൽ എന്താണുള്ളതെന്ന് കാണുക';

  @override
  String get restoreOpen => 'തുറക്കുക';

  @override
  String get restoreWrongPassword =>
      'ആ പാസ്‌വേഡ് കൊണ്ട് ഈ ഫയൽ തുറക്കുന്നില്ല. പാസ്‌വേഡ് ശരിയാണെന്ന് ഉറപ്പാണെങ്കിൽ, ഫയലിന് കേടുപറ്റിയതാണ്.';

  @override
  String get restoreNewer =>
      'ഈ ബാക്കപ്പ് Spendlight-ന്റെ പുതിയ വേർഷനിൽ ഉണ്ടാക്കിയതാണ്. ആദ്യം ആപ്പ് അപ്ഡേറ്റ് ചെയ്യൂ.';

  @override
  String get restoreNotOurs => 'ഇത് പൂർണ്ണമായ ഒരു Spendlight ബാക്കപ്പ് അല്ല.';

  @override
  String get restoreFailed =>
      'ബാക്കപ്പ് റീസ്റ്റോർ ചെയ്യാനായില്ല. ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get restoreFound => 'ഈ ബാക്കപ്പിൽ';

  @override
  String get restoreHere => 'ഇപ്പോൾ ഈ ഫോണിൽ';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ലോണുകൾ',
      one: '1 ലോൺ',
      zero: 'ലോണുകളില്ല',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'കടം കൊടുത്തതിലും വാങ്ങിയതിലും $count പേർ',
      one: 'കടം കൊടുത്തതിലും വാങ്ങിയതിലും 1 ആൾ',
      zero: 'കടം കൊടുത്തതിലും വാങ്ങിയതിലും ആരുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പരിപാടികൾ',
      one: '1 പരിപാടി',
      zero: 'പരിപാടികളില്ല',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'റീസ്റ്റോർ ചെയ്താൽ ഈ ഫോണിലുള്ളത് മാറി പകരം ബാക്കപ്പിലുള്ളത് വരും. 30 ദിവസം വരെ ഇത് പഴയപടിയാക്കാം.';

  @override
  String get restoreDone => 'ബാക്കപ്പ് റീസ്റ്റോർ ചെയ്തു';

  @override
  String get restoreUndo => 'റീസ്റ്റോർ പഴയപടിയാക്കുക';

  @override
  String get restoreUndoBody =>
      'ഇത് ഈ ഫോണിൽ മുമ്പുണ്ടായിരുന്നത് തിരികെ കൊണ്ടുവരും. റീസ്റ്റോർ ചെയ്തതിന് ശേഷം ചേർത്തതെല്ലാം നഷ്ടമാകും.';

  @override
  String get restoreUndone => 'റീസ്റ്റോർ പഴയപടിയാക്കി';

  @override
  String get csv => 'സ്പ്രെഡ്ഷീറ്റ് ഫയൽ (CSV)';

  @override
  String get csvBody =>
      'മറ്റ് പ്രോഗ്രാമുകളിൽ ഉപയോഗിക്കാൻ. ഇതിൽ നിങ്ങളുടെ മാസങ്ങൾ, ബില്ലുകൾ, ചേർത്തവ, ലക്ഷ്യങ്ങൾ, ലോണുകൾ, പരിപാടികൾ, കടം കൊടുത്തതും വാങ്ങിയതുമായ പണം എന്നിവയുണ്ട്. എന്നാൽ ലിമിറ്റുകളും തീമുകളും ഉപയോഗിക്കാത്ത കാറ്റഗറികളും ഇല്ല.';

  @override
  String get csvExport => 'CSV ആയി എക്സ്പോർട്ട് ചെയ്യുക';

  @override
  String get csvImport => 'CSV ഫയൽ ഇംപോർട്ട് ചെയ്യുക';

  @override
  String get csvWarning =>
      'ഈ ഫയൽ എൻക്രിപ്റ്റ് ചെയ്തതല്ല. ഇത് കിട്ടുന്ന ആർക്കും വായിക്കാം.';

  @override
  String get importPickBody =>
      'Spendlight-ൽ നിന്നോ ബാങ്കിൽ നിന്നോ മറ്റൊരു ആപ്പിൽ നിന്നോ എക്സ്പോർട്ട് ചെയ്ത ഫയൽ തിരഞ്ഞെടുക്കൂ.';

  @override
  String get importStepFile => 'ഫയൽ';

  @override
  String get importStepColumns => 'അതിലെ കോളങ്ങളുടെ അർത്ഥം';

  @override
  String get importStepCheck => 'പരിശോധിച്ചശേഷം ഇംപോർട്ട് ചെയ്യുക';

  @override
  String get importNew => 'ഇംപോർട്ട് ചെയ്യാനുള്ളത്';

  @override
  String get importHere => 'ഇവിടെ ഉള്ളത്';

  @override
  String get importBad => 'വായിക്കാനാവാത്തത്';

  @override
  String get importFirst => 'ആദ്യത്തെ ചിലത്';

  @override
  String get importNow => 'ഇംപോർട്ട് ചെയ്യുക';

  @override
  String get importOwn =>
      'ഈ ഫയൽ Spendlight-ൽ നിന്ന് എക്സ്പോർട്ട് ചെയ്തതാണ്. ഇവിടെ ഇപ്പോഴുള്ളവയ്ക്ക് മാറ്റമൊന്നും വരില്ല.';

  @override
  String get importColumns => 'കോളങ്ങളുടെ അർത്ഥമെന്താണ്?';

  @override
  String get importNone => 'ഈ ഫയലിൽ ഇല്ല';

  @override
  String get importDate => 'തീയതി';

  @override
  String get importOrder => 'തീയതി എഴുതിയിരിക്കുന്നത്';

  @override
  String get importDayFirst => 'ദിവസം, മാസം, വർഷം';

  @override
  String get importMonthFirst => 'മാസം, ദിവസം, വർഷം';

  @override
  String get importYearFirst => 'വർഷം, മാസം, ദിവസം';

  @override
  String get importSpent => 'ചെലവായ പണം എഴുതിയിരിക്കുന്നത്';

  @override
  String get importNegative => 'മൈനസ് ആയി';

  @override
  String get importPositive => 'പ്ലസ് ആയി';

  @override
  String get importAll => 'ഈ ഫയലിലുള്ളതെല്ലാം';

  @override
  String get importDecimal => 'തുകകൾ എഴുതിയിരിക്കുന്നത്';

  @override
  String get importHeader => 'ആദ്യ വരിയിൽ കോളങ്ങളുടെ പേരുകളാണ്';

  @override
  String get importNeeds =>
      'തുടരാൻ തീയതിയുടെയും തുകയുടെയും കോളങ്ങൾ തിരഞ്ഞെടുക്കൂ.';

  @override
  String get importUnreadable => 'ഈ ഫയൽ ഒരു CSV ഫയലായി വായിക്കാനായില്ല.';

  @override
  String get importTooLarge => 'ഈ ഫയൽ വളരെ വലുതാണ്.';

  @override
  String get importBrokenOff =>
      'ഇംപോർട്ട് ഇടയ്ക്ക് നിന്നുപോയി, ഒന്നും ചേർത്തിട്ടില്ല. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get importOtherMonths =>
      'ഈ ഫയലിൽ മാസം തുടങ്ങുന്ന ദിവസം ഇവിടത്തേതല്ല. ആദ്യം അതേ ദിവസം ഇവിടെയും സെറ്റ് ചെയ്യൂ, അല്ലെങ്കിൽ പകരം ഒരു ബാക്കപ്പ് ഫയൽ റീസ്റ്റോർ ചെയ്യൂ.';

  @override
  String restoreSaved(String date) {
    return 'സേവ് ചെയ്തത്: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months മാസങ്ങൾ',
      one: '1 മാസം',
      zero: 'മാസങ്ങളില്ല',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries ചെലവുകൾ',
      one: '1 ചെലവ്',
      zero: 'ചെലവുകളില്ല',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'കോളം $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return 'ഇംപോർട്ട് ചെയ്യാൻ $valid, ഇവിടെ ഉള്ളത് $duplicates, വായിക്കാനാവാത്തത് $rejected';
  }

  @override
  String importBadDate(int line) {
    return 'വരി $line: തീയതി വായിക്കാനാവുന്നില്ല';
  }

  @override
  String importBadAmount(int line) {
    return 'വരി $line: തുക വായിക്കാനാവുന്നില്ല';
  }

  @override
  String importNoAmount(int line) {
    return 'വരി $line: ഈ കോളത്തിൽ തുകയില്ല';
  }

  @override
  String importMoreRejected(int count) {
    return 'ഇനി $count കൂടി';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count എണ്ണം ഇംപോർട്ട് ചെയ്യുക',
      one: '1 എണ്ണം ഇംപോർട്ട് ചെയ്യുക',
      zero: 'ഇംപോർട്ട് ചെയ്യാൻ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count എണ്ണം ഇംപോർട്ട് ചെയ്തു',
      one: '1 എണ്ണം ഇംപോർട്ട് ചെയ്തു',
      zero: 'ഒന്നും ഇംപോർട്ട് ചെയ്തില്ല',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$added ചേർത്തു, $skipped ഇവിടെ ഉണ്ടായിരുന്നു';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'ഈ ഫയലിലെ കറൻസി $currency ആണ്, ഇവിടെ ഉപയോഗിക്കുന്നത് അതല്ല.';
  }

  @override
  String importBadLine(int line) {
    return 'ഈ ഫയലിലെ വരി $line വായിക്കാനായില്ല. ഒന്നും ഇംപോർട്ട് ചെയ്തിട്ടില്ല.';
  }

  @override
  String balanceBillsBefore(String month) {
    return '$month മാസത്തിലെ ഇവയോ?';
  }

  @override
  String get balanceFinished =>
      'ഈ മാസം കഴിഞ്ഞു, അതിനാൽ അതിന്റെ ബാലൻസ് ഇനി പരിശോധിക്കാനാവില്ല.';

  @override
  String get salaryWhenTitle => 'ശമ്പളം എപ്പോഴാണ് വന്നത്?';

  @override
  String salaryWhenBody(String date) {
    return 'നിങ്ങൾ $date-ന് ബാലൻസ് പരിശോധിച്ചു. അപ്പോൾ ആ പണം വന്നിരുന്നെങ്കിൽ അത് കണക്കിലുണ്ട്.';
  }

  @override
  String get arrivedBefore => 'പരിശോധനയ്ക്ക് മുമ്പ്';

  @override
  String get arrivedAfter => 'അതിനുശേഷം';

  @override
  String get spentWhenTitle =>
      'ബാലൻസ് പരിശോധിക്കുന്നതിന് മുമ്പാണോ ഇത് ചെലവാക്കിയത്?';

  @override
  String get spentWhenBody =>
      'പരിശോധിച്ചപ്പോൾ പണം കുറവുണ്ടായിരുന്നു. ഇത് അതിന്റെ ഭാഗമാണെങ്കിൽ ഇതിനകം കണക്കിലുണ്ട്.';

  @override
  String get gaveWhenTitle =>
      'ബാലൻസ് പരിശോധിക്കുന്നതിന് മുമ്പാണോ ഈ പണം കൊടുത്തത്?';

  @override
  String get movedWhenTitle =>
      'ബാലൻസ് പരിശോധിക്കുന്നതിന് മുമ്പാണോ ഈ പണം മാറ്റിയത്?';

  @override
  String get cameWhenTitle =>
      'ബാലൻസ് പരിശോധിക്കുന്നതിന് മുമ്പാണോ ഈ പണം വന്നത്?';

  @override
  String get cameWhenBody =>
      'പരിശോധിച്ചപ്പോൾ പ്രതീക്ഷിച്ചതിലും കൂടുതൽ പണമുണ്ടായിരുന്നു. ഇത് അതിന്റെ ഭാഗമാണെങ്കിൽ ഇതിനകം കണക്കിലുണ്ട്.';

  @override
  String get spentBefore => 'അതെ, മുമ്പ്';

  @override
  String get spentAfter => 'അല്ല, അതിനുശേഷം';

  @override
  String get cardBillHint =>
      'വാങ്ങുമ്പോൾ ചേർക്കാത്തവയുടെ തുക മാത്രം ചേർക്കൂ. ചേർത്തവ ഇതിനകം കണക്കിലുണ്ട്.';

  @override
  String get undoFailed => 'അത് പഴയപടിയാക്കാനായില്ല.';

  @override
  String get goalNeed => 'ആവശ്യം';

  @override
  String get goalWant => 'ആഗ്രഹം';

  @override
  String get goalGift => 'സമ്മാനം';

  @override
  String get goalTrip => 'ട്രിപ്പ്';

  @override
  String get goalEmergency => 'എമർജൻസി ഫണ്ട്';

  @override
  String get goalYearly => 'വാർഷിക ചെലവ്';

  @override
  String get goalFinished => 'പൂർത്തിയായത്';

  @override
  String get goalPaused => 'നിർത്തിവെച്ചത്';

  @override
  String get goalReached => 'മുഴുവൻ തുകയും ആയി';

  @override
  String get goalReachedHow =>
      'ചെലവാക്കുമ്പോൾ “ലക്ഷ്യത്തിൽ നിന്ന് എടുക്കുക” തിരഞ്ഞെടുക്കൂ.';

  @override
  String get goalNoPlan => 'തീയതിയോ പ്രതിമാസ തുകയോ ചേർത്തിട്ടില്ല';

  @override
  String goalNoMoney(String amount) {
    return 'മാസം $amount വേണം, പക്ഷേ ഇതുവരെ ഇതിന് പണം പ്ലാൻ ചെയ്തിട്ടില്ല';
  }

  @override
  String goalReadyIn(String month) {
    return '$month മാസത്തിൽ തയ്യാറാകും';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month മാസത്തിലേ തയ്യാറാകൂ, പക്ഷേ $date-നകം വേണം';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month മാസത്തിലേ തയ്യാറാകൂ, വൈകും';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$total-ൽ $amount';
  }

  @override
  String goalShare(String amount) {
    return 'ഈ മാസം $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'ഈ മാസം $amount, പക്ഷേ $needed വേണം';
  }

  @override
  String get goalAdd => 'ലക്ഷ്യം ചേർക്കുക';

  @override
  String get goalEdit => 'ലക്ഷ്യം മാറ്റുക';

  @override
  String get moveTop => 'ഏറ്റവും മുകളിലേക്ക് നീക്കുക';

  @override
  String get moveBottom => 'ഏറ്റവും താഴേക്ക് നീക്കുക';

  @override
  String get goalsReordered => 'ക്രമം മാറ്റി';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'പൂർത്തിയായ $count ലക്ഷ്യങ്ങൾ',
      one: 'പൂർത്തിയായ 1 ലക്ഷ്യം',
      zero: 'പൂർത്തിയായ ലക്ഷ്യങ്ങളില്ല',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'പ്രതിമാസ തുക ഇവിടെ തീരും: $name';
  }

  @override
  String get goalsEmpty => 'എന്തിനാണ് പണം സ്വരൂപിക്കുന്നത്?';

  @override
  String get goalsEmptyBody =>
      'ഒരു ട്രിപ്പ്, ഒരു സമ്മാനം, അത്യാവശ്യത്തിനുള്ള പണം. ഏറ്റവും പ്രധാനപ്പെട്ട ലക്ഷ്യം ആദ്യം വെക്കൂ, പ്രതിമാസ തുക ആ ക്രമത്തിൽ വീതിക്കും.';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month മാസത്തിൽ ചെലവാക്കാൻ $amount ബാക്കിയുണ്ടാകും';
  }

  @override
  String goalsAllSet(String amount) {
    return 'ഈ മാസം $amount മാറ്റിവെച്ചു';
  }

  @override
  String get goalThisMonth => 'ഈ മാസം';

  @override
  String get goalThisMonthDone => 'മാറ്റിവെച്ചത്';

  @override
  String goalNeedsNow(String amount) {
    return '$amount വേണം';
  }

  @override
  String get goalsTitle => 'ലക്ഷ്യങ്ങൾ';

  @override
  String get goalsAmountNone =>
      'മാസം ലക്ഷ്യങ്ങൾക്ക് എത്ര വേണമെന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get goalsAmountChoose => 'തുക തിരഞ്ഞെടുക്കുക';

  @override
  String get goalsAmountTitle => 'മാസം ലക്ഷ്യങ്ങൾക്കായി';

  @override
  String get goalsAmountBody =>
      'ഇതൊരു പ്ലാനാണ്. നിങ്ങൾ പറയുമ്പോൾ മാത്രമേ പണം മാറ്റിവെച്ചതായി കണക്കാക്കൂ.';

  @override
  String get goalsAmountLabel => 'പ്രതിമാസ തുക';

  @override
  String get paceGentle => 'സാവധാനം';

  @override
  String get paceSteady => 'മിതമായി';

  @override
  String get paceStrong => 'വേഗത്തിൽ';

  @override
  String get paceNote =>
      'ബില്ലുകൾ കഴിഞ്ഞ് ബാക്കിയുള്ളതിന്റെ 10%, 20% അല്ലെങ്കിൽ 35%.';

  @override
  String setAsideAmount(String amount) {
    return '$amount മാറ്റിവെക്കുക';
  }

  @override
  String get setAsideTitle => 'ലക്ഷ്യങ്ങൾക്കായി മാറ്റിവെക്കുക';

  @override
  String goalsWaiting(String amount) {
    return 'ലക്ഷ്യങ്ങൾക്കായി $amount മാറ്റിവെക്കുക';
  }

  @override
  String get occasionsTitle => 'ആഘോഷങ്ങളും പരിപാടികളും';

  @override
  String get occasionAdd => 'പരിപാടി ചേർക്കുക';

  @override
  String get occasionEdit => 'പരിപാടി മാറ്റുക';

  @override
  String get occasionsEmpty => 'ഒരു ആഘോഷമോ കല്യാണമോ പ്ലാൻ ചെയ്യൂ';

  @override
  String get occasionsEmptyBody =>
      'ഒരൊറ്റ ബജറ്റ്, ഒപ്പം അതിന് മാത്രമായി ഒരു ചെലവ് ലിസ്റ്റും.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'കഴിഞ്ഞ $count പരിപാടികൾ',
      one: 'കഴിഞ്ഞ 1 പരിപാടി',
      zero: 'കഴിഞ്ഞ പരിപാടികളില്ല',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'ഈ പരിപാടി ഇപ്പോൾ ഇവിടെയില്ല.';

  @override
  String get occasionDiwali => 'ദീപാവലി';

  @override
  String get occasionEid => 'പെരുന്നാൾ';

  @override
  String get occasionChristmas => 'ക്രിസ്മസ്';

  @override
  String get occasionDurgaPuja => 'ദുർഗാ പൂജ';

  @override
  String get occasionOnam => 'ഓണം';

  @override
  String get occasionPongal => 'പൊങ്കൽ';

  @override
  String get occasionWedding => 'കല്യാണം';

  @override
  String get occasionHousewarming => 'ഗൃഹപ്രവേശം';

  @override
  String get occasionBirthday => 'പിറന്നാൾ';

  @override
  String get occasionTrip => 'ട്രിപ്പ്';

  @override
  String get occasionOther => 'മറ്റെന്തെങ്കിലും';

  @override
  String get occasionWhat => 'എന്താണ് പരിപാടി?';

  @override
  String get occasionBudget => 'ബജറ്റ്';

  @override
  String get occasionBudgetHidden =>
      'തുകകൾ മറച്ചിരിക്കുമ്പോൾ കഴിഞ്ഞ തവണത്തെ ബജറ്റ് ഇതിലേക്ക് വരില്ല.';

  @override
  String get occasionStart => 'ആദ്യ ദിവസം';

  @override
  String get occasionStartMissing => 'തുടങ്ങുന്ന ദിവസം തിരഞ്ഞെടുക്കൂ.';

  @override
  String get occasionEnd => 'അവസാന ദിവസം';

  @override
  String get occasionCostsPick => 'തുടക്കത്തിൽ വേണ്ട ചെലവിനങ്ങൾ';

  @override
  String get occasionCostsPickHint =>
      'വേണ്ടാത്തത് ടാപ്പ് ചെയ്ത് ഒഴിവാക്കൂ. സ്വന്തം ഇനങ്ങളും തുകകളും പിന്നീട് ചേർക്കാം.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'കഴിഞ്ഞ തവണ പ്ലാൻ ചെയ്തതുപോലെ $count ചെലവിനങ്ങൾ ഇതിലേക്ക് വരും.',
      one: 'കഴിഞ്ഞ തവണ പ്ലാൻ ചെയ്തതുപോലെ 1 ചെലവിനം ഇതിലേക്ക് വരും.',
      zero: 'കഴിഞ്ഞ തവണത്തെ ചെലവിനങ്ങളൊന്നും ഇതിലേക്ക് വരില്ല.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'പേര് അതുപോലെ വെച്ചാൽ, കഴിഞ്ഞ തവണ ശരിക്കും കൊടുത്ത തുക അതിനടുത്ത് കാണാം.';

  @override
  String get occasionDateMoves =>
      'പല ആഘോഷങ്ങളും ഓരോ വർഷവും വേറെ ദിവസമാണ് വരുന്നത്, അതിനാൽ തീയതി ശരിയാണോ എന്ന് നോക്കൂ.';

  @override
  String get occasionOnlyGroups =>
      'ഇത് നിങ്ങളുടെ ചെലവുകൾ ഒരുമിച്ച് കാണിക്കുക മാത്രമാണ് ചെയ്യുന്നത്. ഈ മാസത്തെ ബാക്കിയിൽ ഒരിക്കലും മാറ്റം വരുത്തില്ല.';

  @override
  String get costClothes => 'വസ്ത്രങ്ങൾ';

  @override
  String get costSweets => 'മധുരവും പലഹാരങ്ങളും';

  @override
  String get costGifts => 'സമ്മാനങ്ങൾ';

  @override
  String get costLights => 'ലൈറ്റുകളും അലങ്കാരങ്ങളും';

  @override
  String get costDecorations => 'അലങ്കാരങ്ങൾ';

  @override
  String get costFlowers => 'പൂക്കൾ';

  @override
  String get costPujaItems => 'പൂജാ സാധനങ്ങൾ';

  @override
  String get costCrackers => 'പടക്കം';

  @override
  String get costCleaning => 'വൃത്തിയാക്കലും പെയിന്റിംഗും';

  @override
  String get costHelpers => 'വീട്ടുജോലിക്കാർക്കുള്ള സമ്മാനം';

  @override
  String get costTravel => 'യാത്ര';

  @override
  String get costFeast => 'സദ്യ';

  @override
  String get costEidi => 'പെരുന്നാൾ പൈസ';

  @override
  String get costCharity => 'ദാനം';

  @override
  String get costTree => 'ക്രിസ്മസ് ട്രീയും അലങ്കാരങ്ങളും';

  @override
  String get costCake => 'കേക്ക്';

  @override
  String get costPandal => 'പൂജയ്ക്കുള്ള സംഭാവന';

  @override
  String get costEatingOut => 'പുറത്തെ ഭക്ഷണം';

  @override
  String get costPotAndRice => 'കലം, അരി, കരിമ്പ്';

  @override
  String get costHall => 'ഹാൾ';

  @override
  String get costCatering => 'ഭക്ഷണവും കേറ്ററിംഗും';

  @override
  String get costJewellery => 'ആഭരണങ്ങൾ';

  @override
  String get costPhotos => 'ഫോട്ടോയും വീഡിയോയും';

  @override
  String get costInvitations => 'ക്ഷണക്കത്തുകൾ';

  @override
  String get costPriest => 'പുരോഹിതനും ചടങ്ങും';

  @override
  String get costMusic => 'സംഗീതം';

  @override
  String get costMakeUp => 'മേക്കപ്പും മെഹന്ദിയും';

  @override
  String get costGuestStay => 'അതിഥികളുടെ താമസവും യാത്രയും';

  @override
  String get costReturnGifts => 'അതിഥികൾക്കുള്ള സമ്മാനങ്ങൾ';

  @override
  String get costFurniture => 'പുതിയ വീട്ടിലേക്കുള്ള സാധനങ്ങൾ';

  @override
  String get costTickets => 'ടിക്കറ്റുകൾ';

  @override
  String get costStay => 'ഹോട്ടൽ അല്ലെങ്കിൽ താമസം';

  @override
  String get costLocalTravel => 'അവിടത്തെ യാത്രകൾ';

  @override
  String get costSights => 'കാഴ്ചകളും വിനോദങ്ങളും';

  @override
  String get costSouvenirs => 'ഷോപ്പിംഗും ഓർമ്മസമ്മാനങ്ങളും';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഇനി $count ദിവസം',
      one: 'നാളെ',
      zero: 'ഇന്ന്',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return 'ദിവസം $day / $count';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം മുമ്പ് കഴിഞ്ഞു',
      one: 'ഇന്നലെ കഴിഞ്ഞു',
      zero: 'ഇന്ന് കഴിഞ്ഞു',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'ഇതുവരെ ചെലവായത്';

  @override
  String get occasionSpentAll => 'ആകെ ചെലവായത്';

  @override
  String occasionOfBudget(String amount) {
    return '$amount ബജറ്റിൽ';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'പ്ലാൻ ചെയ്ത $amount-ൽ';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$total-ൽ $amount ചെലവായി';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount ചെലവായി';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'ബാക്കിയുള്ളവയ്ക്ക് പ്ലാൻ ചെയ്തത്ര ചെലവായാൽ, ബജറ്റിൽ $amount മിച്ചമുണ്ടാകും.';
  }

  @override
  String get occasionWillFit =>
      'ബാക്കിയുള്ളവയ്ക്ക് പ്ലാൻ ചെയ്തത്ര ചെലവായാൽ, കൃത്യം ബജറ്റിൽ ഒതുങ്ങും.';

  @override
  String occasionWillOver(String amount) {
    return 'ബാക്കിയുള്ളവയ്ക്ക് പ്ലാൻ ചെയ്തത്ര ചെലവായാൽ, ബജറ്റിനേക്കാൾ $amount കൂടുതലാകും.';
  }

  @override
  String occasionSpare(String amount) {
    return 'ബജറ്റിൽ ഇനിയും $amount മിച്ചമുണ്ട്';
  }

  @override
  String occasionIsOver(String amount) {
    return 'ബജറ്റിനേക്കാൾ $amount കൂടുതൽ';
  }

  @override
  String occasionUnder(String amount) {
    return 'ബജറ്റിനേക്കാൾ $amount കുറവ്';
  }

  @override
  String get occasionExact => 'കൃത്യം ബജറ്റിൽത്തന്നെ';

  @override
  String get occasionPlanned => 'ആകെ പ്ലാൻ ചെയ്തത്';

  @override
  String get occasionStillOpen => 'ഇനി കൊടുക്കാനുള്ളത്';

  @override
  String get occasionElsewhere => 'മറ്റ് ചെലവുകൾ';

  @override
  String get occasionElsewhereHint => 'മുകളിലുള്ള ഇനങ്ങളിൽ പെടാത്തവ';

  @override
  String get occasionCosts => 'ചെലവിനങ്ങൾ';

  @override
  String get occasionCostAdd => 'ഇനം ചേർക്കുക';

  @override
  String get occasionCostNew => 'പുതിയ ഇനം';

  @override
  String get occasionCostEdit => 'ഇനം മാറ്റുക';

  @override
  String get occasionCostsNone =>
      'വസ്ത്രങ്ങൾ, ഭക്ഷണം എന്നിങ്ങനെ വേണ്ടതെല്ലാം ലിസ്റ്റ് ചെയ്യൂ. തുകകൾ പിന്നീട് ചേർക്കാം.';

  @override
  String occasionCostSettle(String name) {
    return '$name: ഇനി ഒന്നും കൊടുക്കാനില്ല';
  }

  @override
  String occasionCostSpend(String name) {
    return 'ഇതിനുള്ള ചെലവ് ചേർക്കുക: $name';
  }

  @override
  String get occasionCostPlan => 'പ്ലാൻ ചെയ്തത്';

  @override
  String get occasionCostNoAmount => 'തുക ചേർത്തിട്ടില്ല';

  @override
  String occasionCostOpen(String amount) {
    return 'ഇനി $amount കൊടുക്കാനുണ്ട്';
  }

  @override
  String occasionCostOver(String amount) {
    return 'പ്ലാൻ ചെയ്തതിലും $amount കൂടുതൽ';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'പ്ലാൻ ചെയ്തതിലും $amount കുറവ്';
  }

  @override
  String get occasionCostExact => 'പ്ലാൻ ചെയ്തതുപോലെ';

  @override
  String get occasionCostPaid => 'കൊടുത്തു';

  @override
  String get occasionCostNothing => 'ഒന്നും കൊടുത്തിട്ടില്ല';

  @override
  String occasionCostLast(String amount) {
    return 'കഴിഞ്ഞ തവണ $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'കഴിഞ്ഞ തവണ ഇതിന് $amount കൊടുത്തു.';
  }

  @override
  String get occasionCostUseLast => 'അതുതന്നെ പ്ലാൻ ചെയ്യുക';

  @override
  String occasionCostSoFar(String amount) {
    return 'ഇതുവരെ കൊടുത്തത്: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: കൊടുത്തുതീർത്തു';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: വീണ്ടും തുറന്നു';
  }

  @override
  String occasionCostDeleted(String name) {
    return '$name: നീക്കി. ഇതിന് കൊടുത്ത പണം ഇപ്പോഴും ഇവിടെ കണക്കിലുണ്ട്.';
  }

  @override
  String occasionCostRemoved(String name) {
    return '$name: നീക്കി';
  }

  @override
  String get occasionExpenses => 'ചെലവുകൾ';

  @override
  String get occasionExpensesNone => 'ഇതുവരെ ചെലവുകളില്ല';

  @override
  String get occasionExpensesNoneBody =>
      'ഇവിടെ നിന്ന് ചേർക്കുന്നവ ഈ ലിസ്റ്റിൽ കാണാം, അതിന്റെ ഇനത്തിൽ കണക്കാക്കുകയും ചെയ്യും.';

  @override
  String get occasionPick => 'മുമ്പുള്ളവ തിരഞ്ഞെടുക്കുക';

  @override
  String get occasionPickTitle => 'ചെലവുകൾ തിരഞ്ഞെടുക്കുക';

  @override
  String get occasionPickFor => 'അവ എന്തിനായിരുന്നു?';

  @override
  String get occasionPickHint => 'കുറിപ്പുകളും കാറ്റഗറികളും തുകകളും തിരയാം.';

  @override
  String get occasionPickNone =>
      'എല്ലാ ചെലവുകളും ഏതെങ്കിലും പരിപാടിയിൽ ചേർത്തിട്ടുണ്ട്, അല്ലെങ്കിൽ ഇതുവരെ ചെലവുകളില്ല.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ചെലവുകൾ ചേർക്കുക',
      one: '1 ചെലവ് ചേർക്കുക',
      zero: 'ചെലവുകൾ തിരഞ്ഞെടുക്കുക',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ചെലവുകൾ ചേർത്തു',
      one: '1 ചെലവ് ചേർത്തു',
      zero: 'ഒരു ചെലവും ചേർത്തില്ല',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'പരിപാടിക്ക് മൊത്തമായി';

  @override
  String get occasionSaving => 'പണം സ്വരൂപിക്കൽ';

  @override
  String get occasionSave => 'ഇതിനായി പണം സ്വരൂപിക്കുക';

  @override
  String get occasionSaveBody =>
      'ഒരു ലക്ഷ്യത്തിലേക്ക് എല്ലാ മാസവും കുറച്ചുവീതം മാറ്റിവെക്കാം, ഈ ചെലവുകൾക്ക് അതിൽ നിന്ന് എടുക്കാം.';

  @override
  String get occasionGoalNew => 'പുതിയ ലക്ഷ്യം ഉണ്ടാക്കുക';

  @override
  String get occasionGoalNone => 'ലക്ഷ്യം വേണ്ട';

  @override
  String get occasionGoalChange => 'മറ്റൊരു ലക്ഷ്യം തിരഞ്ഞെടുക്കുക';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$goal” എന്ന ലക്ഷ്യത്തിലെ പണം ഇനി ഇതിനുള്ളതാണ്: $name';
  }

  @override
  String occasionGoalUnset(String name) {
    return '$name: ഇതിനായി ഇനി ഒരു ലക്ഷ്യവും പണം സ്വരൂപിക്കുന്നില്ല';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” എന്ന ലക്ഷ്യത്തിൽ ഇനിയും $amount ഉണ്ട്. അത് എന്ത് ചെയ്യണമെന്ന് ആ ലക്ഷ്യത്തിന്റെ പേജിൽ തീരുമാനിക്കാം.';
  }

  @override
  String occasionOver(String name) {
    return '$name: കഴിഞ്ഞോ?';
  }

  @override
  String get occasionOverBody =>
      'ആകെ എത്ര ചെലവായെന്ന് കാണാൻ ഇത് പൂർത്തിയാക്കൂ.';

  @override
  String get occasionFinish => 'ഈ പരിപാടി പൂർത്തിയാക്കുക';

  @override
  String get occasionFinishShort => 'പൂർത്തിയാക്കുക';

  @override
  String occasionFinishTitle(String name) {
    return 'പൂർത്തിയാക്കുക: $name';
  }

  @override
  String get occasionFinishBody =>
      'ഇത് പിന്നീട് നോക്കാൻ ഇവിടെയുണ്ടാകും, അടുത്തത് പ്ലാൻ ചെയ്യാൻ സഹായിക്കുകയും ചെയ്യും.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ഇനങ്ങൾ ഇതുവരെ കൊടുത്തുതീർത്തിട്ടില്ല.',
      one: '1 ഇനം ഇതുവരെ കൊടുത്തുതീർത്തിട്ടില്ല.',
      zero: 'എല്ലാ ഇനങ്ങളും കൊടുത്തുതീർത്തു.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'കൂടുതലും ചെലവായത്';

  @override
  String occasionDone(String name) {
    return '$name: പൂർത്തിയായി';
  }

  @override
  String get occasionReopen => 'വീണ്ടും തുറക്കുക';

  @override
  String occasionReopened(String name) {
    return '$name: വീണ്ടും തുറന്നു';
  }

  @override
  String get occasionNext => 'അടുത്തത് പ്ലാൻ ചെയ്യുക';

  @override
  String get occasionDelete => 'ഈ പരിപാടി നീക്കുക';

  @override
  String occasionDeleted(String name) {
    return '$name: നീക്കി. ഇതിന്റെ ചെലവുകൾ ഇപ്പോഴും അവിടെയുണ്ട്.';
  }

  @override
  String occasionForOne(String name) {
    return 'ഇതിനാണോ: $name?';
  }

  @override
  String get occasionForAny => 'പരിപാടിക്കാണോ?';

  @override
  String occasionFor(String name) {
    return 'പരിപാടി: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'പരിപാടി: $name, $cost';
  }

  @override
  String get occasionAsk => 'ഇത് എന്തിനാണ്?';

  @override
  String get occasionNotFor => 'പരിപാടിക്കല്ല';

  @override
  String get goalCover => 'ഇതിന്റെ പണം ലക്ഷ്യത്തിൽ നിന്ന് എടുക്കുക';

  @override
  String get goalTarget => 'എത്ര വേണം?';

  @override
  String get goalOpening => 'ഇതിനകം സ്വരൂപിച്ചത്, ഉണ്ടെങ്കിൽ';

  @override
  String get goalPace => 'എങ്ങനെ സ്വരൂപിക്കണം?';

  @override
  String get goalByDate => 'ഒരു തീയതിക്കകം';

  @override
  String get goalDate => 'എപ്പോഴേക്ക് വേണം';

  @override
  String get goalByMonth => 'എല്ലാ മാസവും';

  @override
  String get goalLater => 'പിന്നീട്';

  @override
  String get goalMonthly => 'പ്രതിമാസ തുക';

  @override
  String get goalRepeat => 'വീണ്ടും വരുന്നത്';

  @override
  String everyMonths(int count) {
    return '$count മാസത്തിലൊരിക്കൽ';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'അതായത് മാസം $amount, $month മാസത്തിൽ തയ്യാറാകും.';
  }

  @override
  String get goalNoBank =>
      'Spendlight കണക്ക് സൂക്ഷിക്കുക മാത്രമാണ് ചെയ്യുന്നത്. പണം എവിടേക്കും അയയ്ക്കില്ല.';

  @override
  String get goalInIt => 'ഇപ്പോൾ ഈ ലക്ഷ്യത്തിൽ';

  @override
  String goalHolds(String amount) {
    return 'ഇപ്പോൾ ഇതിൽ $amount ഉണ്ട്';
  }

  @override
  String get goalSoFar => 'ഇതുവരെ മാറ്റിവെച്ചത്';

  @override
  String goalOf(String amount) {
    return '$amount-ൽ';
  }

  @override
  String get goalAMonth => 'മാസം തോറും';

  @override
  String get goalLess => 'മാസം കുറച്ച് മതി';

  @override
  String get goalMore => 'മാസം കൂടുതൽ വേണം';

  @override
  String goalPaceSaved(String amount) {
    return 'ഇനി മാസം $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'ഇത് $date-നകം വേണം';
  }

  @override
  String goalGets(String amount) {
    return 'ഇതിന് ഈ മാസം $amount കിട്ടും';
  }

  @override
  String get goalPausedBody => 'ഇതിന് പണം പ്ലാൻ ചെയ്തിട്ടില്ല.';

  @override
  String get goalSpentOn => 'ഇതിന് ചെലവായത്';

  @override
  String get goalKept => 'ബില്ലിനായി കരുതിയത്';

  @override
  String get goalNext => 'അടുത്തത് പ്ലാൻ ചെയ്യുക';

  @override
  String goalNextFor(String date) {
    return 'പുതിയത്, $date-നകം തയ്യാറാകണം';
  }

  @override
  String get goalAddMoney => 'പണം ചേർക്കുക';

  @override
  String get goalTakeOut => 'പണം പുറത്തെടുക്കുക';

  @override
  String get goalTakeOutShort => 'പുറത്തെടുക്കുക';

  @override
  String get goalPause => 'ഈ ലക്ഷ്യം നിർത്തിവെക്കുക';

  @override
  String get goalResume => 'ഈ ലക്ഷ്യം വീണ്ടും തുടങ്ങുക';

  @override
  String get goalEnd => 'ഈ ലക്ഷ്യം അവസാനിപ്പിക്കുക';

  @override
  String goalEnded(String name) {
    return '$name: അവസാനിപ്പിച്ചു';
  }

  @override
  String get goalHistory => 'ഹിസ്റ്ററി';

  @override
  String get goalChartNow => 'ഇപ്പോൾ';

  @override
  String get goalSetAside => 'മാറ്റിവെച്ചത്';

  @override
  String takeOutAmount(String amount) {
    return '$amount പുറത്തെടുക്കുക';
  }

  @override
  String saveAmount(String amount) {
    return '$amount സേവ് ചെയ്യുക';
  }

  @override
  String get goalTakenOut => 'പുറത്തെടുത്തത്';

  @override
  String get goalPurchase => 'വാങ്ങിയത്';

  @override
  String get goalMoveSpent =>
      'ഈ പണം ഇപ്പോൾ ലക്ഷ്യത്തിലില്ല, അല്ലെങ്കിൽ ഒരു ബില്ലിനായി കരുതിയതാണ്. അതിനാൽ ഈ വരി നിലനിൽക്കണം.';

  @override
  String get goalMoveRemoved => 'ഹിസ്റ്ററിയിൽ നിന്ന് നീക്കി';

  @override
  String get goalMoneyFreed => 'പണം ഈ മാസത്തിലേക്ക് തിരികെ വന്നു';

  @override
  String get goalMoneyAdded => 'മാറ്റിവെച്ചു';

  @override
  String goalFree(String amount) {
    return 'ബാക്കിയുള്ള $amount പുറത്തെടുക്കുക';
  }

  @override
  String get goalNotEnough => 'ലക്ഷ്യത്തിൽ അത്രയും പണമില്ല.';

  @override
  String get goalFrom => 'എവിടെ നിന്ന് എടുക്കണം';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'ഇതിനുശേഷം ചെലവാക്കാൻ ബാക്കി: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return 'ഇതിലുള്ള $amount എവിടേക്ക് മാറ്റണം?';
  }

  @override
  String get goalEndMonth => 'ഈ മാസത്തിലേക്ക് തിരികെ';

  @override
  String goalEndOther(String name) {
    return 'മറ്റൊരു ലക്ഷ്യത്തിലേക്ക്: $name';
  }

  @override
  String get goalEndKeep => 'സമ്പാദ്യമായി സൂക്ഷിക്കുക';

  @override
  String get needs => 'ആവശ്യങ്ങൾ';

  @override
  String get wants => 'ആഗ്രഹങ്ങൾ';

  @override
  String get savings => 'സമ്പാദ്യം';

  @override
  String budgetTitle(String month) {
    return '$month മാസത്തെ ലിമിറ്റുകൾ';
  }

  @override
  String get budgetChange => 'ലിമിറ്റുകൾ മാറ്റുക';

  @override
  String get budgetSet => 'ലിമിറ്റുകൾ സെറ്റ് ചെയ്യുക';

  @override
  String get budgetCategory => 'ഒരു കാറ്റഗറിക്ക് ലിമിറ്റ് വെക്കുക';

  @override
  String get budgetBody =>
      'ലിമിറ്റുകൾ ഒരു വഴികാട്ടി മാത്രമാണ്. അവ പ്ലാനിൽ കാണാം, ചെലവാക്കാൻ ബാക്കിയുള്ളതിൽ ഒരിക്കലും മാറ്റം വരുത്തില്ല.';

  @override
  String get budgetFromMine => 'കഴിഞ്ഞ മാസത്തേത്';

  @override
  String get budgetNoLimits => 'ലിമിറ്റുകൾ വേണ്ട';

  @override
  String budgetNeedsLow(String amount) {
    return 'ആവശ്യങ്ങൾക്കുള്ള ബില്ലുകൾ മാത്രം $amount ഉണ്ട്, അത് ഇതിലും കൂടുതലാണ്.';
  }

  @override
  String get budgetSavingsNote =>
      'മാസം ലക്ഷ്യങ്ങൾക്കായി വെക്കുന്ന അതേ തുകയാണ് സമ്പാദ്യം.';

  @override
  String get budgetLimit => 'പ്രതിമാസ ലിമിറ്റ്';

  @override
  String get budgetRemove => 'ഈ ലിമിറ്റ് നീക്കുക';

  @override
  String percentOfPay(int percent) {
    return 'ശമ്പളത്തിന്റെ $percent%';
  }

  @override
  String get payFrom => 'എവിടെ നിന്ന് അടയ്ക്കണം';

  @override
  String get payFromMonth => 'ഈ മാസത്തെ പണം';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'ലക്ഷ്യത്തിൽ നിന്ന് $goal. ബാക്കി $rest ഈ മാസത്തിൽ നിന്ന്.';
  }

  @override
  String get goalPaysOnce =>
      'ഈ മാസത്തേക്ക് മാത്രം. അടുത്ത മാസങ്ങളിലേക്ക് പകർത്തുമ്പോൾ വീണ്ടും ആ മാസത്തെ പണത്തിൽ നിന്നാകും.';

  @override
  String fromGoal(String amount) {
    return '$amount ലക്ഷ്യത്തിൽ നിന്ന്';
  }

  @override
  String paidFromGoals(String amount) {
    return 'ലക്ഷ്യങ്ങളിൽ നിന്ന് $amount കൂടി ചെലവായി. മാറ്റിവെച്ചപ്പോൾത്തന്നെ അത് കണക്കിൽ കൂട്ടിയതാണ്.';
  }

  @override
  String leftToGoal(String name) {
    return 'ലക്ഷ്യത്തിലേക്ക് മാറ്റുക: $name';
  }

  @override
  String get incomeFor => 'ഇത് എവിടേക്ക് ചേർക്കണം?';

  @override
  String get incomeForMonth => 'ഈ മാസത്തിലേക്ക്';

  @override
  String balanceWithGoals(String amount) {
    return 'ലക്ഷ്യങ്ങൾക്കായുള്ള $amount ഇതിൽ ഉൾപ്പെടുന്നു';
  }

  @override
  String get everyYear => 'എല്ലാ വർഷവും';

  @override
  String get everyTwoYears => '2 വർഷത്തിലൊരിക്കൽ';

  @override
  String goalNeedsMonthly(String amount) {
    return 'മാസം $amount വേണം';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'അതായത് മാസം $amount. എപ്പോൾ തയ്യാറാകുമെന്ന് കാണാൻ, സേവ് ചെയ്തശേഷം മാസം ലക്ഷ്യങ്ങൾക്ക് എത്ര വേണമെന്ന് തിരഞ്ഞെടുക്കൂ.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'അതായത് മാസം $amount. പക്ഷേ ഇതിന് മുകളിലുള്ള ലക്ഷ്യങ്ങൾ പ്രതിമാസ തുക മുഴുവൻ എടുക്കും.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'അതായത് മാസം $amount. ഇപ്പോൾ ലക്ഷ്യങ്ങൾക്കുള്ള തുക വെച്ച്, ഇത് $month മാസത്തിൽ തയ്യാറാകും.';
  }

  @override
  String get goalsNoSalary =>
      'ലക്ഷ്യങ്ങൾ ഈ മാസത്തെ ശമ്പളത്തിനായി കാത്തിരിക്കുന്നു. ശമ്പളം ചേർത്തിട്ടില്ല, അല്ലെങ്കിൽ വൈകിയതായി ടിക്ക് ചെയ്തിരിക്കുന്നു.';

  @override
  String get goalsNothingLeft =>
      'ഈ മാസം പണം മുഴുവൻ ബില്ലുകൾക്ക് വേണം, അതിനാൽ ലക്ഷ്യങ്ങൾക്ക് ഒന്നും ബാക്കിയില്ല.';

  @override
  String goalsLittleLeft(String amount) {
    return 'ബില്ലുകൾ കഴിഞ്ഞാൽ ഈ മാസം ലക്ഷ്യങ്ങൾക്ക് $amount മാത്രമേ ബാക്കിയുള്ളൂ.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, അടയ്ക്കാനുള്ളത്';
  }

  @override
  String get goalGone => 'ഈ ലക്ഷ്യം ഇപ്പോൾ ഇവിടെയില്ല.';

  @override
  String get goalNextBody =>
      'ഈ ലക്ഷ്യം അവസാനിക്കും, അടുത്ത തവണത്തേക്ക് പുതിയതൊന്ന് തുടങ്ങും.';

  @override
  String goalNextBodyDate(String date) {
    return 'ഈ ലക്ഷ്യം അവസാനിക്കും, $date ലക്ഷ്യമാക്കി പുതിയതൊന്ന് തുടങ്ങും.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'ഇതിൽ ബാക്കിയുള്ള $amount പുതിയതിലേക്ക് മാറും.';
  }

  @override
  String get goalNextGo => 'തുടങ്ങുക';

  @override
  String get goalNextDone => 'അടുത്തത് തുടങ്ങി';

  @override
  String get paceNeeded => 'നിങ്ങളുടെ ലക്ഷ്യങ്ങൾക്ക് വേണ്ടത്';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount ഈ ലക്ഷ്യത്തിലേക്ക് തിരികെ പോകും: $goal. കാരണം അതിൽ നിന്നാണ് ഇതിന് പണം എടുത്തത്. ചെലവാക്കാൻ ബാക്കിയുള്ളതിൽ മാറ്റമില്ല.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount ഈ ലക്ഷ്യത്തിലേക്ക് തിരികെ പോകും: $goal. കാരണം ആദ്യം അതിൽ നിന്നാണ് ഇതിന് പണം എടുത്തത്. ബാക്കി മാത്രമേ ഈ മാസത്തെ ചെലവ് കുറയ്ക്കൂ.';
  }

  @override
  String intoGoal(String amount) {
    return '$amount ലക്ഷ്യത്തിലേക്ക്';
  }

  @override
  String get debtLent => 'കടം കൊടുത്തത്';

  @override
  String get debtGotBack => 'തിരികെ കിട്ടിയത്';

  @override
  String get debtBorrowed => 'കടം വാങ്ങിയത്';

  @override
  String get debtPaidBack => 'തിരികെ കൊടുത്തത്';

  @override
  String get debtFromBefore => 'മുമ്പുള്ളത്';

  @override
  String get debtToGetBack => 'കിട്ടാനുള്ളത്';

  @override
  String get debtToPayBack => 'കൊടുക്കാനുള്ളത്';

  @override
  String debtGetBackAmount(String amount) {
    return '$amount കിട്ടാനുണ്ട്';
  }

  @override
  String debtOweAmount(String amount) {
    return '$amount കൊടുക്കാനുണ്ട്';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേർ',
      one: '1 ആൾ',
      zero: 'ആരുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name നിങ്ങൾക്ക് തരാനുണ്ട്';
  }

  @override
  String debtYouOwe(String name) {
    return 'നിങ്ങൾ കൊടുക്കാനുണ്ട്: $name';
  }

  @override
  String get debtAllSettled => 'ഒന്നും ബാക്കിയില്ല';

  @override
  String get debtSettled => 'തീർത്തത്';

  @override
  String get debtEmptyTitle => 'കടം കൊടുത്തിട്ടില്ല, വാങ്ങിയിട്ടുമില്ല';

  @override
  String get debtEmptyBody =>
      'സുഹൃത്തിന് കടം കൊടുക്കുന്നതും സുഹൃത്തിൽ നിന്ന് വാങ്ങുന്നതും എഴുതിവെക്കാം. പേര് ടൈപ്പ് ചെയ്താൽ മതി. Spendlight നിങ്ങളുടെ കോൺടാക്റ്റുകൾ ഒരിക്കലും നോക്കില്ല.';

  @override
  String get debtRule =>
      'കടം കൊടുക്കുന്ന പണം ചെലവാക്കാൻ ബാക്കിയുള്ളതിൽ നിന്ന് കുറയും, പക്ഷേ അത് ചെലവല്ല. തിരികെ കിട്ടുമ്പോൾ അത് വീണ്ടും കൂടും.';

  @override
  String get debtRuleBorrowed =>
      'കടം വാങ്ങുന്ന പണം ചെലവാക്കാൻ ബാക്കിയുള്ളതിൽ കൂടും, പക്ഷേ അത് വരുമാനമല്ല. തിരികെ കൊടുക്കുമ്പോൾ അത് വീണ്ടും കുറയും.';

  @override
  String get debtPersonGone => 'ഈ ആൾ ഇപ്പോൾ നിങ്ങളുടെ ലിസ്റ്റിലില്ല.';

  @override
  String debtAllBack(String amount) {
    return '$amount മുഴുവൻ തിരികെ കിട്ടി';
  }

  @override
  String debtAllPaid(String amount) {
    return '$amount മുഴുവൻ തിരികെ കൊടുത്തു';
  }

  @override
  String debtSettledWith(String name) {
    return '$name: കണക്ക് തീർത്തു';
  }

  @override
  String get debtCopy => 'മെസേജ് കോപ്പി ചെയ്യുക';

  @override
  String get debtCopied => 'കോപ്പി ചെയ്തു. ഏത് ചാറ്റിലും പേസ്റ്റ് ചെയ്യാം.';

  @override
  String debtMessage(String amount) {
    return 'എനിക്ക് $amount തരാനുണ്ട്';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'എനിക്ക് $amount തരാനുണ്ട് ($reason)';
  }

  @override
  String get debtRename => 'പേര് മാറ്റുക';

  @override
  String get debtRemovePerson => 'ലിസ്റ്റിൽ നിന്ന് നീക്കുക';

  @override
  String debtPersonRemoved(String name) {
    return '$name ഇപ്പോൾ ലിസ്റ്റിലില്ല';
  }

  @override
  String debtNotSettled(String name) {
    return 'വീണ്ടും എന്തോ ബാക്കിയുണ്ട്, അതിനാൽ $name ലിസ്റ്റിൽത്തന്നെ ഉണ്ടാകും.';
  }

  @override
  String get debtNameTaken => 'ഈ പേരിൽ മറ്റൊരാൾ ഇപ്പോൾത്തന്നെയുണ്ട്';

  @override
  String get debtNameHelper =>
      'ടൈപ്പ് ചെയ്താൽ മതി. നിങ്ങളുടെ കോൺടാക്റ്റുകൾ ഒരിക്കലും വായിക്കില്ല.';

  @override
  String get debtNote => 'എന്തിന്?';

  @override
  String get debtWhat => 'എന്താണ് നടന്നത്';

  @override
  String get debtBefore => 'മുമ്പുള്ളത്';

  @override
  String get debtBeforeHint =>
      'ഈ കടം നേരത്തേ ഉള്ളതാണ്, അതിനാൽ ഈ മാസത്തെ ബാക്കിയിൽ മാറ്റമില്ല.';

  @override
  String debtLentHint(String amount) {
    return 'തിരികെ കിട്ടുന്നതുവരെ ചെലവാക്കാൻ ബാക്കിയുള്ളത് $amount കുറയും. ഇത് ചെലവല്ല.';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'ചെലവാക്കാൻ ബാക്കിയുള്ളത് $amount കൂടും. ഇത് മുമ്പും നിങ്ങളുടേതായിരുന്നു, അതിനാൽ വരുമാനമല്ല.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'തിരികെ കൊടുക്കുന്നതുവരെ ചെലവാക്കാൻ ബാക്കിയുള്ളത് $amount കൂടും. ഇത് വരുമാനമല്ല.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'ചെലവാക്കാൻ ബാക്കിയുള്ളത് $amount കുറയും. ഇത് കുറച്ചുകാലം നിങ്ങളുടെ കൈയിൽ ഉണ്ടായിരുന്നതേയുള്ളൂ, അതിനാൽ ചെലവല്ല.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return 'അപ്പോൾ $name നിങ്ങൾക്ക് $amount തരാനുണ്ടാകും.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'അപ്പോൾ നിങ്ങൾ $amount കൊടുക്കാനുണ്ടാകും: $name.';
  }

  @override
  String debtThenSettled(String name) {
    return 'അപ്പോൾ ഒന്നും ബാക്കിയുണ്ടാകില്ല: $name.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': 'നിങ്ങൾ $amount കടം കൊടുത്തു: $name',
      'gotBack': 'നിങ്ങൾക്ക് $amount തിരികെ കിട്ടി: $name',
      'borrowed': 'നിങ്ങൾ $amount കടം വാങ്ങി: $name',
      'other': 'നിങ്ങൾ $amount തിരികെ കൊടുത്തു: $name',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'ബിൽ പങ്കിടുക';

  @override
  String get splitYourShare => 'നിങ്ങളുടെ പങ്ക്';

  @override
  String get splitWhole => 'മുഴുവൻ ബിൽ';

  @override
  String get splitIPaid => 'ഞാൻ കൊടുത്തു';

  @override
  String get splitSomeonePaid => 'സുഹൃത്ത് കൊടുത്തു';

  @override
  String get splitWhoPaid => 'ആരാണ് കൊടുത്തത്?';

  @override
  String get splitName => 'സുഹൃത്തിന്റെ പേര്';

  @override
  String get splitAdd => 'ഈ പേര് ചേർക്കുക';

  @override
  String splitTakeOut(String name) {
    return 'ഒഴിവാക്കുക: $name';
  }

  @override
  String get splitEqual => 'തുല്യ പങ്ക്';

  @override
  String get splitOwn => 'വേറെ വേറെ തുക';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേർ',
      one: '1 ആൾ',
      zero: 'ആരുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'നിങ്ങളും ഇതിൽ ഉൾപ്പെടും';

  @override
  String get splitFewer => 'ഒരാളെ കുറയ്ക്കുക';

  @override
  String get splitMore => 'ഒരാളെ കൂട്ടുക';

  @override
  String get splitYourPart => 'നിങ്ങളുടെ പങ്ക്';

  @override
  String splitLentHint(String own, String lent) {
    return 'നിങ്ങളുടെ $own മാത്രമാണ് ചെലവ്. ബാക്കി $lent കടം കൊടുത്തതാണ്, അവർ തിരികെ തരുമ്പോൾ അത് വീണ്ടും കൂടും.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'നിങ്ങളുടെ $own ചെലവാണ്, അത് കൊടുക്കാനുള്ളത്: $name. തിരികെ കൊടുക്കുമ്പോഴാണ് ബാക്കിയുള്ളത് കുറയുക.';
  }

  @override
  String get splitNeedsName =>
      'ബിൽ നിങ്ങളോടൊപ്പം പങ്കിടുന്നത് ആരെന്ന് ചേർക്കൂ.';

  @override
  String get splitNeedsPayer => 'ആരാണ് കൊടുത്തതെന്ന് ചേർക്കൂ.';

  @override
  String get splitTooMuch =>
      'മറ്റുള്ളവരുടെ പങ്ക് വളരെ കൂടുതലാണ്. ബില്ലിൽ നിങ്ങൾക്ക് ഒന്നും ബാക്കിയില്ല.';

  @override
  String get splitTooSmall => 'ഈ ബിൽ പങ്കിടാൻ പറ്റാത്തത്ര ചെറുതാണ്.';

  @override
  String get splitStop => 'പങ്കിടേണ്ട';

  @override
  String get splitOnlyLend => 'കടം കൊടുക്കൽ, വാങ്ങൽ മാത്രം';

  @override
  String splitPaidFor(String names) {
    return 'നിങ്ങൾ ഇവർക്കുവേണ്ടി കൊടുത്തു: $names';
  }

  @override
  String splitPaidBy(String name) {
    return '$name കൊടുത്തു';
  }

  @override
  String splitShares(String own, String lent) {
    return 'നിങ്ങളുടെ പങ്ക് $own, കടം കൊടുത്തത് $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. $amount കടം കൊടുത്തു.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. നിങ്ങൾ $amount കൊടുക്കാനുണ്ട്: $name.';
  }

  @override
  String get splitDeleted => 'ചെലവും അതിന്റെ കടവും ഡിലീറ്റ് ചെയ്തു';

  @override
  String get splitDeletedPaid =>
      'ചെലവ് ഡിലീറ്റ് ചെയ്തു. ഇതിന് തിരികെ കിട്ടിയതോ കൊടുത്തതോ ആയ പണം ഇപ്പോഴും “കടം കൊടുത്തതും വാങ്ങിയതും” എന്നതിലുണ്ട്.';

  @override
  String get splitMoneyBack =>
      'നിങ്ങളുടെ സ്വന്തം പങ്കിന് റീഫണ്ട് കിട്ടുമ്പോൾ ഉപയോഗിക്കാം. ഇത് നിങ്ങളുടെ ചെലവ് കുറയ്ക്കും. സുഹൃത്ത് പണം തിരികെ തരുമ്പോൾ, പകരം “കടം കൊടുത്തതും വാങ്ങിയതും” എന്നതിൽ അവരുടെ പേര് ടാപ്പ് ചെയ്യൂ.';

  @override
  String incomeInGoal(String goal) {
    return 'ഇത് മാറ്റിവെച്ചത് ഈ ലക്ഷ്യത്തിനാണ്: $goal. ഇത് മാറ്റുകയോ ഡിലീറ്റ് ചെയ്യുകയോ ചെയ്താൽ ലക്ഷ്യത്തിലും മാറ്റം വരും.';
  }

  @override
  String get importGoalShort =>
      'ഇപ്പോൾ ഇവിടെയുള്ളതും ചേർത്താൽ, ഒരു ലക്ഷ്യത്തിൽ ഉള്ളതിലും കൂടുതൽ പണം അതിൽ നിന്ന് എടുത്തതായി വരും. ഒന്നും ഇംപോർട്ട് ചെയ്തിട്ടില്ല.';

  @override
  String get goalVeryLong => 'ഇങ്ങനെ പോയാൽ 50 വർഷത്തിലധികം എടുക്കും.';

  @override
  String get reminders => 'ബിൽ റിമൈൻഡറുകൾ';

  @override
  String get remindersTurnOn => 'ബില്ലുകൾ ഓർമ്മിപ്പിക്കുക';

  @override
  String get remindersHint =>
      'Spendlight ലോക്ക് ആയിരിക്കുമ്പോഴും ഫോൺ ഇവ കാണിക്കും.';

  @override
  String get remindersOffTitle => 'ഒരു ബില്ലും വിട്ടുപോകില്ല';

  @override
  String get remindersOffBody =>
      'ബിൽ അടയ്ക്കേണ്ടതിന്റെ തലേദിവസമോ നിങ്ങൾക്ക് സൗകര്യമുള്ളപ്പോഴോ ഓർമ്മിപ്പിക്കാം.';

  @override
  String get remindersBlocked =>
      'നോട്ടിഫിക്കേഷൻ കാണിക്കാൻ ഫോൺ Spendlight-നെ അനുവദിക്കുന്നില്ല, അതിനാൽ റിമൈൻഡറുകൾ വരില്ല.';

  @override
  String get remindersStopped =>
      'Spendlight ബാക്ക്ഗ്രൗണ്ടിൽ പ്രവർത്തിക്കുന്നത് ഫോൺ തടയുന്നു, അതിനാൽ റിമൈൻഡറുകൾ വരില്ല.';

  @override
  String get openPhoneSettings => 'ഫോൺ സെറ്റിംഗ്‌സ് തുറക്കുക';

  @override
  String get reminderNone => 'ഇപ്പോൾ ഓർമ്മിപ്പിക്കാൻ ബില്ലുകളില്ല.';

  @override
  String reminderNext(String date, String time) {
    return 'അടുത്ത റിമൈൻഡർ: $date, ഏകദേശം $time';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ബില്ലുകൾക്ക് അടയ്ക്കേണ്ട ദിവസം ചേർത്തിട്ടില്ല, അതിനാൽ റിമൈൻഡർ കിട്ടില്ല',
      one: '1 ബില്ലിന് അടയ്ക്കേണ്ട ദിവസം ചേർത്തിട്ടില്ല, അതിനാൽ റിമൈൻഡർ കിട്ടില്ല',
      zero: 'എല്ലാ ബില്ലുകൾക്കും അടയ്ക്കേണ്ട ദിവസമുണ്ട്',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'അടയ്ക്കേണ്ട ദിവസത്തിന് എത്ര മുമ്പ്';

  @override
  String get onTheDay => 'അതേ ദിവസം';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം',
      one: '1 ദിവസം',
      zero: '$count ദിവസം',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം മുമ്പ്',
      one: '1 ദിവസം മുമ്പ്',
      zero: 'അതേ ദിവസം',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return 'ഏകദേശം $time';
  }

  @override
  String get remindersTimeHint =>
      'ബാറ്ററി ലാഭിക്കാൻ ഫോൺ ഇത് അല്പം വൈകി കാണിച്ചേക്കാം.';

  @override
  String get remindersNewMonth => 'പുതിയ മാസം തയ്യാറാക്കാനും ഓർമ്മിപ്പിക്കുക';

  @override
  String get remindersShow => 'റിമൈൻഡറിൽ കാണിക്കുന്നത്';

  @override
  String get remindersCount => 'എത്ര ബില്ലുകൾ എന്ന് മാത്രം';

  @override
  String get remindersNames => 'അവയുടെ പേരുകൾ';

  @override
  String get remindersAmounts => 'പേരുകളും തുകകളും';

  @override
  String get remindersCountNote =>
      'Spendlight ലോക്ക് ആയിരിക്കുമ്പോഴും ഇത് കാണിക്കാൻ, ബില്ലുകളുടെ എണ്ണവും തീയതികളും ഫോൺ എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റയ്ക്ക് പുറത്ത് സൂക്ഷിക്കും.';

  @override
  String get remindersAppHides =>
      '“സെറ്റിംഗ്‌സ്” എന്നതിൽ “തുകകൾ മറയ്ക്കുക” ഓണാണ്, അതിനാൽ റിമൈൻഡറുകളിൽ പേരുകൾ മാത്രം കാണാം.';

  @override
  String get remindersNamesNote =>
      'Spendlight ലോക്ക് ആയിരിക്കുമ്പോഴും ഇത് കാണിക്കാൻ, ഫോൺ ഇത് എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റയ്ക്ക് പുറത്ത് സൂക്ഷിക്കും. മറ്റുള്ളവർ നിങ്ങളുടെ സ്ക്രീനിൽ ഇത് കണ്ടേക്കാം.';

  @override
  String get remindersMissing => 'റിമൈൻഡറുകൾ വരുന്നില്ലേ?';

  @override
  String get remindersMissingBody =>
      'ഉപയോഗിക്കാത്ത ആപ്പുകൾ ചില ഫോണുകൾ നിർത്തിവെക്കും, അപ്പോൾ റിമൈൻഡറുകളും നിൽക്കും. ഫോണിന്റെ സെറ്റിംഗ്‌സിൽ, Spendlight തനിയെ തുടങ്ങാനും നിയന്ത്രണമില്ലാതെ ബാറ്ററി ഉപയോഗിക്കാനും അനുവദിക്കൂ. റിമൈൻഡറുകൾ കിട്ടാൻ രണ്ട് മാസത്തിലൊരിക്കലെങ്കിലും Spendlight തുറക്കുകയും വേണം.';

  @override
  String get reminderTest => 'ടെസ്റ്റ് റിമൈൻഡർ അയയ്ക്കുക';

  @override
  String get reminderTestTitle => 'ടെസ്റ്റ് റിമൈൻഡർ';

  @override
  String get reminderTestBody => 'ബിൽ റിമൈൻഡറുകൾ നിങ്ങൾക്ക് കിട്ടും.';

  @override
  String get reminderTestSent =>
      'ഇപ്പോൾ Spendlight ക്ലോസ് ചെയ്യൂ. ഒന്നോ രണ്ടോ മിനിറ്റിനുള്ളിൽ ടെസ്റ്റ് വരും.';

  @override
  String get reminderHidden => 'നിങ്ങൾക്ക് ഒരു റിമൈൻഡർ ഉണ്ട്';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ബില്ലുകൾ അടയ്ക്കണം',
      one: '1 ബിൽ അടയ്ക്കണം',
      zero: 'ബില്ലുകളൊന്നും അടയ്ക്കാനില്ല',
    );
    return '$date-ന് $_temp0';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$first മുതൽ $last വരെ $count ബില്ലുകൾ അടയ്ക്കണം';
  }

  @override
  String get reminderOpen => 'വിവരങ്ങൾക്ക് Spendlight തുറക്കൂ.';

  @override
  String reminderMore(int count) {
    return 'ഇനി $count കൂടി';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count എണ്ണം ഓട്ടോമാറ്റിക് ആയി അടയും. അക്കൗണ്ടിൽ ആവശ്യത്തിന് പണം വെക്കൂ.',
      one:
          '1 എണ്ണം ഓട്ടോമാറ്റിക് ആയി അടയും. അക്കൗണ്ടിൽ ആവശ്യത്തിന് പണം വെക്കൂ.',
      zero: 'ഒന്നും ഓട്ടോമാറ്റിക് ആയി അടയുന്നില്ല.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month ഇനി തയ്യാറാക്കാം.';
  }

  @override
  String get reminderSetUpBody => 'കഴിഞ്ഞ മാസത്തെ ബില്ലുകൾ പകർത്തൂ.';

  @override
  String get reminderLast => 'റിമൈൻഡറുകൾ തുടർന്നും കിട്ടാൻ Spendlight തുറക്കൂ';

  @override
  String get reminderLastBody =>
      'വരും മാസങ്ങളിലെ ബില്ലുകൾ ഇതുവരെ പ്ലാൻ ചെയ്തിട്ടില്ല.';

  @override
  String get remindersOffer =>
      'ബിൽ അടയ്ക്കേണ്ട ദിവസത്തിന് മുമ്പ് റിമൈൻഡർ വേണോ?';

  @override
  String get remindersChoose => 'റിമൈൻഡറുകൾ തിരഞ്ഞെടുക്കുക';

  @override
  String get remindersNo => 'വേണ്ട';

  @override
  String wasDue(String date) {
    return '$date-ന് അടയ്ക്കേണ്ടതായിരുന്നു';
  }

  @override
  String get reminder => 'റിമൈൻഡർ';

  @override
  String get reminderToPay => 'അടയ്ക്കാൻ ഓർമ്മിപ്പിക്കുക';

  @override
  String get reminderPaidAutomatically => 'ഓട്ടോമാറ്റിക് ആയി അടയും';

  @override
  String get reminderOff => 'റിമൈൻഡർ വേണ്ട';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI, ബാങ്കിലെ സ്റ്റാൻഡിംഗ് ഓർഡർ എന്നിവയ്ക്ക്. അക്കൗണ്ടിൽ ആവശ്യത്തിന് പണം വെക്കാനായി ഒരു ദിവസമോ അതിലധികമോ മുമ്പ് ഓർമ്മിപ്പിക്കും. അടച്ചതായി ടിക്ക് ചെയ്യേണ്ടത് നിങ്ങളാണ്.';

  @override
  String get noCategory => 'കാറ്റഗറി ഇല്ല';

  @override
  String get insightsHidden => 'തുകകൾക്കൊപ്പം ചാർട്ടുകളും മറച്ചിരിക്കുന്നു.';

  @override
  String get showAmounts => 'തുകകൾ കാണിക്കുക';

  @override
  String insightsNothing(String month) {
    return '$month മാസത്തിൽ ഒന്നും ചേർത്തിട്ടില്ല.';
  }

  @override
  String insightsSoFar(String month) {
    return 'ബില്ലുകളും ചെലവും, $month ഇതുവരെ';
  }

  @override
  String insightsWhole(String month) {
    return 'ബില്ലുകളും ചെലവും, $month';
  }

  @override
  String get insightsAsTables => 'ടേബിളായി കാണിക്കുക';

  @override
  String get insightsAsCharts => 'ചാർട്ടായി കാണിക്കുക';

  @override
  String insightsGoals(String amount) {
    return 'ലക്ഷ്യങ്ങളിൽ നിന്ന് $amount കൂടി ചെലവായി, അത് ഇതിൽ കൂട്ടിയിട്ടില്ല.';
  }

  @override
  String get insightsUntracked => 'ബാലൻസ് പരിശോധനയിൽ നിന്ന്';

  @override
  String get insightsNegative => 'ചെലവായതിലും കൂടുതൽ തിരികെ കിട്ടി';

  @override
  String get paceNoUntracked =>
      'നിങ്ങൾ ചേർക്കാത്ത ചെലവും ഇതിൽ കൂട്ടിയിട്ടില്ല.';

  @override
  String get paceNoGoals =>
      'ലക്ഷ്യങ്ങളിൽ നിന്ന് ചെലവായത് ഇതിൽ കൂട്ടിയിട്ടില്ല.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'ഇതുവരെ: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month മാസത്തിലെ ആദ്യ $count ദിവസം',
      one: '$month മാസത്തിലെ ആദ്യ ദിവസം',
      zero: '$month മാസത്തിന്റെ തുടക്കം',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'നിങ്ങൾ $month മാസത്തിന്റെ ഇടയ്ക്കാണ് തുടങ്ങിയത്, അതിനാൽ ശരിയായി താരതമ്യം ചെയ്യാൻ ഇപ്പോൾ ഒന്നുമില്ല.';
  }

  @override
  String get insightsTrend => 'ആറ് മാസം';

  @override
  String get insightsGroups => 'ആവശ്യങ്ങൾ, ആഗ്രഹങ്ങൾ, സമ്പാദ്യം';

  @override
  String get insightsTables => 'ചാർട്ടുകൾക്ക് പകരം ടേബിളുകൾ കാണിക്കുക';

  @override
  String get stateEmpty => 'ഒന്നും സേവ് ചെയ്തിട്ടില്ല';

  @override
  String get stateSoFar => 'ഇതുവരെ';

  @override
  String get stateNotSetUp => 'ബില്ലുകൾ ചേർത്തിട്ടില്ല';

  @override
  String statePartway(String date) {
    return '$date മുതൽ';
  }

  @override
  String get stateNothingLogged => 'ചെലവുകൾ ചേർത്തിട്ടില്ല';

  @override
  String openMonth(String month) {
    return '$month തുറക്കുക';
  }

  @override
  String get dueDayShort => 'അടയ്ക്കേണ്ട ദിവസം';

  @override
  String get trendOutline => 'വര മാത്രമുള്ള ബാർ, ഇതുവരെ പൂർണ്ണമാകാത്ത മാസമാണ്.';

  @override
  String get trendGroups =>
      'കാറ്റഗറികൾ ഇപ്പോൾ സെറ്റ് ചെയ്തിരിക്കുന്നതുപോലെ ആവശ്യമായോ ആഗ്രഹമായോ കണക്കാക്കുന്നു.';

  @override
  String chartMore(int count) {
    return 'ഇനി $count കൂടി';
  }

  @override
  String get yearReview => 'ഒരു വർഷത്തെ കണക്ക്';

  @override
  String get yearReviewHint =>
      'ഒരു വർഷം മുഴുവൻ ഒറ്റ പേജിൽ, PDF ആയി സേവ് ചെയ്യാം';

  @override
  String get yearPrevious => 'മുമ്പത്തെ വർഷം';

  @override
  String get yearNext => 'അടുത്ത വർഷം';

  @override
  String get yearCost => 'ബില്ലുകളും ചെലവും';

  @override
  String get yearCostSoFar => 'ഇതുവരെയുള്ള ബില്ലുകളും ചെലവും';

  @override
  String yearEmptyTitle(String year) {
    return '$year: കാണിക്കാൻ ഇതുവരെ ഒന്നുമില്ല';
  }

  @override
  String get yearEmptyBody =>
      'ഈ വർഷത്തിലെ ഏതെങ്കിലും മാസത്തിൽ ബില്ലുകളോ ചെലവോ വന്നാൽ അത് ഇവിടെ കൂട്ടിക്കാണിക്കും.';

  @override
  String get yearMoneyIn => 'വന്ന പണം';

  @override
  String get yearSetAside => 'മാറ്റിവെച്ചത്';

  @override
  String get yearTakenOut => 'ലക്ഷ്യങ്ങളിൽ നിന്ന് പുറത്തെടുത്തത്';

  @override
  String get yearLeft => 'ബാക്കിവന്നത്';

  @override
  String get yearLeftSoFar => 'ഇതുവരെ ബാക്കി';

  @override
  String get yearShort => 'വന്നതിലും കൂടുതൽ ചെലവായത്';

  @override
  String get yearCarry =>
      'ഒരു മാസത്തിൽ നിന്ന് അടുത്തതിലേക്ക് മാറ്റിയത് ഒരു തവണ മാത്രമേ കൂട്ടിയിട്ടുള്ളൂ.';

  @override
  String yearBroughtIn(String amount) {
    return 'വന്ന പണത്തിൽ $amount മുമ്പത്തെ ബാക്കിയാണ്.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'വന്ന പണം $amount കുറവാണ്, കാരണം അത്രയും മുമ്പ് കൂടുതൽ ചെലവായിരുന്നു.';
  }

  @override
  String yearUntracked(String amount) {
    return 'ചെലവിൽ $amount നിങ്ങൾ ചേർത്തിരുന്നില്ല. ബാലൻസ് പരിശോധനയിലാണ് അത് കണ്ടത്.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'കണക്കിൽ കൂട്ടാത്ത മാസങ്ങൾ: $months. കാരണം അവയിലെ ബില്ലുകൾ ചേർത്തിട്ടില്ല.',
      one:
          'കണക്കിൽ കൂട്ടാത്ത മാസം: $months. കാരണം അതിലെ ബില്ലുകൾ ചേർത്തിട്ടില്ല.',
      zero: 'എല്ലാ മാസവും കണക്കിലുണ്ട്: $months.',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'പൂർണ്ണമല്ലാത്ത മാസങ്ങൾ: $months. കാരണം എല്ലാ ചെലവുകളും ചേർത്തിട്ടില്ല.',
      one:
          'പൂർണ്ണമല്ലാത്ത മാസം: $months. കാരണം എല്ലാ ചെലവുകളും ചേർത്തിട്ടില്ല.',
      zero: 'എല്ലാ മാസവും പൂർണ്ണമാണ്: $months.',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'ഓരോ മാസവും';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'ഏറ്റവും ചെലവ് കൂടിയ മാസം: $month, $amount.';
  }

  @override
  String get yearCategories => 'പണം എവിടെ പോയി';

  @override
  String get yearExpenses => 'ഏറ്റവും വലിയ ചെലവുകൾ';

  @override
  String get yearExpensesHint => 'ബില്ലുകൾ ഈ ലിസ്റ്റിലില്ല.';

  @override
  String yearCompared(String year) {
    return '$year വർഷവുമായി താരതമ്യം';
  }

  @override
  String yearComparedMonths(String months) {
    return 'രണ്ട് വർഷത്തിലും പൂർണ്ണമായ മാസങ്ങൾ മാത്രം: $months.';
  }

  @override
  String get yearNotCompared =>
      'ശരിയായ താരതമ്യം ഇപ്പോൾ സാധ്യമല്ല. രണ്ട് വർഷത്തിലും പൂർണ്ണമായ മൂന്ന് മാസങ്ങൾ വേണം.';

  @override
  String yearWas(String now, String before) {
    return '$now, മുമ്പ് $before';
  }

  @override
  String get yearSame => 'മാറ്റമില്ല';

  @override
  String get yearDearer => 'തുക കൂടിയ ബില്ലുകൾ';

  @override
  String get yearDearerHint =>
      'സ്ഥിരം തുകയുള്ള ബില്ലുകൾ മാത്രം. ഓരോ തവണയും മാറുന്നവ ഇതിലില്ല.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month മുതൽ $now, മുമ്പ് $before';
  }

  @override
  String get yearGoals => 'മുഴുവൻ പണവും ആയ ലക്ഷ്യങ്ങൾ';

  @override
  String get yearTotal => 'ആകെ';

  @override
  String get yearPdf => 'PDF ആയി സേവ് ചെയ്യുക';

  @override
  String get yearPdfHint => 'പ്രിന്റ് ചെയ്യാനോ സൂക്ഷിക്കാനോ, ഇളം നിറങ്ങളിൽ';

  @override
  String yearPdfPage(int page, int count) {
    return 'പേജ് $page / $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'ഇതുവരെ അടയ്ക്കാത്ത ബില്ലുകൾ, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount ഇതുവരെ അടച്ചിട്ടില്ല';
  }

  @override
  String get chartNotLogged => 'ചേർക്കാത്തത്';

  @override
  String get chartEveryday => 'നിത്യച്ചെലവ്';

  @override
  String get chartNoBills => 'ബില്ലുകൾ ഇതിൽ കൂട്ടിയിട്ടില്ല';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ആദ്യ $count ദിവസം',
      one: 'ആദ്യ ദിവസം',
      zero: 'തുടക്കം',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'ആകെ $count ദിവസം: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month: $amount.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month: $count ദിവസത്തിൽ $amount.';
  }

  @override
  String chartPlanned(String amount) {
    return 'പ്ലാൻ ചെയ്തത് $amount';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'ഇനി പ്ലാൻ ചെയ്തത് $amount';
  }

  @override
  String get chartFree => 'ബാക്കി';

  @override
  String get remindersOnBlocked => 'ഓണാണ്, പക്ഷേ ഫോൺ തടഞ്ഞിരിക്കുന്നു';

  @override
  String get homeWidget => 'വിജറ്റുകൾ';

  @override
  String get homeWidgetAmountsOn => 'തുകകൾ കാണിക്കുന്നു';

  @override
  String get homeWidgetAmountsOff => 'തുകകൾ മറച്ചിരിക്കുന്നു';

  @override
  String get homeWidgetLater => 'Spendlight തുറക്കൂ';

  @override
  String get homeWidgetHidden => 'തുകകൾ മറച്ചിരിക്കുന്നു';

  @override
  String get homeWidgetAdd => 'ഹോം സ്ക്രീനിൽ ചേർക്കുക';

  @override
  String get homeWidgetIsThere =>
      'ഇത് നിങ്ങളുടെ ഹോം സ്ക്രീനിലുണ്ട്. വലുപ്പം മാറ്റാൻ അവിടെ അതിൽ അമർത്തിപ്പിടിക്കൂ.';

  @override
  String get homeWidgetByHand =>
      'ചേർക്കാൻ, ഹോം സ്ക്രീനിലെ ഒഴിഞ്ഞ സ്ഥലത്ത് അമർത്തിപ്പിടിച്ച് വിജറ്റുകൾ (Widgets) തിരഞ്ഞെടുക്കൂ, പിന്നെ Spendlight.';

  @override
  String get homeWidgetShow => 'തുകകൾ കാണിക്കുക';

  @override
  String get homeWidgetShowHint =>
      'തുകകളും പേരുകളും, Spendlight ലോക്കായിരിക്കുമ്പോഴും';

  @override
  String get homeWidgetHiddenNote =>
      'തുകകൾ ഇല്ലെങ്കിൽ വിജറ്റിൽ കുത്തുകൾ മാത്രമേ കാണൂ, പേരുകളില്ല.';

  @override
  String get homeWidgetWarning =>
      'തുകകൾ ഓണാക്കിയാൽ, നിങ്ങളുടെ ഹോം സ്ക്രീൻ കാണുന്ന ആർക്കും അവ കാണാം, Spendlight ലോക്ക് ആയിരിക്കുമ്പോഴും. അപ്പോൾ അവ നിങ്ങളുടെ എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റയ്ക്ക് പുറത്താണ് സൂക്ഷിക്കുക.';

  @override
  String get homeWidgetAppHides =>
      '“സെറ്റിംഗ്‌സ്” എന്നതിൽ “തുകകൾ മറയ്ക്കുക” ഓണാണ്, അതിനാൽ വിജറ്റും അവ മറയ്ക്കും.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'തീയതികൾ പങ്കിടുന്നു';

  @override
  String get eventCounterOff => 'ഒന്നും പങ്കിടുന്നില്ല';

  @override
  String get eventCounterDates => 'തീയതികൾ പങ്കിടുക';

  @override
  String get eventCounterDatesHint =>
      'ബില്ലുകൾ, ലോണുകൾ, ലക്ഷ്യങ്ങൾ, അതിലെ ഇവന്റുകളുടെ ബജറ്റുകൾ';

  @override
  String get eventCounterAmounts => 'തുകകൾ സഹിതം';

  @override
  String get eventCounterAmountsHint =>
      'എത്ര അടയ്ക്കണം, എത്ര കണക്കാക്കി, എത്ര ചെലവായി';

  @override
  String get eventCounterSees =>
      'അപ്പോൾ ഓരോ ബില്ലിന്റെയും ലോണിന്റെയും ലക്ഷ്യത്തിന്റെയും പേരും, അത് അടയ്ക്കേണ്ട, തീരുന്ന അല്ലെങ്കിൽ തയ്യാറാകേണ്ട ദിവസവും Event Counter കാണും. അതിലെ ഇവന്റുകൾക്കായി ഇവിടെ ഉണ്ടാക്കിയ ബജറ്റുകളുടെ പേരുകളും കാണും.';

  @override
  String get eventCounterWarning =>
      'ഇതെല്ലാം Spendlight-ന്റെ PIN ഇല്ലാതെ തന്നെ അതിന് കാണിക്കാനാകും. അപ്പോൾ ഇത് നിങ്ങളുടെ എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റയ്ക്ക് പുറത്ത് ഒരു ചെറിയ ഫയലിലാണ് സൂക്ഷിക്കുക.';

  @override
  String get eventCounterForms =>
      'പങ്കിടൽ ഓഫാണെങ്കിലും, പേരും ദിവസവും പൂരിപ്പിച്ച ഒരു ഫോം Event Counter-ന് ഇവിടെ തുറക്കാനാകും. നിങ്ങൾ “സേവ് ചെയ്യുക” അമർത്തുന്നതുവരെ ഒന്നും സേവ് ആകില്ല, നിങ്ങൾ എന്തു ചെയ്തു എന്ന് അതിനെ അറിയിക്കുകയുമില്ല.';

  @override
  String get eventCounterAppHides =>
      '“സെറ്റിംഗ്‌സ്” എന്നതിൽ “തുകകൾ മറയ്ക്കുക” ഓണാണ്, അതിനാൽ Event Counter തുകകളൊന്നും കാണില്ല.';

  @override
  String get quickAddMore => 'ചെലവ് ചേർക്കാൻ കൂടുതൽ വഴികൾ';

  @override
  String get quickAddIcon => 'ആപ്പിന്റെ ഐക്കണിൽ നിന്ന്';

  @override
  String get quickAddIconHint =>
      'Spendlight ഐക്കണിൽ അമർത്തിപ്പിടിച്ച് “ചെലവ് ചേർക്കുക” തിരഞ്ഞെടുക്കൂ.';

  @override
  String get quickAddTile => 'ക്വിക്ക് സെറ്റിംഗ്‌സിൽ നിന്ന്';

  @override
  String get quickAddTileHint =>
      'ഫോണിന്റെ ക്വിക്ക് സെറ്റിംഗ്‌സ് താഴേക്ക് വലിച്ച്, ടൈലുകൾ എഡിറ്റ് ചെയ്ത് “ചെലവ് ചേർക്കുക” ചേർക്കൂ.';

  @override
  String get quickAddLock => 'ആദ്യം PIN തന്നെ വേണം';

  @override
  String get quickAddLockHint =>
      'Spendlight ലോക്ക് ആണെങ്കിൽ അൺലോക്ക് ചെയ്യൂ, ചെലവ് ചേർക്കാനുള്ള പേജ് തുറക്കും.';

  @override
  String insightsNoSpending(String month) {
    return '$month മാസത്തിൽ ബില്ലുകളോ ചെലവോ ഇല്ല.';
  }

  @override
  String backToMonth(String month) {
    return '$month-ലേക്ക് മടങ്ങുക';
  }

  @override
  String get welcomeGoogle =>
      'നിങ്ങളുടെ പണത്തിന്റെ വിവരം എൻക്രിപ്റ്റ് ചെയ്ത് ബാക്കപ്പ് ചെയ്യും';

  @override
  String get haveBackupFile => 'എന്റെ കൈയിൽ ബാക്കപ്പ് ഫയൽ ഉണ്ട്';

  @override
  String get safeNone => 'ഇതുവരെ ബാക്കപ്പ് ഇല്ല';

  @override
  String get goalGiveMore => 'കൂടുതൽ നൽകുക';

  @override
  String get safeBody =>
      'ഈ ഫോൺ നഷ്ടപ്പെട്ടാൽ എല്ലാം പോകും. ബാക്കപ്പ് അത് തിരികെ തരും.';

  @override
  String get safeGoogle => 'Google-ൽ ബാക്കപ്പ് ചെയ്യുക';

  @override
  String get shortcutSplit => 'പങ്കിടുക';

  @override
  String get shortcutEvents => 'പരിപാടികൾ';

  @override
  String get tabBills => 'ബില്ലുകൾ';

  @override
  String get tabActivity => 'ഇടപാടുകൾ';

  @override
  String get activityEmptyTitle => 'ഇവിടെ ഇതുവരെ ഒന്നുമില്ല';

  @override
  String get activityEmptyBody =>
      'എല്ലാ മാസങ്ങളിലെയും ചെലവുകളും അടച്ച ബില്ലുകളും ലക്ഷ്യങ്ങൾക്കുള്ള പണവും കടം കൊടുത്തതും വാങ്ങിയതുമായ പണവും ഇവിടെ കാണാം.';

  @override
  String get billPaid => 'അടച്ച ബിൽ';

  @override
  String billFor(String month) {
    return '$month മാസത്തെ ബിൽ';
  }

  @override
  String moveItem(String name) {
    return 'നീക്കുക: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: ഇപ്പോൾ $count എണ്ണത്തിൽ $position-ആമത്';
  }

  @override
  String get tabs => 'ടാബുകൾ';

  @override
  String get tabsShown => 'താഴെ കാണുന്നവ';

  @override
  String get tabsRoom => 'ഹോം, കൂടാതെ മൂന്നെണ്ണം വരെ';

  @override
  String get tabsMonthHint => 'എപ്പോഴും ആദ്യം വരും';

  @override
  String get tabsBillsHint => 'വാടക, EMI തുടങ്ങി വീണ്ടും വരുന്ന ബില്ലുകൾ';

  @override
  String tabsRemove(String name) {
    return 'ഒഴിവാക്കുക: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'ചേർക്കുക: $name';
  }

  @override
  String get tabsOthers => 'താഴെ ഇല്ലാത്തവ';

  @override
  String get tabsOthersHint =>
      'ഇവ “സെറ്റിംഗ്‌സ്” എന്നതിൽ നിന്ന് എപ്പോഴും തുറക്കാം.';

  @override
  String get tabsFull =>
      'ഹോമിനൊപ്പം മൂന്നെണ്ണം കൊള്ളും. മറ്റൊന്ന് ചേർക്കാൻ ഒന്ന് മാറ്റുക. ഇവ “സെറ്റിംഗ്‌സ്” എന്നതിൽ നിന്ന് എപ്പോഴും തുറക്കാം.';

  @override
  String get layoutUsual => 'സാധാരണ ലേഔട്ടിലേക്ക് മടങ്ങുക';

  @override
  String get layoutReset => 'സാധാരണ ലേഔട്ടിലേക്ക് മടങ്ങി';

  @override
  String get layoutIsUsual => 'സാധാരണ ലേഔട്ട്';

  @override
  String get layoutIsOwn => 'നിങ്ങളുടെ സ്വന്തം ലേഔട്ട്';

  @override
  String get monthLayout => 'ഹോം പേജ്';

  @override
  String get arrangePage => 'ഈ പേജ് ക്രമീകരിക്കുക';

  @override
  String get sectionTop => 'ചെലവാക്കാൻ ബാക്കിയുള്ളതും തീരുമാനിക്കാനുള്ളതും';

  @override
  String get sectionTopHint => 'എപ്പോഴും മുകളിൽ';

  @override
  String get sectionGoals => 'ലക്ഷ്യങ്ങൾക്കുള്ള പണം';

  @override
  String get sectionGoalsHint =>
      'ഈ മാസത്തെ പങ്ക് മാറ്റിവെക്കുന്നതുവരെ കാണിക്കും';

  @override
  String get sectionBillsHint => 'അടുത്തതായി അടയ്ക്കേണ്ട ബില്ലുകൾ';

  @override
  String get sectionLimits => 'ലിമിറ്റുകൾ';

  @override
  String get sectionLimitsHint => 'ഓരോ ലിമിറ്റിലും എത്ര ചെലവായി';

  @override
  String get sectionSpendingHint => 'ഈ മാസം നിങ്ങൾ ചേർത്തവ';

  @override
  String get limitsNone => 'ഇതുവരെ ലിമിറ്റുകളില്ല.';

  @override
  String showAll(int count) {
    return '$count എണ്ണവും കാണിക്കുക';
  }

  @override
  String get seeAllActivity => 'എല്ലാ ഇടപാടുകളും കാണുക';

  @override
  String get quickEntry => 'ചെലവ് ചേർക്കൽ';

  @override
  String get quickEntrySaving => 'ചെലവ് സേവ് ചെയ്യാൻ';

  @override
  String get quickEntryTap => 'കാറ്റഗറി ടാപ്പ് ചെയ്യുക';

  @override
  String get quickEntryButton => 'സേവ് ബട്ടൺ ഉപയോഗിക്കുക';

  @override
  String get quickEntryColumns => 'ഒരു വരിയിൽ എത്രയെണ്ണം';

  @override
  String get quickEntryTwoFit =>
      'നിങ്ങളുടെ അക്ഷരവലുപ്പത്തിൽ ഒരു വരിയിൽ രണ്ട് കാറ്റഗറികൾക്കേ സ്ഥലമുള്ളൂ.';

  @override
  String get quickEntryOrder => 'അവയുടെ ക്രമം മാറ്റുക';

  @override
  String get quickEntryFields => 'ഫീൽഡുകൾ';

  @override
  String get quickEntryFieldsHint =>
      'മറച്ച ഫീൽഡ് മൂന്ന് കുത്തുകളിൽ ടാപ്പ് ചെയ്താൽ കാണാം, ആവശ്യമുള്ളപ്പോൾ തനിയെ കാണിക്കും.';

  @override
  String get date => 'തീയതി';

  @override
  String get payFromGoal => 'ലക്ഷ്യത്തിൽ നിന്ന് എടുക്കുക';

  @override
  String get quickEntryHand => 'ഒറ്റക്കൈ ഉപയോഗം';

  @override
  String get leftHanded => 'ഇടതുകൈയ്ക്ക്';

  @override
  String get leftHandedHint =>
      '+ ബട്ടണും മായ്ക്കാനുള്ള ബട്ടണും ഇടതുവശത്ത് വെക്കും';

  @override
  String get more => 'കൂടുതൽ';

  @override
  String get pickCategory => 'കാറ്റഗറി തിരഞ്ഞെടുക്കുക';

  @override
  String amountLeft(String amount) {
    return '$amount ബാക്കി';
  }

  @override
  String leftBefore(String amount) {
    return 'ഇതിന് മുമ്പ് $amount ബാക്കി';
  }

  @override
  String get typeAmount => 'തുക ടൈപ്പ് ചെയ്ത്, ഒരു കാറ്റഗറി ടാപ്പ് ചെയ്യൂ';

  @override
  String get newCategory => 'പുതിയത്';

  @override
  String paidFrom(String goal) {
    return 'പണം എടുത്തത്: $goal';
  }

  @override
  String get goalPaysAll => 'മുഴുവനും ലക്ഷ്യത്തിൽ നിന്ന്.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, ഈ മാസത്തിൽ നിന്ന് $rest';
  }

  @override
  String cardAdds(String amount) {
    return '$amount ചേർക്കും';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഒരു വരിയിൽ $count',
      one: 'ഒരു വരിയിൽ 1',
      zero: 'ഒരു വരിയിൽ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'നിങ്ങളുടെ മാസങ്ങൾ';

  @override
  String get settingsLook => 'രൂപവും ലേഔട്ടും';

  @override
  String get settingsPrivacy => 'സ്വകാര്യതയും ഡാറ്റയും';

  @override
  String get look => 'തീമും നിറങ്ങളും';

  @override
  String get themeBlackHint =>
      'ഡാർക്ക് തീമിൽ പേജ് പൂർണ്ണമായും കറുപ്പാകും. ചില സ്ക്രീനുകളിൽ ഇത് ബാറ്ററി ലാഭിക്കും.';

  @override
  String get strongText => 'കടുപ്പമുള്ള അക്ഷരങ്ങൾ';

  @override
  String get strongTextHint =>
      'ചാരനിറത്തിലുള്ള ചെറിയ അക്ഷരങ്ങൾ വായിക്കാൻ എളുപ്പമാക്കും';

  @override
  String get accent => 'ബട്ടണുകളും തിരഞ്ഞെടുത്തവയും';

  @override
  String get backgrounds => 'പശ്ചാത്തലം';

  @override
  String get backgroundsBlack =>
      'പൂർണ്ണ കറുപ്പ് തിരഞ്ഞെടുത്താൽ, ഡാർക്ക് തീമിൽ പേജ് കറുപ്പായിത്തന്നെ ഇരിക്കും. ഇത് ഷീറ്റുകൾക്കും വരകൾക്കുമാണ് നിറം നൽകുക.';

  @override
  String get colourOwn => 'നിങ്ങളുടെ സ്വന്തം';

  @override
  String get coloursOriginal => 'ആദ്യത്തെ നിറങ്ങളിലേക്ക് മടങ്ങുക';

  @override
  String get coloursChanged => 'നിറങ്ങൾ മാറ്റി';

  @override
  String get colourInk => 'നീല';

  @override
  String get colourTeal => 'ടീൽ';

  @override
  String get colourViolet => 'വയലറ്റ്';

  @override
  String get colourPlum => 'പ്ലം';

  @override
  String get colourLeaf => 'ഇല';

  @override
  String get colourSlate => 'സ്ലേറ്റ്';

  @override
  String get colourLamplight => 'ഇളം നീല';

  @override
  String get colourGrey => 'ചാരനിറം';

  @override
  String get colourSea => 'കടൽ';

  @override
  String get colourSage => 'ഇളം പച്ച';

  @override
  String get colourLilac => 'ലൈലാക്ക്';

  @override
  String get colourRose => 'റോസ്';

  @override
  String get hueBrown => 'തവിട്ട്';

  @override
  String get hueOlive => 'ഒലിവ്';

  @override
  String get huePink => 'പിങ്ക്';

  @override
  String get hueRed => 'ചുവപ്പ്';

  @override
  String get hueOrange => 'ഓറഞ്ച്';

  @override
  String get hueYellow => 'മഞ്ഞ';

  @override
  String get hueLime => 'ലൈം';

  @override
  String get hueGreen => 'പച്ച';

  @override
  String get hueTeal => 'ടീൽ';

  @override
  String get hueSky => 'ആകാശനീല';

  @override
  String get hueBlue => 'നീല';

  @override
  String get hueViolet => 'വയലറ്റ്';

  @override
  String get huePurple => 'പർപ്പിൾ';

  @override
  String hueGreyish(String name) {
    return 'ചാരനിറം കലർന്ന $name';
  }

  @override
  String colourHue(String name) {
    return 'നിറം: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'കടുപ്പം: $percent%';
  }

  @override
  String get colourCode => 'കളർ കോഡ്';

  @override
  String get colourCodeHint => 'ഉണ്ടെങ്കിൽ, ഉദാഹരണത്തിന് 2F6B5E';

  @override
  String get colourCodeWrong =>
      '6 അക്ഷരങ്ങളും അക്കങ്ങളും ഉപയോഗിക്കൂ, ഉദാഹരണത്തിന് 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'എല്ലാം വായിക്കാനാവുന്ന വിധം ലൈറ്റിൽ $light, ഡാർക്കിൽ $dark എന്നിങ്ങനെ കാണിക്കും.';
  }

  @override
  String get colourLikeAvailable =>
      'ഇതിന് ബാക്കിയുള്ള പണത്തിന്റെ നിറത്തോട് വളരെ സാമ്യമുണ്ട്. പറ്റുന്ന ഏറ്റവും അടുത്ത നിറം ഉപയോഗിക്കുന്നു.';

  @override
  String get colourLikeOver =>
      'ഇതിന് കൂടുതൽ ചെലവായാൽ കാണിക്കുന്ന നിറത്തോട് വളരെ സാമ്യമുണ്ട്. പറ്റുന്ന ഏറ്റവും അടുത്ത നിറം ഉപയോഗിക്കുന്നു.';

  @override
  String get colourPreview => 'ആപ്പ് എങ്ങനെയിരിക്കും എന്നതിന്റെ ഉദാഹരണം';

  @override
  String get colourExample => 'അക്ഷരങ്ങളും ബട്ടണുകളും ഇങ്ങനെയിരിക്കും.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'ലൈറ്റിൽ $light, ഡാർക്കിൽ $dark എന്നിങ്ങനെ കാണിക്കും. പേജ് എപ്പോഴും തീരെ ഇളം നിറത്തിലോ തീരെ ഇരുണ്ട നിറത്തിലോ ആയിരിക്കും.';
  }

  @override
  String get cloud => 'Google ബാക്കപ്പ്';

  @override
  String get cloudBody =>
      'പുതിയ ഫോണിൽ എല്ലാം തിരികെ കിട്ടാൻ ക്ലൗഡിൽ ഒരു പകർപ്പ്.';

  @override
  String get cloudOff => 'ഓഫ്';

  @override
  String get cloudNotHere => 'ആപ്പിന്റെ ഈ പതിപ്പിൽ ഇത് സെറ്റ് ചെയ്തിട്ടില്ല';

  @override
  String get cloudIntro =>
      'എല്ലാറ്റിന്റെയും എൻക്രിപ്റ്റ് ചെയ്ത ഒരു പകർപ്പ് Google-ന്റെ ക്ലൗഡിൽ സൂക്ഷിക്കും. നിങ്ങളുടെ Google അക്കൗണ്ടും ബാക്കപ്പ് PIN അല്ലെങ്കിൽ പാസ്‌വേഡും ഉപയോഗിച്ച് പുതിയ ഫോണിൽ അത് തിരികെ കിട്ടും.';

  @override
  String get cloudIntroLockTitle => 'ഈ ഫോണിൽത്തന്നെ എൻക്രിപ്റ്റ് ചെയ്യുന്നു';

  @override
  String get cloudIntroLock =>
      'നിങ്ങളുടെ പേരുകളും തുകകളും കുറിപ്പുകളും എൻക്രിപ്റ്റ് ചെയ്തശേഷം മാത്രമേ ഈ ഫോണിൽ നിന്ന് പുറത്തുപോകൂ. പാസ്‌വേഡ് തിരഞ്ഞെടുത്താൽ ഈ ബാക്കപ്പ് നടത്തുന്നവർക്കുപോലും അവ തുറക്കാനാവില്ല. PIN തിരഞ്ഞെടുത്താൽ അവർക്ക് തുറക്കാനാകും.';

  @override
  String get cloudIntroSeenTitle => 'എന്തെല്ലാം കാണാനാകും';

  @override
  String get cloudIntroSeen =>
      'നിങ്ങളുടെ Google പേരും ചിത്രവും ഇമെയിൽ വിലാസവും, സൈൻ ഇൻ ചെയ്യുന്നതും ബാക്കപ്പ് എടുക്കുന്നതും എപ്പോഴെന്നും, ബാക്കപ്പിന്റെ വലുപ്പവും അവർക്ക് കാണാം.';

  @override
  String get cloudIntroLostTitle => 'തിരഞ്ഞെടുക്കുന്നത് ഓർത്തുവെക്കൂ';

  @override
  String get cloudIntroLost =>
      'പുതിയ ഫോണിൽ ബാക്കപ്പ് തുറക്കാൻ ഇത് വേണം. മറന്നുപോയ പാസ്‌വേഡ് വീണ്ടെടുക്കാൻ ആർക്കും കഴിയില്ല. PIN മറന്നാൽ 3 ദിവസം കഴിഞ്ഞ് പുതിയത് തിരഞ്ഞെടുക്കാം.';

  @override
  String get cloudIntroRestore =>
      'ബാക്കപ്പിന് ഉപയോഗിച്ച Google അക്കൗണ്ടിൽ സൈൻ ഇൻ ചെയ്യൂ. എന്തെങ്കിലും മാറുന്നതിന് മുമ്പ് അതിൽ എന്താണുള്ളതെന്ന് കാണാം.';

  @override
  String get cloudSignIn => 'Google ഉപയോഗിച്ച് തുടരുക';

  @override
  String get cloudSignInAgain => 'വീണ്ടും സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get cloudNobody => 'സൈൻ ഇൻ പൂർത്തിയായില്ല. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudOtherAccount => 'മറ്റൊരു അക്കൗണ്ട് ഉപയോഗിക്കുക';

  @override
  String get cloudNone => 'ഈ Google അക്കൗണ്ടിൽ ബാക്കപ്പ് ഇല്ല.';

  @override
  String get cloudChoose => 'ബാക്കപ്പ് പാസ്‌വേഡ് തിരഞ്ഞെടുക്കുക';

  @override
  String get cloudChooseBody =>
      'പുതിയ ഫോണിൽ ഇത് വേണ്ടിവരും. എഴുതി സുരക്ഷിതമായ ഒരിടത്ത് സൂക്ഷിക്കൂ. ഇത് വീണ്ടെടുക്കാൻ ആർക്കും കഴിയില്ല.';

  @override
  String get cloudPassword => 'ബാക്കപ്പ് പാസ്‌വേഡ്';

  @override
  String get cloudPasswordWeak =>
      'കുറഞ്ഞത് 10 ക്യാരക്ടറുകൾ വേണം, അതിൽ 5 എണ്ണം വ്യത്യസ്തമാകണം, അക്കങ്ങൾ മാത്രം പോരാ';

  @override
  String get cloudStart => 'ബാക്കപ്പ് ഓണാക്കുക';

  @override
  String get cloudEnter => 'നിങ്ങളുടെ ബാക്കപ്പ് പാസ്‌വേഡ് നൽകുക';

  @override
  String get cloudEnterBody =>
      'ബാക്കപ്പ് ഓണാക്കിയപ്പോൾ തിരഞ്ഞെടുത്തത്, അതിനുശേഷം മാറ്റിയെങ്കിൽ ഏറ്റവും പുതിയത്.';

  @override
  String get cloudUnlock => 'തുടരുക';

  @override
  String get cloudWrong => 'ഇത് ശരിയായ ബാക്കപ്പ് പാസ്‌വേഡ് അല്ല.';

  @override
  String get cloudForgot => 'ഞാൻ പാസ്‌വേഡ് മറന്നു';

  @override
  String get cloudForgotBody =>
      'ക്ലൗഡിലെ ബാക്കപ്പ് അതിന്റെ പാസ്‌വേഡ് ഇല്ലാതെ തുറക്കാനാവില്ല. അത് ഡിലീറ്റ് ചെയ്ത് പുതിയതൊന്ന് തുടങ്ങാം. മറ്റൊരു ഫോണിൽ ഇപ്പോഴും ബാക്കപ്പ് ഓണാണെങ്കിൽ, പകരം അവിടെ പുതിയ പാസ്‌വേഡ് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get cloudNow => 'ഇപ്പോൾ ബാക്കപ്പ് എടുക്കുക';

  @override
  String get cloudSaving => 'ബാക്കപ്പ് എടുക്കുന്നു';

  @override
  String get cloudNever => 'ഇതുവരെ ബാക്കപ്പ് ഇല്ല';

  @override
  String get cloudLastTitle => 'അവസാന ബാക്കപ്പ്';

  @override
  String get cloudUnchanged => 'അതിനുശേഷം ഒന്നും മാറിയിട്ടില്ല.';

  @override
  String get cloudEvery => 'തനിയെ ബാക്കപ്പ് എടുക്കുക';

  @override
  String get cloudEveryBody =>
      'ആപ്പ് ഉപയോഗിക്കുമ്പോൾ, എന്തെങ്കിലും മാറിയിട്ടുണ്ടെങ്കിൽ മാത്രം.';

  @override
  String get cloudEveryDay => 'എല്ലാ ദിവസവും';

  @override
  String get cloudEveryWeek => 'എല്ലാ ആഴ്ചയും';

  @override
  String get cloudEveryNever => 'ഒരിക്കലും വേണ്ട';

  @override
  String get cloudCopies => 'ബാക്കപ്പുകൾ';

  @override
  String get cloudCopiesBody =>
      'ഒരെണ്ണം ടാപ്പ് ചെയ്ത് തുറന്നാൽ അതിൽ എന്താണുള്ളതെന്ന് കാണാം. “റീസ്റ്റോർ ചെയ്യുക” തിരഞ്ഞെടുക്കുന്നതുവരെ ഒന്നും മാറില്ല.';

  @override
  String get cloudCopiesNone => 'ഇതുവരെ ബാക്കപ്പുകളില്ല.';

  @override
  String get cloudCopyGone =>
      'ഇതിന് പകരം പുതിയൊരു ബാക്കപ്പ് വന്നു. വീണ്ടും തിരഞ്ഞെടുക്കൂ.';

  @override
  String get cloudCopyDamaged =>
      'ഈ ബാക്കപ്പ് തുറക്കാനായില്ല. മറ്റൊന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get cloudChange => 'ബാക്കപ്പ് പാസ്‌വേഡ് മാറ്റുക';

  @override
  String get cloudNewPassword => 'പുതിയ പാസ്‌വേഡ്';

  @override
  String get cloudChanged => 'ബാക്കപ്പ് പാസ്‌വേഡ് മാറ്റി';

  @override
  String get cloudChangeOpens =>
      'അതിനുശേഷം നിങ്ങളുടെ എല്ലാ ബാക്കപ്പുകളും പുതിയ പാസ്‌വേഡ് കൊണ്ടാണ് തുറക്കുക, പഴയതുകൊണ്ട് തുറക്കില്ല.';

  @override
  String get cloudChangeKnown =>
      'പഴയ പാസ്‌വേഡ് മറ്റാർക്കെങ്കിലും അറിയാമെങ്കിൽ, പകരം ക്ലൗഡ് ബാക്കപ്പ് ഡിലീറ്റ് ചെയ്ത് പുതിയതൊന്ന് തുടങ്ങൂ.';

  @override
  String get cloudTurnOff => 'ഈ ഫോണിൽ ഓഫാക്കുക';

  @override
  String get cloudTurnOffBody =>
      'ഈ ഫോൺ ഇനി ബാക്കപ്പ് എടുക്കില്ല. ക്ലൗഡിലുള്ളത് അവിടെത്തന്നെ ഉണ്ടാകും, ബാക്കപ്പ് PIN അല്ലെങ്കിൽ പാസ്‌വേഡ് ഉപയോഗിച്ച് ഇത് വീണ്ടും ഓണാക്കാം.';

  @override
  String get cloudDelete => 'ക്ലൗഡ് ബാക്കപ്പ് ഡിലീറ്റ് ചെയ്യുക';

  @override
  String get cloudDeleteBody =>
      'ഇത് ഈ Google അക്കൗണ്ടിലെ എല്ലാ ബാക്കപ്പുകളും ക്ലൗഡിൽ നിന്ന് ഡിലീറ്റ് ചെയ്യും, നിങ്ങളുടെ എല്ലാ ഫോണുകളുടേതും. ഈ ഫോണിലുള്ളത് നിലനിൽക്കും. ഡിലീറ്റ് ചെയ്യുന്നതിന് മുമ്പ് ഒരിക്കൽക്കൂടി സൈൻ ഇൻ ചെയ്യാൻ Google ആവശ്യപ്പെടും.';

  @override
  String get cloudDeleted => 'ക്ലൗഡ് ബാക്കപ്പ് ഡിലീറ്റ് ചെയ്തു';

  @override
  String get cloudNeedsYou => 'നിങ്ങളുടെ ബാക്കപ്പ് ഒന്ന് ശ്രദ്ധിക്കണം';

  @override
  String get cloudLastToday => 'അവസാന ബാക്കപ്പ് ഇന്ന്';

  @override
  String get cloudShrunk =>
      'നിങ്ങളുടെ അവസാന ബാക്കപ്പിലുള്ളതിനേക്കാൾ വളരെ കുറച്ച് വിവരങ്ങളേ ഈ ഫോണിലുള്ളൂ, അതിനാൽ ബാക്കപ്പ് എടുത്തില്ല. എന്തെങ്കിലും കാണാനില്ലെങ്കിൽ, മുമ്പത്തെ ഒരു ബാക്കപ്പ് തുറക്കൂ. ഇത് ശരിയാണെങ്കിൽ, ഇങ്ങനെതന്നെ ബാക്കപ്പ് എടുക്കൂ.';

  @override
  String get cloudShrunkGo => 'ഇങ്ങനെതന്നെ ബാക്കപ്പ് എടുക്കുക';

  @override
  String get cloudOtherPhone =>
      'ഏറ്റവും പുതിയ ബാക്കപ്പ് ഈ ഫോണിൽ നിന്നുള്ളതല്ല. അത് തുറന്ന് ഇവിടെ റീസ്റ്റോർ ചെയ്യാം, അല്ലെങ്കിൽ ഈ ഫോണിലുള്ളത് നിലനിർത്തി അതിന്റെ ബാക്കപ്പ് എടുക്കാം. രണ്ടും ഒന്നിച്ച് ചേർക്കാനാവില്ല.';

  @override
  String get cloudOtherPhoneGo => 'ഈ ഫോണിലുള്ളത് നിലനിർത്തുക';

  @override
  String get cloudGone =>
      'ബാക്കപ്പ് ഡിലീറ്റ് ചെയ്തിരിക്കുന്നു, അല്ലെങ്കിൽ മറ്റൊരു ഫോണിൽ വീണ്ടും തുടങ്ങിയിരിക്കുന്നു. ഈ ഫോണിൽ നിന്ന് ഇപ്പോൾ ഒന്നും ബാക്കപ്പ് ചെയ്യുന്നില്ല.';

  @override
  String get cloudGoneGo => 'വീണ്ടും സെറ്റ് ചെയ്യുക';

  @override
  String get cloudOffline =>
      'കണക്ഷൻ ഇല്ല. ഇന്റർനെറ്റ് ഉണ്ടോ എന്ന് നോക്കി വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudAsksAgain =>
      'അടുത്ത ബാക്കപ്പിന് മുമ്പ് വീണ്ടും സൈൻ ഇൻ ചെയ്യാൻ Google ആവശ്യപ്പെടുന്നു.';

  @override
  String get cloudBusy =>
      'ബാക്കപ്പ് സേവനം തൽക്കാലം അതിന്റെ പരിധിയിലെത്തി. ഈ ഫോണിലുള്ളതെല്ലാം സുരക്ഷിതമാണ്. നാളെ വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudChangedElsewhere =>
      'അതേ സമയം മറ്റൊരു ഫോൺ ബാക്കപ്പ് ഉപയോഗിച്ചു. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudRefused =>
      'ആപ്പിന്റെ ഈ വേർഷനിൽ നിന്നുള്ള ബാക്കപ്പുകൾ Google സ്വീകരിക്കുന്നില്ല. ഈ ഫോണിലുള്ളതെല്ലാം സുരക്ഷിതമാണ്.';

  @override
  String get cloudTemporary =>
      'Google-ന് ഇപ്പോൾ എന്തോ പ്രശ്നമുണ്ട്. പിന്നീട് വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudTooLarge =>
      'ഇത് ക്ലൗഡ് ബാക്കപ്പിന് പറ്റാത്തത്ര വലുതാണ്. പകരം ഒരു ബാക്കപ്പ് ഫയൽ സേവ് ചെയ്യൂ.';

  @override
  String get cloudHasOlder =>
      'ഈ Google അക്കൗണ്ടിൽ നേരത്തേതന്നെ ബാക്കപ്പുകളുണ്ട്. ഒരെണ്ണം തുറന്ന് ഇവിടെ റീസ്റ്റോർ ചെയ്യാം, അല്ലെങ്കിൽ ഈ ഫോണിലുള്ളത് നിലനിർത്തി അതിന്റെ ബാക്കപ്പ് എടുക്കാം. രണ്ടും ഒന്നിച്ച് ചേർക്കാനാവില്ല.';

  @override
  String get cloudNoSignIn =>
      'Google-ൽ സൈൻ ഇൻ ചെയ്യാനായില്ല. ഇന്റർനെറ്റ് ഉണ്ടോ, ഈ ഫോണിൽ Google അക്കൗണ്ട് ഉണ്ടോ എന്നിവ നോക്കി വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudUnsurePassword =>
      'മോശം സമയത്താണ് കണക്ഷൻ പോയത്. ഇപ്പോൾ പഴയ പാസ്‌വേഡോ പുതിയതോ ആകാം ശരിയായത്. ഒരിക്കൽക്കൂടി മാറ്റൂ, അതിനുശേഷം മാത്രം എഴുതിവെക്കൂ.';

  @override
  String get cloudWrongAccount =>
      'അത് മറ്റൊരു Google അക്കൗണ്ടാണ്. അക്കൗണ്ട് മാറ്റാൻ, ആദ്യം ഈ ഫോണിലെ ബാക്കപ്പ് ഓഫാക്കൂ.';

  @override
  String get cloudFailed => 'അത് നടന്നില്ല. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudSeeWhat => 'എന്ത് ചെയ്യണമെന്ന് കാണുക';

  @override
  String cloudLastWhen(String moment) {
    return 'അവസാന ബാക്കപ്പ്: $moment';
  }

  @override
  String momentToday(String time) {
    return 'ഇന്ന്, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'ഇന്നലെ, $time';
  }

  @override
  String get fromGoogle => 'Google-ൽ നിന്ന് എടുക്കുക';

  @override
  String get eraseFilesStay =>
      'നിങ്ങൾ സേവ് ചെയ്ത ബാക്കപ്പ് ഫയലുകൾ എവിടെയാണോ അവിടെത്തന്നെ ഉണ്ടാകും.';

  @override
  String get eraseCloudStays =>
      'ക്ലൗഡിലെ നിങ്ങളുടെ ബാക്കപ്പുകളും ബാക്കപ്പ് ഫയലുകളും നിലനിൽക്കും. ക്ലൗഡ് ബാക്കപ്പും ഡിലീറ്റ് ചെയ്യണമെങ്കിൽ, ആദ്യം “ബാക്കപ്പും ഫയലുകളും” എന്നതിൽ അത് ചെയ്യൂ.';

  @override
  String cloudLast(String date) {
    return 'അവസാന ബാക്കപ്പ് $date';
  }

  @override
  String get about => 'Spendlight-നെക്കുറിച്ച്';

  @override
  String get aboutBody =>
      'ഓരോ മാസത്തെയും പണം പ്ലാൻ ചെയ്യാനുള്ള സ്വകാര്യ ആപ്പ്. സൗജന്യം, ഓപ്പൺ സോഴ്സ്. പരസ്യമില്ല, ട്രാക്കിംഗില്ല, അക്കൗണ്ടും വേണ്ട.';

  @override
  String get aboutAdvice =>
      'കണക്ക് സൂക്ഷിക്കാൻ Spendlight സഹായിക്കും. ഇത് സാമ്പത്തിക ഉപദേശം നൽകുന്നില്ല.';

  @override
  String get aboutPrivacy => 'സ്വകാര്യതാ നയം';

  @override
  String get aboutPrivacyHint =>
      'എന്തെല്ലാം എവിടെ സൂക്ഷിക്കുന്നു, ആർക്കെല്ലാം കാണാം';

  @override
  String get aboutSource => 'സോഴ്സ് കോഡ്';

  @override
  String get aboutSourceHint =>
      'ആർക്കും വായിക്കാം, ഉപയോഗിക്കാം, മെച്ചപ്പെടുത്താം (MIT ലൈസൻസ്)';

  @override
  String get aboutProblem => 'പ്രശ്നമോ ആശയമോ അറിയിക്കുക';

  @override
  String get aboutProblemHint =>
      'അവിടെ എഴുതുന്നത് എല്ലാവർക്കും വായിക്കാം. നിങ്ങളുടെ തുകകൾ എഴുതരുത്.';

  @override
  String get aboutSecurity => 'സുരക്ഷാ പ്രശ്നം അറിയിക്കുക';

  @override
  String get aboutLicences => 'ആപ്പിൽ ഉപയോഗിച്ചവയുടെ ലൈസൻസുകൾ';

  @override
  String get aboutDeveloper => 'ഡെവലപ്പർ';

  @override
  String get opensBrowser => 'ബ്രൗസർ തുറക്കും';

  @override
  String get language => 'ഭാഷ';

  @override
  String get languageIntro =>
      'ലോക്ക് സ്ക്രീനിലും റിമൈൻഡറുകളിലും ഹോം സ്ക്രീനിലും ഉൾപ്പെടെ, നിങ്ങൾ തിരഞ്ഞെടുക്കുന്ന ഭാഷയിലാകും ആപ്പ്. നിങ്ങൾ ടൈപ്പ് ചെയ്തത് അതുപോലെതന്നെ ഉണ്ടാകും.';

  @override
  String get languageIsNew =>
      'വിവർത്തനങ്ങൾ പുതിയതാണ്, ആ ഭാഷ മാതൃഭാഷയായ ആരും ഇതുവരെ പരിശോധിച്ചിട്ടില്ല. ചില വാക്കുകൾ അസ്വാഭാവികമായി തോന്നാം, തെറ്റുമാകാം. തീയതികളും തുകകളും ഫോണിന്റെ റീജിയൻ അനുസരിച്ചാണ്.';

  @override
  String get languageReport => 'തെറ്റായ വാക്ക് അറിയിക്കുക';

  @override
  String get setAsideNow => 'മാറ്റിവെക്കുക';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'ഇത് നിങ്ങളാണെന്ന് കാണിക്കൂ';

  @override
  String get deviceAuthHint =>
      'വിരലടയാളം, മുഖം അല്ലെങ്കിൽ സ്ക്രീൻ ലോക്ക് ഉപയോഗിച്ച്';

  @override
  String aboutVersion(String version) {
    return 'വേർഷൻ $version';
  }

  @override
  String get amountHidden => 'തുക മറച്ചിരിക്കുന്നു';

  @override
  String get suggestionNo => 'വേണ്ട';

  @override
  String get suggestionStop => 'ഇവ നിർത്തുക';

  @override
  String get suggestionStopLabel => 'ഇതുപോലുള്ള നിർദ്ദേശങ്ങൾ നിർത്തുക';

  @override
  String get pinAgain => 'ഇപ്പോൾ വീണ്ടും PIN നൽകാം';

  @override
  String get iconCoffee => 'കോഫി';

  @override
  String get iconCar => 'കാർ';

  @override
  String get iconFuel => 'ഇന്ധനം';

  @override
  String get iconTravel => 'യാത്ര';

  @override
  String get iconClothes => 'വസ്ത്രങ്ങൾ';

  @override
  String get iconPhone => 'ഫോൺ';

  @override
  String get iconFitness => 'ഫിറ്റ്നസ്';

  @override
  String get iconEducation => 'വിദ്യാഭ്യാസം';

  @override
  String get iconChildren => 'കുട്ടികൾ';

  @override
  String get iconPets => 'വളർത്തുമൃഗങ്ങൾ';

  @override
  String get iconGiving => 'ദാനം';

  @override
  String get iconGames => 'ഗെയിമുകൾ';

  @override
  String get iconSubscriptions => 'സബ്സ്ക്രിപ്ഷനുകൾ';

  @override
  String get iconWork => 'ജോലി';

  @override
  String get suggestions => 'നിർദ്ദേശങ്ങൾ';

  @override
  String get suggestionsIntro =>
      'നിങ്ങൾ ചേർത്തവയിൽ നിന്ന് ഈ ഫോണിൽത്തന്നെ കണ്ടെത്തുന്നവ. നിങ്ങൾ ടാപ്പ് ചെയ്യാതെ ഒരു തുകയും സേവ് ചെയ്യുകയോ മാറ്റുകയോ ഇല്ല.';

  @override
  String get suggestionsOnPhone => 'ഈ ഫോണിൽത്തന്നെ കണ്ടെത്തിയത്';

  @override
  String get suggestionsAllOn => 'എല്ലാം ഓൺ';

  @override
  String get suggestionsAllOff => 'എല്ലാം ഓഫ്';

  @override
  String suggestionsSomeOn(int count) {
    return '$count എണ്ണം ഓൺ';
  }

  @override
  String get suggestionsAdding => 'ചെലവ് ചേർക്കുമ്പോൾ';

  @override
  String get suggestionsAhead => 'ഇനി വരാനുള്ളത്';

  @override
  String get suggestUsualHint => 'ഒറ്റ ടാപ്പിൽ ചേർക്കാം';

  @override
  String get suggestNotesHint =>
      'കുറിപ്പുകൾ പൂരിപ്പിച്ച് അവയുടെ കാറ്റഗറി തിരഞ്ഞെടുക്കും';

  @override
  String get suggestBillsHint => 'ഒരു ചെലവ് ബില്ലാണെന്ന് തോന്നിയാൽ ചോദിക്കും';

  @override
  String get suggestTwiceHint => 'അതേ ചെലവ് നേരത്തേ ചേർത്തിട്ടുണ്ടെങ്കിൽ പറയും';

  @override
  String get suggestLeavesHint => 'സേവ് ചെയ്യുന്നതിന് മുമ്പ് കാണിക്കും';

  @override
  String get suggestRangeHint => 'കഴിഞ്ഞ മാസങ്ങൾ വെച്ച് ഏകദേശം എത്രയെന്ന്';

  @override
  String get suggestMonthlyHint => 'അവ ബില്ലാക്കണോ എന്ന് ചോദിക്കും';

  @override
  String get suggestAmountsHint =>
      'ബില്ലുകൾ പകർത്തുമ്പോൾ നിങ്ങൾ ശരിക്കും അടച്ച തുക നിർദ്ദേശിക്കും';

  @override
  String get suggestYearlyHint => 'അവയ്ക്കായി പണം സ്വരൂപിക്കാൻ ഓർമ്മിപ്പിക്കും';

  @override
  String get suggestUsual => 'നിങ്ങളുടെ പതിവ് ചെലവുകൾ';

  @override
  String get suggestNotes => 'കാറ്റഗറികളും കുറിപ്പുകളും';

  @override
  String get suggestBills => 'രണ്ടുതവണ കൂട്ടിയ ബില്ലുകൾ';

  @override
  String get suggestTwice => 'രണ്ടുതവണ ചേർത്ത ചെലവുകൾ';

  @override
  String get suggestLeaves => 'ചെലവ് കഴിഞ്ഞ് എത്ര ബാക്കി';

  @override
  String get suggestRange => 'മാസാവസാനം എത്ര ബാക്കിയാകാം';

  @override
  String get suggestMonthly => 'വീണ്ടും വരുന്ന ചെലവുകൾ';

  @override
  String get suggestAmounts => 'ബിൽ തുകകൾ';

  @override
  String get suggestYearly => 'വാർഷിക ചെലവുകൾ';

  @override
  String get suggestionsStop => 'ഇവ നിർത്തുക';

  @override
  String get suggestionsStopAll => 'നിർദ്ദേശങ്ങൾ നിർത്തുക';

  @override
  String get suggestionsStopped => 'ഇവ ഇനി കാണിക്കില്ല.';

  @override
  String get suggestionsAskAgain =>
      'ഞാൻ “വേണ്ട” എന്ന് പറഞ്ഞവയെല്ലാം വീണ്ടും ചോദിക്കുക';

  @override
  String get suggestionsAsksAgain => 'Spendlight ഇവ വീണ്ടും ചോദിച്ചേക്കാം.';

  @override
  String get stopUsual => 'പതിവ് ചെലവുകൾ കാണിക്കുന്നത് നിർത്തുക';

  @override
  String get stopCategories => 'കാറ്റഗറികൾ നിർദ്ദേശിക്കുന്നത് നിർത്തുക';

  @override
  String get stopNotes => 'കുറിപ്പുകൾ നിർദ്ദേശിക്കുന്നത് നിർത്തുക';

  @override
  String get stopBills => 'ബില്ലുകളെക്കുറിച്ച് ചോദിക്കുന്നത് നിർത്തുക';

  @override
  String get usual => 'പതിവ്';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'കാരണം കഴിഞ്ഞ $within ദിവസത്തിൽ $days ദിവസം നിങ്ങൾ ഇത് ചേർത്തു.';
  }

  @override
  String get usualHide => 'ഇത് മറയ്ക്കുക';

  @override
  String billTick(String name) {
    return 'ടിക്ക് ചെയ്യുക: $name';
  }

  @override
  String billTickHint(String date) {
    return '$date-ന് അടയ്ക്കേണ്ട ബിൽ, ഇതിനകം കണക്കിലുണ്ട്';
  }

  @override
  String get billTickHintNoDate => 'അടയ്ക്കാനുള്ള ബിൽ, ഇതിനകം കണക്കിലുണ്ട്';

  @override
  String billTicked(String name) {
    return '$name: അടച്ചു';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. ഈ സമയത്തും നിങ്ങൾ ഇത് ചേർത്തിരുന്നു: $time.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. ആ ദിവസം ഇതേ ചെലവ് നേരത്തേ ചേർത്തിട്ടുണ്ട്.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. ബിൽ അടച്ചതായി ടിക്ക് ചെയ്തു: $name, $amount.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date-ന് നിങ്ങൾ $amount ചേർത്തു, കാറ്റഗറി: $category. അത് ഈ ബിൽ അടച്ചതാണോ: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date-ന് നിങ്ങൾ $amount ചേർത്തു, കാറ്റഗറി: $category. അത് ഇതിനായിരുന്നോ: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'കാരണം $amount ബിൽ ഇപ്പോഴും അടയ്ക്കാനുള്ളതായി കാണുന്നു, അതിനാൽ രണ്ടും കണക്കിൽ കൂട്ടിയിട്ടുണ്ട്.';
  }

  @override
  String get countedTwiceYes => 'അതെ, രണ്ടും ഒന്നാണ്';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: അടച്ചു. വേറെയായി ചേർത്ത ചെലവ് നീക്കി.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '“$note” കഴിഞ്ഞ $count തവണയും ഈ കാറ്റഗറിയിലായിരുന്നു: $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '“$note” മിക്കപ്പോഴും ഈ കാറ്റഗറിയിലായിരുന്നു: $category';
  }

  @override
  String noteWord(String word) {
    return 'ഈ വാക്ക് ഉള്ളതുകൊണ്ട്: $word';
  }

  @override
  String noteNotFor(String note) {
    return 'ഇതിന് വേണ്ട: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഈ മാസം “$note” എന്ന $count ചെലവുകൾ കൂടി “$from” കാറ്റഗറിയിലുണ്ട്',
      one: 'ഈ മാസം “$note” എന്ന 1 ചെലവ് കൂടി “$from” കാറ്റഗറിയിലുണ്ട്',
      zero: 'ഈ മാസം “$note” എന്ന മറ്റ് ചെലവുകളൊന്നും “$from” കാറ്റഗറിയിലില്ല',
    );
    return 'കാറ്റഗറി മാറ്റി: $to. $_temp0.';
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
      other:
          '$month മാസത്തിൽ “$note” എന്ന $count ചെലവുകൾ കൂടി “$from” കാറ്റഗറിയിലുണ്ട്',
      one: '$month മാസത്തിൽ “$note” എന്ന 1 ചെലവ് കൂടി “$from” കാറ്റഗറിയിലുണ്ട്',
      zero:
          '$month മാസത്തിൽ “$note” എന്ന മറ്റ് ചെലവുകളൊന്നും “$from” കാറ്റഗറിയിലില്ല',
    );
    return 'കാറ്റഗറി മാറ്റി: $to. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'അവയും മാറ്റുക',
      one: 'അതും മാറ്റുക',
      zero: 'മാറ്റാൻ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count എണ്ണത്തിന്റെ കാറ്റഗറി മാറ്റി: $to';
  }

  @override
  String leaves(String amount) {
    return '$amount ബാക്കിയാകും';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'നാളെ മുതൽ ദിവസം ഏകദേശം $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'ബാക്കിയുള്ളതിലും $amount കൂടുതൽ';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'ഇതിന്റെ പണം ഈ ലക്ഷ്യത്തിൽ നിന്നാണ്: $goal. ഈ മാസത്തിൽ നിന്ന് ഒന്നും കുറയില്ല.';
  }

  @override
  String get search => 'തിരയുക';

  @override
  String get searchHint => 'കുറിപ്പുകളോ ബില്ലുകളോ തുകകളോ തിരയൂ';

  @override
  String get searchOften => 'പതിവ്';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count എണ്ണം കണ്ടു',
      one: '1 എണ്ണം കണ്ടു',
      zero: 'ഒന്നും കണ്ടില്ല',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. അവസാനം: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. അവസാനം: $date';
  }

  @override
  String searchNothing(String text) {
    return 'ഒന്നും കണ്ടില്ല: “$text”';
  }

  @override
  String get searchNothingHint =>
      'കുറച്ച് അക്ഷരങ്ങൾ മതി. കാറ്റഗറിയോ മാസമോ തിരയുകയും ചെയ്യാം.';

  @override
  String get searchClear => 'തിരച്ചിൽ മായ്ക്കുക';

  @override
  String get searchOver => 'മുകളിൽ,മുകളില്‍,കൂടുതൽ,കൂടുതല്‍,mukalil,kooduthal';

  @override
  String get searchUnder => 'താഴെ,കുറവ്,കുറഞ്ഞ,thazhe,kurav,kuravu,kuranja';

  @override
  String get addAgain => 'ഇന്ന് വീണ്ടും ചേർക്കുക';

  @override
  String useAmount(String amount) {
    return '$amount ഉപയോഗിക്കുക';
  }

  @override
  String get amountSameTwice => 'കഴിഞ്ഞ 2 തവണയും നിങ്ങൾ ഇത് അടച്ചു';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'കഴിഞ്ഞ 3 തവണത്തേതിൽ നടുവിലത്തേത്: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'കഴിഞ്ഞ $month മാസത്തിൽ ഇതായിരുന്നു';
  }

  @override
  String get alsoPaid => 'ഇവയും നിങ്ങൾ അടച്ചു';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'തുടർച്ചയായി 3 മാസം നിങ്ങൾ നേരിട്ട് ചേർത്തു';

  @override
  String monthly(String name, String amount, String day) {
    return '$name: ഏകദേശം $amount, $day-ആം തീയതിയോടടുത്ത്. ഇത് ബില്ലാക്കണോ?';
  }

  @override
  String get monthlyReason => 'കാരണം തുടർച്ചയായി 3 മാസം നിങ്ങൾ ഇത് ചേർത്തു.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name: ഏകദേശം $amount, $count മാസത്തിലൊരിക്കൽ. ഇത് ബില്ലാക്കണോ?';
  }

  @override
  String seldomReason(int count) {
    return 'കാരണം $count മാസത്തിലൊരിക്കൽ വീതം തുടർച്ചയായി 3 തവണ നിങ്ങൾ ഇത് ചേർത്തു.';
  }

  @override
  String get monthlyYes => 'ബില്ലാക്കുക';

  @override
  String monthlyDone(String name) {
    return '$name: ഇപ്പോൾ ഇതൊരു ബില്ലാണ്. ബാക്കിയുള്ളതിൽ മാറ്റമില്ല.';
  }

  @override
  String rangeLatest(int count) {
    return 'കഴിഞ്ഞ $count മാസം പോലെ പോയാൽ:';
  }

  @override
  String rangeEarlier(int count) {
    return 'മുമ്പത്തെ $count മാസം പോലെ പോയാൽ:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'അവസാനം $low മുതൽ $high വരെ ബാക്കി';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over കൂടുതൽ ചെലവ് മുതൽ $left ബാക്കി വരെ';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low മുതൽ $high വരെ കൂടുതൽ ചെലവ്';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'ആ മാസങ്ങളിലെ അവസാന $days ദിവസത്തിൽ നിങ്ങൾ $low മുതൽ $high വരെ ചെലവാക്കി. അടയ്ക്കാനുള്ള ബില്ലുകൾ ഇതിനകം കുറച്ചിട്ടുണ്ട്.';
  }

  @override
  String rangeGoals(String amount) {
    return 'ലക്ഷ്യങ്ങൾക്കായി പ്ലാൻ ചെയ്ത $amount ഇതിൽ നിന്ന് കുറച്ചിട്ടില്ല.';
  }

  @override
  String get rangeStop => 'ഇത് കാണിക്കുന്നത് നിർത്തുക';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. അടുത്ത തവണത്തേക്ക് മാസം കുറച്ചുവീതം സ്വരൂപിക്കണോ?';
  }

  @override
  String get yearlyPaidReason =>
      'കാരണം ഇൻഷുറൻസും ഫീസും നികുതിയും പലപ്പോഴും വീണ്ടും വരും.';

  @override
  String get yearlySave => 'ഇതിനായി സ്വരൂപിക്കുക';

  @override
  String get comingUp => 'ഉടൻ വരുന്നത്';

  @override
  String coming(String name, String date, String amount) {
    return '$name: ഏകദേശം $date-ന് വന്നേക്കാം. കഴിഞ്ഞ വർഷം $amount ആയിരുന്നു.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: ഏകദേശം $date-ന് വന്നേക്കാം. കഴിഞ്ഞ തവണ $amount ആയിരുന്നു.';
  }

  @override
  String comingReason(String month) {
    return 'കാരണം കഴിഞ്ഞ വർഷം $month മാസത്തിൽ നിങ്ങൾ ഇത് അടച്ചു.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'കാരണം ഈ വർഷം $month മാസത്തിൽ നിങ്ങൾ ഇത് അടച്ചു.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'കാരണം കഴിഞ്ഞ 2 വർഷവും $month മാസത്തിൽ നിങ്ങൾ ഇത് അടച്ചു.';
  }

  @override
  String get comingNo => 'ഈ വർഷമില്ല';

  @override
  String comingNoTo(String name) {
    return 'ഈ വർഷമില്ല: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'ഇതിനായി സ്വരൂപിക്കുക: $name';
  }

  @override
  String get updates => 'അപ്ഡേറ്റുകൾ';

  @override
  String get updatesNewSign => 'പുതിയ വേർഷൻ';

  @override
  String get updatesJustNow => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്തു';

  @override
  String get updatesChanged => 'മാറ്റങ്ങൾ ഇവയാണ്';

  @override
  String get updatesContinue => 'തുടരുക';

  @override
  String updatesHave(String version, int megabytes) {
    return 'നിങ്ങളുടേത് $version · $megabytes MB';
  }

  @override
  String get updatesNow => 'ഇപ്പോൾ അപ്ഡേറ്റ് ചെയ്യുക';

  @override
  String get updatesDone => 'ഇൻസ്റ്റാൾ ചെയ്യാൻ തയ്യാർ';

  @override
  String get updatesNew => 'പുതിയ വേർഷൻ';

  @override
  String get updatesAsk => 'Spendlight അപ്ഡേറ്റുകൾ ഉണ്ടോ എന്ന് നോക്കട്ടെ?';

  @override
  String get updatesAskBody =>
      'ദിവസം ഏകദേശം ഒരു തവണ, ഏറ്റവും പുതിയ വേർഷൻ ഏതെന്ന് GitHub-നോട് ചോദിക്കും. അപ്പോൾ, ഏത് വെബ്സൈറ്റ് തുറക്കുമ്പോഴും പോലെ, നിങ്ങളുടെ ഫോണിന്റെ ഇന്റർനെറ്റ് വിലാസം GitHub-ന് കാണാം. നിങ്ങളെക്കുറിച്ചോ നിങ്ങളുടെ പണത്തെക്കുറിച്ചോ ഒന്നും അയയ്ക്കില്ല.';

  @override
  String get updatesYes => 'ശരി';

  @override
  String get updatesNo => 'വേണ്ട';

  @override
  String get updatesAnswered =>
      '“സെറ്റിംഗ്‌സ്” എന്നതിലെ “അപ്ഡേറ്റുകൾ” തുറന്ന് ഇത് മാറ്റാം.';

  @override
  String updatesFound(String version) {
    return 'വേർഷൻ $version വന്നു';
  }

  @override
  String get updatesStays =>
      'അപ്ഡേറ്റ് ആപ്പ് മാത്രമേ മാറ്റൂ. നിങ്ങളുടെ ഡാറ്റ അതുപോലെ ഉണ്ടാകും.';

  @override
  String get updatesSee => 'പുതിയതെന്തെന്ന് കാണുക';

  @override
  String get updatesSkip => 'ഈ വേർഷൻ ഒഴിവാക്കുക';

  @override
  String get updatesSkipped =>
      'നിങ്ങൾ ഈ വേർഷൻ ഒഴിവാക്കി, അതിനാൽ ഹോമിൽ ഇത് കാണിക്കില്ല.';

  @override
  String get updatesInstall => 'ഇൻസ്റ്റാൾ ചെയ്യുക';

  @override
  String get updatesNewest => 'നിങ്ങളുടേത് ഏറ്റവും പുതിയ വേർഷനാണ്';

  @override
  String get updatesNever =>
      'പുതിയതുണ്ടോ എന്ന് Spendlight ഇതുവരെ നോക്കിയിട്ടില്ല.';

  @override
  String updatesLooked(String moment) {
    return 'അവസാനം നോക്കിയത്: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'വേർഷൻ $version: ഈ ഫോണിനുള്ള ഫയൽ ഇല്ല';
  }

  @override
  String get updatesNotForPhoneBody => 'ഇപ്പോഴുള്ളത് തുടർന്നും ഉപയോഗിക്കാം.';

  @override
  String get updatesCheck => 'ഇപ്പോൾ നോക്കുക';

  @override
  String get updatesLooking => 'പുതിയ വേർഷൻ ഉണ്ടോ എന്ന് നോക്കുന്നു';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytes MB-യിൽ $received MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent ശതമാനം ഡൗൺലോഡ് ചെയ്തു';
  }

  @override
  String get updatesMeanwhile =>
      'അതിനിടയിൽ Spendlight ഉപയോഗിക്കാം. ഇത് കഴിയുന്നതുവരെ ആപ്പ് തുറന്നുവെക്കൂ.';

  @override
  String get updatesChecking => 'ഫയൽ പരിശോധിക്കുന്നു';

  @override
  String get updatesCheckingBody =>
      'ഫയൽ പൂർണ്ണമായിരിക്കണം, Spendlight-ൽ നിന്നുള്ളതുമായിരിക്കണം.';

  @override
  String get updatesAllow => 'ആദ്യം ഫോൺ ഇതിന് അനുവദിക്കണം';

  @override
  String get updatesAllowBody =>
      'അടുത്ത പേജിൽ, ആപ്പുകൾ ഇൻസ്റ്റാൾ ചെയ്യാൻ Spendlight-നെ അനുവദിച്ചശേഷം തിരികെ വരൂ. സ്വന്തം അപ്ഡേറ്റുകൾക്ക് മാത്രമേ Spendlight ഇത് ഉപയോഗിക്കൂ.';

  @override
  String updatesInstalling(String version) {
    return 'വേർഷൻ $version ഇൻസ്റ്റാൾ ചെയ്യുന്നു';
  }

  @override
  String get updatesInstallingBody =>
      'ഇൻസ്റ്റാൾ ചെയ്യുന്നതിന് മുമ്പ് ഫോൺ നിങ്ങളോട് ചോദിക്കും. അപ്പോൾ Spendlight ക്ലോസ് ആകും, നിങ്ങളുടെ ഡാറ്റ അതുപോലെ ഉണ്ടാകും.';

  @override
  String get updatesOnGitHub => 'കൂടുതൽ GitHub-ൽ';

  @override
  String get updatesNoNotes => 'ഈ വേർഷനെക്കുറിച്ച് കുറിപ്പുകളില്ല.';

  @override
  String get updatesTurnOn => 'അപ്ഡേറ്റുകൾ ഉണ്ടോ എന്ന് നോക്കുക';

  @override
  String get updatesTurnOnHint =>
      'ദിവസം ഏകദേശം ഒരു തവണ, ആപ്പ് തുറന്നിരിക്കുമ്പോൾ';

  @override
  String get updatesPrivacy =>
      'അപ്ഡേറ്റുകൾ GitHub-ൽ നിന്നാണ് വരുന്നത്. അപ്പോൾ, ഏത് വെബ്സൈറ്റ് തുറക്കുമ്പോഴും പോലെ, നിങ്ങളുടെ ഫോണിന്റെ ഇന്റർനെറ്റ് വിലാസം GitHub-ന് കാണാം. നിങ്ങളെക്കുറിച്ചോ നിങ്ങളുടെ പണത്തെക്കുറിച്ചോ ഒന്നും അയയ്ക്കില്ല.';

  @override
  String get updatesBackup => 'ആദ്യം ഒരു ബാക്കപ്പ് സേവ് ചെയ്യുക';

  @override
  String get updatesBackupHint =>
      'കഴിഞ്ഞ ഒരാഴ്ചയിൽ Google ബാക്കപ്പ് എടുത്തിട്ടില്ല';

  @override
  String get updatesElsewhere =>
      'Spendlight-ന്റെ ഈ പതിപ്പ് അപ്ഡേറ്റുകൾ നോക്കില്ല. നിങ്ങൾ ഇത് എവിടെ നിന്നാണോ ഇൻസ്റ്റാൾ ചെയ്തത്, പുതിയ വേർഷനുകളും അവിടെ നിന്ന് വരും.';

  @override
  String get updatesOffline =>
      'കണക്ഷൻ ഇല്ല. ഇന്റർനെറ്റ് ഉണ്ടോ എന്ന് നോക്കി വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get updatesTooOften =>
      'ഈ നെറ്റ്‌വർക്കിൽ നിന്ന് GitHub-ലേക്ക് ഒരുപാട് റിക്വസ്റ്റുകൾ പോയി. ഒരു മണിക്കൂർ കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get updatesUnexpected => 'അത് നടന്നില്ല. പിന്നീട് വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get updatesWrongFile =>
      'ഫയലിന് കേടുപറ്റിയിരുന്നു, അല്ലെങ്കിൽ അത് Spendlight-ൽ നിന്നുള്ളതായിരുന്നില്ല. അതിനാൽ അത് ഡിലീറ്റ് ചെയ്തു. ഒന്നും ഇൻസ്റ്റാൾ ചെയ്തിട്ടില്ല. വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get updatesNoRoom =>
      'ഈ ഫോണിൽ ആവശ്യത്തിന് സ്ഥലമില്ല. കുറച്ച് സ്ഥലമുണ്ടാക്കി വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get updatesBlocked =>
      'ഫോൺ ഇത് ഇൻസ്റ്റാൾ ചെയ്തില്ല. വീണ്ടും ശ്രമിക്കൂ. ഈ ഫോൺ നിയന്ത്രിക്കുന്നത് മറ്റാരെങ്കിലുമാണെങ്കിൽ അവരോട് ചോദിക്കൂ.';

  @override
  String get updatesConflict =>
      'ഈ വേർഷൻ നിങ്ങളുടെ ഇപ്പോഴത്തെ വേർഷനുമായി ചേരില്ലെന്ന് ഫോൺ പറയുന്നു. നിങ്ങളുടെ ഡാറ്റ സുരക്ഷിതമാണ്. ആപ്പ് ഫോണിൽ നിന്ന് നീക്കരുത്, കാരണം അങ്ങനെ ചെയ്താൽ നിങ്ങളുടെ ഡാറ്റ ഡിലീറ്റ് ആകും. ദയവായി “Spendlight-നെക്കുറിച്ച്” എന്ന പേജിൽ നിന്ന് ഇത് അറിയിക്കൂ.';

  @override
  String get updatesIncompatible =>
      'ഈ വേർഷൻ ഈ ഫോണിൽ പ്രവർത്തിക്കില്ല, അതിനാൽ അതിന്റെ ഫയൽ ഡിലീറ്റ് ചെയ്തു. ഇപ്പോഴുള്ളത് തുടർന്നും ഉപയോഗിക്കാം.';

  @override
  String get updatesBusy =>
      'കഴിഞ്ഞ ശ്രമം ഫോൺ ഇനിയും പൂർത്തിയാക്കിയിട്ടില്ല. ഒരു മിനിറ്റ് കാത്തിരുന്ന് വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get settingsAbout => 'ആപ്പിനെക്കുറിച്ച്';

  @override
  String get live => 'കൺമുന്നിലുള്ള ചെലവ്';

  @override
  String get liveKeep => 'കൺമുന്നിൽ വയ്ക്കുക';

  @override
  String get liveKeepHint => 'എത്ര ചെലവായെന്ന് നോട്ടിഫിക്കേഷൻ കാണിക്കും';

  @override
  String get liveOn => 'ഇപ്പോൾ കൺമുന്നിലുണ്ട്';

  @override
  String get liveOnHint =>
      'ഇപ്പോൾ കൺമുന്നിലുണ്ട്. അവസാനിപ്പിക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String liveToday(String name) {
    return '$name, ഇന്ന്';
  }

  @override
  String liveSpent(String spent) {
    return '$spent ചെലവായി';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budget വരെ, ചെലവ് $spent';
  }

  @override
  String get liveEnd => 'അവസാനിപ്പിക്കുക';

  @override
  String get liveShopping => 'ഷോപ്പിംഗ്';

  @override
  String get liveShoppingHint => 'ഇപ്പോഴത്തേക്ക് മാത്രം ഒരു ലിമിറ്റ്';

  @override
  String get liveShoppingBody =>
      'ഇനി മുതൽ നിങ്ങൾ ചേർക്കുന്ന ചെലവുകൾ ഇതിൽ കണക്കാക്കും. നിങ്ങളുടെ മറ്റ് ലിമിറ്റുകൾ അതേപടി തുടരും.';

  @override
  String get liveLimit => 'ഇപ്പോഴത്തെ ലിമിറ്റ്';

  @override
  String get liveShows =>
      'നിങ്ങൾ മറ്റ് ആപ്പുകൾ ഉപയോഗിക്കുമ്പോൾ ഒരു നോട്ടിഫിക്കേഷൻ ഇത് കാണിക്കും, Spendlight ലോക്ക് ആയിരിക്കുമ്പോഴും. നിങ്ങളുടെ സ്ക്രീൻ കാണുന്ന ആർക്കും ഇത് വായിക്കാം. അപ്പോൾ ഇത് നിങ്ങളുടെ എൻക്രിപ്റ്റ് ചെയ്ത ഡാറ്റയ്ക്ക് പുറത്തായിരിക്കും.';

  @override
  String liveEndsAfter(String date) {
    return '“അവസാനിപ്പിക്കുക” ടാപ്പ് ചെയ്താലോ സ്വൈപ്പ് ചെയ്ത് നീക്കിയാലോ ഇത് അവസാനിക്കും, $date കഴിഞ്ഞാൽ തനിയെ അവസാനിക്കും.';
  }

  @override
  String get liveEndsTonight =>
      '“അവസാനിപ്പിക്കുക” ടാപ്പ് ചെയ്താലോ സ്വൈപ്പ് ചെയ്ത് നീക്കിയാലോ ഇത് അവസാനിക്കും, അർധരാത്രിയിൽ തനിയെ അവസാനിക്കും.';

  @override
  String get liveLock => 'ലോക്ക് സ്ക്രീനിൽ കാണിക്കുക';

  @override
  String get liveLockHint => 'ഇല്ലെങ്കിൽ ഫോൺ ലോക്ക് ആയിരിക്കുമ്പോൾ ഇത് കാണില്ല';

  @override
  String get liveReplaces => 'ഇപ്പോൾ കൺമുന്നിലുള്ളത് ഇതോടെ അവസാനിക്കും.';

  @override
  String get liveAppHides =>
      '“സെറ്റിംഗ്‌സ്” എന്നതിൽ “തുകകൾ മറയ്ക്കുക” ഓണാണ്, അതിനാൽ തുകകൾ കാണിക്കില്ല.';

  @override
  String get liveBlocked =>
      'ഇത് കാണിക്കാൻ ഫോൺ Spendlight-നെ അനുവദിക്കുന്നില്ല. ഫോൺ സെറ്റിംഗ്സിൽ നോട്ടിഫിക്കേഷൻ അനുവദിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get liveOver => 'ഇത് കഴിഞ്ഞു, അതിനാൽ കൺമുന്നിൽ വയ്ക്കാൻ ഒന്നുമില്ല.';

  @override
  String get numberKeys => 'നമ്പർ കീകൾ';

  @override
  String get typeLine => 'ഒറ്റ വരിയിൽ എഴുതുക';

  @override
  String get lineExample => 'ചായ 20';

  @override
  String get lineLabel => 'എന്ത് വാങ്ങി, എത്ര തുക';

  @override
  String get lineUsual => 'ടാപ്പ് ചെയ്താൽ ഉടൻ ചേർക്കും';

  @override
  String get lineOther => 'മറ്റൊരു കാറ്റഗറി?';

  @override
  String get lineNewWord =>
      'പുതിയ വാക്ക്. കാറ്റഗറി ടാപ്പ് ചെയ്ത് സേവ് ചെയ്യൂ, അത് ഓർത്തുവയ്ക്കും.';

  @override
  String get lineNeedsAmount => 'സേവ് ചെയ്യാൻ തുക എഴുതുക';

  @override
  String lineUnclear(String sign) {
    return 'ഇതിൽ തുക ഏതാണ്? അതിന് മുമ്പ് $sign എഴുതുക.';
  }

  @override
  String get allCategories => 'എല്ലാം';

  @override
  String get split => 'പങ്കിടുക';

  @override
  String get startWithout => 'അക്കൗണ്ട് ഇല്ലാതെ തുടങ്ങുക';

  @override
  String get lastStep => 'അവസാന ഘട്ടം';

  @override
  String get protectTitle => 'നിങ്ങളുടെ പണവിവരം സുരക്ഷിതമാക്കൂ';

  @override
  String get protectBody =>
      'ഈ ആപ്പിന് ലോക്ക് വയ്ക്കുന്നത് നല്ലതാണ്. തുകകൾ നിങ്ങൾക്ക് മാത്രം കാണാം.';

  @override
  String get fingerprintOrFace => 'വിരലടയാളം അല്ലെങ്കിൽ മുഖം';

  @override
  String get fingerprintHint => 'തൊട്ടാൽ തുറക്കും';

  @override
  String digitPin(int digits) {
    return '$digits അക്ക PIN';
  }

  @override
  String get digitPinHint => 'വിരലടയാളം പ്രവർത്തിക്കാത്തപ്പോൾ';

  @override
  String get turnOnLock => 'ലോക്ക് ഓണാക്കുക';

  @override
  String get touchOrPin => 'സെൻസറിൽ തൊടുക അല്ലെങ്കിൽ നിങ്ങളുടെ PIN നൽകുക';

  @override
  String get homeUsual => 'പതിവായി വാങ്ങുന്നവ കാണിക്കുക';

  @override
  String get homeUsualHint =>
      'പേരും വിലയും ചേർത്ത് മൂന്നെണ്ണം വരെ, ഒറ്റ ടാപ്പിൽ ചേർക്കാൻ';

  @override
  String get homeWithoutPin => 'PIN ഇല്ലാതെ ചേർക്കുക';

  @override
  String get homeWithoutPinHint =>
      'അപ്പോൾ അൺലോക്ക് ചെയ്ത ഈ ഫോൺ കൈയിലുള്ള ആർക്കും ഇവിടെ ചെലവ് ചേർക്കാം, പക്ഷേ Spendlight തുറക്കാനാവില്ല';

  @override
  String get homeAdded => 'ചേർത്തു';

  @override
  String homeAddedWhat(String what) {
    return 'ചേർത്തു: $what';
  }

  @override
  String get homeWaiting => 'ബാക്കി, പുതിയ ചെലവുകൾ കൂടാതെ';

  @override
  String get homeAddHow => 'എന്ത്, എത്ര എന്ന് എഴുതുക';

  @override
  String get homeAddPick => 'സേവ് ചെയ്യാൻ അതിന്റെ കാറ്റഗറിയിൽ ടാപ്പ് ചെയ്യുക';

  @override
  String homeAddOn(String category) {
    return '$category, ഇന്ന്';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ചെലവുകൾ ചേർത്തു',
      one: '1 ചെലവ് ചേർത്തു',
      zero: '0 ചെലവുകൾ ചേർത്തു',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'ഹോം സ്ക്രീനിലെ ഒരു ചെലവ് വായിക്കാനായില്ല. ദയവായി അത് വീണ്ടും ചേർക്കുക.';

  @override
  String liveWaiting(String text) {
    return '$text, പുതിയ ചെലവുകൾ കൂടാതെ';
  }

  @override
  String get cloudHow => 'ഇത് എങ്ങനെ തുറക്കണം?';

  @override
  String get cloudHowBody => 'ഓരോ പുതിയ ഫോണിലും ഇത് ഒരിക്കൽ വേണം.';

  @override
  String get cloudHowRow => 'ഇത് എങ്ങനെ തുറക്കുന്നു';

  @override
  String get cloudPinEasy => 'ഓർത്തുവെക്കാൻ എളുപ്പം';

  @override
  String get cloudPinOpens =>
      'നിങ്ങളുടെ Google അക്കൗണ്ടും ഈ PIN-ഉം ഉപയോഗിച്ച് തുറക്കും';

  @override
  String get cloudPinLost => 'മറന്നുപോയോ? ആപ്പിൽത്തന്നെ റീസെറ്റ് ചെയ്യാം';

  @override
  String get cloudPinSeen =>
      'ബാക്കപ്പ് നടത്തുന്നവർ വിചാരിച്ചാൽ ഇത് തുറക്കാനാകും';

  @override
  String get cloudPinPhones =>
      'ആദ്യം നിങ്ങളുടെ മറ്റ് ഫോണുകളിൽ Spendlight അപ്ഡേറ്റ് ചെയ്യൂ. ആരെങ്കിലും പുതിയ PIN ചോദിച്ചാൽ പഴയ പതിപ്പിന് നിങ്ങളെ അറിയിക്കാനാവില്ല.';

  @override
  String get cloudPasswordStrong => 'ഏറ്റവും ശക്തം';

  @override
  String get cloudPasswordOnly =>
      'പാസ്‌വേഡ് ഇല്ലാതെ ആർക്കും ഇത് തുറക്കാനാവില്ല';

  @override
  String get cloudPasswordLost =>
      'മറന്നാൽ പോയി, ആർക്കും റീസെറ്റ് ചെയ്യാനാവില്ല';

  @override
  String get cloudOnlyPassword =>
      'ഇപ്പോൾ പാസ്‌വേഡ് മാത്രമേ പറ്റൂ. മറ്റൊരു ദിവസം വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudPin => 'നിങ്ങളുടെ ബാക്കപ്പ് PIN';

  @override
  String cloudPinBody(int digits) {
    return 'ബാക്കപ്പിനായി നിങ്ങൾ തിരഞ്ഞെടുത്ത $digits അക്കങ്ങൾ';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other:
          'ഒരുപാട് തവണ തെറ്റായ PIN നൽകി. $hours മണിക്കൂർ കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കൂ.',
      one:
          'ഒരുപാട് തവണ തെറ്റായ PIN നൽകി. 1 മണിക്കൂർ കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കൂ.',
      zero: 'ഒരുപാട് തവണ തെറ്റായ PIN നൽകി. ഇപ്പോൾ വീണ്ടും ശ്രമിക്കൂ.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 തവണ തെറ്റായ PIN നൽകി. ഈ PIN ഇനി ഒന്നും തുറക്കില്ല, അതിനാൽ പുതിയ PIN വേണം.';

  @override
  String cloudPinBusy(String time) {
    return 'മറ്റൊരു ഫോൺ ബാക്കപ്പ് തുറക്കാൻ ശ്രമിക്കുന്നു. കാത്തിരിക്കൂ: $time.';
  }

  @override
  String get cloudPinBusyOften =>
      'മറ്റൊരു ഫോൺ വീണ്ടും വീണ്ടും ബാക്കപ്പ് തുറക്കാൻ ശ്രമിക്കുന്നു. പിന്നീട് വരൂ.';

  @override
  String get cloudBusyLock =>
      'മറ്റൊരു ഫോൺ ബാക്കപ്പ് തുറക്കാൻ ശ്രമിക്കുന്നു. 2 മിനിറ്റ് കഴിഞ്ഞ് വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudPinForgot => 'ബാക്കപ്പ് PIN മറന്നു';

  @override
  String get cloudHasPhone => 'ബാക്കപ്പ് ഉള്ള ഫോൺ നിങ്ങളുടെ കൈയിലുണ്ട്';

  @override
  String cloudHasPhoneBody(String path) {
    return 'ആ ഫോണിൽ: $path. പഴയ PIN വേണ്ട, നിങ്ങളുടെ വിരലോ ആപ്പിന്റെ PIN-ഓ മതി.';
  }

  @override
  String get cloudNoPhone => 'ബാക്കപ്പ് ഉള്ള ഫോൺ കൈയിലില്ല';

  @override
  String get cloudNoPhoneBody =>
      'ഇവിടെ പുതിയ PIN ചോദിക്കൂ. 3 ദിവസം കഴിഞ്ഞ് അത് തിരഞ്ഞെടുക്കാം.';

  @override
  String get cloudNoPhoneTold =>
      'അതുവരെ ഈ ബാക്കപ്പുള്ള നിങ്ങളുടെ മറ്റ് ഫോണുകളിൽ അറിയിക്കും, അവയിൽ നിന്ന് ഇത് നിർത്താം.';

  @override
  String get cloudAskPin => 'പുതിയ PIN ചോദിക്കുക';

  @override
  String get cloudShutNote =>
      '10 തവണ തെറ്റായ PIN നൽകിയാൽ ബാക്കപ്പ് ഒരു ദിവസം തുറക്കില്ല.';

  @override
  String get cloudAsked => 'നിങ്ങൾ പുതിയ PIN ചോദിച്ചു';

  @override
  String cloudAskedFrom(String moment) {
    return 'ഈ സമയം മുതൽ തിരഞ്ഞെടുക്കാം: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 ദിവസം കഴിഞ്ഞു. ആദ്യം ബാക്കപ്പിൽ എന്തുണ്ടെന്ന് കാണാം, പിന്നെ പുതിയ PIN തിരഞ്ഞെടുക്കാം.';

  @override
  String get cloudChoosePin => 'പുതിയ PIN തിരഞ്ഞെടുക്കുക';

  @override
  String get cloudAskedStopped =>
      'ഈ ബാക്കപ്പുള്ള മറ്റൊരു ഫോൺ ഇത് നിർത്തി. നിങ്ങൾക്ക് വീണ്ടും ചോദിക്കാം.';

  @override
  String cloudAskedOther(String moment) {
    return 'മറ്റൊരു ഫോൺ നേരത്തേതന്നെ പുതിയ PIN-നായി കാത്തിരിക്കുന്നു. ചോദിച്ചത്: $moment. ഇവിടെ ചോദിച്ചാൽ ആ ഫോൺ വീണ്ടും തുടങ്ങേണ്ടിവരും.';
  }

  @override
  String get cloudAskedReplaced =>
      'അതിനുശേഷം മറ്റൊരു ഫോൺ പുതിയ PIN ചോദിച്ചു, അതിനാൽ നിങ്ങളുടെ 3 ദിവസം ഇനി കണക്കാക്കില്ല.';

  @override
  String get cloudAskedOver =>
      'നിങ്ങൾ ചോദിച്ചശേഷം ആരോ പുതിയ PIN തിരഞ്ഞെടുത്തു. അത് നിങ്ങളാണെങ്കിൽ, തിരികെ പോയി അത് നൽകൂ.';

  @override
  String get cloudIsYours => 'ഇത് നിങ്ങളുടെ ബാക്കപ്പാണോ?';

  @override
  String get cloudIsYoursBody =>
      'തീയതികളും എണ്ണവും നോക്കൂ. നിങ്ങളുടെ Google അക്കൗണ്ട് കൈയിലുള്ള മറ്റാരെങ്കിലും ഇവിടെ വേറൊരു ബാക്കപ്പ് വെച്ചിട്ടുണ്ടാകാം.';

  @override
  String get cloudIsMine => 'അതെ, എന്റേതാണ്';

  @override
  String get cloudNotMine => 'അല്ല, എന്റേതല്ല';

  @override
  String get cloudOpensNothing =>
      'ഇതുകൊണ്ട് ഒരു ബാക്കപ്പും തുറക്കില്ല. ക്ലൗഡ് ബാക്കപ്പ് ഡിലീറ്റ് ചെയ്ത് പുതിയത് തുടങ്ങൂ.';

  @override
  String get cloudNewPin => 'ബാക്കപ്പ് PIN';

  @override
  String get cloudPinChanged => 'ബാക്കപ്പ് PIN സെറ്റ് ചെയ്തു';

  @override
  String get cloudUnsurePin =>
      'മോശം സമയത്താണ് കണക്ഷൻ പോയത്. ഇപ്പോൾ പഴയ PIN-ഓ പുതിയതോ ആകാം ശരിയായത്. ഇന്റർനെറ്റ് വരുമ്പോൾ വീണ്ടും ശ്രമിക്കൂ.';

  @override
  String get cloudUnchecked => 'നിങ്ങളുടെ പുതിയ PIN ഇതുവരെ പരിശോധിച്ചിട്ടില്ല';

  @override
  String get cloudUncheckedBody =>
      'ഇതുകൊണ്ട് ബാക്കപ്പ് തുറക്കുമോ എന്ന് ഈ ഫോണിന് ഇതുവരെ നോക്കാനായില്ല. അതുവരെ പഴയ PIN അല്ലെങ്കിൽ പാസ്‌വേഡ് ഓർത്തുവെക്കൂ.';

  @override
  String get cloudCheckNow => 'ഇപ്പോൾ പരിശോധിക്കുക';

  @override
  String get cloudPinFailed =>
      'പുതിയ PIN ബാക്കപ്പ് തുറക്കുന്നില്ല. ഇപ്പോൾത്തന്നെ വേറൊരു PIN അല്ലെങ്കിൽ പാസ്‌വേഡ് തിരഞ്ഞെടുക്കൂ, ഇല്ലെങ്കിൽ ഒരു പുതിയ ഫോണിനും ഇത് തുറക്കാനാവില്ല.';

  @override
  String get cloudPinUndone =>
      'PIN സെറ്റ് ചെയ്യാനായില്ല. നിങ്ങളുടെ ബാക്കപ്പ് പാസ്‌വേഡ് ഇപ്പോഴും ശരിയാണ്.';

  @override
  String get cloudPinTaken =>
      'അതേ സമയം മറ്റാരോ ഈ PIN പരീക്ഷിച്ചു, അതിനാൽ ഇത് സുരക്ഷിതമല്ല. വേറൊന്ന് തിരഞ്ഞെടുക്കൂ.';

  @override
  String get cloudForeign =>
      'നിങ്ങളുടെ കീ ഇല്ലാത്ത ആരോ ആണ് ബാക്കപ്പിന്റെ PIN സെറ്റ് ചെയ്തത്. അത് മാറ്റാൻ നിങ്ങളുടെ സ്വന്തം PIN തിരഞ്ഞെടുക്കൂ.';

  @override
  String get cloudForeignGo => 'മറ്റേ ലോക്ക് മാറ്റുക';

  @override
  String get cloudForeignBody =>
      'ഇപ്പോഴുള്ള PIN നിങ്ങളുടെ ബാക്കപ്പിന്റെ കീ ഇല്ലാതെയാണ് സെറ്റ് ചെയ്തത്, അതായത് ബാക്കപ്പുള്ള ഫോണിൽ നിന്നല്ല. ഈ ഫോണിന് അത് മാറ്റി നിങ്ങളുടേത് സെറ്റ് ചെയ്യാനാകും. നിങ്ങളുടെ ബാക്കപ്പുകൾ അവിടെത്തന്നെ ഉണ്ടാകും. നിങ്ങളുടെ Google അക്കൗണ്ടിന്റെ പാസ്‌വേഡും മാറ്റൂ.';

  @override
  String get cloudWish => 'ആരോ പുതിയ ബാക്കപ്പ് PIN ചോദിച്ചു';

  @override
  String cloudWishBody(String asked, String due) {
    return 'ചോദിച്ചത്: $asked\nനിങ്ങളുടെ ബാക്കപ്പ് ഈ സമയം മുതൽ തുറക്കും: $due\nഅത് നിങ്ങളല്ലെങ്കിൽ, ഇത് നിർത്തി നിങ്ങളുടെ Google അക്കൗണ്ടിന്റെ പാസ്‌വേഡ് മാറ്റൂ.';
  }

  @override
  String get cloudWishStop => 'ഇത് നിർത്തുക';

  @override
  String get cloudWishStopped => 'നിർത്തി. PIN പഴയതുതന്നെ.';

  @override
  String get cloudOther => 'ബാക്കപ്പ് ഇപ്പോൾ മറ്റൊരു രീതിയിലാണ് തുറക്കുന്നത്';

  @override
  String get cloudOtherBody =>
      'ഇതിന്റെ PIN അല്ലെങ്കിൽ പാസ്‌വേഡ് മറ്റൊരു ഫോണിൽ മാറ്റി. അത് നിങ്ങളായിരുന്നോ?';

  @override
  String get cloudOtherYes => 'അതെ, അത് ഞാനാണ്';

  @override
  String get cloudOtherNo => 'അല്ല, പുതിയത് തിരഞ്ഞെടുക്കുക';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count തവണ തെറ്റായ PIN നൽകി',
      one: '1 തവണ തെറ്റായ PIN നൽകി',
      zero: '$count തവണ തെറ്റായ PIN നൽകി',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'നിങ്ങളുടെ ബാക്കപ്പ് തുറക്കാൻ നോക്കിയ മറ്റൊരു ഫോണിൽ. അത് നിങ്ങളല്ലെങ്കിൽ PIN മാറ്റൂ.';

  @override
  String get occasionsAll => 'എല്ലാ തീയതികളും';

  @override
  String occasionsAllBody(String year) {
    return 'ആഘോഷങ്ങളും നിങ്ങളുടെ പരിപാടികളും, $year വരെ';
  }

  @override
  String get festivalsFilled => 'തീയതികൾ തനിയെ വരും';

  @override
  String get festivalsFilledBody =>
      'Event Counter ഉപയോഗിക്കുന്ന അതേ പരിശോധിച്ച പട്ടികയിൽ നിന്ന്';

  @override
  String get festivalsWhose => 'ഏതൊക്കെ ആഘോഷങ്ങൾ';

  @override
  String get festivalsWhoseBody =>
      'ആരുടെ ആഘോഷങ്ങൾ വേണമെന്ന് തിരഞ്ഞെടുക്കുക. നിങ്ങൾ പ്ലാൻ ചെയ്തവ എപ്പോഴും ഉണ്ടാകും.';

  @override
  String get festivalsNobody => 'ഒന്നുമില്ല';

  @override
  String get festivalsNothing =>
      'നിങ്ങൾ ആഘോഷിക്കുന്നവ തിരഞ്ഞെടുക്കുക, അല്ലെങ്കിൽ സ്വന്തം പരിപാടി ചേർക്കുക.';

  @override
  String get festivalPlan => 'പ്ലാൻ ചെയ്യുക';

  @override
  String get festivalSave => 'ഇതിനായി കരുതുക';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount പ്ലാൻ';
  }

  @override
  String festivalAround(String date) {
    return '$date അടുപ്പിച്ച്';
  }

  @override
  String festivalExpected(String date) {
    return '$date, പ്രതീക്ഷിക്കുന്നു';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ദിവസം',
      one: 'നാളെ',
      zero: 'ഇന്ന്',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'കഴിഞ്ഞ തവണ നിങ്ങൾ ചെലവാക്കിയത്';

  @override
  String get againTitle => 'വീണ്ടും അതുപോലെ പ്ലാൻ ചെയ്യണോ?';

  @override
  String againWith(String amount) {
    return '$amount കൊണ്ട് പ്ലാൻ ചെയ്യുക';
  }

  @override
  String get againPlain => 'ഇവ പ്ലാൻ ചെയ്യുക';

  @override
  String get againEmpty => 'ശൂന്യമായി തുടങ്ങുക';

  @override
  String get againNothing => 'കഴിഞ്ഞ തവണ ഒന്നും കൊടുത്തില്ല';

  @override
  String againOffer(String amount) {
    return 'കഴിഞ്ഞ തവണ $amount ചെലവായി. ഓരോ തുകയും മാറ്റാം.';
  }

  @override
  String get againEdit => 'പേരോ ദിവസങ്ങളോ മാറ്റുക';

  @override
  String againDone(String name) {
    return '$name: പ്ലാൻ ചെയ്തു';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month വരെ മാസം $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഈ മാസവും ചേർത്ത് $count മാസം.',
      one: 'ഇതിന് ഈ മാസം മാത്രമേയുള്ളൂ.',
      zero: 'ഇനി മാസങ്ങളില്ല.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'ഇത് $years വർഷത്തിലൊരിക്കൽ വരുന്നു, അതുകൊണ്ട് ഇപ്പോൾ തുടങ്ങുന്നത് നല്ലതാണ്.';
  }

  @override
  String get earlyNoBudget => 'ആദ്യം ബജറ്റ് തിരഞ്ഞെടുക്കുക';

  @override
  String get earlyNoBudgetBody =>
      'ആപ്പ് ഒരിക്കലും സ്വന്തമായി തുക പറയില്ല. നിങ്ങളുടെ ബജറ്റിൽ നിന്ന് മാസം എത്ര മാറ്റിവെക്കണമെന്ന് കണക്കാക്കും.';

  @override
  String get earlyBudget => 'ബജറ്റ് തിരഞ്ഞെടുക്കുക';

  @override
  String get earlyChange => 'തുക മാറ്റുക';

  @override
  String earlySetAside(String amount, String month) {
    return '$month മാസത്തേക്ക് $amount മാറ്റിവെക്കുക';
  }

  @override
  String earlyDone(String month) {
    return '$month മാസത്തെ പങ്ക് മാറ്റിവെച്ചു.';
  }

  @override
  String get earlyOtherGoal => 'ഉള്ള ലക്ഷ്യം ഉപയോഗിക്കുക';

  @override
  String earlyGoalLess(String amount) {
    return 'ലക്ഷ്യം ഇപ്പോഴും $amount ആണ്';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'ഈ പരിപാടിക്ക് $amount വേണം.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'ഇത് $amount ആക്കുക';
  }

  @override
  String get earlySaved => 'ഇതുവരെ കരുതിയത്';

  @override
  String get monthFestivals => 'ഈ മാസത്തെ ആഘോഷങ്ങൾ';

  @override
  String monthFestivalsIn(String month) {
    return 'ആഘോഷങ്ങൾ: $month';
  }

  @override
  String get sectionFestivals => 'ആഘോഷങ്ങൾ';

  @override
  String get sectionFestivalsHint =>
      'നിങ്ങൾ പ്ലാൻ ചെയ്തതും അതിനായി മാറ്റിവെച്ചതും';

  @override
  String get festivalKept => 'മാറ്റിവെച്ചത്';

  @override
  String get festivalKeep => 'മാറ്റിവെക്കുക';

  @override
  String get festivalLikeLast => 'കഴിഞ്ഞ തവണ പോലെ?';

  @override
  String get festivalsKeptNote => 'ആഘോഷങ്ങൾക്കുള്ള പണം നേരത്തേ മാറ്റിവെച്ചു';

  @override
  String keepTitle(String name) {
    return 'മാറ്റിവെക്കുക: $name';
  }

  @override
  String get keepBody =>
      'ഇത് ഈ പരിപാടിയുടെ ലക്ഷ്യത്തിലേക്ക് പോകും, അതുകൊണ്ട് ഈ മാസം ചെലവാക്കാൻ ബാക്കിയുണ്ടാകില്ല.';

  @override
  String keepAmount(String amount) {
    return '$amount മാറ്റിവെക്കുക';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: ശരിയായ തീയതി $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: പ്രതീക്ഷിക്കുന്ന തീയതി $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'നിങ്ങൾ $date ആണ് പ്ലാൻ ചെയ്തത്. ശരിയായ ദിവസത്തേക്ക് മാറ്റണോ?';
  }

  @override
  String get festivalMoveDo => 'തീയതി മാറ്റുക';

  @override
  String get festivalMoveKeep => 'എന്റെ തീയതി മതി';

  @override
  String festivalMoved(String name, String date) {
    return '$name: ഇപ്പോൾ $date';
  }

  @override
  String get festivalDayKnown => 'ഈ ദിവസം പരിശോധിച്ച ആഘോഷ പട്ടികയിൽ നിന്നാണ്.';

  @override
  String get festivalDayExpected =>
      'ഈ ദിവസം പ്രതീക്ഷിക്കുന്നതാണ്, ഇതുവരെ പ്രഖ്യാപിച്ചിട്ടില്ല, അതിനാൽ മാറാം.';

  @override
  String festivalDayOpen(String date) {
    return 'ഇപ്പോൾ അറിയാവുന്നത് ഇത്രമാത്രം: $date. ഒരു ദിവസം വെച്ച് തുടങ്ങുക, പിന്നീട് മാറ്റാം.';
  }

  @override
  String get suggestFestivals => 'ആഘോഷങ്ങൾക്ക് സഹായം';

  @override
  String get suggestFestivalsHint =>
      'കഴിഞ്ഞ തവണത്തെ ചെലവ്, മാറ്റിവെക്കാനുള്ള പണം, ശരിയായ ദിവസം';

  @override
  String get festivalsOfTelugu => 'തെലുങ്ക്';

  @override
  String get festivalsOfTamil => 'തമിഴ്';

  @override
  String get festivalsOfKannada => 'കന്നഡ';

  @override
  String get festivalsOfMalayalam => 'മലയാളം';

  @override
  String get festivalsOfMarathi => 'മറാഠി';

  @override
  String get festivalsOfBengali => 'ബംഗാളി';

  @override
  String get festivalsOfHindi => 'ഹിന്ദി';

  @override
  String get festivalsOfSikh => 'സിഖ്';

  @override
  String get festivalsOfIslam => 'ഇസ്ലാം';

  @override
  String get festivalsOfChristian => 'ക്രിസ്ത്യൻ';

  @override
  String get festivalsOfBuddhist => 'ബുദ്ധമതം';

  @override
  String get festivalsOfJain => 'ജൈനമതം';

  @override
  String get festivalsOfIndia => 'ഇന്ത്യ മുഴുവൻ';

  @override
  String get festivalsOfWorld => 'ലോകം മുഴുവൻ';

  @override
  String get festivalUgadi => 'ഉഗാദി';

  @override
  String get festivalGudiPadwa => 'ഗുഡി പഡ്വ';

  @override
  String get festivalRamaNavami => 'രാമനവമി';

  @override
  String get festivalMahavirJayanti => 'മഹാവീർ ജയന്തി';

  @override
  String get festivalAkshayaTritiya => 'അക്ഷയ തൃതീയ';

  @override
  String get festivalBuddhaPurnima => 'ബുദ്ധ പൂർണിമ';

  @override
  String get festivalRathYatra => 'രഥയാത്ര';

  @override
  String get festivalBonalu => 'ബോനാലു';

  @override
  String get festivalVaralakshmiVratam => 'വരലക്ഷ്മി വ്രതം';

  @override
  String get festivalRakshaBandhan => 'രക്ഷാബന്ധൻ';

  @override
  String get festivalJanmashtami => 'ശ്രീകൃഷ്ണ ജയന്തി';

  @override
  String get festivalHartalikaTeej => 'ഹർതാലിക തീജ്';

  @override
  String get festivalGaneshChaturthi => 'വിനായക ചതുർത്ഥി';

  @override
  String get festivalBathukamma => 'ബതുകമ്മ';

  @override
  String get festivalNavratri => 'നവരാത്രി';

  @override
  String get festivalDurgaPuja => 'ദുർഗാ പൂജ';

  @override
  String get festivalDasara => 'ദസറ';

  @override
  String get festivalKarwaChauth => 'കർവാ ചൗത്ത്';

  @override
  String get festivalDiwali => 'ദീപാവലി';

  @override
  String get festivalBhaiDooj => 'ഭായ് ദൂജ്';

  @override
  String get festivalChhathPuja => 'ഛഠ് പൂജ';

  @override
  String get festivalGuruNanakJayanti => 'ഗുരു നാനാക്ക് ജയന്തി';

  @override
  String get festivalGuruGobindSinghJayanti => 'ഗുരു ഗോബിന്ദ് സിംഗ് ജയന്തി';

  @override
  String get festivalVasantPanchami => 'വസന്ത പഞ്ചമി';

  @override
  String get festivalMahaShivaratri => 'മഹാശിവരാത്രി';

  @override
  String get festivalHoli => 'ഹോളി';

  @override
  String get festivalSankranti => 'മകര സംക്രാന്തി';

  @override
  String get festivalPongal => 'പൊങ്കൽ';

  @override
  String get festivalTamilNewYear => 'തമിഴ് പുതുവർഷം';

  @override
  String get festivalVishu => 'വിഷു';

  @override
  String get festivalVaisakhi => 'വൈശാഖി';

  @override
  String get festivalPohelaBoishakh => 'പൊയ്‌ല ബൊയ്‌ശാഖ്';

  @override
  String get festivalOnam => 'ഓണം';

  @override
  String get festivalRamadan => 'റമദാൻ';

  @override
  String get festivalEidAlFitr => 'ചെറിയ പെരുന്നാൾ';

  @override
  String get festivalEidAlAdha => 'ബലി പെരുന്നാൾ';

  @override
  String get festivalAshura => 'മുഹറം';

  @override
  String get festivalMilad => 'നബിദിനം';

  @override
  String get festivalGoodFriday => 'ദുഃഖവെള്ളി';

  @override
  String get festivalEaster => 'ഈസ്റ്റർ';

  @override
  String get festivalLunarNewYear => 'ചൈനീസ് പുതുവർഷം';

  @override
  String get festivalHanukkah => 'ഹനുക്ക';

  @override
  String get festivalParsiNewYear => 'പാർസി പുതുവർഷം';

  @override
  String get festivalMothersDay => 'മാതൃദിനം';

  @override
  String get festivalFathersDay => 'പിതൃദിനം';

  @override
  String get festivalNewYear => 'പുതുവർഷം';

  @override
  String get festivalRepublicDay => 'റിപ്പബ്ലിക് ദിനം';

  @override
  String get festivalValentinesDay => 'വാലന്റൈൻസ് ഡേ';

  @override
  String get festivalWomensDay => 'വനിതാ ദിനം';

  @override
  String get festivalAmbedkarJayanti => 'അംബേദ്കർ ജയന്തി';

  @override
  String get festivalMaharashtraDay => 'മഹാരാഷ്ട്ര ദിനം';

  @override
  String get festivalTelanganaDay => 'തെലങ്കാന ദിനം';

  @override
  String get festivalIndependenceDay => 'സ്വാതന്ത്ര്യ ദിനം';

  @override
  String get festivalTeachersDay => 'അധ്യാപക ദിനം';

  @override
  String get festivalKannadaRajyotsava => 'കന്നഡ രാജ്യോത്സവം';

  @override
  String get festivalKeralaPiravi => 'കേരളപ്പിറവി';

  @override
  String get festivalChildrensDay => 'ശിശുദിനം';

  @override
  String get festivalChristmas => 'ക്രിസ്മസ്';

  @override
  String get festivalMedaramJatara => 'മേഡാരം ജാതര';

  @override
  String get festivalMahamaham => 'മഹാമഹം';

  @override
  String get festivalMahamastakabhisheka => 'മഹാമസ്തകാഭിഷേകം';

  @override
  String get festivalKumbhHaridwar => 'കുംഭമേള, ഹരിദ്വാർ';

  @override
  String get festivalKumbhNashik => 'കുംഭമേള, നാസിക്';

  @override
  String get festivalKumbhPrayagraj => 'കുംഭമേള, പ്രയാഗ്‌രാജ്';

  @override
  String get festivalKumbhUjjain => 'കുംഭമേള, ഉജ്ജയിൻ';

  @override
  String get festivalPushkaraluBhima => 'ഭീമ പുഷ്കരം';

  @override
  String get festivalPushkaraluGanga => 'ഗംഗ പുഷ്കരം';

  @override
  String get festivalPushkaraluGodavari => 'ഗോദാവരി പുഷ്കരം';

  @override
  String get festivalPushkaraluKaveri => 'കാവേരി പുഷ്കരം';

  @override
  String get festivalPushkaraluKrishna => 'കൃഷ്ണ പുഷ്കരം';

  @override
  String get festivalPushkaraluNarmada => 'നർമദ പുഷ്കരം';

  @override
  String get festivalPushkaraluPranahita => 'പ്രാണഹിത പുഷ്കരം';

  @override
  String get festivalPushkaraluPushkaravahini => 'പുഷ്കരവാഹിനി പുഷ്കരം';

  @override
  String get festivalPushkaraluSaraswati => 'സരസ്വതി പുഷ്കരം';

  @override
  String get festivalPushkaraluSindhu => 'സിന്ധു പുഷ്കരം';

  @override
  String get festivalPushkaraluTungabhadra => 'തുംഗഭദ്ര പുഷ്കരം';

  @override
  String get festivalPushkaraluYamuna => 'യമുന പുഷ്കരം';

  @override
  String liveOf(String budget) {
    return '$budget വരെ';
  }

  @override
  String get liveSpentWord => 'ചെലവായി';

  @override
  String liveOverBy(String amount) {
    return '$amount കൂടുതൽ';
  }

  @override
  String liveNext(String cost) {
    return 'അടുത്തത്: $cost';
  }

  @override
  String get liveDetails => 'അവസാന ചെലവുകൾ കാണിക്കുക';

  @override
  String get liveDetailsHint => 'പേരും തുകയും ചേർത്ത്, മൂന്നെണ്ണം വരെ';

  @override
  String get liveDetailsNextHint =>
      'പേരും തുകയും ചേർത്ത് മൂന്നെണ്ണം വരെ, അടുത്ത ചെലവും';

  @override
  String get liveWaitingRest => 'പുതിയ ചെലവുകൾ കൂടാതെ';

  @override
  String get widgetAdd => 'ചേർക്കുക';

  @override
  String get widgetTodayAbout => 'ഇന്ന് ഇനി എത്ര ചെലവാക്കാം';

  @override
  String get widgetBill => 'അടുത്ത ബിൽ';

  @override
  String get widgetBillAbout => 'അവിടെത്തന്നെ അടച്ചതായി രേഖപ്പെടുത്താം';

  @override
  String get widgetQuick => 'വേഗം ചേർക്കാം';

  @override
  String get widgetQuickAbout => 'പതിവായ നാലുതരം ചെലവുകൾ';

  @override
  String get widgetGoalsAbout => 'ഓരോ ലക്ഷ്യവും എവിടെവരെ എത്തി';

  @override
  String get widgetOccasion => 'ആഘോഷം അല്ലെങ്കിൽ ട്രിപ്പ്';

  @override
  String get widgetOccasionAbout => 'ബാക്കി ദിവസവും ബജറ്റും';

  @override
  String get widgetWeek => 'ഈ ആഴ്ച';

  @override
  String get widgetWeekAbout => 'ഏഴു ദിവസം, ചെറിയ ബാറുകളായി';

  @override
  String get widgetFestivals => 'ഈ മാസത്തെ ആഘോഷങ്ങൾ';

  @override
  String get widgetFestivalsAbout => 'തീയതിയും ബജറ്റും സഹിതം';

  @override
  String get widgetWhere => 'പണം എവിടെ പോയി';

  @override
  String get widgetWhereAbout => 'എന്തിനാണ് കൂടുതൽ ചെലവായത്';

  @override
  String widgetWhereIn(String month) {
    return 'പണം എവിടെ പോയി: $month';
  }

  @override
  String get widgetSplit => 'കൊടുക്കൽ വാങ്ങൽ';

  @override
  String get widgetSplitAbout => 'ആര് ആർക്കാണ് കൊടുക്കാനുള്ളത്';

  @override
  String get widgetLoan => 'ലോൺ';

  @override
  String get widgetLoanAbout => 'എത്ര ലോൺ ബാക്കിയുണ്ട്';

  @override
  String get widgetSlim => 'നേർത്ത ബാർ';

  @override
  String get widgetSlimAbout => 'ബാക്കി, നിറഞ്ഞ ഹോം സ്ക്രീനിന്';

  @override
  String get widgetTapToSee => 'കാണാൻ ടാപ്പ് ചെയ്യൂ';

  @override
  String widgetLeftOf(String amount) {
    return '$amount-ൽ ബാക്കി';
  }

  @override
  String get widgetOverToday => 'ഇന്ന് കൂടുതൽ ചെലവ്';

  @override
  String get widgetBillNone => 'അടയ്ക്കാൻ ബില്ലില്ല';

  @override
  String get widgetPaidAsk => 'അടച്ചോ?';

  @override
  String get widgetGotIt => 'കിട്ടി';

  @override
  String get widgetGotAsk => 'പണം കിട്ടിയോ?';

  @override
  String get widgetGaveAsk => 'പണം തിരികെ കൊടുത്തോ?';

  @override
  String get widgetWaits => 'Spendlight തുറക്കുമ്പോൾ ചേരും';

  @override
  String get widgetUncounted => 'പുതിയ ചെലവുകൾ കൂടാതെ';

  @override
  String get widgetGoalsNone => 'ഇതുവരെ ലക്ഷ്യമില്ല';

  @override
  String get widgetOccasionNone => 'ഇതുവരെ പ്ലാനൊന്നുമില്ല';

  @override
  String get widgetPlan => 'പ്ലാൻ ചെയ്യൂ';

  @override
  String get widgetSplitNone => 'ആർക്കും ബാക്കിയില്ല';

  @override
  String get widgetLoanNone => 'ലോണില്ല';

  @override
  String widgetLoanNext(String date) {
    return 'അടുത്ത തവണ: $date';
  }

  @override
  String get widgetWhich => 'ഏതാണ് കാണിക്കേണ്ടത്?';

  @override
  String get widgetNextOne => 'അടുത്തതായി വരുന്നത്';

  @override
  String get widgetNextOneHint => 'ഒന്ന് കഴിയുമ്പോൾ തനിയെ മാറും';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count കാര്യങ്ങൾ ചേർത്തു',
      one: '1 കാര്യം ചേർത്തു',
      zero: '0 കാര്യങ്ങൾ ചേർത്തു',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'ബാക്കപ്പ് ഓണാണ്';

  @override
  String get cloudNoneTitle => 'ഇവിടെ ഇതുവരെ ബാക്കപ്പ് ഇല്ല';

  @override
  String get cloudLooking => 'നിങ്ങളുടെ ബാക്കപ്പ് തിരയുന്നു';

  @override
  String get linkAsk => 'ഇത് Event Counter-ൽ കാണിക്കണോ?';

  @override
  String get linkAskBody =>
      'അപ്പോൾ അത് നിങ്ങളുടെ ഇവന്റിനൊപ്പം ബജറ്റും, ബിൽ, ലോൺ, ലക്ഷ്യം എന്നിവയുടെ ദിവസങ്ങളും കാണിക്കും. നിങ്ങളുടെ PIN ഇല്ലാതെയും കാണിക്കാം. ‘സെറ്റിംഗ്‌സ്’ എന്നതിൽ ഇത് മാറ്റാം.';

  @override
  String get linkAskAll => 'അതെ, തുകയോടെ';

  @override
  String get linkAskDates => 'പേരും ദിവസവും മാത്രം';

  @override
  String get linkAskNo => 'കാണിക്കേണ്ട';

  @override
  String get receiptWaits => 'കിട്ടി. ചേർക്കാൻ Spendlight തുറക്കൂ.';

  @override
  String get receiptFailed => 'പണമടയ്ക്കൽ നടന്നില്ല, അതിനാൽ ഒന്നും ചേർത്തില്ല.';

  @override
  String get receiptCameIn =>
      'ഇത് നിങ്ങൾക്ക് കിട്ടിയ പണമാണ്, അതിനാൽ ചേർത്തില്ല.';

  @override
  String get receiptUnclear => 'തുക ശരിയായി വായിക്കാനായില്ല';

  @override
  String get receiptUnclearBody => 'Spendlight തുറന്ന് നിങ്ങൾ തന്നെ എഴുതൂ.';

  @override
  String get receiptByCard =>
      'ക്രെഡിറ്റ് കാർഡിൽ അടച്ചത്. ഇത് കാർഡ് ബില്ലിൽ വരും, അതിനാൽ ചേർത്തില്ല.';

  @override
  String get receiptCount => 'എന്നാലും ചേർക്കൂ';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'ചേർത്തു';

  @override
  String get billOnce => 'ഒരു തവണ';

  @override
  String get billTimes => 'എത്ര തവണ';

  @override
  String billTimesCount(int count) {
    return '$count തവണ';
  }

  @override
  String get billTimesOpen => 'ഞാൻ നിർത്തുന്നതുവരെ';

  @override
  String get addPaid => 'അടച്ചത്';

  @override
  String get addPlanned => 'അടയ്ക്കാനുള്ളത്';

  @override
  String get planPayment => 'പേയ്‌മെന്റ് പ്ലാൻ ചെയ്യുക';

  @override
  String get paysBill => 'ബിൽ അടച്ചത്';

  @override
  String get paysBillWhich => 'ഇത് ഏത് ബില്ലാണ്?';

  @override
  String paysBillBody(String name) {
    return 'അപ്പോൾ അതിൽ ടിക്ക് വരും. അടുത്ത തവണ $name-ന്റെ രസീത് പങ്കിടുമ്പോൾ ഇത് തനിയെ നടക്കും.';
  }

  @override
  String get goalDelete => 'ഈ ലക്ഷ്യം ഇല്ലാതാക്കുക';

  @override
  String get goalDeleteBody =>
      'അബദ്ധത്തിൽ ഉണ്ടാക്കിയ ലക്ഷ്യത്തിന്. ഇതിന്റെ ചരിത്രവും പോകും, മാറ്റിവെച്ച പണം വന്ന മാസങ്ങളിലേക്ക് തിരികെ പോകും.';

  @override
  String goalDeleted(String name) {
    return '$name ഇല്ലാതാക്കി';
  }

  @override
  String get goalDeletePaid =>
      'ഈ ലക്ഷ്യത്തിൽ നിന്ന് എന്തോ അടച്ചിട്ടുണ്ട്, അതിനാൽ അവസാനിപ്പിക്കാനേ കഴിയൂ.';

  @override
  String get tabHome => 'ഹോം';

  @override
  String get tabComing => 'ഉടൻ';

  @override
  String paceUnder(String amount) {
    return 'പ്ലാനിനേക്കാൾ $amount കുറവ്';
  }

  @override
  String paceOver(String amount) {
    return 'പ്ലാനിനേക്കാൾ $amount കൂടുതൽ';
  }

  @override
  String get stillSpend => 'ഇനി എത്ര ചെലവാക്കാം';

  @override
  String amountOver(String amount) {
    return '$amount കൂടുതൽ';
  }

  @override
  String get friends => 'സുഹൃത്തുക്കൾ';

  @override
  String get friendsNone => 'സുഹൃത്തുക്കളുമായി ബിൽ പങ്കിടുക';

  @override
  String get friendsHint => 'ഡിന്നർ, യാത്ര, പെട്രോൾ, ആര് ആർക്ക് കൊടുക്കണം';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count പേയ്മെന്റുകൾ',
      one: '1 പേയ്മെന്റ്',
      zero: '0 പേയ്മെന്റുകൾ',
    );
    return 'അടുത്ത ശമ്പളത്തിന് മുമ്പ് $_temp0, ആകെ $amount';
  }

  @override
  String get comingNone => 'അടുത്ത ശമ്പളത്തിന് മുമ്പ് ഇനി ഒന്നും അടയ്ക്കാനില്ല';

  @override
  String get planPay => 'നിങ്ങളുടെ ശമ്പളം';

  @override
  String get planPayments => 'ബില്ലുകൾ';

  @override
  String get planLater => 'പിന്നത്തേക്ക്';

  @override
  String get planAllPlaced => 'ഓരോ രൂപയ്ക്കും ഇടമുണ്ട്';

  @override
  String planFree(String amount) {
    return '$amount-ന് ഇനിയും ഇടമായിട്ടില്ല';
  }

  @override
  String planTooMuch(String amount) {
    return 'ഉള്ളതിനേക്കാൾ $amount കൂടുതൽ പ്ലാൻ ചെയ്തു';
  }

  @override
  String planSoFar(String amount) {
    return 'ഇതുവരെ $amount ചെലവ്';
  }

  @override
  String get lineNewChoose => 'പുതിയ വാക്ക്: വിഭാഗം തിരഞ്ഞെടുക്കുക';

  @override
  String get notifications => 'നോട്ടിഫിക്കേഷനുകൾ';

  @override
  String get notificationsAllowed => 'ഈ ഫോണിൽ ഓൺ';

  @override
  String get notificationsBlocked => 'ഈ ഫോണിൽ ഓഫ്. ഓണാക്കാൻ ടാപ്പ് ചെയ്യുക.';

  @override
  String get receiptsSetting => 'പങ്കിട്ട രസീതുകൾ';

  @override
  String get receiptsSettingHint =>
      'പേയ്മെന്റ് സ്ക്രീൻഷോട്ട് Spendlight-ലേക്ക് പങ്കിടുക, എന്താണ് ചേർത്തതെന്ന് അത് പറയും';

  @override
  String linkPlanned(String name) {
    return '$name: പ്ലാൻ ചെയ്തു';
  }

  @override
  String get linkBack => 'Event Counter-ലേക്ക്';

  @override
  String get saveSoon => 'ഈ മാസം മാറ്റിവയ്ക്കാൻ';

  @override
  String saveBy(String date) {
    return '$date-നകം വേണം';
  }

  @override
  String get receiptKnown => 'ഇത് മുമ്പേ ചേർത്തതാണ്, ഒന്നും മാറിയില്ല.';

  @override
  String get addReceived => 'കിട്ടി';

  @override
  String get dueChoose => 'തിരഞ്ഞെടുക്കുക';

  @override
  String get incomeRepeats => 'എല്ലാ മാസവും';

  @override
  String get incomeRepeatsHint => 'മാസം തുടങ്ങുമ്പോൾ തനിയെ ചേരും';

  @override
  String get autoMonths => 'മാസങ്ങൾ തനിയെ തുടങ്ങട്ടെ';

  @override
  String get autoMonthsHint => 'കഴിഞ്ഞ മാസത്തെ ബില്ലുകളോടെ';

  @override
  String monthBegan(String month) {
    return '$month കഴിഞ്ഞ മാസത്തെ ബില്ലുകളോടെ തുടങ്ങി';
  }

  @override
  String get monthBeganHint => 'ഇപ്പോൾ വ്യത്യാസമുള്ള തുകകൾ മാറ്റുക.';

  @override
  String get monthBeganLook => 'ബില്ലുകൾ കാണുക';

  @override
  String get monthBeganOk => 'എല്ലാം ശരി';

  @override
  String oldBills(String month, String names) {
    return '$month മാസത്തിൽ ടിക്ക് ചെയ്യാത്തവ: $names';
  }

  @override
  String get oldBillsHint => 'ഇവ അടച്ചോ? EMI ടിക്ക് ചെയ്താലേ വായ്പ കുറയൂ.';

  @override
  String get oldBillsPaid => 'എല്ലാം അടച്ചു';

  @override
  String get oldBillsLook => 'ഇവ കാണുക';

  @override
  String get cardDueAsk => 'ഈ മാസത്തെ കുടിശ്ശിക നൽകുക';

  @override
  String get cardDue => 'ഈ മാസത്തെ കുടിശ്ശിക';

  @override
  String get cardDueWhole => 'കാർഡിലെ മുഴുവൻ കുടിശ്ശിക';

  @override
  String get cardDueTick =>
      'ഈ കാർഡ് ബില്ലിലുള്ളവ ടിക്ക് ചെയ്യുക. അവ നേരത്തേ കണക്കാക്കിയതിനാൽ കുറയ്ക്കും.';

  @override
  String cardDueCounts(String amount) {
    return 'ഈ ബില്ലായി $amount കണക്കാക്കും';
  }

  @override
  String get cardDueTooMuch => 'ടിക്ക് ചെയ്ത തുക കുടിശ്ശികയേക്കാൾ കൂടുതലാണ്.';

  @override
  String cardDueLast(String amount) {
    return 'കഴിഞ്ഞ മാസം: $amount';
  }

  @override
  String get categoryCare => 'വ്യക്തിഗത പരിചരണം';

  @override
  String incomeAgain(String name) {
    return '$name കഴിഞ്ഞ മാസവും വന്നിരുന്നു.';
  }

  @override
  String get incomeAgainYes => 'എല്ലാ മാസവും ചേർക്കുക';

  @override
  String get family => 'കുടുംബം';

  @override
  String get familyHint => 'പണം ആർക്കുവേണ്ടി ചെലവാകുന്നു';

  @override
  String get familyEmpty => 'നിങ്ങളുടെ കുടുംബത്തിൽ ആരൊക്കെയുണ്ട്?';

  @override
  String get familyEmptyBody =>
      'ഒരിക്കൽ ചേർക്കുക, ഓരോരുത്തർക്കും മാസം എത്ര ചെലവാകുന്നു എന്ന് കാണാം.';

  @override
  String get familyAdd => 'ഒരാളെ ചേർക്കുക';

  @override
  String familyRemoved(String name) {
    return '$name നീക്കി. അവർക്കുള്ളത് ഇപ്പോൾ എല്ലാവർക്കുമാണ്.';
  }

  @override
  String get everyone => 'എല്ലാവരും';

  @override
  String get forWhom => 'ഇത് ആർക്കുവേണ്ടിയാണ്?';

  @override
  String get insightsWhat => 'എന്തിന്';

  @override
  String get insightsWhom => 'ആർക്കുവേണ്ടി';

  @override
  String memberMonth(String name, String month) {
    return '$month മാസത്തിൽ $name: ആകെ';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month മാസത്തേക്കാൾ $amount കുറവ്';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month മാസത്തേക്കാൾ $amount കൂടുതൽ';
  }

  @override
  String memberNothing(String month) {
    return '$month മാസത്തിൽ ഇതുവരെ ഒന്നുമില്ല';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month തുടങ്ങാൻ $count കാര്യങ്ങൾ',
      one: '$month തുടങ്ങാൻ 1 കാര്യം',
      zero: '$month തുടങ്ങാൻ ഒന്നുമില്ല',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഈ മാസം $count ബില്ലുകൾ, $amount',
      one: 'ഈ മാസം 1 ബിൽ, $amount',
      zero: 'ഈ മാസം ബില്ലില്ല',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$month മാസത്തിൽ ടിക്ക് ചെയ്തില്ല';
  }

  @override
  String get startOldPaid => 'അടച്ചു';

  @override
  String startLeft(String amount) {
    return '$amount ബാക്കി';
  }

  @override
  String startOver(String amount) {
    return '$amount അധികം ചെലവ്';
  }

  @override
  String startFrom(String month) {
    return '$month മാസത്തിൽ നിന്ന്';
  }

  @override
  String startAdd(String month) {
    return '$month മാസത്തിൽ ചേർക്കുക';
  }

  @override
  String startTake(String month) {
    return '$month മാസത്തിൽ നിന്ന് കുറയ്ക്കുക';
  }

  @override
  String get startDue => 'ഈ മാസം എത്ര കുടിശ്ശിക?';

  @override
  String get startEnter => 'നൽകുക';

  @override
  String get setupMoney => 'വരുമാനം';

  @override
  String get setupPay => 'നിങ്ങളുടെ ശമ്പളം';

  @override
  String get setupMorePay => 'മറ്റൊരു ശമ്പളം';

  @override
  String get setupOwnBill => 'നിങ്ങളുടെ സ്വന്തം ബിൽ';

  @override
  String get lampIn => 'വന്നത്';

  @override
  String get lampOut => 'പോയത്, ബില്ലുകൾ ഉൾപ്പെടെ';

  @override
  String get overMore => 'വന്നതിനേക്കാൾ കൂടുതൽ പോയി';

  @override
  String get planUnsorted => 'കാർഡ് ബില്ലും പണവും';

  @override
  String countedTwicePaid(String amount) {
    return 'കാരണം $amount ബില്ലും അടച്ചതായി ഉണ്ട്, അതിനാൽ രണ്ടും കണക്കാക്കുന്നു.';
  }

  @override
  String get entryFor => 'ആർക്ക്';

  @override
  String entryBefore(String name) {
    return 'മുമ്പ്: $name';
  }

  @override
  String get entryChange => 'തുക മാറ്റുക';

  @override
  String get addAgainShort => 'വീണ്ടും ചേർക്കുക';
}
