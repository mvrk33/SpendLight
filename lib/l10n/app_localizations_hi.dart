// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class TextsHi extends Texts {
  TextsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'महीना';

  @override
  String get tabPlan => 'योजना';

  @override
  String get tabInsights => 'रिपोर्ट';

  @override
  String get settings => 'सेटिंग';

  @override
  String get insightsEmptyTitle => 'तुलना के लिए अभी कुछ नहीं है';

  @override
  String get insightsEmptyBody =>
      'कुछ खर्च जोड़ने के बाद यहाँ दिखेगा कि पैसे कहाँ गए।';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'फ़ोन जैसी';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeBlack => 'पूरी काली';

  @override
  String get privacyNote =>
      'आपका डेटा इसी फ़ोन पर एन्क्रिप्ट होकर रहता है। Spendlight में न विज्ञापन हैं, न ट्रैकिंग।';

  @override
  String get recoveryTitle => 'आपका डेटा नहीं खुला';

  @override
  String get recoverySafe =>
      'वह अब भी इसी फ़ोन पर है और उसमें कुछ नहीं बदला है।';

  @override
  String get recoveryKeyUnavailable =>
      'फ़ोन ने वह चाबी नहीं दी जिससे डेटा सुरक्षित रहता है। हो सकता है यह थोड़ी देर की बात हो। फिर से कोशिश करें, या पहले फ़ोन को रीस्टार्ट करें।';

  @override
  String get recoveryKeyMissing =>
      'डेटा को सुरक्षित रखने वाली चाबी इस फ़ोन पर नहीं है। नया फ़ोन लेने पर भी ऐसा होता है।';

  @override
  String get recoveryDamaged => 'हो सकता है फ़ाइल खराब हो गई हो।';

  @override
  String get recoveryNoRoom =>
      'फ़ोन ने Spendlight को सेव नहीं करने दिया। अक्सर इसकी वजह भरा हुआ स्टोरेज होता है। आपका डेटा ठीक है। थोड़ी जगह बनाएँ और फिर से कोशिश करें।';

  @override
  String get recoveryNewer =>
      'इसे Spendlight के नए वर्शन ने सेव किया था। खोलने के लिए ऐप अपडेट करें।';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get readFailedTitle => 'यह नहीं खुल पाया';

  @override
  String get readFailedBody =>
      'आपका डेटा सुरक्षित है। फिर से कोशिश करें, या ऐप बंद करके दोबारा खोलें।';

  @override
  String get working => 'काम चल रहा है';

  @override
  String get startFresh => 'नई शुरुआत करें';

  @override
  String get startFreshTitle => 'खाली ऐप से शुरू करें?';

  @override
  String get startFreshBody =>
      'आपका पुराना डेटा इसी फ़ोन पर रहेगा, शायद बाद में खुल जाए। पर ऐप उसे नहीं दिखाएगा।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get undo => 'वापस लें';

  @override
  String get save => 'सेव करें';

  @override
  String get delete => 'हटाएँ';

  @override
  String get add => 'खर्च जोड़ें';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String dateRange(String from, String to) {
    return '$from से $to तक';
  }

  @override
  String get leftToSpend => 'खर्च के लिए बचे';

  @override
  String get overPlan => 'योजना से ज़्यादा';

  @override
  String spentSoFar(String amount) {
    return 'अब तक $amount खर्च';
  }

  @override
  String get leftAtEnd => 'आखिर में बचे';

  @override
  String get leftPlanned => 'इतने बचने चाहिए';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '1 दिन',
      zero: '$days दिन',
    );
    return '$_temp0 तक रोज़ $amount';
  }

  @override
  String get perDayLast => 'आज इस महीने का आखिरी दिन है';

  @override
  String ofSalary(String amount) {
    return '$amount की सैलरी में से';
  }

  @override
  String ofMoneyIn(String amount) {
    return 'इस महीने के $amount में से';
  }

  @override
  String get salaryNotIn => 'अभी नहीं आई';

  @override
  String get addSalaryHint =>
      'अपनी सैलरी जोड़ें, तभी दिखेगा कि खर्च के लिए कितना बचा है।';

  @override
  String get addSalary => 'सैलरी जोड़ें';

  @override
  String get partFixed => 'तय';

  @override
  String get partSpent => 'खर्च';

  @override
  String beamFixed(String amount) {
    return 'तय खर्च $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'लक्ष्य $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'खर्च $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'बचे $amount';
  }

  @override
  String beamOver(String amount) {
    return 'ज़्यादा $amount';
  }

  @override
  String get seeBreakdown => 'देखें, हिसाब कैसे बना';

  @override
  String get seeAll => 'सब देखें';

  @override
  String get fixedNone => 'किराया, बिल और लोन, जो आप हर महीने चुकाते हैं।';

  @override
  String get fixedAllPaid => 'सब चुका दिया है।';

  @override
  String toPay(String amount) {
    return '$amount चुकाना है';
  }

  @override
  String get allBills => 'सभी बिल';

  @override
  String get stillOpen => 'अभी बाकी';

  @override
  String get payButton => 'चुका दिया';

  @override
  String get dueThisMonth => 'इस महीने';

  @override
  String get addBill => 'बिल जोड़ें';

  @override
  String get editBill => 'बिल बदलें';

  @override
  String billsOpen(String month) {
    return '$month में चुकाना बाकी';
  }

  @override
  String billsAllPaid(String month) {
    return '$month का सब चुका दिया';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month में कुछ नहीं चुकाना है';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$whole में से $paid चुकाए';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल',
      one: '1 बिल',
      zero: '$count बिल',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month में कोई बिल नहीं';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count और चुकाने हैं',
      one: '1 और चुकाना है',
      zero: '$count और चुकाने हैं',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'चुकाया हुआ मार्क करें: $name';
  }

  @override
  String dueOn(String date) {
    return '$date तक चुकाना है';
  }

  @override
  String get paid => 'चुकाया';

  @override
  String paidPlanned(String amount) {
    return 'चुकाया, योजना $amount की थी';
  }

  @override
  String get skipped => 'इस महीने छोड़ा';

  @override
  String get noDueDay => 'तारीख तय नहीं';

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
  String get statusOpen => 'चुकाना है';

  @override
  String get statusPaid => 'चुकाया';

  @override
  String get statusSkipped => 'छोड़ा';

  @override
  String get spending => 'खर्च';

  @override
  String get spendingNone => 'इस महीने कोई खर्च नहीं जोड़ा';

  @override
  String get spendingNoneHint => 'जब भी कुछ खर्च करें, + पर टैप करें।';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get pickDate => 'तारीख चुनें';

  @override
  String get name => 'नाम';

  @override
  String get amount => 'रकम';

  @override
  String get actualAmount => 'कितना चुकाया';

  @override
  String get plannedAmount => 'तय रकम';

  @override
  String get category => 'कैटेगरी';

  @override
  String get dueDay => 'महीने की किस तारीख तक';

  @override
  String get note => 'नोट';

  @override
  String amountInvalid(String example) {
    return 'रकम लिखें, जैसे $example';
  }

  @override
  String get nameMissing => 'नाम लिखें';

  @override
  String get salaryTitle => 'महीने की सैलरी';

  @override
  String get salaryLabel => 'हाथ में आने वाली सैलरी';

  @override
  String fromThisMonth(String month) {
    return '$month से आगे';
  }

  @override
  String onlyThisMonth(String month) {
    return 'सिर्फ़ $month';
  }

  @override
  String get currency => 'मुद्रा';

  @override
  String get currencyLocked => 'एक बार रकम लिखने के बाद यह नहीं बदलती';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount सेव हुए';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $amount $month में सेव हुए';
  }

  @override
  String get deletedExpense => 'खर्च हटा दिया';

  @override
  String deletedFixed(String name) {
    return '$name: हटा दिया';
  }

  @override
  String get editExpense => 'खर्च बदलें';

  @override
  String saveAsPlanned(String cost) {
    return 'Tap to save, as planned for $cost';
  }

  @override
  String get chooseCategory => 'सेव करने के लिए कैटेगरी पर टैप करें';

  @override
  String get eraseDigit => 'आखिरी अंक मिटाएँ';

  @override
  String goesToMonth(String month) {
    return 'यह $month में सेव होगा';
  }

  @override
  String deletePaidTitle(String name) {
    return '$name: पहले ही चुका दिया है';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount को खर्च में रहने दें, या भुगतान भी हटा दें?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'You paid the $amount after a balance check, so it cannot be kept as spending. Remove the payment too?';
  }

  @override
  String get deletePaidLoan =>
      'Either way it no longer counts for your loan, so more is owed there again.';

  @override
  String get keepAsSpending => 'खर्च में रखें';

  @override
  String get removePayment => 'भुगतान भी हटाएँ';

  @override
  String get breakdownTitle => 'हिसाब कैसे बना';

  @override
  String get lineLent => 'Lent and borrowed';

  @override
  String get lineSalary => 'सैलरी';

  @override
  String get lineSalaryExpected => 'सैलरी, अभी नहीं मिली';

  @override
  String get lineExtra => 'अतिरिक्त आय';

  @override
  String get lineFixedPaid => 'बिल, जो चुका दिए';

  @override
  String get lineFixedOpen => 'बिल, जो चुकाने हैं';

  @override
  String get lineGoals => 'लक्ष्यों के लिए अलग रखे';

  @override
  String get lineSpent => 'खर्च';

  @override
  String get change => 'बदलें';

  @override
  String get saveFailed =>
      'यह सेव नहीं हो पाया। कुछ नहीं बदला है, इसलिए आप फिर से कोशिश कर सकते हैं।';

  @override
  String get categoryGroceries => 'राशन';

  @override
  String get categoryEatingOut => 'बाहर खाना';

  @override
  String get categoryTransport => 'आना-जाना';

  @override
  String get categoryShopping => 'शॉपिंग';

  @override
  String get categoryHome => 'घर';

  @override
  String get categoryUtilities => 'बिजली-पानी';

  @override
  String get categoryHealth => 'सेहत';

  @override
  String get categoryFun => 'मनोरंजन';

  @override
  String get categoryFamily => 'परिवार';

  @override
  String get categoryGifts => 'उपहार';

  @override
  String get categoryLoans => 'लोन';

  @override
  String get categoryOther => 'अन्य';

  @override
  String twoMonths(String first, String second) {
    return '$first और $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month तैयार करें';
  }

  @override
  String setUpHint(String month) {
    return '$month के बिल कॉपी करें और देखें कि कितना बचेगा।';
  }

  @override
  String get startEmpty => 'खाली शुरू करें';

  @override
  String newMonthTitle(String month) {
    return '$month तैयार करें';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month में खर्च के लिए बचे';
  }

  @override
  String get shortAfterSetup => 'इस योजना में कम पड़ेंगे';

  @override
  String get copyFrom => 'कहाँ से कॉपी करें';

  @override
  String copyFromMonth(String month) {
    return '$month से';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कॉपी के लिए $count बिल',
      one: 'कॉपी के लिए 1 बिल',
      zero: 'कॉपी करने को कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return 'कॉपी के लिए $count में से $chosen बिल';
  }

  @override
  String get selectAll => 'सब चालू करें';

  @override
  String get selectNone => 'सब बंद करें';

  @override
  String billsAlready(String month) {
    return '$month में पहले से';
  }

  @override
  String billsNew(String month) {
    return '$month में नए';
  }

  @override
  String endedNote(String names, String amount) {
    return '$names अब खत्म, इससे हर महीने $amount बचेंगे।';
  }

  @override
  String useActual(String amount) {
    return '$amount रखें, जो आपने चुकाए';
  }

  @override
  String editAmountOf(String name) {
    return 'रकम बदलें: $name';
  }

  @override
  String startMonth(String month) {
    return '$month शुरू करें';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल जोड़ें',
      one: '1 बिल जोड़ें',
      zero: 'जोड़ने को कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month $count बिलों के साथ तैयार है',
      one: '$month 1 बिल के साथ तैयार है',
      zero: '$month तैयार है',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'किसी और महीने से कॉपी करें';

  @override
  String endedLeft(String month, String amount) {
    return '$month के आखिर में $amount बचे';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month में $amount ज़्यादा खर्च हुए';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month में बदलाव हुआ है, अब उसके आखिर में $amount बचते हैं';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month में बदलाव हुआ है, अब उसमें $amount का ज़्यादा खर्च है';
  }

  @override
  String carryLeft(String month) {
    return 'इन्हें $month में लाएँ';
  }

  @override
  String carryOver(String month) {
    return 'इन्हें $month से घटाएँ';
  }

  @override
  String get carryFresh => 'नए सिरे से शुरू करें';

  @override
  String get decide => 'तय करें';

  @override
  String get lineCarryLeft => 'पिछले महीने से लाए';

  @override
  String get lineCarryOver => 'पिछले महीने ज़्यादा खर्च हुए';

  @override
  String get salaryStatus => 'क्या आपकी सैलरी आ गई?';

  @override
  String get salaryArrived => 'हाँ, आ गई';

  @override
  String get salaryWaiting => 'अभी नहीं, पर आने वाली है';

  @override
  String get salaryWaitingHint => 'खर्च के लिए बचे पैसों में गिनी जाती है';

  @override
  String get salaryLate => 'देर हो रही है';

  @override
  String get salaryLateHint => 'आने तक नहीं गिनी जाएगी';

  @override
  String get salaryNotCounted => 'देर से, अभी नहीं गिनी';

  @override
  String get salaryIsIn => 'आ गई';

  @override
  String get salaryIsInLabel => 'मेरी सैलरी आ गई';

  @override
  String get addIncome => 'अतिरिक्त आय जोड़ें';

  @override
  String get editIncome => 'अतिरिक्त आय बदलें';

  @override
  String get extraIncome => 'अतिरिक्त आय';

  @override
  String get incomeLabel => 'यह किस चीज़ की है?';

  @override
  String get monthStart => 'महीना कब शुरू होता है';

  @override
  String monthStartDay(int day) {
    return '$day तारीख';
  }

  @override
  String get monthStartLast => 'महीने का आखिरी दिन';

  @override
  String get monthStartHint =>
      'अपनी सैलरी का दिन चुनें, ताकि अगली सैलरी तक का हिसाब दिखे।';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month $from से $to तक चलेगा। पिछले महीने वैसे ही रहेंगे।';
  }

  @override
  String get monthStartBlocked =>
      'आप किसी आगे के महीने में कुछ सेव कर चुके हैं, इसलिए शुरू का दिन अभी नहीं बदल सकता।';

  @override
  String get lastPayment => 'आखिरी भुगतान का महीना';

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
  String get noLastPayment => 'कोई आखिरी तारीख नहीं';

  @override
  String endedEven(String month) {
    return '$month में बदलाव हुआ है, अब उसमें कुछ नहीं बचता';
  }

  @override
  String carryNothing(String month) {
    return '$month में कुछ न लाएँ';
  }

  @override
  String get choiceSaved => 'आपकी पसंद सेव हो गई';

  @override
  String get salaryStatusSaved => 'सैलरी की जानकारी सेव हो गई';

  @override
  String markedUnpaid(String name) {
    return '$name: फिर से बाकी';
  }

  @override
  String get extraPayments =>
      'लंबे महीने में ये एक बार और आएँगे और जोड़े जाएँगे:';

  @override
  String monthStartWait(String date) {
    return 'पिछले बदलाव की वजह से यह महीना पहले ही लंबा हो चुका है। शुरू का दिन आप $date से फिर बदल सकते हैं।';
  }

  @override
  String get monthStartLaterDays =>
      'इस महीने के नए आखिरी दिन के बाद की तारीखों में कुछ सेव है, इसलिए शुरू का दिन अभी नहीं बदल सकता।';

  @override
  String get next => 'आगे';

  @override
  String get back => 'पीछे';

  @override
  String get skip => 'छोड़ें';

  @override
  String get done => 'हो गया';

  @override
  String get lockTitle => 'फिर से स्वागत है';

  @override
  String get lockNote => 'इस फ़ोन पर हमेशा एन्क्रिप्टेड';

  @override
  String get enterPin => 'अपना PIN डालें';

  @override
  String get useBiometrics => 'फ़िंगरप्रिंट या चेहरे से खोलें';

  @override
  String get forgotPin => 'PIN भूल गए?';

  @override
  String get pinWrong => 'PIN गलत है';

  @override
  String get unlockReason => 'Spendlight खोलें';

  @override
  String get lockBrokenTitle => 'आपका PIN रीसेट करना होगा';

  @override
  String get lockBroken =>
      'फ़ोन आपका PIN नहीं पढ़ पाया। नया PIN सेट करने के लिए फ़ोन के अपने स्क्रीन लॉक का इस्तेमाल करें। आपका डेटा सुरक्षित है।';

  @override
  String get useScreenLock => 'फ़ोन का स्क्रीन लॉक इस्तेमाल करें';

  @override
  String get resetReason => 'पुष्टि करें कि यह फ़ोन आपका है, फिर नया PIN चुनें';

  @override
  String get noScreenLockTitle => 'PIN रीसेट नहीं हो सकता';

  @override
  String get noScreenLockBody =>
      'इस फ़ोन पर स्क्रीन लॉक नहीं है, इसलिए यह दिखाने का कोई और तरीका नहीं कि फ़ोन आपका है। आप PIN डालने की कोशिश करते रह सकते हैं, या सब कुछ मिटाकर नई शुरुआत कर सकते हैं।';

  @override
  String get choosePin => '6 अंकों का PIN चुनें';

  @override
  String get repeatPin => 'वही PIN फिर से डालें';

  @override
  String get pinsDiffer => 'दोनों PIN अलग थे। फिर से चुनें।';

  @override
  String get pinEasy => 'इस PIN का अंदाज़ा लगाना आसान है। कोई और चुनें।';

  @override
  String get appLock => 'ऐप लॉक';

  @override
  String get lockOff => 'बंद';

  @override
  String get lockOn => 'चालू';

  @override
  String get lockIsOn => 'Spendlight खोलने के लिए आपका PIN ज़रूरी है';

  @override
  String get lockIsOff => 'जिसके पास भी यह फ़ोन हो, वह Spendlight खोल सकता है';

  @override
  String get lockIntro =>
      'आपके पैसे दिखाने से पहले PIN माँगा जाएगा। आपका डेटा हमेशा एन्क्रिप्टेड रहता है, लॉक हो या न हो।';

  @override
  String get setPin => 'PIN सेट करें';

  @override
  String get changePin => 'PIN बदलें';

  @override
  String get turnOffLock => 'ऐप लॉक बंद करें';

  @override
  String get forgottenNote =>
      'PIN भूल जाएँ, तो फ़ोन के अपने स्क्रीन लॉक से उसे रीसेट कर सकते हैं।';

  @override
  String get noScreenLockNote =>
      'इस फ़ोन पर स्क्रीन लॉक नहीं है। PIN भूल गए, तो सब कुछ मिटाने के सिवा कोई रास्ता नहीं बचेगा।';

  @override
  String get biometricsToo => 'आपके फ़िंगरप्रिंट या चेहरे से भी खुलेगा।';

  @override
  String get biometricsHint => 'PIN भी हमेशा काम करता है';

  @override
  String get lockAfter => 'ऐप छोड़ने के बाद कब लॉक हो';

  @override
  String get lockNow => 'तुरंत';

  @override
  String get lockMinute => '1 मिनट';

  @override
  String get lockFive => '5 मिनट';

  @override
  String get confirmTitle => 'आगे बढ़ने के लिए अपना PIN डालें';

  @override
  String get hideAmounts => 'रकम छिपाएँ';

  @override
  String get hideAmountsHint => 'रकम की जगह बिंदु दिखते हैं';

  @override
  String get categories => 'कैटेगरी';

  @override
  String get addCategory => 'कैटेगरी जोड़ें';

  @override
  String get editCategory => 'कैटेगरी बदलें';

  @override
  String get need => 'ज़रूरत';

  @override
  String get want => 'चाहत';

  @override
  String get icon => 'आइकन';

  @override
  String get archive => 'आर्काइव करें';

  @override
  String get unarchive => 'फिर से इस्तेमाल करें';

  @override
  String get archived => 'आर्काइव की हुई';

  @override
  String get archivedNote =>
      'आर्काइव की हुई कैटेगरी में पुराने खर्च बने रहते हैं, पर वह चुनने के लिए नहीं दिखती।';

  @override
  String get categoriesHint => 'खर्च जोड़ते समय इसी क्रम में दिखेंगी।';

  @override
  String get lastCategory => 'कम से कम एक कैटेगरी चालू रखें।';

  @override
  String get moveUp => 'ऊपर ले जाएँ';

  @override
  String get moveDown => 'नीचे ले जाएँ';

  @override
  String get deleteCategory => 'कैटेगरी हटाएँ';

  @override
  String deleteNamed(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get erase => 'सब कुछ मिटाएँ';

  @override
  String get eraseHint => 'इस फ़ोन का सारा डेटा मिट जाएगा';

  @override
  String get eraseBody =>
      'इस फ़ोन से हर रकम, हर खर्च, सारी सेटिंग और आपका PIN मिट जाएगा। मिटने के बाद इसे वापस नहीं लाया जा सकता।';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'क्या बचा रहेगा';

  @override
  String get eraseFailed => 'सब कुछ नहीं मिट पाया। फिर से कोशिश करें।';

  @override
  String get welcomeTitle => 'Spendlight में स्वागत है';

  @override
  String get welcomeBody => 'हर दिन देखें कि खर्च के लिए कितना बचा है।';

  @override
  String get welcomeNote =>
      'खाता बनाने की ज़रूरत नहीं। सब इसी फ़ोन पर एन्क्रिप्टेड।';

  @override
  String get setupSalaryTitle => 'हर महीने हाथ में कितने पैसे आते हैं?';

  @override
  String get setupSalaryBody => 'अंदाज़े से लिखना भी ठीक है।';

  @override
  String get setupBillsTitle => 'हर महीने क्या-क्या चुकाते हैं?';

  @override
  String get setupBillsBody => 'जो आप पर लागू हो, उस पर टैप करें और रकम लिखें।';

  @override
  String get setupLockTitle => 'इसे निजी रखें';

  @override
  String get setupLockBody => 'आपके पैसे दिखाने से पहले PIN माँगा जाएगा।';

  @override
  String get setupStart => 'शुरू करें';

  @override
  String get notNow => 'अभी नहीं';

  @override
  String get billRent => 'किराया';

  @override
  String get billHomeLoan => 'होम लोन EMI';

  @override
  String get billElectricity => 'बिजली';

  @override
  String get billWater => 'पानी';

  @override
  String get billInternet => 'इंटरनेट';

  @override
  String get billPhone => 'फ़ोन';

  @override
  String get billInsurance => 'बीमा';

  @override
  String get billSchool => 'स्कूल फ़ीस';

  @override
  String get billFamily => 'घर भेजे पैसे';

  @override
  String get billLoan => 'लोन या EMI';

  @override
  String get billSubscriptions => 'सब्सक्रिप्शन';

  @override
  String get billHelp => 'घरेलू मदद';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कोशिशें बाकी, फिर रुकना होगा',
      one: '1 कोशिश बाकी, फिर रुकना होगा',
      zero: '$count कोशिशें बाकी, फिर रुकना होगा',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'बहुत बार गलत PIN डाला गया। $time रुकें।';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$total में से $typed अंक डाले';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च इसमें हैं। उन्हें यहाँ ले जाएँ:',
      one: '1 खर्च इसमें है। उसे यहाँ ले जाएँ:',
      zero: '$count खर्च इसमें हैं। उन्हें यहाँ ले जाएँ:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'पक्का करने के लिए $word लिखें';
  }

  @override
  String setupStep(int step, int total) {
    return '$total में से चरण $step';
  }

  @override
  String leftSoFar(String amount) {
    return 'अब तक खर्च के लिए $amount बचे';
  }

  @override
  String get setupLeft => 'अब तक खर्च के लिए बचे';

  @override
  String get setupOver => 'आपकी सैलरी से ज़्यादा';

  @override
  String setupBillAmount(String name) {
    return 'रकम: $name';
  }

  @override
  String get categoryCash => 'नकद';

  @override
  String get categoryCardBill => 'कार्ड का बिल';

  @override
  String get notSorted => 'तय नहीं';

  @override
  String get moneyBack => 'पैसे वापस मिले';

  @override
  String get moneyBackHint =>
      'रिफ़ंड के लिए, या जब कोई दोस्त अपना हिस्सा दे। इससे आपका खर्च घटता है, और इसे कभी आय नहीं गिना जाता।';

  @override
  String moneyBackTooMuch(String amount) {
    return 'इस खर्च के $amount से ज़्यादा वापस नहीं आ सकते।';
  }

  @override
  String cameBack(String amount) {
    return '$amount वापस आए';
  }

  @override
  String get expenseTooSmall =>
      'इस खर्च के इससे ज़्यादा पैसे पहले ही वापस आ चुके हैं।';

  @override
  String get deletedWithBack => 'खर्च और उसके वापस मिले पैसे हटा दिए';

  @override
  String get cardTitle => 'कितना पहले से जोड़ा हुआ है?';

  @override
  String get cardBody =>
      'जो खरीदारी आपने उसी समय जोड़ दी थी, वह पहले से गिनी जा चुकी है। सिर्फ़ बाकी रकम जुड़ेगी।';

  @override
  String get cardLogged => 'पहले से जोड़ा हुआ';

  @override
  String get cardNothing => 'जोड़ने को कुछ नहीं, सब पहले से जोड़ा हुआ है';

  @override
  String cashSaved(String amount) {
    return 'नकद के $amount सेव हुए। अब इन पैसों से जो खरीदें, उसे अलग से न जोड़ें।';
  }

  @override
  String get balanceTitle => 'अभी आपके पास कितने पैसे हैं?';

  @override
  String get balanceBody =>
      'बैंक खाता और नकद जोड़ें, बचत छोड़ दें। जो पैसे \'नकद\' में जोड़ चुके हैं, उन्हें न गिनें। कार्ड पर जो उधार है, वह घटा दें, बशर्ते कार्ड का बिल यहाँ आपके बिलों में न हो।';

  @override
  String get balanceSalary => 'मेरी सैलरी आ गई';

  @override
  String get balanceBills => 'इनमें से कुछ चुका दिया है?';

  @override
  String get balanceInHand => 'आपके पास कुल पैसे';

  @override
  String balanceMissing(String amount) {
    return '$amount कम हैं। इन्हें ऐसा खर्च माना जाएगा जो आपने नहीं जोड़ा।';
  }

  @override
  String balanceExtra(String amount) {
    return 'उम्मीद से $amount ज़्यादा हैं। इन्हें सुधार के रूप में जोड़ा जाएगा, आय के रूप में नहीं।';
  }

  @override
  String get balanceExact => 'हिसाब बिल्कुल सही बैठा।';

  @override
  String get balanceSaved => 'बैलेंस मिला लिया';

  @override
  String get balanceRemove => 'बैलेंस मिलान हटाएँ';

  @override
  String get balanceRemoved => 'बैलेंस मिलान हटा दिया';

  @override
  String get balanceDecideFirst =>
      'पहले यह तय करें, क्योंकि यह आपके पास के पैसों का हिस्सा है।';

  @override
  String get balanceOffer => 'कुछ खर्च जोड़ना भूल गए?';

  @override
  String get balanceOfferBody =>
      'अभी आपके पास जितने पैसे हैं, लिखें। बाकी हिसाब ऐप लगा लेगा।';

  @override
  String get dismiss => 'अभी नहीं';

  @override
  String get checkBalance => 'अपने पैसों से मिलाएँ';

  @override
  String get lineUntracked => 'खर्च, जो आपने नहीं जोड़ा';

  @override
  String get lineAdjustment => 'बैलेंस मिलान से सुधार';

  @override
  String paidWhenTitle(String name) {
    return '$name: कब चुकाया?';
  }

  @override
  String paidWhenBody(String date) {
    return 'आपने $date को बैलेंस मिलाया था। अगर इसे उससे पहले चुकाया था, तो यह रकम पहले ही गिनी जा चुकी है।';
  }

  @override
  String get paidBefore => 'मिलान से पहले';

  @override
  String get paidAfter => 'मिलान के बाद';

  @override
  String get files => 'बैकअप और फ़ाइलें';

  @override
  String get filesHint => 'सेव, रीस्टोर, इंपोर्ट और एक्सपोर्ट';

  @override
  String get fileSaved => 'फ़ाइल सेव हो गई';

  @override
  String get fileFailed => 'यह नहीं हो पाया। कुछ नहीं बदला है।';

  @override
  String get backupFile => 'बैकअप फ़ाइल';

  @override
  String get backupFileBody =>
      'इसमें सब कुछ होता है, आपके चुने पासवर्ड से एन्क्रिप्टेड। इसे कहीं भी रख सकते हैं।';

  @override
  String get backupSave => 'बैकअप फ़ाइल सेव करें';

  @override
  String get backupOpen => 'फ़ाइल जाँचें या रीस्टोर करें';

  @override
  String get backupRestore => 'बैकअप रीस्टोर करें';

  @override
  String get backupSaved =>
      'बैकअप सेव हो गया। वह खुलता है या नहीं, यह देखने के लिए \"फ़ाइल जाँचें या रीस्टोर करें\" पर जाएँ।';

  @override
  String get backupPasswordBody =>
      'इस फ़ाइल के लिए पासवर्ड चुनें। भूला हुआ पासवर्ड कोई वापस नहीं ला सकता। पासवर्ड खो गया, तो बैकअप भी खो जाएगा।';

  @override
  String get password => 'पासवर्ड';

  @override
  String get passwordHint => 'कई अलग-अलग शब्द मिलाना सबसे अच्छा है';

  @override
  String get passwordRepeat => 'पासवर्ड फिर से';

  @override
  String get passwordDiffers => 'दोनों पासवर्ड अलग हैं';

  @override
  String get passwordShow => 'पासवर्ड दिखाएँ';

  @override
  String get passwordHide => 'पासवर्ड छिपाएँ';

  @override
  String get encrypting => 'एन्क्रिप्ट हो रहा है…';

  @override
  String get opening => 'खुल रहा है…';

  @override
  String get restore => 'रीस्टोर करें';

  @override
  String get restorePick => 'फ़ाइल चुनें';

  @override
  String get restorePickOther => 'दूसरी फ़ाइल चुनें';

  @override
  String get restorePickBody =>
      'Spendlight की बनाई बैकअप फ़ाइल चुनें। कुछ भी बदलने से पहले आप देख पाएँगे कि उसमें क्या है।';

  @override
  String get restoreLookFirst =>
      'कुछ भी बदलने से पहले आप देख पाएँगे कि उसमें क्या है।';

  @override
  String get restoreStepFile => 'बैकअप फ़ाइल';

  @override
  String get restoreStepPassword => 'उसका पासवर्ड';

  @override
  String get restoreStepLook => 'देखें कि उसमें क्या है';

  @override
  String get restoreOpen => 'खोलें';

  @override
  String get restoreWrongPassword =>
      'इस पासवर्ड से यह फ़ाइल नहीं खुलती। अगर आपको यकीन है कि पासवर्ड सही है, तो फ़ाइल खराब है।';

  @override
  String get restoreNewer =>
      'यह बैकअप Spendlight के नए वर्शन का है। पहले ऐप अपडेट करें।';

  @override
  String get restoreNotOurs => 'यह Spendlight का पूरा बैकअप नहीं है।';

  @override
  String get restoreFailed => 'बैकअप रीस्टोर नहीं हो पाया। कुछ नहीं बदला है।';

  @override
  String get restoreFound => 'इस बैकअप में';

  @override
  String get restoreHere => 'अभी इस फ़ोन पर';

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
      'रीस्टोर करने पर इस फ़ोन का मौजूदा डेटा हट जाएगा और उसकी जगह बैकअप का डेटा आ जाएगा। 30 दिन तक इसे वापस ले सकते हैं।';

  @override
  String get restoreDone => 'बैकअप रीस्टोर हो गया';

  @override
  String get restoreUndo => 'रीस्टोर वापस लें';

  @override
  String get restoreUndoBody =>
      'इससे वह डेटा लौट आएगा जो पहले इस फ़ोन पर था। रीस्टोर के बाद जो भी जोड़ा है, वह मिट जाएगा।';

  @override
  String get restoreUndone => 'रीस्टोर वापस ले लिया';

  @override
  String get haveBackup => 'मेरे पास बैकअप है';

  @override
  String get csv => 'स्प्रेडशीट फ़ाइल (CSV)';

  @override
  String get csvBody =>
      'दूसरे प्रोग्राम में इस्तेमाल के लिए। इसमें आपके महीने, बिल, खर्च और लक्ष्य होते हैं, पर लिमिट, थीम और इस्तेमाल न की गई कैटेगरी नहीं।';

  @override
  String get csvExport => 'CSV में एक्सपोर्ट करें';

  @override
  String get csvImport => 'CSV फ़ाइल इंपोर्ट करें';

  @override
  String get csvWarning =>
      'यह फ़ाइल एन्क्रिप्टेड नहीं है। जिसे भी मिलेगी, वह इसे पढ़ सकता है।';

  @override
  String get importPickBody =>
      'Spendlight, बैंक या किसी और ऐप से एक्सपोर्ट की हुई फ़ाइल चुनें।';

  @override
  String get importStepFile => 'फ़ाइल';

  @override
  String get importStepColumns => 'उसके कॉलम का मतलब';

  @override
  String get importStepCheck => 'जाँचें, फिर इंपोर्ट करें';

  @override
  String get importNew => 'इंपोर्ट होंगे';

  @override
  String get importHere => 'पहले से हैं';

  @override
  String get importBad => 'पढ़े नहीं गए';

  @override
  String get importFirst => 'शुरू के कुछ लेन-देन';

  @override
  String get importNow => 'इंपोर्ट करें';

  @override
  String get importOwn =>
      'यह फ़ाइल Spendlight से एक्सपोर्ट की गई थी। जो पहले से यहाँ है, वह वैसा ही रहेगा।';

  @override
  String get importColumns => 'किस कॉलम का क्या मतलब है?';

  @override
  String get importNone => 'इस फ़ाइल में नहीं';

  @override
  String get importDate => 'तारीख';

  @override
  String get importOrder => 'तारीख ऐसे लिखी है';

  @override
  String get importDayFirst => 'दिन, महीना, साल';

  @override
  String get importMonthFirst => 'महीना, दिन, साल';

  @override
  String get importYearFirst => 'साल, महीना, दिन';

  @override
  String get importSpent => 'खर्च किए पैसे ऐसे लिखे हैं';

  @override
  String get importNegative => 'माइनस में';

  @override
  String get importPositive => 'प्लस में';

  @override
  String get importAll => 'इस फ़ाइल में सब खर्च है';

  @override
  String get importDecimal => 'रकम ऐसे लिखी है';

  @override
  String get importHeader => 'पहली लाइन में कॉलम के नाम हैं';

  @override
  String get importNeeds => 'आगे बढ़ने के लिए तारीख और रकम के कॉलम चुनें।';

  @override
  String get importUnreadable => 'इस फ़ाइल को CSV की तरह नहीं पढ़ा जा सका।';

  @override
  String get importTooLarge => 'यह फ़ाइल बहुत बड़ी है।';

  @override
  String get importBrokenOff =>
      'इंपोर्ट बीच में रुक गया और कुछ नहीं जुड़ा। फिर से कोशिश करें।';

  @override
  String get importOtherMonths =>
      'इस फ़ाइल में महीने किसी और दिन से शुरू होते हैं। पहले शुरू का वही दिन चुनें, या बैकअप फ़ाइल रीस्टोर करें।';

  @override
  String restoreSaved(String date) {
    return 'सेव किया: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months महीने',
      one: '1 महीना',
      zero: '$months महीने',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries खर्च',
      one: '1 खर्च',
      zero: '$entries खर्च',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'कॉलम $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return '$valid इंपोर्ट होंगे, $duplicates पहले से हैं, $rejected पढ़े नहीं गए';
  }

  @override
  String importBadDate(int line) {
    return 'लाइन $line: तारीख पढ़ी नहीं गई';
  }

  @override
  String importBadAmount(int line) {
    return 'लाइन $line: रकम पढ़ी नहीं गई';
  }

  @override
  String importMoreRejected(int count) {
    return 'और $count अन्य';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लेन-देन इंपोर्ट करें',
      one: '1 लेन-देन इंपोर्ट करें',
      zero: 'इंपोर्ट करने को कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लेन-देन इंपोर्ट हुए',
      one: '1 लेन-देन इंपोर्ट हुआ',
      zero: '$count लेन-देन इंपोर्ट हुए',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$added जोड़े गए, $skipped पहले से थे';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'यह फ़ाइल $currency में है, जो यहाँ की मुद्रा नहीं है।';
  }

  @override
  String importBadLine(int line) {
    return 'इस फ़ाइल की लाइन $line पढ़ी नहीं जा सकी। कुछ इंपोर्ट नहीं हुआ।';
  }

  @override
  String balanceBillsBefore(String month) {
    return 'और $month के ये?';
  }

  @override
  String get balanceFinished =>
      'यह महीना खत्म हो चुका है, इसलिए अब इसका बैलेंस नहीं मिलाया जा सकता।';

  @override
  String get salaryWhenTitle => 'आपकी सैलरी कब आई?';

  @override
  String salaryWhenBody(String date) {
    return 'आपने $date को बैलेंस मिलाया था। अगर पैसे तब तक आ चुके थे, तो वे गिने जा चुके हैं।';
  }

  @override
  String get arrivedBefore => 'मिलान से पहले';

  @override
  String get arrivedAfter => 'मिलान के बाद';

  @override
  String get spentWhenTitle => 'क्या यह खर्च बैलेंस मिलाने से पहले का है?';

  @override
  String get spentWhenBody =>
      'मिलान के समय कुछ पैसे कम थे। अगर यह खर्च उन्हीं में था, तो यह पहले ही गिना जा चुका है।';

  @override
  String get gaveWhenTitle =>
      'Did you give this money before your balance check?';

  @override
  String get cameWhenTitle => 'Did this money come before your balance check?';

  @override
  String get cameWhenBody =>
      'You had more than expected when you checked. If this was part of it, it is already counted.';

  @override
  String get spentBefore => 'हाँ, पहले का';

  @override
  String get spentAfter => 'नहीं, बाद का';

  @override
  String get cardBillHint =>
      'सिर्फ़ वह रकम लिखें जो आप खरीदते समय नहीं जोड़ते। जो खरीदारी जोड़ दी है, वह पहले से गिनी जा चुकी है।';

  @override
  String get undoFailed => 'इसे वापस नहीं लिया जा सका।';

  @override
  String get goalNeed => 'ज़रूरत';

  @override
  String get goalWant => 'चाहत';

  @override
  String get goalGift => 'उपहार';

  @override
  String get goalTrip => 'यात्रा';

  @override
  String get goalEmergency => 'इमरजेंसी फ़ंड';

  @override
  String get goalYearly => 'साल का खर्च';

  @override
  String get goalFinished => 'पूरा हुआ';

  @override
  String get goalPaused => 'रुका हुआ';

  @override
  String get goalReached => 'पूरे पैसे जमा हो गए';

  @override
  String get goalReachedHow => 'खर्च करते समय \"लक्ष्य से चुकाएँ\" चुनें।';

  @override
  String get goalNoPlan => 'अभी न तारीख है, न महीने की रकम';

  @override
  String goalNoMoney(String amount) {
    return 'हर महीने $amount चाहिए, पर इसके लिए अभी कोई पैसे तय नहीं हैं';
  }

  @override
  String goalReadyIn(String month) {
    return '$month में तैयार';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month में तैयार होगा, पर आपको $date तक चाहिए';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month में तैयार, देर से';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$total में से $amount';
  }

  @override
  String goalShare(String amount) {
    return 'इस महीने $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'इस महीने $amount, पर $needed चाहिए';
  }

  @override
  String get goalAdd => 'लक्ष्य जोड़ें';

  @override
  String get goalEdit => 'लक्ष्य बदलें';

  @override
  String get moveTop => 'सबसे ऊपर ले जाएँ';

  @override
  String get moveBottom => 'सबसे नीचे ले जाएँ';

  @override
  String get goalsReordered => 'क्रम बदल गया';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पूरे हुए लक्ष्य',
      one: '1 पूरा हुआ लक्ष्य',
      zero: '$count पूरे हुए लक्ष्य',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'महीने की रकम यहीं तक: $name';
  }

  @override
  String get goalsEmpty => 'आप किसके लिए बचत कर रहे हैं?';

  @override
  String get goalsEmptyBody =>
      'यात्रा, उपहार या मुश्किल समय के लिए। सबसे ज़रूरी लक्ष्य सबसे ऊपर रखें, महीने की रकम उसी क्रम में बँटेगी।';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month में खर्च के लिए $amount बचेंगे';
  }

  @override
  String goalsAllSet(String amount) {
    return 'इस महीने $amount अलग रखे';
  }

  @override
  String get goalThisMonth => 'इस महीने';

  @override
  String get goalThisMonthDone => 'अलग रखे';

  @override
  String goalNeedsNow(String amount) {
    return '$amount चाहिए';
  }

  @override
  String get goalsTitle => 'लक्ष्य';

  @override
  String get goalsAmountNone =>
      'चुनें कि हर महीने लक्ष्यों के लिए कितना रखना है।';

  @override
  String get goalsAmountChoose => 'रकम चुनें';

  @override
  String get goalsAmountTitle => 'हर महीने लक्ष्यों के लिए';

  @override
  String get goalsAmountBody =>
      'यह सिर्फ़ योजना है। पैसे तभी अलग रखे माने जाएँगे, जब आप बताएँगे।';

  @override
  String get goalsAmountLabel => 'हर महीने की रकम';

  @override
  String get paceGentle => 'आराम से';

  @override
  String get paceSteady => 'सामान्य';

  @override
  String get paceStrong => 'तेज़ी से';

  @override
  String get paceNote => 'बिलों के बाद बचे पैसों का 10%, 20% या 35%।';

  @override
  String setAsideAmount(String amount) {
    return '$amount अलग रखें';
  }

  @override
  String get setAsideTitle => 'लक्ष्यों के लिए अलग रखें';

  @override
  String goalsWaiting(String amount) {
    return 'लक्ष्यों के लिए $amount अलग रखें';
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
  String get goalCover => 'इसे लक्ष्य के पैसों से चुकाएँ';

  @override
  String get goalTarget => 'कितने पैसे चाहिए?';

  @override
  String get goalOpening => 'पहले से बचाए हों, तो कितने';

  @override
  String get goalPace => 'बचत कैसे करना चाहते हैं?';

  @override
  String get goalByDate => 'किसी तारीख तक';

  @override
  String get goalDate => 'कब तक चाहिए';

  @override
  String get goalByMonth => 'हर महीने';

  @override
  String get goalLater => 'बाद में';

  @override
  String get goalMonthly => 'हर महीने की रकम';

  @override
  String get goalRepeat => 'फिर आता है';

  @override
  String everyMonths(int count) {
    return 'हर $count महीने में';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'यानी हर महीने $amount, $month में तैयार।';
  }

  @override
  String get goalNoBank =>
      'Spendlight सिर्फ़ हिसाब रखता है। यह पैसे कहीं नहीं भेजता।';

  @override
  String get goalInIt => 'अभी इस लक्ष्य में';

  @override
  String goalHolds(String amount) {
    return 'अभी इसमें $amount हैं';
  }

  @override
  String get goalSoFar => 'अब तक अलग रखे';

  @override
  String goalOf(String amount) {
    return '$amount में से';
  }

  @override
  String get goalAMonth => 'हर महीने';

  @override
  String get goalLess => 'हर महीने कम';

  @override
  String get goalMore => 'हर महीने ज़्यादा';

  @override
  String goalPaceSaved(String amount) {
    return 'अब हर महीने $amount';
  }

  @override
  String goalNeededBy(String date) {
    return '$date तक चाहिए';
  }

  @override
  String goalGets(String amount) {
    return 'इसे इस महीने $amount मिलेंगे';
  }

  @override
  String get goalPausedBody => 'इसके लिए कोई पैसे तय नहीं हैं।';

  @override
  String get goalSpentOn => 'इस पर खर्च हुए';

  @override
  String get goalKept => 'बिल के लिए रखे';

  @override
  String get goalNext => 'अगली बार की योजना बनाएँ';

  @override
  String goalNextFor(String date) {
    return 'नया लक्ष्य, $date तक';
  }

  @override
  String get goalAddMoney => 'पैसे डालें';

  @override
  String get goalTakeOut => 'पैसे निकालें';

  @override
  String get goalTakeOutShort => 'निकालें';

  @override
  String get goalPause => 'यह लक्ष्य रोकें';

  @override
  String get goalResume => 'यह लक्ष्य फिर शुरू करें';

  @override
  String get goalEnd => 'यह लक्ष्य खत्म करें';

  @override
  String goalEnded(String name) {
    return '$name: खत्म किया';
  }

  @override
  String get goalHistory => 'अब तक का हिसाब';

  @override
  String get goalChartNow => 'अभी';

  @override
  String get goalSetAside => 'अलग रखे';

  @override
  String takeOutAmount(String amount) {
    return '$amount निकालें';
  }

  @override
  String saveAmount(String amount) {
    return '$amount सेव करें';
  }

  @override
  String get goalTakenOut => 'निकाले';

  @override
  String get goalPurchase => 'खरीदारी';

  @override
  String get goalMoveSpent =>
      'ये पैसे अब लक्ष्य में नहीं हैं, या किसी बिल के लिए रखे हैं। इसलिए यह लाइन नहीं हट सकती।';

  @override
  String get goalMoveRemoved => 'हिसाब से हटा दिया';

  @override
  String get goalMoneyFreed => 'पैसे इस महीने में लौट आए';

  @override
  String get goalMoneyAdded => 'अलग रख दिए';

  @override
  String goalFree(String amount) {
    return 'बाकी $amount निकालें';
  }

  @override
  String get goalNotEnough => 'लक्ष्य में इतने पैसे नहीं हैं।';

  @override
  String get goalFrom => 'कहाँ से लें';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'इसके बाद खर्च के लिए बचेंगे: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return '$amount कहाँ जाएँ?';
  }

  @override
  String get goalEndMonth => 'वापस इस महीने में';

  @override
  String goalEndOther(String name) {
    return 'लक्ष्य: $name';
  }

  @override
  String get goalEndKeep => 'बचाकर रखें';

  @override
  String get needs => 'ज़रूरतें';

  @override
  String get wants => 'चाहतें';

  @override
  String get savings => 'बचत';

  @override
  String budgetTitle(String month) {
    return '$month की लिमिट';
  }

  @override
  String get budgetChange => 'लिमिट बदलें';

  @override
  String get budgetSet => 'लिमिट सेट करें';

  @override
  String get budgetCategory => 'कैटेगरी की लिमिट सेट करें';

  @override
  String get budgetBody =>
      'लिमिट सिर्फ़ ध्यान दिलाने के लिए है। यह योजना में दिखती है और खर्च के लिए बचे पैसे कभी नहीं बदलती।';

  @override
  String get budgetFromMine => 'पिछले महीने से';

  @override
  String get budgetNoLimits => 'कोई लिमिट नहीं';

  @override
  String budgetNeedsLow(String amount) {
    return 'सिर्फ़ ज़रूरत के बिल $amount के हैं, जो इससे ज़्यादा है।';
  }

  @override
  String get budgetSavingsNote =>
      'बचत वही रकम है जो हर महीने लक्ष्यों के लिए है।';

  @override
  String get budgetLimit => 'महीने की लिमिट';

  @override
  String get budgetRemove => 'यह लिमिट हटाएँ';

  @override
  String percentOfPay(int percent) {
    return 'आपकी सैलरी का $percent%';
  }

  @override
  String get payFrom => 'कहाँ से चुकाएँ';

  @override
  String get payFromMonth => 'इस महीने के पैसे';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'लक्ष्य से $goal आएँगे। बाकी $rest इस महीने से।';
  }

  @override
  String get goalPaysOnce =>
      'सिर्फ़ इस महीने के लिए। कॉपी किए बिल फिर से महीने के पैसों से चुकेंगे।';

  @override
  String fromGoal(String amount) {
    return '$amount लक्ष्य से';
  }

  @override
  String paidFromGoals(String amount) {
    return 'लक्ष्यों से $amount और चुकाए गए। ये तभी गिन लिए गए थे जब अलग रखे थे।';
  }

  @override
  String leftToGoal(String name) {
    return 'लक्ष्य में डालें: $name';
  }

  @override
  String get incomeFor => 'ये पैसे कहाँ जाएँ?';

  @override
  String get incomeForMonth => 'इस महीने में';

  @override
  String balanceWithGoals(String amount) {
    return 'इसमें लक्ष्यों के $amount भी शामिल हैं';
  }

  @override
  String get everyYear => 'हर साल';

  @override
  String get everyTwoYears => 'हर 2 साल में';

  @override
  String goalNeedsMonthly(String amount) {
    return 'हर महीने $amount चाहिए';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'यानी हर महीने $amount। सेव करने के बाद चुनें कि हर महीने लक्ष्यों के लिए कितना रखना है, तब दिखेगा कि यह कब तैयार होगा।';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'यानी हर महीने $amount, पर महीने की पूरी रकम इससे ऊपर के लक्ष्यों में चली जाती है।';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'यानी हर महीने $amount। लक्ष्यों के लिए अभी जितनी रकम है, उससे यह $month में तैयार होगा।';
  }

  @override
  String get goalsNoSalary =>
      'लक्ष्य इस महीने की सैलरी के इंतज़ार में हैं। वह जोड़ी नहीं गई है, या देर से आने वाली है।';

  @override
  String get goalsNothingLeft =>
      'इस महीने सब पैसे बिलों में जा रहे हैं, इसलिए लक्ष्यों के लिए कुछ नहीं बचता।';

  @override
  String goalsLittleLeft(String amount) {
    return 'इस महीने बिलों के बाद लक्ष्यों के लिए सिर्फ़ $amount बचते हैं।';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, चुकाना बाकी';
  }

  @override
  String get goalGone => 'यह लक्ष्य अब यहाँ नहीं है।';

  @override
  String get goalNextBody =>
      'यह लक्ष्य खत्म होगा और अगली बार के लिए नया शुरू होगा।';

  @override
  String goalNextBodyDate(String date) {
    return 'यह लक्ष्य खत्म होगा और $date के लिए नया शुरू होगा।';
  }

  @override
  String goalNextMoney(String amount) {
    return 'इसमें बचे $amount उसमें चले जाएँगे।';
  }

  @override
  String get goalNextGo => 'शुरू करें';

  @override
  String get goalNextDone => 'अगला लक्ष्य शुरू हो गया';

  @override
  String get paceNeeded => 'जितना आपके लक्ष्यों को चाहिए';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount वापस लक्ष्य “$goal” में जाएँगे, क्योंकि पैसे वहीं से गए थे। खर्च के लिए बचे पैसे उतने ही रहेंगे।';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount वापस लक्ष्य “$goal” में जाएँगे, क्योंकि पहले पैसे वहीं से गए थे। सिर्फ़ बाकी रकम से इस महीने का खर्च घटेगा।';
  }

  @override
  String intoGoal(String amount) {
    return '$amount लक्ष्य में';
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
    return 'यह रकम इस लक्ष्य के लिए अलग रखी थी: $goal। इसे बदलने या हटाने पर लक्ष्य भी बदलेगा।';
  }

  @override
  String get importGoalShort =>
      'यहाँ के डेटा के साथ मिलाने पर एक लक्ष्य से उसमें मौजूद पैसों से ज़्यादा खर्च हो जाते। कुछ इंपोर्ट नहीं हुआ।';

  @override
  String get goalVeryLong => 'इस रफ़्तार से 50 साल से ज़्यादा लगेंगे।';

  @override
  String get reminders => 'बिल रिमाइंडर';

  @override
  String get remindersTurnOn => 'मुझे बिल याद दिलाएँ';

  @override
  String get remindersHint =>
      'आपका फ़ोन इन्हें दिखाता है, Spendlight लॉक हो तब भी।';

  @override
  String get remindersOffTitle => 'कोई बिल न छूटे';

  @override
  String get remindersOffBody =>
      'बिल की तारीख से एक दिन पहले, या जब आप चाहें, रिमाइंडर पाएँ।';

  @override
  String get remindersBlocked =>
      'आपका फ़ोन Spendlight को नोटिफ़िकेशन नहीं दिखाने देता, इसलिए रिमाइंडर नहीं आ सकते।';

  @override
  String get remindersStopped =>
      'आपका फ़ोन बैकग्राउंड में Spendlight को रोक देता है, इसलिए रिमाइंडर नहीं आएँगे।';

  @override
  String get openPhoneSettings => 'फ़ोन की सेटिंग खोलें';

  @override
  String get reminderNone => 'अभी याद दिलाने के लिए कोई बिल नहीं है।';

  @override
  String reminderNext(String date, String time) {
    return 'अगला रिमाइंडर: $date, $time के आसपास';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिलों की तारीख तय नहीं है, इसलिए उनके रिमाइंडर नहीं आएँगे',
      one: '1 बिल की तारीख तय नहीं है, इसलिए उसका रिमाइंडर नहीं आएगा',
      zero: '$count बिलों की तारीख तय नहीं है, इसलिए उनके रिमाइंडर नहीं आएँगे',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'कितने दिन पहले';

  @override
  String get onTheDay => 'उसी दिन';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
      zero: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
      zero: '$count दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return '$time के आसपास';
  }

  @override
  String get remindersTimeHint =>
      'बैटरी बचाने के लिए आपका फ़ोन इसे थोड़ी देर से दिखा सकता है।';

  @override
  String get remindersNewMonth => 'नया महीना तैयार करना भी याद दिलाएँ';

  @override
  String get remindersShow => 'रिमाइंडर में क्या दिखे';

  @override
  String get remindersCount => 'सिर्फ़ बिलों की गिनती';

  @override
  String get remindersNames => 'उनके नाम';

  @override
  String get remindersAmounts => 'नाम और रकम';

  @override
  String get remindersCountNote =>
      'Spendlight लॉक हो तब भी इसे दिखाने के लिए आपका फ़ोन बिलों की गिनती और तारीखें एन्क्रिप्टेड डेटा के बाहर रखता है।';

  @override
  String get remindersNamesNote =>
      'Spendlight लॉक हो तब भी इसे दिखाने के लिए आपका फ़ोन इसे एन्क्रिप्टेड डेटा के बाहर रखता है। स्क्रीन पर दूसरे लोग भी इसे देख सकते हैं।';

  @override
  String get remindersMissing => 'रिमाइंडर नहीं आ रहे?';

  @override
  String get remindersMissingBody =>
      'कुछ फ़ोन इस्तेमाल न हो रहे ऐप को रोक देते हैं, जिससे रिमाइंडर भी रुक जाते हैं। फ़ोन की सेटिंग में Spendlight को अपने-आप शुरू होने दें और बैटरी पर कोई रोक न रखें। रिमाइंडर के लिए यह भी ज़रूरी है कि आप दो महीने में कम से कम एक बार Spendlight खोलें।';

  @override
  String get reminderTest => 'टेस्ट रिमाइंडर भेजें';

  @override
  String get reminderTestTitle => 'टेस्ट रिमाइंडर';

  @override
  String get reminderTestBody => 'बिल रिमाइंडर आप तक पहुँच सकते हैं।';

  @override
  String get reminderTestSent =>
      'अब Spendlight बंद करें। टेस्ट एक-दो मिनट में आएगा।';

  @override
  String get reminderHidden => 'आपके लिए एक रिमाइंडर है';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिल चुकाने हैं',
      one: '1 बिल चुकाना है',
      zero: '$count बिल चुकाने हैं',
    );
    return '$date तक $_temp0';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$first से $last के बीच $count बिल चुकाने हैं';
  }

  @override
  String get reminderOpen => 'पूरी जानकारी के लिए Spendlight खोलें।';

  @override
  String reminderMore(int count) {
    return '$count और';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपने-आप चुकेंगे। खाते में काफ़ी पैसे रखें।',
      one: '1 अपने-आप चुकेगा। खाते में काफ़ी पैसे रखें।',
      zero: '$count अपने-आप चुकेंगे। खाते में काफ़ी पैसे रखें।',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month तैयार करने का समय आ गया है।';
  }

  @override
  String get reminderSetUpBody => 'पिछले महीने के बिल कॉपी करें।';

  @override
  String get reminderLast => 'रिमाइंडर पाते रहने के लिए Spendlight खोलें';

  @override
  String get reminderLastBody => 'आने वाले महीनों के बिल अभी तय नहीं हैं।';

  @override
  String get remindersOffer => 'बिल की तारीख से पहले रिमाइंडर चाहिए?';

  @override
  String get remindersChoose => 'रिमाइंडर चुनें';

  @override
  String get remindersNo => 'नहीं, रहने दें';

  @override
  String wasDue(String date) {
    return '$date तक चुकाना था';
  }

  @override
  String get reminder => 'रिमाइंडर';

  @override
  String get reminderToPay => 'चुकाना याद दिलाएँ';

  @override
  String get reminderPaidAutomatically => 'अपने-आप चुकता है';

  @override
  String get reminderOff => 'रिमाइंडर नहीं';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI और बैंक के स्टैंडिंग इंस्ट्रक्शन के लिए। एक दिन या उससे पहले याद दिलाया जाएगा, ताकि खाते में पैसे रहें। चुकने के बाद इसे खुद मार्क करें।';

  @override
  String get noDueDayShort => 'कोई नहीं';

  @override
  String get noCategory => 'कैटेगरी नहीं';

  @override
  String get insightsHidden => 'रकम के साथ चार्ट भी छिपे हुए हैं।';

  @override
  String get showAmounts => 'रकम दिखाएँ';

  @override
  String insightsNothing(String month) {
    return '$month में कुछ नहीं जोड़ा गया।';
  }

  @override
  String insightsSoFar(String month) {
    return '$month में अब तक के बिल और खर्च';
  }

  @override
  String insightsWhole(String month) {
    return '$month के बिल और खर्च';
  }

  @override
  String get insightsAsTables => 'टेबल में दिखाएँ';

  @override
  String get insightsAsCharts => 'चार्ट में दिखाएँ';

  @override
  String insightsGoals(String amount) {
    return 'लक्ष्यों से $amount और चुकाए गए, जो इसमें शामिल नहीं हैं।';
  }

  @override
  String get insightsUntracked => 'आपके बैलेंस मिलान से';

  @override
  String get insightsNegative => 'जितना खर्च हुआ, उससे ज़्यादा वापस आया';

  @override
  String get paceNoUntracked => 'जो खर्च आपने नहीं जोड़ा, वह भी इसमें नहीं है।';

  @override
  String get paceNoGoals => 'लक्ष्यों से जो चुकाया, वह इसमें नहीं है।';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'अब तक: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month के पहले $count दिन',
      one: '$month का पहला दिन',
      zero: '$month के पहले $count दिन',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'आपने $month के बीच में शुरुआत की, इसलिए अभी सही तुलना नहीं हो सकती।';
  }

  @override
  String get insightsTrend => 'छह महीने';

  @override
  String get insightsGroups => 'ज़रूरतें, चाहतें और बचत';

  @override
  String get insightsTables => 'चार्ट की जगह टेबल दिखाएँ';

  @override
  String get stateEmpty => 'कुछ सेव नहीं';

  @override
  String get stateSoFar => 'अब तक';

  @override
  String get stateNotSetUp => 'बिल नहीं जोड़े';

  @override
  String statePartway(String date) {
    return '$date से';
  }

  @override
  String get stateNothingLogged => 'कोई खर्च नहीं जोड़ा';

  @override
  String get trendLater => 'दूसरे महीने में कुछ जुड़ने पर यहाँ चार्ट दिखेगा।';

  @override
  String openMonth(String month) {
    return '$month खोलें';
  }

  @override
  String get dueDayShort => 'तारीख';

  @override
  String get trendOutline => 'सिर्फ़ किनारे वाला बार यानी अधूरा महीना।';

  @override
  String get trendGroups =>
      'कैटेगरी को ज़रूरत या चाहत उसी तरह गिना गया है जैसे अभी सेट है।';

  @override
  String chartMore(int count) {
    return '$count और';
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
    return 'बिल जो अभी नहीं चुकाए, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount अभी नहीं चुकाए';
  }

  @override
  String get chartNotLogged => 'नहीं जोड़ा गया';

  @override
  String get chartEveryday => 'रोज़ का खर्च';

  @override
  String get chartNoBills => 'बिल शामिल नहीं';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पहले $count दिन',
      one: 'पहला दिन',
      zero: 'पहले $count दिन',
    );
    return '$_temp0: $amount।';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'पूरे $count दिन: $amount।';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month में $amount खर्च हुए थे।';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month में $count दिनों में $amount खर्च हुए थे।';
  }

  @override
  String chartPlanned(String amount) {
    return '$amount की योजना';
  }

  @override
  String chartPlannedMore(String amount) {
    return '$amount और की योजना';
  }

  @override
  String get chartFree => 'बाकी';

  @override
  String get remindersOnBlocked => 'चालू, पर आपके फ़ोन ने रोका हुआ है';

  @override
  String get homeWidget => 'Home screen widget';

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
      'What is left to spend, and how much that is a day';

  @override
  String get homeWidgetHiddenNote =>
      'Without amounts, the widget shows only the name and a plus to add an expense.';

  @override
  String get homeWidgetWarning =>
      'With amounts on, anybody who sees your home screen sees them, also while Spendlight is locked. They are then kept outside your encrypted data.';

  @override
  String get homeWidgetAppHides =>
      '\"Hide amounts\" is on in the settings, so the widget hides them as well.';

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
    return '$month में कोई बिल या खर्च नहीं।';
  }

  @override
  String get tabBills => 'बिल';

  @override
  String get tabActivity => 'लेन-देन';

  @override
  String get activityEmptyTitle => 'अभी यहाँ कुछ नहीं है';

  @override
  String get activityEmptyBody =>
      'सभी महीनों के खर्च, चुकाए बिल और लक्ष्यों के पैसे यहाँ दिखते हैं।';

  @override
  String get billPaid => 'चुकाया बिल';

  @override
  String billFor(String month) {
    return '$month का बिल';
  }

  @override
  String moveItem(String name) {
    return 'जगह बदलें: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: अब $count में से $position नंबर पर';
  }

  @override
  String get tabs => 'टैब';

  @override
  String get tabsShown => 'सबसे नीचे';

  @override
  String get tabsRoom => 'महीना और उसके साथ तीन तक';

  @override
  String get tabsMonthHint => 'हमेशा सबसे पहले';

  @override
  String get tabsBillsHint => 'जो आप हर महीने चुकाते हैं';

  @override
  String tabsRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String tabsAdd(String name) {
    return '$name जोड़ें';
  }

  @override
  String get tabsOthers => 'बाकी पेज';

  @override
  String get tabsOthersHint => 'इन्हें आप सेटिंग से कभी भी खोल सकते हैं।';

  @override
  String get tabsFull =>
      'महीने के साथ तीन ही आते हैं। दूसरा जोड़ने के लिए एक हटाएँ। इन्हें आप सेटिंग से कभी भी खोल सकते हैं।';

  @override
  String get layoutUsual => 'सामान्य लेआउट पर लौटें';

  @override
  String get layoutReset => 'सामान्य लेआउट पर लौटें';

  @override
  String get layoutIsUsual => 'सामान्य लेआउट';

  @override
  String get layoutIsOwn => 'आपका अपना लेआउट';

  @override
  String get monthLayout => 'महीने की स्क्रीन';

  @override
  String get arrangePage => 'यह पेज अपने हिसाब से सजाएँ';

  @override
  String get sectionTop => 'खर्च के लिए बचे पैसे, और जो तय करना है';

  @override
  String get sectionTopHint => 'हमेशा सबसे ऊपर';

  @override
  String get sectionGoals => 'लक्ष्यों के पैसे';

  @override
  String get sectionGoalsHint =>
      'जब तक इस महीने का हिस्सा अलग नहीं रखा, तब तक दिखता है';

  @override
  String get sectionBillsHint => 'आगे चुकाने वाले बिल';

  @override
  String get sectionLimits => 'लिमिट';

  @override
  String get sectionLimitsHint => 'हर लिमिट में से कितना खर्च हुआ';

  @override
  String get sectionSpendingHint => 'इस महीने जोड़े गए खर्च';

  @override
  String get limitsNone => 'अभी कोई लिमिट नहीं।';

  @override
  String showAll(int count) {
    return 'सभी $count दिखाएँ';
  }

  @override
  String get seeAllActivity => 'सारे लेन-देन देखें';

  @override
  String get quickEntry => 'खर्च जोड़ना';

  @override
  String get quickEntrySaving => 'खर्च सेव करने के लिए';

  @override
  String get quickEntryTap => 'कैटेगरी पर टैप करें';

  @override
  String get quickEntryButton => '\'सेव करें\' बटन दबाएँ';

  @override
  String get quickEntryColumns => 'एक लाइन में कितनी';

  @override
  String get quickEntryTwoFit =>
      'अक्षर बड़े होने की वजह से एक लाइन में दो कैटेगरी आती हैं।';

  @override
  String get quickEntryOrder => 'उनका क्रम बदलें';

  @override
  String get quickEntryFields => 'क्या-क्या दिखे';

  @override
  String get quickEntryFieldsHint =>
      'जो छिपा हो, वह \'और\' के अंदर मिलता है, और ज़रूरत होने पर खुद दिखता है।';

  @override
  String get date => 'तारीख';

  @override
  String get payFromGoal => 'लक्ष्य से चुकाएँ';

  @override
  String get quickEntryHand => 'एक हाथ से';

  @override
  String get leftHanded => 'बाएँ हाथ के लिए';

  @override
  String get leftHandedHint => '+ और मिटाने का बटन बाईं ओर रखता है';

  @override
  String get more => 'और';

  @override
  String get pickCategory => 'कैटेगरी चुनें';

  @override
  String amountLeft(String amount) {
    return '$amount बचे';
  }

  @override
  String leftBefore(String amount) {
    return 'इससे पहले $amount बचे थे';
  }

  @override
  String get typeAmount => 'रकम लिखें, फिर कैटेगरी पर टैप करें';

  @override
  String get newCategory => 'नई';

  @override
  String paidFrom(String goal) {
    return 'लक्ष्य से चुकाया: $goal';
  }

  @override
  String get goalPaysAll => 'पूरे पैसे लक्ष्य से आएँगे।';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, और इस महीने से $rest';
  }

  @override
  String cardAdds(String amount) {
    return '$amount जुड़ेंगे';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'एक लाइन में $count',
      one: 'एक लाइन में 1',
      zero: 'एक लाइन में $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'आपके महीने';

  @override
  String get settingsLook => 'रंग-रूप और लेआउट';

  @override
  String get settingsPrivacy => 'प्राइवेसी और डेटा';

  @override
  String settingsBills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर महीने $count',
      zero: 'पहला बिल जोड़ें',
    );
    return '$_temp0';
  }

  @override
  String get settingsActivity => 'कुछ भी खोजें';

  @override
  String get settingsPlan => 'लक्ष्य और लिमिट';

  @override
  String get settingsInsights => 'पैसे कहाँ गए';

  @override
  String get look => 'थीम और रंग';

  @override
  String get themeBlackHint =>
      'अंधेरे में पेज पूरा काला रहता है। कुछ स्क्रीन पर इससे बैटरी बचती है।';

  @override
  String get strongText => 'गहरे अक्षर';

  @override
  String get strongTextHint => 'छोटे ग्रे अक्षर पढ़ना आसान करता है';

  @override
  String get accent => 'बटन और चुनी हुई चीज़ें';

  @override
  String get backgrounds => 'बैकग्राउंड';

  @override
  String get backgroundsBlack =>
      'पूरी काली थीम में पेज अंधेरे में काला ही रहता है। इससे शीट और लाइनों का रंग बदलता है।';

  @override
  String get colourOwn => 'अपना रंग';

  @override
  String get coloursOriginal => 'शुरू वाले रंग रखें';

  @override
  String get coloursChanged => 'रंग बदल गए';

  @override
  String get colourInk => 'स्याही';

  @override
  String get colourTeal => 'टील';

  @override
  String get colourSky => 'आसमानी';

  @override
  String get colourViolet => 'बैंगनी';

  @override
  String get colourPlum => 'जामुनी';

  @override
  String get colourLeaf => 'पत्ती';

  @override
  String get colourSlate => 'स्लेटी';

  @override
  String get colourLamplight => 'हल्का नीला';

  @override
  String get colourGrey => 'ग्रे';

  @override
  String get colourSea => 'समुद्री';

  @override
  String get colourSage => 'हल्का हरा';

  @override
  String get colourLilac => 'हल्का बैंगनी';

  @override
  String get colourRose => 'गुलाब';

  @override
  String get hueBrown => 'भूरा';

  @override
  String get hueOlive => 'जैतूनी';

  @override
  String get huePink => 'गुलाबी';

  @override
  String get hueRed => 'लाल';

  @override
  String get hueOrange => 'नारंगी';

  @override
  String get hueYellow => 'पीला';

  @override
  String get hueLime => 'नींबू हरा';

  @override
  String get hueGreen => 'हरा';

  @override
  String get hueTeal => 'टील';

  @override
  String get hueSky => 'आसमानी';

  @override
  String get hueBlue => 'नीला';

  @override
  String get hueViolet => 'बैंगनी';

  @override
  String get huePurple => 'जामुनी';

  @override
  String hueGreyish(String name) {
    return 'फीका $name';
  }

  @override
  String colourHue(String name) {
    return 'रंग: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'गहराई: $percent%';
  }

  @override
  String get colourCode => 'रंग का कोड';

  @override
  String get colourCodeHint => 'अगर आपके पास हो, जैसे 2F6B5E';

  @override
  String get colourCodeWrong => '6 अक्षर और अंक लिखें, जैसे 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'लाइट थीम में $light और डार्क में $dark दिखता है, ताकि सब कुछ पढ़ा जा सके।';
  }

  @override
  String get colourLikeAvailable =>
      'यह बचे हुए पैसों के रंग से बहुत मिलता है। सबसे पास का दूसरा रंग लगाया गया है।';

  @override
  String get colourLikeOver =>
      'यह ज़्यादा खर्च के रंग से बहुत मिलता है। सबसे पास का दूसरा रंग लगाया गया है।';

  @override
  String get colourPreview => 'ऐप कैसा दिखेगा, इसका नमूना';

  @override
  String get colourExample => 'अक्षर और बटन ऐसे दिखेंगे।';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'लाइट थीम में $light और डार्क में $dark दिखता है। पेज हमेशा बहुत हल्का या बहुत गहरा होता है।';
  }

  @override
  String get cloud => 'Google बैकअप';

  @override
  String get cloudBody =>
      'क्लाउड में एक कॉपी, ताकि नए फ़ोन पर सब कुछ वापस मिल सके।';

  @override
  String get cloudOff => 'बंद';

  @override
  String get cloudNotHere => 'ऐप की इस कॉपी में उपलब्ध नहीं';

  @override
  String get cloudIntro =>
      'आपके सारे डेटा की एन्क्रिप्टेड कॉपी Google के क्लाउड में रखता है। नए फ़ोन पर यह आपके Google खाते और बैकअप पासवर्ड से वापस मिलती है।';

  @override
  String get cloudIntroLockTitle => 'इसे सिर्फ़ आप पढ़ सकते हैं';

  @override
  String get cloudIntroLock =>
      'यह इसी फ़ोन पर ऐसे पासवर्ड से एन्क्रिप्ट होता है जो सिर्फ़ आप जानते हैं। आपके नाम, रकम या नोट कोई और नहीं पढ़ सकता, यह बैकअप चलाने वाले भी नहीं।';

  @override
  String get cloudIntroSeenTitle => 'क्या दिख सकता है';

  @override
  String get cloudIntroSeen =>
      'वे आपका Google नाम, फ़ोटो और ईमेल पता, आपके साइन इन और बैकअप का समय, और बैकअप का साइज़ देख सकते हैं।';

  @override
  String get cloudIntroLostTitle => 'पासवर्ड संभालकर रखें';

  @override
  String get cloudIntroLost =>
      'बैकअप पासवर्ड कोई वापस नहीं ला सकता। उसके बिना नए फ़ोन पर आपका बैकअप नहीं खुलेगा।';

  @override
  String get cloudIntroRestore =>
      'उसी Google खाते से साइन इन करें जिससे बैकअप लिया था। कुछ भी बदलने से पहले आप देख पाएँगे कि उसमें क्या है।';

  @override
  String get cloudSignIn => 'Google से जारी रखें';

  @override
  String get cloudSignInAgain => 'फिर से साइन इन करें';

  @override
  String get cloudNobody => 'साइन इन पूरा नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get cloudOtherAccount => 'दूसरा खाता इस्तेमाल करें';

  @override
  String get cloudNone => 'इस Google खाते में कोई बैकअप नहीं है।';

  @override
  String get cloudChoose => 'बैकअप पासवर्ड चुनें';

  @override
  String get cloudChooseBody =>
      'नए फ़ोन पर इसकी ज़रूरत पड़ेगी। इसे लिखकर सुरक्षित जगह रखें। इसे कोई वापस नहीं ला सकता।';

  @override
  String get cloudPassword => 'बैकअप पासवर्ड';

  @override
  String get cloudPasswordWeak =>
      'कम से कम 10 अक्षर या अंक रखें, जिनमें 5 अलग-अलग हों, और सिर्फ़ अंक न हों';

  @override
  String get cloudStart => 'बैकअप चालू करें';

  @override
  String get cloudEnter => 'अपना बैकअप पासवर्ड डालें';

  @override
  String get cloudEnterBody =>
      'वही पासवर्ड जो आपने बैकअप चालू करते समय चुना था। बाद में बदला हो, तो सबसे नया वाला।';

  @override
  String get cloudUnlock => 'जारी रखें';

  @override
  String get cloudWrong => 'यह सही बैकअप पासवर्ड नहीं है।';

  @override
  String get cloudForgot => 'पासवर्ड याद नहीं';

  @override
  String get cloudForgotBody =>
      'क्लाउड का बैकअप पासवर्ड के बिना नहीं खुल सकता। आप उसे हटाकर नया शुरू कर सकते हैं। अगर किसी दूसरे फ़ोन पर बैकअप अब भी चालू है, तो उसे हटाने के बजाय वहाँ नया पासवर्ड चुनें।';

  @override
  String get cloudNow => 'अभी बैकअप लें';

  @override
  String get cloudSaving => 'बैकअप हो रहा है';

  @override
  String get cloudNever => 'अभी कोई बैकअप नहीं';

  @override
  String get cloudLastTitle => 'पिछला बैकअप';

  @override
  String get cloudUnchanged => 'तब से कुछ नहीं बदला है।';

  @override
  String get cloudEvery => 'अपने-आप बैकअप लें';

  @override
  String get cloudEveryBody =>
      'जब आप ऐप इस्तेमाल कर रहे हों, और सिर्फ़ कुछ बदलने पर।';

  @override
  String get cloudEveryDay => 'हर दिन';

  @override
  String get cloudEveryWeek => 'हर हफ़्ते';

  @override
  String get cloudEveryNever => 'कभी नहीं';

  @override
  String get cloudCopies => 'बैकअप';

  @override
  String get cloudCopiesBody =>
      'किसी पर टैप करके देखें कि उसमें क्या है। जब तक आप रीस्टोर नहीं चुनते, कुछ नहीं बदलेगा।';

  @override
  String get cloudCopiesNone => 'अभी कोई बैकअप नहीं है।';

  @override
  String get cloudCopyGone => 'इसकी जगह नया बैकअप आ गया है। फिर से चुनें।';

  @override
  String get cloudCopyDamaged => 'यह बैकअप नहीं खुल पाया। कोई दूसरा चुनें।';

  @override
  String get cloudChange => 'बैकअप पासवर्ड बदलें';

  @override
  String get cloudNewPassword => 'नया पासवर्ड';

  @override
  String get cloudChanged => 'बैकअप पासवर्ड बदल गया';

  @override
  String get cloudChangeOpens =>
      'फिर आपके सभी बैकअप नए पासवर्ड से खुलेंगे, पुराने से नहीं।';

  @override
  String get cloudChangeKnown =>
      'अगर कोई और पुराना पासवर्ड जानता है, तो क्लाउड बैकअप हटाकर नया शुरू करें।';

  @override
  String get cloudTurnOff => 'इस फ़ोन पर बंद करें';

  @override
  String get cloudTurnOffBody =>
      'यह फ़ोन अब बैकअप नहीं लेगा। जो क्लाउड में है, वह रहेगा, और बैकअप पासवर्ड से आप इसे फिर चालू कर सकते हैं।';

  @override
  String get cloudDelete => 'क्लाउड बैकअप हटाएँ';

  @override
  String get cloudDeleteBody =>
      'इससे इस Google खाते के सभी बैकअप क्लाउड से हट जाएँगे, आपके सभी फ़ोन के लिए। इस फ़ोन का डेटा बना रहेगा। पहले Google आपसे एक बार फिर साइन इन करने को कहेगा।';

  @override
  String get cloudDeleted => 'क्लाउड बैकअप हटा दिया';

  @override
  String get cloudNeedsYou => 'आपके बैकअप पर ध्यान देना ज़रूरी है';

  @override
  String get cloudLastToday => 'आज बैकअप हुआ';

  @override
  String get cloudShrunk =>
      'इस फ़ोन पर पिछले बैकअप से बहुत कम जानकारी है, इसलिए बैकअप नहीं लिया गया। कुछ गायब लगे, तो कोई पुराना बैकअप खोलें। सब ठीक हो, तो ऐसे ही बैकअप लें।';

  @override
  String get cloudShrunkGo => 'ऐसे ही बैकअप लें';

  @override
  String get cloudOtherPhone =>
      'सबसे नया बैकअप इस फ़ोन का नहीं है। उसे खोलकर यहाँ रीस्टोर करें, या इस फ़ोन का डेटा रखें और उसका बैकअप लें। दोनों को मिलाया नहीं जा सकता।';

  @override
  String get cloudOtherPhoneGo => 'इस फ़ोन का डेटा रखें';

  @override
  String get cloudGone =>
      'बैकअप हटा दिया गया, या किसी दूसरे फ़ोन पर नए सिरे से शुरू हुआ। इस फ़ोन से अभी कोई बैकअप नहीं हो रहा।';

  @override
  String get cloudGoneGo => 'फिर से चालू करें';

  @override
  String get cloudOffline =>
      'कनेक्शन नहीं है। इंटरनेट जाँचें और फिर से कोशिश करें।';

  @override
  String get cloudAsksAgain =>
      'अगले बैकअप से पहले Google आपसे फिर साइन इन करने को कह रहा है।';

  @override
  String get cloudBusy =>
      'बैकअप सेवा की सीमा फ़िलहाल पूरी हो गई है। इस फ़ोन पर सब सुरक्षित है। कल फिर कोशिश करें।';

  @override
  String get cloudChangedElsewhere =>
      'उसी समय किसी दूसरे फ़ोन ने बैकअप इस्तेमाल किया। फिर से कोशिश करें।';

  @override
  String get cloudRefused =>
      'Google बैकअप के लिए ऐप का यह वर्शन स्वीकार नहीं करता। इस फ़ोन पर सब सुरक्षित है।';

  @override
  String get cloudTemporary =>
      'अभी Google में कोई दिक्कत है। बाद में फिर कोशिश करें।';

  @override
  String get cloudTooLarge =>
      'यह क्लाउड बैकअप के लिए बहुत बड़ा है। इसकी जगह बैकअप फ़ाइल सेव करें।';

  @override
  String get cloudHasOlder =>
      'इस Google खाते में पहले से बैकअप हैं। कोई एक खोलकर यहाँ रीस्टोर करें, या इस फ़ोन का डेटा रखें और उसका बैकअप लें। दोनों को मिलाया नहीं जा सकता।';

  @override
  String get cloudNoSignIn =>
      'Google से साइन इन नहीं हो पाया। देखें कि इंटरनेट चल रहा है और इस फ़ोन पर Google खाता है, फिर कोशिश करें।';

  @override
  String get cloudUnsurePassword =>
      'ठीक उसी समय कनेक्शन टूट गया। हो सकता है पुराना पासवर्ड चले, या नया। इसे एक बार फिर बदलें, और उसके बाद ही लिखकर रखें।';

  @override
  String get cloudWrongAccount =>
      'यह दूसरा Google खाता है। इसे बदलने के लिए पहले इस फ़ोन पर बैकअप बंद करें।';

  @override
  String get cloudFailed => 'यह नहीं हो पाया। फिर से कोशिश करें।';

  @override
  String get cloudSeeWhat => 'देखें, क्या करना है';

  @override
  String cloudLastWhen(String moment) {
    return 'पिछला बैकअप: $moment';
  }

  @override
  String momentToday(String time) {
    return 'आज, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'कल, $time';
  }

  @override
  String get fromGoogle => 'Google से वापस लाएँ';

  @override
  String get eraseFilesStay =>
      'आपकी सेव की हुई बैकअप फ़ाइलें जहाँ हैं, वहीं रहेंगी।';

  @override
  String get eraseCloudStays =>
      'क्लाउड के बैकअप और बैकअप फ़ाइलें बनी रहेंगी। क्लाउड बैकअप भी हटाना हो, तो पहले \'बैकअप और फ़ाइलें\' में जाकर हटाएँ।';

  @override
  String cloudLast(String date) {
    return 'पिछला बैकअप $date';
  }

  @override
  String get about => 'Spendlight के बारे में';

  @override
  String get aboutBody =>
      'महीने के पैसों की निजी योजना के लिए ऐप। मुफ़्त और ओपन सोर्स, बिना विज्ञापन, बिना ट्रैकिंग और बिना खाता बनाए।';

  @override
  String get aboutAdvice =>
      'Spendlight हिसाब रखने में मदद करता है। यह पैसों से जुड़ी सलाह नहीं देता।';

  @override
  String get aboutPrivacy => 'प्राइवेसी पॉलिसी';

  @override
  String get aboutPrivacyHint => 'क्या कहाँ रखा जाता है और कौन देख सकता है';

  @override
  String get aboutSource => 'सोर्स कोड';

  @override
  String get aboutSourceHint =>
      'कोई भी इसे पढ़, इस्तेमाल और बेहतर कर सकता है (MIT लाइसेंस)';

  @override
  String get aboutProblem => 'दिक्कत या सुझाव भेजें';

  @override
  String get aboutProblemHint =>
      'वहाँ जो लिखेंगे, उसे सब पढ़ सकते हैं। अपनी रकम न लिखें।';

  @override
  String get aboutSecurity => 'सुरक्षा से जुड़ी दिक्कत बताएँ';

  @override
  String get aboutLicences => 'इसमें इस्तेमाल हुई चीज़ों के लाइसेंस';

  @override
  String get opensBrowser => 'ब्राउज़र खुलेगा';

  @override
  String get language => 'भाषा';

  @override
  String get languageIntro =>
      'ऐप आपकी चुनी भाषा में चलेगा, लॉक स्क्रीन और रिमाइंडर में भी। आपने खुद जो लिखा है, वह वैसा ही रहेगा।';

  @override
  String get languageIsNew =>
      'यह अनुवाद नया है और हिन्दी बोलने वाले किसी व्यक्ति ने इसे अभी जाँचा नहीं है। कुछ शब्द अटपटे या गलत हो सकते हैं। तारीख और रकम आपके फ़ोन के क्षेत्र के हिसाब से लिखी जाती हैं।';

  @override
  String get languageReport => 'गलत शब्द की जानकारी दें';

  @override
  String get setAsideNow => 'अलग रखें';

  @override
  String twoSentences(String first, String second) {
    return '$first। $second।';
  }

  @override
  String get deviceAuthTitle => 'अपनी पहचान दिखाएँ';

  @override
  String get deviceAuthHint => 'फ़िंगरप्रिंट, चेहरे या स्क्रीन लॉक से';

  @override
  String aboutVersion(String version) {
    return 'वर्शन $version';
  }

  @override
  String get amountHidden => 'रकम छिपी है';

  @override
  String get suggestionNo => 'नहीं';

  @override
  String get suggestionStop => 'ये बंद करें';

  @override
  String get suggestionStopLabel => 'ऐसे सुझाव बंद करें';

  @override
  String get pinAgain => 'अब आप फिर से PIN डाल सकते हैं';

  @override
  String get iconCoffee => 'कॉफ़ी';

  @override
  String get iconCar => 'कार';

  @override
  String get iconFuel => 'पेट्रोल';

  @override
  String get iconTravel => 'यात्रा';

  @override
  String get iconClothes => 'कपड़े';

  @override
  String get iconPhone => 'फ़ोन';

  @override
  String get iconFitness => 'फ़िटनेस';

  @override
  String get iconEducation => 'पढ़ाई';

  @override
  String get iconChildren => 'बच्चे';

  @override
  String get iconPets => 'पालतू जानवर';

  @override
  String get iconGiving => 'दान';

  @override
  String get iconGames => 'गेम';

  @override
  String get iconSubscriptions => 'सब्सक्रिप्शन';

  @override
  String get iconWork => 'काम';

  @override
  String get suggestions => 'सुझाव';

  @override
  String get suggestionsIntro =>
      'ये आपकी जोड़ी हुई जानकारी से इसी फ़ोन पर बनते हैं। जब तक आप टैप नहीं करते, कोई रकम न सेव होती है, न बदलती है।';

  @override
  String get suggestionsOnPhone => 'इसी फ़ोन पर बनते हैं';

  @override
  String get suggestionsAllOn => 'सब चालू';

  @override
  String get suggestionsAllOff => 'सब बंद';

  @override
  String suggestionsSomeOn(int count) {
    return '$count चालू';
  }

  @override
  String get suggestionsAdding => 'जब आप खर्च जोड़ते हैं';

  @override
  String get suggestionsAhead => 'आगे की तैयारी';

  @override
  String get suggestUsualHint => 'एक टैप में जोड़ने के लिए तैयार';

  @override
  String get suggestNotesHint => 'नोट पूरा करता है और उसकी कैटेगरी चुनता है';

  @override
  String get suggestBillsHint => 'खर्च बिल जैसा लगे, तो पूछता है';

  @override
  String get suggestTwiceHint => 'वही खर्च पहले से हो, तो बताता है';

  @override
  String get suggestLeavesHint => 'सेव करने से पहले दिखाता है';

  @override
  String get suggestRangeHint => 'पिछले महीनों के हिसाब से अंदाज़ा';

  @override
  String get suggestMonthlyHint => 'उन्हें बिल बनाने का सुझाव देता है';

  @override
  String get suggestAmountsHint =>
      'बिल कॉपी करते समय वह रकम सुझाता है जो आपने असल में चुकाई';

  @override
  String get suggestYearlyHint => 'उनके लिए बचत करना याद दिलाता है';

  @override
  String get suggestUsual => 'आपके रोज़ के खर्च';

  @override
  String get suggestNotes => 'कैटेगरी और नोट';

  @override
  String get suggestBills => 'दो बार गिने बिल';

  @override
  String get suggestTwice => 'दो बार जोड़े खर्च';

  @override
  String get suggestLeaves => 'खर्च के बाद कितना बचेगा';

  @override
  String get suggestRange => 'महीने के आखिर में कितना बचेगा';

  @override
  String get suggestMonthly => 'हर महीने के खर्च';

  @override
  String get suggestAmounts => 'बिल की रकम';

  @override
  String get suggestYearly => 'साल में एक बार के खर्च';

  @override
  String get suggestionsStop => 'ये बंद करें';

  @override
  String get suggestionsStopAll => 'सुझाव बंद करें';

  @override
  String get suggestionsStopped => 'अब ये नहीं दिखेंगे।';

  @override
  String get suggestionsAskAgain =>
      'जिन पर मैंने \'नहीं\' कहा, उनके बारे में फिर पूछें';

  @override
  String get suggestionsAsksAgain =>
      'Spendlight इनके बारे में फिर पूछ सकता है।';

  @override
  String get stopUsual => 'रोज़ के खर्च दिखाना बंद करें';

  @override
  String get stopCategories => 'कैटेगरी सुझाना बंद करें';

  @override
  String get stopNotes => 'नोट सुझाना बंद करें';

  @override
  String get stopBills => 'बिल के बारे में पूछना बंद करें';

  @override
  String get usual => 'रोज़ के';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'क्योंकि आपने इसे पिछले $within दिनों में से $days दिन जोड़ा।';
  }

  @override
  String get usualHide => 'इसे छिपाएँ';

  @override
  String billTick(String name) {
    return '$name: चुका दिया';
  }

  @override
  String billTickHint(String date) {
    return '$date का बिल, पहले से गिना हुआ';
  }

  @override
  String get billTickHintNoDate => 'बाकी बिल, पहले से गिना हुआ';

  @override
  String billTicked(String name) {
    return '$name: चुकाया';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved। यही खर्च आपने $time पर भी जोड़ा था।';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved। उस दिन यही खर्च पहले से है।';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved। $name: $amount का बिल चुकाया हुआ मार्क है।';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date को आपने $amount जोड़े, कैटेगरी $category। क्या वह इसी बिल का भुगतान था: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date को आपने $amount जोड़े, कैटेगरी $category। क्या वह इसी का भुगतान था: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'क्योंकि $amount का बिल अब भी बाकी है, इसलिए दोनों गिने जा रहे हैं।';
  }

  @override
  String get countedTwiceYes => 'हाँ, एक ही भुगतान है';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: चुकाया। अलग से जोड़ा खर्च हटा दिया।';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return 'पिछली $count बार $note: $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '$note: ज़्यादातर $category';
  }

  @override
  String noteWord(String word) {
    return '$word शब्द की वजह से';
  }

  @override
  String noteNotFor(String note) {
    return 'इसके लिए नहीं: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस महीने “$note” के $count और खर्च कैटेगरी $from में हैं',
      one: 'इस महीने “$note” का 1 और खर्च कैटेगरी $from में है',
      zero: 'इस महीने “$note” के $count और खर्च कैटेगरी $from में हैं',
    );
    return 'कैटेगरी अब $to है। $_temp0।';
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
      other: '$month में “$note” के $count और खर्च कैटेगरी $from में हैं',
      one: '$month में “$note” का 1 और खर्च कैटेगरी $from में है',
      zero: '$month में “$note” के $count और खर्च कैटेगरी $from में हैं',
    );
    return 'कैटेगरी अब $to है। $_temp0।';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'उन्हें भी बदलें',
      one: 'उसे भी बदलें',
      zero: 'उन्हें भी बदलें',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count की कैटेगरी अब $to है';
  }

  @override
  String leaves(String amount) {
    return '$amount बचेंगे';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'कल से रोज़ करीब $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'बचे पैसों से $amount ज़्यादा';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'पैसे इस लक्ष्य से जाएँगे: $goal। इस महीने से कुछ नहीं घटेगा।';
  }

  @override
  String get search => 'खोजें';

  @override
  String get searchHint => 'नोट, बिल या रकम खोजें';

  @override
  String get searchOften => 'अक्सर';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिले',
      one: '1 मिला',
      zero: '$count मिले',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found। पिछली बार: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found। पिछली बार: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” के लिए कुछ नहीं मिला';
  }

  @override
  String get searchNothingHint =>
      'कुछ अक्षर ही काफ़ी हैं। कैटेगरी या महीने का नाम भी खोज सकते हैं।';

  @override
  String get searchClear => 'खोज मिटाएँ';

  @override
  String get searchOver => 'ज़्यादा,ज्यादा,ऊपर,अधिक,zyada,jyada,upar';

  @override
  String get searchUnder => 'कम,नीचे,kam,neeche,niche';

  @override
  String get addAgain => 'आज फिर जोड़ें';

  @override
  String useAmount(String amount) {
    return '$amount रखें';
  }

  @override
  String get amountSameTwice => 'पिछली 2 बार आपने यही चुकाया';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'पिछली 3 रकमों के बीच की: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'पिछले साल $month में इतनी थी';
  }

  @override
  String get alsoPaid => 'आपने यह भी चुकाया';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'लगातार 3 महीने खुद जोड़ा';

  @override
  String monthly(String name, String amount, String day) {
    return '$name, हर महीने $day तारीख के आसपास करीब $amount। इसे बिल बनाएँ?';
  }

  @override
  String get monthlyReason => 'क्योंकि आपने इसे लगातार 3 महीने जोड़ा।';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, about $amount every $count months. Make it a bill?';
  }

  @override
  String seldomReason(int count) {
    return 'Because you added this every $count months, 3 times in a row.';
  }

  @override
  String get monthlyYes => 'बिल बनाएँ';

  @override
  String monthlyDone(String name) {
    return '$name अब बिल है। बचे पैसे उतने ही रहेंगे।';
  }

  @override
  String rangeLatest(int count) {
    return 'पिछले $count महीनों जैसा रहा, तो:';
  }

  @override
  String rangeEarlier(int count) {
    return 'पहले के $count महीनों जैसा रहा, तो:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'आखिर में $low से $high बचेंगे';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over ज़्यादा खर्च से लेकर $left बचने तक';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low से $high ज़्यादा खर्च होंगे';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'उन महीनों के आखिरी $days दिनों में आपने $low से $high तक खर्च किए। जो बिल बाकी हैं, वे पहले ही घटा दिए गए हैं।';
  }

  @override
  String rangeGoals(String amount) {
    return 'लक्ष्यों के लिए तय $amount अभी इसमें से नहीं घटे हैं।';
  }

  @override
  String get rangeStop => 'यह दिखाना बंद करें';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount। अगली बार के लिए हर महीने थोड़ी बचत करें?';
  }

  @override
  String get yearlyPaidReason =>
      'क्योंकि बीमा, फ़ीस और टैक्स अक्सर फिर आते हैं।';

  @override
  String get yearlySave => 'इसके लिए बचत करें';

  @override
  String get comingUp => 'आने वाले खर्च';

  @override
  String coming(String name, String date, String amount) {
    return '$name: $date के आसपास फिर चुकाना पड़ सकता है। पिछले साल $amount लगे थे।';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: $date के आसपास फिर चुकाना पड़ सकता है। पिछली बार $amount लगे थे।';
  }

  @override
  String comingReason(String month) {
    return 'क्योंकि आपने इसे पिछले साल $month में चुकाया था।';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'क्योंकि आपने इसे इस साल $month में चुकाया था।';
  }

  @override
  String comingReasonTwice(String month) {
    return 'क्योंकि आपने इसे पिछले दोनों साल $month में चुकाया था।';
  }

  @override
  String get comingNo => 'इस साल नहीं';

  @override
  String comingNoTo(String name) {
    return 'इस साल नहीं: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'इसके लिए बचत करें: $name';
  }

  @override
  String get updates => 'अपडेट';

  @override
  String get updatesNew => 'नया वर्शन';

  @override
  String get updatesAsk => 'क्या Spendlight अपडेट खोज सकता है?';

  @override
  String get updatesAskBody =>
      'दिन में करीब एक बार यह GitHub से सबसे नए वर्शन के बारे में पूछता है। तब GitHub को आपके फ़ोन का इंटरनेट पता दिखता है, जैसे किसी भी वेबसाइट को दिखता है। आपके या आपके पैसों के बारे में कुछ नहीं भेजा जाता।';

  @override
  String get updatesYes => 'हाँ';

  @override
  String get updatesNo => 'नहीं';

  @override
  String get updatesAnswered =>
      'इसे आप सेटिंग में \'अपडेट\' में जाकर बदल सकते हैं।';

  @override
  String updatesFound(String version) {
    return 'वर्शन $version आ गया है';
  }

  @override
  String get updatesStays =>
      'अपडेट से सिर्फ़ ऐप बदलता है। आपका डेटा बना रहता है।';

  @override
  String get updatesSee => 'नया क्या है';

  @override
  String get updatesSkip => 'यह वर्शन छोड़ें';

  @override
  String get updatesSkipped =>
      'आपने यह वर्शन छोड़ दिया था, इसलिए महीने की स्क्रीन पर इसका ज़िक्र नहीं है।';

  @override
  String updatesSize(String version, int megabytes) {
    return 'आपके पास $version है। डाउनलोड $megabytes MB का है।';
  }

  @override
  String get updatesGet => 'डाउनलोड करके इंस्टॉल करें';

  @override
  String get updatesReady =>
      'डाउनलोड हो गया है। अब सिर्फ़ इंस्टॉल करना बाकी है।';

  @override
  String get updatesInstall => 'इंस्टॉल करें';

  @override
  String get updatesNewest => 'आपके पास सबसे नया वर्शन है';

  @override
  String get updatesNever => 'Spendlight ने अभी तक नया वर्शन नहीं खोजा है।';

  @override
  String updatesLooked(String moment) {
    return 'पिछली बार खोजा: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'वर्शन $version में इस फ़ोन के लिए फ़ाइल नहीं है';
  }

  @override
  String get updatesNotForPhoneBody =>
      'जो वर्शन आपके पास है, उसे इस्तेमाल करते रह सकते हैं।';

  @override
  String get updatesCheck => 'अभी देखें';

  @override
  String get updatesLooking => 'नया वर्शन खोजा जा रहा है';

  @override
  String updatesDownloading(String version) {
    return 'वर्शन $version डाउनलोड हो रहा है';
  }

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytes में से $received MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent% डाउनलोड हुआ';
  }

  @override
  String get updatesMeanwhile =>
      'तब तक आप Spendlight इस्तेमाल कर सकते हैं। पूरा होने तक इसे खुला रखें।';

  @override
  String get updatesChecking => 'फ़ाइल जाँची जा रही है';

  @override
  String get updatesCheckingBody =>
      'फ़ाइल पूरी होनी चाहिए और Spendlight की ही होनी चाहिए।';

  @override
  String get updatesAllow => 'पहले आपके फ़ोन को इसकी इजाज़त देनी होगी';

  @override
  String get updatesAllowBody =>
      'अगले पेज पर Spendlight को ऐप इंस्टॉल करने की इजाज़त दें और फिर यहाँ लौट आएँ। वह इसे सिर्फ़ अपने अपडेट के लिए इस्तेमाल करता है।';

  @override
  String updatesInstalling(String version) {
    return 'वर्शन $version इंस्टॉल हो रहा है';
  }

  @override
  String get updatesInstallingBody =>
      'इंस्टॉल करने से पहले आपका फ़ोन आपसे पूछेगा। फिर Spendlight बंद होगा, और आपका डेटा बना रहेगा।';

  @override
  String updatesNews(String version) {
    return '$version में नया';
  }

  @override
  String get updatesOnGitHub => 'GitHub पर और देखें';

  @override
  String get updatesNoNotes => 'इस वर्शन के बारे में कुछ नहीं लिखा है।';

  @override
  String get updatesTurnOn => 'अपडेट खोजें';

  @override
  String get updatesTurnOnHint => 'दिन में करीब एक बार, जब ऐप खुला हो';

  @override
  String get updatesPrivacy =>
      'अपडेट GitHub से आते हैं, जिसे तब आपके फ़ोन का इंटरनेट पता दिखता है, जैसे किसी भी वेबसाइट को दिखता है। आपके या आपके पैसों के बारे में कुछ नहीं भेजा जाता।';

  @override
  String get updatesBackup => 'पहले बैकअप सेव करें';

  @override
  String get updatesBackupHint => 'पिछले एक हफ़्ते का कोई Google बैकअप नहीं है';

  @override
  String get updatesElsewhere =>
      'Spendlight की यह कॉपी खुद अपडेट नहीं खोजती। नए वर्शन वहीं से मिलेंगे जहाँ से इसे इंस्टॉल किया था।';

  @override
  String get updatesOffline =>
      'कनेक्शन नहीं है। इंटरनेट जाँचें और फिर से कोशिश करें।';

  @override
  String get updatesTooOften =>
      'इस नेटवर्क से GitHub को बहुत ज़्यादा बार पूछा गया है। एक घंटे बाद फिर कोशिश करें।';

  @override
  String get updatesUnexpected => 'यह नहीं हो पाया। बाद में फिर कोशिश करें।';

  @override
  String get updatesWrongFile =>
      'फ़ाइल खराब थी या Spendlight की नहीं थी, इसलिए उसे हटा दिया गया। कुछ इंस्टॉल नहीं हुआ। फिर से कोशिश करें।';

  @override
  String get updatesNoRoom =>
      'इस फ़ोन पर जगह कम है। थोड़ी जगह बनाएँ और फिर से कोशिश करें।';

  @override
  String get updatesBlocked =>
      'आपके फ़ोन ने इसे इंस्टॉल नहीं किया। फिर से कोशिश करें। अगर इस फ़ोन को कोई और संभालता है, तो उनसे पूछें।';

  @override
  String get updatesConflict =>
      'आपके फ़ोन के हिसाब से यह वर्शन आपके मौजूदा वर्शन के साथ नहीं चलता। आपका डेटा सुरक्षित है। ऐप को न हटाएँ, क्योंकि उससे आपका डेटा मिट जाएगा। कृपया \'Spendlight के बारे में\' पेज से हमें यह बताएँ।';

  @override
  String get updatesIncompatible =>
      'यह वर्शन इस फ़ोन पर नहीं चलता, इसलिए इसकी फ़ाइल हटा दी गई। जो वर्शन आपके पास है, उसे इस्तेमाल करते रह सकते हैं।';

  @override
  String get updatesBusy =>
      'आपका फ़ोन अभी पिछली कोशिश में लगा है। एक मिनट रुकें, फिर कोशिश करें।';
}
