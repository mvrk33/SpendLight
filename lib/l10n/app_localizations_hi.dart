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
  String get tabInsights => 'खर्च';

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
  String get fixedNone => 'किराया, EMI, फ़ीस और बार-बार आने वाले दूसरे बिल।';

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
  String get billRepeat => 'कब-कब चुकाना है';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count हफ़्ते में',
      one: 'हर हफ़्ते',
      zero: 'हर $count हफ़्ते में',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हर $count महीने में',
      one: 'हर महीने',
      zero: 'हर $count महीने में',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'हर साल';

  @override
  String get nextPayment => 'अगला भुगतान';

  @override
  String get amountEach => 'हर बार की रकम';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month में $count भुगतान, कुल $amount';
  }

  @override
  String billThen(String date) {
    return 'उसके बाद $date को';
  }

  @override
  String billNotIn(String month) {
    return '$month में नहीं चुकाना है। जिस महीने चुकाना होगा, उसी में दिखेगा।';
  }

  @override
  String get billOver =>
      'आखिरी भुगतान इस दिन से पहले है, इसलिए अब कुछ और नहीं चुकाना है।';

  @override
  String paymentOf(String date) {
    return '$date का भुगतान';
  }

  @override
  String get deletePayment => 'यह भुगतान हटाएँ';

  @override
  String deletedPayment(String name, String date) {
    return '$name: $date का भुगतान हटा दिया';
  }

  @override
  String get endBill => 'यह बिल खत्म करें';

  @override
  String billEnded(String name) {
    return '$name: खत्म किया';
  }

  @override
  String billsLater(String month) {
    return '$month में नहीं';
  }

  @override
  String billEach(String amount) {
    return 'हर बार $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$count में से $paid चुकाए';
  }

  @override
  String billNext(String date) {
    return 'अगला $date को';
  }

  @override
  String billMore(String date, int count) {
    return '$date, $count और';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count भुगतान, कुल $amount';
  }

  @override
  String endedOthers(String names) {
    return '$names अब खत्म।';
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
    return 'टैप करके सेव करें, जैसा तय था: $cost';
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
    return 'बैलेंस मिलाने के हिसाब में $amount का यह भुगतान शामिल है, इसलिए इसे खर्च में नहीं रखा जा सकता। भुगतान भी हटा दें?';
  }

  @override
  String get deletePaidLoan =>
      'दोनों ही हाल में यह अब आपके लोन में नहीं गिना जाएगा, इसलिए लोन की बाकी रकम फिर बढ़ जाएगी।';

  @override
  String get keepAsSpending => 'खर्च में रखें';

  @override
  String get removePayment => 'भुगतान भी हटाएँ';

  @override
  String get breakdownTitle => 'हिसाब कैसे बना';

  @override
  String get lineLent => 'उधार दिया और लिया';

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
  String get salaryIsComing => 'अभी नहीं';

  @override
  String get salaryIsLate => 'देर है';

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
  String get loansTitle => 'लोन';

  @override
  String get loanAdd => 'लोन जोड़ें';

  @override
  String get loanEdit => 'लोन बदलें';

  @override
  String get loansHint =>
      'देखें कि कितना लोन बाकी है, कब खत्म होगा और ज़्यादा चुकाने से कितनी बचत होगी।';

  @override
  String get loanGone => 'यह लोन अब यहाँ नहीं है।';

  @override
  String get loanBankCounts =>
      'Spendlight सिर्फ़ अंदाज़ा लगाता है। बैंक दिनों के हिसाब से ब्याज गिन सकते हैं या शुल्क ले सकते हैं, इसलिए आपके बैंक का स्टेटमेंट ही सही माना जाएगा।';

  @override
  String loanEndsAbout(String month) {
    return 'करीब $month में खत्म';
  }

  @override
  String get loanNeverEnds => 'इस EMI से लोन कभी खत्म नहीं होगा';

  @override
  String loanNeverEndsBody(String amount) {
    return 'हर महीने का ब्याज करीब $amount है। EMI इससे ज़्यादा होनी चाहिए, नहीं तो लोन कभी खत्म नहीं होगा।';
  }

  @override
  String get loanTooFar => '100 साल से ज़्यादा लगेंगे';

  @override
  String get loanTooFarBody =>
      'इस EMI से लोन लगभग नहीं घटता। EMI और ब्याज दर जाँचें।';

  @override
  String get loanNothingLeft => 'चुकाने को कुछ नहीं बचा';

  @override
  String loanPaidOffOn(String month) {
    return '$month में पूरा चुकाया';
  }

  @override
  String get loanOwed => 'अभी बाकी, करीब';

  @override
  String loanOwedUnpaid(String amount) {
    return 'इस हिसाब से तब $amount चुकाने बाकी थे।';
  }

  @override
  String loanOfBorrowed(String amount) {
    return '$amount के लोन में से';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count EMI बाकी',
      one: '1 EMI बाकी',
      zero: '$count EMI बाकी',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'बाकी ब्याज, करीब';

  @override
  String loanRateShown(String rate) {
    return 'सालाना $rate%';
  }

  @override
  String get loanNoInterest => 'बिना ब्याज';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'अगली $date को';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'अगली $date को। बिल में $amount लिखा है।';
  }

  @override
  String get loanChart => 'कितना चुकाना बाकी है';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'अभी $amount बाकी, और $month के बाद कुछ नहीं';
  }

  @override
  String get loanChartNow => 'अभी की तरह';

  @override
  String get loanChartExtra => 'ज़्यादा चुकाने पर';

  @override
  String get loanFinish => 'पूरा चुका दिया';

  @override
  String loanFinishTitle(String name) {
    return '$name: क्या पूरा चुका दिया?';
  }

  @override
  String get loanFinishBody =>
      'फिर यह आपके लोन की सूची में सबसे नीचे चला जाएगा। ऐसा तभी करें, जब आपका बैंक बता दे कि कुछ बाकी नहीं है।';

  @override
  String loanFinishBill(String name) {
    return '“$name” बिल अब नए महीनों में कॉपी नहीं होगा।';
  }

  @override
  String get loanFinishGo => 'हाँ, पूरा चुका दिया';

  @override
  String loanFinished(String name) {
    return '$name: पूरा चुका दिया';
  }

  @override
  String get loanReopen => 'अभी पूरा नहीं चुकाया';

  @override
  String get loanNothingLeftBody =>
      'अगर आपका बैंक भी यही बताता है, तो इस लोन को पूरा चुकाया हुआ मार्क करें।';

  @override
  String get loanRemove => 'लोन हटाएँ';

  @override
  String loanRemoved(String name) {
    return '$name: हटा दिया। इसका बिल और खर्च बने रहेंगे।';
  }

  @override
  String get loanBillEndTitle => 'लोन के साथ बिल भी खत्म करें?';

  @override
  String loanBillEndNone(String name, String month) {
    return '“$name” बिल का आखिरी भुगतान अभी तय नहीं है। इस हिसाब से वह $month में होगा।';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” बिल का आखिरी भुगतान अभी $now पर सेट है। इस हिसाब से वह $month में होगा।';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month पर सेट करें';
  }

  @override
  String loanBillEndSet(String month) {
    return 'आखिरी भुगतान $month पर सेट हो गया';
  }

  @override
  String get loanNoBillTitle => 'इस लोन के लिए कोई बिल नहीं है';

  @override
  String get loanNoBillBody =>
      'इसलिए आपकी EMI से यहाँ लोन नहीं घटता। यह सिर्फ़ अतिरिक्त भुगतान और सुधार से बदलता है।';

  @override
  String get loanChooseBill => 'बिल चुनें';

  @override
  String get loanWhatIf => 'ज़्यादा चुकाऊँ, तो क्या होगा?';

  @override
  String get loanOnce => 'अभी, एक बार';

  @override
  String get loanMonthly => 'हर महीने';

  @override
  String get loanExtraAmount => 'अतिरिक्त रकम';

  @override
  String get loanSooner => 'EMI वही रहे';

  @override
  String get loanSmaller => 'अवधि वही रहे';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने पहले खत्म',
      one: '1 महीना पहले खत्म',
      zero: '$count महीने पहले खत्म',
    );
    return '$_temp0, करीब $month में';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'फिर भी करीब $month में खत्म';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'करीब $amount कम ब्याज';
  }

  @override
  String get loanSavedNoInterest => 'ब्याज में कोई कमी नहीं';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI घटकर करीब $amount हो जाएगी';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI हर महीने थोड़ी घटेगी, पहली बार घटकर करीब $amount होगी';
  }

  @override
  String get loanAllPaid => 'इससे पूरा लोन चुक जाएगा';

  @override
  String get loanWhatIfHint =>
      'सिर्फ़ आज़माकर देखने के लिए। कुछ सेव नहीं होता।';

  @override
  String get loanWhatIfBank =>
      'पहले अपने बैंक से पूछें: कुछ बैंक शुल्क लेते हैं, और कुछ खुद तय करते हैं कि EMI वही रहेगी या अवधि।';

  @override
  String get loanExtra => 'अतिरिक्त भुगतान';

  @override
  String get loanExtraBody =>
      'यह “लोन” कैटेगरी में एक बार के खर्च के रूप में सेव होता है और आपका बाकी लोन घटाता है।';

  @override
  String get loanExtraSaved => 'अतिरिक्त भुगतान सेव हो गया';

  @override
  String loanOwedAfter(String amount) {
    return 'इसके बाद बाकी: करीब $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'इस हिसाब से $amount ही बाकी हैं। यह रकम उससे ज़्यादा है।';
  }

  @override
  String get loanCorrect => 'बाकी रकम सुधारें';

  @override
  String get loanCorrectBody =>
      'इसे अपने बैंक के स्टेटमेंट या ऐप में देखकर लिखें।';

  @override
  String get loanCorrected => 'बाकी रकम सुधार दी';

  @override
  String get loanBalance => 'बाकी रकम';

  @override
  String get loanAsOf => 'किस तारीख को बाकी';

  @override
  String get loanAsOfHint => 'इस दिन तक की हर EMI चुकाई हुई मानकर।';

  @override
  String get loanAsOfOld =>
      'इस दिन तक की हर EMI चुकाई हुई मानकर। बाद की EMI तब गिनी जाएँगी, जब Spendlight में उनके बिल चुकाए हुए मार्क होंगे।';

  @override
  String get loanRate => 'सालाना ब्याज दर';

  @override
  String get loanRateHint => 'नो-कॉस्ट EMI के लिए 0';

  @override
  String loanRateInvalid(String example) {
    return 'दर लिखें, जैसे $example';
  }

  @override
  String get loanRateChanged =>
      'क्या आपके बैंक ने दर बदली है? तो अभी की बाकी रकम भी लिखें, ताकि पिछले महीनों में पुरानी दर ही रहे।';

  @override
  String get loanOriginal => 'शुरू में लिया लोन';

  @override
  String get notNeeded => 'ज़रूरी नहीं';

  @override
  String get loanBill => 'EMI का बिल';

  @override
  String get loanBillNew => 'नया बिल बनाएँ';

  @override
  String get loanBillNone => 'कोई बिल नहीं';

  @override
  String get loanBillHint =>
      'इसे हर महीने चुकाया हुआ मार्क करें, लोन अपने-आप घटता जाएगा।';

  @override
  String loanBillLater(String month) {
    return 'इसके लिए नया बिल बनाना हो, तो पहले $month तैयार करें।';
  }

  @override
  String get loanBillMissing => 'चुनें कि यह किस बिल से चुकाया जाता है।';

  @override
  String loanBillTwin(String name) {
    return 'आपके पास “$name” बिल पहले से है। अगर यह लोन उसी से चुकाते हैं, तो ऊपर उसे चुनें, नहीं तो EMI दो बार गिनी जाएगी।';
  }

  @override
  String get loanBillTaken =>
      'यह बिल पहले से किसी और लोन का है। दूसरा बिल चुनें।';

  @override
  String get loanDueDay => 'महीने में EMI की तारीख';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, करीब $month तक। ब्याज करीब $amount।';
  }

  @override
  String loanPaidSince(String date) {
    return '$date से अब तक चुकाया';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: लोन से $amount घटे, ब्याज $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: $interest के ब्याज से भी कम';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: पूरी रकम लोन से घटी';
  }

  @override
  String loanOfBill(String name) {
    return 'इस लोन की EMI: $name';
  }

  @override
  String get loanForBill => 'देखें कि यह लोन कब खत्म होगा';

  @override
  String get billPaysLoan =>
      'इस बिल से लोन चुकाया जाता है, इसलिए यह हर महीने आता है।';

  @override
  String get noLastPayment => 'आखिरी भुगतान तय नहीं';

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
  String get extraPayments => 'ये भी लंबे महीने में आते हैं और जोड़े जाएँगे:';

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
  String choosePin(int digits) {
    return '$digits अंकों का PIN चुनें';
  }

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
  String get welcomeTitle => 'जानें, कितना बचा है';

  @override
  String get welcomeBody => 'आपकी सैलरी, बिल और लक्ष्य एक ही जगह';

  @override
  String get welcomeNote => 'न विज्ञापन, न ट्रैकिंग';

  @override
  String get setupSalaryTitle => 'हर महीने हाथ में कितने पैसे आते हैं?';

  @override
  String get setupSalaryBody => 'अंदाज़े से लिखना भी ठीक है।';

  @override
  String get setupBillsTitle => 'हर महीने क्या-क्या चुकाते हैं?';

  @override
  String get setupBillsBody => 'जो आप पर लागू हो, उस पर टैप करें और रकम लिखें।';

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
      other: '$count लोन',
      one: '1 लोन',
      zero: '$count लोन',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“उधार दिया और लिया” में $count लोग',
      one: '“उधार दिया और लिया” में 1 व्यक्ति',
      zero: '“उधार दिया और लिया” में $count लोग',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count इवेंट',
      one: '1 इवेंट',
      zero: '$count इवेंट',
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
  String get csv => 'स्प्रेडशीट फ़ाइल (CSV)';

  @override
  String get csvBody =>
      'दूसरे प्रोग्राम में इस्तेमाल के लिए। इसमें आपके महीने, बिल, खर्च, लक्ष्य, लोन, इवेंट और उधार दिए या लिए पैसे होते हैं, पर लिमिट, थीम और इस्तेमाल न की गई कैटेगरी नहीं।';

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
  String importNoAmount(int line) {
    return 'लाइन $line: इस कॉलम में रकम नहीं है';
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
  String get gaveWhenTitle => 'क्या आपने ये पैसे बैलेंस मिलाने से पहले दिए थे?';

  @override
  String get movedWhenTitle =>
      'क्या आपने ये पैसे बैलेंस मिलाने से पहले ट्रांसफ़र किए थे?';

  @override
  String get cameWhenTitle => 'क्या ये पैसे बैलेंस मिलाने से पहले आए थे?';

  @override
  String get cameWhenBody =>
      'मिलान के समय पैसे उम्मीद से ज़्यादा थे। अगर ये पैसे उन्हीं में थे, तो ये पहले ही गिने जा चुके हैं।';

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
  String get occasionsTitle => 'त्योहार और इवेंट';

  @override
  String get occasionAdd => 'इवेंट जोड़ें';

  @override
  String get occasionEdit => 'इवेंट बदलें';

  @override
  String get occasionsEmpty => 'त्योहार या शादी की योजना बनाएँ';

  @override
  String get occasionsEmptyBody => 'एक बजट, खर्चों की अपनी सूची के साथ।';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पूरे हुए इवेंट',
      one: '1 पूरा हुआ इवेंट',
      zero: '$count पूरे हुए इवेंट',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'यह इवेंट अब यहाँ नहीं है।';

  @override
  String get occasionDiwali => 'दिवाली';

  @override
  String get occasionEid => 'ईद';

  @override
  String get occasionChristmas => 'क्रिसमस';

  @override
  String get occasionDurgaPuja => 'दुर्गा पूजा';

  @override
  String get occasionOnam => 'ओणम';

  @override
  String get occasionPongal => 'पोंगल';

  @override
  String get occasionWedding => 'शादी';

  @override
  String get occasionHousewarming => 'गृह प्रवेश';

  @override
  String get occasionBirthday => 'जन्मदिन';

  @override
  String get occasionTrip => 'यात्रा';

  @override
  String get occasionOther => 'कुछ और';

  @override
  String get occasionWhat => 'कौन-सा इवेंट है?';

  @override
  String get occasionBudget => 'बजट';

  @override
  String get occasionBudgetHidden =>
      'जब तक रकम छिपी है, पिछली बार का बजट साथ नहीं आता।';

  @override
  String get occasionStart => 'पहला दिन';

  @override
  String get occasionStartMissing => 'शुरू होने का दिन चुनें।';

  @override
  String get occasionEnd => 'आखिरी दिन';

  @override
  String get occasionCostsPick => 'शुरुआत के आइटम';

  @override
  String get occasionCostsPickHint =>
      'जो नहीं चाहिए, उस पर टैप करके उसे छोड़ दें। अपने आइटम और रकम बाद में भी जोड़ सकते हैं।';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम साथ आएँगे, जैसे आपने पिछली बार योजना बनाई थी।',
      one: '1 आइटम साथ आएगा, जैसे आपने पिछली बार योजना बनाई थी।',
      zero: '$count आइटम साथ आएँगे, जैसे आपने पिछली बार योजना बनाई थी।',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'इवेंट का नाम वही रखें, तो इनके साथ यह भी दिखेगा कि आपने असल में कितना चुकाया था।';

  @override
  String get occasionDateMoves =>
      'कई त्योहार हर साल अलग तारीख पर आते हैं, इसलिए तारीख जाँच लें।';

  @override
  String get occasionOnlyGroups =>
      'यह सिर्फ़ आपके खर्चों को एक जगह दिखाता है। इससे इस महीने के बचे पैसे कभी नहीं बदलते।';

  @override
  String get costClothes => 'कपड़े';

  @override
  String get costSweets => 'मिठाई और नमकीन';

  @override
  String get costGifts => 'उपहार';

  @override
  String get costLights => 'लाइट और सजावट';

  @override
  String get costDecorations => 'सजावट';

  @override
  String get costFlowers => 'फूल';

  @override
  String get costPujaItems => 'पूजा का सामान';

  @override
  String get costCrackers => 'पटाखे';

  @override
  String get costCleaning => 'सफ़ाई और पेंट';

  @override
  String get costHelpers => 'घरेलू मदद के लिए उपहार';

  @override
  String get costTravel => 'यात्रा';

  @override
  String get costFeast => 'त्योहार का खाना';

  @override
  String get costEidi => 'ईदी';

  @override
  String get costCharity => 'दान';

  @override
  String get costTree => 'क्रिसमस ट्री और सजावट';

  @override
  String get costCake => 'केक';

  @override
  String get costPandal => 'पूजा का चंदा';

  @override
  String get costEatingOut => 'बाहर खाना';

  @override
  String get costPotAndRice => 'बर्तन, चावल और गन्ना';

  @override
  String get costHall => 'हॉल';

  @override
  String get costCatering => 'खाना और केटरिंग';

  @override
  String get costJewellery => 'गहने';

  @override
  String get costPhotos => 'फ़ोटो और वीडियो';

  @override
  String get costInvitations => 'निमंत्रण कार्ड';

  @override
  String get costPriest => 'पंडित और रस्में';

  @override
  String get costMusic => 'म्यूज़िक';

  @override
  String get costMakeUp => 'मेकअप और मेहंदी';

  @override
  String get costGuestStay => 'मेहमानों का ठहरना और आना-जाना';

  @override
  String get costReturnGifts => 'रिटर्न गिफ़्ट';

  @override
  String get costFurniture => 'नए घर का सामान';

  @override
  String get costTickets => 'टिकट';

  @override
  String get costStay => 'होटल या ठहरना';

  @override
  String get costLocalTravel => 'वहाँ आना-जाना';

  @override
  String get costSights => 'घूमना-फिरना';

  @override
  String get costSouvenirs => 'शॉपिंग और यादगार चीज़ें';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन बाकी',
      one: '1 दिन बाकी',
      zero: '$count दिन बाकी',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return '$count में से दिन $day';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले खत्म हुआ',
      one: 'कल खत्म हुआ',
      zero: '$count दिन पहले खत्म हुआ',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'अब तक खर्च';

  @override
  String get occasionSpentAll => 'कुल खर्च';

  @override
  String occasionOfBudget(String amount) {
    return '$amount के बजट में से';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'तय $amount में से';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$total में से $amount खर्च';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount खर्च';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'बाकी खर्च तय रकम जितना ही रहा, तो बजट में $amount बचेंगे।';
  }

  @override
  String get occasionWillFit =>
      'बाकी खर्च तय रकम जितना ही रहा, तो कुल खर्च ठीक बजट जितना होगा।';

  @override
  String occasionWillOver(String amount) {
    return 'बाकी खर्च तय रकम जितना ही रहा, तो बजट से $amount ज़्यादा लगेंगे।';
  }

  @override
  String occasionSpare(String amount) {
    return 'बजट में अभी $amount बचे हैं';
  }

  @override
  String occasionIsOver(String amount) {
    return 'बजट से $amount ज़्यादा';
  }

  @override
  String occasionUnder(String amount) {
    return 'बजट से $amount कम';
  }

  @override
  String get occasionExact => 'ठीक बजट जितना';

  @override
  String get occasionPlanned => 'कुल तय रकम';

  @override
  String get occasionStillOpen => 'अभी बाकी';

  @override
  String get occasionElsewhere => 'अन्य खर्च';

  @override
  String get occasionElsewhereHint => 'ऊपर के किसी आइटम के लिए नहीं';

  @override
  String get occasionCosts => 'खर्च के आइटम';

  @override
  String get occasionCostAdd => 'आइटम जोड़ें';

  @override
  String get occasionCostNew => 'नया आइटम';

  @override
  String get occasionCostEdit => 'आइटम बदलें';

  @override
  String get occasionCostsNone =>
      'जो-जो चाहिए, उसकी सूची बनाएँ, जैसे कपड़े या खाना। रकम बाद में भी लिख सकते हैं।';

  @override
  String occasionCostSettle(String name) {
    return '$name: अब कुछ नहीं चुकाना';
  }

  @override
  String occasionCostSpend(String name) {
    return 'खर्च जोड़ें: $name';
  }

  @override
  String get occasionCostPlan => 'तय रकम';

  @override
  String get occasionCostNoAmount => 'अभी रकम नहीं लिखी';

  @override
  String occasionCostOpen(String amount) {
    return '$amount अभी बाकी';
  }

  @override
  String occasionCostOver(String amount) {
    return 'तय रकम से $amount ज़्यादा';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'तय रकम से $amount कम';
  }

  @override
  String get occasionCostExact => 'तय रकम जितना';

  @override
  String get occasionCostPaid => 'चुकाया';

  @override
  String get occasionCostNothing => 'कुछ नहीं चुकाया';

  @override
  String occasionCostLast(String amount) {
    return 'पिछली बार $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'पिछली बार आपने इसके लिए $amount चुकाए थे।';
  }

  @override
  String get occasionCostUseLast => 'वही रकम रखें';

  @override
  String occasionCostSoFar(String amount) {
    return 'अब तक चुकाया: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: हिसाब पूरा';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: फिर से बाकी';
  }

  @override
  String occasionCostDeleted(String name) {
    return '$name: हटा दिया। इसके लिए जो चुकाया था, वह यहाँ अब भी गिना जाएगा।';
  }

  @override
  String occasionCostRemoved(String name) {
    return '$name: हटा दिया';
  }

  @override
  String get occasionExpenses => 'खर्च';

  @override
  String get occasionExpensesNone => 'अभी कोई खर्च नहीं';

  @override
  String get occasionExpensesNoneBody =>
      'यहाँ से जो खर्च जोड़ेंगे, वह यहीं दिखेगा और अपने आइटम में गिना जाएगा।';

  @override
  String get occasionPick => 'पहले के खर्च चुनें';

  @override
  String get occasionPickTitle => 'खर्च चुनें';

  @override
  String get occasionPickFor => 'ये किसके लिए थे?';

  @override
  String get occasionPickHint => 'नोट, कैटेगरी और रकम से खोज सकते हैं।';

  @override
  String get occasionPickNone =>
      'हर खर्च पहले से किसी इवेंट में है, या अभी कोई खर्च ही नहीं है।';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोड़ें',
      one: '1 खर्च जोड़ें',
      zero: 'खर्च चुनें',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोड़े',
      one: '1 खर्च जोड़ा',
      zero: '$count खर्च जोड़े',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'पूरा इवेंट';

  @override
  String get occasionSaving => 'बचत';

  @override
  String get occasionSave => 'इसके लिए बचत करें';

  @override
  String get occasionSaveBody =>
      'लक्ष्य में हर महीने थोड़े पैसे जुड़ते हैं, और ये खर्च उन्हीं पैसों से चुका सकते हैं।';

  @override
  String get occasionGoalNew => 'नया लक्ष्य बनाएँ';

  @override
  String get occasionGoalNone => 'कोई लक्ष्य नहीं';

  @override
  String get occasionGoalChange => 'दूसरा लक्ष्य चुनें';

  @override
  String occasionGoalSet(String goal, String name) {
    return '$name: अब “$goal” लक्ष्य में बचत होगी';
  }

  @override
  String occasionGoalUnset(String name) {
    return '$name: अब किसी लक्ष्य में बचत नहीं होगी';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” लक्ष्य में अब भी $amount हैं। इनका क्या करना है, यह आप उसके पेज पर तय कर सकते हैं।';
  }

  @override
  String occasionOver(String name) {
    return '$name: क्या यह खत्म हो गया?';
  }

  @override
  String get occasionOverBody =>
      'इसे पूरा करें और देखें कि आखिर में कुल कितना खर्च हुआ।';

  @override
  String get occasionFinish => 'यह इवेंट पूरा करें';

  @override
  String get occasionFinishShort => 'पूरा करें';

  @override
  String occasionFinishTitle(String name) {
    return 'पूरा करें: $name';
  }

  @override
  String get occasionFinishBody =>
      'यह देखने के लिए यहीं रहेगा और अगली बार की योजना बनाने में मदद करेगा।';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम का हिसाब अभी पूरा नहीं हुआ।',
      one: '1 आइटम का हिसाब अभी पूरा नहीं हुआ।',
      zero: '$count आइटम का हिसाब अभी पूरा नहीं हुआ।',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'सबसे ज़्यादा यहाँ खर्च हुआ';

  @override
  String occasionDone(String name) {
    return '$name: पूरा हुआ';
  }

  @override
  String get occasionReopen => 'फिर से खोलें';

  @override
  String occasionReopened(String name) {
    return '$name: फिर से खोला';
  }

  @override
  String get occasionNext => 'अगली बार की योजना बनाएँ';

  @override
  String get occasionDelete => 'यह इवेंट हटाएँ';

  @override
  String occasionDeleted(String name) {
    return '$name: हटा दिया। इसके खर्च अब भी मौजूद हैं।';
  }

  @override
  String occasionForOne(String name) {
    return 'इवेंट: $name?';
  }

  @override
  String get occasionForAny => 'किसी इवेंट के लिए?';

  @override
  String occasionFor(String name) {
    return 'इवेंट: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'इवेंट: $name, $cost';
  }

  @override
  String get occasionAsk => 'यह किसके लिए है?';

  @override
  String get occasionNotFor => 'किसी इवेंट के लिए नहीं';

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
  String get debtLent => 'उधार दिया';

  @override
  String get debtGotBack => 'वापस मिला';

  @override
  String get debtBorrowed => 'उधार लिया';

  @override
  String get debtPaidBack => 'लौटाया';

  @override
  String get debtFromBefore => 'पहले का';

  @override
  String get debtToGetBack => 'आपको वापस मिलने हैं';

  @override
  String get debtToPayBack => 'आपको लौटाने हैं';

  @override
  String debtGetBackAmount(String amount) {
    return 'आपको $amount वापस मिलने हैं';
  }

  @override
  String debtOweAmount(String amount) {
    return 'आपको $amount लौटाने हैं';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
      zero: '$count लोग',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name: आपको वापस मिलने हैं';
  }

  @override
  String debtYouOwe(String name) {
    return '$name: आपको लौटाने हैं';
  }

  @override
  String get debtAllSettled => 'कोई उधार बाकी नहीं';

  @override
  String get debtSettled => 'हिसाब बराबर';

  @override
  String get debtEmptyTitle => 'न उधार दिया, न लिया';

  @override
  String get debtEmptyBody =>
      'दोस्त को उधार दें या उससे लें, तो यहाँ लिख लें। सिर्फ़ नाम लिखना होता है। Spendlight आपके कॉन्टैक्ट कभी नहीं देखता।';

  @override
  String get debtRule =>
      'जो पैसे आप उधार देते हैं, वे खर्च के लिए बचे पैसों से घटते हैं, पर उन्हें खर्च नहीं गिना जाता। वापस मिलने पर वे फिर जुड़ जाते हैं।';

  @override
  String get debtRuleBorrowed =>
      'जो पैसे आप उधार लेते हैं, वे खर्च के लिए बचे पैसों में जुड़ते हैं, पर उन्हें आय नहीं गिना जाता। लौटाने पर वे फिर घट जाते हैं।';

  @override
  String get debtPersonGone => 'यह व्यक्ति अब आपकी सूची में नहीं है।';

  @override
  String debtAllBack(String amount) {
    return 'पूरे $amount वापस मिल गए';
  }

  @override
  String debtAllPaid(String amount) {
    return 'पूरे $amount लौटा दिए';
  }

  @override
  String debtSettledWith(String name) {
    return '$name: हिसाब बराबर';
  }

  @override
  String get debtCopy => 'मैसेज कॉपी करें';

  @override
  String get debtCopied => 'कॉपी हो गया। किसी भी चैट में पेस्ट करें।';

  @override
  String debtMessage(String amount) {
    return 'आपकी तरफ़ मेरे $amount बाकी हैं';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'आपकी तरफ़ मेरे $amount बाकी हैं: $reason';
  }

  @override
  String get debtRename => 'नाम बदलें';

  @override
  String get debtRemovePerson => 'सूची से हटाएँ';

  @override
  String debtPersonRemoved(String name) {
    return '$name: सूची से हटा दिया';
  }

  @override
  String debtNotSettled(String name) {
    return '$name: फिर से कुछ उधार बाकी है, इसलिए यह नाम सूची में रहेगा।';
  }

  @override
  String get debtNameTaken => 'यह नाम पहले से किसी और का है';

  @override
  String get debtNameHelper =>
      'बस नाम लिखें। आपके कॉन्टैक्ट कभी नहीं पढ़े जाते।';

  @override
  String get debtNote => 'किसलिए?';

  @override
  String get debtWhat => 'क्या हुआ';

  @override
  String get debtBefore => 'पहले का उधार';

  @override
  String get debtBeforeHint =>
      'यह उधार पहले से बाकी था, इसलिए इस महीने के बचे पैसे उतने ही रहेंगे।';

  @override
  String debtLentHint(String amount) {
    return 'वापस मिलने तक खर्च के लिए $amount कम रहेंगे। इसे खर्च नहीं गिना जाता।';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'खर्च के लिए $amount और मिलेंगे। ये पहले से आपके थे, इसलिए इन्हें आय नहीं गिना जाता।';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'लौटाने तक खर्च के लिए $amount ज़्यादा रहेंगे। इसे आय नहीं गिना जाता।';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'खर्च के लिए $amount कम हो जाएँगे। ये कुछ समय के लिए ही आपके पास थे, इसलिए इन्हें खर्च नहीं गिना जाता।';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return '$name: इसके बाद आपको $amount वापस मिलने बाकी रहेंगे।';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return '$name: इसके बाद आपको $amount लौटाने बाकी रहेंगे।';
  }

  @override
  String debtThenSettled(String name) {
    return '$name: इसके बाद कोई उधार बाकी नहीं रहेगा।';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': '$name: $amount उधार दिए',
      'gotBack': '$name: $amount वापस मिले',
      'borrowed': '$name: $amount उधार लिए',
      'other': '$name: $amount लौटाए',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'बिल बाँटें';

  @override
  String get splitYourShare => 'आपका हिस्सा';

  @override
  String get splitWhole => 'पूरा बिल';

  @override
  String get splitIPaid => 'मैंने चुकाया';

  @override
  String get splitSomeonePaid => 'दोस्त ने चुकाया';

  @override
  String get splitWhoPaid => 'किसने चुकाया?';

  @override
  String get splitName => 'दोस्त का नाम';

  @override
  String get splitAdd => 'यह नाम जोड़ें';

  @override
  String splitTakeOut(String name) {
    return 'हटाएँ: $name';
  }

  @override
  String get splitEqual => 'बराबर हिस्से';

  @override
  String get splitOwn => 'अलग-अलग रकम';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग',
      one: '1 व्यक्ति',
      zero: '$count लोग',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'आप भी इनमें शामिल हैं';

  @override
  String get splitFewer => 'एक व्यक्ति कम करें';

  @override
  String get splitMore => 'एक व्यक्ति बढ़ाएँ';

  @override
  String get splitYourPart => 'आपका हिस्सा';

  @override
  String splitLentHint(String own, String lent) {
    return 'सिर्फ़ आपका $own का हिस्सा खर्च गिना जाएगा। बाकी $lent उधार गिने जाएँगे और वापस मिलने पर फिर जुड़ जाएँगे।';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'आपका $own का हिस्सा खर्च गिना जाएगा, और यह रकम आपको इन्हें लौटानी है: $name। खर्च के लिए बचे पैसे लौटाने पर ही घटेंगे।';
  }

  @override
  String get splitNeedsName => 'जिनके साथ बिल बाँटना है, उनके नाम जोड़ें।';

  @override
  String get splitNeedsPayer => 'लिखें कि किसने चुकाया।';

  @override
  String get splitTooMuch =>
      'दूसरों के हिस्से बहुत ज़्यादा हैं। बिल में आपके लिए कुछ नहीं बचता।';

  @override
  String get splitTooSmall => 'यह बिल इतना छोटा है कि बाँटा नहीं जा सकता।';

  @override
  String get splitStop => 'न बाँटें';

  @override
  String get splitOnlyLend => 'सिर्फ़ उधार दें या लें';

  @override
  String splitPaidFor(String names) {
    return 'आपने इनके लिए चुकाया: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'इन्होंने चुकाया: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'आपका हिस्सा $own, उधार दिए $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved। $amount उधार दिए।';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved। आपको $amount लौटाने हैं: $name।';
  }

  @override
  String get splitDeleted => 'खर्च और उससे जुड़ा उधार हटा दिया';

  @override
  String get splitDeletedPaid =>
      'खर्च हटा दिया। उसके लिए जो पैसे लौटाए गए थे, वे अब भी “उधार दिया और लिया” में हैं।';

  @override
  String get splitMoneyBack =>
      'यह आपके अपने हिस्से के रिफ़ंड के लिए है। इससे आपका खर्च घटता है। जब कोई दोस्त पैसे लौटाए, तो इसकी जगह “उधार दिया और लिया” में उसके नाम पर टैप करें।';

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
  String get remindersAppHides =>
      '“सेटिंग” में “रकम छिपाएँ” चालू है, इसलिए रिमाइंडर में सिर्फ़ नाम दिखते हैं।';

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
  String get yearReview => 'पूरे साल का हिसाब';

  @override
  String get yearReviewHint =>
      'पूरा साल एक पेज पर, जिसे PDF में सेव कर सकते हैं';

  @override
  String get yearPrevious => 'पिछला साल';

  @override
  String get yearNext => 'अगला साल';

  @override
  String get yearCost => 'बिल और खर्च';

  @override
  String get yearCostSoFar => 'अब तक के बिल और खर्च';

  @override
  String yearEmptyTitle(String year) {
    return '$year में दिखाने के लिए अभी कुछ नहीं है';
  }

  @override
  String get yearEmptyBody =>
      'इस साल के किसी महीने में बिल या खर्च जुड़ते ही उनका जोड़ यहाँ दिखेगा।';

  @override
  String get yearMoneyIn => 'आए पैसे';

  @override
  String get yearSetAside => 'अलग रखे';

  @override
  String get yearTakenOut => 'लक्ष्यों से वापस निकाले';

  @override
  String get yearLeft => 'बचे';

  @override
  String get yearLeftSoFar => 'अब तक बचे';

  @override
  String get yearShort => 'आए पैसों से ज़्यादा';

  @override
  String get yearCarry =>
      'एक महीने से अगले महीने में गए पैसे सिर्फ़ एक बार गिने जाते हैं।';

  @override
  String yearBroughtIn(String amount) {
    return 'आए पैसों में से $amount पहले के बचे हुए थे।';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'आए पैसे $amount कम हैं, क्योंकि इतने पैसे पहले ज़्यादा खर्च हो गए थे।';
  }

  @override
  String yearUntracked(String amount) {
    return 'खर्च में से $amount आपने नहीं जोड़े थे। ये बैलेंस मिलान से पता चले।';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months नहीं गिने गए, क्योंकि उनके बिल नहीं जोड़े गए थे।',
      one: '$months नहीं गिना गया, क्योंकि उसके बिल नहीं जोड़े गए थे।',
      zero: '$months नहीं गिने गए, क्योंकि उनके बिल नहीं जोड़े गए थे।',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months अधूरे हैं, क्योंकि उनका सारा खर्च नहीं जोड़ा गया था।',
      one: '$months अधूरा है, क्योंकि उसका सारा खर्च नहीं जोड़ा गया था।',
      zero: '$months अधूरे हैं, क्योंकि उनका सारा खर्च नहीं जोड़ा गया था।',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'हर महीने का हिसाब';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'सबसे खर्चीला महीना: $month, $amount।';
  }

  @override
  String get yearCategories => 'पैसे कहाँ गए';

  @override
  String get yearExpenses => 'सबसे बड़े खर्च';

  @override
  String get yearExpensesHint => 'इस सूची में बिल नहीं हैं।';

  @override
  String yearCompared(String year) {
    return '$year से तुलना';
  }

  @override
  String yearComparedMonths(String months) {
    return 'सिर्फ़ वे महीने जो दोनों सालों में पूरे हैं: $months।';
  }

  @override
  String get yearNotCompared =>
      'अभी सही तुलना नहीं हो सकती। इसके लिए ऐसे तीन महीने चाहिए जो दोनों सालों में पूरे हों।';

  @override
  String yearWas(String now, String before) {
    return '$now, पहले $before';
  }

  @override
  String get yearSame => 'कोई बदलाव नहीं';

  @override
  String get yearDearer => 'जो बिल बढ़ गए';

  @override
  String get yearDearerHint =>
      'सिर्फ़ तय रकम वाले बिल। जिनकी रकम हर बार बदलती है, वे शामिल नहीं हैं।';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month से $now, पहले $before';
  }

  @override
  String get yearGoals => 'लक्ष्य, जिनके पूरे पैसे जमा हो गए';

  @override
  String get yearTotal => 'कुल';

  @override
  String get yearPdf => 'PDF में सेव करें';

  @override
  String get yearPdfHint =>
      'प्रिंट करने या संभालकर रखने के लिए, हल्के रंगों में';

  @override
  String yearPdfPage(int page, int count) {
    return '$count में से पेज $page';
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
  String get homeWidget => 'विजेट';

  @override
  String get homeWidgetAmountsOn => 'रकम दिखती है';

  @override
  String get homeWidgetAmountsOff => 'रकम छिपी है';

  @override
  String get homeWidgetLater => 'Spendlight खोलें';

  @override
  String get homeWidgetHidden => 'रकम छिपी है';

  @override
  String get homeWidgetAdd => 'होम स्क्रीन पर जोड़ें';

  @override
  String get homeWidgetIsThere =>
      'यह आपकी होम स्क्रीन पर है। साइज़ बदलने के लिए इसे वहाँ दबाकर रखें।';

  @override
  String get homeWidgetByHand =>
      'इसे जोड़ने के लिए होम स्क्रीन पर खाली जगह को दबाकर रखें, \"विजेट\" चुनें और फिर Spendlight चुनें।';

  @override
  String get homeWidgetShow => 'रकम दिखाएँ';

  @override
  String get homeWidgetShowHint => 'रकम और नाम, Spendlight लॉक होने पर भी';

  @override
  String get homeWidgetHiddenNote =>
      'रकम न दिखाने पर विजेट में सिर्फ़ बिंदु दिखते हैं, कोई नाम नहीं।';

  @override
  String get homeWidgetWarning =>
      'रकम दिखाना चालू हो, तो आपकी होम स्क्रीन देखने वाला कोई भी इसे देख सकता है, Spendlight लॉक हो तब भी। तब यह रकम आपके एन्क्रिप्टेड डेटा के बाहर रखी जाती है।';

  @override
  String get homeWidgetAppHides =>
      '“सेटिंग” में “रकम छिपाएँ” चालू है, इसलिए विजेट भी रकम छिपाता है।';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'तारीखें साझा होती हैं';

  @override
  String get eventCounterOff => 'कुछ साझा नहीं होता';

  @override
  String get eventCounterDates => 'तारीखें साझा करें';

  @override
  String get eventCounterDatesHint =>
      'बिल, लोन और लक्ष्य, और उसके इवेंट के बजट';

  @override
  String get eventCounterAmounts => 'रकम के साथ';

  @override
  String get eventCounterAmountsHint =>
      'कितना देना है, कितना तय किया और कितना खर्च हुआ';

  @override
  String get eventCounterSees =>
      'तब Event Counter को हर बिल, लोन और लक्ष्य का नाम दिखता है, और वह दिन भी जब उसे चुकाना है, वह खत्म होगा या पूरा होना चाहिए। उसके इवेंट के लिए यहाँ बनाए गए बजट के नाम भी दिखते हैं।';

  @override
  String get eventCounterWarning =>
      'वह यह सब Spendlight के PIN के बिना दिखा सकता है। तब यह आपके एन्क्रिप्टेड डेटा के बाहर एक छोटी फ़ाइल में रखा जाता है।';

  @override
  String get eventCounterForms =>
      'साझा करना बंद हो, तब भी Event Counter यहाँ नाम और दिन भरा हुआ फ़ॉर्म खोल सकता है। जब तक आप “सेव करें” न दबाएँ, कुछ सेव नहीं होता, और उसे नहीं बताया जाता कि आपने क्या किया।';

  @override
  String get eventCounterAppHides =>
      '“सेटिंग” में “रकम छिपाएँ” चालू है, इसलिए Event Counter को कोई रकम नहीं दिखती।';

  @override
  String get quickAddMore => 'खर्च जोड़ने के और तरीके';

  @override
  String get quickAddIcon => 'ऐप के आइकन से';

  @override
  String get quickAddIconHint =>
      'Spendlight के आइकन को दबाकर रखें और \"खर्च जोड़ें\" चुनें।';

  @override
  String get quickAddTile => 'क्विक सेटिंग से';

  @override
  String get quickAddTileHint =>
      'फ़ोन की क्विक सेटिंग नीचे खींचकर खोलें, टाइलें बदलने का विकल्प चुनें और \"खर्च जोड़ें\" वाली टाइल जोड़ें।';

  @override
  String get quickAddLock => 'PIN फिर भी पहले डालना होगा';

  @override
  String get quickAddLockHint =>
      'Spendlight लॉक हो, तो उसे अनलॉक करें, फिर खर्च जोड़ने का पेज खुल जाएगा।';

  @override
  String insightsNoSpending(String month) {
    return '$month में कोई बिल या खर्च नहीं।';
  }

  @override
  String backToMonth(String month) {
    return '$month पर वापस जाएँ';
  }

  @override
  String get welcomeGoogle => 'आपके हिसाब का एन्क्रिप्टेड बैकअप रखता है';

  @override
  String get haveBackupFile => 'मेरे पास बैकअप फ़ाइल है';

  @override
  String get safeNone => 'अभी कोई बैकअप नहीं है';

  @override
  String get goalGiveMore => 'ज़्यादा दें';

  @override
  String get safeBody =>
      'फ़ोन खो जाए, तो इसमें रखा सब कुछ चला जाता है। बैकअप से सब वापस आ जाता है।';

  @override
  String get safeGoogle => 'Google से बैकअप लें';

  @override
  String get shortcutSplit => 'बाँटें';

  @override
  String get shortcutEvents => 'इवेंट';

  @override
  String get tabBills => 'बिल';

  @override
  String get tabActivity => 'लेन-देन';

  @override
  String get activityEmptyTitle => 'अभी यहाँ कुछ नहीं है';

  @override
  String get activityEmptyBody =>
      'सभी महीनों के खर्च, चुकाए बिल, लक्ष्यों के पैसे और उधार दिए या लिए पैसे यहाँ दिखते हैं।';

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
  String get tabsRoom => 'होम, और तीन तक और पेज';

  @override
  String get tabsMonthHint => 'हमेशा सबसे पहले';

  @override
  String get tabsBillsHint => 'किराया, EMI और बार-बार आने वाले दूसरे बिल';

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
  String get tabsOthersHint => 'इन्हें आप “सेटिंग” से कभी भी खोल सकते हैं।';

  @override
  String get tabsFull =>
      'होम के साथ तीन आते हैं। दूसरा जोड़ने के लिए एक हटाएँ। इन्हें आप “सेटिंग” से कभी भी खोल सकते हैं।';

  @override
  String get layoutUsual => 'सामान्य लेआउट पर लौटें';

  @override
  String get layoutReset => 'सामान्य लेआउट वापस आ गया';

  @override
  String get layoutIsUsual => 'सामान्य लेआउट';

  @override
  String get layoutIsOwn => 'आपका अपना लेआउट';

  @override
  String get monthLayout => 'होम पेज';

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
      'जो छिपा हो, वह तीन बिंदुओं पर टैप करने से मिलता है, और ज़रूरत होने पर खुद दिखता है।';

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
  String get colourInk => 'नीला';

  @override
  String get colourTeal => 'टील';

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
      'आपके सारे डेटा की एन्क्रिप्टेड कॉपी Google के क्लाउड में रखता है। नए फ़ोन पर यह आपके Google खाते और बैकअप PIN या पासवर्ड से वापस मिलती है।';

  @override
  String get cloudIntroLockTitle => 'इसी फ़ोन पर एन्क्रिप्ट होता है';

  @override
  String get cloudIntroLock =>
      'आपके नाम, रकम और नोट इस फ़ोन से एन्क्रिप्ट होकर ही बाहर जाते हैं। पासवर्ड चुनें, तो यह बैकअप चलाने वाले भी उन्हें नहीं खोल सकते। PIN चुनें, तो वे खोल सकते हैं।';

  @override
  String get cloudIntroSeenTitle => 'क्या दिख सकता है';

  @override
  String get cloudIntroSeen =>
      'वे आपका Google नाम, फ़ोटो और ईमेल पता, आपके साइन इन और बैकअप का समय, और बैकअप का साइज़ देख सकते हैं।';

  @override
  String get cloudIntroLostTitle => 'जो चुनें, उसे याद रखें';

  @override
  String get cloudIntroLost =>
      'नए फ़ोन पर बैकअप खोलने के लिए इसकी ज़रूरत पड़ेगी। भूला हुआ पासवर्ड कोई वापस नहीं ला सकता। भूले हुए PIN की जगह 3 दिन बाद नया चुन सकते हैं।';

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
      'यह फ़ोन अब बैकअप नहीं लेगा। जो क्लाउड में है, वह रहेगा, और बैकअप PIN या पासवर्ड से आप इसे फिर चालू कर सकते हैं।';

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
  String get aboutDeveloper => 'डेवलपर';

  @override
  String get opensBrowser => 'ब्राउज़र खुलेगा';

  @override
  String get language => 'भाषा';

  @override
  String get languageIntro =>
      'ऐप आपकी चुनी भाषा में चलेगा, लॉक स्क्रीन, रिमाइंडर और होम स्क्रीन पर भी। आपने खुद जो लिखा है, वह वैसा ही रहेगा।';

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
  String get suggestMonthly => 'बार-बार होने वाले खर्च';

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
    return '$name, हर $count महीने में करीब $amount। इसे बिल बनाएँ?';
  }

  @override
  String seldomReason(int count) {
    return 'क्योंकि आपने इसे लगातार 3 बार, हर $count महीने में जोड़ा।';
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
  String get updatesNewSign => 'नया वर्शन';

  @override
  String get updatesJustNow => 'अभी-अभी अपडेट हुआ';

  @override
  String get updatesChanged => 'ये बदलाव हुए हैं';

  @override
  String get updatesContinue => 'जारी रखें';

  @override
  String updatesHave(String version, int megabytes) {
    return 'आपके पास $version है · $megabytes MB';
  }

  @override
  String get updatesNow => 'अभी अपडेट करें';

  @override
  String get updatesDone => 'इंस्टॉल के लिए तैयार';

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
      'इसे आप “सेटिंग” में “अपडेट” में जाकर बदल सकते हैं।';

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
      'आपने यह वर्शन छोड़ दिया था, इसलिए होम पर इसका ज़िक्र नहीं है।';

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

  @override
  String get settingsAbout => 'ऐप के बारे में';

  @override
  String get live => 'सामने रखा खर्च';

  @override
  String get liveKeep => 'सामने रखें';

  @override
  String get liveKeepHint => 'नोटिफ़िकेशन में दिखेगा कि कितना खर्च हुआ';

  @override
  String get liveOn => 'अभी सामने है';

  @override
  String get liveOnHint => 'अभी सामने है। खत्म करने के लिए टैप करें';

  @override
  String liveToday(String name) {
    return '$name, आज';
  }

  @override
  String liveSpent(String spent) {
    return '$spent खर्च';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budget में से $spent खर्च';
  }

  @override
  String get liveEnd => 'खत्म करें';

  @override
  String get liveShopping => 'शॉपिंग';

  @override
  String get liveShoppingHint => 'सिर्फ़ अभी के लिए लिमिट';

  @override
  String get liveShoppingBody =>
      'अब से जो खर्च आप जोड़ेंगे, वे इसमें गिने जाएँगे। आपकी दूसरी लिमिट वैसी ही रहेंगी।';

  @override
  String get liveLimit => 'अभी की लिमिट';

  @override
  String get liveShows =>
      'जब आप दूसरे ऐप इस्तेमाल करते हैं, तब एक नोटिफ़िकेशन यह दिखाता है, Spendlight लॉक हो तब भी। आपकी स्क्रीन देखने वाला कोई भी इसे पढ़ सकता है। तब यह आपके एन्क्रिप्टेड डेटा के बाहर रखा जाता है।';

  @override
  String liveEndsAfter(String date) {
    return '“खत्म करें” पर टैप करने या स्वाइप करके हटाने पर यह खत्म हो जाता है, और $date के बाद अपने आप।';
  }

  @override
  String get liveEndsTonight =>
      '“खत्म करें” पर टैप करने या स्वाइप करके हटाने पर यह खत्म हो जाता है, और आधी रात को अपने आप।';

  @override
  String get liveLock => 'लॉक स्क्रीन पर दिखाएँ';

  @override
  String get liveLockHint => 'वरना फ़ोन लॉक होने पर यह नहीं दिखता';

  @override
  String get liveReplaces => 'जो अभी सामने है, वह इससे खत्म हो जाएगा।';

  @override
  String get liveAppHides =>
      '“सेटिंग” में “रकम छिपाएँ” चालू है, इसलिए कोई रकम नहीं दिखती।';

  @override
  String get liveBlocked =>
      'आपका फ़ोन Spendlight को यह दिखाने नहीं देता। फ़ोन की सेटिंग में नोटिफ़िकेशन की इजाज़त दें, फिर कोशिश करें।';

  @override
  String get liveOver => 'यह खत्म हो गया है, इसलिए सामने रखने को कुछ नहीं है।';

  @override
  String get numberKeys => 'नंबर वाले बटन';

  @override
  String get typeLine => 'एक लाइन में लिखें';

  @override
  String get lineExample => 'चाय 20';

  @override
  String get lineLabel => 'क्या खरीदा और कितने में';

  @override
  String get lineUsual => 'टैप करते ही जुड़ जाएगा';

  @override
  String get lineOther => 'कोई और कैटेगरी?';

  @override
  String get lineNewWord =>
      'नया शब्द। कैटेगरी पर टैप करके सेव करें, यह याद रहेगी।';

  @override
  String get lineNeedsAmount => 'सेव करने के लिए रकम लिखें';

  @override
  String lineUnclear(String sign) {
    return 'रकम कौन-सी है? उसके आगे $sign लिखें।';
  }

  @override
  String get allCategories => 'सभी';

  @override
  String get split => 'बाँटें';

  @override
  String get startWithout => 'बिना खाते के शुरू करें';

  @override
  String get lastStep => 'आखिरी कदम';

  @override
  String get protectTitle => 'अपना हिसाब सुरक्षित रखें';

  @override
  String get protectBody =>
      'इस ऐप पर लॉक लगाना अच्छा रहेगा। रकम सिर्फ़ आपको दिखेगी।';

  @override
  String get fingerprintOrFace => 'फ़िंगरप्रिंट या चेहरा';

  @override
  String get fingerprintHint => 'छूते ही खुल जाता है';

  @override
  String digitPin(int digits) {
    return '$digits अंकों का PIN';
  }

  @override
  String get digitPinHint => 'जब फ़िंगरप्रिंट काम न करे';

  @override
  String get turnOnLock => 'लॉक चालू करें';

  @override
  String get touchOrPin => 'सेंसर छुएँ या अपना PIN डालें';

  @override
  String get homeUsual => 'जो आप अक्सर खरीदते हैं, उसे दिखाएँ';

  @override
  String get homeUsualHint =>
      'नाम और दाम के साथ तीन चीज़ें तक, एक टैप में जोड़ने के लिए';

  @override
  String get homeWithoutPin => 'PIN के बिना जोड़ें';

  @override
  String get homeWithoutPinHint =>
      'तब जिसके पास यह अनलॉक किया हुआ फ़ोन हो, वह यहाँ खर्च जोड़ सकता है, पर Spendlight नहीं खोल सकता';

  @override
  String get homeAdded => 'जोड़ा गया';

  @override
  String homeAddedWhat(String what) {
    return 'जोड़ा गया: $what';
  }

  @override
  String get homeWaiting => 'बचे, नए खर्च के बिना';

  @override
  String get homeAddHow => 'क्या लिया और कितने का, यह लिखें';

  @override
  String get homeAddPick => 'सेव करने के लिए इसकी कैटेगरी पर टैप करें';

  @override
  String homeAddOn(String category) {
    return '$category, आज';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोड़े गए',
      one: '1 खर्च जोड़ा गया',
      zero: '0 खर्च जोड़े गए',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'होम स्क्रीन का एक खर्च पढ़ा नहीं जा सका। कृपया उसे फिर से जोड़ें।';

  @override
  String liveWaiting(String text) {
    return '$text, नए खर्च के बिना';
  }

  @override
  String get cloudHow => 'यह कैसे खुले?';

  @override
  String get cloudHowBody => 'हर नए फ़ोन पर एक बार इसकी ज़रूरत पड़ती है।';

  @override
  String get cloudHowRow => 'यह कैसे खुलता है';

  @override
  String get cloudPinEasy => 'याद रखना आसान';

  @override
  String get cloudPinOpens => 'आपके Google खाते और इस PIN से खुलता है';

  @override
  String get cloudPinLost => 'भूल गए? ऐप में ही रीसेट कर सकते हैं';

  @override
  String get cloudPinSeen => 'बैकअप चलाने वाले चाहें तो इसे खोल सकते हैं';

  @override
  String get cloudPinPhones =>
      'पहले अपने दूसरे फ़ोनों पर Spendlight अपडेट करें। कोई नया PIN माँगे, तो पुराना वर्शन आपको नहीं बता सकता।';

  @override
  String get cloudPasswordStrong => 'सबसे मज़बूत';

  @override
  String get cloudPasswordOnly => 'पासवर्ड के बिना इसे कोई नहीं खोल सकता';

  @override
  String get cloudPasswordLost => 'भूले तो गया, इसे कोई रीसेट नहीं कर सकता';

  @override
  String get cloudOnlyPassword =>
      'अभी सिर्फ़ पासवर्ड चुन सकते हैं। किसी और दिन फिर से कोशिश करें।';

  @override
  String get cloudPin => 'आपका बैकअप PIN';

  @override
  String cloudPinBody(int digits) {
    return 'वे $digits अंक जो आपने बैकअप के लिए चुने थे';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'बहुत बार गलत PIN डाला गया। $hours घंटे बाद फिर से कोशिश करें।',
      one: 'बहुत बार गलत PIN डाला गया। 1 घंटे बाद फिर से कोशिश करें।',
      zero: 'बहुत बार गलत PIN डाला गया। अब फिर से कोशिश करें।',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 बार गलत PIN डाला गया। अब इस PIN से कुछ नहीं खुलेगा, इसलिए नया PIN चाहिए।';

  @override
  String cloudPinBusy(String time) {
    return 'कोई दूसरा फ़ोन बैकअप खोलने की कोशिश कर रहा है। $time रुकें।';
  }

  @override
  String get cloudPinBusyOften =>
      'कोई दूसरा फ़ोन बार-बार बैकअप खोलने की कोशिश कर रहा है। बाद में आएँ।';

  @override
  String get cloudBusyLock =>
      'कोई दूसरा फ़ोन बैकअप खोलने की कोशिश कर रहा है। 2 मिनट बाद फिर से कोशिश करें।';

  @override
  String get cloudPinForgot => 'बैकअप PIN भूल गए';

  @override
  String get cloudHasPhone => 'बैकअप वाला फ़ोन आपके पास है';

  @override
  String cloudHasPhoneBody(String path) {
    return 'उस फ़ोन पर: $path। पुराना PIN नहीं चाहिए, सिर्फ़ आपकी उँगली या ऐप का PIN।';
  }

  @override
  String get cloudNoPhone => 'बैकअप वाला फ़ोन आपके पास नहीं है';

  @override
  String get cloudNoPhoneBody =>
      'यहाँ नया PIN माँगें। 3 दिन बाद आप उसे चुन सकते हैं।';

  @override
  String get cloudNoPhoneTold =>
      'तब तक इस बैकअप वाले आपके दूसरे फ़ोनों को बताया जाता है, और वे इसे रोक सकते हैं।';

  @override
  String get cloudAskPin => 'नया PIN माँगें';

  @override
  String get cloudShutNote =>
      '10 बार गलत PIN डालने पर बैकअप एक दिन तक नहीं खुलता।';

  @override
  String get cloudAsked => 'आपने नया PIN माँगा है';

  @override
  String cloudAskedFrom(String moment) {
    return 'इसे चुन सकते हैं: $moment से';
  }

  @override
  String get cloudAskedReady =>
      '3 दिन पूरे हो गए। पहले आप देखेंगे कि बैकअप में क्या है, फिर नया PIN चुनेंगे।';

  @override
  String get cloudChoosePin => 'नया PIN चुनें';

  @override
  String get cloudAskedStopped =>
      'इस बैकअप वाले दूसरे फ़ोन ने इसे रोक दिया। आप फिर से माँग सकते हैं।';

  @override
  String cloudAskedOther(String moment) {
    return 'एक दूसरा फ़ोन पहले से नए PIN का इंतज़ार कर रहा है। उसने माँगा: $moment। यहाँ माँगने पर उस फ़ोन को फिर से शुरू करना होगा।';
  }

  @override
  String get cloudAskedReplaced =>
      'उसके बाद किसी दूसरे फ़ोन ने नया PIN माँगा, इसलिए आपके 3 दिन अब नहीं गिने जाएँगे।';

  @override
  String get cloudAskedOver =>
      'आपके माँगने के बाद किसी ने नया PIN चुन लिया। अगर वह आप थे, तो वापस जाकर वही डालें।';

  @override
  String get cloudIsYours => 'क्या यह आपका बैकअप है?';

  @override
  String get cloudIsYoursBody =>
      'तारीखें और संख्याएँ देखें। आपके Google खाते वाला कोई और यहाँ दूसरा बैकअप रख सकता था।';

  @override
  String get cloudIsMine => 'हाँ, यह मेरा है';

  @override
  String get cloudNotMine => 'नहीं, मेरा नहीं है';

  @override
  String get cloudOpensNothing =>
      'इससे कोई बैकअप नहीं खुलता। क्लाउड बैकअप हटाएँ और नया शुरू करें।';

  @override
  String get cloudNewPin => 'बैकअप PIN';

  @override
  String get cloudPinChanged => 'बैकअप PIN सेट हो गया';

  @override
  String get cloudUnsurePin =>
      'ठीक उसी समय कनेक्शन टूट गया। हो सकता है पुराना PIN चले, या नया। इंटरनेट आने पर फिर से कोशिश करें।';

  @override
  String get cloudUnchecked => 'आपका नया PIN अभी जाँचा नहीं गया';

  @override
  String get cloudUncheckedBody =>
      'यह फ़ोन अभी जाँच नहीं पाया कि इससे बैकअप खुलता है या नहीं। तब तक पुराना PIN या पासवर्ड याद रखें।';

  @override
  String get cloudCheckNow => 'अभी जाँचें';

  @override
  String get cloudPinFailed =>
      'नए PIN से बैकअप नहीं खुलता। अभी दूसरा PIN या पासवर्ड चुनें, वरना कोई नया फ़ोन इसे नहीं खोल पाएगा।';

  @override
  String get cloudPinUndone =>
      'PIN सेट नहीं हो सका। आपका बैकअप पासवर्ड अब भी चलता है।';

  @override
  String get cloudPinTaken =>
      'उसी समय किसी और ने यह PIN आज़माया, इसलिए यह सुरक्षित नहीं है। कोई और चुनें।';

  @override
  String get cloudForeign =>
      'बैकअप का PIN किसी ऐसे ने सेट किया है जिसके पास आपकी कुंजी नहीं है। उसे हटाने के लिए अपना PIN चुनें।';

  @override
  String get cloudForeignGo => 'दूसरा लॉक हटाएँ';

  @override
  String get cloudForeignBody =>
      'अभी जो PIN चलता है, वह आपके बैकअप की कुंजी के बिना सेट हुआ है, यानी बैकअप वाले किसी फ़ोन से नहीं। यह फ़ोन उसे हटाकर आपका सेट कर सकता है। आपके बैकअप रहेंगे। अपने Google खाते का पासवर्ड भी बदलें।';

  @override
  String get cloudWish => 'किसी ने नया बैकअप PIN माँगा है';

  @override
  String cloudWishBody(String asked, String due) {
    return 'माँगा गया: $asked\nआपका बैकअप इससे खुलेगा: $due से\nअगर वह आप नहीं थे, तो इसे रोकें और अपने Google खाते का पासवर्ड बदलें।';
  }

  @override
  String get cloudWishStop => 'इसे रोकें';

  @override
  String get cloudWishStopped => 'रोक दिया। PIN वही रहेगा।';

  @override
  String get cloudOther => 'बैकअप अब दूसरे तरीके से खुलता है';

  @override
  String get cloudOtherBody =>
      'इसका PIN या पासवर्ड किसी दूसरे फ़ोन पर बदला गया। क्या वह आप थे?';

  @override
  String get cloudOtherYes => 'हाँ, वह मैं ही था';

  @override
  String get cloudOtherNo => 'नहीं, नया चुनें';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बार गलत PIN डाला गया',
      one: '1 बार गलत PIN डाला गया',
      zero: '$count बार गलत PIN डाला गया',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'किसी दूसरे फ़ोन पर, जो आपका बैकअप खोलना चाहता था। अगर वह आप नहीं थे, तो PIN बदलें।';

  @override
  String get occasionsAll => 'सभी तारीखें';

  @override
  String occasionsAllBody(String year) {
    return 'त्योहार और आपके इवेंट, $year तक';
  }

  @override
  String get festivalsFilled => 'तारीखें अपने आप आती हैं';

  @override
  String get festivalsFilledBody =>
      'उसी जाँची हुई सूची से, जो Event Counter में है';

  @override
  String get festivalsWhose => 'कौन से त्योहार';

  @override
  String get festivalsWhoseBody =>
      'चुनें कि किनके त्योहार दिखें। जो आप खुद तय करते हैं, वह हमेशा दिखता है।';

  @override
  String get festivalsNobody => 'कोई नहीं';

  @override
  String get festivalsNothing =>
      'चुनें कि आप किनके त्योहार मनाते हैं, या अपना इवेंट जोड़ें।';

  @override
  String get festivalPlan => 'योजना बनाएँ';

  @override
  String get festivalSave => 'इसके लिए बचाएँ';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount तय';
  }

  @override
  String festivalAround(String date) {
    return 'लगभग $date';
  }

  @override
  String festivalExpected(String date) {
    return '$date, अनुमानित';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन बाकी',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'पिछली बार आपने खर्च किए';

  @override
  String get againTitle => 'फिर से वही योजना रखें?';

  @override
  String againWith(String amount) {
    return '$amount से योजना बनाएँ';
  }

  @override
  String get againPlain => 'इनकी योजना बनाएँ';

  @override
  String get againEmpty => 'खाली से शुरू करें';

  @override
  String get againNothing => 'पिछली बार कुछ नहीं चुकाया';

  @override
  String againOffer(String amount) {
    return 'पिछली बार $amount खर्च हुए। हर रकम बदल सकते हैं।';
  }

  @override
  String get againEdit => 'नाम या दिन बदलें';

  @override
  String againDone(String name) {
    return '$name: योजना बन गई';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month तक हर महीने $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस महीने को मिलाकर $count महीने।',
      one: 'इसके लिए बस यही महीना बाकी है।',
      zero: 'अब कोई महीना बाकी नहीं है।',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'यह $years साल में एक बार आता है, इसलिए अभी से शुरू करना अच्छा है।';
  }

  @override
  String get earlyNoBudget => 'पहले बजट चुनें';

  @override
  String get earlyNoBudgetBody =>
      'ऐप कभी अपने मन से रकम नहीं बनाता। आपके बजट से वह बताता है कि हर महीने कितना अलग रखना है।';

  @override
  String get earlyBudget => 'बजट चुनें';

  @override
  String get earlyChange => 'रकम बदलें';

  @override
  String earlySetAside(String amount, String month) {
    return '$month के लिए $amount अलग रखें';
  }

  @override
  String earlyDone(String month) {
    return '$month का हिस्सा अलग रख दिया है।';
  }

  @override
  String get earlyOtherGoal => 'पहले से बना लक्ष्य चुनें';

  @override
  String earlyGoalLess(String amount) {
    return 'लक्ष्य अभी भी $amount का है';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'इस इवेंट के लिए $amount चाहिए।';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'लक्ष्य $amount का करें';
  }

  @override
  String get earlySaved => 'अब तक बचाया';

  @override
  String get monthFestivals => 'इस महीने के त्योहार';

  @override
  String monthFestivalsIn(String month) {
    return 'त्योहार: $month';
  }

  @override
  String get sectionFestivals => 'त्योहार';

  @override
  String get sectionFestivalsHint => 'आपकी योजना, और उसके लिए क्या अलग रखा है';

  @override
  String get festivalKept => 'अलग रखा है';

  @override
  String get festivalKeep => 'अलग रखें';

  @override
  String get festivalLikeLast => 'पिछली बार जितना?';

  @override
  String get festivalsKeptNote => 'त्योहारों का पैसा पहले ही अलग रखा है';

  @override
  String keepTitle(String name) {
    return 'अलग रखें: $name';
  }

  @override
  String get keepBody =>
      'यह इस इवेंट के लक्ष्य में जाता है, इसलिए इस महीने खर्च के लिए नहीं बचता।';

  @override
  String keepAmount(String amount) {
    return '$amount अलग रखें';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: सही तारीख $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: अनुमानित तारीख $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'आपकी योजना $date की है। इसे सही दिन पर ले जाएँ?';
  }

  @override
  String get festivalMoveDo => 'तारीख बदलें';

  @override
  String get festivalMoveKeep => 'मेरी तारीख रखें';

  @override
  String festivalMoved(String name, String date) {
    return '$name: अब $date';
  }

  @override
  String get festivalDayKnown => 'यह दिन त्योहारों की जाँची हुई सूची से है।';

  @override
  String get festivalDayExpected =>
      'यह दिन अनुमानित है, अभी घोषित नहीं हुआ, इसलिए बदल सकता है।';

  @override
  String festivalDayOpen(String date) {
    return 'अभी बस इतना पता है: $date। किसी दिन से शुरू करें, बाद में बदल सकते हैं।';
  }

  @override
  String get suggestFestivals => 'त्योहारों में मदद';

  @override
  String get suggestFestivalsHint =>
      'पिछली बार का खर्च, अलग रखने के पैसे, और सही दिन';

  @override
  String get festivalsOfTelugu => 'तेलुगु';

  @override
  String get festivalsOfTamil => 'तमिल';

  @override
  String get festivalsOfKannada => 'कन्नड़';

  @override
  String get festivalsOfMalayalam => 'मलयालम';

  @override
  String get festivalsOfMarathi => 'मराठी';

  @override
  String get festivalsOfBengali => 'बंगाली';

  @override
  String get festivalsOfHindi => 'हिंदी';

  @override
  String get festivalsOfSikh => 'सिख';

  @override
  String get festivalsOfIslam => 'इस्लाम';

  @override
  String get festivalsOfChristian => 'ईसाई';

  @override
  String get festivalsOfBuddhist => 'बौद्ध';

  @override
  String get festivalsOfJain => 'जैन';

  @override
  String get festivalsOfIndia => 'पूरा भारत';

  @override
  String get festivalsOfWorld => 'पूरी दुनिया';

  @override
  String get festivalUgadi => 'उगादि';

  @override
  String get festivalGudiPadwa => 'गुड़ी पड़वा';

  @override
  String get festivalRamaNavami => 'राम नवमी';

  @override
  String get festivalMahavirJayanti => 'महावीर जयंती';

  @override
  String get festivalAkshayaTritiya => 'अक्षय तृतीया';

  @override
  String get festivalBuddhaPurnima => 'बुद्ध पूर्णिमा';

  @override
  String get festivalRathYatra => 'रथ यात्रा';

  @override
  String get festivalBonalu => 'बोनालु';

  @override
  String get festivalVaralakshmiVratam => 'वरलक्ष्मी व्रत';

  @override
  String get festivalRakshaBandhan => 'रक्षाबंधन';

  @override
  String get festivalJanmashtami => 'जन्माष्टमी';

  @override
  String get festivalHartalikaTeej => 'हरतालिका तीज';

  @override
  String get festivalGaneshChaturthi => 'गणेश चतुर्थी';

  @override
  String get festivalBathukamma => 'बतुकम्मा';

  @override
  String get festivalNavratri => 'नवरात्रि';

  @override
  String get festivalDurgaPuja => 'दुर्गा पूजा';

  @override
  String get festivalDasara => 'दशहरा';

  @override
  String get festivalKarwaChauth => 'करवा चौथ';

  @override
  String get festivalDiwali => 'दिवाली';

  @override
  String get festivalBhaiDooj => 'भाई दूज';

  @override
  String get festivalChhathPuja => 'छठ पूजा';

  @override
  String get festivalGuruNanakJayanti => 'गुरु नानक जयंती';

  @override
  String get festivalGuruGobindSinghJayanti => 'गुरु गोबिंद सिंह जयंती';

  @override
  String get festivalVasantPanchami => 'वसंत पंचमी';

  @override
  String get festivalMahaShivaratri => 'महाशिवरात्रि';

  @override
  String get festivalHoli => 'होली';

  @override
  String get festivalSankranti => 'मकर संक्रांति';

  @override
  String get festivalPongal => 'पोंगल';

  @override
  String get festivalTamilNewYear => 'तमिल नववर्ष';

  @override
  String get festivalVishu => 'विषु';

  @override
  String get festivalVaisakhi => 'बैसाखी';

  @override
  String get festivalPohelaBoishakh => 'पोइला बैशाख';

  @override
  String get festivalOnam => 'ओणम';

  @override
  String get festivalRamadan => 'रमज़ान';

  @override
  String get festivalEidAlFitr => 'ईद-उल-फ़ित्र';

  @override
  String get festivalEidAlAdha => 'बकरीद';

  @override
  String get festivalAshura => 'मुहर्रम';

  @override
  String get festivalMilad => 'मिलाद-उन-नबी';

  @override
  String get festivalGoodFriday => 'गुड फ्राइडे';

  @override
  String get festivalEaster => 'ईस्टर';

  @override
  String get festivalLunarNewYear => 'चीनी नववर्ष';

  @override
  String get festivalHanukkah => 'हनुक्का';

  @override
  String get festivalParsiNewYear => 'पारसी नववर्ष';

  @override
  String get festivalMothersDay => 'मदर्स डे';

  @override
  String get festivalFathersDay => 'फादर्स डे';

  @override
  String get festivalNewYear => 'नया साल';

  @override
  String get festivalRepublicDay => 'गणतंत्र दिवस';

  @override
  String get festivalValentinesDay => 'वैलेंटाइन डे';

  @override
  String get festivalWomensDay => 'महिला दिवस';

  @override
  String get festivalAmbedkarJayanti => 'आंबेडकर जयंती';

  @override
  String get festivalMaharashtraDay => 'महाराष्ट्र दिवस';

  @override
  String get festivalTelanganaDay => 'तेलंगाना स्थापना दिवस';

  @override
  String get festivalIndependenceDay => 'स्वतंत्रता दिवस';

  @override
  String get festivalTeachersDay => 'शिक्षक दिवस';

  @override
  String get festivalKannadaRajyotsava => 'कन्नड़ राज्योत्सव';

  @override
  String get festivalKeralaPiravi => 'केरल स्थापना दिवस';

  @override
  String get festivalChildrensDay => 'बाल दिवस';

  @override
  String get festivalChristmas => 'क्रिसमस';

  @override
  String get festivalMedaramJatara => 'मेडारम जातरा';

  @override
  String get festivalMahamaham => 'महामहम';

  @override
  String get festivalMahamastakabhisheka => 'महामस्तकाभिषेक';

  @override
  String get festivalKumbhHaridwar => 'कुंभ मेला, हरिद्वार';

  @override
  String get festivalKumbhNashik => 'कुंभ मेला, नासिक';

  @override
  String get festivalKumbhPrayagraj => 'कुंभ मेला, प्रयागराज';

  @override
  String get festivalKumbhUjjain => 'कुंभ मेला, उज्जैन';

  @override
  String get festivalPushkaraluBhima => 'भीमा पुष्करम';

  @override
  String get festivalPushkaraluGanga => 'गंगा पुष्करम';

  @override
  String get festivalPushkaraluGodavari => 'गोदावरी पुष्करम';

  @override
  String get festivalPushkaraluKaveri => 'कावेरी पुष्करम';

  @override
  String get festivalPushkaraluKrishna => 'कृष्णा पुष्करम';

  @override
  String get festivalPushkaraluNarmada => 'नर्मदा पुष्करम';

  @override
  String get festivalPushkaraluPranahita => 'प्राणहिता पुष्करम';

  @override
  String get festivalPushkaraluPushkaravahini => 'पुष्करवाहिनी पुष्करम';

  @override
  String get festivalPushkaraluSaraswati => 'सरस्वती पुष्करम';

  @override
  String get festivalPushkaraluSindhu => 'सिंधु पुष्करम';

  @override
  String get festivalPushkaraluTungabhadra => 'तुंगभद्रा पुष्करम';

  @override
  String get festivalPushkaraluYamuna => 'यमुना पुष्करम';

  @override
  String liveOf(String budget) {
    return '$budget में से';
  }

  @override
  String get liveSpentWord => 'खर्च';

  @override
  String liveOverBy(String amount) {
    return '$amount ज़्यादा';
  }

  @override
  String liveNext(String cost) {
    return 'अगला: $cost';
  }

  @override
  String get liveDetails => 'आखिरी खर्च दिखाएँ';

  @override
  String get liveDetailsHint => 'नाम और रकम के साथ, तीन तक';

  @override
  String get liveDetailsNextHint => 'नाम और रकम के साथ तीन तक, और अगला खर्च';

  @override
  String get liveWaitingRest => 'नए खर्च के बिना';

  @override
  String get widgetAdd => 'जोड़ें';

  @override
  String get widgetTodayAbout => 'आज और कितना खर्च कर सकते हैं';

  @override
  String get widgetBill => 'अगला बिल';

  @override
  String get widgetBillAbout => 'वहीं पर चुकाया दर्ज करें';

  @override
  String get widgetQuick => 'झटपट जोड़ें';

  @override
  String get widgetQuickAbout => 'आम खर्च की चार श्रेणियाँ';

  @override
  String get widgetGoalsAbout => 'हर लक्ष्य कहाँ तक पहुँचा';

  @override
  String get widgetOccasion => 'त्योहार या यात्रा';

  @override
  String get widgetOccasionAbout => 'बाकी दिन और बजट';

  @override
  String get widgetWeek => 'इस हफ़्ते';

  @override
  String get widgetWeekAbout => 'सात दिन, छोटी पट्टियों में';

  @override
  String get widgetFestivals => 'इस महीने के त्योहार';

  @override
  String get widgetFestivalsAbout => 'तारीख और बजट के साथ';

  @override
  String get widgetWhere => 'पैसे कहाँ गए';

  @override
  String get widgetWhereAbout => 'सबसे ज़्यादा खर्च किस पर हुआ';

  @override
  String widgetWhereIn(String month) {
    return 'पैसे कहाँ गए: $month';
  }

  @override
  String get widgetSplit => 'लेन-देन';

  @override
  String get widgetSplitAbout => 'किसे किसको देना है';

  @override
  String get widgetLoan => 'लोन';

  @override
  String get widgetLoanAbout => 'कितना लोन बाकी है';

  @override
  String get widgetSlim => 'पतली पट्टी';

  @override
  String get widgetSlimAbout => 'बचे पैसे, भरी होम स्क्रीन के लिए';

  @override
  String get widgetTapToSee => 'देखने के लिए टैप करें';

  @override
  String widgetLeftOf(String amount) {
    return '$amount में से बचे';
  }

  @override
  String get widgetOverToday => 'आज ज़्यादा खर्च';

  @override
  String get widgetBillNone => 'कोई बिल बाकी नहीं';

  @override
  String get widgetPaidAsk => 'चुका दिया?';

  @override
  String get widgetGotIt => 'मिल गए';

  @override
  String get widgetGotAsk => 'पैसे मिल गए?';

  @override
  String get widgetGaveAsk => 'पैसे लौटा दिए?';

  @override
  String get widgetWaits => 'Spendlight खोलने पर जुड़ेगा';

  @override
  String get widgetUncounted => 'नए खर्च के बिना';

  @override
  String get widgetGoalsNone => 'अभी कोई लक्ष्य नहीं';

  @override
  String get widgetOccasionNone => 'अभी कोई योजना नहीं';

  @override
  String get widgetPlan => 'योजना बनाएँ';

  @override
  String get widgetSplitNone => 'किसी पर कुछ बाकी नहीं';

  @override
  String get widgetLoanNone => 'कोई लोन नहीं';

  @override
  String widgetLoanNext(String date) {
    return 'अगली किस्त: $date';
  }

  @override
  String get widgetWhich => 'कौन-सा दिखाना है?';

  @override
  String get widgetNextOne => 'जो सबसे पहले आए';

  @override
  String get widgetNextOneHint => 'एक खत्म होने पर अपने आप बदलता है';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चीज़ें दर्ज हुईं',
      one: '1 चीज़ दर्ज हुई',
      zero: '0 चीज़ें दर्ज हुईं',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'बैकअप चालू है';

  @override
  String get cloudNoneTitle => 'यहाँ अभी कोई बैकअप नहीं है';

  @override
  String get cloudLooking => 'आपका बैकअप ढूँढा जा रहा है';

  @override
  String get linkAsk => 'इसे Event Counter में दिखाएँ?';

  @override
  String get linkAskBody =>
      'तब वह आपके इवेंट के साथ बजट, और आपके बिल, लोन और लक्ष्यों के दिन दिखाएगा। वह इन्हें आपके PIN के बिना दिखा सकता है। इसे आप ‘सेटिंग’ में बदल सकते हैं।';

  @override
  String get linkAskAll => 'हाँ, रकम के साथ';

  @override
  String get linkAskDates => 'सिर्फ़ नाम और दिन';

  @override
  String get linkAskNo => 'न दिखाएँ';

  @override
  String get receiptWaits => 'मिल गया। जोड़ने के लिए Spendlight खोलें।';

  @override
  String get receiptFailed => 'भुगतान नहीं हुआ, इसलिए कुछ नहीं जोड़ा गया।';

  @override
  String get receiptCameIn => 'यह पैसा आपको मिला है, इसलिए नहीं जोड़ा गया।';

  @override
  String get receiptUnclear => 'रकम ठीक से पढ़ी नहीं जा सकी';

  @override
  String get receiptUnclearBody => 'Spendlight खोलकर खुद लिखें।';

  @override
  String get receiptByCard =>
      'क्रेडिट कार्ड से दिया गया। यह कार्ड के बिल में आएगा, इसलिए नहीं जोड़ा गया।';

  @override
  String get receiptCount => 'फिर भी जोड़ें';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'जोड़ा गया';

  @override
  String get billOnce => 'एक बार';

  @override
  String get billTimes => 'कितनी बार';

  @override
  String billTimesCount(int count) {
    return '$count बार';
  }

  @override
  String get billTimesOpen => 'जब तक मैं बंद न करूँ';

  @override
  String get addPaid => 'चुकाया';

  @override
  String get addPlanned => 'चुकाना है';

  @override
  String get planPayment => 'भुगतान की योजना';

  @override
  String get paysBill => 'बिल का भुगतान';

  @override
  String get paysBillWhich => 'यह कौन सा बिल था?';

  @override
  String paysBillBody(String name) {
    return 'फिर उस पर निशान लग जाएगा। अगली बार “$name” वाली रसीद साझा करने पर यह अपने आप होगा।';
  }

  @override
  String get goalDelete => 'यह लक्ष्य हटाएँ';

  @override
  String get goalDeleteBody =>
      'उस लक्ष्य के लिए जो गलती से बना। इसका इतिहास भी हटेगा, और अलग रखा पैसा उन्हीं महीनों में लौट जाएगा जहाँ से आया था।';

  @override
  String goalDeleted(String name) {
    return '$name हटाया गया';
  }

  @override
  String get goalDeletePaid =>
      'इस लक्ष्य से कुछ चुकाया गया है, इसलिए इसे केवल समाप्त किया जा सकता है।';

  @override
  String get tabHome => 'होम';

  @override
  String get tabComing => 'आगे';

  @override
  String paceUnder(String amount) {
    return 'योजना से $amount कम';
  }

  @override
  String paceOver(String amount) {
    return 'योजना से $amount ज़्यादा';
  }

  @override
  String get stillSpend => 'अब भी कितना खर्च कर सकते हैं';

  @override
  String amountOver(String amount) {
    return '$amount ज़्यादा';
  }

  @override
  String get friends => 'दोस्त';

  @override
  String get friendsNone => 'दोस्तों के साथ बिल बाँटें';

  @override
  String get friendsHint => 'खाना, यात्रा या पेट्रोल, और किसे किसको देना है';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भुगतान',
      one: '1 भुगतान',
      zero: '0 भुगतान',
    );
    return 'अगली सैलरी से पहले $_temp0, कुल $amount';
  }

  @override
  String get comingNone => 'अगली सैलरी से पहले और कुछ नहीं देना है';

  @override
  String get planPay => 'आपकी सैलरी';

  @override
  String get planPayments => 'बिल';

  @override
  String get planLater => 'बाद के लिए';

  @override
  String get planAllPlaced => 'हर रुपये की जगह तय है';

  @override
  String planFree(String amount) {
    return '$amount की जगह अभी तय नहीं';
  }

  @override
  String planTooMuch(String amount) {
    return 'जितना है उससे $amount ज़्यादा की योजना';
  }

  @override
  String planSoFar(String amount) {
    return 'अब तक $amount खर्च';
  }

  @override
  String get lineNewChoose => 'नया शब्द: श्रेणी चुनें';

  @override
  String get notifications => 'नोटिफ़िकेशन';

  @override
  String get notificationsAllowed => 'इस फ़ोन पर चालू';

  @override
  String get notificationsBlocked =>
      'इस फ़ोन पर बंद। चालू करने के लिए टैप करें।';

  @override
  String get receiptsSetting => 'साझा की गई रसीदें';

  @override
  String get receiptsSettingHint =>
      'पेमेंट का स्क्रीनशॉट Spendlight के साथ साझा करें, यह बताएगा कि क्या जुड़ा';

  @override
  String linkPlanned(String name) {
    return '$name: योजना बन गई';
  }

  @override
  String get linkBack => 'Event Counter पर';

  @override
  String get saveSoon => 'इस महीने अलग रखने हैं';

  @override
  String saveBy(String date) {
    return '$date तक चाहिए';
  }

  @override
  String get receiptKnown => 'यह पहले ही जुड़ चुका है, कुछ नहीं बदला।';

  @override
  String get addReceived => 'मिला';

  @override
  String get dueChoose => 'चुनें';

  @override
  String get incomeRepeats => 'हर महीने';

  @override
  String get incomeRepeatsHint => 'महीना शुरू होने पर अपने-आप जुड़ेगा';

  @override
  String get autoMonths => 'महीने अपने-आप शुरू हों';

  @override
  String get autoMonthsHint => 'पिछले महीने के बिलों के साथ';

  @override
  String monthBegan(String month) {
    return '$month पिछले महीने के बिलों के साथ शुरू हो गया है';
  }

  @override
  String get monthBeganHint => 'जो रकम अब अलग है, उसे बदल लें।';

  @override
  String get monthBeganLook => 'बिल देखें';

  @override
  String get monthBeganOk => 'सब ठीक है';

  @override
  String oldBills(String month, String names) {
    return '$month में टिक नहीं किए: $names';
  }

  @override
  String get oldBillsHint =>
      'क्या इनका भुगतान हो गया? EMI टिक करने पर ही लोन घटता है।';

  @override
  String get oldBillsPaid => 'सब दे दिए';

  @override
  String get oldBillsLook => 'इन्हें देखें';

  @override
  String get cardDueAsk => 'इस महीने का बकाया भरें';

  @override
  String get cardDue => 'इस महीने का बकाया';

  @override
  String get cardDueWhole => 'कार्ड का पूरा बकाया';

  @override
  String get cardDueTick =>
      'इस कार्ड बिल में जो शामिल है, उस पर टिक करें। वह पहले से गिना गया है, इसलिए घटा दिया जाता है।';

  @override
  String cardDueCounts(String amount) {
    return 'इस बिल में $amount गिने जाएंगे';
  }

  @override
  String get cardDueTooMuch => 'टिक की गई रकम बकाया से ज़्यादा है।';

  @override
  String cardDueLast(String amount) {
    return 'पिछला महीना: $amount';
  }

  @override
  String get categoryCare => 'निजी देखभाल';

  @override
  String incomeAgain(String name) {
    return '$name पिछले महीने भी आया था।';
  }

  @override
  String get incomeAgainYes => 'हर महीने जोड़ें';

  @override
  String get family => 'परिवार';

  @override
  String get familyHint => 'पैसा किसके लिए खर्च होता है';

  @override
  String get familyEmpty => 'आपके परिवार में कौन-कौन है?';

  @override
  String get familyEmptyBody =>
      'उन्हें एक बार जोड़ें और देखें कि हर एक पर महीने में कितना खर्च होता है।';

  @override
  String get familyAdd => 'किसी को जोड़ें';

  @override
  String familyRemoved(String name) {
    return 'हटाया गया: $name। जो उनके लिए था, वह अब सबके लिए है।';
  }

  @override
  String get everyone => 'सब';

  @override
  String get forWhom => 'यह किसके लिए है?';

  @override
  String get insightsWhat => 'किस पर';

  @override
  String get insightsWhom => 'किसके लिए';

  @override
  String memberMonth(String name, String month) {
    return '$name: $month में';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month से $amount कम';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month से $amount ज़्यादा';
  }

  @override
  String memberNothing(String month) {
    return '$month में अभी कुछ नहीं';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month शुरू करने के लिए $count काम',
      one: '$month शुरू करने के लिए 1 काम',
      zero: '$month शुरू करने के लिए कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस महीने $count बिल, $amount',
      one: 'इस महीने 1 बिल, $amount',
      zero: 'इस महीने कोई बिल नहीं',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$month में टिक नहीं किया';
  }

  @override
  String get startOldPaid => 'दे दिया है';

  @override
  String startLeft(String amount) {
    return '$amount बचे';
  }

  @override
  String startOver(String amount) {
    return '$amount ज़्यादा खर्च';
  }

  @override
  String startFrom(String month) {
    return '$month से';
  }

  @override
  String startAdd(String month) {
    return '$month में जोड़ें';
  }

  @override
  String startTake(String month) {
    return '$month से घटाएं';
  }

  @override
  String get startDue => 'इस महीने कितना बकाया है?';

  @override
  String get startEnter => 'भरें';

  @override
  String get setupMoney => 'आमदनी';

  @override
  String get setupPay => 'आपकी तनख्वाह';

  @override
  String get setupMorePay => 'एक और तनख्वाह';

  @override
  String get setupOwnBill => 'अपना बिल जोड़ें';

  @override
  String get lampIn => 'आया';

  @override
  String get lampOut => 'गया, बिल सहित';

  @override
  String get overMore => 'जितना आया, उससे ज़्यादा गया';

  @override
  String get planUnsorted => 'कार्ड बिल और नकद';

  @override
  String countedTwicePaid(String amount) {
    return 'क्योंकि $amount का बिल भी चुकाया हुआ है, इसलिए दोनों गिने जा रहे हैं।';
  }

  @override
  String get entryFor => 'किसके लिए';

  @override
  String entryBefore(String name) {
    return 'पहले: $name';
  }

  @override
  String get entryChange => 'रकम बदलें';

  @override
  String get addAgainShort => 'फिर से जोड़ें';
}
