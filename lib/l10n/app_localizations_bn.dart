// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class TextsBn extends Texts {
  TextsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'মাস';

  @override
  String get tabPlan => 'প্ল্যান';

  @override
  String get tabInsights => 'খরচ';

  @override
  String get settings => 'সেটিংস';

  @override
  String get insightsEmptyTitle => 'তুলনা করার মতো এখনও কিছু নেই';

  @override
  String get insightsEmptyBody =>
      'কিছু খরচ যোগ করলে এখানে দেখা যাবে টাকা কোথায় গেল।';

  @override
  String get theme => 'থিম';

  @override
  String get themeSystem => 'ফোনের মতো';

  @override
  String get themeLight => 'লাইট';

  @override
  String get themeDark => 'ডার্ক';

  @override
  String get themeBlack => 'পুরো কালো';

  @override
  String get privacyNote =>
      'আপনার ডেটা এই ফোনে এনক্রিপ্ট করা থাকে। Spendlight-এ কোনো বিজ্ঞাপন বা ট্র্যাকিং নেই।';

  @override
  String get recoveryTitle => 'আপনার ডেটা খোলা যায়নি';

  @override
  String get recoverySafe => 'ডেটা এখনও এই ফোনেই আছে, কিছুই বদলায়নি।';

  @override
  String get recoveryKeyUnavailable =>
      'যে চাবি দিয়ে ডেটা সুরক্ষিত থাকে, ফোন সেটা দেয়নি। এটা সাময়িক হতে পারে। আবার চেষ্টা করুন, বা আগে ফোন রিস্টার্ট করুন।';

  @override
  String get recoveryKeyMissing =>
      'যে চাবি দিয়ে ডেটা সুরক্ষিত থাকে, সেটা এই ফোনে নেই। নতুন ফোনে সরে এলেও এমন হয়।';

  @override
  String get recoveryDamaged => 'ফাইলটি হয়তো নষ্ট হয়ে গেছে।';

  @override
  String get recoveryNoRoom =>
      'ফোন Spendlight-কে সেভ করতে দেয়নি। সাধারণত স্টোরেজ ভরে গেলে এমন হয়। আপনার ডেটা ঠিক আছে। কিছু জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get recoveryNewer =>
      'এটি Spendlight-এর আরও নতুন ভার্সনে সেভ করা হয়েছিল। খুলতে হলে অ্যাপ আপডেট করুন।';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get readFailedTitle => 'এটি খোলা যায়নি';

  @override
  String get readFailedBody =>
      'আপনার ডেটা এখনও আছে। আবার চেষ্টা করুন, বা অ্যাপ বন্ধ করে আরেকবার খুলুন।';

  @override
  String get working => 'কাজ চলছে';

  @override
  String get startFresh => 'নতুন করে শুরু করুন';

  @override
  String get startFreshTitle => 'খালি অ্যাপ দিয়ে শুরু করবেন?';

  @override
  String get startFreshBody =>
      'আপনার পুরোনো ডেটা এই ফোনেই থাকবে, যদি পরে কখনও খোলা যায়। তবে অ্যাপে সেটা দেখা যাবে না।';

  @override
  String get cancel => 'বাতিল করুন';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get undo => 'আগের মতো করুন';

  @override
  String get save => 'সেভ করুন';

  @override
  String get delete => 'মুছুন';

  @override
  String get add => 'খরচ যোগ করুন';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String dateRange(String from, String to) {
    return '$from থেকে $to';
  }

  @override
  String get leftToSpend => 'খরচের জন্য হাতে আছে';

  @override
  String get overPlan => 'প্ল্যানের চেয়ে বেশি';

  @override
  String spentSoFar(String amount) {
    return 'এ পর্যন্ত খরচ $amount';
  }

  @override
  String get leftAtEnd => 'মাসের শেষে হাতে রইল';

  @override
  String get leftPlanned => 'এতটা হাতে থাকার কথা';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days দিন',
      zero: '$days দিন',
    );
    return 'দিনে $amount, $_temp0 ধরে';
  }

  @override
  String get perDayLast => 'আজ এই মাসের শেষ দিন';

  @override
  String get salaryNotIn => 'এখনও আসেনি';

  @override
  String get addSalaryHint =>
      'খরচের জন্য কত হাতে আছে দেখতে আপনার মাইনে যোগ করুন।';

  @override
  String get addSalary => 'মাইনে যোগ করুন';

  @override
  String get partFixed => 'বাঁধা খরচ';

  @override
  String get partSpent => 'খরচ';

  @override
  String beamFixed(String amount) {
    return 'বাঁধা খরচ $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'লক্ষ্য $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'খরচ $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'হাতে $amount';
  }

  @override
  String beamOver(String amount) {
    return 'বেশি $amount';
  }

  @override
  String get seeBreakdown => 'হিসাবটা কীভাবে হলো দেখুন';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get fixedNone => 'ভাড়া, EMI, ফি আর অন্য যেসব বিল বারবার আসে।';

  @override
  String get fixedAllPaid => 'সব মেটানো হয়েছে।';

  @override
  String toPay(String amount) {
    return '$amount মেটানো বাকি';
  }

  @override
  String get allBills => 'সব বিল';

  @override
  String get stillOpen => 'এখনও বাকি';

  @override
  String get payButton => 'মিটিয়েছি';

  @override
  String get dueThisMonth => 'এই মাসে';

  @override
  String get addBill => 'বিল যোগ করুন';

  @override
  String get editBill => 'বিল বদলান';

  @override
  String billsOpen(String month) {
    return '$month-এ মেটানো বাকি';
  }

  @override
  String billsAllPaid(String month) {
    return '$month-এর সব মেটানো হয়েছে';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month-এ মেটানোর কিছু নেই';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$whole-এর মধ্যে $paid মেটানো';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিল',
      zero: 'কোনো বিল নেই',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month: কোনো বিল নেই';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আরও $countটি মেটানো বাকি',
      zero: 'আর কিছু মেটানো বাকি নেই',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'মেটানো হয়েছে বলে চিহ্ন দিন: $name';
  }

  @override
  String dueOn(String date) {
    return 'শেষ তারিখ $date';
  }

  @override
  String get paid => 'মেটানো হয়েছে';

  @override
  String paidPlanned(String amount) {
    return 'মেটানো হয়েছে, প্ল্যান ছিল $amount';
  }

  @override
  String get skipped => 'এই মাসে বাদ';

  @override
  String get noDueDay => 'শেষ তারিখ নেই';

  @override
  String get billRepeat => 'কতদিন পর পর';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count সপ্তাহ পর পর',
      one: 'প্রতি সপ্তাহে',
      zero: 'প্রতি সপ্তাহে',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মাস পর পর',
      one: 'প্রতি মাসে',
      zero: 'প্রতি মাসে',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'প্রতি বছর';

  @override
  String get nextPayment => 'পরের পেমেন্ট';

  @override
  String get amountEach => 'প্রতিবার কত টাকা';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month মাসে $countটি পেমেন্ট, মোট $amount';
  }

  @override
  String billThen(String date) {
    return 'তার পরেরটি $date';
  }

  @override
  String billNotIn(String month) {
    return '$month মাসে দিতে হবে না। যে মাসে দিতে হবে, সেই মাসে দেখা যাবে।';
  }

  @override
  String get billOver => 'শেষ পেমেন্ট এই দিনের আগেই, তাই আর কিছু দিতে হবে না।';

  @override
  String paymentOf(String date) {
    return '$date তারিখের পেমেন্ট';
  }

  @override
  String get deletePayment => 'এই পেমেন্টটি মুছুন';

  @override
  String deletedPayment(String name, String date) {
    return '$name: $date তারিখেরটি মোছা হয়েছে';
  }

  @override
  String get endBill => 'এই বিল শেষ করুন';

  @override
  String billEnded(String name) {
    return '$name: শেষ হয়েছে';
  }

  @override
  String billsLater(String month) {
    return '$month মাসে নেই';
  }

  @override
  String billEach(String amount) {
    return 'প্রতিবার $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$countটির মধ্যে $paidটি মেটানো';
  }

  @override
  String billNext(String date) {
    return 'পরেরটি $date';
  }

  @override
  String billMore(String date, int count) {
    return '$date, আরও $countটি';
  }

  @override
  String billCopies(int count, String amount) {
    return '$countটি পেমেন্ট, মোট $amount';
  }

  @override
  String endedOthers(String names) {
    return 'শেষ হয়েছে: $names।';
  }

  @override
  String get statusOpen => 'মেটানো বাকি';

  @override
  String get statusPaid => 'মেটানো হয়েছে';

  @override
  String get statusSkipped => 'বাদ';

  @override
  String get spending => 'খরচ';

  @override
  String get spendingNone => 'এই মাসে কোনো খরচ যোগ করা হয়নি';

  @override
  String get spendingNoneHint => 'কিছু খরচ হলে যোগ করার বোতামে ট্যাপ করুন।';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get pickDate => 'তারিখ বাছুন';

  @override
  String get name => 'নাম';

  @override
  String get amount => 'টাকার অঙ্ক';

  @override
  String get actualAmount => 'যত টাকা দিয়েছেন';

  @override
  String get plannedAmount => 'ঠিক করা অঙ্ক';

  @override
  String get category => 'ক্যাটেগরি';

  @override
  String get dueDay => 'মাসের কত তারিখের মধ্যে';

  @override
  String get note => 'নোট';

  @override
  String amountInvalid(String example) {
    return 'টাকার অঙ্ক লিখুন, যেমন $example';
  }

  @override
  String get nameMissing => 'একটি নাম লিখুন';

  @override
  String get salaryTitle => 'মাসের মাইনে';

  @override
  String get salaryLabel => 'হাতে পাওয়া মাইনে';

  @override
  String fromThisMonth(String month) {
    return '$month থেকে শুরু করে';
  }

  @override
  String onlyThisMonth(String month) {
    return 'শুধু $month';
  }

  @override
  String get currency => 'কারেন্সি';

  @override
  String get currencyLocked => 'কোনো টাকার অঙ্ক লেখার পরে আর বদলানো যায় না';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount সেভ হয়েছে';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $amount সেভ হয়েছে, মাস $month';
  }

  @override
  String get deletedExpense => 'খরচ মোছা হয়েছে';

  @override
  String deletedFixed(String name) {
    return '$name: মোছা হয়েছে';
  }

  @override
  String get editExpense => 'খরচ বদলান';

  @override
  String saveAsPlanned(String cost) {
    return 'সেভ করতে ট্যাপ করুন, প্ল্যান অনুযায়ী: $cost';
  }

  @override
  String get chooseCategory => 'সেভ করতে ক্যাটেগরিতে ট্যাপ করুন';

  @override
  String get eraseDigit => 'শেষ সংখ্যাটি মুছুন';

  @override
  String goesToMonth(String month) {
    return 'এটি $month-এ সেভ হবে';
  }

  @override
  String deletePaidTitle(String name) {
    return '$name: আগেই মেটানো হয়েছে';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount আপনার খরচে থাকবে, নাকি পেমেন্টটিও সরাবেন?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'ব্যালেন্স মেলানোর হিসাবে $amount এর এই পেমেন্ট ধরা আছে, তাই এটি খরচ হিসেবে রাখা যাবে না। পেমেন্টটিও সরাবেন?';
  }

  @override
  String get deletePaidLoan =>
      'যেটাই বাছুন, এটি আর আপনার লোনে ধরা হবে না, তাই সেখানে শোধ করা বাকি আবার বেড়ে যাবে।';

  @override
  String get keepAsSpending => 'খরচ হিসেবে রাখুন';

  @override
  String get removePayment => 'পেমেন্টও সরান';

  @override
  String get breakdownTitle => 'হিসাবটা কীভাবে হলো';

  @override
  String get lineLent => 'ধার দেওয়া-নেওয়া';

  @override
  String get lineSalary => 'মাইনে';

  @override
  String get lineSalaryExpected => 'মাইনে, এখনও পাননি';

  @override
  String get lineExtra => 'বাড়তি আয়';

  @override
  String get lineFixedPaid => 'বিল, মেটানো হয়েছে';

  @override
  String get lineFixedOpen => 'বিল, মেটানো বাকি';

  @override
  String get lineGoals => 'লক্ষ্যের জন্য আলাদা রাখা';

  @override
  String get lineSpent => 'খরচ';

  @override
  String get change => 'বদলান';

  @override
  String get saveFailed =>
      'সেভ করা যায়নি। কিছুই বদলায়নি, তাই আবার চেষ্টা করতে পারেন।';

  @override
  String get categoryGroceries => 'মুদি ও বাজার';

  @override
  String get categoryEatingOut => 'বাইরে খাওয়া';

  @override
  String get categoryTransport => 'যাতায়াত';

  @override
  String get categoryShopping => 'কেনাকাটা';

  @override
  String get categoryHome => 'বাড়ি';

  @override
  String get categoryUtilities => 'বিদ্যুৎ, জল, গ্যাস';

  @override
  String get categoryHealth => 'স্বাস্থ্য';

  @override
  String get categoryFun => 'বিনোদন';

  @override
  String get categoryFamily => 'পরিবার';

  @override
  String get categoryGifts => 'উপহার';

  @override
  String get categoryLoans => 'লোন';

  @override
  String get categoryOther => 'অন্যান্য';

  @override
  String twoMonths(String first, String second) {
    return '$first ও $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month মাস গুছিয়ে নিন';
  }

  @override
  String setUpHint(String month) {
    return '$month মাসের বিল কপি করে দেখুন হাতে কত থাকে।';
  }

  @override
  String get startEmpty => 'ফাঁকা থেকে শুরু করুন';

  @override
  String newMonthTitle(String month) {
    return '$month মাস গুছিয়ে নিন';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month মাসে খরচের জন্য হাতে থাকবে';
  }

  @override
  String get shortAfterSetup => 'এই প্ল্যানে কম পড়বে';

  @override
  String get copyFrom => 'কোথা থেকে কপি করবেন';

  @override
  String copyFromMonth(String month) {
    return '$month মাস থেকে';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিল কপি হবে',
      zero: 'কপি করার কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return '$countটির মধ্যে $chosenটি বিল কপি হবে';
  }

  @override
  String get selectAll => 'সব চালু করুন';

  @override
  String get selectNone => 'সব বন্ধ করুন';

  @override
  String billsAlready(String month) {
    return '$month মাসে আগে থেকেই আছে';
  }

  @override
  String billsNew(String month) {
    return '$month মাসে নতুন';
  }

  @override
  String endedNote(String names, String amount) {
    return 'শেষ হয়েছে: $names। এতে মাসে $amount বাঁচছে।';
  }

  @override
  String useActual(String amount) {
    return '$amount নিন, যা আপনি দিয়েছেন';
  }

  @override
  String editAmountOf(String name) {
    return 'টাকার অঙ্ক বদলান: $name';
  }

  @override
  String startMonth(String month) {
    return '$month মাস শুরু করুন';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিল যোগ করুন',
      zero: 'যোগ করার কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month মাস তৈরি, সঙ্গে $countটি বিল',
      zero: '$month মাস তৈরি',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'অন্য মাস থেকে কপি করুন';

  @override
  String endedLeft(String month, String amount) {
    return '$month মাসের শেষে $amount হাতে রয়েছে';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month মাসে $amount বেশি খরচ হয়েছে';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month মাসের হিসাব বদলেছে, এখন শেষে $amount হাতে থাকছে';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month মাসের হিসাব বদলেছে, এখন $amount বেশি খরচ দেখাচ্ছে';
  }

  @override
  String carryLeft(String month) {
    return '$month মাসে নিয়ে আসুন';
  }

  @override
  String carryOver(String month) {
    return '$month মাসের টাকা থেকে বাদ দিন';
  }

  @override
  String get carryFresh => 'নতুন করে শুরু করুন';

  @override
  String get decide => 'ঠিক করুন';

  @override
  String get lineCarryLeft => 'গত মাস থেকে আনা';

  @override
  String get lineCarryOver => 'গত মাসে বেশি খরচ';

  @override
  String get salaryIsComing => 'এখনও না';

  @override
  String get salaryIsLate => 'দেরি';

  @override
  String get salaryStatus => 'আপনার মাইনে এসেছে?';

  @override
  String get salaryArrived => 'হ্যাঁ, এসেছে';

  @override
  String get salaryWaiting => 'এখনও না, তবে আসবে';

  @override
  String get salaryWaitingHint => 'খরচের জন্য হাতে থাকা টাকায় ধরা হয়েছে';

  @override
  String get salaryLate => 'আসতে দেরি হচ্ছে';

  @override
  String get salaryLateHint => 'না আসা পর্যন্ত হিসাবে ধরা হবে না';

  @override
  String get salaryNotCounted => 'দেরি হচ্ছে, হিসাবে ধরা হয়নি';

  @override
  String get salaryIsIn => 'এসে গেছে';

  @override
  String get salaryIsInLabel => 'আমার মাইনে এসে গেছে';

  @override
  String get addIncome => 'বাড়তি আয় যোগ করুন';

  @override
  String get editIncome => 'বাড়তি আয় বদলান';

  @override
  String get extraIncome => 'বাড়তি আয়';

  @override
  String get incomeLabel => 'কীসের টাকা?';

  @override
  String get monthStart => 'মাস শুরুর দিন';

  @override
  String monthStartDay(int day) {
    return '$day তারিখ';
  }

  @override
  String get monthStartLast => 'মাসের শেষ দিন';

  @override
  String get monthStartHint =>
      'মাইনের দিনটি বাছুন, তাহলে পরের মাইনে পর্যন্ত হাতে কত আছে দেখতে পাবেন।';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month চলবে $from থেকে $to পর্যন্ত। আগের মাসগুলো যেমন আছে তেমনই থাকবে।';
  }

  @override
  String get monthStartBlocked =>
      'আপনি পরের কোনো মাসে আগেই কিছু সেভ করেছেন, তাই শুরুর দিন এখন বদলানো যাবে না।';

  @override
  String get lastPayment => 'শেষ পেমেন্টের মাস';

  @override
  String get loansTitle => 'লোন';

  @override
  String get loanAdd => 'লোন যোগ করুন';

  @override
  String get loanEdit => 'লোন বদলান';

  @override
  String get loansHint =>
      'আর কত শোধ করা বাকি, কবে শেষ হবে, আর বাড়তি দিলে কত বাঁচবে, দেখে নিন।';

  @override
  String get loanGone => 'এই লোনটি আর এখানে নেই।';

  @override
  String get loanBankCounts =>
      'Spendlight শুধু আন্দাজ দেয়। ব্যাংক দিন ধরে হিসাব করতে পারে বা চার্জ নিতে পারে, তাই ব্যাংকের স্টেটমেন্টই আসল হিসাব।';

  @override
  String loanEndsAbout(String month) {
    return '$month নাগাদ শেষ হবে';
  }

  @override
  String get loanNeverEnds => 'এই EMI দিয়ে লোন কখনও শোধ হবে না';

  @override
  String loanNeverEndsBody(String amount) {
    return 'মাসে সুদই প্রায় $amount। EMI তার চেয়ে বেশি হতে হবে, নইলে লোন কখনও শেষ হবে না।';
  }

  @override
  String get loanTooFar => '100 বছরের বেশি লাগবে';

  @override
  String get loanTooFarBody =>
      'এই EMI দিয়ে লোন প্রায় কমেই না। EMI আর সুদের হার মিলিয়ে দেখুন।';

  @override
  String get loanNothingLeft => 'আর কিছু শোধ করা বাকি নেই';

  @override
  String loanPaidOffOn(String month) {
    return '$month-এ শোধ হয়েছে';
  }

  @override
  String get loanOwed => 'শোধ করা বাকি, আনুমানিক';

  @override
  String loanOwedUnpaid(String amount) {
    return 'এই হিসাবে তখনও $amount বাকি ছিল।';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'মোট $amount লোনের মধ্যে';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আরও $countটি EMI',
      zero: 'আর কোনো EMI নেই',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'আরও সুদ দিতে হবে, আনুমানিক';

  @override
  String loanRateShown(String rate) {
    return 'বছরে $rate% হারে';
  }

  @override
  String get loanNoInterest => 'সুদ ছাড়া';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'পরেরটি $date';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'পরেরটি $date। বিলে লেখা আছে $amount।';
  }

  @override
  String get loanChart => 'যত শোধ করা বাকি';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'এখন $amount, আর $month-এর পরে কিছু বাকি নেই';
  }

  @override
  String get loanChartNow => 'এখন যেমন';

  @override
  String get loanChartExtra => 'বাড়তি দিলে';

  @override
  String get loanFinish => 'শোধ হয়ে গেছে';

  @override
  String loanFinishTitle(String name) {
    return 'এই লোন কি শোধ হয়ে গেছে: $name?';
  }

  @override
  String get loanFinishBody =>
      'তাহলে এটি আপনার লোনের তালিকার শেষে চলে যাবে। ব্যাংক যখন জানাবে আর কিছু বাকি নেই, তখনই এটা করুন।';

  @override
  String loanFinishBill(String name) {
    return 'এই বিলটি আর নতুন মাসে কপি হবে না: $name।';
  }

  @override
  String get loanFinishGo => 'শোধ হয়ে গেছে';

  @override
  String loanFinished(String name) {
    return '$name: শোধ হয়ে গেছে';
  }

  @override
  String get loanReopen => 'এখনও শোধ হয়নি';

  @override
  String get loanNothingLeftBody =>
      'আপনার ব্যাংকও একই কথা বললে লোনটি শোধ হয়ে গেছে বলে চিহ্ন দিন।';

  @override
  String get loanRemove => 'লোন সরান';

  @override
  String loanRemoved(String name) {
    return '$name: সরানো হয়েছে। এর বিল আর খরচ থাকবে।';
  }

  @override
  String get loanBillEndTitle => 'লোনের সঙ্গে বিলও শেষ করবেন?';

  @override
  String loanBillEndNone(String name, String month) {
    return 'এই বিলের শেষ পেমেন্ট এখনও ঠিক করা নেই: $name। এই হিসাবে সেটা $month-এ।';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” বিলের শেষ পেমেন্ট এখন ঠিক করা আছে $now। এই হিসাবে সেটা $month-এ।';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month রাখুন';
  }

  @override
  String loanBillEndSet(String month) {
    return 'শেষ পেমেন্ট ঠিক করা হয়েছে: $month';
  }

  @override
  String get loanNoBillTitle => 'কোনো বিল থেকে এই লোন শোধ হচ্ছে না';

  @override
  String get loanNoBillBody =>
      'তাই আপনি EMI দিলেও এখানে লোন কমে না। শুধু বাড়তি পেমেন্ট আর সংশোধনে কমে।';

  @override
  String get loanChooseBill => 'একটি বিল বাছুন';

  @override
  String get loanWhatIf => 'বাড়তি টাকা দিলে কী হবে?';

  @override
  String get loanOnce => 'একবার, এখনই';

  @override
  String get loanMonthly => 'প্রতি মাসে';

  @override
  String get loanExtraAmount => 'বাড়তি কত টাকা';

  @override
  String get loanSooner => 'একই EMI';

  @override
  String get loanSmaller => 'একই শেষ মাস';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count মাস আগে শেষ',
      zero: 'একই সময়ে শেষ',
    );
    return '$_temp0, $month নাগাদ';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'তবুও $month নাগাদ শেষ হবে';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'সুদ প্রায় $amount কম';
  }

  @override
  String get loanSavedNoInterest => 'সুদ কমবে না';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI কমে প্রায় $amount হবে';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI প্রতি মাসে একটু করে কমবে, প্রথমে প্রায় $amount হবে';
  }

  @override
  String get loanAllPaid => 'এতে পুরো লোন শোধ হয়ে যাবে';

  @override
  String get loanWhatIfHint => 'শুধু হিসাব করে দেখার জন্য। কিছুই সেভ হয় না।';

  @override
  String get loanWhatIfBank =>
      'আগে ব্যাংকে জেনে নিন: কেউ কেউ চার্জ নেয়, আর কেউ কেউ নিজেরাই ঠিক করে দেয় EMI একই থাকবে নাকি শেষ মাস।';

  @override
  String get loanExtra => 'বাড়তি দিয়েছি';

  @override
  String get loanExtraBody =>
      'এটি লোন ক্যাটেগরিতে একবারই খরচ হিসেবে সেভ হয়, আর লোনের বাকি টাকা কমায়।';

  @override
  String get loanExtraSaved => 'বাড়তি পেমেন্ট সেভ হয়েছে';

  @override
  String loanOwedAfter(String amount) {
    return 'এর পরে শোধ করা বাকি থাকবে: প্রায় $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'এই হিসাবে বাকি আছে $amount, এটা তার চেয়ে বেশি।';
  }

  @override
  String get loanCorrect => 'বাকি টাকা ঠিক করুন';

  @override
  String get loanCorrectBody => 'ব্যাংকের স্টেটমেন্ট বা অ্যাপ থেকে দেখে লিখুন।';

  @override
  String get loanCorrected => 'বাকি টাকা ঠিক করা হয়েছে';

  @override
  String get loanBalance => 'শোধ করা বাকি';

  @override
  String get loanAsOf => 'কোন তারিখের হিসাব';

  @override
  String get loanAsOfHint => 'এই দিন পর্যন্ত সব EMI দেওয়া হয়ে গেছে ধরে।';

  @override
  String get loanAsOfOld =>
      'এই দিন পর্যন্ত সব EMI দেওয়া হয়ে গেছে ধরে। তার পরের EMI তখনই ধরা হবে, যখন Spendlight-এ তাদের বিল মেটানো হয়েছে বলে টিক দেওয়া হবে।';

  @override
  String get loanRate => 'বছরে সুদের হার';

  @override
  String get loanRateHint => 'নো-কস্ট EMI হলে 0';

  @override
  String loanRateInvalid(String example) {
    return 'সুদের হার লিখুন, যেমন $example';
  }

  @override
  String get loanRateChanged =>
      'ব্যাংক কি সুদের হার বদলেছে? তাহলে এখন কত বাকি সেটাও লিখুন, যাতে আগের মাসগুলোতে পুরোনো হার থাকে।';

  @override
  String get loanOriginal => 'শুরুতে কত নিয়েছিলেন';

  @override
  String get notNeeded => 'না লিখলেও চলে';

  @override
  String get loanBill => 'EMI-এর বিল';

  @override
  String get loanBillNew => 'নতুন বিল তৈরি করুন';

  @override
  String get loanBillNone => 'কোনো বিল নেই';

  @override
  String get loanBillHint =>
      'প্রতি মাসে মেটানো হয়েছে বলে টিক দিন, তাহলে লোন নিজে থেকেই কমবে।';

  @override
  String loanBillLater(String month) {
    return 'এর জন্য নতুন বিল তৈরি করতে আগে $month মাস গুছিয়ে নিন।';
  }

  @override
  String get loanBillMissing => 'কোন বিল দিয়ে এটি শোধ হয়, তা বাছুন।';

  @override
  String loanBillTwin(String name) {
    return 'আপনার আগে থেকেই এই বিলটি আছে: $name। এটি দিয়ে এই লোন শোধ হলে উপরে এটিই বাছুন, নইলে EMI দুবার ধরা হবে।';
  }

  @override
  String get loanBillTaken =>
      'এই বিল দিয়ে আগে থেকেই অন্য একটি লোন শোধ হচ্ছে। অন্য বিল বাছুন।';

  @override
  String get loanDueDay => 'মাসের কত তারিখে EMI';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, $month নাগাদ শেষ। সুদ প্রায় $amount।';
  }

  @override
  String loanPaidSince(String date) {
    return '$date থেকে শোধ হয়েছে';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: লোন কমেছে $amount, সুদ $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: সুদ $interest, দেওয়া হয়েছে তার চেয়ে কম';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: পুরো টাকাটাই লোন থেকে কমেছে';
  }

  @override
  String loanOfBill(String name) {
    return 'শোধ হচ্ছে এই লোন: $name';
  }

  @override
  String get loanForBill => 'দেখুন এই লোন কবে শেষ হবে';

  @override
  String get billPaysLoan =>
      'এই বিল দিয়ে একটি লোন শোধ হয়, তাই এটি প্রতি মাসে আসে।';

  @override
  String get noLastPayment => 'শেষ পেমেন্ট ঠিক করা নেই';

  @override
  String endedEven(String month) {
    return '$month মাসের হিসাব বদলেছে, এখন আর কিছু হাতে থাকছে না';
  }

  @override
  String carryNothing(String month) {
    return '$month মাসে কিছু আনবেন না';
  }

  @override
  String get choiceSaved => 'আপনার পছন্দ সেভ হয়েছে';

  @override
  String get salaryStatusSaved => 'মাইনের তথ্য সেভ হয়েছে';

  @override
  String markedUnpaid(String name) {
    return '$name: আবার মেটানো বাকি';
  }

  @override
  String get extraPayments => 'লম্বা মাসটিতে এগুলোও পড়ছে, তাই যোগ করা হবে:';

  @override
  String monthStartWait(String date) {
    return 'আগের একটি বদলের জন্য এই মাস এমনিতেই লম্বা। শুরুর দিন আবার বদলানো যাবে $date থেকে।';
  }

  @override
  String get monthStartLaterDays =>
      'এই মাসের নতুন শেষ দিনের পরের কোনো দিনে আগেই কিছু সেভ করা আছে, তাই শুরুর দিন এখন বদলানো যাবে না।';

  @override
  String get next => 'এগিয়ে যান';

  @override
  String get back => 'ফিরে যান';

  @override
  String get skip => 'বাদ দিন';

  @override
  String get done => 'হয়ে গেছে';

  @override
  String get lockTitle => 'আবার স্বাগত';

  @override
  String get lockNote => 'এই ফোনে সব সময় এনক্রিপ্ট করা';

  @override
  String get enterPin => 'আপনার PIN দিন';

  @override
  String get useBiometrics => 'ফিঙ্গারপ্রিন্ট বা ফেস ব্যবহার করুন';

  @override
  String get forgotPin => 'PIN ভুলে গেছেন?';

  @override
  String get pinWrong => 'PIN ভুল';

  @override
  String get unlockReason => 'Spendlight আনলক করুন';

  @override
  String get lockBrokenTitle => 'আপনার PIN রিসেট করতে হবে';

  @override
  String get lockBroken =>
      'ফোন আপনার PIN পড়তে পারেনি। নতুন PIN দিতে ফোনের নিজের স্ক্রিন লক ব্যবহার করুন। আপনার ডেটা নিরাপদ আছে।';

  @override
  String get useScreenLock => 'ফোনের স্ক্রিন লক ব্যবহার করুন';

  @override
  String get resetReason => 'ফোনটি যে আপনার তা দেখান, তারপর নতুন PIN বাছুন';

  @override
  String get noScreenLockTitle => 'PIN রিসেট করা যাচ্ছে না';

  @override
  String get noScreenLockBody =>
      'এই ফোনে স্ক্রিন লক নেই, তাই ফোনটি যে আপনার তা দেখানোর আর কোনো উপায় নেই। আপনি আবার চেষ্টা করতে পারেন, বা সব মুছে নতুন করে শুরু করতে পারেন।';

  @override
  String choosePin(int digits) {
    return '$digits সংখ্যার একটি PIN বাছুন';
  }

  @override
  String get repeatPin => 'আরেকবার দিন';

  @override
  String get pinsDiffer => 'দুটি PIN মেলেনি। আবার একটি বাছুন।';

  @override
  String get pinEasy => 'এই PIN সহজেই আন্দাজ করা যায়। অন্য একটি বাছুন।';

  @override
  String get appLock => 'অ্যাপ লক';

  @override
  String get lockOff => 'বন্ধ';

  @override
  String get lockOn => 'চালু';

  @override
  String get lockIsOn => 'Spendlight খুলতে আপনার PIN লাগবে';

  @override
  String get lockIsOff => 'এই ফোন যার হাতে, সে-ই Spendlight খুলতে পারবে';

  @override
  String get lockIntro =>
      'টাকার হিসাব দেখানোর আগে PIN চাইবে। লক থাকুক বা না থাকুক, আপনার ডেটা সব সময় এনক্রিপ্ট করা থাকে।';

  @override
  String get setPin => 'PIN সেট করুন';

  @override
  String get changePin => 'PIN বদলান';

  @override
  String get turnOffLock => 'অ্যাপ লক বন্ধ করুন';

  @override
  String get forgottenNote =>
      'PIN ভুলে গেলে এই ফোনের নিজের স্ক্রিন লক দিয়ে রিসেট করতে পারবেন।';

  @override
  String get noScreenLockNote =>
      'এই ফোনে স্ক্রিন লক নেই। PIN ভুলে গেলে সব মুছে ফেলা ছাড়া অ্যাপে ঢোকার আর কোনো উপায় থাকবে না।';

  @override
  String get biometricsToo => 'আপনার ফিঙ্গারপ্রিন্ট বা ফেস দিয়েও খুলবে।';

  @override
  String get biometricsHint => 'PIN-ও সব সময় কাজ করে';

  @override
  String get lockAfter => 'অ্যাপ ছাড়ার কতক্ষণ পরে লক হবে';

  @override
  String get lockNow => 'সঙ্গে সঙ্গে';

  @override
  String get lockMinute => '1 মিনিট';

  @override
  String get lockFive => '5 মিনিট';

  @override
  String get confirmTitle => 'এগিয়ে যেতে আপনার PIN দিন';

  @override
  String get hideAmounts => 'টাকার অঙ্ক লুকান';

  @override
  String get hideAmountsHint => 'টাকার অঙ্কের বদলে ফুটকি দেখায়';

  @override
  String get categories => 'ক্যাটেগরি';

  @override
  String get addCategory => 'ক্যাটেগরি যোগ করুন';

  @override
  String get editCategory => 'ক্যাটেগরি বদলান';

  @override
  String get need => 'প্রয়োজন';

  @override
  String get want => 'শখ';

  @override
  String get icon => 'আইকন';

  @override
  String get archive => 'আর্কাইভ করুন';

  @override
  String get unarchive => 'আবার ব্যবহার করুন';

  @override
  String get archived => 'আর্কাইভ করা';

  @override
  String get archivedNote =>
      'আর্কাইভ করা ক্যাটেগরিতে পুরোনো খরচ থেকে যায়, তবে নতুন খরচের জন্য আর দেখানো হয় না।';

  @override
  String get categoriesHint => 'খরচ যোগ করার সময় এই ক্রমেই দেখা যাবে।';

  @override
  String get lastCategory => 'অন্তত একটি ক্যাটেগরি চালু রাখুন।';

  @override
  String get moveUp => 'উপরে নিন';

  @override
  String get moveDown => 'নিচে নিন';

  @override
  String get deleteCategory => 'ক্যাটেগরি মুছুন';

  @override
  String deleteNamed(String name) {
    return 'মুছে ফেলবেন: $name?';
  }

  @override
  String get erase => 'সব কিছু মুছুন';

  @override
  String get eraseHint => 'এই ফোন থেকে সব ডেটা সরিয়ে দেয়';

  @override
  String get eraseBody =>
      'এতে এই ফোন থেকে সব টাকার অঙ্ক, খরচ, সেটিংস আর আপনার PIN মুছে যাবে। এটা আর ফেরানো যাবে না।';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'যা থেকে যাবে';

  @override
  String get eraseFailed => 'সব কিছু মোছা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get welcomeTitle => 'কত আছে, জেনে নিন';

  @override
  String get welcomeBody => 'আপনার মাইনে, বিল আর লক্ষ্য এক জায়গায়';

  @override
  String get welcomeNote => 'বিজ্ঞাপন নেই, ট্র্যাকিং নেই';

  @override
  String get setupSalaryTitle => 'মাসে হাতে কত টাকা পান?';

  @override
  String get setupSalaryBody => 'আন্দাজে লিখলেও চলবে।';

  @override
  String get setupBillsTitle => 'প্রতি মাসে কী কী দিতে হয়?';

  @override
  String get setupBillsBody =>
      'যেগুলো আপনার আছে তাতে ট্যাপ করে টাকার অঙ্ক লিখুন।';

  @override
  String get setupStart => 'শুরু করুন';

  @override
  String get notNow => 'এখন না';

  @override
  String get billRent => 'ভাড়া';

  @override
  String get billHomeLoan => 'হোম লোনের EMI';

  @override
  String get billElectricity => 'বিদ্যুৎ';

  @override
  String get billWater => 'জল';

  @override
  String get billInternet => 'ইন্টারনেট';

  @override
  String get billPhone => 'ফোন';

  @override
  String get billInsurance => 'ইনসিওরেন্স';

  @override
  String get billSchool => 'স্কুলের ফি';

  @override
  String get billFamily => 'বাড়িতে টাকা পাঠানো';

  @override
  String get billLoan => 'লোন বা EMI';

  @override
  String get billSubscriptions => 'সাবস্ক্রিপশন';

  @override
  String get billHelp => 'বাড়ির কাজের সহায়ক';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আর $count বার চেষ্টা করা যাবে, তারপর একটু অপেক্ষা করতে হবে',
      zero: 'আর চেষ্টা করা যাবে না, এবার একটু অপেক্ষা করতে হবে',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'অনেকবার চেষ্টা হয়েছে। অপেক্ষা করুন: $time।';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$totalটির মধ্যে $typedটি সংখ্যা দেওয়া হয়েছে';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খরচে এটি আছে। সেগুলো এখানে সরান:',
      one: '1টি খরচে এটি আছে। সেটি এখানে সরান:',
      zero: 'কোনো খরচে এটি নেই। এখানে সরান:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'নিশ্চিত করতে $word টাইপ করুন';
  }

  @override
  String setupStep(int step, int total) {
    return '$totalটির মধ্যে $step নম্বর ধাপ';
  }

  @override
  String leftSoFar(String amount) {
    return 'এ পর্যন্ত খরচের জন্য হাতে আছে $amount';
  }

  @override
  String get setupLeft => 'এ পর্যন্ত খরচের জন্য হাতে আছে';

  @override
  String get setupOver => 'আপনার মাইনের চেয়ে বেশি';

  @override
  String setupBillAmount(String name) {
    return 'টাকার অঙ্ক: $name';
  }

  @override
  String get categoryCash => 'ক্যাশ';

  @override
  String get categoryCardBill => 'কার্ডের বিল';

  @override
  String get notSorted => 'ক্যাটেগরি ঠিক করা হয়নি';

  @override
  String get moneyBack => 'টাকা ফেরত';

  @override
  String get moneyBackHint =>
      'রিফান্ড পেলে, বা কোনো বন্ধু নিজের ভাগ দিলে। এতে আপনার খরচ কমে, এটা কখনও আয় হিসেবে ধরা হয় না।';

  @override
  String moneyBackTooMuch(String amount) {
    return 'এই খরচের জন্য $amount-এর বেশি ফেরত আসতে পারে না।';
  }

  @override
  String cameBack(String amount) {
    return '$amount ফেরত এসেছে';
  }

  @override
  String get expenseTooSmall =>
      'এই খরচের জন্য আগেই এর চেয়ে বেশি টাকা ফেরত এসেছে।';

  @override
  String get deletedWithBack => 'খরচ আর তার ফেরত পাওয়া টাকা মোছা হয়েছে';

  @override
  String get cardTitle => 'কতটা আগেই যোগ করা আছে?';

  @override
  String get cardBody =>
      'কেনার সময় যা যোগ করেছেন, তা আগেই ধরা হয়েছে। শুধু বাকিটা যোগ হবে।';

  @override
  String get cardLogged => 'আগেই যোগ করা';

  @override
  String get cardNothing => 'যোগ করার কিছু নেই, কারণ সবটাই আগে যোগ করা আছে';

  @override
  String cashSaved(String amount) {
    return 'ক্যাশ $amount সেভ হয়েছে। এই টাকায় যা কিনবেন, তা আর আলাদা করে যোগ করবেন না।';
  }

  @override
  String get balanceTitle => 'এখন আপনার কাছে কত আছে?';

  @override
  String get balanceBody =>
      'ব্যাংক অ্যাকাউন্ট আর ক্যাশ মিলিয়ে ধরুন, সঞ্চয় বাদ দিয়ে। ক্যাশ ক্যাটেগরিতে যোগ করা টাকা ধরবেন না। কার্ডে যা বাকি আছে তা বাদ দিন, যদি না কার্ডের বিল এখানে আপনার বিলের মধ্যে থাকে।';

  @override
  String get balanceSalary => 'আমার মাইনে এসে গেছে';

  @override
  String get balanceBills => 'এগুলোর কোনোটা কি মেটানো হয়েছে?';

  @override
  String get balanceInHand => 'আপনার কাছে থাকা টাকা';

  @override
  String balanceMissing(String amount) {
    return '$amount কম আছে। এটা এমন খরচ হিসেবে ধরা হবে যা আপনি যোগ করেননি।';
  }

  @override
  String balanceExtra(String amount) {
    return 'যা থাকার কথা, তার চেয়ে $amount বেশি আছে। এটা আয় নয়, সংশোধন হিসেবে যোগ হবে।';
  }

  @override
  String get balanceExact => 'হিসাব একদম মিলে গেছে।';

  @override
  String get balanceSaved => 'ব্যালেন্স মেলানো হয়েছে';

  @override
  String get balanceRemove => 'ব্যালেন্স মেলানো সরান';

  @override
  String get balanceRemoved => 'ব্যালেন্স মেলানো সরানো হয়েছে';

  @override
  String get balanceDecideFirst =>
      'আগে এটা ঠিক করুন, কারণ এটা আপনার কাছে থাকা টাকারই অংশ।';

  @override
  String get balanceOffer => 'কয়েকটা খরচ যোগ করা হয়নি?';

  @override
  String get balanceOfferBody => 'এখন কত আছে লিখুন, বাকি হিসাব অ্যাপ করে দেবে।';

  @override
  String get dismiss => 'এখন না';

  @override
  String get checkBalance => 'আপনার কাছে থাকা টাকার সঙ্গে মেলান';

  @override
  String get lineUntracked => 'যে খরচ যোগ করেননি';

  @override
  String get lineAdjustment => 'ব্যালেন্স মেলানোর সংশোধন';

  @override
  String paidWhenTitle(String name) {
    return 'এটি কবে মিটিয়েছেন: $name?';
  }

  @override
  String paidWhenBody(String date) {
    return 'আপনি $date তারিখে ব্যালেন্স মিলিয়েছেন। তার আগে মিটিয়ে থাকলে টাকাটা আগেই ধরা হয়ে গেছে।';
  }

  @override
  String get paidBefore => 'মেলানোর আগে';

  @override
  String get paidAfter => 'তার পরে';

  @override
  String get files => 'ব্যাকআপ ও ফাইল';

  @override
  String get filesHint => 'সেভ, রিস্টোর, ইমপোর্ট ও এক্সপোর্ট';

  @override
  String get fileSaved => 'ফাইল সেভ হয়েছে';

  @override
  String get fileFailed => 'কাজটা হয়নি। কিছুই বদলায়নি।';

  @override
  String get backupFile => 'ব্যাকআপ ফাইল';

  @override
  String get backupFileBody =>
      'এতে সব কিছু থাকে, আপনার বাছা পাসওয়ার্ড দিয়ে এনক্রিপ্ট করা। যেখানে খুশি রাখতে পারেন।';

  @override
  String get backupSave => 'ব্যাকআপ ফাইল সেভ করুন';

  @override
  String get backupOpen => 'ফাইল পরীক্ষা বা রিস্টোর করুন';

  @override
  String get backupRestore => 'ব্যাকআপ রিস্টোর করুন';

  @override
  String get backupSaved =>
      'ব্যাকআপ সেভ হয়েছে। এটি খোলে কিনা দেখে নিতে “ফাইল পরীক্ষা বা রিস্টোর করুন” ব্যবহার করুন।';

  @override
  String get backupPasswordBody =>
      'এই ফাইলের জন্য একটি পাসওয়ার্ড বাছুন। এটি কেউ ফিরিয়ে দিতে পারবে না, তাই পাসওয়ার্ড হারালে ব্যাকআপটিও হারাবেন।';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get passwordHint =>
      'একে অন্যের সঙ্গে মিল নেই এমন কয়েকটা শব্দ সবচেয়ে ভালো';

  @override
  String get passwordRepeat => 'পাসওয়ার্ড আরেকবার';

  @override
  String get passwordDiffers => 'দুটি পাসওয়ার্ড মেলেনি';

  @override
  String get passwordShow => 'পাসওয়ার্ড দেখান';

  @override
  String get passwordHide => 'পাসওয়ার্ড লুকান';

  @override
  String get encrypting => 'এনক্রিপ্ট হচ্ছে…';

  @override
  String get opening => 'খোলা হচ্ছে…';

  @override
  String get restore => 'রিস্টোর করুন';

  @override
  String get restorePick => 'ফাইল বাছুন';

  @override
  String get restorePickOther => 'অন্য ফাইল বাছুন';

  @override
  String get restorePickBody =>
      'Spendlight-এ তৈরি একটি ব্যাকআপ ফাইল বাছুন। কিছু বদলানোর আগে তাতে কী আছে দেখতে পাবেন।';

  @override
  String get restoreLookFirst => 'কিছু বদলানোর আগে তাতে কী আছে দেখতে পাবেন।';

  @override
  String get restoreStepFile => 'ব্যাকআপ ফাইল';

  @override
  String get restoreStepPassword => 'তার পাসওয়ার্ড';

  @override
  String get restoreStepLook => 'কী আছে দেখুন';

  @override
  String get restoreOpen => 'খুলুন';

  @override
  String get restoreWrongPassword =>
      'এই পাসওয়ার্ডে ফাইলটি খুলছে না। পাসওয়ার্ড ঠিক আছে বলে নিশ্চিত হলে, ফাইলটিই নষ্ট হয়ে গেছে।';

  @override
  String get restoreNewer =>
      'এই ব্যাকআপ Spendlight-এর আরও নতুন ভার্সনে তৈরি। আগে অ্যাপ আপডেট করুন।';

  @override
  String get restoreNotOurs => 'এটি Spendlight-এর সম্পূর্ণ ব্যাকআপ নয়।';

  @override
  String get restoreFailed => 'ব্যাকআপ রিস্টোর করা যায়নি। কিছুই বদলায়নি।';

  @override
  String get restoreFound => 'এই ব্যাকআপে';

  @override
  String get restoreHere => 'এখন এই ফোনে';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি লোন',
      one: '1টি লোন',
      zero: 'কোনো লোন নেই',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“ধার দেওয়া-নেওয়া”-তে $count জন',
      one: '“ধার দেওয়া-নেওয়া”-তে 1 জন',
      zero: '“ধার দেওয়া-নেওয়া”-তে কেউ নেই',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি অনুষ্ঠান',
      one: '1টি অনুষ্ঠান',
      zero: 'কোনো অনুষ্ঠান নেই',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'রিস্টোর করলে এই ফোনে যা আছে তার জায়গায় ব্যাকআপের ডেটা বসবে। 30 দিন পর্যন্ত আগের অবস্থায় ফেরা যাবে।';

  @override
  String get restoreDone => 'ব্যাকআপ রিস্টোর হয়েছে';

  @override
  String get restoreUndo => 'রিস্টোরের আগের অবস্থায় ফিরুন';

  @override
  String get restoreUndoBody =>
      'এতে আগে এই ফোনে যা ছিল তা ফিরে আসবে। রিস্টোর করার পরে যা কিছু লিখেছেন, তা হারিয়ে যাবে।';

  @override
  String get restoreUndone => 'রিস্টোরের আগের অবস্থায় ফেরা হয়েছে';

  @override
  String get csv => 'স্প্রেডশিট ফাইল (CSV)';

  @override
  String get csvBody =>
      'অন্য প্রোগ্রামে ব্যবহারের জন্য। এতে থাকে আপনার মাস, বিল, খরচ ও আয়, লক্ষ্য, লোন, অনুষ্ঠান আর ধার দেওয়া-নেওয়ার টাকা। তবে লিমিট, থিম আর ব্যবহার না করা ক্যাটেগরি থাকে না।';

  @override
  String get csvExport => 'CSV হিসেবে এক্সপোর্ট করুন';

  @override
  String get csvImport => 'CSV ফাইল ইমপোর্ট করুন';

  @override
  String get csvWarning =>
      'এই ফাইল এনক্রিপ্ট করা নয়। যার হাতে পড়বে, সে-ই পড়তে পারবে।';

  @override
  String get importPickBody =>
      'Spendlight, ব্যাংক বা অন্য কোনো অ্যাপ থেকে এক্সপোর্ট করা ফাইল বাছুন।';

  @override
  String get importStepFile => 'ফাইল';

  @override
  String get importStepColumns => 'কোন কলামে কী আছে';

  @override
  String get importStepCheck => 'দেখে নিন, তারপর ইমপোর্ট করুন';

  @override
  String get importNew => 'ইমপোর্ট হবে';

  @override
  String get importHere => 'আগেই আছে';

  @override
  String get importBad => 'পড়া যায়নি';

  @override
  String get importFirst => 'প্রথম কয়েকটি এন্ট্রি';

  @override
  String get importNow => 'ইমপোর্ট করুন';

  @override
  String get importOwn =>
      'এই ফাইল Spendlight থেকে এক্সপোর্ট করা। যা আগেই এখানে আছে, তা যেমন আছে তেমনই থাকবে।';

  @override
  String get importColumns => 'কোন কলামে কী আছে?';

  @override
  String get importNone => 'এই ফাইলে নেই';

  @override
  String get importDate => 'তারিখ';

  @override
  String get importOrder => 'তারিখ যেভাবে লেখা';

  @override
  String get importDayFirst => 'দিন, মাস, বছর';

  @override
  String get importMonthFirst => 'মাস, দিন, বছর';

  @override
  String get importYearFirst => 'বছর, মাস, দিন';

  @override
  String get importSpent => 'খরচের টাকা যেভাবে লেখা';

  @override
  String get importNegative => 'মাইনাস দিয়ে';

  @override
  String get importPositive => 'মাইনাস ছাড়া';

  @override
  String get importAll => 'এই ফাইলের সবই খরচ';

  @override
  String get importDecimal => 'টাকার অঙ্ক যেমন দেখতে';

  @override
  String get importHeader => 'প্রথম লাইনে কলামের নাম আছে';

  @override
  String get importNeeds => 'এগিয়ে যেতে তারিখ আর টাকার অঙ্কের কলাম বাছুন।';

  @override
  String get importUnreadable => 'ফাইলটি CSV হিসেবে পড়া যায়নি।';

  @override
  String get importTooLarge => 'ফাইলটি খুব বড়।';

  @override
  String get importBrokenOff =>
      'ইমপোর্ট মাঝপথে থেমে গেছে, কিছুই যোগ হয়নি। আবার চেষ্টা করুন।';

  @override
  String get importOtherMonths =>
      'এই ফাইলে মাস শুরু হয় অন্য দিনে, এখানকার মতো নয়। আগে একই শুরুর দিন ঠিক করুন, বা তার বদলে একটি ব্যাকআপ ফাইল রিস্টোর করুন।';

  @override
  String restoreSaved(String date) {
    return 'সেভ হয়েছে: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$monthsটি মাস',
      zero: '$monthsটি মাস',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entriesটি খরচ',
      zero: '$entriesটি খরচ',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'কলাম $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return '$validটি ইমপোর্ট হবে, $duplicatesটি আগেই আছে, $rejectedটি পড়া যায়নি';
  }

  @override
  String importBadDate(int line) {
    return 'লাইন $line: তারিখ পড়া যায়নি';
  }

  @override
  String importBadAmount(int line) {
    return 'লাইন $line: টাকার অঙ্ক পড়া যায়নি';
  }

  @override
  String importNoAmount(int line) {
    return 'লাইন $line: এই কলামে টাকার অঙ্ক নেই';
  }

  @override
  String importMoreRejected(int count) {
    return 'আরও $countটি';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি ইমপোর্ট করুন',
      zero: 'ইমপোর্ট করার কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি এন্ট্রি ইমপোর্ট হয়েছে',
      zero: 'কোনো এন্ট্রি ইমপোর্ট হয়নি',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$addedটি যোগ হয়েছে, $skippedটি আগেই এখানে ছিল';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'এই ফাইলের কারেন্সি $currency, এখানে অন্য কারেন্সি ব্যবহার হয়।';
  }

  @override
  String importBadLine(int line) {
    return 'এই ফাইলের $line নম্বর লাইন পড়া যায়নি। কিছুই ইমপোর্ট হয়নি।';
  }

  @override
  String balanceBillsBefore(String month) {
    return 'আর $month মাসের এগুলো?';
  }

  @override
  String get balanceFinished =>
      'এই মাস শেষ হয়ে গেছে, তাই এর ব্যালেন্স আর মেলানো যাবে না।';

  @override
  String get salaryWhenTitle => 'আপনার মাইনে কবে এসেছে?';

  @override
  String salaryWhenBody(String date) {
    return 'আপনি $date তারিখে ব্যালেন্স মিলিয়েছেন। টাকাটা তখনই এসে গিয়ে থাকলে আগেই ধরা হয়ে গেছে।';
  }

  @override
  String get arrivedBefore => 'মেলানোর আগে';

  @override
  String get arrivedAfter => 'তার পরে';

  @override
  String get spentWhenTitle => 'ব্যালেন্স মেলানোর আগে এই খরচ করেছিলেন?';

  @override
  String get spentWhenBody =>
      'মেলানোর সময় টাকা কম ছিল। এই খরচ তার মধ্যে থাকলে আগেই ধরা হয়ে গেছে।';

  @override
  String get gaveWhenTitle => 'ব্যালেন্স মেলানোর আগে এই টাকা দিয়েছিলেন?';

  @override
  String get movedWhenTitle => 'ব্যালেন্স মেলানোর আগে এই টাকা সরিয়েছিলেন?';

  @override
  String get cameWhenTitle => 'ব্যালেন্স মেলানোর আগে এই টাকা এসেছিল?';

  @override
  String get cameWhenBody =>
      'মেলানোর সময় যা থাকার কথা, তার চেয়ে টাকা বেশি ছিল। এই টাকা তার মধ্যে থাকলে আগেই ধরা হয়ে গেছে।';

  @override
  String get spentBefore => 'হ্যাঁ, আগে';

  @override
  String get spentAfter => 'না, পরে';

  @override
  String get cardBillHint =>
      'শুধু সেটুকু লিখুন যা কেনার সময় যোগ করেন না। যোগ করা কেনাকাটা আগেই ধরা হয়েছে।';

  @override
  String get undoFailed => 'আগের মতো করা যায়নি।';

  @override
  String get goalNeed => 'প্রয়োজন';

  @override
  String get goalWant => 'শখ';

  @override
  String get goalGift => 'উপহার';

  @override
  String get goalTrip => 'বেড়ানো';

  @override
  String get goalEmergency => 'এমার্জেন্সি ফান্ড';

  @override
  String get goalYearly => 'বছরের খরচ';

  @override
  String get goalFinished => 'শেষ হয়েছে';

  @override
  String get goalPaused => 'থামানো আছে';

  @override
  String get goalReached => 'পুরো টাকা জমে গেছে';

  @override
  String get goalReachedHow => 'খরচ করার সময় “লক্ষ্য থেকে দিন” বাছুন।';

  @override
  String get goalNoPlan => 'এখনও কোনো তারিখ বা মাসের অঙ্ক নেই';

  @override
  String goalNoMoney(String amount) {
    return 'মাসে $amount লাগবে, কিন্তু এর জন্য এখনও কোনো টাকা ঠিক করা হয়নি';
  }

  @override
  String goalReadyIn(String month) {
    return '$month-এ পূরণ হবে';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month-এ পূরণ হবে, কিন্তু আপনার দরকার $date তারিখের মধ্যে';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month-এ পূরণ হবে, দেরি হয়ে যাবে';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$total-এর মধ্যে $amount';
  }

  @override
  String goalShare(String amount) {
    return 'এই মাসে $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'এই মাসে $amount, কিন্তু লাগবে $needed';
  }

  @override
  String get goalAdd => 'লক্ষ্য যোগ করুন';

  @override
  String get goalEdit => 'লক্ষ্য বদলান';

  @override
  String get moveTop => 'সবার উপরে নিন';

  @override
  String get moveBottom => 'সবার নিচে নিন';

  @override
  String get goalsReordered => 'ক্রম বদলানো হয়েছে';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'শেষ হওয়া $countটি লক্ষ্য',
      zero: 'শেষ হওয়া কোনো লক্ষ্য নেই',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'মাসের টাকা এই পর্যন্তই কুলোয়: $name';
  }

  @override
  String get goalsEmpty => 'কীসের জন্য টাকা জমাচ্ছেন?';

  @override
  String get goalsEmptyBody =>
      'বেড়াতে যাওয়া, উপহার, বা অসময়ের জন্য। সবচেয়ে জরুরি লক্ষ্যটি উপরে রাখুন, মাসের টাকা সেই ক্রমেই ভাগ হবে।';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month মাসে খরচের জন্য হাতে থাকবে $amount';
  }

  @override
  String goalsAllSet(String amount) {
    return 'এই মাসে $amount আলাদা রাখা হয়েছে';
  }

  @override
  String get goalThisMonth => 'এই মাসে';

  @override
  String get goalThisMonthDone => 'আলাদা রাখা';

  @override
  String goalNeedsNow(String amount) {
    return 'লাগবে $amount';
  }

  @override
  String get goalsTitle => 'লক্ষ্য';

  @override
  String get goalsAmountNone => 'প্রতি মাসে লক্ষ্যের জন্য কত রাখবেন ঠিক করুন।';

  @override
  String get goalsAmountChoose => 'টাকার অঙ্ক বাছুন';

  @override
  String get goalsAmountTitle => 'প্রতি মাসে লক্ষ্যের জন্য';

  @override
  String get goalsAmountBody =>
      'এটা একটা প্ল্যান। আপনি জানালে তবেই টাকা আলাদা রাখা বলে ধরা হয়।';

  @override
  String get goalsAmountLabel => 'মাসে কত টাকা';

  @override
  String get paceGentle => 'আস্তে আস্তে';

  @override
  String get paceSteady => 'মাঝারি';

  @override
  String get paceStrong => 'জোর কদমে';

  @override
  String get paceNote => 'বিলের পরে যা থাকে তার 10%, 20% বা 35%।';

  @override
  String setAsideAmount(String amount) {
    return '$amount আলাদা রাখুন';
  }

  @override
  String get setAsideTitle => 'লক্ষ্যের জন্য আলাদা রাখুন';

  @override
  String goalsWaiting(String amount) {
    return 'লক্ষ্যের জন্য $amount আলাদা রাখুন';
  }

  @override
  String get occasionsTitle => 'উৎসব ও অনুষ্ঠান';

  @override
  String get occasionAdd => 'অনুষ্ঠান যোগ করুন';

  @override
  String get occasionEdit => 'অনুষ্ঠান বদলান';

  @override
  String get occasionsEmpty => 'উৎসব বা বিয়ের প্ল্যান করুন';

  @override
  String get occasionsEmptyBody => 'একটাই বাজেট, সঙ্গে তার নিজের খরচের তালিকা।';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'শেষ হওয়া $countটি অনুষ্ঠান',
      zero: 'শেষ হওয়া কোনো অনুষ্ঠান নেই',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'এই অনুষ্ঠানটি আর এখানে নেই।';

  @override
  String get occasionDiwali => 'দীপাবলি';

  @override
  String get occasionEid => 'ঈদ';

  @override
  String get occasionChristmas => 'বড়দিন';

  @override
  String get occasionDurgaPuja => 'দুর্গাপুজো';

  @override
  String get occasionOnam => 'ওনাম';

  @override
  String get occasionPongal => 'পোঙ্গল';

  @override
  String get occasionWedding => 'বিয়ে';

  @override
  String get occasionHousewarming => 'গৃহপ্রবেশ';

  @override
  String get occasionBirthday => 'জন্মদিন';

  @override
  String get occasionTrip => 'বেড়ানো';

  @override
  String get occasionOther => 'অন্য কিছু';

  @override
  String get occasionWhat => 'কীসের অনুষ্ঠান?';

  @override
  String get occasionBudget => 'বাজেট';

  @override
  String get occasionBudgetHidden =>
      'টাকার অঙ্ক লুকানো থাকলে গতবারের বাজেট সঙ্গে আসে না।';

  @override
  String get occasionStart => 'প্রথম দিন';

  @override
  String get occasionStartMissing => 'শুরুর দিনটি বাছুন।';

  @override
  String get occasionEnd => 'শেষ দিন';

  @override
  String get occasionCostsPick => 'শুরুতে যে খাতগুলো থাকবে';

  @override
  String get occasionCostsPickHint =>
      'কোনোটা বাদ দিতে তাতে ট্যাপ করুন। পরে নিজের খাত যোগ করতে পারবেন, টাকার অঙ্কও।';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খাত সঙ্গে আসছে, গতবার যেমন প্ল্যান করেছিলেন।',
      zero: 'গতবার থেকে কোনো খাত আসছে না।',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'নাম একই রাখলে পাশে দেখতে পাবেন গতবার আসলে কত দিয়েছিলেন।';

  @override
  String get occasionDateMoves =>
      'অনেক উৎসব প্রতি বছর আলাদা দিনে পড়ে, তাই তারিখটা দেখে নিন।';

  @override
  String get occasionOnlyGroups =>
      'এটা শুধু আপনার খরচগুলোকে একসঙ্গে দেখায়। এতে এই মাসে হাতে থাকা টাকা কখনও বদলায় না।';

  @override
  String get costClothes => 'জামাকাপড়';

  @override
  String get costSweets => 'মিষ্টি ও নোনতা';

  @override
  String get costGifts => 'উপহার';

  @override
  String get costLights => 'আলো ও সাজসজ্জা';

  @override
  String get costDecorations => 'সাজসজ্জা';

  @override
  String get costFlowers => 'ফুল';

  @override
  String get costPujaItems => 'পুজোর জিনিস';

  @override
  String get costCrackers => 'বাজি';

  @override
  String get costCleaning => 'পরিষ্কার ও রং করা';

  @override
  String get costHelpers => 'বাড়ির কাজের সহায়কদের উপহার';

  @override
  String get costTravel => 'যাতায়াত';

  @override
  String get costFeast => 'উৎসবের খাওয়াদাওয়া';

  @override
  String get costEidi => 'ঈদি';

  @override
  String get costCharity => 'দান';

  @override
  String get costTree => 'ক্রিসমাস ট্রি ও সাজসজ্জা';

  @override
  String get costCake => 'কেক';

  @override
  String get costPandal => 'পুজোর চাঁদা';

  @override
  String get costEatingOut => 'বাইরে খাওয়া';

  @override
  String get costPotAndRice => 'হাঁড়ি, চাল ও আখ';

  @override
  String get costHall => 'হল ভাড়া';

  @override
  String get costCatering => 'খাবার ও কেটারিং';

  @override
  String get costJewellery => 'গয়না';

  @override
  String get costPhotos => 'ফটো ও ভিডিও';

  @override
  String get costInvitations => 'নিমন্ত্রণপত্র';

  @override
  String get costPriest => 'পুরোহিত ও আচার-অনুষ্ঠান';

  @override
  String get costMusic => 'গানবাজনা';

  @override
  String get costMakeUp => 'মেকআপ ও মেহেন্দি';

  @override
  String get costGuestStay => 'অতিথিদের থাকা ও যাতায়াত';

  @override
  String get costReturnGifts => 'রিটার্ন গিফট';

  @override
  String get costFurniture => 'নতুন বাড়ির জিনিসপত্র';

  @override
  String get costTickets => 'টিকিট';

  @override
  String get costStay => 'হোটেল বা থাকার জায়গা';

  @override
  String get costLocalTravel => 'ওখানে ঘোরাফেরা';

  @override
  String get costSights => 'ঘুরে দেখা ও অ্যাক্টিভিটি';

  @override
  String get costSouvenirs => 'কেনাকাটা ও স্যুভেনির';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'আর $count দিন বাকি',
      one: 'আগামীকাল',
      zero: 'আজ শুরু',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return '$count দিনের মধ্যে $day নম্বর দিন';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে শেষ হয়েছে',
      one: 'গতকাল শেষ হয়েছে',
      zero: 'আজ শেষ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'এ পর্যন্ত খরচ';

  @override
  String get occasionSpentAll => 'মোট খরচ';

  @override
  String occasionOfBudget(String amount) {
    return 'বাজেট $amount';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'প্ল্যান $amount';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$total-এর মধ্যে $amount খরচ';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount খরচ';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'বাকি সব প্ল্যান মতো হলে বাজেট থেকে $amount বেঁচে যাবে।';
  }

  @override
  String get occasionWillFit =>
      'বাকি সব প্ল্যান মতো হলে খরচ ঠিক বাজেটের সমান হবে।';

  @override
  String occasionWillOver(String amount) {
    return 'বাকি সব প্ল্যান মতো হলে বাজেটের চেয়ে $amount বেশি হবে।';
  }

  @override
  String occasionSpare(String amount) {
    return 'বাজেটের $amount এখনও হাতে আছে';
  }

  @override
  String occasionIsOver(String amount) {
    return 'বাজেটের চেয়ে $amount বেশি';
  }

  @override
  String occasionUnder(String amount) {
    return 'বাজেটের চেয়ে $amount কম';
  }

  @override
  String get occasionExact => 'ঠিক বাজেটের সমান';

  @override
  String get occasionPlanned => 'মোট প্ল্যান';

  @override
  String get occasionStillOpen => 'এখনও বাকি';

  @override
  String get occasionElsewhere => 'অন্য খরচ';

  @override
  String get occasionElsewhereHint => 'উপরের কোনো খাতের নয়';

  @override
  String get occasionCosts => 'খরচের খাত';

  @override
  String get occasionCostAdd => 'খাত যোগ করুন';

  @override
  String get occasionCostNew => 'নতুন খাত';

  @override
  String get occasionCostEdit => 'খাত বদলান';

  @override
  String get occasionCostsNone =>
      'কী কী লাগবে তার তালিকা করুন, যেমন জামাকাপড় বা খাবার। টাকার অঙ্ক পরে লিখলেও চলবে।';

  @override
  String occasionCostSettle(String name) {
    return '$name: আর কিছু দেওয়ার নেই';
  }

  @override
  String occasionCostSpend(String name) {
    return 'খরচ যোগ করুন: $name';
  }

  @override
  String get occasionCostPlan => 'প্ল্যান করা';

  @override
  String get occasionCostNoAmount => 'এখনও টাকার অঙ্ক নেই';

  @override
  String occasionCostOpen(String amount) {
    return '$amount এখনও বাকি';
  }

  @override
  String occasionCostOver(String amount) {
    return 'প্ল্যানের চেয়ে $amount বেশি';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'প্ল্যানের চেয়ে $amount কম';
  }

  @override
  String get occasionCostExact => 'প্ল্যান মতোই';

  @override
  String get occasionCostPaid => 'দেওয়া হয়েছে';

  @override
  String get occasionCostNothing => 'কিছু দেওয়া হয়নি';

  @override
  String occasionCostLast(String amount) {
    return 'গতবার $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'গতবার এর জন্য $amount দিয়েছিলেন।';
  }

  @override
  String get occasionCostUseLast => 'একই অঙ্ক রাখুন';

  @override
  String occasionCostSoFar(String amount) {
    return 'এ পর্যন্ত দেওয়া হয়েছে: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: মিটে গেছে';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: আবার বাকি';
  }

  @override
  String occasionCostDeleted(String name) {
    return '$name: সরানো হয়েছে। এর জন্য যা দিয়েছেন তা এখানে ধরা থাকবে।';
  }

  @override
  String occasionCostRemoved(String name) {
    return '$name: সরানো হয়েছে';
  }

  @override
  String get occasionExpenses => 'খরচ';

  @override
  String get occasionExpensesNone => 'এখনও কোনো খরচ নেই';

  @override
  String get occasionExpensesNoneBody =>
      'এখান থেকে যা যোগ করবেন তা এখানেই দেখা যাবে, আর তার খাতে ধরা হবে।';

  @override
  String get occasionPick => 'আগের খরচ থেকে বাছুন';

  @override
  String get occasionPickTitle => 'খরচ বাছুন';

  @override
  String get occasionPickFor => 'এগুলো কীসের জন্য ছিল?';

  @override
  String get occasionPickHint =>
      'নোট, ক্যাটেগরি বা টাকার অঙ্ক দিয়ে খুঁজতে পারেন।';

  @override
  String get occasionPickNone =>
      'সব খরচ আগেই কোনো না কোনো অনুষ্ঠানে আছে, বা এখনও কোনো খরচই নেই।';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খরচ যোগ করুন',
      zero: 'খরচ বাছুন',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খরচ যোগ হয়েছে',
      zero: 'কোনো খরচ যোগ হয়নি',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'পুরো অনুষ্ঠান';

  @override
  String get occasionSaving => 'টাকা জমানো';

  @override
  String get occasionSave => 'এর জন্য টাকা জমান';

  @override
  String get occasionSaveBody =>
      'লক্ষ্যে প্রতি মাসে একটু করে টাকা জমে, আর তা দিয়ে এই খরচ মেটানো যায়।';

  @override
  String get occasionGoalNew => 'নতুন লক্ষ্য তৈরি করুন';

  @override
  String get occasionGoalNone => 'কোনো লক্ষ্য নেই';

  @override
  String get occasionGoalChange => 'অন্য লক্ষ্য বাছুন';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$name” অনুষ্ঠানের জন্য এখন এই লক্ষ্যে টাকা জমছে: $goal';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'এর জন্য আর কোনো লক্ষ্যে টাকা জমছে না: $name';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” লক্ষ্যে এখনও $amount আছে। তা দিয়ে কী হবে, সেটা লক্ষ্যের পেজে গিয়ে আপনি ঠিক করবেন।';
  }

  @override
  String occasionOver(String name) {
    return 'এটি কি শেষ হয়ে গেছে: $name?';
  }

  @override
  String get occasionOverBody =>
      'শেষ পর্যন্ত মোট কত খরচ হল দেখতে এটি শেষ করুন।';

  @override
  String get occasionFinish => 'এই অনুষ্ঠান শেষ করুন';

  @override
  String get occasionFinishShort => 'শেষ করুন';

  @override
  String occasionFinishTitle(String name) {
    return 'শেষ করুন: $name';
  }

  @override
  String get occasionFinishBody =>
      'এটি এখানেই থাকবে, পরে দেখতে পারবেন, পরেরবার প্ল্যান করতেও কাজে লাগবে।';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খাত এখনও মেটেনি।',
      zero: 'সব খাত মিটে গেছে।',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'সবচেয়ে বেশি গেছে';

  @override
  String occasionDone(String name) {
    return '$name: শেষ হয়েছে';
  }

  @override
  String get occasionReopen => 'আবার খুলুন';

  @override
  String occasionReopened(String name) {
    return '$name: আবার খোলা হয়েছে';
  }

  @override
  String get occasionNext => 'পরেরটির প্ল্যান করুন';

  @override
  String get occasionDelete => 'এই অনুষ্ঠান সরান';

  @override
  String occasionDeleted(String name) {
    return '$name: সরানো হয়েছে। এর খরচগুলো থেকে গেছে।';
  }

  @override
  String occasionForOne(String name) {
    return 'এটির জন্য: $name?';
  }

  @override
  String get occasionForAny => 'কোনো অনুষ্ঠানের জন্য?';

  @override
  String occasionFor(String name) {
    return 'এর জন্য: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'এর জন্য: $name, $cost';
  }

  @override
  String get occasionAsk => 'কীসের জন্য?';

  @override
  String get occasionNotFor => 'কোনো অনুষ্ঠানের জন্য নয়';

  @override
  String get goalCover => 'লক্ষ্য থেকে এর টাকা দিন';

  @override
  String get goalTarget => 'কত টাকা দরকার?';

  @override
  String get goalOpening => 'আগেই জমানো থাকলে, কত';

  @override
  String get goalPace => 'কীভাবে জমাতে চান?';

  @override
  String get goalByDate => 'তারিখ ধরে';

  @override
  String get goalDate => 'কবের মধ্যে';

  @override
  String get goalByMonth => 'প্রতি মাসে';

  @override
  String get goalLater => 'পরে';

  @override
  String get goalMonthly => 'মাসে কত টাকা';

  @override
  String get goalRepeat => 'আবার আসবে';

  @override
  String everyMonths(int count) {
    return '$count মাস পর পর';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'মানে মাসে $amount, পূরণ হবে $month-এ।';
  }

  @override
  String get goalNoBank =>
      'Spendlight শুধু হিসাব রাখে। কোনো টাকা এদিক-ওদিক করে না।';

  @override
  String get goalInIt => 'এখন এই লক্ষ্যে আছে';

  @override
  String goalHolds(String amount) {
    return 'এখন $amount আছে';
  }

  @override
  String get goalSoFar => 'এ পর্যন্ত আলাদা রাখা';

  @override
  String goalOf(String amount) {
    return 'মোট $amount-এর মধ্যে';
  }

  @override
  String get goalAMonth => 'প্রতি মাসে';

  @override
  String get goalLess => 'প্রতি মাসে কম';

  @override
  String get goalMore => 'প্রতি মাসে বেশি';

  @override
  String goalPaceSaved(String amount) {
    return 'এখন মাসে $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'আপনার দরকার $date তারিখের মধ্যে';
  }

  @override
  String goalGets(String amount) {
    return 'এই মাসে এতে $amount আসবে';
  }

  @override
  String get goalPausedBody => 'এর জন্য কোনো টাকা ঠিক করা নেই।';

  @override
  String get goalSpentOn => 'এতে খরচ হয়েছে';

  @override
  String get goalKept => 'বিলের জন্য রাখা';

  @override
  String get goalNext => 'পরেরটির প্ল্যান করুন';

  @override
  String goalNextFor(String date) {
    return 'নতুন একটি, $date তারিখের মধ্যে';
  }

  @override
  String get goalAddMoney => 'টাকা যোগ করুন';

  @override
  String get goalTakeOut => 'টাকা তুলে নিন';

  @override
  String get goalTakeOutShort => 'তুলে নিন';

  @override
  String get goalPause => 'এই লক্ষ্য থামান';

  @override
  String get goalResume => 'এই লক্ষ্য আবার চালু করুন';

  @override
  String get goalEnd => 'এই লক্ষ্য শেষ করুন';

  @override
  String goalEnded(String name) {
    return '$name: শেষ হয়েছে';
  }

  @override
  String get goalHistory => 'আগের হিসাব';

  @override
  String get goalChartNow => 'এখন';

  @override
  String get goalSetAside => 'আলাদা রাখা';

  @override
  String takeOutAmount(String amount) {
    return '$amount তুলে নিন';
  }

  @override
  String saveAmount(String amount) {
    return '$amount সেভ করুন';
  }

  @override
  String get goalTakenOut => 'তুলে নেওয়া';

  @override
  String get goalPurchase => 'কেনাকাটা';

  @override
  String get goalMoveSpent =>
      'এই টাকা আর লক্ষ্যে নেই, বা কোনো বিলের জন্য রাখা আছে, তাই এই লাইনটি থাকতেই হবে।';

  @override
  String get goalMoveRemoved => 'আগের হিসাব থেকে সরানো হয়েছে';

  @override
  String get goalMoneyFreed => 'টাকাটা এই মাসে ফিরে এসেছে';

  @override
  String get goalMoneyAdded => 'আলাদা রাখা হয়েছে';

  @override
  String goalFree(String amount) {
    return 'বাকি $amount তুলে নিন';
  }

  @override
  String get goalNotEnough => 'লক্ষ্যে এত টাকা নেই।';

  @override
  String get goalFrom => 'কোথা থেকে নেবেন';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'এর পরে খরচের জন্য হাতে থাকবে: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return '$amount কোথায় যাবে?';
  }

  @override
  String get goalEndMonth => 'এই মাসে ফিরে আসবে';

  @override
  String goalEndOther(String name) {
    return 'এই লক্ষ্যে: $name';
  }

  @override
  String get goalEndKeep => 'জমানোই থাকবে';

  @override
  String get needs => 'প্রয়োজন';

  @override
  String get wants => 'শখ';

  @override
  String get savings => 'সঞ্চয়';

  @override
  String budgetTitle(String month) {
    return '$month মাসের লিমিট';
  }

  @override
  String get budgetChange => 'লিমিট বদলান';

  @override
  String get budgetSet => 'লিমিট ঠিক করুন';

  @override
  String get budgetCategory => 'ক্যাটেগরিতে লিমিট দিন';

  @override
  String get budgetBody =>
      'লিমিট শুধু খেয়াল রাখার জন্য। এগুলো প্ল্যানে দেখা যায়, আর খরচের জন্য হাতে থাকা টাকা কখনও বদলায় না।';

  @override
  String get budgetFromMine => 'গত মাস থেকে';

  @override
  String get budgetNoLimits => 'কোনো লিমিট নেই';

  @override
  String budgetNeedsLow(String amount) {
    return 'শুধু প্রয়োজনের বিলই $amount, যা এর চেয়ে বেশি।';
  }

  @override
  String get budgetSavingsNote =>
      'সঞ্চয় আর প্রতি মাসে লক্ষ্যের জন্য রাখা টাকা একই অঙ্ক।';

  @override
  String get budgetLimit => 'মাসের লিমিট';

  @override
  String get budgetRemove => 'এই লিমিট সরান';

  @override
  String percentOfPay(int percent) {
    return 'আপনার মাইনের $percent%';
  }

  @override
  String get payFrom => 'কোথা থেকে দেবেন';

  @override
  String get payFromMonth => 'এই মাসের টাকা';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'লক্ষ্য থেকে আসবে $goal। বাকি $rest এই মাস থেকে।';
  }

  @override
  String get goalPaysOnce =>
      'শুধু এই মাসের জন্য। কপি করা বিল আবার মাসের টাকা থেকেই মেটানো হবে।';

  @override
  String fromGoal(String amount) {
    return 'লক্ষ্য থেকে $amount';
  }

  @override
  String paidFromGoals(String amount) {
    return 'লক্ষ্য থেকে আরও $amount দেওয়া হয়েছে। আলাদা রাখার সময়েই তা ধরা হয়েছিল।';
  }

  @override
  String leftToGoal(String name) {
    return 'এই লক্ষ্যে রাখুন: $name';
  }

  @override
  String get incomeFor => 'টাকাটা কোথায় যাবে?';

  @override
  String get incomeForMonth => 'এই মাসে';

  @override
  String balanceWithGoals(String amount) {
    return 'এতে লক্ষ্যের জন্য রাখা $amount ধরা আছে';
  }

  @override
  String get everyYear => 'প্রতি বছর';

  @override
  String get everyTwoYears => '2 বছর পর পর';

  @override
  String goalNeedsMonthly(String amount) {
    return 'মাসে $amount লাগবে';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'মানে মাসে $amount। সেভ করার পরে প্রতি মাসে লক্ষ্যের জন্য কত রাখবেন ঠিক করুন, তাহলে দেখতে পাবেন কবে পূরণ হবে।';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'মানে মাসে $amount, কিন্তু এর উপরের লক্ষ্যগুলোতেই মাসের টাকা শেষ হয়ে যাচ্ছে।';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'মানে মাসে $amount। এখন লক্ষ্যের জন্য যত রাখছেন, তাতে পূরণ হবে $month-এ।';
  }

  @override
  String get goalsNoSalary =>
      'লক্ষ্যের টাকা এই মাসের মাইনের অপেক্ষায় আছে। মাইনে যোগ করা নেই, বা দেরি হচ্ছে বলে চিহ্ন দেওয়া আছে।';

  @override
  String get goalsNothingLeft =>
      'এই মাসে সব টাকা বিলেই চলে যাচ্ছে, তাই লক্ষ্যের জন্য কিছু থাকছে না।';

  @override
  String goalsLittleLeft(String amount) {
    return 'বিলের পরে এই মাসে লক্ষ্যের জন্য থাকছে মাত্র $amount।';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, মেটানো বাকি';
  }

  @override
  String get goalGone => 'এই লক্ষ্যটি আর এখানে নেই।';

  @override
  String get goalNextBody =>
      'এই লক্ষ্য শেষ হবে, আর পরেরবারের জন্য নতুন একটি শুরু হবে।';

  @override
  String goalNextBodyDate(String date) {
    return 'এই লক্ষ্য শেষ হবে, আর নতুন একটি শুরু হবে $date তারিখের জন্য।';
  }

  @override
  String goalNextMoney(String amount) {
    return 'এতে এখনও যে $amount আছে, তা নতুনটিতে যাবে।';
  }

  @override
  String get goalNextGo => 'শুরু করুন';

  @override
  String get goalNextDone => 'পরেরটি শুরু হয়েছে';

  @override
  String get paceNeeded => 'আপনার লক্ষ্যের জন্য যত লাগবে';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount ফেরত যাবে “$goal” লক্ষ্যে, কারণ টাকাটা সেখান থেকেই দেওয়া হয়েছিল। খরচের জন্য হাতে থাকা টাকা একই থাকবে।';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount ফেরত যাবে “$goal” লক্ষ্যে, কারণ প্রথমে সেখান থেকেই দেওয়া হয়েছিল। এই মাসের খরচ কমবে শুধু বাকি টাকাটুকু।';
  }

  @override
  String intoGoal(String amount) {
    return 'লক্ষ্যে $amount';
  }

  @override
  String get debtLent => 'ধার দেওয়া';

  @override
  String get debtGotBack => 'ফেরত পাওয়া';

  @override
  String get debtBorrowed => 'ধার নেওয়া';

  @override
  String get debtPaidBack => 'ফেরত দেওয়া';

  @override
  String get debtFromBefore => 'আগে থেকে';

  @override
  String get debtToGetBack => 'আপনি পাবেন';

  @override
  String get debtToPayBack => 'আপনাকে দিতে হবে';

  @override
  String debtGetBackAmount(String amount) {
    return 'আপনি পাবেন $amount';
  }

  @override
  String debtOweAmount(String amount) {
    return 'আপনাকে দিতে হবে $amount';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন',
      zero: 'কেউ নেই',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return 'এঁর কাছে পাবেন: $name';
  }

  @override
  String debtYouOwe(String name) {
    return 'এঁকে দিতে হবে: $name';
  }

  @override
  String get debtAllSettled => 'কোনো ধার বাকি নেই';

  @override
  String get debtSettled => 'হিসাব মিটে গেছে';

  @override
  String get debtEmptyTitle => 'কোনো ধার দেওয়া বা নেওয়া নেই';

  @override
  String get debtEmptyBody =>
      'কোনো বন্ধুকে ধার দিলে বা তাঁর কাছ থেকে নিলে লিখে রাখুন। শুধু নাম লিখলেই হবে। Spendlight কখনও আপনার কনট্যাক্ট দেখে না।';

  @override
  String get debtRule =>
      'ধার দেওয়া টাকা খরচের জন্য হাতে থাকা টাকা থেকে বাদ যায়, কিন্তু সেটা খরচ নয়। ফেরত পেলে আবার হাতে আসে।';

  @override
  String get debtRuleBorrowed =>
      'ধার নেওয়া টাকা খরচের জন্য হাতে থাকা টাকায় যোগ হয়, কিন্তু সেটা আয় নয়। ফেরত দিলে আবার কমে যায়।';

  @override
  String get debtPersonGone => 'ইনি আর আপনার তালিকায় নেই।';

  @override
  String debtAllBack(String amount) {
    return 'পুরো $amount ফেরত পেয়েছি';
  }

  @override
  String debtAllPaid(String amount) {
    return 'পুরো $amount ফেরত দিয়েছি';
  }

  @override
  String debtSettledWith(String name) {
    return 'হিসাব মিটে গেছে: $name';
  }

  @override
  String get debtCopy => 'মেসেজ কপি করুন';

  @override
  String get debtCopied => 'কপি হয়েছে। যেকোনো চ্যাটে পেস্ট করুন।';

  @override
  String debtMessage(String amount) {
    return 'আমার $amount পাওনা আছে';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'আমার $amount পাওনা আছে ($reason)';
  }

  @override
  String get debtRename => 'নাম বদলান';

  @override
  String get debtRemovePerson => 'তালিকা থেকে বাদ দিন';

  @override
  String debtPersonRemoved(String name) {
    return '$name: আর তালিকায় নেই';
  }

  @override
  String debtNotSettled(String name) {
    return 'আবার কিছু হিসাব বাকি আছে, তাই এই নাম তালিকায় থাকবে: $name।';
  }

  @override
  String get debtNameTaken => 'এই নামে আগেই অন্য কেউ আছেন';

  @override
  String get debtNameHelper =>
      'শুধু লিখে দিন। আপনার কনট্যাক্ট কখনও পড়া হয় না।';

  @override
  String get debtNote => 'কীসের জন্য?';

  @override
  String get debtWhat => 'কী হয়েছে';

  @override
  String get debtBefore => 'আগে থেকে';

  @override
  String get debtBeforeHint =>
      'এই ধার আগে থেকেই ছিল, তাই এই মাসে হাতে থাকা টাকা একই থাকবে।';

  @override
  String debtLentHint(String amount) {
    return 'ফেরত না পাওয়া পর্যন্ত খরচের জন্য হাতে $amount কম থাকবে। এটা খরচ নয়।';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'খরচের জন্য হাতে $amount বেশি থাকবে। টাকাটা আগেও আপনারই ছিল, তাই এটা আয় নয়।';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'ফেরত না দেওয়া পর্যন্ত খরচের জন্য হাতে $amount বেশি থাকবে। এটা আয় নয়।';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'খরচের জন্য হাতে $amount কম থাকবে। টাকাটা কিছুদিনের জন্যই আপনার কাছে ছিল, তাই এটা খরচ নয়।';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return 'তাহলে “$name”-এর কাছে আপনি $amount পাবেন।';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'তাহলে আপনাকে “$name”-কে $amount দিতে হবে।';
  }

  @override
  String debtThenSettled(String name) {
    return 'তাহলে “$name”-এর সঙ্গে আর কোনো হিসাব বাকি থাকবে না।';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': 'ধার দেওয়া হয়েছে $amount: $name',
      'gotBack': 'ফেরত পাওয়া গেছে $amount: $name',
      'borrowed': 'ধার নেওয়া হয়েছে $amount: $name',
      'other': 'ফেরত দেওয়া হয়েছে $amount: $name',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'বিল ভাগ করুন';

  @override
  String get splitYourShare => 'আপনার ভাগ';

  @override
  String get splitWhole => 'পুরো বিল';

  @override
  String get splitIPaid => 'আমি দিয়েছি';

  @override
  String get splitSomeonePaid => 'এক বন্ধু দিয়েছেন';

  @override
  String get splitWhoPaid => 'কে দিয়েছেন?';

  @override
  String get splitName => 'বন্ধুর নাম';

  @override
  String get splitAdd => 'এই নাম যোগ করুন';

  @override
  String splitTakeOut(String name) {
    return 'বাদ দিন: $name';
  }

  @override
  String get splitEqual => 'সমান ভাগ';

  @override
  String get splitOwn => 'আলাদা আলাদা অঙ্ক';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count জন',
      zero: 'কেউ নেই',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'আপনাকে ধরে';

  @override
  String get splitFewer => 'একজন কম';

  @override
  String get splitMore => 'একজন বেশি';

  @override
  String get splitYourPart => 'আপনার ভাগ';

  @override
  String splitLentHint(String own, String lent) {
    return 'শুধু আপনার $own খরচ হিসেবে ধরা হবে। বাকি $lent ধার দেওয়া, ওঁরা ফেরত দিলে আবার হাতে আসবে।';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'আপনার $own খরচ হিসেবে ধরা হবে, আর টাকাটা এঁকে দিতে হবে: $name। ফেরত দিলে হাতে থাকা টাকা কমবে।';
  }

  @override
  String get splitNeedsName => 'যাঁর সঙ্গে বিল ভাগ করছেন, তাঁকে যোগ করুন।';

  @override
  String get splitNeedsPayer => 'কে দিয়েছেন লিখুন।';

  @override
  String get splitTooMuch =>
      'অন্যদের ভাগ খুব বেশি হয়ে গেছে। বিলের কিছুই আপনার ভাগে থাকছে না।';

  @override
  String get splitTooSmall => 'এই বিল ভাগ করার পক্ষে খুব ছোট।';

  @override
  String get splitStop => 'ভাগ করবেন না';

  @override
  String get splitOnlyLend => 'শুধু ধার দেওয়া বা নেওয়া';

  @override
  String splitPaidFor(String names) {
    return 'আপনি এঁদের হয়ে দিয়েছেন: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'টাকা দিয়েছেন: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'আপনার ভাগ $own, ধার দেওয়া $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved। ধার দেওয়া হয়েছে $amount।';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved। আপনাকে $amount দিতে হবে: $name।';
  }

  @override
  String get splitDeleted => 'খরচ আর তার জন্য যা ধার ছিল, মোছা হয়েছে';

  @override
  String get splitDeletedPaid =>
      'খরচ মোছা হয়েছে। এর জন্য যা ফেরত দেওয়া হয়েছে তা এখনও “ধার দেওয়া-নেওয়া”-তে আছে।';

  @override
  String get splitMoneyBack =>
      'আপনার নিজের ভাগের রিফান্ডের জন্য। এতে আপনার খরচ কমে। কোনো বন্ধু টাকা ফেরত দিলে তার বদলে “ধার দেওয়া-নেওয়া”-তে তাঁর নামে ট্যাপ করুন।';

  @override
  String incomeInGoal(String goal) {
    return 'এটা “$goal” লক্ষ্যের জন্য আলাদা রাখা হয়েছিল। এটা বদলালে বা মুছলে লক্ষ্যটিও বদলাবে।';
  }

  @override
  String get importGoalShort =>
      'এখানে যা আছে তার সঙ্গে মেলালে একটি লক্ষ্য থেকে তার জমানো টাকার চেয়ে বেশি দেওয়া হয়ে যেত। কিছুই ইমপোর্ট হয়নি।';

  @override
  String get goalVeryLong => 'এভাবে চললে 50 বছরের বেশি লাগবে।';

  @override
  String get reminders => 'বিলের রিমাইন্ডার';

  @override
  String get remindersTurnOn => 'বিলের কথা মনে করান';

  @override
  String get remindersHint => 'Spendlight লক থাকলেও আপনার ফোন এগুলো দেখায়।';

  @override
  String get remindersOffTitle => 'কোনো বিল আর ভুলে যাবেন না';

  @override
  String get remindersOffBody =>
      'বিলের শেষ তারিখের আগের দিন, বা আপনার সুবিধামতো সময়ে রিমাইন্ডার পান।';

  @override
  String get remindersBlocked =>
      'আপনার ফোন Spendlight-কে নোটিফিকেশন দেখাতে দিচ্ছে না, তাই রিমাইন্ডার আসতে পারছে না।';

  @override
  String get remindersStopped =>
      'আপনার ফোন ব্যাকগ্রাউন্ডে Spendlight বন্ধ করে দেয়, তাই রিমাইন্ডার আসবে না।';

  @override
  String get openPhoneSettings => 'ফোনের সেটিংস খুলুন';

  @override
  String get reminderNone => 'এখন মনে করিয়ে দেওয়ার মতো কোনো বিল নেই।';

  @override
  String reminderNext(String date, String time) {
    return 'পরের রিমাইন্ডার: $date, $time নাগাদ';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিলের শেষ তারিখ নেই, তাই রিমাইন্ডার আসবে না',
      zero: 'সব বিলের শেষ তারিখ আছে',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'শেষ তারিখের কতদিন আগে';

  @override
  String get onTheDay => 'সেই দিনেই';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      zero: '$count দিন',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন আগে',
      zero: 'সেই দিনেই',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return '$time নাগাদ';
  }

  @override
  String get remindersTimeHint =>
      'ব্যাটারি বাঁচাতে আপনার ফোন এটি একটু পরে দেখাতে পারে।';

  @override
  String get remindersNewMonth => 'নতুন মাস গুছিয়ে নেওয়ার কথাও মনে করান';

  @override
  String get remindersShow => 'রিমাইন্ডারে কী দেখা যাবে';

  @override
  String get remindersCount => 'শুধু কয়টি বিল';

  @override
  String get remindersNames => 'বিলের নাম';

  @override
  String get remindersAmounts => 'নাম ও টাকার অঙ্ক';

  @override
  String get remindersCountNote =>
      'Spendlight লক থাকা অবস্থায় এটা দেখাতে আপনার ফোন বিলের সংখ্যা আর তারিখ এনক্রিপ্ট করা ডেটার বাইরে রাখে।';

  @override
  String get remindersAppHides =>
      '“সেটিংস”-তে “টাকার অঙ্ক লুকান” চালু আছে, তাই রিমাইন্ডারে শুধু নাম দেখা যায়।';

  @override
  String get remindersNamesNote =>
      'Spendlight লক থাকা অবস্থায় এটা দেখাতে আপনার ফোন এটি এনক্রিপ্ট করা ডেটার বাইরে রাখে। আপনার স্ক্রিনে অন্যরাও দেখে ফেলতে পারেন।';

  @override
  String get remindersMissing => 'রিমাইন্ডার আসছে না?';

  @override
  String get remindersMissingBody =>
      'কিছু ফোন ব্যবহার না হওয়া অ্যাপ বন্ধ করে দেয়, তাতে রিমাইন্ডারও বন্ধ হয়ে যায়। ফোনের সেটিংসে Spendlight-কে নিজে থেকে চালু হতে আর কোনো সীমা ছাড়া ব্যাটারি ব্যবহার করতে দিন। রিমাইন্ডার পেতে অন্তত দু-মাসে একবার Spendlight খুলতেও হবে।';

  @override
  String get reminderTest => 'টেস্ট রিমাইন্ডার পাঠান';

  @override
  String get reminderTestTitle => 'টেস্ট রিমাইন্ডার';

  @override
  String get reminderTestBody => 'বিলের রিমাইন্ডার আপনার কাছে পৌঁছাতে পারছে।';

  @override
  String get reminderTestSent =>
      'এখন Spendlight বন্ধ করুন। এক-দুই মিনিটের মধ্যে টেস্ট রিমাইন্ডার আসবে।';

  @override
  String get reminderHidden => 'আপনার একটি রিমাইন্ডার আছে';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি বিলের',
      zero: '$countটি বিলের',
    );
    return '$_temp0 শেষ তারিখ $date';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$countটি বিলের শেষ তারিখ $first থেকে $last-এর মধ্যে';
  }

  @override
  String get reminderOpen => 'বিস্তারিত দেখতে Spendlight খুলুন।';

  @override
  String reminderMore(int count) {
    return 'আরও $countটি';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি নিজে থেকে মেটানো হবে। অ্যাকাউন্টে যথেষ্ট টাকা রাখুন।',
      zero: 'কোনোটি নিজে থেকে মেটানো হবে না।',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month মাস গুছিয়ে নেওয়ার সময় হয়েছে।';
  }

  @override
  String get reminderSetUpBody => 'গত মাস থেকে বিল কপি করে নিন।';

  @override
  String get reminderLast => 'রিমাইন্ডার চালু রাখতে Spendlight খুলুন';

  @override
  String get reminderLastBody => 'সামনের মাসগুলোর বিল এখনও ঠিক করা হয়নি।';

  @override
  String get remindersOffer => 'বিলের শেষ তারিখের আগে রিমাইন্ডার চান?';

  @override
  String get remindersChoose => 'রিমাইন্ডার বাছুন';

  @override
  String get remindersNo => 'না, থাক';

  @override
  String wasDue(String date) {
    return 'শেষ তারিখ ছিল $date';
  }

  @override
  String get reminder => 'রিমাইন্ডার';

  @override
  String get reminderToPay => 'মেটানোর কথা মনে করান';

  @override
  String get reminderPaidAutomatically => 'নিজে থেকে মেটানো হয়';

  @override
  String get reminderOff => 'রিমাইন্ডার নেই';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI আর ব্যাংকের স্ট্যান্ডিং ইনস্ট্রাকশনের জন্য। এক দিন বা তার বেশি আগে মনে করানো হবে, যাতে অ্যাকাউন্টে যথেষ্ট টাকা থাকে। মেটানো হলে নিজেই চিহ্ন দিন।';

  @override
  String get noCategory => 'ক্যাটেগরি নেই';

  @override
  String get insightsHidden => 'টাকার অঙ্কের সঙ্গে চার্টও লুকানো আছে।';

  @override
  String get showAmounts => 'টাকার অঙ্ক দেখান';

  @override
  String insightsNothing(String month) {
    return '$month: কিছুই লেখা হয়নি।';
  }

  @override
  String insightsSoFar(String month) {
    return 'বিল ও খরচ, $month মাসে এ পর্যন্ত';
  }

  @override
  String insightsWhole(String month) {
    return 'বিল ও খরচ, $month';
  }

  @override
  String get insightsAsTables => 'টেবিলে দেখান';

  @override
  String get insightsAsCharts => 'চার্টে দেখান';

  @override
  String insightsGoals(String amount) {
    return 'লক্ষ্য থেকে আরও $amount দেওয়া হয়েছে, সেটা এখানে ধরা নেই।';
  }

  @override
  String get insightsUntracked => 'আপনার ব্যালেন্স মেলানো থেকে';

  @override
  String get insightsNegative => 'যত খরচ হয়েছে, তার চেয়ে বেশি ফেরত এসেছে';

  @override
  String get paceNoUntracked => 'যে খরচ যোগ করেননি, সেটাও এতে ধরা নেই।';

  @override
  String get paceNoGoals => 'লক্ষ্য থেকে যা দেওয়া হয়েছে, তা এতে ধরা নেই।';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'এ পর্যন্ত: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month মাসের প্রথম $count দিন',
      one: '$month মাসের প্রথম দিন',
      zero: '$month মাসের শুরু',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'আপনি $month মাসের মাঝখান থেকে শুরু করেছেন, তাই ঠিকমতো তুলনা করার মতো কিছু এখনও নেই।';
  }

  @override
  String get insightsTrend => 'ছয় মাস';

  @override
  String get insightsGroups => 'প্রয়োজন, শখ ও সঞ্চয়';

  @override
  String get insightsTables => 'চার্টের বদলে টেবিল দেখান';

  @override
  String get stateEmpty => 'কিছু সেভ করা নেই';

  @override
  String get stateSoFar => 'এ পর্যন্ত';

  @override
  String get stateNotSetUp => 'বিল যোগ করা হয়নি';

  @override
  String statePartway(String date) {
    return '$date থেকে';
  }

  @override
  String get stateNothingLogged => 'কোনো খরচ যোগ করা হয়নি';

  @override
  String openMonth(String month) {
    return '$month মাস খুলুন';
  }

  @override
  String get dueDayShort => 'শেষ তারিখ';

  @override
  String get trendOutline =>
      'শুধু রেখা দিয়ে আঁকা মাস মানে মাসটি সম্পূর্ণ নয়।';

  @override
  String get trendGroups =>
      'ক্যাটেগরি এখন যেভাবে সেট করা, সেভাবেই প্রয়োজন বা শখ হিসেবে ধরা হয়েছে।';

  @override
  String chartMore(int count) {
    return 'আরও $countটি';
  }

  @override
  String get yearReview => 'সারা বছরের হিসাব';

  @override
  String get yearReviewHint => 'এক পাতায় গোটা বছর, PDF হিসেবে সেভ করা যায়';

  @override
  String get yearPrevious => 'আগের বছর';

  @override
  String get yearNext => 'পরের বছর';

  @override
  String get yearCost => 'বিল ও খরচ';

  @override
  String get yearCostSoFar => 'এ পর্যন্ত বিল ও খরচ';

  @override
  String yearEmptyTitle(String year) {
    return '$year: এখনও দেখানোর মতো কিছু নেই';
  }

  @override
  String get yearEmptyBody =>
      'এই বছরের কোনো মাসে বিল বা খরচ থাকলে তা এখানে যোগ হয়ে দেখা যাবে।';

  @override
  String get yearMoneyIn => 'টাকা এসেছে';

  @override
  String get yearSetAside => 'আলাদা রাখা';

  @override
  String get yearTakenOut => 'লক্ষ্য থেকে আবার তুলে নেওয়া';

  @override
  String get yearLeft => 'হাতে রইল';

  @override
  String get yearLeftSoFar => 'এ পর্যন্ত হাতে আছে';

  @override
  String get yearShort => 'যত এসেছে তার চেয়ে বেশি গেছে';

  @override
  String get yearCarry => 'এক মাস থেকে পরের মাসে আনা টাকা একবারই ধরা হয়েছে।';

  @override
  String yearBroughtIn(String amount) {
    return 'আসা টাকার মধ্যে $amount আগের থেকে রয়ে যাওয়া।';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'আসা টাকা $amount কম দেখাচ্ছে, কারণ আগে ততটা বেশি খরচ হয়েছিল।';
  }

  @override
  String yearUntracked(String amount) {
    return 'খরচের মধ্যে $amount যোগ করা হয়নি। ব্যালেন্স মেলানোর সময় তা ধরা পড়েছে।';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months: হিসাবে ধরা হয়নি, কারণ বিল যোগ করা হয়নি।',
      zero: '$months: হিসাবে ধরা হয়নি, কারণ বিল যোগ করা হয়নি।',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months: সম্পূর্ণ নয়, কারণ সব খরচ যোগ করা হয়নি।',
      zero: '$months: সম্পূর্ণ নয়, কারণ সব খরচ যোগ করা হয়নি।',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'মাস ধরে ধরে';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'সবচেয়ে বেশি খরচের মাস: $month, মোট $amount।';
  }

  @override
  String get yearCategories => 'টাকা কোথায় গেল';

  @override
  String get yearExpenses => 'সবচেয়ে বড় খরচগুলো';

  @override
  String get yearExpensesHint => 'এই তালিকায় বিল নেই।';

  @override
  String yearCompared(String year) {
    return '$year-এর সঙ্গে তুলনা';
  }

  @override
  String yearComparedMonths(String months) {
    return 'শুধু সেই মাসগুলো যা দুই বছরেই সম্পূর্ণ: $months।';
  }

  @override
  String get yearNotCompared =>
      'এখনও ঠিকমতো তুলনা করা যাচ্ছে না। তার জন্য দুই বছরেই সম্পূর্ণ এমন তিনটি মাস লাগবে।';

  @override
  String yearWas(String now, String before) {
    return '$now, আগে ছিল $before';
  }

  @override
  String get yearSame => 'কোনো বদল নেই';

  @override
  String get yearDearer => 'যে বিলগুলো বেড়েছে';

  @override
  String get yearDearerHint =>
      'শুধু নির্দিষ্ট অঙ্কের বিল। যেগুলো প্রতিবার বদলায়, সেগুলো ধরা হয়নি।';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month মাস থেকে $now, আগে ছিল $before';
  }

  @override
  String get yearGoals => 'যে লক্ষ্যগুলোর পুরো টাকা জমেছে';

  @override
  String get yearTotal => 'মোট';

  @override
  String get yearPdf => 'PDF হিসেবে সেভ করুন';

  @override
  String get yearPdfHint => 'প্রিন্ট করতে বা রেখে দিতে, হালকা রঙে';

  @override
  String yearPdfPage(int page, int count) {
    return 'পাতা $page, মোট $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'এখনও না মেটানো বিল, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount এখনও মেটানো হয়নি';
  }

  @override
  String get chartNotLogged => 'যোগ করা হয়নি';

  @override
  String get chartEveryday => 'রোজকার খরচ';

  @override
  String get chartNoBills => 'বিল ধরা নেই';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'প্রথম $count দিন',
      one: 'প্রথম দিন',
      zero: 'শুরুতে',
    );
    return '$_temp0: $amount।';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'পুরো $count দিন: $amount।';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month মাসে ছিল $amount।';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month মাসে $count দিনে ছিল $amount।';
  }

  @override
  String chartPlanned(String amount) {
    return '$amount প্ল্যান করা';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'আরও $amount প্ল্যান করা';
  }

  @override
  String get chartFree => 'হাতে';

  @override
  String get remindersOnBlocked => 'চালু, কিন্তু আপনার ফোন আটকে রেখেছে';

  @override
  String get homeWidget => 'উইজেট';

  @override
  String get homeWidgetAmountsOn => 'টাকার অঙ্ক দেখা যায়';

  @override
  String get homeWidgetAmountsOff => 'টাকার অঙ্ক লুকানো';

  @override
  String get homeWidgetLater => 'Spendlight খুলুন';

  @override
  String get homeWidgetHidden => 'টাকার অঙ্ক লুকানো আছে';

  @override
  String get homeWidgetAdd => 'হোম স্ক্রিনে যোগ করুন';

  @override
  String get homeWidgetIsThere =>
      'এটি আপনার হোম স্ক্রিনে আছে। মাপ বদলাতে সেখানে এটি চেপে ধরে থাকুন।';

  @override
  String get homeWidgetByHand =>
      'যোগ করতে হোম স্ক্রিনের খালি জায়গায় চেপে ধরে থাকুন, উইজেট বাছুন, তারপর Spendlight।';

  @override
  String get homeWidgetShow => 'টাকার অঙ্ক দেখান';

  @override
  String get homeWidgetShowHint => 'টাকার অঙ্ক আর নাম, Spendlight লক থাকলেও';

  @override
  String get homeWidgetHiddenNote =>
      'টাকার অঙ্ক না দেখালে উইজেটে থাকে শুধু বিন্দু, কোনো নাম নয়।';

  @override
  String get homeWidgetWarning =>
      'টাকার অঙ্ক চালু থাকলে, আপনার হোম স্ক্রিন যে-ই দেখবে সে-ই তা দেখতে পাবে, Spendlight লক থাকলেও। তখন অঙ্কগুলো এনক্রিপ্ট করা ডেটার বাইরে রাখা হয়।';

  @override
  String get homeWidgetAppHides =>
      '“সেটিংস”-তে “টাকার অঙ্ক লুকান” চালু আছে, তাই উইজেটেও সেগুলো লুকানো থাকে।';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'তারিখ শেয়ার হয়';

  @override
  String get eventCounterOff => 'কিছুই শেয়ার হয় না';

  @override
  String get eventCounterDates => 'তারিখ শেয়ার করুন';

  @override
  String get eventCounterDatesHint =>
      'বিল, লোন ও লক্ষ্য, আর তার ইভেন্টের বাজেট';

  @override
  String get eventCounterAmounts => 'টাকার অঙ্ক সহ';

  @override
  String get eventCounterAmountsHint =>
      'কত দিতে হবে, কত ঠিক করা আছে আর কত খরচ হয়েছে';

  @override
  String get eventCounterSees =>
      'তখন Event Counter প্রতিটি বিল, লোন ও লক্ষ্যের নাম দেখতে পায়, আর সেটি কবে দিতে হবে, কবে শেষ হবে বা কবে তৈরি থাকা উচিত তা-ও। তার ইভেন্টের জন্য এখানে বানানো বাজেটের নামও দেখতে পায়।';

  @override
  String get eventCounterWarning =>
      'অ্যাপটি এই সব Spendlight-এর PIN ছাড়াই দেখাতে পারে। তখন এগুলো আপনার এনক্রিপ্ট করা ডেটার বাইরে একটি ছোট ফাইলে রাখা হয়।';

  @override
  String get eventCounterForms =>
      'শেয়ার করা বন্ধ থাকলেও Event Counter এখানে নাম ও দিন বসানো একটি ফর্ম খুলতে পারে। আপনি “সেভ করুন” না চাপা পর্যন্ত কিছুই সেভ হয় না, আর আপনি কী করলেন তা তাকে জানানো হয় না।';

  @override
  String get eventCounterAppHides =>
      '“সেটিংস”-তে “টাকার অঙ্ক লুকান” চালু আছে, তাই Event Counter কোনো অঙ্ক দেখতে পায় না।';

  @override
  String get quickAddMore => 'খরচ যোগ করার আরও উপায়';

  @override
  String get quickAddIcon => 'অ্যাপের আইকন থেকে';

  @override
  String get quickAddIconHint =>
      'Spendlight আইকন চেপে ধরে “খরচ যোগ করুন” বাছুন।';

  @override
  String get quickAddTile => 'কুইক সেটিংস থেকে';

  @override
  String get quickAddTileHint =>
      'ফোনের কুইক সেটিংস টেনে নামান, টাইল এডিট করুন, আর “খরচ যোগ করুন” টাইলটি যোগ করুন।';

  @override
  String get quickAddLock => 'আগে আপনার PIN-ই লাগবে';

  @override
  String get quickAddLockHint =>
      'Spendlight লক থাকলে আনলক করুন, তাহলেই খরচ যোগ করার পেজ খুলবে।';

  @override
  String insightsNoSpending(String month) {
    return '$month মাসে কোনো বিল বা খরচ নেই।';
  }

  @override
  String backToMonth(String month) {
    return '$month-এ ফিরে যান';
  }

  @override
  String get welcomeGoogle => 'আপনার হিসাবের এনক্রিপ্ট করা ব্যাকআপ রাখে';

  @override
  String get haveBackupFile => 'আমার ব্যাকআপ ফাইল আছে';

  @override
  String get safeNone => 'এখনও কোনো ব্যাকআপ নেই';

  @override
  String get goalGiveMore => 'আরও দিন';

  @override
  String get safeBody =>
      'এই ফোন হারালে সবকিছু চলে যাবে। ব্যাকআপ থাকলে ফিরে পাবেন।';

  @override
  String get safeGoogle => 'Google-এ ব্যাকআপ নিন';

  @override
  String get shortcutSplit => 'ভাগ';

  @override
  String get shortcutEvents => 'অনুষ্ঠান';

  @override
  String get tabBills => 'বিল';

  @override
  String get tabActivity => 'লেনদেন';

  @override
  String get activityEmptyTitle => 'এখানে এখনও কিছু নেই';

  @override
  String get activityEmptyBody =>
      'সব মাসের খরচ, মেটানো বিল, লক্ষ্যের টাকা আর ধার দেওয়া-নেওয়ার টাকা এখানে দেখা যাবে।';

  @override
  String get billPaid => 'মেটানো বিল';

  @override
  String billFor(String month) {
    return '$month-এর বিল';
  }

  @override
  String moveItem(String name) {
    return 'সরান: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: এখন $countটির মধ্যে $position নম্বরে';
  }

  @override
  String get tabs => 'ট্যাব';

  @override
  String get tabsShown => 'নিচে দেখা যাবে';

  @override
  String get tabsRoom => 'হোম, আর তিনটি পর্যন্ত পাতা';

  @override
  String get tabsMonthHint => 'সব সময় প্রথমে থাকে';

  @override
  String get tabsBillsHint => 'ভাড়া, EMI আর অন্য যেসব বিল বারবার আসে';

  @override
  String tabsRemove(String name) {
    return 'বাদ দিন: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'যোগ করুন: $name';
  }

  @override
  String get tabsOthers => 'নিচে নেই';

  @override
  String get tabsOthersHint => 'এগুলো তবু “সেটিংস” থেকে খুলতে পারবেন।';

  @override
  String get tabsFull =>
      'হোমের পাশে তিনটি ধরে। আরেকটি যোগ করতে একটি সরান। এগুলো “সেটিংস” থেকে সবসময় খুলতে পারবেন।';

  @override
  String get layoutUsual => 'সাধারণ লেআউটে ফিরুন';

  @override
  String get layoutReset => 'সাধারণ লেআউটে ফেরানো হয়েছে';

  @override
  String get layoutIsUsual => 'সাধারণ লেআউট';

  @override
  String get layoutIsOwn => 'আপনার নিজের লেআউট';

  @override
  String get monthLayout => 'হোম পেজ';

  @override
  String get arrangePage => 'এই পেজ সাজিয়ে নিন';

  @override
  String get sectionTop => 'খরচের জন্য হাতে থাকা টাকা, আর যা ঠিক করতে হবে';

  @override
  String get sectionTopHint => 'সব সময় সবার উপরে';

  @override
  String get sectionGoals => 'লক্ষ্যের টাকা';

  @override
  String get sectionGoalsHint => 'এই মাসের ভাগ আলাদা না রাখা পর্যন্ত দেখা যায়';

  @override
  String get sectionBillsHint => 'সামনে যে বিল মেটাতে হবে';

  @override
  String get sectionLimits => 'লিমিট';

  @override
  String get sectionLimitsHint => 'প্রতিটি লিমিটের কতটা খরচ হয়েছে';

  @override
  String get sectionSpendingHint => 'এই মাসে যা যোগ করেছেন';

  @override
  String get limitsNone => 'এখনও কোনো লিমিট নেই।';

  @override
  String showAll(int count) {
    return 'সব $countটি দেখান';
  }

  @override
  String get seeAllActivity => 'সব লেনদেন দেখুন';

  @override
  String get quickEntry => 'খরচ যোগ করা';

  @override
  String get quickEntrySaving => 'খরচ সেভ করতে';

  @override
  String get quickEntryTap => 'ক্যাটেগরিতে ট্যাপ করুন';

  @override
  String get quickEntryButton => 'সেভ বোতাম ব্যবহার করুন';

  @override
  String get quickEntryColumns => 'পাশাপাশি কয়টি';

  @override
  String get quickEntryTwoFit =>
      'আপনার লেখার সাইজে পাশাপাশি দুটি ক্যাটেগরি ধরে।';

  @override
  String get quickEntryOrder => 'এদের ক্রম বদলান';

  @override
  String get quickEntryFields => 'ঘর';

  @override
  String get quickEntryFieldsHint =>
      'লুকানো ঘর তিনটি ফুটকির পিছনে থাকে, আর দরকার হলে নিজে থেকেই দেখা যায়।';

  @override
  String get date => 'তারিখ';

  @override
  String get payFromGoal => 'লক্ষ্য থেকে দিন';

  @override
  String get quickEntryHand => 'এক হাতে';

  @override
  String get leftHanded => 'বাঁ হাতের জন্য';

  @override
  String get leftHandedHint => 'যোগ করার আর মোছার বোতাম বাঁ দিকে থাকে';

  @override
  String get more => 'আরও';

  @override
  String get pickCategory => 'ক্যাটেগরি বাছুন';

  @override
  String amountLeft(String amount) {
    return 'হাতে $amount';
  }

  @override
  String leftBefore(String amount) {
    return 'এর আগে হাতে $amount';
  }

  @override
  String get typeAmount => 'টাকার অঙ্ক লিখুন, তারপর ক্যাটেগরিতে ট্যাপ করুন';

  @override
  String get newCategory => 'নতুন';

  @override
  String paidFrom(String goal) {
    return 'দেওয়া হয়েছে এখান থেকে: $goal';
  }

  @override
  String get goalPaysAll => 'পুরোটাই লক্ষ্য থেকে দেওয়া হবে।';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, আর এই মাস থেকে $rest';
  }

  @override
  String cardAdds(String amount) {
    return 'যোগ হবে $amount';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'পাশাপাশি $countটি',
      zero: 'পাশাপাশি $countটি',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'আপনার মাস';

  @override
  String get settingsLook => 'চেহারা ও লেআউট';

  @override
  String get settingsPrivacy => 'প্রাইভেসি ও ডেটা';

  @override
  String get look => 'থিম ও রং';

  @override
  String get themeBlackHint =>
      'অন্ধকারে পেজ পুরো কালো থাকে। কিছু স্ক্রিনে এতে ব্যাটারি বাঁচে।';

  @override
  String get strongText => 'আরও গাঢ় লেখা';

  @override
  String get strongTextHint => 'ছোট ধূসর লেখা পড়তে সুবিধা হয়';

  @override
  String get accent => 'বোতাম ও বাছাই';

  @override
  String get backgrounds => 'ব্যাকগ্রাউন্ড';

  @override
  String get backgroundsBlack =>
      'পুরো কালো থিমে অন্ধকারে পেজ কালোই থাকে। এতে শিট আর লাইনের রং বদলায়।';

  @override
  String get colourOwn => 'আপনার নিজের';

  @override
  String get coloursOriginal => 'আসল রঙে ফিরুন';

  @override
  String get coloursChanged => 'রং বদলানো হয়েছে';

  @override
  String get colourInk => 'নীল';

  @override
  String get colourTeal => 'সবজে নীল';

  @override
  String get colourViolet => 'বেগুনি';

  @override
  String get colourPlum => 'জাম';

  @override
  String get colourLeaf => 'পাতা';

  @override
  String get colourSlate => 'স্লেট';

  @override
  String get colourLamplight => 'হালকা নীল';

  @override
  String get colourGrey => 'ধূসর';

  @override
  String get colourSea => 'সমুদ্র';

  @override
  String get colourSage => 'হালকা সবুজ';

  @override
  String get colourLilac => 'হালকা বেগুনি';

  @override
  String get colourRose => 'গোলাপ';

  @override
  String get hueBrown => 'বাদামি';

  @override
  String get hueOlive => 'জলপাই';

  @override
  String get huePink => 'গোলাপি';

  @override
  String get hueRed => 'লাল';

  @override
  String get hueOrange => 'কমলা';

  @override
  String get hueYellow => 'হলুদ';

  @override
  String get hueLime => 'লেবু সবুজ';

  @override
  String get hueGreen => 'সবুজ';

  @override
  String get hueTeal => 'সবজে নীল';

  @override
  String get hueSky => 'আকাশি নীল';

  @override
  String get hueBlue => 'নীল';

  @override
  String get hueViolet => 'বেগুনি';

  @override
  String get huePurple => 'লালচে বেগুনি';

  @override
  String hueGreyish(String name) {
    return 'ফিকে $name';
  }

  @override
  String colourHue(String name) {
    return 'রং: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'কতটা গাঢ়: $percent%';
  }

  @override
  String get colourCode => 'রঙের কোড';

  @override
  String get colourCodeHint => 'জানা থাকলে লিখুন, যেমন 2F6B5E';

  @override
  String get colourCodeWrong => '6টি ইংরেজি অক্ষর ও সংখ্যা দিন, যেমন 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'সব লেখা যাতে পড়া যায়, তাই লাইট থিমে $light আর ডার্ক থিমে $dark হিসেবে দেখানো হয়।';
  }

  @override
  String get colourLikeAvailable =>
      'হাতে থাকা টাকা যে রঙে দেখানো হয়, এটি তার খুব কাছাকাছি। ব্যবহার করা যায় এমন সবচেয়ে কাছের রংটি নেওয়া হচ্ছে।';

  @override
  String get colourLikeOver =>
      'বেশি খরচ যে রঙে দেখানো হয়, এটি তার খুব কাছাকাছি। ব্যবহার করা যায় এমন সবচেয়ে কাছের রংটি নেওয়া হচ্ছে।';

  @override
  String get colourPreview => 'অ্যাপ কেমন দেখাবে তার নমুনা';

  @override
  String get colourExample => 'লেখা আর বোতাম এমন দেখাবে।';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'লাইট থিমে $light আর ডার্ক থিমে $dark হিসেবে দেখানো হয়। পেজ সব সময় খুব হালকা বা খুব গাঢ় রঙের হয়।';
  }

  @override
  String get cloud => 'Google ব্যাকআপ';

  @override
  String get cloudBody =>
      'ক্লাউডে একটি কপি, যাতে নতুন ফোনে সব ফিরে পাওয়া যায়।';

  @override
  String get cloudOff => 'বন্ধ';

  @override
  String get cloudNotHere => 'অ্যাপের এই বিল্ডে সেট আপ করা নেই';

  @override
  String get cloudIntro =>
      'সব কিছুর একটি এনক্রিপ্ট করা কপি Google-এর ক্লাউডে রাখে। আপনার Google অ্যাকাউন্ট আর ব্যাকআপ PIN বা পাসওয়ার্ড দিয়ে নতুন ফোনে তা ফিরে পাওয়া যায়।';

  @override
  String get cloudIntroLockTitle => 'এই ফোনেই এনক্রিপ্ট হয়';

  @override
  String get cloudIntroLock =>
      'আপনার নাম, টাকার অঙ্ক আর নোট এই ফোন থেকে শুধু এনক্রিপ্ট হয়েই বেরোয়। পাসওয়ার্ড বাছলে এই ব্যাকআপ যারা চালায় তারাও খুলতে পারে না। PIN বাছলে তারা খুলতে পারে।';

  @override
  String get cloudIntroSeenTitle => 'কী কী দেখা যায়';

  @override
  String get cloudIntroSeen =>
      'তারা দেখতে পায় আপনার Google-এর নাম, ছবি আর ইমেল, কখন সাইন ইন আর ব্যাকআপ করেন, আর ব্যাকআপ কত বড়।';

  @override
  String get cloudIntroLostTitle => 'যা বাছবেন, মনে রাখুন';

  @override
  String get cloudIntroLost =>
      'নতুন ফোনে ব্যাকআপ খুলতে এটি লাগবে। ভুলে যাওয়া পাসওয়ার্ড কেউ ফিরিয়ে দিতে পারবে না। ভুলে যাওয়া PIN-এর বদলে 3 দিন পরে নতুন PIN বাছা যায়।';

  @override
  String get cloudIntroRestore =>
      'যে Google অ্যাকাউন্টে ব্যাকআপ রেখেছিলেন, সেটি দিয়ে সাইন ইন করুন। কিছু বদলানোর আগে তাতে কী আছে দেখতে পাবেন।';

  @override
  String get cloudSignIn => 'Google দিয়ে এগিয়ে যান';

  @override
  String get cloudSignInAgain => 'আবার সাইন ইন করুন';

  @override
  String get cloudNobody => 'সাইন ইন শেষ হয়নি। আবার চেষ্টা করুন।';

  @override
  String get cloudOtherAccount => 'অন্য অ্যাকাউন্ট ব্যবহার করুন';

  @override
  String get cloudNone => 'এই Google অ্যাকাউন্টে কোনো ব্যাকআপ নেই।';

  @override
  String get cloudChoose => 'ব্যাকআপ পাসওয়ার্ড বাছুন';

  @override
  String get cloudChooseBody =>
      'নতুন ফোনে এটি লাগবে। লিখে কোনো নিরাপদ জায়গায় রাখুন। এটি কেউ ফিরিয়ে দিতে পারবে না।';

  @override
  String get cloudPassword => 'ব্যাকআপ পাসওয়ার্ড';

  @override
  String get cloudPasswordWeak =>
      'অন্তত 10টি অক্ষর দিন, তার মধ্যে 5টি আলাদা, আর শুধু সংখ্যা নয়';

  @override
  String get cloudStart => 'ব্যাকআপ চালু করুন';

  @override
  String get cloudEnter => 'আপনার ব্যাকআপ পাসওয়ার্ড দিন';

  @override
  String get cloudEnterBody =>
      'ব্যাকআপ চালু করার সময় যেটি বেছেছিলেন, বা পরে বদলে থাকলে সবচেয়ে নতুনটি।';

  @override
  String get cloudUnlock => 'এগিয়ে যান';

  @override
  String get cloudWrong => 'ব্যাকআপ পাসওয়ার্ড ঠিক নয়।';

  @override
  String get cloudForgot => 'পাসওয়ার্ড ভুলে গেছি';

  @override
  String get cloudForgotBody =>
      'পাসওয়ার্ড ছাড়া ক্লাউডের ব্যাকআপ খোলা যায় না। আপনি সেটি মুছে নতুন করে শুরু করতে পারেন। অন্য কোনো ফোনে ব্যাকআপ এখনও চালু থাকলে, তার বদলে সেখানে নতুন পাসওয়ার্ড বাছুন।';

  @override
  String get cloudNow => 'এখনই ব্যাকআপ নিন';

  @override
  String get cloudSaving => 'ব্যাকআপ হচ্ছে';

  @override
  String get cloudNever => 'এখনও কোনো ব্যাকআপ নেই';

  @override
  String get cloudLastTitle => 'শেষ ব্যাকআপ';

  @override
  String get cloudUnchanged => 'তার পরে কিছু বদলায়নি।';

  @override
  String get cloudEvery => 'নিজে থেকে ব্যাকআপ';

  @override
  String get cloudEveryBody =>
      'আপনি যখন অ্যাপ ব্যবহার করেন, আর শুধু কিছু বদলালে।';

  @override
  String get cloudEveryDay => 'প্রতিদিন';

  @override
  String get cloudEveryWeek => 'প্রতি সপ্তাহে';

  @override
  String get cloudEveryNever => 'কখনও না';

  @override
  String get cloudCopies => 'ব্যাকআপ';

  @override
  String get cloudCopiesBody =>
      'কোনোটি খুলে ভিতরে কী আছে দেখতে তাতে ট্যাপ করুন। “রিস্টোর করুন” না বাছা পর্যন্ত কিছুই বদলায় না।';

  @override
  String get cloudCopiesNone => 'এখনও কোনো ব্যাকআপ নেই।';

  @override
  String get cloudCopyGone => 'এর জায়গায় আরও নতুন ব্যাকআপ এসেছে। আবার বাছুন।';

  @override
  String get cloudCopyDamaged => 'এই ব্যাকআপটি খোলা যায়নি। অন্য একটি বাছুন।';

  @override
  String get cloudChange => 'ব্যাকআপ পাসওয়ার্ড বদলান';

  @override
  String get cloudNewPassword => 'নতুন পাসওয়ার্ড';

  @override
  String get cloudChanged => 'ব্যাকআপ পাসওয়ার্ড বদলানো হয়েছে';

  @override
  String get cloudChangeOpens =>
      'তখন আপনার সব ব্যাকআপ নতুন পাসওয়ার্ডে খুলবে, পুরোনোটিতে আর খুলবে না।';

  @override
  String get cloudChangeKnown =>
      'পুরোনো পাসওয়ার্ড অন্য কেউ জেনে থাকলে, এর বদলে ক্লাউড ব্যাকআপ মুছে নতুন করে শুরু করুন।';

  @override
  String get cloudTurnOff => 'এই ফোনে বন্ধ করুন';

  @override
  String get cloudTurnOffBody =>
      'এই ফোন আর ব্যাকআপ নেবে না। ক্লাউডে যা আছে তা থাকবে, আর ব্যাকআপ PIN বা পাসওয়ার্ড দিয়ে আবার চালু করতে পারবেন।';

  @override
  String get cloudDelete => 'ক্লাউড ব্যাকআপ মুছুন';

  @override
  String get cloudDeleteBody =>
      'এতে এই Google অ্যাকাউন্টের সব ব্যাকআপ ক্লাউড থেকে মুছে যাবে, আপনার সব ফোনের জন্যই। এই ফোনে যা আছে তা থাকবে। তার আগে Google আপনাকে আরেকবার সাইন ইন করতে বলবে।';

  @override
  String get cloudDeleted => 'ক্লাউড ব্যাকআপ মোছা হয়েছে';

  @override
  String get cloudNeedsYou => 'আপনার ব্যাকআপে একবার নজর দেওয়া দরকার';

  @override
  String get cloudLastToday => 'শেষ ব্যাকআপ আজ';

  @override
  String get cloudShrunk =>
      'এই ফোনে শেষ ব্যাকআপের চেয়ে অনেক কম হিসাব আছে, তাই ব্যাকআপ নেওয়া হয়নি। কিছু হারিয়ে গেছে মনে হলে আগের কোনো ব্যাকআপ খুলুন। সব ঠিক থাকলে যেমন আছে তেমনই ব্যাকআপ নিন।';

  @override
  String get cloudShrunkGo => 'যেমন আছে তেমনই ব্যাকআপ নিন';

  @override
  String get cloudOtherPhone =>
      'সবচেয়ে নতুন ব্যাকআপটি এই ফোনের নয়। এখানে রিস্টোর করতে সেটি খুলুন, বা এই ফোনে যা আছে তা রেখে তার ব্যাকআপ নিন। দুটোকে একসঙ্গে মেলানো যায় না।';

  @override
  String get cloudOtherPhoneGo => 'এই ফোনে যা আছে তা রাখুন';

  @override
  String get cloudGone =>
      'ব্যাকআপ মুছে ফেলা হয়েছে, বা অন্য ফোনে নতুন করে শুরু হয়েছে। এই ফোন থেকে কোনো ব্যাকআপ হচ্ছে না।';

  @override
  String get cloudGoneGo => 'আবার সেট আপ করুন';

  @override
  String get cloudOffline =>
      'কানেকশন নেই। ইন্টারনেট দেখে নিয়ে আবার চেষ্টা করুন।';

  @override
  String get cloudAsksAgain =>
      'পরের ব্যাকআপের আগে Google আপনাকে আবার সাইন ইন করতে বলছে।';

  @override
  String get cloudBusy =>
      'ব্যাকআপ সার্ভিস আপাতত তার লিমিটে পৌঁছে গেছে। এই ফোনের সব কিছু নিরাপদ আছে। কাল আবার চেষ্টা করুন।';

  @override
  String get cloudChangedElsewhere =>
      'একই সময়ে অন্য একটি ফোন ব্যাকআপ ব্যবহার করেছে। আবার চেষ্টা করুন।';

  @override
  String get cloudRefused =>
      'Google ব্যাকআপের জন্য অ্যাপের এই ভার্সন মানছে না। এই ফোনের সব কিছু নিরাপদ আছে।';

  @override
  String get cloudTemporary =>
      'এখন Google-এ কোনো সমস্যা হচ্ছে। পরে আবার চেষ্টা করুন।';

  @override
  String get cloudTooLarge =>
      'ক্লাউড ব্যাকআপের জন্য এটি খুব বড়। তার বদলে একটি ব্যাকআপ ফাইল সেভ করুন।';

  @override
  String get cloudHasOlder =>
      'এই Google অ্যাকাউন্টে আগে থেকেই ব্যাকআপ আছে। এখানে রিস্টোর করতে একটি খুলুন, বা এই ফোনে যা আছে তা রেখে তার ব্যাকআপ নিন। দুটোকে একসঙ্গে মেলানো যায় না।';

  @override
  String get cloudNoSignIn =>
      'Google আপনাকে সাইন ইন করাতে পারেনি। ইন্টারনেট আছে কিনা আর এই ফোনে Google অ্যাকাউন্ট আছে কিনা দেখে নিয়ে আবার চেষ্টা করুন।';

  @override
  String get cloudUnsurePassword =>
      'ঠিক ওই মুহূর্তেই কানেকশন কেটে গেছে। এখন পুরোনো বা নতুন, যেকোনো একটি পাসওয়ার্ড কাজ করতে পারে। আরেকবার বদলান, আর তার পরেই লিখে রাখুন।';

  @override
  String get cloudWrongAccount =>
      'এটি অন্য একটি Google অ্যাকাউন্ট। অ্যাকাউন্ট বদলাতে আগে এই ফোনে ব্যাকআপ বন্ধ করুন।';

  @override
  String get cloudFailed => 'কাজটা হয়নি। আবার চেষ্টা করুন।';

  @override
  String get cloudSeeWhat => 'কী করতে হবে দেখুন';

  @override
  String cloudLastWhen(String moment) {
    return 'শেষ ব্যাকআপ: $moment';
  }

  @override
  String momentToday(String time) {
    return 'আজ, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'গতকাল, $time';
  }

  @override
  String get fromGoogle => 'Google থেকে আনুন';

  @override
  String get eraseFilesStay =>
      'আপনার সেভ করা ব্যাকআপ ফাইল যেখানে আছে সেখানেই থাকবে।';

  @override
  String get eraseCloudStays =>
      'ক্লাউডে আপনার ব্যাকআপ থেকে যাবে, ব্যাকআপ ফাইলও। ক্লাউড ব্যাকআপও মুছতে চাইলে আগে “ব্যাকআপ ও ফাইল”-এ গিয়ে সেটা করুন।';

  @override
  String cloudLast(String date) {
    return 'শেষ ব্যাকআপ $date';
  }

  @override
  String get about => 'Spendlight সম্পর্কে';

  @override
  String get aboutBody =>
      'মাসের টাকার প্ল্যান করার একটি ব্যক্তিগত অ্যাপ। ফ্রি ও ওপেন সোর্স, কোনো বিজ্ঞাপন নেই, ট্র্যাকিং নেই, অ্যাকাউন্টও লাগে না।';

  @override
  String get aboutAdvice =>
      'Spendlight আপনাকে হিসাব রাখতে সাহায্য করে। এটি আর্থিক পরামর্শ দেয় না।';

  @override
  String get aboutPrivacy => 'প্রাইভেসি পলিসি';

  @override
  String get aboutPrivacyHint => 'কোথায় কী রাখা হয়, আর কে তা দেখতে পারে';

  @override
  String get aboutSource => 'সোর্স কোড';

  @override
  String get aboutSourceHint =>
      'যে কেউ পড়তে, ব্যবহার করতে আর আরও ভালো করতে পারেন (MIT লাইসেন্স)';

  @override
  String get aboutProblem => 'সমস্যা বা আইডিয়া জানান';

  @override
  String get aboutProblemHint =>
      'সেখানে যা লিখবেন সবাই পড়তে পারবে। আপনার টাকার অঙ্ক লিখবেন না।';

  @override
  String get aboutSecurity => 'নিরাপত্তার সমস্যা জানান';

  @override
  String get aboutLicences => 'যা দিয়ে অ্যাপটি তৈরি, তার লাইসেন্স';

  @override
  String get aboutDeveloper => 'ডেভেলপার';

  @override
  String get opensBrowser => 'ব্রাউজার খুলবে';

  @override
  String get language => 'ভাষা';

  @override
  String get languageIntro =>
      'আপনি যে ভাষা বাছবেন অ্যাপ সেই ভাষাতেই চলবে, লক স্ক্রিন, রিমাইন্ডার আর হোম স্ক্রিনেও। আপনি নিজে যা লিখেছেন তা যেমন আছে তেমনই থাকবে।';

  @override
  String get languageIsNew =>
      'অনুবাদগুলো নতুন, এখনও কোনো মাতৃভাষী এগুলো দেখে দেননি। কিছু শব্দ অদ্ভুত শোনাতে পারে বা ভুল হতে পারে। তারিখ আর টাকার অঙ্ক আপনার ফোনের অঞ্চল অনুযায়ী দেখানো হয়।';

  @override
  String get languageReport => 'ভুল শব্দ জানান';

  @override
  String get setAsideNow => 'আলাদা রাখুন';

  @override
  String twoSentences(String first, String second) {
    return '$first। $second।';
  }

  @override
  String get deviceAuthTitle => 'এটা যে আপনিই, তা দেখান';

  @override
  String get deviceAuthHint => 'ফিঙ্গারপ্রিন্ট, ফেস বা স্ক্রিন লক দিয়ে';

  @override
  String aboutVersion(String version) {
    return 'ভার্সন $version';
  }

  @override
  String get amountHidden => 'টাকার অঙ্ক লুকানো';

  @override
  String get suggestionNo => 'না';

  @override
  String get suggestionStop => 'এগুলো বন্ধ করুন';

  @override
  String get suggestionStopLabel => 'এই ধরনের সাজেশন বন্ধ করুন';

  @override
  String get pinAgain => 'এখন আবার PIN দিতে পারেন';

  @override
  String get iconCoffee => 'কফি';

  @override
  String get iconCar => 'গাড়ি';

  @override
  String get iconFuel => 'পেট্রোল';

  @override
  String get iconTravel => 'বেড়ানো';

  @override
  String get iconClothes => 'জামাকাপড়';

  @override
  String get iconPhone => 'ফোন';

  @override
  String get iconFitness => 'ফিটনেস';

  @override
  String get iconEducation => 'পড়াশোনা';

  @override
  String get iconChildren => 'বাচ্চারা';

  @override
  String get iconPets => 'পোষ্য';

  @override
  String get iconGiving => 'দান';

  @override
  String get iconGames => 'গেম';

  @override
  String get iconSubscriptions => 'সাবস্ক্রিপশন';

  @override
  String get iconWork => 'কাজ';

  @override
  String get suggestions => 'সাজেশন';

  @override
  String get suggestionsIntro =>
      'আপনি যা লিখেছেন তা থেকে এই ফোনেই তৈরি হয়। আপনি ট্যাপ না করা পর্যন্ত কোনো টাকার অঙ্ক সেভ হয় না বা বদলায় না।';

  @override
  String get suggestionsOnPhone => 'এই ফোনেই তৈরি';

  @override
  String get suggestionsAllOn => 'সব চালু';

  @override
  String get suggestionsAllOff => 'সব বন্ধ';

  @override
  String suggestionsSomeOn(int count) {
    return '$countটি চালু';
  }

  @override
  String get suggestionsAdding => 'খরচ যোগ করার সময়';

  @override
  String get suggestionsAhead => 'সামনের জন্য';

  @override
  String get suggestUsualHint => 'এক ট্যাপেই যোগ করা যায়';

  @override
  String get suggestNotesHint => 'নোট পূরণ করে আর তার ক্যাটেগরি বেছে দেয়';

  @override
  String get suggestBillsHint => 'কোনো খরচ বিলের মতো মনে হলে জিজ্ঞাসা করে';

  @override
  String get suggestTwiceHint => 'একই খরচ আগে থেকে থাকলে জানায়';

  @override
  String get suggestLeavesHint => 'সেভ করার আগেই দেখায়';

  @override
  String get suggestRangeHint => 'আপনার গত কয়েক মাস থেকে একটা আন্দাজ';

  @override
  String get suggestMonthlyHint => 'সেগুলোকে বিল করে নিতে বলে';

  @override
  String get suggestAmountsHint =>
      'বিল কপি করার সময় আসলে যত দিয়েছেন সেই অঙ্ক নিতে বলে';

  @override
  String get suggestYearlyHint => 'এগুলোর জন্য টাকা জমানোর কথা মনে করায়';

  @override
  String get suggestUsual => 'আপনার রোজকার খরচ';

  @override
  String get suggestNotes => 'ক্যাটেগরি ও নোট';

  @override
  String get suggestBills => 'দুবার ধরা বিল';

  @override
  String get suggestTwice => 'দুবার যোগ করা খরচ';

  @override
  String get suggestLeaves => 'খরচের পরে হাতে কত থাকবে';

  @override
  String get suggestRange => 'মাস কেমন শেষ হতে পারে';

  @override
  String get suggestMonthly => 'যেসব খরচ বারবার আসে';

  @override
  String get suggestAmounts => 'বিলের অঙ্ক';

  @override
  String get suggestYearly => 'বছরের খরচ';

  @override
  String get suggestionsStop => 'এগুলো বন্ধ করুন';

  @override
  String get suggestionsStopAll => 'সাজেশন বন্ধ করুন';

  @override
  String get suggestionsStopped => 'এগুলো আর দেখা যাবে না।';

  @override
  String get suggestionsAskAgain =>
      'যেগুলোতে “না” বলেছি, সেগুলো আবার জিজ্ঞাসা করুন';

  @override
  String get suggestionsAsksAgain =>
      'Spendlight এগুলো নিয়ে আবার জিজ্ঞাসা করতে পারে।';

  @override
  String get stopUsual => 'রোজকার খরচ দেখানো বন্ধ করুন';

  @override
  String get stopCategories => 'ক্যাটেগরি সাজেশন বন্ধ করুন';

  @override
  String get stopNotes => 'নোটের সাজেশন বন্ধ করুন';

  @override
  String get stopBills => 'বিল নিয়ে জিজ্ঞাসা বন্ধ করুন';

  @override
  String get usual => 'রোজকার';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'কারণ গত $within দিনের মধ্যে $days দিন আপনি এটি যোগ করেছেন।';
  }

  @override
  String get usualHide => 'এটি লুকান';

  @override
  String billTick(String name) {
    return 'টিক দিন: $name';
  }

  @override
  String billTickHint(String date) {
    return 'বিলের শেষ তারিখ $date, আগেই ধরা আছে';
  }

  @override
  String get billTickHintNoDate => 'মেটানো বাকি বিল, আগেই ধরা আছে';

  @override
  String billTicked(String name) {
    return '$name: মেটানো হয়েছে';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved। $time-এও আপনি এটি যোগ করেছেন।';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved। ওই দিনে একই খরচ আগে থেকেই আছে।';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved। এই বিলে মেটানো হয়েছে বলে টিক দেওয়া হয়েছে: $name, $amount।';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date তারিখে আপনি $amount যোগ করেছেন, ক্যাটেগরি $category। সেটা কি এই বিলের টাকা ছিল: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date তারিখে আপনি $amount যোগ করেছেন, ক্যাটেগরি $category। সেটা কি এর টাকা ছিল: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'কারণ $amount-এর বিলটি এখনও মেটানো বাকি, তাই দুটোই ধরা হচ্ছে।';
  }

  @override
  String get countedTwiceYes => 'হ্যাঁ, একই পেমেন্ট';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: মেটানো হয়েছে। আলাদা খরচটি সরানো হয়েছে।';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return 'গত $count বার “$note” ছিল $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '“$note” বেশিরভাগ সময় ছিল $category';
  }

  @override
  String noteWord(String word) {
    return '“$word” শব্দটির জন্য';
  }

  @override
  String noteNotFor(String note) {
    return 'এর জন্য নয়: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'এই মাসে “$note” নামে আরও $countটি খরচ এই ক্যাটেগরিতে আছে: $from',
      zero: 'এই মাসে “$note” নামে আর কোনো খরচ এই ক্যাটেগরিতে নেই: $from',
    );
    return 'এখন ক্যাটেগরি $to। $_temp0।';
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
      other: '$month-এ “$note” নামে আরও $countটি খরচ এই ক্যাটেগরিতে আছে: $from',
      zero: '$month-এ “$note” নামে আর কোনো খরচ এই ক্যাটেগরিতে নেই: $from',
    );
    return 'এখন ক্যাটেগরি $to। $_temp0।';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'সেগুলোও সরান',
      one: 'সেটিও সরান',
      zero: 'সেগুলোও সরান',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$countটি সরানো হয়েছে: $to';
  }

  @override
  String leaves(String amount) {
    return 'হাতে থাকবে $amount';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'কাল থেকে দিনে প্রায় $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'হাতে যা আছে তার চেয়ে $amount বেশি';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'এই লক্ষ্য থেকে দেওয়া হবে: $goal। এই মাস থেকে কিছু কমবে না।';
  }

  @override
  String get search => 'খুঁজুন';

  @override
  String get searchHint => 'নোট, বিল বা টাকার অঙ্ক খুঁজুন';

  @override
  String get searchOften => 'প্রায়ই';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পাওয়া গেছে',
      zero: 'কিছু পাওয়া যায়নি',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found। শেষবার: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found। শেষবার: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” খুঁজে কিছু পাওয়া যায়নি';
  }

  @override
  String get searchNothingHint =>
      'কয়েকটা অক্ষর লিখলেই হবে। ক্যাটেগরি বা মাসের নাম দিয়েও খুঁজতে পারেন।';

  @override
  String get searchClear => 'সার্চ মুছুন';

  @override
  String get searchOver => 'বেশি,বেশী,উপরে,ওপরে,beshi,upore,opore';

  @override
  String get searchUnder => 'কম,নিচে,নীচে,kom,niche,neeche';

  @override
  String get addAgain => 'আজ আবার যোগ করুন';

  @override
  String useAmount(String amount) {
    return '$amount নিন';
  }

  @override
  String get amountSameTwice => 'গত 2 বার এটাই দিয়েছেন';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'গত 3 বারের মাঝেরটি: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'গতবার $month মাসে এটাই ছিল';
  }

  @override
  String get alsoPaid => 'আপনি আরও দিয়েছেন';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'পর পর 3 মাস নিজে যোগ করেছেন';

  @override
  String monthly(String name, String amount, String day) {
    return '$name, প্রতি মাসের $day তারিখ নাগাদ প্রায় $amount। এটিকে বিল করবেন?';
  }

  @override
  String get monthlyReason => 'কারণ পর পর 3 মাস আপনি এটি যোগ করেছেন।';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, $count মাস পর পর প্রায় $amount। এটিকে বিল করবেন?';
  }

  @override
  String seldomReason(int count) {
    return 'কারণ পর পর 3 বার আপনি এটি $count মাস অন্তর যোগ করেছেন।';
  }

  @override
  String get monthlyYes => 'বিল করে নিন';

  @override
  String monthlyDone(String name) {
    return '$name: এখন এটি একটি বিল। হাতে থাকা টাকা একই থাকবে।';
  }

  @override
  String rangeLatest(int count) {
    return 'গত $count মাসের মতো চললে:';
  }

  @override
  String rangeEarlier(int count) {
    return 'আগের $count মাসের মতো চললে:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'শেষে হাতে থাকবে $low থেকে $high';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over বেশি খরচ থেকে $left হাতে থাকা পর্যন্ত';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low থেকে $high বেশি খরচ হবে';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'ওই মাসগুলোর শেষ $days দিনে আপনি $low থেকে $high খরচ করেছেন। মেটানো বাকি বিলগুলো আগেই বাদ দেওয়া হয়েছে।';
  }

  @override
  String rangeGoals(String amount) {
    return 'লক্ষ্যের জন্য যে $amount প্ল্যান করেছেন, তা এখান থেকে এখনও বাদ যায়নি।';
  }

  @override
  String get rangeStop => 'এটি দেখানো বন্ধ করুন';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount। পরেরবারের জন্য প্রতি মাসে একটু করে জমাবেন?';
  }

  @override
  String get yearlyPaidReason =>
      'কারণ ইনসিওরেন্স, ফি আর ট্যাক্স প্রায়ই আবার আসে।';

  @override
  String get yearlySave => 'এর জন্য জমান';

  @override
  String get comingUp => 'সামনে আসছে';

  @override
  String coming(String name, String date, String amount) {
    return '$name: $date নাগাদ আবার আসতে পারে। গত বছর ছিল $amount।';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: $date নাগাদ আবার আসতে পারে। গতবার ছিল $amount।';
  }

  @override
  String comingReason(String month) {
    return 'কারণ গত বছর $month মাসে আপনি এটি দিয়েছিলেন।';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'কারণ এই বছর $month মাসে আপনি এটি দিয়েছিলেন।';
  }

  @override
  String comingReasonTwice(String month) {
    return 'কারণ গত 2 বছরই $month মাসে আপনি এটি দিয়েছিলেন।';
  }

  @override
  String get comingNo => 'এ বছর না';

  @override
  String comingNoTo(String name) {
    return 'এ বছর না: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'এর জন্য জমান: $name';
  }

  @override
  String get updates => 'আপডেট';

  @override
  String get updatesNewSign => 'নতুন ভার্সন';

  @override
  String get updatesJustNow => 'এইমাত্র আপডেট হয়েছে';

  @override
  String get updatesChanged => 'যা যা বদলেছে';

  @override
  String get updatesContinue => 'এগিয়ে যান';

  @override
  String updatesHave(String version, int megabytes) {
    return 'আপনার আছে $version · $megabytes MB';
  }

  @override
  String get updatesNow => 'এখনই আপডেট করুন';

  @override
  String get updatesDone => 'ইনস্টল করার জন্য তৈরি';

  @override
  String get updatesNew => 'নতুন ভার্সন';

  @override
  String get updatesAsk => 'Spendlight কি আপডেট খুঁজে দেখবে?';

  @override
  String get updatesAskBody =>
      'দিনে প্রায় একবার এটি GitHub-এর কাছে সবচেয়ে নতুন ভার্সনের খোঁজ নেয়। তখন GitHub আপনার ফোনের ইন্টারনেট ঠিকানা দেখতে পায়, যেমন যেকোনো ওয়েবসাইট খুললে হয়। আপনার বা আপনার টাকার বিষয়ে কিছুই পাঠানো হয় না।';

  @override
  String get updatesYes => 'হ্যাঁ';

  @override
  String get updatesNo => 'না';

  @override
  String get updatesAnswered =>
      '“সেটিংস”-তে “আপডেট”-এ গিয়ে এটা বদলাতে পারবেন।';

  @override
  String updatesFound(String version) {
    return 'ভার্সন $version এসে গেছে';
  }

  @override
  String get updatesStays =>
      'আপডেটে শুধু অ্যাপটাই বদলায়। আপনার ডেটা থেকে যায়।';

  @override
  String get updatesSee => 'নতুন কী আছে';

  @override
  String get updatesSkip => 'এই ভার্সন বাদ দিন';

  @override
  String get updatesSkipped =>
      'এই ভার্সন আপনি বাদ দিয়েছেন, তাই হোমে এর কথা বলা হয় না।';

  @override
  String get updatesInstall => 'ইনস্টল করুন';

  @override
  String get updatesNewest => 'আপনার কাছে সবচেয়ে নতুন ভার্সনই আছে';

  @override
  String get updatesNever => 'Spendlight এখনও নতুন ভার্সন খুঁজে দেখেনি।';

  @override
  String updatesLooked(String moment) {
    return 'শেষবার দেখা হয়েছে: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'ভার্সন $version-এ এই ফোনের জন্য কোনো ফাইল নেই';
  }

  @override
  String get updatesNotForPhoneBody =>
      'যেটি আছে, সেটিই ব্যবহার করতে থাকতে পারেন।';

  @override
  String get updatesCheck => 'এখনই দেখুন';

  @override
  String get updatesLooking => 'নতুন ভার্সন খোঁজা হচ্ছে';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytes MB-এর মধ্যে $received';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent শতাংশ ডাউনলোড হয়েছে';
  }

  @override
  String get updatesMeanwhile =>
      'এর মধ্যে Spendlight ব্যবহার করতে পারেন। শেষ না হওয়া পর্যন্ত খোলা রাখুন।';

  @override
  String get updatesChecking => 'ফাইল পরীক্ষা করা হচ্ছে';

  @override
  String get updatesCheckingBody =>
      'ফাইলটি সম্পূর্ণ হতে হবে আর Spendlight-এর হতে হবে।';

  @override
  String get updatesAllow => 'আগে ফোনে এর অনুমতি দিতে হবে';

  @override
  String get updatesAllowBody =>
      'পরের পেজে Spendlight-কে অ্যাপ ইনস্টল করার অনুমতি দিন, তারপর ফিরে আসুন। এটি শুধু নিজের আপডেটই ইনস্টল করে।';

  @override
  String updatesInstalling(String version) {
    return 'ভার্সন $version ইনস্টল হচ্ছে';
  }

  @override
  String get updatesInstallingBody =>
      'ইনস্টল করার আগে ফোন আপনাকে জিজ্ঞাসা করবে। তারপর Spendlight বন্ধ হয়ে যাবে, আর আপনার ডেটা থেকে যাবে।';

  @override
  String get updatesOnGitHub => 'GitHub-এ আরও দেখুন';

  @override
  String get updatesNoNotes => 'এই ভার্সনের জন্য কিছু লেখা নেই।';

  @override
  String get updatesTurnOn => 'আপডেট খুঁজুন';

  @override
  String get updatesTurnOnHint => 'দিনে প্রায় একবার, অ্যাপ খোলা থাকলে';

  @override
  String get updatesPrivacy =>
      'আপডেট আসে GitHub থেকে। তখন GitHub আপনার ফোনের ইন্টারনেট ঠিকানা দেখতে পায়, যেমন যেকোনো ওয়েবসাইট খুললে হয়। আপনার বা আপনার টাকার বিষয়ে কিছুই পাঠানো হয় না।';

  @override
  String get updatesBackup => 'আগে একটি ব্যাকআপ সেভ করুন';

  @override
  String get updatesBackupHint => 'গত এক সপ্তাহের কোনো Google ব্যাকআপ নেই';

  @override
  String get updatesElsewhere =>
      'Spendlight-এর এই কপি আপডেট খোঁজে না। যেখান থেকে ইনস্টল করেছেন, নতুন ভার্সন সেখান থেকেই আসে।';

  @override
  String get updatesOffline =>
      'কানেকশন নেই। ইন্টারনেট দেখে নিয়ে আবার চেষ্টা করুন।';

  @override
  String get updatesTooOften =>
      'এই নেটওয়ার্ক থেকে GitHub-এর কাছে খুব বেশিবার খোঁজ নেওয়া হয়েছে। এক ঘণ্টা পরে আবার চেষ্টা করুন।';

  @override
  String get updatesUnexpected => 'কাজটা হয়নি। পরে আবার চেষ্টা করুন।';

  @override
  String get updatesWrongFile =>
      'ফাইলটি নষ্ট ছিল বা Spendlight-এর ছিল না, তাই মুছে ফেলা হয়েছে। কিছুই ইনস্টল হয়নি। আবার চেষ্টা করুন।';

  @override
  String get updatesNoRoom =>
      'এই ফোনে যথেষ্ট জায়গা নেই। কিছু জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get updatesBlocked =>
      'আপনার ফোন এটি ইনস্টল করেনি। আবার চেষ্টা করুন। ফোনটি অন্য কেউ দেখাশোনা করলে তাঁকে জিজ্ঞাসা করুন।';

  @override
  String get updatesConflict =>
      'আপনার ফোন বলছে, যে ভার্সনটি আছে তার সঙ্গে এই ভার্সন মিলছে না। আপনার ডেটা নিরাপদ আছে। অ্যাপটি সরিয়ে ফেলবেন না, কারণ তাতে আপনার ডেটা মুছে যাবে। “Spendlight সম্পর্কে” পেজ থেকে আমাদের এটা জানান।';

  @override
  String get updatesIncompatible =>
      'এই ভার্সন এই ফোনে চলে না, তাই ফাইলটি মুছে ফেলা হয়েছে। যেটি আছে, সেটিই ব্যবহার করতে থাকতে পারেন।';

  @override
  String get updatesBusy =>
      'আপনার ফোন এখনও আগেরবারের কাজ নিয়ে ব্যস্ত। এক মিনিট অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get settingsAbout => 'অ্যাপ সম্পর্কে';

  @override
  String get live => 'চোখের সামনে রাখা খরচ';

  @override
  String get liveKeep => 'চোখের সামনে রাখুন';

  @override
  String get liveKeepHint => 'কত খরচ হলো তা নোটিফিকেশনে দেখাবে';

  @override
  String get liveOn => 'এখন সামনে আছে';

  @override
  String get liveOnHint => 'এখন সামনে আছে। শেষ করতে ট্যাপ করুন';

  @override
  String liveToday(String name) {
    return '$name, আজ';
  }

  @override
  String liveSpent(String spent) {
    return '$spent খরচ';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budget-এর মধ্যে $spent খরচ';
  }

  @override
  String get liveEnd => 'শেষ করুন';

  @override
  String get liveShopping => 'কেনাকাটা';

  @override
  String get liveShoppingHint => 'শুধু এখনকার জন্য লিমিট';

  @override
  String get liveShoppingBody =>
      'এখন থেকে যে খরচ যোগ করবেন তা এতে গোনা হবে। আপনার অন্য লিমিট যেমন আছে তেমনই থাকবে।';

  @override
  String get liveLimit => 'এখনকার লিমিট';

  @override
  String get liveShows =>
      'আপনি অন্য অ্যাপ ব্যবহার করার সময় একটি নোটিফিকেশন এটি দেখায়, Spendlight লক থাকলেও। আপনার স্ক্রিন যে-ই দেখবে সে-ই পড়তে পারবে। তখন এটি আপনার এনক্রিপ্ট করা ডেটার বাইরে রাখা হয়।';

  @override
  String liveEndsAfter(String date) {
    return '“শেষ করুন” ট্যাপ করলে বা সোয়াইপ করে সরালে এটি শেষ হয়, আর $date পার হলে নিজে থেকেই।';
  }

  @override
  String get liveEndsTonight =>
      '“শেষ করুন” ট্যাপ করলে বা সোয়াইপ করে সরালে এটি শেষ হয়, আর মাঝরাতে নিজে থেকেই।';

  @override
  String get liveLock => 'লক স্ক্রিনে দেখান';

  @override
  String get liveLockHint => 'নইলে ফোন লক থাকলে এটি দেখা যায় না';

  @override
  String get liveReplaces => 'এখন যা সামনে আছে তা এতে শেষ হয়ে যাবে।';

  @override
  String get liveAppHides =>
      '“সেটিংস”-তে “টাকার অঙ্ক লুকান” চালু আছে, তাই কোনো অঙ্ক দেখানো হয় না।';

  @override
  String get liveBlocked =>
      'আপনার ফোন Spendlight-কে এটি দেখাতে দিচ্ছে না। ফোনের সেটিংসে নোটিফিকেশনের অনুমতি দিন, তারপর আবার চেষ্টা করুন।';

  @override
  String get liveOver => 'এটি শেষ হয়ে গেছে, তাই সামনে রাখার কিছু নেই।';

  @override
  String get numberKeys => 'নম্বর বোতাম';

  @override
  String get typeLine => 'এক লাইনে লিখুন';

  @override
  String get lineExample => 'চা 20';

  @override
  String get lineLabel => 'কী কিনলেন আর কত টাকা';

  @override
  String get lineUsual => 'ট্যাপ করলেই যোগ হবে';

  @override
  String get lineOther => 'অন্য ক্যাটেগরি?';

  @override
  String get lineNewWord =>
      'নতুন শব্দ। ক্যাটেগরিতে ট্যাপ করে সেভ করুন, এটি মনে থাকবে।';

  @override
  String get lineNeedsAmount => 'সেভ করতে টাকার অঙ্ক লিখুন';

  @override
  String lineUnclear(String sign) {
    return 'কোনটি টাকার অঙ্ক? তার আগে $sign লিখুন।';
  }

  @override
  String get allCategories => 'সব';

  @override
  String get split => 'ভাগ করুন';

  @override
  String get startWithout => 'অ্যাকাউন্ট ছাড়াই শুরু করুন';

  @override
  String get lastStep => 'শেষ ধাপ';

  @override
  String get protectTitle => 'আপনার হিসাব সুরক্ষিত রাখুন';

  @override
  String get protectBody =>
      'এই অ্যাপে লক রাখা ভালো। টাকার অঙ্ক শুধু আপনিই দেখবেন।';

  @override
  String get fingerprintOrFace => 'ফিঙ্গারপ্রিন্ট বা ফেস';

  @override
  String get fingerprintHint => 'ছুঁলেই খুলে যায়';

  @override
  String digitPin(int digits) {
    return '$digits সংখ্যার PIN';
  }

  @override
  String get digitPinHint => 'ফিঙ্গারপ্রিন্ট কাজ না করলে';

  @override
  String get turnOnLock => 'লক চালু করুন';

  @override
  String get touchOrPin => 'সেন্সর ছুঁয়ে দেখুন বা আপনার PIN দিন';

  @override
  String get homeUsual => 'যা প্রায়ই কেনেন তা দেখান';

  @override
  String get homeUsualHint =>
      'নাম আর দাম সহ তিনটি পর্যন্ত জিনিস, এক ট্যাপে যোগ করার জন্য';

  @override
  String get homeWithoutPin => 'PIN ছাড়া যোগ করুন';

  @override
  String get homeWithoutPinHint =>
      'তখন এই আনলক করা ফোন যার হাতে থাকবে সে এখানে খরচ যোগ করতে পারবে, কিন্তু Spendlight খুলতে পারবে না';

  @override
  String get homeAdded => 'যোগ হয়েছে';

  @override
  String homeAddedWhat(String what) {
    return 'যোগ হয়েছে: $what';
  }

  @override
  String get homeWaiting => 'বাকি আছে, নতুন খরচ ছাড়া';

  @override
  String get homeAddHow => 'কী কিনলেন আর কত দাম, লিখুন';

  @override
  String get homeAddPick => 'সেভ করতে এর ক্যাটাগরিতে ট্যাপ করুন';

  @override
  String homeAddOn(String category) {
    return '$category, আজ';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি খরচ যোগ হয়েছে',
      zero: '0টি খরচ যোগ হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'হোম স্ক্রিনের একটি খরচ পড়া যায়নি। দয়া করে আবার যোগ করুন।';

  @override
  String liveWaiting(String text) {
    return '$text, নতুন খরচ ছাড়া';
  }

  @override
  String get cloudHow => 'এটি কীভাবে খুলবে?';

  @override
  String get cloudHowBody => 'প্রতিটি নতুন ফোনে এটি একবার লাগবে।';

  @override
  String get cloudHowRow => 'এটি কীভাবে খোলে';

  @override
  String get cloudPinEasy => 'মনে রাখা সহজ';

  @override
  String get cloudPinOpens => 'আপনার Google অ্যাকাউন্ট আর এই PIN দিয়ে খোলে';

  @override
  String get cloudPinLost => 'ভুলে গেলেন? অ্যাপেই রিসেট করা যায়';

  @override
  String get cloudPinSeen => 'যারা ব্যাকআপ চালায়, তারা চাইলে এটি খুলতে পারে';

  @override
  String get cloudPinPhones =>
      'আগে আপনার অন্য ফোনগুলোয় Spendlight আপডেট করুন। কেউ নতুন PIN চাইলে পুরোনো ভার্সন আপনাকে জানাতে পারে না।';

  @override
  String get cloudPasswordStrong => 'সবচেয়ে মজবুত';

  @override
  String get cloudPasswordOnly => 'পাসওয়ার্ড ছাড়া কেউ এটি খুলতে পারে না';

  @override
  String get cloudPasswordLost => 'ভুলে গেলে শেষ, কেউ রিসেট করতে পারে না';

  @override
  String get cloudOnlyPassword =>
      'এখন শুধু পাসওয়ার্ড বাছা যায়। অন্য কোনো দিন আবার চেষ্টা করুন।';

  @override
  String get cloudPin => 'আপনার ব্যাকআপ PIN';

  @override
  String cloudPinBody(int digits) {
    return 'ব্যাকআপের জন্য আপনার বাছা $digitsটি সংখ্যা';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other:
          'অনেকবার ভুল PIN দেওয়া হয়েছে। $hours ঘণ্টা পরে আবার চেষ্টা করুন।',
      zero: 'অনেকবার ভুল PIN দেওয়া হয়েছে। এখন আবার চেষ্টা করুন।',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 বার ভুল PIN দেওয়া হয়েছে। এই PIN দিয়ে আর কিছু খুলবে না, তাই নতুন PIN লাগবে।';

  @override
  String cloudPinBusy(String time) {
    return 'অন্য একটি ফোন ব্যাকআপ খোলার চেষ্টা করছে। অপেক্ষা করুন: $time।';
  }

  @override
  String get cloudPinBusyOften =>
      'অন্য একটি ফোন বারবার ব্যাকআপ খোলার চেষ্টা করছে। পরে আসুন।';

  @override
  String get cloudBusyLock =>
      'অন্য একটি ফোন ব্যাকআপ খোলার চেষ্টা করছে। 2 মিনিট পরে আবার চেষ্টা করুন।';

  @override
  String get cloudPinForgot => 'ব্যাকআপ PIN ভুলে গেছেন';

  @override
  String get cloudHasPhone => 'ব্যাকআপ চালু থাকা ফোন আপনার কাছে আছে';

  @override
  String cloudHasPhoneBody(String path) {
    return 'সেই ফোনে: $path। পুরোনো PIN লাগবে না, শুধু আপনার আঙুল বা অ্যাপের PIN।';
  }

  @override
  String get cloudNoPhone => 'ব্যাকআপ চালু থাকা ফোন আপনার কাছে নেই';

  @override
  String get cloudNoPhoneBody =>
      'এখানে নতুন PIN চান। 3 দিন পরে সেটি বাছতে পারবেন।';

  @override
  String get cloudNoPhoneTold =>
      'ততদিন এই ব্যাকআপ থাকা আপনার অন্য ফোনগুলোকে জানানো হয়, আর তারা এটি থামাতে পারে।';

  @override
  String get cloudAskPin => 'নতুন PIN চান';

  @override
  String get cloudShutNote => '10 বার ভুল PIN দিলে ব্যাকআপ এক দিন বন্ধ থাকে।';

  @override
  String get cloudAsked => 'আপনি নতুন PIN চেয়েছেন';

  @override
  String cloudAskedFrom(String moment) {
    return 'বাছতে পারবেন এই সময় থেকে: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 দিন হয়ে গেছে। আগে দেখবেন ব্যাকআপে কী আছে, তারপর নতুন PIN বাছবেন।';

  @override
  String get cloudChoosePin => 'নতুন PIN বাছুন';

  @override
  String get cloudAskedStopped =>
      'এই ব্যাকআপ থাকা অন্য একটি ফোন এটি থামিয়ে দিয়েছে। আপনি আবার চাইতে পারেন।';

  @override
  String cloudAskedOther(String moment) {
    return 'অন্য একটি ফোন আগেই নতুন PIN-এর জন্য অপেক্ষা করছে। চেয়েছিল: $moment। এখানে চাইলে ওই ফোনকে আবার শুরু করতে হবে।';
  }

  @override
  String get cloudAskedReplaced =>
      'এরপর অন্য একটি ফোন নতুন PIN চেয়েছে, তাই আপনার 3 দিন আর গোনা হবে না।';

  @override
  String get cloudAskedOver =>
      'আপনি চাওয়ার পরে কেউ নতুন PIN বেছেছে। আপনিই হলে ফিরে গিয়ে সেটি দিন।';

  @override
  String get cloudIsYours => 'এটি কি আপনার ব্যাকআপ?';

  @override
  String get cloudIsYoursBody =>
      'তারিখ আর সংখ্যাগুলো দেখুন। আপনার Google অ্যাকাউন্ট আছে এমন অন্য কেউ এখানে আলাদা ব্যাকআপ রেখে থাকতে পারে।';

  @override
  String get cloudIsMine => 'হ্যাঁ, এটি আমার';

  @override
  String get cloudNotMine => 'না, এটি আমার নয়';

  @override
  String get cloudOpensNothing =>
      'এটি দিয়ে কোনো ব্যাকআপ খোলে না। ক্লাউড ব্যাকআপ মুছে নতুন করে শুরু করুন।';

  @override
  String get cloudNewPin => 'ব্যাকআপ PIN';

  @override
  String get cloudPinChanged => 'ব্যাকআপ PIN সেট হয়েছে';

  @override
  String get cloudUnsurePin =>
      'ঠিক ওই মুহূর্তেই কানেকশন কেটে গেছে। এখন পুরোনো বা নতুন, যেকোনো একটি PIN কাজ করতে পারে। ইন্টারনেট এলে আবার চেষ্টা করুন।';

  @override
  String get cloudUnchecked => 'আপনার নতুন PIN এখনও যাচাই হয়নি';

  @override
  String get cloudUncheckedBody =>
      'এটি দিয়ে ব্যাকআপ খোলে কি না, এই ফোন এখনও দেখতে পারেনি। ততক্ষণ পুরোনো PIN বা পাসওয়ার্ড মনে রাখুন।';

  @override
  String get cloudCheckNow => 'এখনই যাচাই করুন';

  @override
  String get cloudPinFailed =>
      'নতুন PIN দিয়ে ব্যাকআপ খোলে না। এখনই অন্য PIN বা পাসওয়ার্ড বাছুন, না হলে কোনো নতুন ফোন এটি খুলতে পারবে না।';

  @override
  String get cloudPinUndone =>
      'PIN সেট করা যায়নি। আপনার ব্যাকআপ পাসওয়ার্ডই এখনও চলবে।';

  @override
  String get cloudPinTaken =>
      'একই সময়ে অন্য কেউ এই PIN দিয়ে চেষ্টা করেছে, তাই এটি নিরাপদ নয়। অন্য একটি বাছুন।';

  @override
  String get cloudForeign =>
      'ব্যাকআপের PIN এমন কেউ সেট করেছে যার কাছে আপনার চাবি নেই। সেটি সরাতে নিজের PIN বাছুন।';

  @override
  String get cloudForeignGo => 'অন্য লকটি সরান';

  @override
  String get cloudForeignBody =>
      'এখন যে PIN চলছে, তা আপনার ব্যাকআপের চাবি ছাড়াই সেট হয়েছে, মানে ব্যাকআপ থাকা কোনো ফোন থেকে নয়। এই ফোন সেটি সরিয়ে আপনারটি সেট করতে পারে। আপনার ব্যাকআপ থাকবে। আপনার Google অ্যাকাউন্টের পাসওয়ার্ডও বদলান।';

  @override
  String get cloudWish => 'কেউ নতুন ব্যাকআপ PIN চেয়েছে';

  @override
  String cloudWishBody(String asked, String due) {
    return 'চাওয়া হয়েছে: $asked\nআপনার ব্যাকআপ খুলবে এই সময় থেকে: $due\nআপনি না হলে এটি থামান, আর আপনার Google অ্যাকাউন্টের পাসওয়ার্ড বদলান।';
  }

  @override
  String get cloudWishStop => 'এটি থামান';

  @override
  String get cloudWishStopped => 'থামানো হয়েছে। PIN আগেরটিই থাকছে।';

  @override
  String get cloudOther => 'ব্যাকআপ এখন অন্যভাবে খোলে';

  @override
  String get cloudOtherBody =>
      'অন্য একটি ফোনে এর PIN বা পাসওয়ার্ড বদলানো হয়েছে। সেটি কি আপনি ছিলেন?';

  @override
  String get cloudOtherYes => 'হ্যাঁ, আমিই ছিলাম';

  @override
  String get cloudOtherNo => 'না, নতুন বাছুন';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count বার ভুল PIN দেওয়া হয়েছে',
      zero: '$count বার ভুল PIN দেওয়া হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'অন্য একটি ফোনে, যেটি আপনার ব্যাকআপ খুলতে চেয়েছিল। আপনি না হলে PIN বদলান।';

  @override
  String get occasionsAll => 'সব তারিখ';

  @override
  String occasionsAllBody(String year) {
    return 'উৎসব ও আপনার অনুষ্ঠান, $year পর্যন্ত';
  }

  @override
  String get festivalsFilled => 'তারিখ নিজে থেকেই আসে';

  @override
  String get festivalsFilledBody =>
      'Event Counter-এর যাচাই করা একই তালিকা থেকে';

  @override
  String get festivalsWhose => 'কোন উৎসব';

  @override
  String get festivalsWhoseBody =>
      'কাদের উৎসব দেখাবে তা বেছে নিন। আপনি নিজে যা প্ল্যান করেন, তা সবসময় থাকে।';

  @override
  String get festivalsNobody => 'কোনোটিই নয়';

  @override
  String get festivalsNothing =>
      'আপনি কাদের উৎসব পালন করেন তা বেছে নিন, বা নিজের অনুষ্ঠান যোগ করুন।';

  @override
  String get festivalPlan => 'প্ল্যান করুন';

  @override
  String get festivalSave => 'এর জন্য জমান';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount প্ল্যান করা';
  }

  @override
  String festivalAround(String date) {
    return '$date নাগাদ';
  }

  @override
  String festivalExpected(String date) {
    return '$date, সম্ভাব্য';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count দিন',
      one: 'আগামীকাল',
      zero: 'আজ',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'গতবার আপনার খরচ';

  @override
  String get againTitle => 'আবার একই প্ল্যান করবেন?';

  @override
  String againWith(String amount) {
    return '$amount দিয়ে প্ল্যান করুন';
  }

  @override
  String get againPlain => 'এগুলির প্ল্যান করুন';

  @override
  String get againEmpty => 'খালি থেকে শুরু করুন';

  @override
  String get againNothing => 'গতবার কিছু দেওয়া হয়নি';

  @override
  String againOffer(String amount) {
    return 'গতবার $amount খরচ হয়েছিল। প্রতিটি অঙ্ক বদলানো যায়।';
  }

  @override
  String get againEdit => 'নাম বা দিন বদলান';

  @override
  String againDone(String name) {
    return '$name: প্ল্যান করা হয়েছে';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month পর্যন্ত মাসে $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'এই মাস ধরে $count মাস।',
      one: 'এর জন্য শুধু এই মাসটাই আছে।',
      zero: 'আর কোনো মাস বাকি নেই।',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'এটি $years বছরে একবার আসে, তাই এখনই শুরু করা ভালো।';
  }

  @override
  String get earlyNoBudget => 'আগে বাজেট ঠিক করুন';

  @override
  String get earlyNoBudgetBody =>
      'অ্যাপ কখনও নিজে থেকে অঙ্ক বানায় না। আপনার বাজেট থেকে মাসে কত আলাদা রাখতে হবে তা হিসাব করে।';

  @override
  String get earlyBudget => 'বাজেট ঠিক করুন';

  @override
  String get earlyChange => 'অঙ্ক বদলান';

  @override
  String earlySetAside(String amount, String month) {
    return '$month মাসের জন্য $amount আলাদা রাখুন';
  }

  @override
  String earlyDone(String month) {
    return '$month মাসের ভাগ আলাদা রাখা হয়েছে।';
  }

  @override
  String get earlyOtherGoal => 'আগের কোনো লক্ষ্য ব্যবহার করুন';

  @override
  String earlyGoalLess(String amount) {
    return 'লক্ষ্যের অঙ্ক এখনও $amount';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'এই অনুষ্ঠানের জন্য $amount লাগবে।';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'এটা $amount করুন';
  }

  @override
  String get earlySaved => 'এ পর্যন্ত জমেছে';

  @override
  String get monthFestivals => 'এই মাসের উৎসব';

  @override
  String monthFestivalsIn(String month) {
    return 'উৎসব: $month';
  }

  @override
  String get sectionFestivals => 'উৎসব';

  @override
  String get sectionFestivalsHint =>
      'আপনার প্ল্যান, আর তার জন্য কত আলাদা রাখা আছে';

  @override
  String get festivalKept => 'আলাদা রাখা আছে';

  @override
  String get festivalKeep => 'আলাদা রাখুন';

  @override
  String get festivalLikeLast => 'গতবারের মতো?';

  @override
  String get festivalsKeptNote => 'উৎসবের টাকা আগেই আলাদা রাখা আছে';

  @override
  String keepTitle(String name) {
    return 'আলাদা রাখুন: $name';
  }

  @override
  String get keepBody =>
      'এটি এই অনুষ্ঠানের লক্ষ্যে যায়, তাই এই মাসে খরচের জন্য আর থাকে না।';

  @override
  String keepAmount(String amount) {
    return '$amount আলাদা রাখুন';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: সঠিক তারিখ $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: সম্ভাব্য তারিখ $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'আপনার প্ল্যান $date তারিখের। ঠিক দিনে সরাবেন?';
  }

  @override
  String get festivalMoveDo => 'তারিখ বদলান';

  @override
  String get festivalMoveKeep => 'আমার তারিখ রাখুন';

  @override
  String festivalMoved(String name, String date) {
    return '$name: এখন $date';
  }

  @override
  String get festivalDayKnown => 'দিনটি উৎসবের যাচাই করা তালিকা থেকে নেওয়া।';

  @override
  String get festivalDayExpected =>
      'দিনটি সম্ভাব্য, এখনও ঘোষণা হয়নি, তাই বদলাতে পারে।';

  @override
  String festivalDayOpen(String date) {
    return 'এখন শুধু এটুকু জানা আছে: $date। একটি দিন দিয়ে শুরু করুন, পরে বদলানো যাবে।';
  }

  @override
  String get suggestFestivals => 'উৎসবে সাহায্য';

  @override
  String get suggestFestivalsHint => 'গতবারের খরচ, আলাদা রাখার টাকা আর ঠিক দিন';

  @override
  String get festivalsOfTelugu => 'তেলুগু';

  @override
  String get festivalsOfTamil => 'তামিল';

  @override
  String get festivalsOfKannada => 'কন্নড়';

  @override
  String get festivalsOfMalayalam => 'মালয়ালম';

  @override
  String get festivalsOfMarathi => 'মারাঠি';

  @override
  String get festivalsOfBengali => 'বাঙালি';

  @override
  String get festivalsOfHindi => 'হিন্দি';

  @override
  String get festivalsOfSikh => 'শিখ';

  @override
  String get festivalsOfIslam => 'ইসলাম';

  @override
  String get festivalsOfChristian => 'খ্রিস্টান';

  @override
  String get festivalsOfBuddhist => 'বৌদ্ধ';

  @override
  String get festivalsOfJain => 'জৈন';

  @override
  String get festivalsOfIndia => 'সারা ভারত';

  @override
  String get festivalsOfWorld => 'সারা বিশ্ব';

  @override
  String get festivalUgadi => 'উগাদি';

  @override
  String get festivalGudiPadwa => 'গুড়ি পড়ওয়া';

  @override
  String get festivalRamaNavami => 'রাম নবমী';

  @override
  String get festivalMahavirJayanti => 'মহাবীর জয়ন্তী';

  @override
  String get festivalAkshayaTritiya => 'অক্ষয় তৃতীয়া';

  @override
  String get festivalBuddhaPurnima => 'বুদ্ধ পূর্ণিমা';

  @override
  String get festivalRathYatra => 'রথযাত্রা';

  @override
  String get festivalBonalu => 'বোনালু';

  @override
  String get festivalVaralakshmiVratam => 'বরলক্ষ্মী ব্রত';

  @override
  String get festivalRakshaBandhan => 'রাখি বন্ধন';

  @override
  String get festivalJanmashtami => 'জন্মাষ্টমী';

  @override
  String get festivalHartalikaTeej => 'হরতালিকা তীজ';

  @override
  String get festivalGaneshChaturthi => 'গণেশ চতুর্থী';

  @override
  String get festivalBathukamma => 'বাতুকাম্মা';

  @override
  String get festivalNavratri => 'নবরাত্রি';

  @override
  String get festivalDurgaPuja => 'দুর্গাপুজো';

  @override
  String get festivalDasara => 'দশেরা';

  @override
  String get festivalKarwaChauth => 'করওয়া চৌথ';

  @override
  String get festivalDiwali => 'দীপাবলি';

  @override
  String get festivalBhaiDooj => 'ভাইফোঁটা';

  @override
  String get festivalChhathPuja => 'ছট পুজো';

  @override
  String get festivalGuruNanakJayanti => 'গুরু নানক জয়ন্তী';

  @override
  String get festivalGuruGobindSinghJayanti => 'গুরু গোবিন্দ সিং জয়ন্তী';

  @override
  String get festivalVasantPanchami => 'সরস্বতী পুজো';

  @override
  String get festivalMahaShivaratri => 'মহাশিবরাত্রি';

  @override
  String get festivalHoli => 'হোলি';

  @override
  String get festivalSankranti => 'মকর সংক্রান্তি';

  @override
  String get festivalPongal => 'পোঙ্গল';

  @override
  String get festivalTamilNewYear => 'তামিল নববর্ষ';

  @override
  String get festivalVishu => 'বিষু';

  @override
  String get festivalVaisakhi => 'বৈশাখী';

  @override
  String get festivalPohelaBoishakh => 'পয়লা বৈশাখ';

  @override
  String get festivalOnam => 'ওনাম';

  @override
  String get festivalRamadan => 'রমজান';

  @override
  String get festivalEidAlFitr => 'ঈদুল ফিতর';

  @override
  String get festivalEidAlAdha => 'ঈদুল আজহা';

  @override
  String get festivalAshura => 'মহরম';

  @override
  String get festivalMilad => 'মিলাদুন্নবী';

  @override
  String get festivalGoodFriday => 'গুড ফ্রাইডে';

  @override
  String get festivalEaster => 'ইস্টার';

  @override
  String get festivalLunarNewYear => 'চিনা নববর্ষ';

  @override
  String get festivalHanukkah => 'হানুক্কা';

  @override
  String get festivalParsiNewYear => 'পারসি নববর্ষ';

  @override
  String get festivalMothersDay => 'মাতৃ দিবস';

  @override
  String get festivalFathersDay => 'পিতৃ দিবস';

  @override
  String get festivalNewYear => 'ইংরেজি নববর্ষ';

  @override
  String get festivalRepublicDay => 'প্রজাতন্ত্র দিবস';

  @override
  String get festivalValentinesDay => 'ভ্যালেন্টাইনস ডে';

  @override
  String get festivalWomensDay => 'নারী দিবস';

  @override
  String get festivalAmbedkarJayanti => 'আম্বেদকর জয়ন্তী';

  @override
  String get festivalMaharashtraDay => 'মহারাষ্ট্র দিবস';

  @override
  String get festivalTelanganaDay => 'তেলেঙ্গানা দিবস';

  @override
  String get festivalIndependenceDay => 'স্বাধীনতা দিবস';

  @override
  String get festivalTeachersDay => 'শিক্ষক দিবস';

  @override
  String get festivalKannadaRajyotsava => 'কন্নড় রাজ্যোৎসব';

  @override
  String get festivalKeralaPiravi => 'কেরল দিবস';

  @override
  String get festivalChildrensDay => 'শিশু দিবস';

  @override
  String get festivalChristmas => 'বড়দিন';

  @override
  String get festivalMedaramJatara => 'মেদারম যাত্রা';

  @override
  String get festivalMahamaham => 'মহামহম';

  @override
  String get festivalMahamastakabhisheka => 'মহামস্তকাভিষেক';

  @override
  String get festivalKumbhHaridwar => 'কুম্ভমেলা, হরিদ্বার';

  @override
  String get festivalKumbhNashik => 'কুম্ভমেলা, নাসিক';

  @override
  String get festivalKumbhPrayagraj => 'কুম্ভমেলা, প্রয়াগরাজ';

  @override
  String get festivalKumbhUjjain => 'কুম্ভমেলা, উজ্জয়িনী';

  @override
  String get festivalPushkaraluBhima => 'ভীমা পুষ্করম';

  @override
  String get festivalPushkaraluGanga => 'গঙ্গা পুষ্করম';

  @override
  String get festivalPushkaraluGodavari => 'গোদাবরী পুষ্করম';

  @override
  String get festivalPushkaraluKaveri => 'কাবেরী পুষ্করম';

  @override
  String get festivalPushkaraluKrishna => 'কৃষ্ণা পুষ্করম';

  @override
  String get festivalPushkaraluNarmada => 'নর্মদা পুষ্করম';

  @override
  String get festivalPushkaraluPranahita => 'প্রাণহিতা পুষ্করম';

  @override
  String get festivalPushkaraluPushkaravahini => 'পুষ্করবাহিনী পুষ্করম';

  @override
  String get festivalPushkaraluSaraswati => 'সরস্বতী পুষ্করম';

  @override
  String get festivalPushkaraluSindhu => 'সিন্ধু পুষ্করম';

  @override
  String get festivalPushkaraluTungabhadra => 'তুঙ্গভদ্রা পুষ্করম';

  @override
  String get festivalPushkaraluYamuna => 'যমুনা পুষ্করম';

  @override
  String liveOf(String budget) {
    return '$budget-এর মধ্যে';
  }

  @override
  String get liveSpentWord => 'খরচ';

  @override
  String liveOverBy(String amount) {
    return '$amount বেশি';
  }

  @override
  String liveNext(String cost) {
    return 'এরপর: $cost';
  }

  @override
  String get liveDetails => 'শেষ খরচগুলো দেখান';

  @override
  String get liveDetailsHint => 'নাম আর দাম সহ, তিনটি পর্যন্ত';

  @override
  String get liveDetailsNextHint => 'নাম আর দাম সহ তিনটি পর্যন্ত, আর পরের খরচ';

  @override
  String get liveWaitingRest => 'নতুন খরচ ছাড়া';

  @override
  String get widgetAdd => 'যোগ করুন';

  @override
  String get widgetTodayAbout => 'আজ আর কত খরচ করা যায়';

  @override
  String get widgetBill => 'পরের বিল';

  @override
  String get widgetBillAbout => 'সেখানেই মেটানো বলে চিহ্নিত করুন';

  @override
  String get widgetQuick => 'চটপট যোগ';

  @override
  String get widgetQuickAbout => 'নিয়মিত খরচের চারটি ধরন';

  @override
  String get widgetGoalsAbout => 'কোন লক্ষ্য কতটা এগিয়েছে';

  @override
  String get widgetOccasion => 'উৎসব বা বেড়ানো';

  @override
  String get widgetOccasionAbout => 'বাকি দিন আর বাজেট';

  @override
  String get widgetWeek => 'এই সপ্তাহে';

  @override
  String get widgetWeekAbout => 'সাত দিন, ছোট ছোট দণ্ডে';

  @override
  String get widgetFestivals => 'এই মাসের উৎসব';

  @override
  String get widgetFestivalsAbout => 'তারিখ আর বাজেট সহ';

  @override
  String get widgetWhere => 'টাকা কোথায় গেল';

  @override
  String get widgetWhereAbout => 'সবচেয়ে বেশি খরচ কীসে';

  @override
  String widgetWhereIn(String month) {
    return 'টাকা কোথায় গেল: $month';
  }

  @override
  String get widgetSplit => 'দেনা-পাওনা';

  @override
  String get widgetSplitAbout => 'কে কাকে টাকা দেবে';

  @override
  String get widgetLoan => 'ঋণ';

  @override
  String get widgetLoanAbout => 'কতটা ঋণ বাকি';

  @override
  String get widgetSlim => 'সরু পট্টি';

  @override
  String get widgetSlimAbout => 'হাতে কত আছে, ভরা হোম স্ক্রিনের জন্য';

  @override
  String get widgetTapToSee => 'দেখতে ট্যাপ করুন';

  @override
  String widgetLeftOf(String amount) {
    return '$amount-এর মধ্যে বাকি';
  }

  @override
  String get widgetOverToday => 'আজ বেশি খরচ';

  @override
  String get widgetBillNone => 'কোনো বিল বাকি নেই';

  @override
  String get widgetPaidAsk => 'মিটিয়েছেন?';

  @override
  String get widgetGotIt => 'পেয়েছি';

  @override
  String get widgetGotAsk => 'টাকা পেয়েছেন?';

  @override
  String get widgetGaveAsk => 'টাকা ফেরত দিয়েছেন?';

  @override
  String get widgetWaits => 'Spendlight খুললে যোগ হবে';

  @override
  String get widgetUncounted => 'নতুন খরচ ছাড়া';

  @override
  String get widgetGoalsNone => 'এখনও কোনো লক্ষ্য নেই';

  @override
  String get widgetOccasionNone => 'এখনও কোনো প্ল্যান নেই';

  @override
  String get widgetPlan => 'প্ল্যান করুন';

  @override
  String get widgetSplitNone => 'কারও কোনো বাকি নেই';

  @override
  String get widgetLoanNone => 'কোনো ঋণ নেই';

  @override
  String widgetLoanNext(String date) {
    return 'পরের কিস্তি: $date';
  }

  @override
  String get widgetWhich => 'কোনটি দেখাবে?';

  @override
  String get widgetNextOne => 'যেটি আগে আসছে';

  @override
  String get widgetNextOneHint => 'একটি শেষ হলে নিজে থেকেই বদলায়';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি জিনিস রাখা হয়েছে',
      zero: '0টি জিনিস রাখা হয়েছে',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'ব্যাকআপ চালু আছে';

  @override
  String get cloudNoneTitle => 'এখানে এখনও ব্যাকআপ নেই';

  @override
  String get cloudLooking => 'আপনার ব্যাকআপ খোঁজা হচ্ছে';

  @override
  String get linkAsk => 'এটি Event Counter-এ দেখাবেন?';

  @override
  String get linkAskBody =>
      'তখন সেটি আপনার ইভেন্টের পাশে বাজেট, এবং বিল, ঋণ ও লক্ষ্যের দিন দেখাবে। আপনার PIN ছাড়াই দেখাতে পারবে। ‘সেটিংস’-তে এটি বদলাতে পারেন।';

  @override
  String get linkAskAll => 'হ্যাঁ, টাকার অঙ্কসহ';

  @override
  String get linkAskDates => 'শুধু নাম ও দিন';

  @override
  String get linkAskNo => 'দেখাবেন না';

  @override
  String get receiptWaits => 'পাওয়া গেছে। যোগ করতে Spendlight খুলুন।';

  @override
  String get receiptFailed => 'পেমেন্ট হয়নি, তাই কিছু যোগ হয়নি।';

  @override
  String get receiptCameIn => 'এই টাকা আপনি পেয়েছেন, তাই যোগ হয়নি।';

  @override
  String get receiptUnclear => 'টাকার অঙ্ক ঠিকমতো পড়া যায়নি';

  @override
  String get receiptUnclearBody => 'Spendlight খুলে নিজে লিখুন।';

  @override
  String get receiptByCard =>
      'ক্রেডিট কার্ডে দেওয়া। এটি কার্ডের বিলে আসবে, তাই যোগ হয়নি।';

  @override
  String get receiptCount => 'তবুও যোগ করুন';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'যোগ হয়েছে';

  @override
  String get billOnce => 'একবার';

  @override
  String get billTimes => 'কতবার';

  @override
  String billTimesCount(int count) {
    return '$count বার';
  }

  @override
  String get billTimesOpen => 'আমি বন্ধ না করা পর্যন্ত';

  @override
  String get addPaid => 'দেওয়া হয়েছে';

  @override
  String get addPlanned => 'দিতে হবে';

  @override
  String get planPayment => 'পেমেন্টের পরিকল্পনা';

  @override
  String get paysBill => 'বিলের পেমেন্ট';

  @override
  String get paysBillWhich => 'এটি কোন বিল ছিল?';

  @override
  String paysBillBody(String name) {
    return 'তখন সেটিতে টিক পড়বে। পরের বার $name-এর রসিদ শেয়ার করলে এটি নিজে থেকেই হবে।';
  }

  @override
  String get goalDelete => 'এই লক্ষ্য মুছুন';

  @override
  String get goalDeleteBody =>
      'ভুল করে তৈরি লক্ষ্যের জন্য। এর ইতিহাসও মুছবে, আর আলাদা রাখা টাকা যে মাসগুলো থেকে এসেছিল সেখানে ফিরবে।';

  @override
  String goalDeleted(String name) {
    return '$name মোছা হয়েছে';
  }

  @override
  String get goalDeletePaid =>
      'এই লক্ষ্য থেকে কিছু দেওয়া হয়েছে, তাই এটি শুধু শেষ করা যায়।';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabComing => 'সামনে';

  @override
  String paceUnder(String amount) {
    return 'প্ল্যানের চেয়ে $amount কম';
  }

  @override
  String paceOver(String amount) {
    return 'প্ল্যানের চেয়ে $amount বেশি';
  }

  @override
  String get stillSpend => 'আর কত খরচ করতে পারেন';

  @override
  String amountOver(String amount) {
    return '$amount বেশি';
  }

  @override
  String get friends => 'বন্ধুরা';

  @override
  String get friendsNone => 'বন্ধুদের সঙ্গে বিল ভাগ করুন';

  @override
  String get friendsHint => 'খাওয়া, ট্রিপ বা পেট্রোল, আর কে কাকে দেবে';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countটি পেমেন্ট',
      one: '1টি পেমেন্ট',
      zero: '0টি পেমেন্ট',
    );
    return 'পরের বেতনের আগে $_temp0, মোট $amount';
  }

  @override
  String get comingNone => 'পরের বেতনের আগে আর কিছু দেওয়ার নেই';

  @override
  String get planPay => 'আপনার বেতন';

  @override
  String get planPayments => 'বিল';

  @override
  String get planLater => 'পরের জন্য';

  @override
  String get planAllPlaced => 'প্রতিটি টাকার জায়গা আছে';

  @override
  String planFree(String amount) {
    return '$amount-এর জায়গা এখনও ঠিক হয়নি';
  }

  @override
  String planTooMuch(String amount) {
    return 'যা আছে তার চেয়ে $amount বেশি প্ল্যান করা';
  }

  @override
  String planSoFar(String amount) {
    return 'এখন পর্যন্ত $amount খরচ';
  }

  @override
  String get lineNewChoose => 'নতুন শব্দ: ক্যাটাগরি বাছুন';

  @override
  String get notifications => 'নোটিফিকেশন';

  @override
  String get notificationsAllowed => 'এই ফোনে চালু';

  @override
  String get notificationsBlocked => 'এই ফোনে বন্ধ। চালু করতে ট্যাপ করুন।';

  @override
  String get receiptsSetting => 'শেয়ার করা রসিদ';

  @override
  String get receiptsSettingHint =>
      'পেমেন্টের স্ক্রিনশট Spendlight-এ শেয়ার করুন, কী যোগ হলো জানাবে';

  @override
  String linkPlanned(String name) {
    return '$name: প্ল্যান হয়েছে';
  }

  @override
  String get linkBack => 'Event Counter-এ';

  @override
  String get saveSoon => 'এই মাসে আলাদা রাখতে হবে';

  @override
  String saveBy(String date) {
    return '$date-এর মধ্যে দরকার';
  }

  @override
  String get receiptKnown => 'এটি আগেই যোগ হয়েছে, কিছু বদলায়নি।';

  @override
  String get addReceived => 'পেয়েছি';

  @override
  String get dueChoose => 'বেছে নিন';

  @override
  String get incomeRepeats => 'প্রতি মাসে';

  @override
  String get incomeRepeatsHint => 'মাস শুরু হলে নিজে থেকেই যোগ হবে';

  @override
  String get autoMonths => 'মাস নিজে থেকেই শুরু হোক';

  @override
  String get autoMonthsHint => 'আগের মাসের বিলগুলি নিয়ে';

  @override
  String monthBegan(String month) {
    return '$month আগের মাসের বিলগুলি নিয়ে শুরু হয়েছে';
  }

  @override
  String get monthBeganHint => 'যে টাকার অঙ্ক এখন আলাদা, তা বদলে নিন।';

  @override
  String get monthBeganLook => 'বিল দেখুন';

  @override
  String get monthBeganOk => 'সব ঠিক আছে';

  @override
  String oldBills(String month, String names) {
    return '$month-এ টিক দেওয়া হয়নি: $names';
  }

  @override
  String get oldBillsHint =>
      'এগুলি কি দেওয়া হয়েছে? EMI টিক দিলে তবেই লোন কমে।';

  @override
  String get oldBillsPaid => 'সব দেওয়া হয়েছে';

  @override
  String get oldBillsLook => 'এগুলি দেখুন';

  @override
  String get cardDueAsk => 'এ মাসের বকেয়া লিখুন';

  @override
  String get cardDue => 'এ মাসের বকেয়া';

  @override
  String get cardDueWhole => 'কার্ডের পুরো বকেয়া';

  @override
  String get cardDueTick =>
      'এই কার্ড বিলে যা আছে তাতে টিক দিন। তা আগেই গোনা হয়েছে, তাই বাদ দেওয়া হয়।';

  @override
  String cardDueCounts(String amount) {
    return 'এই বিলে $amount গোনা হবে';
  }

  @override
  String get cardDueTooMuch => 'টিক দেওয়া টাকা বকেয়ার চেয়ে বেশি।';

  @override
  String cardDueLast(String amount) {
    return 'গত মাস: $amount';
  }

  @override
  String get categoryCare => 'ব্যক্তিগত যত্ন';

  @override
  String incomeAgain(String name) {
    return '$name গত মাসেও এসেছিল।';
  }

  @override
  String get incomeAgainYes => 'প্রতি মাসে যোগ করুন';

  @override
  String get family => 'পরিবার';

  @override
  String get familyHint => 'টাকা কার জন্য খরচ হয়';

  @override
  String get familyEmpty => 'আপনার পরিবারে কে কে আছেন?';

  @override
  String get familyEmptyBody =>
      'একবার যোগ করুন, আর দেখুন কার জন্য মাসে কত খরচ হয়।';

  @override
  String get familyAdd => 'কাউকে যোগ করুন';

  @override
  String familyRemoved(String name) {
    return '$name সরানো হয়েছে। যা তাঁর জন্য ছিল, তা এখন সবার জন্য।';
  }

  @override
  String get everyone => 'সবাই';

  @override
  String get forWhom => 'এটা কার জন্য?';

  @override
  String get insightsWhat => 'কীসে';

  @override
  String get insightsWhom => 'কার জন্য';

  @override
  String memberMonth(String name, String month) {
    return '$month-এ $name: মোট';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month-এর চেয়ে $amount কম';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month-এর চেয়ে $amount বেশি';
  }

  @override
  String memberNothing(String month) {
    return '$month-এ এখনও কিছু নেই';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month শুরু করতে $countটি কাজ',
      one: '$month শুরু করতে 1টি কাজ',
      zero: '$month শুরু করতে কিছু নেই',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'এ মাসে $countটি বিল, $amount',
      one: 'এ মাসে 1টি বিল, $amount',
      zero: 'এ মাসে কোনো বিল নেই',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$month-এ টিক দেওয়া হয়নি';
  }

  @override
  String get startOldPaid => 'দেওয়া হয়েছে';

  @override
  String startLeft(String amount) {
    return '$amount বেঁচেছে';
  }

  @override
  String startOver(String amount) {
    return '$amount বেশি খরচ';
  }

  @override
  String startFrom(String month) {
    return '$month থেকে';
  }

  @override
  String startAdd(String month) {
    return '$month-এ যোগ করুন';
  }

  @override
  String startTake(String month) {
    return '$month থেকে কাটুন';
  }

  @override
  String get startDue => 'এ মাসে কত বকেয়া?';

  @override
  String get startEnter => 'লিখুন';

  @override
  String get setupMoney => 'আয়';

  @override
  String get setupPay => 'আপনার বেতন';

  @override
  String get setupMorePay => 'আরেকটি বেতন';

  @override
  String get setupOwnBill => 'নিজের বিল';

  @override
  String get lampIn => 'এসেছে';

  @override
  String get lampOut => 'গেছে, বিল সহ';

  @override
  String get overMore => 'যত এসেছে, তার চেয়ে বেশি গেছে';

  @override
  String get planUnsorted => 'কার্ড বিল ও নগদ';

  @override
  String countedTwicePaid(String amount) {
    return 'কারণ $amount এর বিলও দেওয়া হয়েছে, তাই দুটোই গোনা হচ্ছে।';
  }

  @override
  String get entryFor => 'কার জন্য';

  @override
  String entryBefore(String name) {
    return 'আগে: $name';
  }

  @override
  String get entryChange => 'টাকার অঙ্ক বদলান';

  @override
  String get addAgainShort => 'আবার যোগ করুন';
}
