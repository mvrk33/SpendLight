// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class TextsMr extends Texts {
  TextsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'महिना';

  @override
  String get tabPlan => 'प्लॅन';

  @override
  String get tabInsights => 'खर्च';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get insightsEmptyTitle => 'तुलना करण्यासाठी अजून काही नाही';

  @override
  String get insightsEmptyBody =>
      'काही खर्च नोंदवल्यावर पैसे कुठे गेले ते इथे दिसेल.';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'फोनप्रमाणे';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get themeBlack => 'पूर्ण काळी';

  @override
  String get privacyNote =>
      'तुमचा डेटा या फोनवर एन्क्रिप्टेड असतो. Spendlight मध्ये जाहिराती नाहीत आणि ट्रॅकिंग नाही.';

  @override
  String get recoveryTitle => 'तुमचा डेटा उघडला नाही';

  @override
  String get recoverySafe =>
      'तो अजूनही या फोनवर आहे आणि त्यात काहीही बदललेले नाही.';

  @override
  String get recoveryKeyUnavailable =>
      'डेटा सुरक्षित ठेवणारी किल्ली फोनने दिली नाही. ही अडचण तात्पुरती असू शकते. पुन्हा प्रयत्न करा किंवा आधी फोन रीस्टार्ट करा.';

  @override
  String get recoveryKeyMissing =>
      'डेटा सुरक्षित ठेवणारी किल्ली या फोनवर नाही. नवीन फोन घेतल्यावरही असे होते.';

  @override
  String get recoveryDamaged => 'फाइल खराब झाली असू शकते.';

  @override
  String get recoveryNoRoom =>
      'फोनने Spendlight ला सेव्ह करू दिले नाही. बहुतेक वेळा फोनचे स्टोरेज भरलेले असते. तुमचा डेटा ठीक आहे. थोडी जागा मोकळी करा आणि पुन्हा प्रयत्न करा.';

  @override
  String get recoveryNewer =>
      'हा डेटा Spendlight च्या नवीन व्हर्जनने सेव्ह केला आहे. तो उघडण्यासाठी ॲप अपडेट करा.';

  @override
  String get tryAgain => 'पुन्हा प्रयत्न करा';

  @override
  String get readFailedTitle => 'ते उघडता आले नाही';

  @override
  String get readFailedBody =>
      'तुमचा डेटा अजूनही आहे. पुन्हा प्रयत्न करा किंवा ॲप बंद करून पुन्हा उघडा.';

  @override
  String get working => 'काम सुरू आहे';

  @override
  String get startFresh => 'नव्याने सुरू करा';

  @override
  String get startFreshTitle => 'रिकाम्या ॲपने सुरुवात करायची?';

  @override
  String get startFreshBody =>
      'तुमचा जुना डेटा या फोनवरच राहील, कदाचित तो नंतर उघडता येईल. पण ॲप तो दाखवणार नाही.';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get close => 'बंद करा';

  @override
  String get undo => 'पूर्ववत करा';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get delete => 'हटवा';

  @override
  String get add => 'खर्च जोडा';

  @override
  String get previousMonth => 'मागचा महिना';

  @override
  String get nextMonth => 'पुढचा महिना';

  @override
  String dateRange(String from, String to) {
    return '$from ते $to';
  }

  @override
  String get leftToSpend => 'खर्चासाठी शिल्लक';

  @override
  String get overPlan => 'प्लॅनपेक्षा जास्त';

  @override
  String spentSoFar(String amount) {
    return 'आतापर्यंत $amount खर्च';
  }

  @override
  String get leftAtEnd => 'शेवटी शिल्लक';

  @override
  String get leftPlanned => 'प्लॅननुसार शिल्लक';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'पुढचे $days दिवस',
      one: '1 दिवसासाठी',
      zero: '$days दिवस',
    );
    return 'रोज $amount, $_temp0';
  }

  @override
  String get perDayLast => 'आज या महिन्याचा शेवटचा दिवस आहे';

  @override
  String get salaryNotIn => 'अजून आला नाही';

  @override
  String get addSalaryHint =>
      'खर्चासाठी किती शिल्लक आहे ते पाहण्यासाठी तुमचा पगार जोडा.';

  @override
  String get addSalary => 'पगार जोडा';

  @override
  String get partFixed => 'ठरलेला';

  @override
  String get partSpent => 'खर्च';

  @override
  String beamFixed(String amount) {
    return 'ठरलेला खर्च $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'ध्येये $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'खर्च $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'शिल्लक $amount';
  }

  @override
  String beamOver(String amount) {
    return 'जास्त $amount';
  }

  @override
  String get seeBreakdown => 'हा हिशोब कसा झाला ते पाहा';

  @override
  String get seeAll => 'सर्व पाहा';

  @override
  String get fixedNone => 'भाडे, EMI, फी आणि पुन्हा पुन्हा येणारी इतर बिले.';

  @override
  String get fixedAllPaid => 'सर्व भरले आहे.';

  @override
  String toPay(String amount) {
    return '$amount भरायचे आहेत';
  }

  @override
  String get allBills => 'सर्व बिले';

  @override
  String get stillOpen => 'अजून बाकी';

  @override
  String get payButton => 'भरले';

  @override
  String get dueThisMonth => 'या महिन्यात';

  @override
  String get addBill => 'बिल जोडा';

  @override
  String get editBill => 'बिल बदला';

  @override
  String billsOpen(String month) {
    return '$month मध्ये भरायचे बाकी';
  }

  @override
  String billsAllPaid(String month) {
    return '$month चे सर्व भरले';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month मध्ये काही भरायचे नाही';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$whole पैकी $paid भरले';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिले',
      one: '1 बिल',
      zero: '$count बिले',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month मध्ये एकही बिल नाही';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आणखी $count भरायची आहेत',
      one: 'आणखी 1 भरायचे आहे',
      zero: 'आणखी $count भरायची आहेत',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'भरले म्हणून नोंदवा: $name';
  }

  @override
  String dueOn(String date) {
    return 'भरायची तारीख: $date';
  }

  @override
  String get paid => 'भरले';

  @override
  String paidPlanned(String amount) {
    return 'भरले, ठरवले होते $amount';
  }

  @override
  String get skipped => 'या महिन्यात वगळले';

  @override
  String get noDueDay => 'तारीख ठरलेली नाही';

  @override
  String get billRepeat => 'किती वेळाने';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दर $count आठवड्यांनी',
      one: 'दर आठवड्याला',
      zero: 'दर $count आठवड्यांनी',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दर $count महिन्यांनी',
      one: 'दर महिन्याला',
      zero: 'दर $count महिन्यांनी',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'दरवर्षी';

  @override
  String get nextPayment => 'पुढचा भरणा';

  @override
  String get amountEach => 'प्रत्येक वेळची रक्कम';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month मध्ये $count वेळा भरणा, एकूण $amount';
  }

  @override
  String billThen(String date) {
    return 'त्यानंतर $date रोजी';
  }

  @override
  String billNotIn(String month) {
    return '$month मध्ये भरायचे नाही. ज्या महिन्यात भरायचे असेल त्या महिन्यात ते दिसेल.';
  }

  @override
  String get billOver =>
      'शेवटचा भरणा या दिवसाच्या आधीचा आहे, त्यामुळे आता काही भरायचे नाही.';

  @override
  String paymentOf(String date) {
    return '$date चा भरणा';
  }

  @override
  String get deletePayment => 'हा भरणा हटवा';

  @override
  String deletedPayment(String name, String date) {
    return '$name: $date चा भरणा हटवला';
  }

  @override
  String get endBill => 'हे बिल संपवा';

  @override
  String billEnded(String name) {
    return '$name: संपले';
  }

  @override
  String billsLater(String month) {
    return '$month मध्ये नाहीत';
  }

  @override
  String billEach(String amount) {
    return 'प्रत्येक वेळी $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$count पैकी $paid भरले';
  }

  @override
  String billNext(String date) {
    return 'पुढचे $date रोजी';
  }

  @override
  String billMore(String date, int count) {
    return '$date, आणखी $count';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count वेळा भरणा, एकूण $amount';
  }

  @override
  String endedOthers(String names) {
    return 'संपलेली बिले: $names.';
  }

  @override
  String get statusOpen => 'भरायचे';

  @override
  String get statusPaid => 'भरले';

  @override
  String get statusSkipped => 'वगळले';

  @override
  String get spending => 'खर्च';

  @override
  String get spendingNone => 'या महिन्यात काही नोंदवलेले नाही';

  @override
  String get spendingNoneHint => 'काही खर्च केला की + वर टॅप करा.';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'काल';

  @override
  String get pickDate => 'तारीख निवडा';

  @override
  String get name => 'नाव';

  @override
  String get amount => 'रक्कम';

  @override
  String get actualAmount => 'तुम्ही भरलेली रक्कम';

  @override
  String get plannedAmount => 'ठरवलेली रक्कम';

  @override
  String get category => 'कॅटेगरी';

  @override
  String get dueDay => 'महिन्यातील भरायची तारीख';

  @override
  String get note => 'नोट';

  @override
  String amountInvalid(String example) {
    return 'रक्कम टाका, उदा. $example';
  }

  @override
  String get nameMissing => 'नाव टाका';

  @override
  String get salaryTitle => 'महिन्याचा पगार';

  @override
  String get salaryLabel => 'हातात येणारा पगार';

  @override
  String fromThisMonth(String month) {
    return '$month पासून पुढे';
  }

  @override
  String onlyThisMonth(String month) {
    return 'फक्त $month';
  }

  @override
  String get currency => 'चलन';

  @override
  String get currencyLocked => 'एकदा रक्कम टाकल्यावर हे बदलता येत नाही';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount सेव्ह झाले';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $amount $month मध्ये सेव्ह झाले';
  }

  @override
  String get deletedExpense => 'खर्च हटवला';

  @override
  String deletedFixed(String name) {
    return '$name: हटवले';
  }

  @override
  String get editExpense => 'खर्च बदला';

  @override
  String saveAsPlanned(String cost) {
    return 'सेव्ह करण्यासाठी टॅप करा, ठरवल्याप्रमाणे यासाठी: $cost';
  }

  @override
  String get chooseCategory => 'सेव्ह करण्यासाठी कॅटेगरीवर टॅप करा';

  @override
  String get eraseDigit => 'शेवटचा अंक पुसा';

  @override
  String goesToMonth(String month) {
    return 'हे $month मध्ये सेव्ह होईल';
  }

  @override
  String deletePaidTitle(String name) {
    return '$name: आधीच भरले आहे';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount तुमच्या खर्चात ठेवायचे, की भरणाही हटवायचा?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'बॅलन्स तपासण्याच्या हिशोबात $amount चा हा भरणा धरलेला आहे, त्यामुळे तो खर्चात ठेवता येणार नाही. भरणाही हटवायचा?';
  }

  @override
  String get deletePaidLoan =>
      'काहीही निवडले तरी हा भरणा यापुढे तुमच्या कर्जासाठी धरला जाणार नाही, त्यामुळे तिथे बाकी कर्ज पुन्हा वाढेल.';

  @override
  String get keepAsSpending => 'खर्चात ठेवा';

  @override
  String get removePayment => 'भरणाही हटवा';

  @override
  String get breakdownTitle => 'हा हिशोब कसा झाला';

  @override
  String get lineLent => 'उसने दिले-घेतले';

  @override
  String get lineSalary => 'पगार';

  @override
  String get lineSalaryExpected => 'पगार, अजून मिळालेला नाही';

  @override
  String get lineExtra => 'इतर उत्पन्न';

  @override
  String get lineFixedPaid => 'बिले, भरलेली';

  @override
  String get lineFixedOpen => 'बिले, अजून भरायची';

  @override
  String get lineGoals => 'ध्येयांसाठी बाजूला ठेवलेले';

  @override
  String get lineSpent => 'खर्च';

  @override
  String get change => 'बदला';

  @override
  String get saveFailed =>
      'ते सेव्ह होऊ शकले नाही. काहीही बदललेले नाही, त्यामुळे तुम्ही पुन्हा प्रयत्न करू शकता.';

  @override
  String get categoryGroceries => 'किराणा';

  @override
  String get categoryEatingOut => 'बाहेरचे खाणे';

  @override
  String get categoryTransport => 'प्रवास';

  @override
  String get categoryShopping => 'शॉपिंग';

  @override
  String get categoryHome => 'घर';

  @override
  String get categoryUtilities => 'वीज-पाणी';

  @override
  String get categoryHealth => 'आरोग्य';

  @override
  String get categoryFun => 'मनोरंजन';

  @override
  String get categoryFamily => 'कुटुंब';

  @override
  String get categoryGifts => 'भेटवस्तू';

  @override
  String get categoryLoans => 'कर्जे';

  @override
  String get categoryOther => 'इतर';

  @override
  String twoMonths(String first, String second) {
    return '$first आणि $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month तयार करा';
  }

  @override
  String setUpHint(String month) {
    return 'किती शिल्लक राहील ते पाहण्यासाठी $month ची बिले कॉपी करा.';
  }

  @override
  String get startEmpty => 'रिकामे सुरू करा';

  @override
  String newMonthTitle(String month) {
    return '$month तयार करा';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month मध्ये खर्चासाठी शिल्लक';
  }

  @override
  String get shortAfterSetup => 'या प्लॅनमध्ये कमी पडतात';

  @override
  String get copyFrom => 'कुठून कॉपी करायचे';

  @override
  String copyFromMonth(String month) {
    return '$month मधून';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कॉपी करण्यासाठी $count बिले',
      one: 'कॉपी करण्यासाठी 1 बिल',
      zero: 'कॉपी करण्यासाठी काही नाही',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return '$count पैकी $chosen बिले कॉपी करायची';
  }

  @override
  String get selectAll => 'सर्व चालू करा';

  @override
  String get selectNone => 'सर्व बंद करा';

  @override
  String billsAlready(String month) {
    return '$month मध्ये आधीपासून';
  }

  @override
  String billsNew(String month) {
    return '$month मध्ये नवीन';
  }

  @override
  String endedNote(String names, String amount) {
    return 'संपले: $names. त्यामुळे दर महिन्याला $amount मोकळे होतात.';
  }

  @override
  String useActual(String amount) {
    return 'तुम्ही भरलेले $amount वापरा';
  }

  @override
  String editAmountOf(String name) {
    return 'रक्कम बदला: $name';
  }

  @override
  String startMonth(String month) {
    return '$month सुरू करा';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिले जोडा',
      one: '1 बिल जोडा',
      zero: 'जोडण्यासाठी काही नाही',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month तयार आहे, $count बिलांसह',
      one: '$month तयार आहे, 1 बिलासह',
      zero: '$month तयार आहे',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'दुसऱ्या महिन्यातून कॉपी करा';

  @override
  String endedLeft(String month, String amount) {
    return '$month च्या शेवटी $amount शिल्लक राहिले';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month मध्ये $amount जास्त खर्च झाले';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month मध्ये बदल झाला आहे, आता शेवटी $amount शिल्लक राहतात';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month मध्ये बदल झाला आहे, आता $amount जास्त खर्च दिसतो';
  }

  @override
  String carryLeft(String month) {
    return 'ते $month मध्ये आणा';
  }

  @override
  String carryOver(String month) {
    return 'ते $month मधून कमी करा';
  }

  @override
  String get carryFresh => 'नव्याने सुरू करा';

  @override
  String get decide => 'ठरवा';

  @override
  String get lineCarryLeft => 'मागच्या महिन्यातून आणलेले';

  @override
  String get lineCarryOver => 'मागच्या महिन्यात जास्त खर्च झालेले';

  @override
  String get salaryIsComing => 'अजून नाही';

  @override
  String get salaryIsLate => 'उशीर';

  @override
  String get salaryStatus => 'तुमचा पगार आला का?';

  @override
  String get salaryArrived => 'हो, आला';

  @override
  String get salaryWaiting => 'अजून नाही, पण येणार आहे';

  @override
  String get salaryWaitingHint => 'खर्चासाठी शिल्लक रकमेत धरला जातो';

  @override
  String get salaryLate => 'उशीर होत आहे';

  @override
  String get salaryLateHint => 'येईपर्यंत धरला जात नाही';

  @override
  String get salaryNotCounted => 'उशीर, धरलेला नाही';

  @override
  String get salaryIsIn => 'आला';

  @override
  String get salaryIsInLabel => 'माझा पगार आला आहे';

  @override
  String get addIncome => 'इतर उत्पन्न जोडा';

  @override
  String get editIncome => 'इतर उत्पन्न बदला';

  @override
  String get extraIncome => 'इतर उत्पन्न';

  @override
  String get incomeLabel => 'हे पैसे कशाचे आहेत?';

  @override
  String get monthStart => 'महिना कधी सुरू होतो';

  @override
  String monthStartDay(int day) {
    return '$day तारीख';
  }

  @override
  String get monthStartLast => 'महिन्याचा शेवटचा दिवस';

  @override
  String get monthStartHint =>
      'तुमचा पगाराचा दिवस निवडा, म्हणजे पुढच्या पगारापर्यंत किती शिल्लक आहे ते दिसेल.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month हा महिना $from ते $to असा चालेल. आधीचे महिने आहेत तसेच राहतील.';
  }

  @override
  String get monthStartBlocked =>
      'तुम्ही पुढच्या एखाद्या महिन्यात आधीच काही सेव्ह केले आहे, त्यामुळे सुरू होण्याचा दिवस आता बदलता येणार नाही.';

  @override
  String get lastPayment => 'शेवटच्या भरण्याचा महिना';

  @override
  String get loansTitle => 'कर्जे';

  @override
  String get loanAdd => 'कर्ज जोडा';

  @override
  String get loanEdit => 'कर्ज बदला';

  @override
  String get loansHint =>
      'अजून किती कर्ज बाकी आहे, ते कधी संपेल आणि जादा भरल्यास किती वाचेल ते पाहा.';

  @override
  String get loanGone => 'हे कर्ज आता इथे नाही.';

  @override
  String get loanBankCounts =>
      'Spendlight फक्त अंदाज सांगते. बँक दिवसांनुसार व्याज मोजू शकते किंवा शुल्क घेऊ शकते, त्यामुळे तुमच्या बँकेचे स्टेटमेंटच खरे धरा.';

  @override
  String loanEndsAbout(String month) {
    return 'अंदाजे $month मध्ये संपेल';
  }

  @override
  String get loanNeverEnds => 'या EMI ने कर्ज कधीच फिटणार नाही';

  @override
  String loanNeverEndsBody(String amount) {
    return 'व्याज महिन्याला अंदाजे $amount आहे. EMI त्यापेक्षा जास्त हवा, नाहीतर कर्ज कधीच संपणार नाही.';
  }

  @override
  String get loanTooFar => '100 वर्षांपेक्षा जास्त लागतील';

  @override
  String get loanTooFarBody =>
      'या EMI ने कर्ज जवळजवळ कमीच होत नाही. EMI आणि व्याजदर तपासा.';

  @override
  String get loanNothingLeft => 'काही भरायचे बाकी नाही';

  @override
  String loanPaidOffOn(String month) {
    return '$month मध्ये कर्ज फिटले';
  }

  @override
  String get loanOwed => 'बाकी कर्ज, अंदाजे';

  @override
  String loanOwedUnpaid(String amount) {
    return 'या हिशोबानुसार $amount अजून बाकी होते.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'घेतलेल्या $amount पैकी';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आणखी $count EMI',
      one: 'आणखी 1 EMI',
      zero: 'आणखी $count EMI',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'अजून भरायचे व्याज, अंदाजे';

  @override
  String loanRateShown(String rate) {
    return 'वार्षिक $rate% दराने';
  }

  @override
  String get loanNoInterest => 'बिनव्याजी';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'पुढचा $date रोजी';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'पुढचा $date रोजी. बिलात $amount आहेत.';
  }

  @override
  String get loanChart => 'बाकी कर्ज';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'आता $amount, आणि $month नंतर काहीच नाही';
  }

  @override
  String get loanChartNow => 'आताप्रमाणे';

  @override
  String get loanChartExtra => 'जादा भरल्यास';

  @override
  String get loanFinish => 'कर्ज फिटले';

  @override
  String loanFinishTitle(String name) {
    return '$name: कर्ज फिटले का?';
  }

  @override
  String get loanFinishBody =>
      'मग ते तुमच्या कर्जांच्या यादीत शेवटी जाईल. काहीही बाकी नाही असे बँकेने सांगितल्यावरच हे करा.';

  @override
  String loanFinishBill(String name) {
    return 'हे बिल यापुढे नवीन महिन्यांमध्ये कॉपी होणार नाही: $name.';
  }

  @override
  String get loanFinishGo => 'हो, कर्ज फिटले';

  @override
  String loanFinished(String name) {
    return '$name: कर्ज फिटले';
  }

  @override
  String get loanReopen => 'अजून फिटलेले नाही';

  @override
  String get loanNothingLeftBody =>
      'तुमची बँकही असेच सांगत असेल, तर हे कर्ज फिटले म्हणून नोंदवा.';

  @override
  String get loanRemove => 'कर्ज काढून टाका';

  @override
  String loanRemoved(String name) {
    return '$name: काढून टाकले. त्याचे बिल आणि खर्च तसेच राहतील.';
  }

  @override
  String get loanBillEndTitle => 'कर्जाबरोबर बिलही संपवायचे?';

  @override
  String loanBillEndNone(String name, String month) {
    return 'या बिलाचा शेवटचा भरणा अजून ठरलेला नाही: $name. या हिशोबानुसार तो $month मध्ये आहे.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return 'या बिलाचा शेवटचा भरणा $now असा ठरलेला आहे: $name. या हिशोबानुसार तो $month मध्ये आहे.';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month ठेवा';
  }

  @override
  String loanBillEndSet(String month) {
    return 'शेवटचा भरणा आता $month मध्ये';
  }

  @override
  String get loanNoBillTitle => 'या कर्जासाठी एकही बिल नाही';

  @override
  String get loanNoBillBody =>
      'त्यामुळे तुमच्या EMI ने ते इथे कमी होत नाही. फक्त जादा भरणे आणि दुरुस्ती यांनीच कमी होते.';

  @override
  String get loanChooseBill => 'बिल निवडा';

  @override
  String get loanWhatIf => 'जादा भरले तर?';

  @override
  String get loanOnce => 'एकदाच, आता';

  @override
  String get loanMonthly => 'दर महिन्याला';

  @override
  String get loanExtraAmount => 'जादा रक्कम';

  @override
  String get loanSooner => 'EMI तोच';

  @override
  String get loanSmaller => 'मुदत तीच';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महिने आधी संपेल',
      one: '1 महिना आधी संपेल',
      zero: '$count महिने आधी संपेल',
    );
    return '$_temp0, अंदाजे $month';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'तरीही अंदाजे $month मध्येच संपेल';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'अंदाजे $amount कमी व्याज';
  }

  @override
  String get loanSavedNoInterest => 'व्याज कमी होणार नाही';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI अंदाजे $amount पर्यंत कमी होईल';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI दर महिन्याला थोडा कमी होईल, सुरुवातीला अंदाजे $amount';
  }

  @override
  String get loanAllPaid => 'यात पूर्ण कर्ज फिटेल';

  @override
  String get loanWhatIfHint =>
      'हे फक्त करून पाहण्यासाठी आहे. काहीही सेव्ह होत नाही.';

  @override
  String get loanWhatIfBank =>
      'आधी तुमच्या बँकेला विचारा: काही बँका शुल्क घेतात, आणि EMI तोच ठेवायचा की मुदत तीच ठेवायची हे काही बँका स्वतःच ठरवतात.';

  @override
  String get loanExtra => 'जादा भरणा';

  @override
  String get loanExtraBody =>
      'हा “कर्जे” या कॅटेगरीत एकदाच खर्च म्हणून सेव्ह होतो आणि तुमचे बाकी कर्ज कमी करतो.';

  @override
  String get loanExtraSaved => 'जादा भरणा सेव्ह झाला';

  @override
  String loanOwedAfter(String amount) {
    return 'यानंतर बाकी कर्ज: अंदाजे $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'या हिशोबानुसार $amount बाकी आहेत, ही रक्कम त्यापेक्षा जास्त आहे.';
  }

  @override
  String get loanCorrect => 'बाकी कर्ज दुरुस्त करा';

  @override
  String get loanCorrectBody =>
      'बँकेच्या स्टेटमेंटमधून किंवा ॲपमधून रक्कम घ्या.';

  @override
  String get loanCorrected => 'बाकी कर्ज दुरुस्त केले';

  @override
  String get loanBalance => 'बाकी कर्ज';

  @override
  String get loanAsOf => 'कोणत्या तारखेला बाकी';

  @override
  String get loanAsOfHint => 'या दिवसापर्यंतचे सर्व EMI भरलेले धरून.';

  @override
  String get loanAsOfOld =>
      'या दिवसापर्यंतचे सर्व EMI भरलेले धरून. नंतरचे EMI तेव्हाच धरले जातात, जेव्हा त्यांची बिले Spendlight मध्ये भरली म्हणून नोंदवली जातात.';

  @override
  String get loanRate => 'वार्षिक व्याजदर';

  @override
  String get loanRateHint => 'नो-कॉस्ट EMI साठी 0';

  @override
  String loanRateInvalid(String example) {
    return 'व्याजदर टाका, उदा. $example';
  }

  @override
  String get loanRateChanged =>
      'बँकेने व्याजदर बदलला आहे का? मग आता किती कर्ज बाकी आहे तेही टाका, म्हणजे आधीच्या महिन्यांसाठी जुना दर राहील.';

  @override
  String get loanOriginal => 'सुरुवातीला घेतलेले कर्ज';

  @override
  String get notNeeded => 'आवश्यक नाही';

  @override
  String get loanBill => 'EMI साठी बिल';

  @override
  String get loanBillNew => 'नवीन बिल बनवा';

  @override
  String get loanBillNone => 'बिल नाही';

  @override
  String get loanBillHint =>
      'दर महिन्याला ते भरले म्हणून नोंदवा, म्हणजे कर्ज आपोआप कमी होईल.';

  @override
  String loanBillLater(String month) {
    return 'यासाठी नवीन बिल बनवायचे असेल, तर आधी $month तयार करा.';
  }

  @override
  String get loanBillMissing => 'हे कर्ज कोणत्या बिलातून भरले जाते ते निवडा.';

  @override
  String loanBillTwin(String name) {
    return 'तुमच्याकडे हे बिल आधीच आहे: $name. ते याच कर्जाचे असेल, तर ते वर निवडा, नाहीतर EMI दोनदा धरला जाईल.';
  }

  @override
  String get loanBillTaken => 'हे बिल आधीच दुसऱ्या कर्जासाठी आहे. दुसरे निवडा.';

  @override
  String get loanDueDay => 'महिन्यातील EMI ची तारीख';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, अंदाजे $month पर्यंत. व्याज अंदाजे $amount.';
  }

  @override
  String loanPaidSince(String date) {
    return '$date पासून भरलेले';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: कर्जातून $amount कमी, व्याज $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: $interest व्याजापेक्षा कमी भरले';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: पूर्ण रक्कम कर्जातून कमी';
  }

  @override
  String loanOfBill(String name) {
    return 'या कर्जासाठी: $name';
  }

  @override
  String get loanForBill => 'हे कर्ज कधी संपेल ते पाहा';

  @override
  String get billPaysLoan =>
      'या बिलातून कर्ज भरले जाते, त्यामुळे ते दर महिन्याला येते.';

  @override
  String get noLastPayment => 'शेवटचा भरणा ठरलेला नाही';

  @override
  String endedEven(String month) {
    return '$month मध्ये बदल झाला आहे, आता काहीही शिल्लक राहत नाही';
  }

  @override
  String carryNothing(String month) {
    return '$month मध्ये काही आणू नका';
  }

  @override
  String get choiceSaved => 'तुमची निवड सेव्ह झाली';

  @override
  String get salaryStatusSaved => 'पगाराची स्थिती सेव्ह झाली';

  @override
  String markedUnpaid(String name) {
    return '$name: पुन्हा भरायचे बाकी';
  }

  @override
  String get extraPayments =>
      'महिना मोठा झाल्यामुळे हेही त्यात येतात आणि जोडले जातील:';

  @override
  String monthStartWait(String date) {
    return 'आधीच्या बदलामुळे हा महिना आधीच मोठा झाला आहे. सुरू होण्याचा दिवस तुम्ही $date पासून पुन्हा बदलू शकता.';
  }

  @override
  String get monthStartLaterDays =>
      'या महिन्याच्या नव्या शेवटानंतरच्या दिवसांसाठी आधीच काही सेव्ह केलेले आहे, त्यामुळे सुरू होण्याचा दिवस आता बदलता येणार नाही.';

  @override
  String get next => 'पुढे';

  @override
  String get back => 'मागे';

  @override
  String get skip => 'वगळा';

  @override
  String get done => 'झाले';

  @override
  String get lockTitle => 'पुन्हा स्वागत आहे';

  @override
  String get lockNote => 'या फोनवर नेहमी एन्क्रिप्टेड';

  @override
  String get enterPin => 'तुमचा PIN टाका';

  @override
  String get useBiometrics => 'फिंगरप्रिंट किंवा चेहरा वापरा';

  @override
  String get forgotPin => 'PIN विसरलात?';

  @override
  String get pinWrong => 'चुकीचा PIN';

  @override
  String get unlockReason => 'Spendlight अनलॉक करा';

  @override
  String get lockBrokenTitle => 'तुमचा PIN रीसेट करावा लागेल';

  @override
  String get lockBroken =>
      'फोनला तुमचा PIN वाचता आला नाही. नवीन PIN सेट करण्यासाठी फोनचा स्वतःचा स्क्रीन लॉक वापरा. तुमचा डेटा सुरक्षित आहे.';

  @override
  String get useScreenLock => 'फोनचा स्क्रीन लॉक वापरा';

  @override
  String get resetReason => 'हा फोन तुमचाच आहे हे दाखवा, मग नवीन PIN निवडा';

  @override
  String get noScreenLockTitle => 'PIN रीसेट करता येत नाही';

  @override
  String get noScreenLockBody =>
      'या फोनला स्क्रीन लॉक नाही, त्यामुळे तो तुमचाच आहे हे दाखवण्याचा दुसरा मार्ग नाही. तुम्ही PIN टाकून पाहत राहू शकता किंवा सर्व काही पुसून पुन्हा सुरुवात करू शकता.';

  @override
  String choosePin(int digits) {
    return '$digits अंकी PIN निवडा';
  }

  @override
  String get repeatPin => 'तोच PIN पुन्हा टाका';

  @override
  String get pinsDiffer => 'दोन्ही PIN वेगळे होते. पुन्हा निवडा.';

  @override
  String get pinEasy => 'हा PIN ओळखायला सोपा आहे. दुसरा निवडा.';

  @override
  String get appLock => 'ॲप लॉक';

  @override
  String get lockOff => 'बंद';

  @override
  String get lockOn => 'चालू';

  @override
  String get lockIsOn => 'Spendlight उघडण्यासाठी तुमचा PIN लागतो';

  @override
  String get lockIsOff =>
      'हा फोन ज्याच्याकडे असेल तो कोणीही Spendlight उघडू शकतो';

  @override
  String get lockIntro =>
      'तुमचे पैसे दाखवण्याआधी PIN विचारला जाईल. लॉक असो वा नसो, तुमचा डेटा नेहमी एन्क्रिप्टेड असतो.';

  @override
  String get setPin => 'PIN सेट करा';

  @override
  String get changePin => 'PIN बदला';

  @override
  String get turnOffLock => 'ॲप लॉक बंद करा';

  @override
  String get forgottenNote =>
      'PIN विसरल्यास, या फोनच्या स्वतःच्या स्क्रीन लॉकने तो रीसेट करता येतो.';

  @override
  String get noScreenLockNote =>
      'या फोनला स्क्रीन लॉक नाही. PIN विसरल्यास, सर्व काही पुसून टाकणे हाच आत जाण्याचा एकमेव मार्ग आहे.';

  @override
  String get biometricsToo =>
      'तुमच्या फिंगरप्रिंटने किंवा चेहऱ्यानेही ते उघडेल.';

  @override
  String get biometricsHint => 'PIN सुद्धा नेहमी चालतो';

  @override
  String get lockAfter => 'ॲपमधून बाहेर पडल्यावर कधी लॉक व्हावे';

  @override
  String get lockNow => 'लगेच';

  @override
  String get lockMinute => '1 मिनिट';

  @override
  String get lockFive => '5 मिनिटे';

  @override
  String get confirmTitle => 'पुढे जाण्यासाठी तुमचा PIN टाका';

  @override
  String get hideAmounts => 'रकमा लपवा';

  @override
  String get hideAmountsHint => 'रकमांच्या जागी ठिपके दिसतात';

  @override
  String get categories => 'कॅटेगरी';

  @override
  String get addCategory => 'कॅटेगरी जोडा';

  @override
  String get editCategory => 'कॅटेगरी बदला';

  @override
  String get need => 'गरज';

  @override
  String get want => 'इच्छा';

  @override
  String get icon => 'आयकॉन';

  @override
  String get archive => 'आर्काइव्ह करा';

  @override
  String get unarchive => 'पुन्हा वापरा';

  @override
  String get archived => 'आर्काइव्ह केलेल्या';

  @override
  String get archivedNote =>
      'आर्काइव्ह केलेल्या कॅटेगरीत जुने खर्च तसेच राहतात, पण त्या निवडण्यासाठी दिसत नाहीत.';

  @override
  String get categoriesHint => 'खर्च जोडताना याच क्रमाने दिसतात.';

  @override
  String get lastCategory => 'किमान एक कॅटेगरी वापरात ठेवा.';

  @override
  String get moveUp => 'वर न्या';

  @override
  String get moveDown => 'खाली न्या';

  @override
  String get deleteCategory => 'कॅटेगरी हटवा';

  @override
  String deleteNamed(String name) {
    return 'हटवायचे का: $name?';
  }

  @override
  String get erase => 'सर्व काही पुसून टाका';

  @override
  String get eraseHint => 'या फोनवरील सर्व डेटा काढून टाकते';

  @override
  String get eraseBody =>
      'यामुळे या फोनवरील प्रत्येक रक्कम, प्रत्येक खर्च, सर्व सेटिंग्ज आणि तुमचा PIN पुसला जाईल. हे पूर्ववत करता येणार नाही.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'काय राहील';

  @override
  String get eraseFailed => 'सर्व काही पुसता आले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get welcomeTitle => 'किती शिल्लक आहे ते जाणून घ्या';

  @override
  String get welcomeBody => 'तुमचा पगार, बिले आणि ध्येये एकाच ठिकाणी';

  @override
  String get welcomeNote => 'जाहिराती नाहीत, ट्रॅकिंग नाही';

  @override
  String get setupSalaryTitle => 'दर महिन्याला हातात किती पैसे येतात?';

  @override
  String get setupSalaryBody => 'अंदाजे रक्कम चालेल.';

  @override
  String get setupBillsTitle => 'दर महिन्याला तुम्ही काय काय भरता?';

  @override
  String get setupBillsBody => 'जे लागू असेल त्यावर टॅप करा आणि रक्कम टाका.';

  @override
  String get setupStart => 'सुरू करा';

  @override
  String get notNow => 'आता नको';

  @override
  String get billRent => 'भाडे';

  @override
  String get billHomeLoan => 'गृहकर्ज EMI';

  @override
  String get billElectricity => 'वीज';

  @override
  String get billWater => 'पाणी';

  @override
  String get billInternet => 'इंटरनेट';

  @override
  String get billPhone => 'फोन';

  @override
  String get billInsurance => 'विमा';

  @override
  String get billSchool => 'शाळेची फी';

  @override
  String get billFamily => 'घरी पाठवलेले पैसे';

  @override
  String get billLoan => 'कर्ज किंवा EMI';

  @override
  String get billSubscriptions => 'सबस्क्रिप्शन';

  @override
  String get billHelp => 'घरकामाची मदत';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आणखी $count प्रयत्न, मग थोडे थांबावे लागेल',
      one: 'आणखी 1 प्रयत्न, मग थोडे थांबावे लागेल',
      zero: 'आणखी $count प्रयत्न, मग थोडे थांबावे लागेल',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'खूप वेळा प्रयत्न झाले. $time थांबा.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$total पैकी $typed अंक टाकले';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च यात आहेत. ते इथे हलवा:',
      one: '1 खर्च यात आहे. तो इथे हलवा:',
      zero: '$count खर्च यात आहेत. ते इथे हलवा:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'नक्की करण्यासाठी $word टाइप करा';
  }

  @override
  String setupStep(int step, int total) {
    return '$total पैकी पायरी $step';
  }

  @override
  String leftSoFar(String amount) {
    return 'आतापर्यंत खर्चासाठी $amount शिल्लक';
  }

  @override
  String get setupLeft => 'आतापर्यंत खर्चासाठी शिल्लक';

  @override
  String get setupOver => 'तुमच्या पगारापेक्षा जास्त';

  @override
  String setupBillAmount(String name) {
    return 'रक्कम: $name';
  }

  @override
  String get categoryCash => 'रोख';

  @override
  String get categoryCardBill => 'कार्डचे बिल';

  @override
  String get notSorted => 'ठरलेले नाही';

  @override
  String get moneyBack => 'पैसे परत मिळाले';

  @override
  String get moneyBackHint =>
      'रिफंडसाठी, किंवा मित्राने त्याचा वाटा दिला तर. यामुळे तुमचा खर्च कमी होतो आणि ते कधीही उत्पन्न म्हणून धरले जात नाही.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'या खर्चासाठी $amount पेक्षा जास्त परत येऊ शकत नाहीत.';
  }

  @override
  String cameBack(String amount) {
    return '$amount परत आले';
  }

  @override
  String get expenseTooSmall =>
      'या खर्चासाठी यापेक्षा जास्त पैसे आधीच परत आले आहेत.';

  @override
  String get deletedWithBack => 'खर्च आणि त्याचे परत मिळालेले पैसे हटवले';

  @override
  String get cardTitle => 'यातील किती आधीच नोंदवले आहे?';

  @override
  String get cardBody =>
      'खरेदी करतानाच नोंदवलेले खर्च आधीच धरलेले आहेत. फक्त उरलेली रक्कम जोडली जाईल.';

  @override
  String get cardLogged => 'आधीच नोंदवलेले';

  @override
  String get cardNothing =>
      'जोडण्यासाठी काही नाही, कारण सर्व आधीच नोंदवलेले आहे';

  @override
  String cashSaved(String amount) {
    return 'रोख $amount सेव्ह झाले. या पैशांतून जे खरेदी कराल ते वेगळे नोंदवू नका.';
  }

  @override
  String get balanceTitle => 'आता तुमच्याकडे किती पैसे आहेत?';

  @override
  String get balanceBody =>
      'बँक खाते आणि रोख मोजा, बचत सोडून. “रोख” मध्ये नोंदवलेले पैसे मोजू नका. कार्डवर जे देणे आहे ते वजा करा, पण कार्डचे बिल इथे तुमच्या बिलांमध्ये असेल तर करू नका.';

  @override
  String get balanceSalary => 'माझा पगार आला आहे';

  @override
  String get balanceBills => 'यातील काही भरले आहे का?';

  @override
  String get balanceInHand => 'तुमच्याकडे असलेले पैसे';

  @override
  String balanceMissing(String amount) {
    return '$amount कमी आहेत. ते तुम्ही न नोंदवलेला खर्च म्हणून धरले जातील.';
  }

  @override
  String balanceExtra(String amount) {
    return 'अपेक्षेपेक्षा $amount जास्त आहेत. ते उत्पन्न म्हणून नाही, तर दुरुस्ती म्हणून जोडले जातील.';
  }

  @override
  String get balanceExact => 'हिशोब अगदी बरोबर जुळतो.';

  @override
  String get balanceSaved => 'बॅलन्स तपासला';

  @override
  String get balanceRemove => 'बॅलन्स तपासणी काढून टाका';

  @override
  String get balanceRemoved => 'बॅलन्स तपासणी काढून टाकली';

  @override
  String get balanceDecideFirst =>
      'आधी याबद्दल ठरवा, कारण हा तुमच्याकडे असलेल्या पैशांचा भाग आहे.';

  @override
  String get balanceOffer => 'काही नोंदी राहिल्या का?';

  @override
  String get balanceOfferBody =>
      'आता तुमच्याकडे किती आहेत ते टाका, बाकीचा हिशोब ॲप करेल.';

  @override
  String get dismiss => 'आता नको';

  @override
  String get checkBalance => 'तुमच्याकडील पैशांशी जुळवा';

  @override
  String get lineUntracked => 'तुम्ही न नोंदवलेला खर्च';

  @override
  String get lineAdjustment => 'बॅलन्स तपासणीतून दुरुस्ती';

  @override
  String paidWhenTitle(String name) {
    return '$name: कधी भरले?';
  }

  @override
  String paidWhenBody(String date) {
    return 'तुम्ही $date रोजी बॅलन्स तपासला होता. त्याआधी भरले असेल, तर ते पैसे आधीच धरलेले आहेत.';
  }

  @override
  String get paidBefore => 'तपासणीच्या आधी';

  @override
  String get paidAfter => 'तपासणीनंतर';

  @override
  String get files => 'बॅकअप आणि फाइल्स';

  @override
  String get filesHint => 'सेव्ह, रिस्टोअर, इम्पोर्ट आणि एक्सपोर्ट';

  @override
  String get fileSaved => 'फाइल सेव्ह झाली';

  @override
  String get fileFailed => 'ते झाले नाही. काहीही बदललेले नाही.';

  @override
  String get backupFile => 'बॅकअप फाइल';

  @override
  String get backupFileBody =>
      'यात सर्व काही असते, तुम्ही निवडलेल्या पासवर्डने एन्क्रिप्ट केलेले. ती कुठेही ठेवू शकता.';

  @override
  String get backupSave => 'बॅकअप फाइल सेव्ह करा';

  @override
  String get backupOpen => 'फाइल तपासा किंवा रिस्टोअर करा';

  @override
  String get backupRestore => 'बॅकअप रिस्टोअर करा';

  @override
  String get backupSaved =>
      'बॅकअप सेव्ह झाला. तो नक्की उघडतो ना ते पाहण्यासाठी “फाइल तपासा किंवा रिस्टोअर करा” वापरा.';

  @override
  String get backupPasswordBody =>
      'या फाइलसाठी पासवर्ड निवडा. तो कोणीही परत मिळवून देऊ शकत नाही, त्यामुळे पासवर्ड नसेल, तर बॅकअप कायमचा गमवाल.';

  @override
  String get password => 'पासवर्ड';

  @override
  String get passwordHint => 'एकमेकांशी संबंध नसलेले अनेक शब्द सर्वात चांगले';

  @override
  String get passwordRepeat => 'पासवर्ड पुन्हा एकदा';

  @override
  String get passwordDiffers => 'दोन्ही पासवर्ड वेगळे आहेत';

  @override
  String get passwordShow => 'पासवर्ड दाखवा';

  @override
  String get passwordHide => 'पासवर्ड लपवा';

  @override
  String get encrypting => 'एन्क्रिप्ट होत आहे…';

  @override
  String get opening => 'उघडत आहे…';

  @override
  String get restore => 'रिस्टोअर करा';

  @override
  String get restorePick => 'फाइल निवडा';

  @override
  String get restorePickOther => 'दुसरी फाइल निवडा';

  @override
  String get restorePickBody =>
      'Spendlight ने बनवलेली बॅकअप फाइल निवडा. काहीही बदलण्याआधी त्यात काय आहे ते तुम्हाला दिसेल.';

  @override
  String get restoreLookFirst =>
      'काहीही बदलण्याआधी त्यात काय आहे ते तुम्हाला दिसेल.';

  @override
  String get restoreStepFile => 'बॅकअप फाइल';

  @override
  String get restoreStepPassword => 'तिचा पासवर्ड';

  @override
  String get restoreStepLook => 'त्यात काय आहे ते पाहा';

  @override
  String get restoreOpen => 'उघडा';

  @override
  String get restoreWrongPassword =>
      'या पासवर्डने ही फाइल उघडत नाही. पासवर्ड बरोबर असल्याची खात्री असेल, तर फाइल खराब झाली आहे.';

  @override
  String get restoreNewer =>
      'हा बॅकअप Spendlight च्या नवीन व्हर्जनने बनवला आहे. आधी ॲप अपडेट करा.';

  @override
  String get restoreNotOurs => 'हा Spendlight चा पूर्ण बॅकअप नाही.';

  @override
  String get restoreFailed =>
      'बॅकअप रिस्टोअर होऊ शकला नाही. काहीही बदललेले नाही.';

  @override
  String get restoreFound => 'या बॅकअपमध्ये';

  @override
  String get restoreHere => 'आता या फोनवर';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कर्जे',
      one: '1 कर्ज',
      zero: '$count कर्जे',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“उसने दिले-घेतले” मध्ये $count जण',
      one: '“उसने दिले-घेतले” मध्ये 1 जण',
      zero: '“उसने दिले-घेतले” मध्ये $count जण',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्यक्रम',
      one: '1 कार्यक्रम',
      zero: '$count कार्यक्रम',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'रिस्टोअर केल्यावर या फोनवर जे आहे त्याच्या जागी बॅकअपमधील डेटा येईल. 30 दिवसांपर्यंत तुम्ही हे पूर्ववत करू शकता.';

  @override
  String get restoreDone => 'बॅकअप रिस्टोअर झाला';

  @override
  String get restoreUndo => 'रिस्टोअर पूर्ववत करा';

  @override
  String get restoreUndoBody =>
      'यामुळे या फोनवर आधी जे होते ते परत येईल. रिस्टोअर केल्यानंतर टाकलेले सर्व काही नष्ट होईल.';

  @override
  String get restoreUndone => 'रिस्टोअर पूर्ववत केले';

  @override
  String get csv => 'स्प्रेडशीट फाइल (CSV)';

  @override
  String get csvBody =>
      'इतर प्रोग्राममध्ये वापरण्यासाठी. यात तुमचे महिने, बिले, व्यवहार, ध्येये, कर्जे, कार्यक्रम आणि उसने दिलेले-घेतलेले पैसे असतात, पण लिमिट, थीम किंवा तुम्ही न वापरलेल्या कॅटेगरी नसतात.';

  @override
  String get csvExport => 'CSV म्हणून एक्सपोर्ट करा';

  @override
  String get csvImport => 'CSV फाइल इम्पोर्ट करा';

  @override
  String get csvWarning =>
      'ही फाइल एन्क्रिप्टेड नाही. ती ज्याला मिळेल तो कोणीही ती वाचू शकतो.';

  @override
  String get importPickBody =>
      'Spendlight, बँक किंवा दुसऱ्या ॲपमधून एक्सपोर्ट केलेली फाइल निवडा.';

  @override
  String get importStepFile => 'फाइल';

  @override
  String get importStepColumns => 'तिच्या कॉलमचा अर्थ';

  @override
  String get importStepCheck => 'तपासा, मग इम्पोर्ट करा';

  @override
  String get importNew => 'इम्पोर्ट होतील';

  @override
  String get importHere => 'आधीच इथे आहेत';

  @override
  String get importBad => 'वाचता आले नाहीत';

  @override
  String get importFirst => 'सुरुवातीचे व्यवहार';

  @override
  String get importNow => 'इम्पोर्ट करा';

  @override
  String get importOwn =>
      'ही फाइल Spendlight मधून एक्सपोर्ट केलेली आहे. जे आधीच इथे आहे ते तसेच राहील.';

  @override
  String get importColumns => 'कोणत्या कॉलमचा काय अर्थ आहे?';

  @override
  String get importNone => 'या फाइलमध्ये नाही';

  @override
  String get importDate => 'तारीख';

  @override
  String get importOrder => 'तारखा अशा लिहिलेल्या आहेत';

  @override
  String get importDayFirst => 'दिवस, महिना, वर्ष';

  @override
  String get importMonthFirst => 'महिना, दिवस, वर्ष';

  @override
  String get importYearFirst => 'वर्ष, महिना, दिवस';

  @override
  String get importSpent => 'खर्च केलेले पैसे असे लिहिलेले आहेत';

  @override
  String get importNegative => 'मायनसमध्ये';

  @override
  String get importPositive => 'प्लसमध्ये';

  @override
  String get importAll => 'या फाइलमधील सर्व काही';

  @override
  String get importDecimal => 'रकमा अशा लिहिलेल्या आहेत';

  @override
  String get importHeader => 'पहिल्या ओळीत कॉलमची नावे आहेत';

  @override
  String get importNeeds => 'पुढे जाण्यासाठी तारीख आणि रक्कम यांचे कॉलम निवडा.';

  @override
  String get importUnreadable => 'ही फाइल CSV फाइल म्हणून वाचता आली नाही.';

  @override
  String get importTooLarge => 'ही फाइल खूप मोठी आहे.';

  @override
  String get importBrokenOff =>
      'इम्पोर्ट मध्येच थांबले आणि काहीही जोडले गेले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get importOtherMonths =>
      'या फाइलमध्ये महिने इथल्यापेक्षा वेगळ्या दिवशी सुरू होतात. आधी सुरू होण्याचा तोच दिवस निवडा, किंवा त्याऐवजी बॅकअप फाइल रिस्टोअर करा.';

  @override
  String restoreSaved(String date) {
    return 'सेव्ह केले: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months महिने',
      one: '1 महिना',
      zero: '$months महिने',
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
    return '$valid इम्पोर्ट होतील, $duplicates आधीच इथे आहेत, $rejected वाचता आले नाहीत';
  }

  @override
  String importBadDate(int line) {
    return 'ओळ $line: तारीख वाचता आली नाही';
  }

  @override
  String importBadAmount(int line) {
    return 'ओळ $line: रक्कम वाचता आली नाही';
  }

  @override
  String importNoAmount(int line) {
    return 'ओळ $line: या कॉलममध्ये रक्कम नाही';
  }

  @override
  String importMoreRejected(int count) {
    return 'आणि आणखी $count';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count व्यवहार इम्पोर्ट करा',
      one: '1 व्यवहार इम्पोर्ट करा',
      zero: 'इम्पोर्ट करण्यासाठी काही नाही',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count व्यवहार इम्पोर्ट झाले',
      one: '1 व्यवहार इम्पोर्ट झाला',
      zero: '$count व्यवहार इम्पोर्ट झाले',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$added जोडले, $skipped आधीच इथे होते';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'ही फाइल $currency या चलनात आहे. इथे वेगळे चलन वापरले जाते.';
  }

  @override
  String importBadLine(int line) {
    return 'या फाइलची ओळ $line वाचता आली नाही. काहीही इम्पोर्ट झाले नाही.';
  }

  @override
  String balanceBillsBefore(String month) {
    return 'आणि $month मधील ही?';
  }

  @override
  String get balanceFinished =>
      'हा महिना संपला आहे, त्यामुळे त्याचा बॅलन्स आता तपासता येणार नाही.';

  @override
  String get salaryWhenTitle => 'तुमचा पगार कधी आला?';

  @override
  String salaryWhenBody(String date) {
    return 'तुम्ही $date रोजी बॅलन्स तपासला होता. तेव्हा पैसे आलेले असतील, तर ते आधीच धरलेले आहेत.';
  }

  @override
  String get arrivedBefore => 'तपासणीच्या आधी';

  @override
  String get arrivedAfter => 'तपासणीनंतर';

  @override
  String get spentWhenTitle => 'हा खर्च बॅलन्स तपासण्याच्या आधीचा आहे का?';

  @override
  String get spentWhenBody =>
      'तपासताना काही पैसे कमी होते. हा खर्च त्यातलाच असेल, तर तो आधीच धरलेला आहे.';

  @override
  String get gaveWhenTitle =>
      'हे पैसे तुम्ही बॅलन्स तपासण्याच्या आधी दिले होते का?';

  @override
  String get movedWhenTitle =>
      'हे पैसे तुम्ही बॅलन्स तपासण्याच्या आधी हलवले होते का?';

  @override
  String get cameWhenTitle => 'हे पैसे बॅलन्स तपासण्याच्या आधी आले होते का?';

  @override
  String get cameWhenBody =>
      'तपासताना अपेक्षेपेक्षा जास्त पैसे होते. हे पैसे त्यातलेच असतील, तर ते आधीच धरलेले आहेत.';

  @override
  String get spentBefore => 'हो, आधीचा';

  @override
  String get spentAfter => 'नाही, नंतरचा';

  @override
  String get cardBillHint =>
      'खरेदी करताना जे नोंदवत नाही तेवढेच टाका. नोंदवलेली खरेदी आधीच धरलेली आहे.';

  @override
  String get undoFailed => 'ते पूर्ववत करता आले नाही.';

  @override
  String get goalNeed => 'गरज';

  @override
  String get goalWant => 'इच्छा';

  @override
  String get goalGift => 'भेटवस्तू';

  @override
  String get goalTrip => 'सहल';

  @override
  String get goalEmergency => 'इमर्जन्सी फंड';

  @override
  String get goalYearly => 'वार्षिक खर्च';

  @override
  String get goalFinished => 'पूर्ण झाले';

  @override
  String get goalPaused => 'थांबवले';

  @override
  String get goalReached => 'पूर्ण रक्कम जमली';

  @override
  String get goalReachedHow => 'खर्च करताना “ध्येयातून द्या” निवडा.';

  @override
  String get goalNoPlan => 'अजून तारीख किंवा महिन्याची रक्कम नाही';

  @override
  String goalNoMoney(String amount) {
    return 'महिन्याला $amount लागतील, पण यासाठी अजून पैसे ठरवलेले नाहीत';
  }

  @override
  String goalReadyIn(String month) {
    return '$month मध्ये तयार';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month मध्ये तयार होईल, पण तुम्हाला $date पर्यंत हवे आहे';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month मध्ये तयार, पण उशिरा';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$total पैकी $amount';
  }

  @override
  String goalShare(String amount) {
    return 'या महिन्यात $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'या महिन्यात $amount, पण $needed लागतील';
  }

  @override
  String get goalAdd => 'ध्येय जोडा';

  @override
  String get goalEdit => 'ध्येय बदला';

  @override
  String get moveTop => 'सर्वात वर न्या';

  @override
  String get moveBottom => 'सर्वात खाली न्या';

  @override
  String get goalsReordered => 'क्रम बदलला';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पूर्ण झालेली $count ध्येये',
      one: 'पूर्ण झालेले 1 ध्येय',
      zero: 'पूर्ण झालेली $count ध्येये',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'महिन्याची रक्कम इथपर्यंतच पुरते: $name';
  }

  @override
  String get goalsEmpty => 'तुम्ही कशासाठी बचत करत आहात?';

  @override
  String get goalsEmptyBody =>
      'सहल, भेटवस्तू किंवा अडीअडचणीची वेळ. सर्वात महत्त्वाचे ध्येय सर्वात वर ठेवा, महिन्याची रक्कम त्याच क्रमाने वाटली जाईल.';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month मध्ये खर्चासाठी $amount उरतील';
  }

  @override
  String goalsAllSet(String amount) {
    return 'या महिन्यात $amount बाजूला ठेवले';
  }

  @override
  String get goalThisMonth => 'या महिन्यात';

  @override
  String get goalThisMonthDone => 'बाजूला ठेवले';

  @override
  String goalNeedsNow(String amount) {
    return '$amount लागतील';
  }

  @override
  String get goalsTitle => 'ध्येये';

  @override
  String get goalsAmountNone =>
      'दर महिन्याला ध्येयांसाठी किती ठेवायचे ते निवडा.';

  @override
  String get goalsAmountChoose => 'रक्कम निवडा';

  @override
  String get goalsAmountTitle => 'दर महिन्याला ध्येयांसाठी';

  @override
  String get goalsAmountBody =>
      'हा फक्त प्लॅन आहे. तुम्ही सांगाल तेव्हाच पैसे बाजूला ठेवले असे धरले जाईल.';

  @override
  String get goalsAmountLabel => 'महिन्याची रक्कम';

  @override
  String get paceGentle => 'सावकाश';

  @override
  String get paceSteady => 'मध्यम';

  @override
  String get paceStrong => 'वेगाने';

  @override
  String get paceNote => 'बिले भरल्यावर उरलेल्या पैशांपैकी 10%, 20% किंवा 35%.';

  @override
  String setAsideAmount(String amount) {
    return '$amount बाजूला ठेवा';
  }

  @override
  String get setAsideTitle => 'ध्येयांसाठी बाजूला ठेवा';

  @override
  String goalsWaiting(String amount) {
    return 'ध्येयांसाठी $amount बाजूला ठेवा';
  }

  @override
  String get occasionsTitle => 'सण आणि कार्यक्रम';

  @override
  String get occasionAdd => 'कार्यक्रम जोडा';

  @override
  String get occasionEdit => 'कार्यक्रम बदला';

  @override
  String get occasionsEmpty => 'सण किंवा लग्नाचा प्लॅन करा';

  @override
  String get occasionsEmptyBody => 'एकच बजेट आणि त्याची स्वतःची खर्चाची यादी.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पूर्ण झालेले $count कार्यक्रम',
      one: 'पूर्ण झालेला 1 कार्यक्रम',
      zero: 'पूर्ण झालेले $count कार्यक्रम',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'हा कार्यक्रम आता इथे नाही.';

  @override
  String get occasionDiwali => 'दिवाळी';

  @override
  String get occasionEid => 'ईद';

  @override
  String get occasionChristmas => 'ख्रिसमस';

  @override
  String get occasionDurgaPuja => 'दुर्गा पूजा';

  @override
  String get occasionOnam => 'ओणम';

  @override
  String get occasionPongal => 'पोंगल';

  @override
  String get occasionWedding => 'लग्न';

  @override
  String get occasionHousewarming => 'गृहप्रवेश';

  @override
  String get occasionBirthday => 'वाढदिवस';

  @override
  String get occasionTrip => 'सहल';

  @override
  String get occasionOther => 'दुसरे काही';

  @override
  String get occasionWhat => 'कोणता कार्यक्रम आहे?';

  @override
  String get occasionBudget => 'बजेट';

  @override
  String get occasionBudgetHidden =>
      'रकमा लपवलेल्या असताना मागच्या वेळचे बजेट सोबत येत नाही.';

  @override
  String get occasionStart => 'पहिला दिवस';

  @override
  String get occasionStartMissing => 'कार्यक्रम सुरू होण्याचा दिवस निवडा.';

  @override
  String get occasionEnd => 'शेवटचा दिवस';

  @override
  String get occasionCostsPick => 'सुरुवातीच्या खर्चाच्या बाबी';

  @override
  String get occasionCostsPickHint =>
      'नको असलेल्या बाबीवर टॅप करा. तुमच्या स्वतःच्या बाबी आणि रकमा नंतरही जोडू शकता.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मागच्या वेळी ठरवल्याप्रमाणे $count बाबी सोबत येतील.',
      one: 'मागच्या वेळी ठरवल्याप्रमाणे 1 बाब सोबत येईल.',
      zero: 'मागच्या वेळी ठरवल्याप्रमाणे $count बाबी सोबत येतील.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'नाव तेच ठेवा, म्हणजे प्रत्यक्षात किती दिले ते त्यांच्या शेजारी दिसेल.';

  @override
  String get occasionDateMoves =>
      'अनेक सण दरवर्षी वेगळ्या तारखेला येतात, त्यामुळे तारीख तपासा.';

  @override
  String get occasionOnlyGroups =>
      'हे फक्त तुमचे खर्च एकत्र दाखवते. या महिन्यात किती शिल्लक आहे ते यामुळे कधीच बदलत नाही.';

  @override
  String get costClothes => 'कपडे';

  @override
  String get costSweets => 'मिठाई आणि फराळ';

  @override
  String get costGifts => 'भेटवस्तू';

  @override
  String get costLights => 'दिवे आणि सजावट';

  @override
  String get costDecorations => 'सजावट';

  @override
  String get costFlowers => 'फुले';

  @override
  String get costPujaItems => 'पूजेचे साहित्य';

  @override
  String get costCrackers => 'फटाके';

  @override
  String get costCleaning => 'साफसफाई आणि रंगकाम';

  @override
  String get costHelpers => 'घरकामगारांसाठी भेट';

  @override
  String get costTravel => 'प्रवास';

  @override
  String get costFeast => 'सणाचे जेवण';

  @override
  String get costEidi => 'ईदी';

  @override
  String get costCharity => 'दानधर्म';

  @override
  String get costTree => 'ख्रिसमस ट्री आणि सजावट';

  @override
  String get costCake => 'केक';

  @override
  String get costPandal => 'पूजेची वर्गणी';

  @override
  String get costEatingOut => 'बाहेरचे खाणे';

  @override
  String get costPotAndRice => 'मडके, तांदूळ आणि ऊस';

  @override
  String get costHall => 'हॉल';

  @override
  String get costCatering => 'जेवण आणि केटरिंग';

  @override
  String get costJewellery => 'दागिने';

  @override
  String get costPhotos => 'फोटो आणि व्हिडिओ';

  @override
  String get costInvitations => 'निमंत्रण पत्रिका';

  @override
  String get costPriest => 'गुरुजी आणि विधी';

  @override
  String get costMusic => 'संगीत';

  @override
  String get costMakeUp => 'मेकअप आणि मेंदी';

  @override
  String get costGuestStay => 'पाहुण्यांची राहण्याची आणि प्रवासाची सोय';

  @override
  String get costReturnGifts => 'रिटर्न गिफ्ट';

  @override
  String get costFurniture => 'नवीन घरासाठी वस्तू';

  @override
  String get costTickets => 'तिकिटे';

  @override
  String get costStay => 'हॉटेल किंवा मुक्काम';

  @override
  String get costLocalTravel => 'तिथला प्रवास';

  @override
  String get costSights => 'फिरणे आणि पाहणे';

  @override
  String get costSouvenirs => 'शॉपिंग आणि आठवणीच्या वस्तू';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस बाकी',
      one: 'उद्या',
      zero: '$count दिवस बाकी',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return '$count पैकी दिवस $day';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवसांपूर्वी संपला',
      one: 'काल संपला',
      zero: '$count दिवसांपूर्वी संपला',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'आतापर्यंत खर्च';

  @override
  String get occasionSpentAll => 'एकूण खर्च';

  @override
  String occasionOfBudget(String amount) {
    return '$amount बजेटपैकी';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'ठरवलेल्या $amount पैकी';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$total पैकी $amount खर्च';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount खर्च';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'बाकीचा खर्च ठरवल्याप्रमाणे झाला, तर बजेटमधील $amount उरतील.';
  }

  @override
  String get occasionWillFit =>
      'बाकीचा खर्च ठरवल्याप्रमाणे झाला, तर तो बजेटमध्ये अगदी बरोबर बसेल.';

  @override
  String occasionWillOver(String amount) {
    return 'बाकीचा खर्च ठरवल्याप्रमाणे झाला, तर तो बजेटपेक्षा $amount जास्त होईल.';
  }

  @override
  String occasionSpare(String amount) {
    return 'बजेटमधील $amount अजून शिल्लक';
  }

  @override
  String occasionIsOver(String amount) {
    return 'बजेटपेक्षा $amount जास्त';
  }

  @override
  String occasionUnder(String amount) {
    return 'बजेटपेक्षा $amount कमी';
  }

  @override
  String get occasionExact => 'अगदी बजेटइतकेच';

  @override
  String get occasionPlanned => 'एकूण ठरवलेले';

  @override
  String get occasionStillOpen => 'अजून बाकी';

  @override
  String get occasionElsewhere => 'इतर खर्च';

  @override
  String get occasionElsewhereHint => 'वरील कोणत्याही बाबीसाठी नाही';

  @override
  String get occasionCosts => 'खर्चाच्या बाबी';

  @override
  String get occasionCostAdd => 'बाब जोडा';

  @override
  String get occasionCostNew => 'नवीन बाब';

  @override
  String get occasionCostEdit => 'बाब बदला';

  @override
  String get occasionCostsNone =>
      'काय काय लागेल त्याची यादी करा, उदा. कपडे किंवा जेवण. रकमा नंतर टाकल्या तरी चालतील.';

  @override
  String occasionCostSettle(String name) {
    return '$name: आणखी काही द्यायचे नाही';
  }

  @override
  String occasionCostSpend(String name) {
    return 'यासाठी खर्च जोडा: $name';
  }

  @override
  String get occasionCostPlan => 'ठरवलेले';

  @override
  String get occasionCostNoAmount => 'अजून रक्कम नाही';

  @override
  String occasionCostOpen(String amount) {
    return 'अजून $amount बाकी';
  }

  @override
  String occasionCostOver(String amount) {
    return 'ठरवल्यापेक्षा $amount जास्त';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'ठरवल्यापेक्षा $amount कमी';
  }

  @override
  String get occasionCostExact => 'ठरवल्याप्रमाणे';

  @override
  String get occasionCostPaid => 'दिले';

  @override
  String get occasionCostNothing => 'काही दिलेले नाही';

  @override
  String occasionCostLast(String amount) {
    return 'मागच्या वेळी $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'मागच्या वेळी यासाठी तुम्ही $amount दिले होते.';
  }

  @override
  String get occasionCostUseLast => 'तेवढेच ठरवा';

  @override
  String occasionCostSoFar(String amount) {
    return 'आतापर्यंत दिले: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: पूर्ण झाले';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: पुन्हा बाकी';
  }

  @override
  String occasionCostDeleted(String name) {
    return '$name: काढून टाकले. यासाठी दिलेले पैसे इथे अजूनही धरले जातात.';
  }

  @override
  String occasionCostRemoved(String name) {
    return '$name: काढून टाकले';
  }

  @override
  String get occasionExpenses => 'खर्च';

  @override
  String get occasionExpensesNone => 'अजून खर्च नाही';

  @override
  String get occasionExpensesNoneBody =>
      'इथून जोडलेले खर्च या यादीत दिसतात आणि त्यांच्या बाबीत धरले जातात.';

  @override
  String get occasionPick => 'आधीचे निवडा';

  @override
  String get occasionPickTitle => 'खर्च निवडा';

  @override
  String get occasionPickFor => 'ते कशासाठी होते?';

  @override
  String get occasionPickHint => 'नोट, कॅटेगरी किंवा रक्कम शोधू शकता.';

  @override
  String get occasionPickNone =>
      'सर्व खर्च आधीच एखाद्या कार्यक्रमात आहेत, किंवा अजून एकही खर्च नाही.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोडा',
      one: '1 खर्च जोडा',
      zero: 'खर्च निवडा',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोडले',
      one: '1 खर्च जोडला',
      zero: '$count खर्च जोडले',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'पूर्ण कार्यक्रम';

  @override
  String get occasionSaving => 'बचत';

  @override
  String get occasionSave => 'यासाठी बचत करा';

  @override
  String get occasionSaveBody =>
      'ध्येयात दर महिन्याला थोडे पैसे जमा होतात आणि त्यातून हे खर्च करता येतात.';

  @override
  String get occasionGoalNew => 'नवीन ध्येय बनवा';

  @override
  String get occasionGoalNone => 'ध्येय नाही';

  @override
  String get occasionGoalChange => 'दुसरे ध्येय निवडा';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$goal” मधील बचत आता यासाठी आहे: $name';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'आता कोणत्याही ध्येयात यासाठी बचत होत नाही: $name';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return 'या ध्येयात अजून $amount आहेत: $name. त्यांचे काय करायचे ते तुम्ही त्याच्या पेजवर ठरवा.';
  }

  @override
  String occasionOver(String name) {
    return '$name: कार्यक्रम संपला का?';
  }

  @override
  String get occasionOverBody =>
      'शेवटी एकूण किती खर्च झाला ते पाहण्यासाठी तो पूर्ण करा.';

  @override
  String get occasionFinish => 'हा कार्यक्रम पूर्ण करा';

  @override
  String get occasionFinishShort => 'पूर्ण करा';

  @override
  String occasionFinishTitle(String name) {
    return 'पूर्ण करा: $name';
  }

  @override
  String get occasionFinishBody =>
      'तो पाहण्यासाठी इथेच राहील आणि पुढच्या वेळच्या प्लॅनसाठी उपयोगी पडेल.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बाबी अजून पूर्ण झालेल्या नाहीत.',
      one: '1 बाब अजून पूर्ण झालेली नाही.',
      zero: '$count बाबी अजून पूर्ण झालेल्या नाहीत.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'सर्वात जास्त खर्च यावर झाला';

  @override
  String occasionDone(String name) {
    return '$name: पूर्ण झाला';
  }

  @override
  String get occasionReopen => 'पुन्हा सुरू करा';

  @override
  String occasionReopened(String name) {
    return '$name: पुन्हा सुरू';
  }

  @override
  String get occasionNext => 'पुढच्या वेळचा प्लॅन करा';

  @override
  String get occasionDelete => 'हा कार्यक्रम काढून टाका';

  @override
  String occasionDeleted(String name) {
    return '$name: काढून टाकले. त्याचे खर्च अजूनही तसेच आहेत.';
  }

  @override
  String occasionForOne(String name) {
    return 'यासाठी आहे का: $name?';
  }

  @override
  String get occasionForAny => 'एखाद्या कार्यक्रमासाठी?';

  @override
  String occasionFor(String name) {
    return 'यासाठी: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'यासाठी: $name, $cost';
  }

  @override
  String get occasionAsk => 'हे कशासाठी आहे?';

  @override
  String get occasionNotFor => 'कार्यक्रमासाठी नाही';

  @override
  String get goalCover => 'हे ध्येयाच्या पैशांतून द्या';

  @override
  String get goalTarget => 'तुम्हाला किती लागतील?';

  @override
  String get goalOpening => 'आधीच साठवलेले, असतील तर';

  @override
  String get goalPace => 'बचत कशी करायची आहे?';

  @override
  String get goalByDate => 'ठरावीक तारखेपर्यंत';

  @override
  String get goalDate => 'कधीपर्यंत हवे';

  @override
  String get goalByMonth => 'दर महिन्याला';

  @override
  String get goalLater => 'नंतर';

  @override
  String get goalMonthly => 'महिन्याची रक्कम';

  @override
  String get goalRepeat => 'पुन्हा येते';

  @override
  String everyMonths(int count) {
    return 'दर $count महिन्यांनी';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'म्हणजे महिन्याला $amount, $month मध्ये तयार.';
  }

  @override
  String get goalNoBank =>
      'Spendlight फक्त हिशोब ठेवते. ते पैसे कुठेही पाठवत नाही.';

  @override
  String get goalInIt => 'आता या ध्येयात';

  @override
  String goalHolds(String amount) {
    return 'आता त्यात $amount आहेत';
  }

  @override
  String get goalSoFar => 'आतापर्यंत बाजूला ठेवलेले';

  @override
  String goalOf(String amount) {
    return '$amount पैकी';
  }

  @override
  String get goalAMonth => 'महिन्याला';

  @override
  String get goalLess => 'दर महिन्याला कमी';

  @override
  String get goalMore => 'दर महिन्याला जास्त';

  @override
  String goalPaceSaved(String amount) {
    return 'आता महिन्याला $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'तुम्हाला $date पर्यंत हवे आहे';
  }

  @override
  String goalGets(String amount) {
    return 'याला या महिन्यात $amount मिळतील';
  }

  @override
  String get goalPausedBody => 'यासाठी पैसे ठरवलेले नाहीत.';

  @override
  String get goalSpentOn => 'यावर झालेला खर्च';

  @override
  String get goalKept => 'बिलासाठी ठेवलेले';

  @override
  String get goalNext => 'पुढच्या वेळचा प्लॅन करा';

  @override
  String goalNextFor(String date) {
    return 'नवीन ध्येय, $date पर्यंत तयार';
  }

  @override
  String get goalAddMoney => 'पैसे टाका';

  @override
  String get goalTakeOut => 'पैसे काढा';

  @override
  String get goalTakeOutShort => 'काढा';

  @override
  String get goalPause => 'हे ध्येय थांबवा';

  @override
  String get goalResume => 'हे ध्येय पुन्हा सुरू करा';

  @override
  String get goalEnd => 'हे ध्येय संपवा';

  @override
  String goalEnded(String name) {
    return '$name: संपवले';
  }

  @override
  String get goalHistory => 'आतापर्यंतचा हिशोब';

  @override
  String get goalChartNow => 'आता';

  @override
  String get goalSetAside => 'बाजूला ठेवले';

  @override
  String takeOutAmount(String amount) {
    return '$amount काढा';
  }

  @override
  String saveAmount(String amount) {
    return '$amount सेव्ह करा';
  }

  @override
  String get goalTakenOut => 'काढले';

  @override
  String get goalPurchase => 'खरेदी';

  @override
  String get goalMoveSpent =>
      'हे पैसे आता ध्येयात नाहीत किंवा बिलासाठी ठेवलेले आहेत, त्यामुळे ही ओळ राहायलाच हवी.';

  @override
  String get goalMoveRemoved => 'हिशोबातून काढून टाकले';

  @override
  String get goalMoneyFreed => 'पैसे पुन्हा या महिन्यात आले';

  @override
  String get goalMoneyAdded => 'बाजूला ठेवले';

  @override
  String goalFree(String amount) {
    return 'उरलेले $amount काढा';
  }

  @override
  String get goalNotEnough => 'ध्येयात तेवढे पैसे नाहीत.';

  @override
  String get goalFrom => 'कुठून घ्यायचे';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'यानंतर खर्चासाठी शिल्लक: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return '$amount कुठे ठेवायचे?';
  }

  @override
  String get goalEndMonth => 'पुन्हा या महिन्यात';

  @override
  String goalEndOther(String name) {
    return 'ध्येय: $name';
  }

  @override
  String get goalEndKeep => 'साठवलेलेच ठेवा';

  @override
  String get needs => 'गरजा';

  @override
  String get wants => 'इच्छा';

  @override
  String get savings => 'बचत';

  @override
  String budgetTitle(String month) {
    return '$month ची लिमिट';
  }

  @override
  String get budgetChange => 'लिमिट बदला';

  @override
  String get budgetSet => 'लिमिट सेट करा';

  @override
  String get budgetCategory => 'कॅटेगरीला लिमिट लावा';

  @override
  String get budgetBody =>
      'लिमिट फक्त मार्गदर्शनासाठी आहे. ती प्लॅनमध्ये दिसते आणि खर्चासाठी शिल्लक रक्कम कधीच बदलत नाही.';

  @override
  String get budgetFromMine => 'मागच्या महिन्यातून';

  @override
  String get budgetNoLimits => 'लिमिट नाही';

  @override
  String budgetNeedsLow(String amount) {
    return 'तुमची फक्त गरजेची बिलेच $amount आहेत, आणि ती यापेक्षा जास्त आहेत.';
  }

  @override
  String get budgetSavingsNote =>
      'बचत म्हणजे दर महिन्याला ध्येयांसाठी असलेली तीच रक्कम.';

  @override
  String get budgetLimit => 'महिन्याची लिमिट';

  @override
  String get budgetRemove => 'ही लिमिट काढून टाका';

  @override
  String percentOfPay(int percent) {
    return 'तुमच्या पगाराच्या $percent%';
  }

  @override
  String get payFrom => 'कुठून द्यायचे';

  @override
  String get payFromMonth => 'या महिन्याचे पैसे';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'ध्येयातून $goal जातील. बाकीचे $rest या महिन्यातून जातील.';
  }

  @override
  String get goalPaysOnce =>
      'फक्त या महिन्यासाठी. कॉपी केलेली बिले पुन्हा महिन्याच्या पैशांतून भरली जातात.';

  @override
  String fromGoal(String amount) {
    return 'ध्येयातून $amount';
  }

  @override
  String paidFromGoals(String amount) {
    return 'ध्येयांतून आणखी $amount दिले. ते बाजूला ठेवले तेव्हाच धरले होते.';
  }

  @override
  String leftToGoal(String name) {
    return 'या ध्येयात टाका: $name';
  }

  @override
  String get incomeFor => 'हे पैसे कुठे ठेवायचे?';

  @override
  String get incomeForMonth => 'या महिन्यात';

  @override
  String balanceWithGoals(String amount) {
    return 'यात ध्येयांसाठीचे माझे $amount धरलेले आहेत';
  }

  @override
  String get everyYear => 'दरवर्षी';

  @override
  String get everyTwoYears => 'दर 2 वर्षांनी';

  @override
  String goalNeedsMonthly(String amount) {
    return 'महिन्याला $amount लागतील';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'म्हणजे महिन्याला $amount. सेव्ह केल्यावर, दर महिन्याला ध्येयांसाठी किती ठेवायचे ते निवडा, म्हणजे हे कधी तयार होईल ते दिसेल.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'म्हणजे महिन्याला $amount, पण याच्या वरची ध्येयेच महिन्याची पूर्ण रक्कम वापरतात.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'म्हणजे महिन्याला $amount. ध्येयांसाठी आता जेवढी रक्कम आहे, त्यानुसार हे $month मध्ये तयार होईल.';
  }

  @override
  String get goalsNoSalary =>
      'या महिन्याचा पगार आल्यावरच ध्येयांसाठी पैसे ठरतील. पगार जोडलेला नाही किंवा उशीर म्हणून नोंदवला आहे.';

  @override
  String get goalsNothingLeft =>
      'या महिन्यात सर्व पैसे बिलांमध्ये जातात, त्यामुळे ध्येयांसाठी काही उरत नाही.';

  @override
  String goalsLittleLeft(String amount) {
    return 'या महिन्यात बिलांनंतर ध्येयांसाठी फक्त $amount उरतात.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, अजून भरायचे';
  }

  @override
  String get goalGone => 'हे ध्येय आता इथे नाही.';

  @override
  String get goalNextBody =>
      'हे ध्येय संपेल आणि पुढच्या वेळेसाठी नवीन सुरू होईल.';

  @override
  String goalNextBodyDate(String date) {
    return 'हे ध्येय संपेल आणि $date साठी नवीन सुरू होईल.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'यात अजून असलेले $amount त्यात जातील.';
  }

  @override
  String get goalNextGo => 'सुरू करा';

  @override
  String get goalNextDone => 'पुढचे ध्येय सुरू झाले';

  @override
  String get paceNeeded => 'तुमच्या ध्येयांना लागणारी रक्कम';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount पुन्हा “$goal” या ध्येयात जातील, कारण पैसे तिथूनच दिले होते. खर्चासाठी शिल्लक रक्कम तीच राहील.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount पुन्हा “$goal” या ध्येयात जातील, कारण आधी पैसे तिथूनच दिले होते. फक्त उरलेल्या रकमेने या महिन्याचा खर्च कमी होईल.';
  }

  @override
  String intoGoal(String amount) {
    return 'ध्येयात $amount';
  }

  @override
  String get debtLent => 'उसने दिले';

  @override
  String get debtGotBack => 'परत मिळाले';

  @override
  String get debtBorrowed => 'उसने घेतले';

  @override
  String get debtPaidBack => 'परत दिले';

  @override
  String get debtFromBefore => 'आधीपासूनचे';

  @override
  String get debtToGetBack => 'परत मिळायचे';

  @override
  String get debtToPayBack => 'परत द्यायचे';

  @override
  String debtGetBackAmount(String amount) {
    return 'तुम्हाला $amount परत मिळायचे आहेत';
  }

  @override
  String debtOweAmount(String amount) {
    return 'तुम्ही $amount परत द्यायचे आहेत';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जण',
      one: '1 जण',
      zero: '$count जण',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name: तुम्हाला परत मिळायचे';
  }

  @override
  String debtYouOwe(String name) {
    return '$name: तुम्ही परत द्यायचे';
  }

  @override
  String get debtAllSettled => 'काहीही बाकी नाही';

  @override
  String get debtSettled => 'हिशोब पूर्ण';

  @override
  String get debtEmptyTitle => 'काही उसने दिलेले नाही, काही घेतलेले नाही';

  @override
  String get debtEmptyBody =>
      'मित्राला उसने दिलेले किंवा मित्राकडून घेतलेले पैसे इथे लिहून ठेवा. फक्त नाव टाइप करा. Spendlight तुमचे कॉन्टॅक्ट कधीच पाहत नाही.';

  @override
  String get debtRule =>
      'तुम्ही उसने दिलेले पैसे खर्चासाठी शिल्लक रकमेतून कमी होतात, पण तो खर्च नाही. ते परत मिळाले की पुन्हा शिल्लक दिसतात.';

  @override
  String get debtRuleBorrowed =>
      'तुम्ही उसने घेतलेले पैसे खर्चासाठी शिल्लक रकमेत जोडले जातात, पण ते उत्पन्न नाही. परत दिले की ते पुन्हा कमी होतात.';

  @override
  String get debtPersonGone => 'ही व्यक्ती आता तुमच्या यादीत नाही.';

  @override
  String debtAllBack(String amount) {
    return 'पूर्ण $amount परत मिळाले';
  }

  @override
  String debtAllPaid(String amount) {
    return 'पूर्ण $amount परत दिले';
  }

  @override
  String debtSettledWith(String name) {
    return 'हिशोब पूर्ण: $name';
  }

  @override
  String get debtCopy => 'मेसेज कॉपी करा';

  @override
  String get debtCopied => 'कॉपी झाला. कोणत्याही चॅटमध्ये पेस्ट करा.';

  @override
  String debtMessage(String amount) {
    return 'तुमच्याकडून मला $amount परत मिळायचे आहेत';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return '$reason: तुमच्याकडून मला $amount परत मिळायचे आहेत';
  }

  @override
  String get debtRename => 'नाव बदला';

  @override
  String get debtRemovePerson => 'यादीतून काढा';

  @override
  String debtPersonRemoved(String name) {
    return '$name: यादीतून काढले';
  }

  @override
  String debtNotSettled(String name) {
    return 'पुन्हा काहीतरी बाकी आहे, त्यामुळे हे नाव यादीत राहील: $name.';
  }

  @override
  String get debtNameTaken => 'हे नाव आधीच दुसऱ्या कोणाचे तरी आहे';

  @override
  String get debtNameHelper =>
      'फक्त टाइप करा. तुमचे कॉन्टॅक्ट कधीच वाचले जात नाहीत.';

  @override
  String get debtNote => 'कशासाठी?';

  @override
  String get debtWhat => 'काय झाले';

  @override
  String get debtBefore => 'आधीपासूनचे';

  @override
  String get debtBeforeHint =>
      'हे आधीपासूनच बाकी होते, त्यामुळे या महिन्याची शिल्लक तीच राहते.';

  @override
  String debtLentHint(String amount) {
    return 'हे परत मिळेपर्यंत खर्चासाठी $amount कमी शिल्लक राहतील. हा खर्च नाही.';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'खर्चासाठी $amount जास्त शिल्लक राहतील. ते आधीपासून तुमचेच होते, त्यामुळे हे उत्पन्न नाही.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'हे परत देईपर्यंत खर्चासाठी $amount जास्त शिल्लक राहतील. हे उत्पन्न नाही.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'खर्चासाठी $amount कमी शिल्लक राहतील. ते तुमच्याकडे फक्त काही काळ होते, त्यामुळे हा खर्च नाही.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return '$name: मग तुम्हाला $amount परत मिळायचे आहेत.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return '$name: मग तुम्ही $amount परत द्यायचे आहेत.';
  }

  @override
  String debtThenSettled(String name) {
    return '$name: मग काहीही बाकी राहणार नाही.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': '$name: $amount उसने दिले',
      'gotBack': '$name: $amount परत मिळाले',
      'borrowed': '$name: $amount उसने घेतले',
      'other': '$name: $amount परत दिले',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'बिल वाटून घ्या';

  @override
  String get splitYourShare => 'तुमचा वाटा';

  @override
  String get splitWhole => 'पूर्ण बिल';

  @override
  String get splitIPaid => 'मी दिले';

  @override
  String get splitSomeonePaid => 'मित्राने दिले';

  @override
  String get splitWhoPaid => 'कोणी दिले?';

  @override
  String get splitName => 'मित्राचे नाव';

  @override
  String get splitAdd => 'हे नाव जोडा';

  @override
  String splitTakeOut(String name) {
    return 'काढा: $name';
  }

  @override
  String get splitEqual => 'समान वाटे';

  @override
  String get splitOwn => 'वेगवेगळ्या रकमा';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जण',
      one: '1 जण',
      zero: '$count जण',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'त्यात तुम्हीही आहात';

  @override
  String get splitFewer => 'एक जण कमी';

  @override
  String get splitMore => 'एक जण जास्त';

  @override
  String get splitYourPart => 'तुमचा वाटा';

  @override
  String splitLentHint(String own, String lent) {
    return 'फक्त तुमचे $own खर्चात धरले जातात. बाकीचे $lent उसने दिलेले आहेत, आणि ते परत मिळाले की पुन्हा शिल्लक दिसतील.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'तुमचे $own खर्चात धरले जातात, आणि ते तुम्ही यांना परत द्यायचे आहेत: $name. परत दिल्यावर शिल्लक कमी होईल.';
  }

  @override
  String get splitNeedsName => 'बिल कोणाबरोबर वाटून घेत आहात ते जोडा.';

  @override
  String get splitNeedsPayer => 'कोणी पैसे दिले ते टाका.';

  @override
  String get splitTooMuch =>
      'इतरांचे वाटे खूप मोठे आहेत. तुमच्यासाठी बिलातील काहीच उरत नाही.';

  @override
  String get splitTooSmall => 'हे बिल वाटून घेण्यासाठी खूप लहान आहे.';

  @override
  String get splitStop => 'वाटून घेऊ नका';

  @override
  String get splitOnlyLend => 'फक्त उसने द्या किंवा घ्या';

  @override
  String splitPaidFor(String names) {
    return 'तुम्ही यांच्यासाठी दिले: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'यांनी दिले: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'तुमचा वाटा $own, उसने दिले $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. $amount उसने दिले.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. $amount परत द्यायचे: $name.';
  }

  @override
  String get splitDeleted => 'खर्च आणि त्यासाठीचे देणे-घेणे हटवले';

  @override
  String get splitDeletedPaid =>
      'खर्च हटवला. त्यासाठी परत दिलेले पैसे अजूनही “उसने दिले-घेतले” मध्ये आहेत.';

  @override
  String get splitMoneyBack =>
      'तुमच्या स्वतःच्या वाट्याच्या रिफंडसाठी. यामुळे तुमचा खर्च कमी होतो. मित्राने पैसे परत दिले, तर त्याऐवजी “उसने दिले-घेतले” मध्ये त्याच्या नावावर टॅप करा.';

  @override
  String incomeInGoal(String goal) {
    return 'हे पैसे या ध्येयासाठी बाजूला ठेवले होते: $goal. ते बदलले किंवा हटवले, तर ध्येयही बदलेल.';
  }

  @override
  String get importGoalShort =>
      'इथे आधीपासून असलेल्या नोंदी धरल्यास, एका ध्येयातून त्यात असलेल्या पैशांपेक्षा जास्त दिले गेले असते. काहीही इम्पोर्ट झाले नाही.';

  @override
  String get goalVeryLong => 'या वेगाने 50 वर्षांपेक्षा जास्त लागतील.';

  @override
  String get reminders => 'बिल रिमाइंडर';

  @override
  String get remindersTurnOn => 'मला बिलांची आठवण करून द्या';

  @override
  String get remindersHint => 'Spendlight लॉक असतानाही तुमचा फोन ते दाखवतो.';

  @override
  String get remindersOffTitle => 'एकही बिल चुकणार नाही';

  @override
  String get remindersOffBody =>
      'बिल भरायच्या तारखेच्या एक दिवस आधी, किंवा तुम्हाला सोयीचे असेल तेव्हा रिमाइंडर मिळवा.';

  @override
  String get remindersBlocked =>
      'तुमचा फोन Spendlight ला नोटिफिकेशन दाखवू देत नाही, त्यामुळे रिमाइंडर येऊ शकत नाहीत.';

  @override
  String get remindersStopped =>
      'तुमचा फोन बॅकग्राउंडमध्ये Spendlight थांबवतो, त्यामुळे रिमाइंडर येणार नाहीत.';

  @override
  String get openPhoneSettings => 'फोनच्या सेटिंग्ज उघडा';

  @override
  String get reminderNone => 'आत्ता आठवण करून देण्यासारखे एकही बिल नाही.';

  @override
  String reminderNext(String date, String time) {
    return 'पुढचा रिमाइंडर: $date, $time च्या सुमारास';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count बिलांची भरायची तारीख ठरलेली नाही, त्यामुळे त्यांचा रिमाइंडर येणार नाही',
      one: '1 बिलाची भरायची तारीख ठरलेली नाही, त्यामुळे त्याचा रिमाइंडर येणार नाही',
      zero:
          '$count बिलांची भरायची तारीख ठरलेली नाही, त्यामुळे त्यांचा रिमाइंडर येणार नाही',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'भरायच्या तारखेच्या किती आधी';

  @override
  String get onTheDay => 'त्याच दिवशी';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस',
      one: '1 दिवस',
      zero: '$count दिवस',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस आधी',
      one: '1 दिवस आधी',
      zero: '$count दिवस आधी',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return '$time च्या सुमारास';
  }

  @override
  String get remindersTimeHint =>
      'बॅटरी वाचवण्यासाठी तुमचा फोन तो थोडा उशिरा दाखवू शकतो.';

  @override
  String get remindersNewMonth => 'नवीन महिना तयार करण्याचीही आठवण करून द्या';

  @override
  String get remindersShow => 'रिमाइंडरमध्ये काय दिसावे';

  @override
  String get remindersCount => 'फक्त किती बिले आहेत ते';

  @override
  String get remindersNames => 'त्यांची नावे';

  @override
  String get remindersAmounts => 'नावे आणि रकमा';

  @override
  String get remindersCountNote =>
      'Spendlight लॉक असताना हे दाखवण्यासाठी, तुमचा फोन बिलांची संख्या आणि त्यांच्या तारखा एन्क्रिप्टेड डेटाच्या बाहेर ठेवतो.';

  @override
  String get remindersAppHides =>
      '“सेटिंग्ज” मध्ये “रकमा लपवा” चालू आहे, त्यामुळे रिमाइंडरमध्ये फक्त नावे दिसतात.';

  @override
  String get remindersNamesNote =>
      'Spendlight लॉक असताना हे दाखवण्यासाठी, तुमचा फोन ते एन्क्रिप्टेड डेटाच्या बाहेर ठेवतो. इतर लोकांना ते तुमच्या स्क्रीनवर दिसू शकते.';

  @override
  String get remindersMissing => 'रिमाइंडर येत नाहीत?';

  @override
  String get remindersMissingBody =>
      'काही फोन वापरात नसलेली ॲप थांबवतात, त्यामुळे रिमाइंडरही थांबतात. फोनच्या सेटिंग्जमध्ये Spendlight ला आपोआप सुरू होऊ द्या आणि बॅटरी मर्यादेशिवाय वापरू द्या. रिमाइंडर येत राहण्यासाठी तुम्ही दोन महिन्यांत किमान एकदा Spendlight उघडणेही गरजेचे आहे.';

  @override
  String get reminderTest => 'टेस्ट रिमाइंडर पाठवा';

  @override
  String get reminderTestTitle => 'टेस्ट रिमाइंडर';

  @override
  String get reminderTestBody => 'बिल रिमाइंडर तुमच्यापर्यंत पोहोचू शकतात.';

  @override
  String get reminderTestSent =>
      'आता Spendlight बंद करा. एक-दोन मिनिटांत टेस्ट येईल.';

  @override
  String get reminderHidden => 'तुमच्यासाठी एक रिमाइंडर आहे';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बिले भरायची आहेत',
      one: '1 बिल भरायचे आहे',
      zero: '$count बिले भरायची आहेत',
    );
    return '$_temp0: $date';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$first ते $last दरम्यान $count बिले भरायची आहेत';
  }

  @override
  String get reminderOpen => 'सविस्तर पाहण्यासाठी Spendlight उघडा.';

  @override
  String reminderMore(int count) {
    return 'आणखी $count';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आपोआप भरली जातात. खात्यात पुरेसे पैसे ठेवा.',
      one: '1 आपोआप भरले जाते. खात्यात पुरेसे पैसे ठेवा.',
      zero: '$count आपोआप भरली जातात. खात्यात पुरेसे पैसे ठेवा.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month तयार करण्याची वेळ झाली आहे.';
  }

  @override
  String get reminderSetUpBody => 'मागच्या महिन्याची बिले कॉपी करा.';

  @override
  String get reminderLast => 'रिमाइंडर मिळत राहण्यासाठी Spendlight उघडा';

  @override
  String get reminderLastBody => 'येणाऱ्या महिन्यांची बिले अजून ठरवलेली नाहीत.';

  @override
  String get remindersOffer => 'बिल भरायच्या तारखेआधी रिमाइंडर हवा?';

  @override
  String get remindersChoose => 'रिमाइंडर निवडा';

  @override
  String get remindersNo => 'नको, धन्यवाद';

  @override
  String wasDue(String date) {
    return 'भरायची तारीख होती: $date';
  }

  @override
  String get reminder => 'रिमाइंडर';

  @override
  String get reminderToPay => 'भरण्याची आठवण करून द्या';

  @override
  String get reminderPaidAutomatically => 'आपोआप भरले जाते';

  @override
  String get reminderOff => 'रिमाइंडर नाही';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI आणि बँकेच्या स्टँडिंग इन्स्ट्रक्शनसाठी. खात्यात पुरेसे पैसे असावेत म्हणून एक किंवा अधिक दिवस आधी आठवण करून दिली जाते. भरले म्हणून तुम्हीच नोंदवा.';

  @override
  String get noCategory => 'कॅटेगरी नाही';

  @override
  String get insightsHidden => 'रकमांसोबत चार्टही लपवलेले आहेत.';

  @override
  String get showAmounts => 'रकमा दाखवा';

  @override
  String insightsNothing(String month) {
    return '$month साठी काही नोंदवलेले नाही.';
  }

  @override
  String insightsSoFar(String month) {
    return 'बिले आणि खर्च, $month आतापर्यंत';
  }

  @override
  String insightsWhole(String month) {
    return 'बिले आणि खर्च, $month';
  }

  @override
  String get insightsAsTables => 'टेबलमध्ये दाखवा';

  @override
  String get insightsAsCharts => 'चार्टमध्ये दाखवा';

  @override
  String insightsGoals(String amount) {
    return 'ध्येयांतून आणखी $amount दिले, ते यात धरलेले नाहीत.';
  }

  @override
  String get insightsUntracked => 'तुमच्या बॅलन्स तपासणीतून';

  @override
  String get insightsNegative => 'खर्चापेक्षा जास्त पैसे परत आले';

  @override
  String get paceNoUntracked => 'तुम्ही न नोंदवलेला खर्चही यात धरलेला नाही.';

  @override
  String get paceNoGoals => 'ध्येयांतून दिलेले पैसे यात धरलेले नाहीत.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'आतापर्यंत: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month चे पहिले $count दिवस',
      one: '$month चा पहिला दिवस',
      zero: '$month चे पहिले $count दिवस',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'तुम्ही $month च्या मध्येच सुरुवात केली, त्यामुळे अजून योग्य तुलना करता येत नाही.';
  }

  @override
  String get insightsTrend => 'सहा महिने';

  @override
  String get insightsGroups => 'गरजा, इच्छा आणि बचत';

  @override
  String get insightsTables => 'चार्टऐवजी टेबल दाखवा';

  @override
  String get stateEmpty => 'काही सेव्ह नाही';

  @override
  String get stateSoFar => 'आतापर्यंत';

  @override
  String get stateNotSetUp => 'बिले जोडलेली नाहीत';

  @override
  String statePartway(String date) {
    return '$date पासून';
  }

  @override
  String get stateNothingLogged => 'खर्च नोंदवलेला नाही';

  @override
  String openMonth(String month) {
    return '$month उघडा';
  }

  @override
  String get dueDayShort => 'तारीख';

  @override
  String get trendOutline => 'ज्याची फक्त बॉर्डर दिसते, तो महिना पूर्ण नाही.';

  @override
  String get trendGroups =>
      'कॅटेगरी आता जशा सेट आहेत, त्यानुसार गरजा किंवा इच्छा म्हणून धरल्या जातात.';

  @override
  String chartMore(int count) {
    return 'आणखी $count';
  }

  @override
  String get yearReview => 'वर्षाचा आढावा';

  @override
  String get yearReviewHint =>
      'पूर्ण वर्ष एका पानावर, जे PDF म्हणून सेव्ह करता येते';

  @override
  String get yearPrevious => 'मागचे वर्ष';

  @override
  String get yearNext => 'पुढचे वर्ष';

  @override
  String get yearCost => 'बिले आणि खर्च';

  @override
  String get yearCostSoFar => 'आतापर्यंतची बिले आणि खर्च';

  @override
  String yearEmptyTitle(String year) {
    return '$year साठी दाखवण्यासारखे अजून काही नाही';
  }

  @override
  String get yearEmptyBody =>
      'या वर्षाच्या एखाद्या महिन्यात बिले किंवा खर्च आले की त्यांची बेरीज इथे दिसेल.';

  @override
  String get yearMoneyIn => 'आलेले पैसे';

  @override
  String get yearSetAside => 'बाजूला ठेवलेले';

  @override
  String get yearTakenOut => 'ध्येयांतून परत काढलेले';

  @override
  String get yearLeft => 'उरलेले';

  @override
  String get yearLeftSoFar => 'आतापर्यंत शिल्लक';

  @override
  String get yearShort => 'आलेल्या पैशांपेक्षा जास्त';

  @override
  String get yearCarry =>
      'एका महिन्यातून पुढच्या महिन्यात गेलेले पैसे एकदाच धरले जातात.';

  @override
  String yearBroughtIn(String amount) {
    return 'आलेल्या पैशांपैकी $amount आधीचे शिल्लक होते.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'आधी जास्त खर्च झाल्यामुळे आलेले पैसे $amount ने कमी आहेत.';
  }

  @override
  String yearUntracked(String amount) {
    return 'खर्चापैकी $amount नोंदवलेले नव्हते. ते बॅलन्स तपासणीत सापडले.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months धरलेले नाहीत, कारण त्यांची बिले जोडलेली नव्हती.',
      one: '$months धरलेला नाही, कारण त्याची बिले जोडलेली नव्हती.',
      zero: '$months धरलेले नाहीत, कारण त्यांची बिले जोडलेली नव्हती.',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months पूर्ण नाहीत, कारण सर्व खर्च नोंदवलेला नव्हता.',
      one: '$months पूर्ण नाही, कारण सर्व खर्च नोंदवलेला नव्हता.',
      zero: '$months पूर्ण नाहीत, कारण सर्व खर्च नोंदवलेला नव्हता.',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'महिन्यानुसार';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'सर्वात जास्त खर्चाचा महिना: $month, $amount.';
  }

  @override
  String get yearCategories => 'पैसे कुठे गेले';

  @override
  String get yearExpenses => 'सर्वात मोठे खर्च';

  @override
  String get yearExpensesHint => 'या यादीत बिले नाहीत.';

  @override
  String yearCompared(String year) {
    return '$year च्या तुलनेत';
  }

  @override
  String yearComparedMonths(String months) {
    return 'फक्त दोन्ही वर्षांत पूर्ण असलेले महिने: $months.';
  }

  @override
  String get yearNotCompared =>
      'अजून योग्य तुलना करता येत नाही. त्यासाठी दोन्ही वर्षांत पूर्ण असलेले तीन महिने लागतात.';

  @override
  String yearWas(String now, String before) {
    return '$now, आधी $before';
  }

  @override
  String get yearSame => 'बदल नाही';

  @override
  String get yearDearer => 'वाढलेली बिले';

  @override
  String get yearDearerHint =>
      'फक्त ठरावीक रकमेची बिले. दर वेळी बदलणारी यात नाहीत.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month पासून $now, आधी $before';
  }

  @override
  String get yearGoals => 'पूर्ण रक्कम जमलेली ध्येये';

  @override
  String get yearTotal => 'एकूण';

  @override
  String get yearPdf => 'PDF म्हणून सेव्ह करा';

  @override
  String get yearPdfHint =>
      'प्रिंट करण्यासाठी किंवा जपून ठेवण्यासाठी, फिकट रंगांत';

  @override
  String yearPdfPage(int page, int count) {
    return '$count पैकी पान $page';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'अजून न भरलेली बिले, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount अजून भरलेले नाहीत';
  }

  @override
  String get chartNotLogged => 'नोंदवलेले नाही';

  @override
  String get chartEveryday => 'रोजचा खर्च';

  @override
  String get chartNoBills => 'बिले धरलेली नाहीत';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पहिले $count दिवस',
      one: 'पहिला दिवस',
      zero: 'पहिले $count दिवस',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'सर्व $count दिवस: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month मध्ये $amount खर्च झाले होते.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month मध्ये $count दिवसांत $amount खर्च झाले होते.';
  }

  @override
  String chartPlanned(String amount) {
    return '$amount ठरवलेले';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'आणखी $amount ठरवलेले';
  }

  @override
  String get chartFree => 'शिल्लक';

  @override
  String get remindersOnBlocked => 'चालू, पण तुमच्या फोनने अडवलेले';

  @override
  String get homeWidget => 'विजेट';

  @override
  String get homeWidgetAmountsOn => 'रकमा दाखवते';

  @override
  String get homeWidgetAmountsOff => 'रकमा लपवलेल्या';

  @override
  String get homeWidgetLater => 'Spendlight उघडा';

  @override
  String get homeWidgetHidden => 'रकमा लपवलेल्या आहेत';

  @override
  String get homeWidgetAdd => 'होम स्क्रीनवर जोडा';

  @override
  String get homeWidgetIsThere =>
      'ते तुमच्या होम स्क्रीनवर आहे. आकार बदलण्यासाठी ते तिथे दाबून ठेवा.';

  @override
  String get homeWidgetByHand =>
      'ते जोडण्यासाठी होम स्क्रीनवरील रिकामी जागा दाबून ठेवा, विजेट निवडा आणि मग Spendlight निवडा.';

  @override
  String get homeWidgetShow => 'रकमा दाखवा';

  @override
  String get homeWidgetShowHint => 'रकमा आणि नावे, Spendlight लॉक असतानाही';

  @override
  String get homeWidgetHiddenNote =>
      'रकमा नसतील, तर विजेटवर त्याऐवजी ठिपके दिसतात, नावे नाहीत.';

  @override
  String get homeWidgetWarning =>
      'रकमा चालू असतील, तर तुमची होम स्क्रीन पाहणाऱ्या कोणालाही त्या दिसतात, Spendlight लॉक असतानाही. तेव्हा त्या तुमच्या एन्क्रिप्टेड डेटाच्या बाहेर ठेवल्या जातात.';

  @override
  String get homeWidgetAppHides =>
      '“सेटिंग्ज” मध्ये “रकमा लपवा” चालू आहे, त्यामुळे विजेटही त्या लपवते.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'तारखा शेअर होतात';

  @override
  String get eventCounterOff => 'काहीही शेअर होत नाही';

  @override
  String get eventCounterDates => 'तारखा शेअर करा';

  @override
  String get eventCounterDatesHint =>
      'बिले, कर्जे आणि ध्येये, आणि त्यातील इव्हेंटची बजेट';

  @override
  String get eventCounterAmounts => 'रकमांसह';

  @override
  String get eventCounterAmountsHint =>
      'किती द्यायचे, किती ठरवले आणि किती खर्च झाला';

  @override
  String get eventCounterSees =>
      'मग Event Counter ला प्रत्येक बिल, कर्ज आणि ध्येयाचे नाव दिसते, आणि ते कधी भरायचे, कधी संपते किंवा कधी पूर्ण व्हायला हवे तो दिवसही. त्यातील इव्हेंटसाठी इथे केलेल्या बजेटची नावेही दिसतात.';

  @override
  String get eventCounterWarning =>
      'ते हे सगळे Spendlight च्या PIN शिवाय दाखवू शकते. तेव्हा हे तुमच्या एन्क्रिप्टेड डेटाच्या बाहेर एका छोट्या फाइलमध्ये ठेवले जाते.';

  @override
  String get eventCounterForms =>
      'शेअर करणे बंद असले, तरी Event Counter इथे नाव आणि दिवस भरलेला फॉर्म उघडू शकते. तुम्ही “सेव्ह करा” दाबेपर्यंत काहीही सेव्ह होत नाही, आणि तुम्ही काय केले ते त्याला सांगितले जात नाही.';

  @override
  String get eventCounterAppHides =>
      '“सेटिंग्ज” मध्ये “रकमा लपवा” चालू आहे, त्यामुळे Event Counter ला रकमा दिसत नाहीत.';

  @override
  String get quickAddMore => 'खर्च जोडण्याचे आणखी मार्ग';

  @override
  String get quickAddIcon => 'ॲपच्या आयकॉनवरून';

  @override
  String get quickAddIconHint =>
      'Spendlight चा आयकॉन दाबून ठेवा आणि “खर्च जोडा” निवडा.';

  @override
  String get quickAddTile => 'क्विक सेटिंग्जमधून';

  @override
  String get quickAddTileHint =>
      'फोनच्या क्विक सेटिंग्ज खाली ओढा, टाइल्स एडिट करा आणि “खर्च जोडा” ही टाइल जोडा.';

  @override
  String get quickAddLock => 'तरीही आधी तुमचा PIN लागतो';

  @override
  String get quickAddLockHint =>
      'Spendlight लॉक असेल, तर ते अनलॉक करा, मग खर्चाचे पेज उघडेल.';

  @override
  String insightsNoSpending(String month) {
    return '$month मध्ये बिले किंवा खर्च नाही.';
  }

  @override
  String backToMonth(String month) {
    return '$month वर परत जा';
  }

  @override
  String get welcomeGoogle => 'तुमच्या हिशोबाचा एन्क्रिप्टेड बॅकअप ठेवते';

  @override
  String get haveBackupFile => 'माझ्याकडे बॅकअप फाइल आहे';

  @override
  String get safeNone => 'अजून बॅकअप नाही';

  @override
  String get goalGiveMore => 'जास्त द्या';

  @override
  String get safeBody =>
      'हा फोन हरवला, तर त्यातील सगळे जाते. बॅकअपमुळे ते परत मिळते.';

  @override
  String get safeGoogle => 'Google वर बॅकअप घ्या';

  @override
  String get shortcutSplit => 'वाटणी';

  @override
  String get shortcutEvents => 'कार्यक्रम';

  @override
  String get tabBills => 'बिले';

  @override
  String get tabActivity => 'व्यवहार';

  @override
  String get activityEmptyTitle => 'इथे अजून काही नाही';

  @override
  String get activityEmptyBody =>
      'सर्व महिन्यांचे खर्च, भरलेली बिले, ध्येयांचे पैसे आणि उसने दिलेले-घेतलेले पैसे इथे दिसतात.';

  @override
  String get billPaid => 'भरलेले बिल';

  @override
  String billFor(String month) {
    return '$month चे बिल';
  }

  @override
  String moveItem(String name) {
    return 'जागा बदला: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: आता $count पैकी $position क्रमांकावर';
  }

  @override
  String get tabs => 'टॅब';

  @override
  String get tabsShown => 'सर्वात खाली';

  @override
  String get tabsRoom => 'होम, आणि आणखी तीनपर्यंत';

  @override
  String get tabsMonthHint => 'नेहमी पहिला असतो';

  @override
  String get tabsBillsHint => 'भाडे, EMI आणि पुन्हा पुन्हा येणारी इतर बिले';

  @override
  String tabsRemove(String name) {
    return 'काढा: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'जोडा: $name';
  }

  @override
  String get tabsOthers => 'खाली नसलेले';

  @override
  String get tabsOthersHint => 'हे तुम्ही “सेटिंग्ज” मधून कधीही उघडू शकता.';

  @override
  String get tabsFull =>
      'होमसोबत तीन बसतात. दुसरे जोडण्यासाठी एक काढा. ही तुम्ही “सेटिंग्ज” मधून कधीही उघडू शकता.';

  @override
  String get layoutUsual => 'नेहमीच्या लेआउटवर परत जा';

  @override
  String get layoutReset => 'नेहमीचा लेआउट परत आला';

  @override
  String get layoutIsUsual => 'नेहमीचा लेआउट';

  @override
  String get layoutIsOwn => 'तुमचा स्वतःचा लेआउट';

  @override
  String get monthLayout => 'होम पेज';

  @override
  String get arrangePage => 'हे पेज तुमच्याप्रमाणे लावा';

  @override
  String get sectionTop => 'खर्चासाठी शिल्लक, आणि जे ठरवायचे आहे ते';

  @override
  String get sectionTopHint => 'नेहमी सर्वात वर';

  @override
  String get sectionGoals => 'ध्येयांसाठी पैसे';

  @override
  String get sectionGoalsHint => 'या महिन्याचा वाटा बाजूला ठेवेपर्यंत दिसते';

  @override
  String get sectionBillsHint => 'पुढे भरायची बिले';

  @override
  String get sectionLimits => 'लिमिट';

  @override
  String get sectionLimitsHint => 'प्रत्येक लिमिटमधून किती वापरले';

  @override
  String get sectionSpendingHint => 'या महिन्यात तुम्ही नोंदवलेले खर्च';

  @override
  String get limitsNone => 'अजून लिमिट नाही.';

  @override
  String showAll(int count) {
    return 'सर्व $count दाखवा';
  }

  @override
  String get seeAllActivity => 'सर्व व्यवहार पाहा';

  @override
  String get quickEntry => 'खर्च जोडणे';

  @override
  String get quickEntrySaving => 'खर्च सेव्ह करण्यासाठी';

  @override
  String get quickEntryTap => 'कॅटेगरीवर टॅप करा';

  @override
  String get quickEntryButton => '“सेव्ह करा” बटण वापरा';

  @override
  String get quickEntryColumns => 'एका ओळीत किती';

  @override
  String get quickEntryTwoFit =>
      'तुमच्या अक्षरांच्या आकारामुळे एका ओळीत दोन कॅटेगरी मावतात.';

  @override
  String get quickEntryOrder => 'त्यांचा क्रम बदला';

  @override
  String get quickEntryFields => 'काय काय दिसावे';

  @override
  String get quickEntryFieldsHint =>
      'लपवलेली गोष्ट तीन ठिपक्यांवर टॅप केल्यावर मिळते, आणि गरज असेल तेव्हा आपोआप दिसते.';

  @override
  String get date => 'तारीख';

  @override
  String get payFromGoal => 'ध्येयातून द्या';

  @override
  String get quickEntryHand => 'एका हाताने';

  @override
  String get leftHanded => 'डाव्या हातासाठी';

  @override
  String get leftHandedHint => '+ आणि पुसण्याचे बटण डावीकडे ठेवते';

  @override
  String get more => 'आणखी';

  @override
  String get pickCategory => 'कॅटेगरी निवडा';

  @override
  String amountLeft(String amount) {
    return '$amount शिल्लक';
  }

  @override
  String leftBefore(String amount) {
    return 'याआधी $amount शिल्लक होते';
  }

  @override
  String get typeAmount => 'रक्कम टाका, मग कॅटेगरीवर टॅप करा';

  @override
  String get newCategory => 'नवीन';

  @override
  String paidFrom(String goal) {
    return 'या ध्येयातून दिले: $goal';
  }

  @override
  String get goalPaysAll => 'पूर्ण पैसे ध्येयातून जातील.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, आणि या महिन्यातून $rest';
  }

  @override
  String cardAdds(String amount) {
    return '$amount जोडले जातील';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'एका ओळीत $count',
      one: 'एका ओळीत 1',
      zero: 'एका ओळीत $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'तुमचे महिने';

  @override
  String get settingsLook => 'रंगरूप आणि लेआउट';

  @override
  String get settingsPrivacy => 'प्रायव्हसी आणि डेटा';

  @override
  String get look => 'थीम आणि रंग';

  @override
  String get themeBlackHint =>
      'डार्कमध्ये पेज पूर्ण काळे असते. त्यामुळे काही स्क्रीनवर बॅटरी वाचते.';

  @override
  String get strongText => 'ठळक अक्षरे';

  @override
  String get strongTextHint => 'छोटी राखाडी अक्षरे वाचणे सोपे करते';

  @override
  String get accent => 'बटणे आणि निवडलेल्या गोष्टी';

  @override
  String get backgrounds => 'बॅकग्राउंड';

  @override
  String get backgroundsBlack =>
      'पूर्ण काळी थीम निवडल्यास डार्कमध्ये पेज काळेच राहते. या रंगाने फक्त शीट आणि रेषांचा रंग बदलतो.';

  @override
  String get colourOwn => 'तुमचा स्वतःचा';

  @override
  String get coloursOriginal => 'मूळ रंगांवर परत जा';

  @override
  String get coloursChanged => 'रंग बदलले';

  @override
  String get colourInk => 'निळा';

  @override
  String get colourTeal => 'टील';

  @override
  String get colourViolet => 'निळसर जांभळा';

  @override
  String get colourPlum => 'गडद जांभळा';

  @override
  String get colourLeaf => 'पानाचा हिरवा';

  @override
  String get colourSlate => 'पाटीचा राखाडी';

  @override
  String get colourLamplight => 'थंड निळा';

  @override
  String get colourGrey => 'राखाडी';

  @override
  String get colourSea => 'समुद्री';

  @override
  String get colourSage => 'फिकट हिरवा';

  @override
  String get colourLilac => 'फिकट जांभळा';

  @override
  String get colourRose => 'गुलाब';

  @override
  String get hueBrown => 'तपकिरी';

  @override
  String get hueOlive => 'ऑलिव्ह';

  @override
  String get huePink => 'गुलाबी';

  @override
  String get hueRed => 'लाल';

  @override
  String get hueOrange => 'नारिंगी';

  @override
  String get hueYellow => 'पिवळा';

  @override
  String get hueLime => 'लिंबू हिरवा';

  @override
  String get hueGreen => 'हिरवा';

  @override
  String get hueTeal => 'टील';

  @override
  String get hueSky => 'आकाशी';

  @override
  String get hueBlue => 'निळा';

  @override
  String get hueViolet => 'निळसर जांभळा';

  @override
  String get huePurple => 'जांभळा';

  @override
  String hueGreyish(String name) {
    return 'राखाडीसर $name';
  }

  @override
  String colourHue(String name) {
    return 'रंग: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'गडदपणा: $percent%';
  }

  @override
  String get colourCode => 'रंगाचा कोड';

  @override
  String get colourCodeHint => 'तुमच्याकडे असेल तर, उदा. 2F6B5E';

  @override
  String get colourCodeWrong => '6 इंग्रजी अक्षरे आणि अंक वापरा, उदा. 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'सर्व काही वाचता यावे म्हणून लाइटमध्ये $light आणि डार्कमध्ये $dark असा दिसतो.';
  }

  @override
  String get colourLikeAvailable =>
      'हा रंग शिल्लक पैशांच्या रंगाच्या खूप जवळचा आहे. त्यामुळे चालणारा सर्वात जवळचा रंग वापरला आहे.';

  @override
  String get colourLikeOver =>
      'हा रंग जास्त खर्चाच्या रंगाच्या खूप जवळचा आहे. त्यामुळे चालणारा सर्वात जवळचा रंग वापरला आहे.';

  @override
  String get colourPreview => 'ॲप कसे दिसेल याचा नमुना';

  @override
  String get colourExample => 'अक्षरे आणि बटणे अशी दिसतात.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'लाइटमध्ये $light आणि डार्कमध्ये $dark असा दिसतो. पेज नेहमी खूप फिकट किंवा खूप गडद असते.';
  }

  @override
  String get cloud => 'Google बॅकअप';

  @override
  String get cloudBody =>
      'क्लाउडमध्ये एक कॉपी, म्हणजे नवीन फोनवर सर्व काही परत मिळेल.';

  @override
  String get cloudOff => 'बंद';

  @override
  String get cloudNotHere => 'ॲपच्या या कॉपीमध्ये उपलब्ध नाही';

  @override
  String get cloudIntro =>
      'सर्व डेटाची एन्क्रिप्टेड कॉपी Google च्या क्लाउडमध्ये ठेवते. नवीन फोनवर ती तुमच्या Google खात्याने आणि बॅकअप PIN किंवा पासवर्डने परत मिळते.';

  @override
  String get cloudIntroLockTitle => 'याच फोनवर एन्क्रिप्ट होते';

  @override
  String get cloudIntroLock =>
      'तुमची नावे, रकमा आणि नोट्स या फोनमधून एन्क्रिप्ट होऊनच बाहेर जातात. पासवर्ड निवडल्यास हा बॅकअप चालवणारे लोकही ते उघडू शकत नाहीत. PIN निवडल्यास ते उघडू शकतात.';

  @override
  String get cloudIntroSeenTitle => 'काय दिसू शकते';

  @override
  String get cloudIntroSeen =>
      'त्यांना तुमचे Google वरील नाव, फोटो आणि ईमेल पत्ता, तुम्ही कधी साइन इन करता आणि बॅकअप घेता, आणि बॅकअप किती मोठा आहे हे दिसू शकते.';

  @override
  String get cloudIntroLostTitle => 'जे निवडाल ते लक्षात ठेवा';

  @override
  String get cloudIntroLost =>
      'नवीन फोनवर बॅकअप उघडायला ते लागते. विसरलेला पासवर्ड कोणीही परत मिळवून देऊ शकत नाही. विसरलेल्या PIN ऐवजी 3 दिवसांनी नवीन निवडता येतो.';

  @override
  String get cloudIntroRestore =>
      'बॅकअपसाठी वापरलेल्या Google खात्याने साइन इन करा. काहीही बदलण्याआधी त्यात काय आहे ते तुम्हाला दिसेल.';

  @override
  String get cloudSignIn => 'Google सह पुढे जा';

  @override
  String get cloudSignInAgain => 'पुन्हा साइन इन करा';

  @override
  String get cloudNobody => 'साइन इन पूर्ण झाले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get cloudOtherAccount => 'दुसरे खाते वापरा';

  @override
  String get cloudNone => 'या Google खात्यासाठी बॅकअप नाही.';

  @override
  String get cloudChoose => 'बॅकअप पासवर्ड निवडा';

  @override
  String get cloudChooseBody =>
      'नवीन फोनवर तो लागतो. तो लिहून सुरक्षित ठिकाणी ठेवा. तो कोणीही परत मिळवून देऊ शकत नाही.';

  @override
  String get cloudPassword => 'बॅकअप पासवर्ड';

  @override
  String get cloudPasswordWeak =>
      'किमान 10 अक्षरे किंवा अंक वापरा, त्यातील 5 वेगवेगळे असावेत, आणि फक्त अंक नसावेत';

  @override
  String get cloudStart => 'बॅकअप चालू करा';

  @override
  String get cloudEnter => 'तुमचा बॅकअप पासवर्ड टाका';

  @override
  String get cloudEnterBody =>
      'बॅकअप चालू करताना तुम्ही निवडलेला पासवर्ड, किंवा नंतर बदलला असेल तर सर्वात अलीकडचा.';

  @override
  String get cloudUnlock => 'पुढे जा';

  @override
  String get cloudWrong => 'हा बॅकअप पासवर्ड बरोबर नाही.';

  @override
  String get cloudForgot => 'पासवर्ड आठवत नाही';

  @override
  String get cloudForgotBody =>
      'क्लाउडमधील बॅकअप त्याच्या पासवर्डशिवाय उघडता येत नाही. तुम्ही तो हटवून नवीन सुरू करू शकता. दुसऱ्या एखाद्या फोनवर बॅकअप अजूनही चालू असेल, तर त्याऐवजी तिथे नवीन पासवर्ड निवडा.';

  @override
  String get cloudNow => 'आता बॅकअप घ्या';

  @override
  String get cloudSaving => 'बॅकअप घेत आहे';

  @override
  String get cloudNever => 'अजून बॅकअप नाही';

  @override
  String get cloudLastTitle => 'शेवटचा बॅकअप';

  @override
  String get cloudUnchanged => 'तेव्हापासून काहीही बदललेले नाही.';

  @override
  String get cloudEvery => 'आपोआप बॅकअप घ्या';

  @override
  String get cloudEveryBody =>
      'तुम्ही ॲप वापरत असताना, आणि काही बदलले असेल तेव्हाच.';

  @override
  String get cloudEveryDay => 'दररोज';

  @override
  String get cloudEveryWeek => 'दर आठवड्याला';

  @override
  String get cloudEveryNever => 'कधीच नाही';

  @override
  String get cloudCopies => 'बॅकअप';

  @override
  String get cloudCopiesBody =>
      'एखादा उघडून त्यात काय आहे ते पाहण्यासाठी त्यावर टॅप करा. तुम्ही “रिस्टोअर करा” निवडेपर्यंत काहीही बदलत नाही.';

  @override
  String get cloudCopiesNone => 'अजून एकही बॅकअप नाही.';

  @override
  String get cloudCopyGone => 'त्याच्या जागी नवीन बॅकअप आला आहे. पुन्हा निवडा.';

  @override
  String get cloudCopyDamaged => 'हा बॅकअप उघडता आला नाही. दुसरा निवडा.';

  @override
  String get cloudChange => 'बॅकअप पासवर्ड बदला';

  @override
  String get cloudNewPassword => 'नवीन पासवर्ड';

  @override
  String get cloudChanged => 'बॅकअप पासवर्ड बदलला';

  @override
  String get cloudChangeOpens =>
      'मग तुमचे सर्व बॅकअप नवीन पासवर्डने उघडतील, जुन्या पासवर्डने नाही.';

  @override
  String get cloudChangeKnown =>
      'जुना पासवर्ड दुसऱ्या कोणाला माहीत असेल, तर त्याऐवजी क्लाउड बॅकअप हटवा आणि नवीन सुरू करा.';

  @override
  String get cloudTurnOff => 'या फोनवर बंद करा';

  @override
  String get cloudTurnOffBody =>
      'हा फोन यापुढे बॅकअप घेणार नाही. क्लाउडमध्ये जे आहे ते राहील, आणि तुमच्या बॅकअप PIN किंवा पासवर्डने तुम्ही बॅकअप पुन्हा चालू करू शकता.';

  @override
  String get cloudDelete => 'क्लाउड बॅकअप हटवा';

  @override
  String get cloudDeleteBody =>
      'यामुळे या Google खात्याचे सर्व बॅकअप क्लाउडमधून हटवले जातील, तुमच्या सर्व फोनसाठी. या फोनवर जे आहे ते राहील. त्याआधी Google तुम्हाला पुन्हा एकदा साइन इन करायला सांगेल.';

  @override
  String get cloudDeleted => 'क्लाउड बॅकअप हटवला';

  @override
  String get cloudNeedsYou => 'तुमच्या बॅकअपकडे लक्ष द्यायला हवे';

  @override
  String get cloudLastToday => 'शेवटचा बॅकअप आज';

  @override
  String get cloudShrunk =>
      'तुमच्या शेवटच्या बॅकअपपेक्षा या फोनवर खूप कमी नोंदी आहेत, त्यामुळे बॅकअप घेतला नाही. काही गायब असेल, तर आधीचा बॅकअप उघडा. हे बरोबर असेल, तर आहे तसाच बॅकअप घ्या.';

  @override
  String get cloudShrunkGo => 'आहे तसाच बॅकअप घ्या';

  @override
  String get cloudOtherPhone =>
      'सर्वात नवीन बॅकअप या फोनचा नाही. तो इथे रिस्टोअर करण्यासाठी उघडा, किंवा या फोनवर जे आहे ते ठेवा आणि त्याचा बॅकअप घ्या. दोन्ही एकत्र करता येत नाहीत.';

  @override
  String get cloudOtherPhoneGo => 'या फोनवर जे आहे ते ठेवा';

  @override
  String get cloudGone =>
      'बॅकअप हटवला गेला, किंवा दुसऱ्या फोनवर पुन्हा नव्याने सुरू केला गेला. या फोनवरून सध्या कशाचाही बॅकअप घेतला जात नाही.';

  @override
  String get cloudGoneGo => 'बॅकअप पुन्हा सेट करा';

  @override
  String get cloudOffline =>
      'कनेक्शन नाही. इंटरनेट तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get cloudAsksAgain =>
      'पुढच्या बॅकअपआधी Google तुम्हाला पुन्हा साइन इन करायला सांगत आहे.';

  @override
  String get cloudBusy =>
      'बॅकअप सेवेची मर्यादा सध्या संपली आहे. या फोनवरील सर्व काही सुरक्षित आहे. उद्या पुन्हा प्रयत्न करा.';

  @override
  String get cloudChangedElsewhere =>
      'त्याच क्षणी दुसऱ्या फोनने बॅकअप वापरला. पुन्हा प्रयत्न करा.';

  @override
  String get cloudRefused =>
      'Google बॅकअपसाठी ॲपचे हे व्हर्जन स्वीकारत नाही. या फोनवरील सर्व काही सुरक्षित आहे.';

  @override
  String get cloudTemporary =>
      'सध्या Google मध्ये काही अडचण आहे. नंतर पुन्हा प्रयत्न करा.';

  @override
  String get cloudTooLarge =>
      'हे क्लाउड बॅकअपसाठी खूप मोठे आहे. त्याऐवजी बॅकअप फाइल सेव्ह करा.';

  @override
  String get cloudHasOlder =>
      'या Google खात्यात आधीच बॅकअप आहेत. एखादा इथे रिस्टोअर करण्यासाठी उघडा, किंवा या फोनवर जे आहे ते ठेवा आणि त्याचा बॅकअप घ्या. दोन्ही एकत्र करता येत नाहीत.';

  @override
  String get cloudNoSignIn =>
      'Google वर साइन इन होऊ शकले नाही. इंटरनेट चालू आहे आणि या फोनवर Google खाते आहे ना ते तपासा, मग पुन्हा प्रयत्न करा.';

  @override
  String get cloudUnsurePassword =>
      'नेमक्या चुकीच्या वेळी कनेक्शन तुटले. आता जुना किंवा नवीन पासवर्ड लागू असू शकतो. तो पुन्हा एकदा बदला, आणि त्यानंतरच लिहून ठेवा.';

  @override
  String get cloudWrongAccount =>
      'हे दुसरे Google खाते आहे. ते बदलण्यासाठी आधी या फोनवरील बॅकअप बंद करा.';

  @override
  String get cloudFailed => 'ते झाले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get cloudSeeWhat => 'काय करायचे ते पाहा';

  @override
  String cloudLastWhen(String moment) {
    return 'शेवटचा बॅकअप: $moment';
  }

  @override
  String momentToday(String time) {
    return 'आज, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'काल, $time';
  }

  @override
  String get fromGoogle => 'Google वरून परत मिळवा';

  @override
  String get eraseFilesStay =>
      'तुम्ही सेव्ह केलेल्या बॅकअप फाइल्स जिथे आहेत तिथेच राहतील.';

  @override
  String get eraseCloudStays =>
      'क्लाउडमधील तुमचे बॅकअप राहतील, आणि बॅकअप फाइल्सही राहतील. क्लाउड बॅकअपही हटवायचा असेल, तर ते आधी “बॅकअप आणि फाइल्स” मध्ये करा.';

  @override
  String cloudLast(String date) {
    return 'शेवटचा बॅकअप $date';
  }

  @override
  String get about => 'Spendlight विषयी';

  @override
  String get aboutBody =>
      'महिन्याच्या पैशांचे खासगी नियोजन करणारे ॲप. मोफत आणि ओपन सोर्स, जाहिराती नाहीत, ट्रॅकिंग नाही आणि खाते उघडण्याची गरज नाही.';

  @override
  String get aboutAdvice =>
      'Spendlight तुम्हाला हिशोब ठेवायला मदत करते. ते आर्थिक सल्ला देत नाही.';

  @override
  String get aboutPrivacy => 'प्रायव्हसी पॉलिसी';

  @override
  String get aboutPrivacyHint => 'काय कुठे ठेवले जाते आणि ते कोण पाहू शकते';

  @override
  String get aboutSource => 'सोर्स कोड';

  @override
  String get aboutSourceHint =>
      'कोणीही तो वाचू, वापरू आणि सुधारू शकते (MIT परवाना)';

  @override
  String get aboutProblem => 'अडचण किंवा कल्पना कळवा';

  @override
  String get aboutProblemHint =>
      'तिथे तुम्ही जे लिहाल ते सर्वांना वाचता येते. तुमच्या रकमा लिहू नका.';

  @override
  String get aboutSecurity => 'सुरक्षेची अडचण कळवा';

  @override
  String get aboutLicences => 'यात वापरलेल्या गोष्टींचे परवाने';

  @override
  String get aboutDeveloper => 'डेव्हलपर';

  @override
  String get opensBrowser => 'ब्राउझर उघडतो';

  @override
  String get language => 'भाषा';

  @override
  String get languageIntro =>
      'ॲप तुम्ही निवडलेल्या भाषेत चालते, लॉक स्क्रीनवर, रिमाइंडरमध्ये आणि होम स्क्रीनवरही. तुम्ही स्वतः टाइप केलेले तसेच राहते.';

  @override
  String get languageIsNew =>
      'हे भाषांतर नवीन आहे आणि मराठी मातृभाषा असलेल्या कोणीही ते अजून तपासलेले नाही. काही शब्द विचित्र वाटू शकतात किंवा चुकीचे असू शकतात. तारखा आणि रकमा तुमच्या फोनच्या प्रदेशानुसार दिसतात.';

  @override
  String get languageReport => 'चुकीचा शब्द कळवा';

  @override
  String get setAsideNow => 'बाजूला ठेवा';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'हे तुम्हीच आहात हे दाखवा';

  @override
  String get deviceAuthHint =>
      'तुमच्या फिंगरप्रिंटने, चेहऱ्याने किंवा स्क्रीन लॉकने';

  @override
  String aboutVersion(String version) {
    return 'व्हर्जन $version';
  }

  @override
  String get amountHidden => 'रक्कम लपवलेली आहे';

  @override
  String get suggestionNo => 'नाही';

  @override
  String get suggestionStop => 'हे बंद करा';

  @override
  String get suggestionStopLabel => 'अशा सूचना बंद करा';

  @override
  String get pinAgain => 'आता तुम्ही पुन्हा PIN टाकू शकता';

  @override
  String get iconCoffee => 'कॉफी';

  @override
  String get iconCar => 'कार';

  @override
  String get iconFuel => 'पेट्रोल';

  @override
  String get iconTravel => 'प्रवास';

  @override
  String get iconClothes => 'कपडे';

  @override
  String get iconPhone => 'फोन';

  @override
  String get iconFitness => 'फिटनेस';

  @override
  String get iconEducation => 'शिक्षण';

  @override
  String get iconChildren => 'मुले';

  @override
  String get iconPets => 'पाळीव प्राणी';

  @override
  String get iconGiving => 'दान';

  @override
  String get iconGames => 'गेम्स';

  @override
  String get iconSubscriptions => 'सबस्क्रिप्शन';

  @override
  String get iconWork => 'काम';

  @override
  String get suggestions => 'सूचना';

  @override
  String get suggestionsIntro =>
      'तुम्ही नोंदवलेल्या माहितीवरून या फोनवरच तयार होतात. तुम्ही टॅप करेपर्यंत कोणतीही रक्कम सेव्ह होत नाही किंवा बदलत नाही.';

  @override
  String get suggestionsOnPhone => 'या फोनवरच तयार होतात';

  @override
  String get suggestionsAllOn => 'सर्व चालू';

  @override
  String get suggestionsAllOff => 'सर्व बंद';

  @override
  String suggestionsSomeOn(int count) {
    return '$count चालू';
  }

  @override
  String get suggestionsAdding => 'तुम्ही खर्च जोडता तेव्हा';

  @override
  String get suggestionsAhead => 'पुढचा विचार';

  @override
  String get suggestUsualHint => 'एका टॅपमध्ये जोडण्यासाठी तयार';

  @override
  String get suggestNotesHint => 'नोट आपोआप भरते आणि तिची कॅटेगरी निवडते';

  @override
  String get suggestBillsHint => 'खर्च बिलासारखा वाटला तर विचारते';

  @override
  String get suggestTwiceHint => 'तोच खर्च आधीच असेल तर सांगते';

  @override
  String get suggestLeavesHint => 'सेव्ह करण्याआधी दाखवते';

  @override
  String get suggestRangeHint => 'तुमच्या मागच्या महिन्यांवरून अंदाज';

  @override
  String get suggestMonthlyHint => 'त्यांची बिले बनवण्याचे सुचवते';

  @override
  String get suggestAmountsHint =>
      'बिले कॉपी करताना तुम्ही प्रत्यक्षात भरलेली रक्कम सुचवते';

  @override
  String get suggestYearlyHint => 'त्यांच्यासाठी बचत करण्याची आठवण करून देते';

  @override
  String get suggestUsual => 'तुमचे नेहमीचे खर्च';

  @override
  String get suggestNotes => 'कॅटेगरी आणि नोट्स';

  @override
  String get suggestBills => 'दोनदा धरलेली बिले';

  @override
  String get suggestTwice => 'दोनदा जोडलेले खर्च';

  @override
  String get suggestLeaves => 'खर्चानंतर किती उरेल';

  @override
  String get suggestRange => 'महिन्याच्या शेवटी किती उरेल';

  @override
  String get suggestMonthly => 'पुन्हा पुन्हा येणारे खर्च';

  @override
  String get suggestAmounts => 'बिलांच्या रकमा';

  @override
  String get suggestYearly => 'वार्षिक खर्च';

  @override
  String get suggestionsStop => 'हे बंद करा';

  @override
  String get suggestionsStopAll => 'सूचना बंद करा';

  @override
  String get suggestionsStopped => 'यापुढे हे दिसणार नाही.';

  @override
  String get suggestionsAskAgain =>
      'ज्यांना मी “नाही” म्हटले त्यांच्याबद्दल पुन्हा विचारा';

  @override
  String get suggestionsAsksAgain => 'Spendlight याबद्दल पुन्हा विचारू शकते.';

  @override
  String get stopUsual => 'नेहमीचे खर्च दाखवणे बंद करा';

  @override
  String get stopCategories => 'कॅटेगरी सुचवणे बंद करा';

  @override
  String get stopNotes => 'नोट्स सुचवणे बंद करा';

  @override
  String get stopBills => 'बिलांबद्दल विचारणे बंद करा';

  @override
  String get usual => 'नेहमीचे';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'कारण मागच्या $within दिवसांपैकी $days दिवस तुम्ही हे जोडले होते.';
  }

  @override
  String get usualHide => 'हे लपवा';

  @override
  String billTick(String name) {
    return '$name: भरले म्हणून नोंदवा';
  }

  @override
  String billTickHint(String date) {
    return 'भरायची तारीख $date, आधीच धरलेले बिल';
  }

  @override
  String get billTickHintNoDate => 'बाकी बिल, आधीच धरलेले';

  @override
  String billTicked(String name) {
    return '$name: भरले';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. तुम्ही हेच $time लाही जोडले होते.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. त्या दिवसासाठी हेच आधीपासून आहे.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. $name: $amount चे बिल भरले म्हणून नोंदवलेले आहे.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date रोजी तुम्ही $amount जोडले, कॅटेगरी: $category. ते याच बिलाचे होते का: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date रोजी तुम्ही $amount जोडले, कॅटेगरी: $category. ते याचेच होते का: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'कारण $amount चे बिल अजून बाकी आहे, त्यामुळे दोन्ही धरले जात आहेत.';
  }

  @override
  String get countedTwiceYes => 'हो, तोच भरणा';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: भरले. वेगळा नोंदवलेला खर्च काढून टाकला.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '$note: मागच्या $count वेळा $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '$note: बहुतेक वेळा $category';
  }

  @override
  String noteWord(String word) {
    return '“$word” या शब्दामुळे';
  }

  @override
  String noteNotFor(String note) {
    return 'यासाठी नाही: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'या महिन्यात “$note” चे आणखी $count खर्च या कॅटेगरीत आहेत: $from',
      one: 'या महिन्यात “$note” चा आणखी 1 खर्च या कॅटेगरीत आहे: $from',
      zero: 'या महिन्यात “$note” चे आणखी $count खर्च या कॅटेगरीत आहेत: $from',
    );
    return 'कॅटेगरी आता $to. $_temp0.';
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
      other: '$month मध्ये “$note” चे आणखी $count खर्च या कॅटेगरीत आहेत: $from',
      one: '$month मध्ये “$note” चा आणखी 1 खर्च या कॅटेगरीत आहे: $from',
      zero: '$month मध्ये “$note” चे आणखी $count खर्च या कॅटेगरीत आहेत: $from',
    );
    return 'कॅटेगरी आता $to. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तेही हलवा',
      one: 'तोही हलवा',
      zero: 'तेही हलवा',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count हलवले, आता कॅटेगरी: $to';
  }

  @override
  String leaves(String amount) {
    return '$amount उरतील';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'उद्यापासून रोज अंदाजे $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'शिल्लक रकमेपेक्षा $amount जास्त';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'हे पैसे या ध्येयातून जातील: $goal. या महिन्यातून काहीही जाणार नाही.';
  }

  @override
  String get search => 'शोधा';

  @override
  String get searchHint => 'नोट, बिल किंवा रक्कम शोधा';

  @override
  String get searchOften => 'नेहमीचे';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सापडले',
      one: '1 सापडला',
      zero: '$count सापडले',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. शेवटचा: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. शेवटचा: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” साठी काही सापडले नाही';
  }

  @override
  String get searchNothingHint =>
      'काही अक्षरे पुरेशी आहेत. कॅटेगरी किंवा महिनाही शोधता येतो.';

  @override
  String get searchClear => 'शोध पुसा';

  @override
  String get searchOver => 'जास्त,अधिक,वर,jast,jasta,adhik,var';

  @override
  String get searchUnder => 'कमी,खाली,आत,kami,khali,aat';

  @override
  String get addAgain => 'आज पुन्हा जोडा';

  @override
  String useAmount(String amount) {
    return '$amount वापरा';
  }

  @override
  String get amountSameTwice => 'मागच्या 2 वेळा तुम्ही हेच भरले';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'मागच्या 3 रकमांमधील मधली: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'मागच्या वर्षी $month मध्ये इतकी होती';
  }

  @override
  String get alsoPaid => 'तुम्ही हेही भरले';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'सलग 3 महिने स्वतः जोडले';

  @override
  String monthly(String name, String amount, String day) {
    return '$name, दर महिन्याला $day तारखेच्या सुमारास अंदाजे $amount. याचे बिल बनवायचे?';
  }

  @override
  String get monthlyReason => 'कारण तुम्ही हे सलग 3 महिने जोडले.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, दर $count महिन्यांनी अंदाजे $amount. याचे बिल बनवायचे?';
  }

  @override
  String seldomReason(int count) {
    return 'कारण तुम्ही हे दर $count महिन्यांनी, सलग 3 वेळा जोडले.';
  }

  @override
  String get monthlyYes => 'बिल बनवा';

  @override
  String monthlyDone(String name) {
    return '$name: आता बिल झाले. शिल्लक रक्कम तीच राहते.';
  }

  @override
  String rangeLatest(int count) {
    return 'मागच्या $count महिन्यांप्रमाणे झाले, तर:';
  }

  @override
  String rangeEarlier(int count) {
    return 'आधीच्या $count महिन्यांप्रमाणे झाले, तर:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'शेवटी $low ते $high शिल्लक';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over जास्त खर्चापासून $left शिल्लक राहण्यापर्यंत';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low ते $high जास्त खर्च';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'त्या महिन्यांच्या शेवटच्या $days दिवसांत तुम्ही $low ते $high खर्च केले. तुमची बाकी बिले आधीच वजा केली आहेत.';
  }

  @override
  String rangeGoals(String amount) {
    return 'ध्येयांसाठी ठरवलेले $amount यातून अजून वजा केलेले नाहीत.';
  }

  @override
  String get rangeStop => 'हे दाखवणे बंद करा';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. पुढच्या वेळेसाठी दर महिन्याला थोडी बचत करायची?';
  }

  @override
  String get yearlyPaidReason =>
      'कारण विमा, फी आणि कर बहुतेक वेळा पुन्हा येतात.';

  @override
  String get yearlySave => 'यासाठी बचत करा';

  @override
  String get comingUp => 'पुढे येणारे खर्च';

  @override
  String coming(String name, String date, String amount) {
    return '$name: $date च्या सुमारास पुन्हा येऊ शकते. मागच्या वर्षी $amount लागले होते.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: $date च्या सुमारास पुन्हा येऊ शकते. मागच्या वेळी $amount लागले होते.';
  }

  @override
  String comingReason(String month) {
    return 'कारण तुम्ही हे मागच्या वर्षी $month मध्ये भरले होते.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'कारण तुम्ही हे या वर्षी $month मध्ये भरले होते.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'कारण तुम्ही हे मागची 2 वर्षे $month मध्ये भरले होते.';
  }

  @override
  String get comingNo => 'या वर्षी नाही';

  @override
  String comingNoTo(String name) {
    return 'या वर्षी नाही: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'यासाठी बचत करा: $name';
  }

  @override
  String get updates => 'अपडेट';

  @override
  String get updatesNewSign => 'नवीन व्हर्जन';

  @override
  String get updatesJustNow => 'नुकतेच अपडेट झाले';

  @override
  String get updatesChanged => 'काय बदलले ते पाहा';

  @override
  String get updatesContinue => 'पुढे जा';

  @override
  String updatesHave(String version, int megabytes) {
    return 'तुमच्याकडे $version आहे · $megabytes MB';
  }

  @override
  String get updatesNow => 'आता अपडेट करा';

  @override
  String get updatesDone => 'इन्स्टॉल करण्यासाठी तयार';

  @override
  String get updatesNew => 'नवीन व्हर्जन';

  @override
  String get updatesAsk => 'Spendlight ने अपडेट शोधायचे का?';

  @override
  String get updatesAskBody =>
      'ते दिवसातून साधारण एकदा GitHub ला सर्वात नवीन व्हर्जनबद्दल विचारते. तेव्हा GitHub ला तुमच्या फोनचा इंटरनेट पत्ता दिसतो, जसा कोणत्याही वेबसाइटला दिसतो. तुमच्याबद्दल किंवा तुमच्या पैशांबद्दल काहीही पाठवले जात नाही.';

  @override
  String get updatesYes => 'हो';

  @override
  String get updatesNo => 'नाही';

  @override
  String get updatesAnswered =>
      'हे तुम्ही “सेटिंग्ज” मध्ये “अपडेट” इथे बदलू शकता.';

  @override
  String updatesFound(String version) {
    return 'व्हर्जन $version आले आहे';
  }

  @override
  String get updatesStays => 'अपडेट फक्त ॲप बदलते. तुमचा डेटा तसाच राहतो.';

  @override
  String get updatesSee => 'नवीन काय आहे';

  @override
  String get updatesSkip => 'हे व्हर्जन वगळा';

  @override
  String get updatesSkipped =>
      'तुम्ही हे व्हर्जन वगळले आहे, त्यामुळे होमवर त्याचा उल्लेख नाही.';

  @override
  String get updatesInstall => 'इन्स्टॉल करा';

  @override
  String get updatesNewest => 'तुमच्याकडे सर्वात नवीन व्हर्जन आहे';

  @override
  String get updatesNever => 'Spendlight ने अजून नवीन व्हर्जन शोधलेले नाही.';

  @override
  String updatesLooked(String moment) {
    return 'शेवटचे तपासले: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'व्हर्जन $version मध्ये या फोनसाठी फाइल नाही';
  }

  @override
  String get updatesNotForPhoneBody =>
      'तुमच्याकडे असलेले व्हर्जन तुम्ही वापरत राहू शकता.';

  @override
  String get updatesCheck => 'आता तपासा';

  @override
  String get updatesLooking => 'नवीन व्हर्जन शोधत आहे';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytes पैकी $received MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent टक्के डाउनलोड झाले';
  }

  @override
  String get updatesMeanwhile =>
      'तोपर्यंत तुम्ही Spendlight वापरू शकता. हे पूर्ण होईपर्यंत ते उघडे ठेवा.';

  @override
  String get updatesChecking => 'फाइल तपासत आहे';

  @override
  String get updatesCheckingBody =>
      'ती पूर्ण असायला हवी आणि Spendlight कडूनच आलेली हवी.';

  @override
  String get updatesAllow => 'आधी तुमच्या फोनने याला परवानगी द्यायला हवी';

  @override
  String get updatesAllowBody =>
      'पुढच्या पेजवर Spendlight ला ॲप इन्स्टॉल करण्याची परवानगी द्या आणि मग परत या. ते ही परवानगी फक्त स्वतःच्या अपडेटसाठी वापरते.';

  @override
  String updatesInstalling(String version) {
    return 'व्हर्जन $version इन्स्टॉल होत आहे';
  }

  @override
  String get updatesInstallingBody =>
      'इन्स्टॉल करण्याआधी तुमचा फोन तुम्हाला विचारेल. मग Spendlight बंद होईल आणि तुमचा डेटा तसाच राहील.';

  @override
  String get updatesOnGitHub => 'GitHub वर आणखी पाहा';

  @override
  String get updatesNoNotes => 'या व्हर्जनबद्दल काही लिहिलेले नाही.';

  @override
  String get updatesTurnOn => 'अपडेट शोधा';

  @override
  String get updatesTurnOnHint => 'दिवसातून साधारण एकदा, ॲप उघडे असताना';

  @override
  String get updatesPrivacy =>
      'अपडेट GitHub वरून येतात. तेव्हा GitHub ला तुमच्या फोनचा इंटरनेट पत्ता दिसतो, जसा कोणत्याही वेबसाइटला दिसतो. तुमच्याबद्दल किंवा तुमच्या पैशांबद्दल काहीही पाठवले जात नाही.';

  @override
  String get updatesBackup => 'आधी बॅकअप सेव्ह करा';

  @override
  String get updatesBackupHint => 'मागच्या आठवड्यातला एकही Google बॅकअप नाही';

  @override
  String get updatesElsewhere =>
      'Spendlight ची ही कॉपी अपडेट शोधत नाही. जिथून ती इन्स्टॉल केली, तिथूनच नवीन व्हर्जन येतात.';

  @override
  String get updatesOffline =>
      'कनेक्शन नाही. इंटरनेट तपासा आणि पुन्हा प्रयत्न करा.';

  @override
  String get updatesTooOften =>
      'या नेटवर्कवरून GitHub ला खूप वेळा विचारले गेले आहे. एका तासाने पुन्हा प्रयत्न करा.';

  @override
  String get updatesUnexpected => 'ते झाले नाही. नंतर पुन्हा प्रयत्न करा.';

  @override
  String get updatesWrongFile =>
      'फाइल खराब होती किंवा Spendlight ची नव्हती, त्यामुळे ती हटवली. काहीही इन्स्टॉल झाले नाही. पुन्हा प्रयत्न करा.';

  @override
  String get updatesNoRoom =>
      'या फोनवर पुरेशी जागा नाही. थोडी जागा मोकळी करा, मग पुन्हा प्रयत्न करा.';

  @override
  String get updatesBlocked =>
      'तुमच्या फोनने ते इन्स्टॉल केले नाही. पुन्हा प्रयत्न करा. हा फोन दुसरे कोणी सांभाळत असेल, तर त्यांना विचारा.';

  @override
  String get updatesConflict =>
      'तुमच्या फोननुसार हे व्हर्जन तुमच्याकडे असलेल्या व्हर्जनशी जुळत नाही. तुमचा डेटा सुरक्षित आहे. ॲप अनइन्स्टॉल करू नका, कारण त्यामुळे तुमचा डेटा हटवला जातो. कृपया “Spendlight विषयी” या पेजवरून हे कळवा.';

  @override
  String get updatesIncompatible =>
      'हे व्हर्जन या फोनवर चालत नाही, त्यामुळे त्याची फाइल हटवली. तुमच्याकडे असलेले व्हर्जन तुम्ही वापरत राहू शकता.';

  @override
  String get updatesBusy =>
      'तुमचा फोन अजून मागच्या प्रयत्नातच आहे. एक मिनिट थांबा, मग पुन्हा प्रयत्न करा.';

  @override
  String get settingsAbout => 'ॲपविषयी';

  @override
  String get live => 'समोर ठेवलेला खर्च';

  @override
  String get liveKeep => 'समोर ठेवा';

  @override
  String get liveKeepHint => 'किती खर्च झाला ते नोटिफिकेशनमध्ये दिसेल';

  @override
  String get liveOn => 'आता समोर आहे';

  @override
  String get liveOnHint => 'आता समोर आहे. संपवण्यासाठी टॅप करा';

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
    return '$budget पैकी $spent खर्च';
  }

  @override
  String get liveEnd => 'संपवा';

  @override
  String get liveShopping => 'शॉपिंग';

  @override
  String get liveShoppingHint => 'फक्त आतापुरती लिमिट';

  @override
  String get liveShoppingBody =>
      'आतापासून तुम्ही जोडलेले खर्च यात मोजले जातात. तुमच्या इतर लिमिट तशाच राहतात.';

  @override
  String get liveLimit => 'आतापुरती लिमिट';

  @override
  String get liveShows =>
      'तुम्ही इतर ॲप वापरत असताना एक नोटिफिकेशन हे दाखवते, Spendlight लॉक असतानाही. तुमची स्क्रीन पाहणारे कोणीही ते वाचू शकते. तेव्हा ते तुमच्या एन्क्रिप्टेड डेटाच्या बाहेर ठेवले जाते.';

  @override
  String liveEndsAfter(String date) {
    return '“संपवा” वर टॅप केल्यावर किंवा स्वाइप करून काढल्यावर ते संपते, आणि $date नंतर आपोआप.';
  }

  @override
  String get liveEndsTonight =>
      '“संपवा” वर टॅप केल्यावर किंवा स्वाइप करून काढल्यावर ते संपते, आणि मध्यरात्री आपोआप.';

  @override
  String get liveLock => 'लॉक स्क्रीनवर दाखवा';

  @override
  String get liveLockHint => 'नाहीतर फोन लॉक असताना ते दिसत नाही';

  @override
  String get liveReplaces => 'आता जे समोर आहे ते यामुळे संपेल.';

  @override
  String get liveAppHides =>
      '“सेटिंग्ज” मध्ये “रकमा लपवा” चालू आहे, त्यामुळे कोणतीही रक्कम दिसत नाही.';

  @override
  String get liveBlocked =>
      'तुमचा फोन Spendlight ला हे दाखवू देत नाही. फोनच्या सेटिंगमध्ये नोटिफिकेशनला परवानगी द्या, मग पुन्हा प्रयत्न करा.';

  @override
  String get liveOver => 'हे संपले आहे, त्यामुळे समोर ठेवण्यासारखे काही नाही.';

  @override
  String get numberKeys => 'नंबरची बटणे';

  @override
  String get typeLine => 'एका ओळीत लिहा';

  @override
  String get lineExample => 'चहा 20';

  @override
  String get lineLabel => 'काय घेतले आणि कितीला';

  @override
  String get lineUsual => 'टॅप करताच जोडले जाईल';

  @override
  String get lineOther => 'दुसरी कॅटेगरी?';

  @override
  String get lineNewWord =>
      'नवीन शब्द. कॅटेगरीवर टॅप करून सेव्ह करा, ती लक्षात राहील.';

  @override
  String get lineNeedsAmount => 'सेव्ह करण्यासाठी रक्कम लिहा';

  @override
  String lineUnclear(String sign) {
    return 'यातली रक्कम कोणती? तिच्या आधी $sign लिहा.';
  }

  @override
  String get allCategories => 'सर्व';

  @override
  String get split => 'वाटून घ्या';

  @override
  String get startWithout => 'खात्याशिवाय सुरू करा';

  @override
  String get lastStep => 'शेवटची पायरी';

  @override
  String get protectTitle => 'तुमचा हिशोब सुरक्षित ठेवा';

  @override
  String get protectBody =>
      'या ॲपला लॉक असणे चांगले. रकमा फक्त तुम्हालाच दिसतील.';

  @override
  String get fingerprintOrFace => 'फिंगरप्रिंट किंवा चेहरा';

  @override
  String get fingerprintHint => 'स्पर्श करताच उघडते';

  @override
  String digitPin(int digits) {
    return '$digits अंकी PIN';
  }

  @override
  String get digitPinHint => 'फिंगरप्रिंट चालत नाही तेव्हा';

  @override
  String get turnOnLock => 'लॉक चालू करा';

  @override
  String get touchOrPin => 'सेन्सरला स्पर्श करा किंवा तुमचा PIN टाका';

  @override
  String get homeUsual => 'तुम्ही नेहमी घेता ते दाखवा';

  @override
  String get homeUsualHint =>
      'नाव आणि किमतीसह तीन गोष्टींपर्यंत, एका टॅपने जोडण्यासाठी';

  @override
  String get homeWithoutPin => 'PIN शिवाय जोडा';

  @override
  String get homeWithoutPinHint =>
      'मग हा अनलॉक केलेला फोन ज्याच्याकडे आहे तो इथे खर्च जोडू शकतो, पण Spendlight उघडू शकत नाही';

  @override
  String get homeAdded => 'जोडले';

  @override
  String homeAddedWhat(String what) {
    return 'जोडले: $what';
  }

  @override
  String get homeWaiting => 'उरले, नवीन खर्चाशिवाय';

  @override
  String get homeAddHow => 'काय घेतले आणि कितीला ते लिहा';

  @override
  String get homeAddPick => 'सेव्ह करण्यासाठी कॅटेगरीवर टॅप करा';

  @override
  String homeAddOn(String category) {
    return '$category, आज';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खर्च जोडले',
      one: '1 खर्च जोडला',
      zero: '0 खर्च जोडले',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'होम स्क्रीनवरचा एक खर्च वाचता आला नाही. कृपया तो पुन्हा जोडा.';

  @override
  String liveWaiting(String text) {
    return '$text, नवीन खर्चाशिवाय';
  }

  @override
  String get cloudHow => 'तो कसा उघडावा?';

  @override
  String get cloudHowBody => 'प्रत्येक नवीन फोनवर ते एकदा लागते.';

  @override
  String get cloudHowRow => 'तो कसा उघडतो';

  @override
  String get cloudPinEasy => 'लक्षात ठेवायला सोपा';

  @override
  String get cloudPinOpens => 'तुमच्या Google खात्याने आणि या PIN ने उघडतो';

  @override
  String get cloudPinLost => 'विसरलात? ॲपमध्येच रीसेट करता येतो';

  @override
  String get cloudPinSeen => 'बॅकअप चालवणारे लोक तत्त्वतः तो उघडू शकतात';

  @override
  String get cloudPinPhones =>
      'आधी तुमच्या इतर फोनवर Spendlight अपडेट करा. कोणी नवीन PIN मागितला, तर जुनी आवृत्ती तुम्हाला सांगू शकत नाही.';

  @override
  String get cloudPasswordStrong => 'सर्वात मजबूत';

  @override
  String get cloudPasswordOnly => 'पासवर्डशिवाय तो कोणीही उघडू शकत नाही';

  @override
  String get cloudPasswordLost =>
      'विसरलात तर गेला, तो कोणीही रीसेट करू शकत नाही';

  @override
  String get cloudOnlyPassword =>
      'सध्या फक्त पासवर्ड निवडता येतो. दुसऱ्या दिवशी पुन्हा प्रयत्न करा.';

  @override
  String get cloudPin => 'तुमचा बॅकअप PIN';

  @override
  String cloudPinBody(int digits) {
    return 'बॅकअपसाठी तुम्ही निवडलेले $digits अंक';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other:
          'खूप वेळा चुकीचा PIN टाकला गेला. $hours तासांनी पुन्हा प्रयत्न करा.',
      one: 'खूप वेळा चुकीचा PIN टाकला गेला. 1 तासाने पुन्हा प्रयत्न करा.',
      zero: 'खूप वेळा चुकीचा PIN टाकला गेला. आता पुन्हा प्रयत्न करा.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 वेळा चुकीचा PIN टाकला गेला. आता या PIN ने काहीही उघडणार नाही, म्हणून नवीन PIN लागेल.';

  @override
  String cloudPinBusy(String time) {
    return 'दुसरा फोन बॅकअप उघडण्याचा प्रयत्न करत आहे. $time थांबा.';
  }

  @override
  String get cloudPinBusyOften =>
      'दुसरा फोन पुन्हा पुन्हा बॅकअप उघडण्याचा प्रयत्न करत आहे. नंतर या.';

  @override
  String get cloudBusyLock =>
      'दुसरा फोन बॅकअप उघडण्याचा प्रयत्न करत आहे. 2 मिनिटांनी पुन्हा प्रयत्न करा.';

  @override
  String get cloudPinForgot => 'बॅकअप PIN विसरलात';

  @override
  String get cloudHasPhone => 'बॅकअप असलेला फोन तुमच्याकडे आहे';

  @override
  String cloudHasPhoneBody(String path) {
    return 'त्या फोनवर: $path. जुना PIN लागत नाही, फक्त तुमचे बोट किंवा ॲपचा PIN.';
  }

  @override
  String get cloudNoPhone => 'बॅकअप असलेला फोन तुमच्याकडे नाही';

  @override
  String get cloudNoPhoneBody =>
      'इथे नवीन PIN मागा. 3 दिवसांनी तुम्ही तो निवडू शकता.';

  @override
  String get cloudNoPhoneTold =>
      'तोपर्यंत हा बॅकअप असलेल्या तुमच्या इतर फोनना कळवले जाते, आणि ते हे थांबवू शकतात.';

  @override
  String get cloudAskPin => 'नवीन PIN मागा';

  @override
  String get cloudShutNote =>
      '10 वेळा चुकीचा PIN टाकल्यावर बॅकअप एक दिवस उघडत नाही.';

  @override
  String get cloudAsked => 'तुम्ही नवीन PIN मागितला आहे';

  @override
  String cloudAskedFrom(String moment) {
    return 'तो इथून निवडता येईल: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 दिवस पूर्ण झाले. आधी बॅकअपमध्ये काय आहे ते दिसेल, मग नवीन PIN निवडा.';

  @override
  String get cloudChoosePin => 'नवीन PIN निवडा';

  @override
  String get cloudAskedStopped =>
      'हा बॅकअप असलेल्या दुसऱ्या फोनने ते थांबवले. तुम्ही पुन्हा मागू शकता.';

  @override
  String cloudAskedOther(String moment) {
    return 'दुसरा फोन आधीच नवीन PIN ची वाट पाहत आहे. त्याने मागितला: $moment. इथे मागितल्यास त्या फोनला पुन्हा सुरुवात करावी लागेल.';
  }

  @override
  String get cloudAskedReplaced =>
      'त्यानंतर दुसऱ्या फोनने नवीन PIN मागितला, म्हणून तुमचे 3 दिवस आता मोजले जाणार नाहीत.';

  @override
  String get cloudAskedOver =>
      'तुम्ही मागितल्यानंतर कोणीतरी नवीन PIN निवडला आहे. ते तुम्हीच असाल, तर मागे जाऊन तोच टाका.';

  @override
  String get cloudIsYours => 'हा तुमचा बॅकअप आहे का?';

  @override
  String get cloudIsYoursBody =>
      'तारखा आणि आकडे पाहा. तुमचे Google खाते असलेल्या दुसऱ्या कोणी इथे वेगळा बॅकअप ठेवलेला असू शकतो.';

  @override
  String get cloudIsMine => 'हो, हा माझा आहे';

  @override
  String get cloudNotMine => 'नाही, माझा नाही';

  @override
  String get cloudOpensNothing =>
      'याने कोणताही बॅकअप उघडत नाही. क्लाउड बॅकअप हटवा आणि नवीन सुरू करा.';

  @override
  String get cloudNewPin => 'बॅकअप PIN';

  @override
  String get cloudPinChanged => 'बॅकअप PIN सेट झाला';

  @override
  String get cloudUnsurePin =>
      'नेमक्या चुकीच्या वेळी कनेक्शन तुटले. आता जुना किंवा नवीन PIN लागू असू शकतो. इंटरनेट आल्यावर पुन्हा प्रयत्न करा.';

  @override
  String get cloudUnchecked => 'तुमचा नवीन PIN अजून तपासलेला नाही';

  @override
  String get cloudUncheckedBody =>
      'याने बॅकअप उघडतो का हे हा फोन अजून तपासू शकला नाही. तोपर्यंत जुना PIN किंवा पासवर्ड लक्षात ठेवा.';

  @override
  String get cloudCheckNow => 'आता तपासा';

  @override
  String get cloudPinFailed =>
      'नवीन PIN ने बॅकअप उघडत नाही. आता दुसरा PIN किंवा पासवर्ड निवडा, नाहीतर कोणताही नवीन फोन तो उघडू शकणार नाही.';

  @override
  String get cloudPinUndone =>
      'PIN सेट होऊ शकला नाही. तुमचा बॅकअप पासवर्ड अजूनही चालतो.';

  @override
  String get cloudPinTaken =>
      'त्याच क्षणी दुसऱ्या कोणी हा PIN वापरून पाहिला, म्हणून तो सुरक्षित नाही. वेगळा निवडा.';

  @override
  String get cloudForeign =>
      'बॅकअपचा PIN तुमची किल्ली नसलेल्या कोणीतरी सेट केला आहे. तो काढण्यासाठी तुमचा स्वतःचा निवडा.';

  @override
  String get cloudForeignGo => 'दुसरे लॉक काढा';

  @override
  String get cloudForeignBody =>
      'आता चालणारा PIN तुमच्या बॅकअपच्या किल्लीशिवाय सेट झाला आहे, म्हणजे बॅकअप असलेल्या फोनवरून नाही. हा फोन तो काढून तुमचा सेट करू शकतो. तुमचे बॅकअप राहतील. तुमच्या Google खात्याचा पासवर्डही बदला.';

  @override
  String get cloudWish => 'कोणीतरी नवीन बॅकअप PIN मागितला आहे';

  @override
  String cloudWishBody(String asked, String due) {
    return 'मागितला: $asked\nतुमचा बॅकअप इथून उघडेल: $due\nते तुम्ही नसाल, तर हे थांबवा आणि तुमच्या Google खात्याचा पासवर्ड बदला.';
  }

  @override
  String get cloudWishStop => 'हे थांबवा';

  @override
  String get cloudWishStopped => 'थांबवले. PIN आहे तोच राहील.';

  @override
  String get cloudOther => 'बॅकअप आता वेगळ्या प्रकारे उघडतो';

  @override
  String get cloudOtherBody =>
      'त्याचा PIN किंवा पासवर्ड दुसऱ्या फोनवर बदलला गेला. ते तुम्ही होतात का?';

  @override
  String get cloudOtherYes => 'हो, तो मीच होतो';

  @override
  String get cloudOtherNo => 'नाही, नवीन निवडा';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count वेळा चुकीचा PIN टाकला गेला',
      one: '1 वेळा चुकीचा PIN टाकला गेला',
      zero: '$count वेळा चुकीचा PIN टाकला गेला',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'तुमचा बॅकअप उघडू पाहणाऱ्या दुसऱ्या फोनवर. ते तुम्ही नसाल, तर PIN बदला.';

  @override
  String get occasionsAll => 'सर्व तारखा';

  @override
  String occasionsAllBody(String year) {
    return 'सण आणि तुमचे कार्यक्रम, $year पर्यंत';
  }

  @override
  String get festivalsFilled => 'तारखा आपोआप येतात';

  @override
  String get festivalsFilledBody => 'Event Counter मधल्याच तपासलेल्या यादीतून';

  @override
  String get festivalsWhose => 'कोणते सण';

  @override
  String get festivalsWhoseBody =>
      'कोणाचे सण दिसावेत ते निवडा. तुम्ही स्वतः ठरवलेले नेहमी दिसते.';

  @override
  String get festivalsNobody => 'कोणतेही नाही';

  @override
  String get festivalsNothing =>
      'तुम्ही कोणाचे सण साजरे करता ते निवडा, किंवा स्वतःचा कार्यक्रम जोडा.';

  @override
  String get festivalPlan => 'प्लॅन करा';

  @override
  String get festivalSave => 'यासाठी बचत करा';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount ठरवले';
  }

  @override
  String festivalAround(String date) {
    return 'साधारण $date';
  }

  @override
  String festivalExpected(String date) {
    return '$date, अंदाजे';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस',
      one: 'उद्या',
      zero: 'आज',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'मागच्या वेळी तुमचा खर्च';

  @override
  String get againTitle => 'पुन्हा तेच ठरवायचे?';

  @override
  String againWith(String amount) {
    return '$amount मध्ये प्लॅन करा';
  }

  @override
  String get againPlain => 'यांचा प्लॅन करा';

  @override
  String get againEmpty => 'रिकामे सुरू करा';

  @override
  String get againNothing => 'मागच्या वेळी काही भरले नाही';

  @override
  String againOffer(String amount) {
    return 'मागच्या वेळी $amount खर्च झाले. प्रत्येक रक्कम बदलता येते.';
  }

  @override
  String get againEdit => 'नाव किंवा दिवस बदला';

  @override
  String againDone(String name) {
    return '$name: प्लॅन झाला';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month पर्यंत दर महिन्याला $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हा महिना धरून $count महिने.',
      one: 'यासाठी फक्त हाच महिना उरला आहे.',
      zero: 'आता एकही महिना उरलेला नाही.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'हे $years वर्षांतून एकदा येते, म्हणून आतापासून सुरू करणे चांगले.';
  }

  @override
  String get earlyNoBudget => 'आधी बजेट ठरवा';

  @override
  String get earlyNoBudgetBody =>
      'ॲप कधीही मनाने रक्कम ठरवत नाही. तुमच्या बजेटवरून दर महिन्याला किती बाजूला ठेवायचे ते सांगते.';

  @override
  String get earlyBudget => 'बजेट ठरवा';

  @override
  String get earlyChange => 'रक्कम बदला';

  @override
  String earlySetAside(String amount, String month) {
    return '$month साठी $amount बाजूला ठेवा';
  }

  @override
  String earlyDone(String month) {
    return '$month चा भाग बाजूला ठेवला आहे.';
  }

  @override
  String get earlyOtherGoal => 'असलेले ध्येय वापरा';

  @override
  String earlyGoalLess(String amount) {
    return 'ध्येयाची रक्कम अजून $amount आहे';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'या कार्यक्रमासाठी $amount लागतील.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'ते $amount करा';
  }

  @override
  String get earlySaved => 'आतापर्यंतची बचत';

  @override
  String get monthFestivals => 'या महिन्यातील सण';

  @override
  String monthFestivalsIn(String month) {
    return 'सण: $month';
  }

  @override
  String get sectionFestivals => 'सण';

  @override
  String get sectionFestivalsHint =>
      'तुमचा प्लॅन, आणि त्यासाठी काय बाजूला ठेवले आहे';

  @override
  String get festivalKept => 'बाजूला ठेवले';

  @override
  String get festivalKeep => 'बाजूला ठेवा';

  @override
  String get festivalLikeLast => 'मागच्या वेळेइतके?';

  @override
  String get festivalsKeptNote => 'सणांचे पैसे आधीच बाजूला ठेवले आहेत';

  @override
  String keepTitle(String name) {
    return 'बाजूला ठेवा: $name';
  }

  @override
  String get keepBody =>
      'हे या कार्यक्रमाच्या ध्येयात जाते, म्हणून या महिन्यात खर्चासाठी उरत नाही.';

  @override
  String keepAmount(String amount) {
    return '$amount बाजूला ठेवा';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: योग्य तारीख $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: अंदाजे तारीख $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'तुमचा प्लॅन $date चा आहे. योग्य दिवशी हलवायचा?';
  }

  @override
  String get festivalMoveDo => 'तारीख बदला';

  @override
  String get festivalMoveKeep => 'माझी तारीख ठेवा';

  @override
  String festivalMoved(String name, String date) {
    return '$name: आता $date';
  }

  @override
  String get festivalDayKnown => 'हा दिवस सणांच्या तपासलेल्या यादीतून आहे.';

  @override
  String get festivalDayExpected =>
      'हा दिवस अंदाजे आहे, अजून जाहीर झालेला नाही, म्हणून बदलू शकतो.';

  @override
  String festivalDayOpen(String date) {
    return 'आत्ता एवढेच माहीत आहे: $date. एखाद्या दिवसाने सुरू करा, नंतर बदलता येईल.';
  }

  @override
  String get suggestFestivals => 'सणांसाठी मदत';

  @override
  String get suggestFestivalsHint =>
      'मागच्या वेळचा खर्च, बाजूला ठेवायचे पैसे आणि योग्य दिवस';

  @override
  String get festivalsOfTelugu => 'तेलुगू';

  @override
  String get festivalsOfTamil => 'तमिळ';

  @override
  String get festivalsOfKannada => 'कन्नड';

  @override
  String get festivalsOfMalayalam => 'मल्याळम';

  @override
  String get festivalsOfMarathi => 'मराठी';

  @override
  String get festivalsOfBengali => 'बंगाली';

  @override
  String get festivalsOfHindi => 'हिंदी';

  @override
  String get festivalsOfSikh => 'शीख';

  @override
  String get festivalsOfIslam => 'इस्लाम';

  @override
  String get festivalsOfChristian => 'ख्रिश्चन';

  @override
  String get festivalsOfBuddhist => 'बौद्ध';

  @override
  String get festivalsOfJain => 'जैन';

  @override
  String get festivalsOfIndia => 'संपूर्ण भारत';

  @override
  String get festivalsOfWorld => 'संपूर्ण जग';

  @override
  String get festivalUgadi => 'उगादी';

  @override
  String get festivalGudiPadwa => 'गुढीपाडवा';

  @override
  String get festivalRamaNavami => 'रामनवमी';

  @override
  String get festivalMahavirJayanti => 'महावीर जयंती';

  @override
  String get festivalAkshayaTritiya => 'अक्षय्य तृतीया';

  @override
  String get festivalBuddhaPurnima => 'बुद्ध पौर्णिमा';

  @override
  String get festivalRathYatra => 'रथयात्रा';

  @override
  String get festivalBonalu => 'बोनालू';

  @override
  String get festivalVaralakshmiVratam => 'वरलक्ष्मी व्रत';

  @override
  String get festivalRakshaBandhan => 'रक्षाबंधन';

  @override
  String get festivalJanmashtami => 'जन्माष्टमी';

  @override
  String get festivalHartalikaTeej => 'हरतालिका तृतीया';

  @override
  String get festivalGaneshChaturthi => 'गणेश चतुर्थी';

  @override
  String get festivalBathukamma => 'बतुकम्मा';

  @override
  String get festivalNavratri => 'नवरात्री';

  @override
  String get festivalDurgaPuja => 'दुर्गा पूजा';

  @override
  String get festivalDasara => 'दसरा';

  @override
  String get festivalKarwaChauth => 'करवा चौथ';

  @override
  String get festivalDiwali => 'दिवाळी';

  @override
  String get festivalBhaiDooj => 'भाऊबीज';

  @override
  String get festivalChhathPuja => 'छठ पूजा';

  @override
  String get festivalGuruNanakJayanti => 'गुरू नानक जयंती';

  @override
  String get festivalGuruGobindSinghJayanti => 'गुरू गोविंद सिंग जयंती';

  @override
  String get festivalVasantPanchami => 'वसंत पंचमी';

  @override
  String get festivalMahaShivaratri => 'महाशिवरात्री';

  @override
  String get festivalHoli => 'होळी';

  @override
  String get festivalSankranti => 'मकर संक्रांत';

  @override
  String get festivalPongal => 'पोंगल';

  @override
  String get festivalTamilNewYear => 'तमिळ नववर्ष';

  @override
  String get festivalVishu => 'विषू';

  @override
  String get festivalVaisakhi => 'बैसाखी';

  @override
  String get festivalPohelaBoishakh => 'पोइला बैशाख';

  @override
  String get festivalOnam => 'ओणम';

  @override
  String get festivalRamadan => 'रमजान';

  @override
  String get festivalEidAlFitr => 'ईद-उल-फित्र';

  @override
  String get festivalEidAlAdha => 'बकरी ईद';

  @override
  String get festivalAshura => 'मोहरम';

  @override
  String get festivalMilad => 'ईद-ए-मिलाद';

  @override
  String get festivalGoodFriday => 'गुड फ्रायडे';

  @override
  String get festivalEaster => 'ईस्टर';

  @override
  String get festivalLunarNewYear => 'चिनी नववर्ष';

  @override
  String get festivalHanukkah => 'हनुक्का';

  @override
  String get festivalParsiNewYear => 'पारशी नववर्ष';

  @override
  String get festivalMothersDay => 'मातृदिन';

  @override
  String get festivalFathersDay => 'पितृदिन';

  @override
  String get festivalNewYear => 'नवीन वर्ष';

  @override
  String get festivalRepublicDay => 'प्रजासत्ताक दिन';

  @override
  String get festivalValentinesDay => 'व्हॅलेंटाईन डे';

  @override
  String get festivalWomensDay => 'महिला दिन';

  @override
  String get festivalAmbedkarJayanti => 'आंबेडकर जयंती';

  @override
  String get festivalMaharashtraDay => 'महाराष्ट्र दिन';

  @override
  String get festivalTelanganaDay => 'तेलंगणा स्थापना दिन';

  @override
  String get festivalIndependenceDay => 'स्वातंत्र्य दिन';

  @override
  String get festivalTeachersDay => 'शिक्षक दिन';

  @override
  String get festivalKannadaRajyotsava => 'कन्नड राज्योत्सव';

  @override
  String get festivalKeralaPiravi => 'केरळ स्थापना दिन';

  @override
  String get festivalChildrensDay => 'बालदिन';

  @override
  String get festivalChristmas => 'ख्रिसमस';

  @override
  String get festivalMedaramJatara => 'मेडारम जत्रा';

  @override
  String get festivalMahamaham => 'महामहम';

  @override
  String get festivalMahamastakabhisheka => 'महामस्तकाभिषेक';

  @override
  String get festivalKumbhHaridwar => 'कुंभमेळा, हरिद्वार';

  @override
  String get festivalKumbhNashik => 'कुंभमेळा, नाशिक';

  @override
  String get festivalKumbhPrayagraj => 'कुंभमेळा, प्रयागराज';

  @override
  String get festivalKumbhUjjain => 'कुंभमेळा, उज्जैन';

  @override
  String get festivalPushkaraluBhima => 'भीमा पुष्कर';

  @override
  String get festivalPushkaraluGanga => 'गंगा पुष्कर';

  @override
  String get festivalPushkaraluGodavari => 'गोदावरी पुष्कर';

  @override
  String get festivalPushkaraluKaveri => 'कावेरी पुष्कर';

  @override
  String get festivalPushkaraluKrishna => 'कृष्णा पुष्कर';

  @override
  String get festivalPushkaraluNarmada => 'नर्मदा पुष्कर';

  @override
  String get festivalPushkaraluPranahita => 'प्राणहिता पुष्कर';

  @override
  String get festivalPushkaraluPushkaravahini => 'पुष्करवाहिनी पुष्कर';

  @override
  String get festivalPushkaraluSaraswati => 'सरस्वती पुष्कर';

  @override
  String get festivalPushkaraluSindhu => 'सिंधू पुष्कर';

  @override
  String get festivalPushkaraluTungabhadra => 'तुंगभद्रा पुष्कर';

  @override
  String get festivalPushkaraluYamuna => 'यमुना पुष्कर';

  @override
  String liveOf(String budget) {
    return '$budget पैकी';
  }

  @override
  String get liveSpentWord => 'खर्च';

  @override
  String liveOverBy(String amount) {
    return '$amount जास्त';
  }

  @override
  String liveNext(String cost) {
    return 'पुढचा: $cost';
  }

  @override
  String get liveDetails => 'शेवटचे खर्च दाखवा';

  @override
  String get liveDetailsHint => 'नाव आणि रकमेसह, तीनपर्यंत';

  @override
  String get liveDetailsNextHint => 'नाव आणि रकमेसह तीनपर्यंत, आणि पुढचा खर्च';

  @override
  String get liveWaitingRest => 'नवीन खर्चाशिवाय';

  @override
  String get widgetAdd => 'जोडा';

  @override
  String get widgetTodayAbout => 'आज अजून किती खर्च करू शकता';

  @override
  String get widgetBill => 'पुढचे बिल';

  @override
  String get widgetBillAbout => 'तिथेच भरल्याची नोंद करा';

  @override
  String get widgetQuick => 'झटपट जोडा';

  @override
  String get widgetQuickAbout => 'नेहमीच्या खर्चाचे चार प्रकार';

  @override
  String get widgetGoalsAbout => 'प्रत्येक ध्येय कुठवर आले';

  @override
  String get widgetOccasion => 'सण किंवा सहल';

  @override
  String get widgetOccasionAbout => 'उरलेले दिवस आणि बजेट';

  @override
  String get widgetWeek => 'या आठवड्यात';

  @override
  String get widgetWeekAbout => 'सात दिवस, छोट्या पट्ट्यांत';

  @override
  String get widgetFestivals => 'या महिन्यातले सण';

  @override
  String get widgetFestivalsAbout => 'तारीख आणि बजेटसह';

  @override
  String get widgetWhere => 'पैसे कुठे गेले';

  @override
  String get widgetWhereAbout => 'सर्वात जास्त खर्च कशावर झाला';

  @override
  String widgetWhereIn(String month) {
    return 'पैसे कुठे गेले: $month';
  }

  @override
  String get widgetSplit => 'देणे-घेणे';

  @override
  String get widgetSplitAbout => 'कोणी कोणाला द्यायचे आहेत';

  @override
  String get widgetLoan => 'कर्ज';

  @override
  String get widgetLoanAbout => 'किती कर्ज बाकी आहे';

  @override
  String get widgetSlim => 'बारीक पट्टी';

  @override
  String get widgetSlimAbout => 'शिल्लक रक्कम, भरलेल्या होम स्क्रीनसाठी';

  @override
  String get widgetTapToSee => 'पाहण्यासाठी टॅप करा';

  @override
  String widgetLeftOf(String amount) {
    return '$amount पैकी शिल्लक';
  }

  @override
  String get widgetOverToday => 'आज जास्त खर्च';

  @override
  String get widgetBillNone => 'एकही बिल बाकी नाही';

  @override
  String get widgetPaidAsk => 'भरले का?';

  @override
  String get widgetGotIt => 'मिळाले';

  @override
  String get widgetGotAsk => 'पैसे मिळाले का?';

  @override
  String get widgetGaveAsk => 'पैसे परत दिले का?';

  @override
  String get widgetWaits => 'Spendlight उघडल्यावर नोंदले जाईल';

  @override
  String get widgetUncounted => 'नवीन खर्चाशिवाय';

  @override
  String get widgetGoalsNone => 'अजून एकही ध्येय नाही';

  @override
  String get widgetOccasionNone => 'अजून काही ठरलेले नाही';

  @override
  String get widgetPlan => 'प्लॅन करा';

  @override
  String get widgetSplitNone => 'कोणाचेही काही बाकी नाही';

  @override
  String get widgetLoanNone => 'एकही कर्ज नाही';

  @override
  String widgetLoanNext(String date) {
    return 'पुढचा हप्ता: $date';
  }

  @override
  String get widgetWhich => 'कोणते दाखवायचे?';

  @override
  String get widgetNextOne => 'जे आधी येईल ते';

  @override
  String get widgetNextOneHint => 'एक संपले की आपोआप बदलते';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count गोष्टी नोंदवल्या',
      one: '1 गोष्ट नोंदवली',
      zero: '0 गोष्टी नोंदवल्या',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'बॅकअप सुरू आहे';

  @override
  String get cloudNoneTitle => 'इथे अजून बॅकअप नाही';

  @override
  String get cloudLooking => 'तुमचा बॅकअप शोधत आहे';

  @override
  String get linkAsk => 'हे Event Counter मध्ये दाखवायचे?';

  @override
  String get linkAskBody =>
      'मग ते तुमच्या इव्हेंटसोबत बजेट, आणि बिले, कर्जे व ध्येयांचे दिवस दाखवेल. ते तुमच्या PIN शिवाय दाखवू शकते. ‘सेटिंग्ज’ मध्ये हे बदलता येते.';

  @override
  String get linkAskAll => 'हो, रकमेसह';

  @override
  String get linkAskDates => 'फक्त नाव आणि दिवस';

  @override
  String get linkAskNo => 'दाखवू नका';

  @override
  String get receiptWaits => 'मिळाले. जोडण्यासाठी Spendlight उघडा.';

  @override
  String get receiptFailed => 'पेमेंट झाले नाही, म्हणून काही जोडले नाही.';

  @override
  String get receiptCameIn =>
      'हे पैसे तुम्हाला मिळाले आहेत, म्हणून जोडले नाहीत.';

  @override
  String get receiptUnclear => 'रक्कम नीट वाचता आली नाही';

  @override
  String get receiptUnclearBody => 'Spendlight उघडून स्वतः लिहा.';

  @override
  String get receiptByCard =>
      'क्रेडिट कार्डने दिले. ते कार्डच्या बिलात येईल, म्हणून जोडले नाही.';

  @override
  String get receiptCount => 'तरीही जोडा';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'जोडले';

  @override
  String get billOnce => 'एकदा';

  @override
  String get billTimes => 'किती वेळा';

  @override
  String billTimesCount(int count) {
    return '$count वेळा';
  }

  @override
  String get billTimesOpen => 'मी बंद करेपर्यंत';

  @override
  String get addPaid => 'दिले';

  @override
  String get addPlanned => 'द्यायचे';

  @override
  String get planPayment => 'पेमेंटचे नियोजन';

  @override
  String get paysBill => 'बिलाचे पेमेंट';

  @override
  String get paysBillWhich => 'हे कोणते बिल होते?';

  @override
  String paysBillBody(String name) {
    return 'मग त्यावर खूण होईल. पुढच्या वेळी $name ची पावती शेअर केल्यावर हे आपोआप होईल.';
  }

  @override
  String get goalDelete => 'हे ध्येय हटवा';

  @override
  String get goalDeleteBody =>
      'चुकून बनवलेल्या ध्येयासाठी. त्याचा इतिहासही जाईल, आणि बाजूला ठेवलेले पैसे ज्या महिन्यांतून आले तिथे परत जातील.';

  @override
  String goalDeleted(String name) {
    return '$name हटवले';
  }

  @override
  String get goalDeletePaid =>
      'या ध्येयातून काहीतरी दिले आहे, म्हणून ते फक्त संपवता येते.';

  @override
  String get tabHome => 'होम';

  @override
  String get tabComing => 'पुढे';

  @override
  String paceUnder(String amount) {
    return 'प्लॅनपेक्षा $amount कमी';
  }

  @override
  String paceOver(String amount) {
    return 'प्लॅनपेक्षा $amount जास्त';
  }

  @override
  String get stillSpend => 'अजून किती खर्च करू शकता';

  @override
  String amountOver(String amount) {
    return '$amount जास्त';
  }

  @override
  String get friends => 'मित्र';

  @override
  String get friendsNone => 'मित्रांसोबत बिल वाटून घ्या';

  @override
  String get friendsHint =>
      'जेवण, ट्रिप किंवा पेट्रोल, आणि कोणी कोणाला द्यायचे';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेमेंट',
      one: '1 पेमेंट',
      zero: '0 पेमेंट',
    );
    return 'पुढच्या पगाराआधी $_temp0, एकूण $amount';
  }

  @override
  String get comingNone => 'पुढच्या पगाराआधी आणखी काही द्यायचे नाही';

  @override
  String get planPay => 'तुमचा पगार';

  @override
  String get planPayments => 'बिले';

  @override
  String get planLater => 'नंतरसाठी';

  @override
  String get planAllPlaced => 'प्रत्येक रुपयाची जागा ठरली आहे';

  @override
  String planFree(String amount) {
    return '$amount ची जागा अजून ठरली नाही';
  }

  @override
  String planTooMuch(String amount) {
    return 'आहे त्यापेक्षा $amount जास्त ठरवले आहे';
  }

  @override
  String planSoFar(String amount) {
    return 'आतापर्यंत $amount खर्च';
  }

  @override
  String get lineNewChoose => 'नवा शब्द: श्रेणी निवडा';

  @override
  String get notifications => 'नोटिफिकेशन';

  @override
  String get notificationsAllowed => 'या फोनवर चालू';

  @override
  String get notificationsBlocked => 'या फोनवर बंद. चालू करण्यासाठी टॅप करा.';

  @override
  String get receiptsSetting => 'शेअर केलेल्या पावत्या';

  @override
  String get receiptsSettingHint =>
      'पेमेंटचा स्क्रीनशॉट Spendlight सोबत शेअर करा, काय जोडले ते कळेल';

  @override
  String linkPlanned(String name) {
    return '$name: नियोजन झाले';
  }

  @override
  String get linkBack => 'Event Counter वर';

  @override
  String get saveSoon => 'या महिन्यात बाजूला ठेवायचे';

  @override
  String saveBy(String date) {
    return '$date पर्यंत हवे';
  }

  @override
  String get receiptKnown => 'हे आधीच जोडले आहे, काही बदलले नाही.';

  @override
  String get addReceived => 'मिळाले';

  @override
  String get dueChoose => 'निवडा';

  @override
  String get incomeRepeats => 'दर महिन्याला';

  @override
  String get incomeRepeatsHint => 'महिना सुरू झाल्यावर आपोआप जोडले जाईल';

  @override
  String get autoMonths => 'महिने आपोआप सुरू व्हावेत';

  @override
  String get autoMonthsHint => 'मागच्या महिन्याच्या बिलांसह';

  @override
  String monthBegan(String month) {
    return '$month मागच्या महिन्याच्या बिलांसह सुरू झाला आहे';
  }

  @override
  String get monthBeganHint => 'आता वेगळी असलेली रक्कम बदला.';

  @override
  String get monthBeganLook => 'बिले पाहा';

  @override
  String get monthBeganOk => 'सगळे ठीक';

  @override
  String oldBills(String month, String names) {
    return '$month मध्ये टिक केलेले नाही: $names';
  }

  @override
  String get oldBillsHint => 'हे भरले का? EMI टिक केल्यावरच कर्ज कमी होते.';

  @override
  String get oldBillsPaid => 'सगळे भरले';

  @override
  String get oldBillsLook => 'ते पाहा';

  @override
  String get cardDueAsk => 'या महिन्याची बाकी भरा';

  @override
  String get cardDue => 'या महिन्याची बाकी';

  @override
  String get cardDueWhole => 'कार्डची पूर्ण बाकी';

  @override
  String get cardDueTick =>
      'या कार्ड बिलात जे आहे ते टिक करा. ते आधीच मोजले आहे, म्हणून वजा होते.';

  @override
  String cardDueCounts(String amount) {
    return 'या बिलात $amount मोजले जातील';
  }

  @override
  String get cardDueTooMuch => 'टिक केलेली रक्कम बाकीपेक्षा जास्त आहे.';

  @override
  String cardDueLast(String amount) {
    return 'मागचा महिना: $amount';
  }

  @override
  String get categoryCare => 'वैयक्तिक निगा';

  @override
  String incomeAgain(String name) {
    return '$name मागच्या महिन्यातही आले होते.';
  }

  @override
  String get incomeAgainYes => 'दर महिन्याला जोडा';

  @override
  String get family => 'कुटुंब';

  @override
  String get familyHint => 'पैसे कोणासाठी खर्च होतात';

  @override
  String get familyEmpty => 'तुमच्या कुटुंबात कोण कोण आहे?';

  @override
  String get familyEmptyBody =>
      'एकदा जोडा आणि प्रत्येकासाठी महिन्याला किती खर्च होतो ते पाहा.';

  @override
  String get familyAdd => 'कोणाला तरी जोडा';

  @override
  String familyRemoved(String name) {
    return '$name काढले. त्यांच्यासाठी जे होते ते आता सर्वांसाठी आहे.';
  }

  @override
  String get everyone => 'सर्व';

  @override
  String get forWhom => 'हे कोणासाठी आहे?';

  @override
  String get insightsWhat => 'कशासाठी';

  @override
  String get insightsWhom => 'कोणासाठी';

  @override
  String memberMonth(String name, String month) {
    return '$month मध्ये $name: एकूण';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month पेक्षा $amount कमी';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month पेक्षा $amount जास्त';
  }

  @override
  String memberNothing(String month) {
    return '$month मध्ये अजून काही नाही';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month सुरू करायला $count कामे',
      one: '$month सुरू करायला 1 काम',
      zero: '$month सुरू करायला काही नाही',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'या महिन्यात $count बिले, $amount',
      one: 'या महिन्यात 1 बिल, $amount',
      zero: 'या महिन्यात बिल नाही',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$month मध्ये टिक केले नाही';
  }

  @override
  String get startOldPaid => 'भरले आहे';

  @override
  String startLeft(String amount) {
    return '$amount उरले';
  }

  @override
  String startOver(String amount) {
    return '$amount जास्त खर्च';
  }

  @override
  String startFrom(String month) {
    return '$month पासून';
  }

  @override
  String startAdd(String month) {
    return '$month मध्ये जोडा';
  }

  @override
  String startTake(String month) {
    return '$month मधून वजा करा';
  }

  @override
  String get startDue => 'या महिन्यात किती बाकी?';

  @override
  String get startEnter => 'भरा';

  @override
  String get setupMoney => 'मिळकत';

  @override
  String get setupPay => 'तुमचा पगार';

  @override
  String get setupMorePay => 'आणखी एक पगार';

  @override
  String get setupOwnBill => 'तुमचे स्वतःचे बिल';

  @override
  String get lampIn => 'आले';

  @override
  String get lampOut => 'गेले, बिलांसह';

  @override
  String get overMore => 'आले त्यापेक्षा जास्त गेले';

  @override
  String get planUnsorted => 'कार्ड बिल आणि रोख';

  @override
  String countedTwicePaid(String amount) {
    return 'कारण $amount चे बिलही भरलेले आहे, म्हणून दोन्ही मोजले जात आहेत.';
  }

  @override
  String get entryFor => 'कोणासाठी';

  @override
  String entryBefore(String name) {
    return 'आधी: $name';
  }

  @override
  String get entryChange => 'रक्कम बदला';

  @override
  String get addAgainShort => 'पुन्हा जोडा';
}
