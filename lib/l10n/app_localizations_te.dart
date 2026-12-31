// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class TextsTe extends Texts {
  TextsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'నెల';

  @override
  String get tabPlan => 'ప్లాన్';

  @override
  String get tabInsights => 'ఖర్చు';

  @override
  String get settings => 'సెట్టింగ్స్';

  @override
  String get insightsEmptyTitle => 'పోల్చడానికి ఇంకా ఏమీ లేదు';

  @override
  String get insightsEmptyBody =>
      'కొన్ని ఖర్చులు నమోదు చేశాక, డబ్బు ఎక్కడికి వెళ్లిందో ఇక్కడ కనిపిస్తుంది.';

  @override
  String get theme => 'థీమ్';

  @override
  String get themeSystem => 'ఫోన్‌లో ఉన్నట్టే';

  @override
  String get themeLight => 'లైట్';

  @override
  String get themeDark => 'డార్క్';

  @override
  String get themeBlack => 'పూర్తి నలుపు';

  @override
  String get privacyNote =>
      'మీ డేటా ఈ ఫోన్‌లోనే ఎన్‌క్రిప్ట్ అయి ఉంటుంది. Spendlightలో యాడ్స్ లేవు, ట్రాకింగ్ లేదు.';

  @override
  String get recoveryTitle => 'మీ డేటా తెరుచుకోలేదు';

  @override
  String get recoverySafe => 'అది ఇంకా ఈ ఫోన్‌లోనే ఉంది, అందులో ఏదీ మారలేదు.';

  @override
  String get recoveryKeyUnavailable =>
      'డేటాను కాపాడే కీని ఫోన్ ఇవ్వలేదు. ఇది కాసేపటి సమస్య కావచ్చు. మళ్లీ ప్రయత్నించండి, లేదా ముందు ఫోన్‌ను రీస్టార్ట్ చేయండి.';

  @override
  String get recoveryKeyMissing =>
      'డేటాను కాపాడే కీ ఈ ఫోన్‌లో లేదు. కొత్త ఫోన్‌కు మారినప్పుడు కూడా ఇలా జరుగుతుంది.';

  @override
  String get recoveryDamaged => 'ఫైల్ పాడై ఉండవచ్చు.';

  @override
  String get recoveryNoRoom =>
      'Spendlight సేవ్ చేయడానికి ఫోన్ అనుమతించలేదు. సాధారణంగా స్టోరేజ్ నిండినప్పుడు ఇలా జరుగుతుంది. మీ డేటా బాగానే ఉంది. కొంత ఖాళీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get recoveryNewer =>
      'దీన్ని Spendlight కొత్త వెర్షన్ సేవ్ చేసింది. తెరవడానికి యాప్‌ను అప్‌డేట్ చేయండి.';

  @override
  String get tryAgain => 'మళ్లీ ప్రయత్నించండి';

  @override
  String get readFailedTitle => 'అది తెరుచుకోలేదు';

  @override
  String get readFailedBody =>
      'మీ డేటా అలాగే ఉంది. మళ్లీ ప్రయత్నించండి, లేదా యాప్‌ను మూసి మళ్లీ తెరవండి.';

  @override
  String get working => 'పని జరుగుతోంది';

  @override
  String get startFresh => 'కొత్తగా మొదలుపెట్టండి';

  @override
  String get startFreshTitle => 'ఖాళీ యాప్‌తో మొదలుపెట్టాలా?';

  @override
  String get startFreshBody =>
      'మీ పాత డేటా తర్వాత తెరుచుకోవచ్చేమో అని ఈ ఫోన్‌లోనే ఉంటుంది, కానీ యాప్ దాన్ని చూపించదు.';

  @override
  String get cancel => 'రద్దు చేయండి';

  @override
  String get close => 'మూసేయండి';

  @override
  String get undo => 'అన్‌డూ';

  @override
  String get save => 'సేవ్ చేయండి';

  @override
  String get delete => 'తొలగించండి';

  @override
  String get add => 'ఖర్చు జోడించండి';

  @override
  String get previousMonth => 'మునుపటి నెల';

  @override
  String get nextMonth => 'తర్వాతి నెల';

  @override
  String dateRange(String from, String to) {
    return '$from నుండి $to వరకు';
  }

  @override
  String get leftToSpend => 'ఖర్చుకు మిగిలింది';

  @override
  String get overPlan => 'ప్లాన్ కంటే ఎక్కువ';

  @override
  String spentSoFar(String amount) {
    return 'ఇప్పటివరకు ఖర్చు $amount';
  }

  @override
  String get leftAtEnd => 'చివర్లో మిగిలింది';

  @override
  String get leftPlanned => 'ప్లాన్ ప్రకారం మిగలాల్సింది';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days రోజుల పాటు',
      one: '1 రోజు పాటు',
      zero: '$days రోజుల పాటు',
    );
    return 'రోజుకు $amount, $_temp0';
  }

  @override
  String get perDayLast => 'ఈ నెలకు ఈరోజే చివరి రోజు';

  @override
  String get salaryNotIn => 'ఇంకా రాలేదు';

  @override
  String get addSalaryHint =>
      'ఖర్చుకు ఎంత మిగిలిందో చూడటానికి మీ జీతం జోడించండి.';

  @override
  String get addSalary => 'జీతం జోడించండి';

  @override
  String get partFixed => 'ఫిక్స్‌డ్';

  @override
  String get partSpent => 'ఖర్చు';

  @override
  String beamFixed(String amount) {
    return 'ఫిక్స్‌డ్ $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'లక్ష్యాలు $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'ఖర్చు $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'మిగిలినవి $amount';
  }

  @override
  String beamOver(String amount) {
    return 'ఎక్కువ $amount';
  }

  @override
  String get seeBreakdown => 'ఈ లెక్క ఎలా వచ్చిందో చూడండి';

  @override
  String get seeAll => 'అన్నీ చూడండి';

  @override
  String get fixedNone =>
      'అద్దె, EMIలు, ఫీజులు, మళ్లీ మళ్లీ వచ్చే ఇతర బిల్లులు.';

  @override
  String get fixedAllPaid => 'అన్నీ చెల్లించారు.';

  @override
  String toPay(String amount) {
    return '$amount చెల్లించాలి';
  }

  @override
  String get allBills => 'అన్ని బిల్లులు';

  @override
  String get stillOpen => 'ఇంకా ఉన్నవి';

  @override
  String get payButton => 'చెల్లించాను';

  @override
  String get dueThisMonth => 'ఈ నెల';

  @override
  String get addBill => 'బిల్లు జోడించండి';

  @override
  String get editBill => 'బిల్లు మార్చండి';

  @override
  String billsOpen(String month) {
    return '$month నెలలో ఇంకా చెల్లించాల్సింది';
  }

  @override
  String billsAllPaid(String month) {
    return '$month నెలకు అన్నీ చెల్లించారు';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month నెలలో చెల్లించాల్సింది ఏమీ లేదు';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$wholeలో $paid చెల్లించారు';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లులు',
      one: '1 బిల్లు',
      zero: '$count బిల్లులు',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month నెలలో బిల్లులు లేవు';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count చెల్లించాలి',
      one: 'ఇంకా 1 చెల్లించాలి',
      zero: 'ఇంకా $count చెల్లించాలి',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'చెల్లించినట్టు గుర్తించండి: $name';
  }

  @override
  String dueOn(String date) {
    return 'గడువు: $date';
  }

  @override
  String get paid => 'చెల్లించారు';

  @override
  String paidPlanned(String amount) {
    return 'చెల్లించారు, ప్లాన్ చేసింది $amount';
  }

  @override
  String get skipped => 'ఈ నెల వదిలేశారు';

  @override
  String get noDueDay => 'గడువు తేదీ లేదు';

  @override
  String get billRepeat => 'ఎంత తరచుగా';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వారాలకోసారి',
      one: 'ప్రతి వారం',
      zero: '$count వారాలకోసారి',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నెలలకోసారి',
      one: 'ప్రతి నెలా',
      zero: '$count నెలలకోసారి',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'ప్రతి ఏడాది';

  @override
  String get nextPayment => 'తర్వాతి చెల్లింపు';

  @override
  String get amountEach => 'ప్రతిసారీ అమౌంట్';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month నెలలో $count చెల్లింపులు, మొత్తం $amount';
  }

  @override
  String billThen(String date) {
    return 'ఆ తర్వాత: $date';
  }

  @override
  String billNotIn(String month) {
    return '$month నెలలో దీని గడువు లేదు. గడువు ఉన్న నెలలో ఇది కనిపిస్తుంది.';
  }

  @override
  String get billOver =>
      'చివరి చెల్లింపు ఈ తేదీకి ముందే ఉంది, కాబట్టి ఇంక చెల్లించాల్సింది ఏమీ లేదు.';

  @override
  String paymentOf(String date) {
    return '$date చెల్లింపు';
  }

  @override
  String get deletePayment => 'ఈ చెల్లింపును తొలగించండి';

  @override
  String deletedPayment(String name, String date) {
    return 'తొలగించారు: $name, $date';
  }

  @override
  String get endBill => 'ఈ బిల్లును ముగించండి';

  @override
  String billEnded(String name) {
    return 'ముగిసింది: $name';
  }

  @override
  String billsLater(String month) {
    return '$month నెలలో లేనివి';
  }

  @override
  String billEach(String amount) {
    return 'ఒక్కోటి $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$countలో $paid చెల్లించారు';
  }

  @override
  String billNext(String date) {
    return 'తర్వాతిది: $date';
  }

  @override
  String billMore(String date, int count) {
    return '$date, మరో $count';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count చెల్లింపులు, మొత్తం $amount';
  }

  @override
  String endedOthers(String names) {
    return 'ముగిసినవి: $names.';
  }

  @override
  String get statusOpen => 'చెల్లించాలి';

  @override
  String get statusPaid => 'చెల్లించారు';

  @override
  String get statusSkipped => 'వదిలేశారు';

  @override
  String get spending => 'ఖర్చు';

  @override
  String get spendingNone => 'ఈ నెల ఏ ఖర్చూ నమోదు చేయలేదు';

  @override
  String get spendingNoneHint => 'ఏదైనా ఖర్చు చేసినప్పుడు + నొక్కండి.';

  @override
  String get today => 'ఈరోజు';

  @override
  String get yesterday => 'నిన్న';

  @override
  String get pickDate => 'తేదీ ఎంచుకోండి';

  @override
  String get name => 'పేరు';

  @override
  String get amount => 'అమౌంట్';

  @override
  String get actualAmount => 'మీరు చెల్లించిన అమౌంట్';

  @override
  String get plannedAmount => 'ప్లాన్ చేసిన అమౌంట్';

  @override
  String get category => 'కేటగిరీ';

  @override
  String get dueDay => 'నెలలో గడువు తేదీ';

  @override
  String get note => 'నోట్';

  @override
  String amountInvalid(String example) {
    return 'అమౌంట్ రాయండి, ఉదాహరణకు $example';
  }

  @override
  String get nameMissing => 'పేరు రాయండి';

  @override
  String get salaryTitle => 'నెల జీతం';

  @override
  String get salaryLabel => 'చేతికి వచ్చే జీతం';

  @override
  String fromThisMonth(String month) {
    return '$month నెల నుండి';
  }

  @override
  String onlyThisMonth(String month) {
    return '$month నెలకు మాత్రమే';
  }

  @override
  String get currency => 'కరెన్సీ';

  @override
  String get currencyLocked => 'ఒకసారి అమౌంట్ నమోదు చేశాక ఇది మారదు';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount సేవ్ అయ్యాయి';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $amount $month నెలలో సేవ్ అయ్యాయి';
  }

  @override
  String get deletedExpense => 'ఖర్చు తొలగించారు';

  @override
  String deletedFixed(String name) {
    return 'తొలగించారు: $name';
  }

  @override
  String get editExpense => 'ఖర్చు మార్చండి';

  @override
  String saveAsPlanned(String cost) {
    return 'ప్లాన్ చేసినట్టే సేవ్ చేయడానికి నొక్కండి: $cost';
  }

  @override
  String get chooseCategory => 'సేవ్ చేయడానికి కేటగిరీని నొక్కండి';

  @override
  String get eraseDigit => 'చివరి అంకె తొలగించండి';

  @override
  String goesToMonth(String month) {
    return 'ఇది $month నెలలో సేవ్ అవుతుంది';
  }

  @override
  String deletePaidTitle(String name) {
    return 'ఇప్పటికే చెల్లించారు: $name';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount మీ ఖర్చులో ఉంచాలా, లేదా చెల్లింపును కూడా తీసేయాలా?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'బ్యాలెన్స్ చెక్ లెక్కలో $amount చెల్లింపు కూడా ఉంది, కాబట్టి దాన్ని ఖర్చులో ఉంచడం కుదరదు. చెల్లింపును కూడా తీసేయాలా?';
  }

  @override
  String get deletePaidLoan =>
      'ఏది ఎంచుకున్నా ఇది ఇకపై మీ లోన్ లెక్కలోకి రాదు, కాబట్టి అక్కడ ఇంకా చెల్లించాల్సింది మళ్లీ పెరుగుతుంది.';

  @override
  String get keepAsSpending => 'ఖర్చులో ఉంచండి';

  @override
  String get removePayment => 'చెల్లింపు కూడా తీసేయండి';

  @override
  String get breakdownTitle => 'ఈ లెక్క ఎలా వచ్చింది';

  @override
  String get lineLent => 'ఇచ్చిన, తీసుకున్న అప్పులు';

  @override
  String get lineSalary => 'జీతం';

  @override
  String get lineSalaryExpected => 'జీతం, ఇంకా రాలేదు';

  @override
  String get lineExtra => 'అదనపు ఆదాయం';

  @override
  String get lineFixedPaid => 'బిల్లులు, చెల్లించినవి';

  @override
  String get lineFixedOpen => 'బిల్లులు, ఇంకా చెల్లించాల్సినవి';

  @override
  String get lineGoals => 'లక్ష్యాల కోసం పక్కన పెట్టినవి';

  @override
  String get lineSpent => 'ఖర్చు';

  @override
  String get change => 'మార్చండి';

  @override
  String get saveFailed =>
      'అది సేవ్ కాలేదు. ఏదీ మారలేదు, కాబట్టి మీరు మళ్లీ ప్రయత్నించవచ్చు.';

  @override
  String get categoryGroceries => 'కిరాణా';

  @override
  String get categoryEatingOut => 'బయట భోజనం';

  @override
  String get categoryTransport => 'ప్రయాణాలు';

  @override
  String get categoryShopping => 'షాపింగ్';

  @override
  String get categoryHome => 'ఇల్లు';

  @override
  String get categoryUtilities => 'కరెంట్, నీళ్లు';

  @override
  String get categoryHealth => 'ఆరోగ్యం';

  @override
  String get categoryFun => 'వినోదం';

  @override
  String get categoryFamily => 'కుటుంబం';

  @override
  String get categoryGifts => 'బహుమతులు';

  @override
  String get categoryLoans => 'లోన్‌లు';

  @override
  String get categoryOther => 'ఇతరం';

  @override
  String twoMonths(String first, String second) {
    return '$first, $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month నెలను సెటప్ చేయండి';
  }

  @override
  String setUpHint(String month) {
    return 'ఎంత మిగులుతుందో చూడటానికి $month నెల బిల్లులను కాపీ చేయండి.';
  }

  @override
  String get startEmpty => 'ఖాళీగా మొదలుపెట్టండి';

  @override
  String newMonthTitle(String month) {
    return '$month నెలను సెటప్ చేయండి';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month నెలలో ఖర్చుకు మిగిలింది';
  }

  @override
  String get shortAfterSetup => 'ఈ ప్లాన్‌తో తక్కువ పడేది';

  @override
  String get copyFrom => 'ఎక్కడి నుండి కాపీ చేయాలి';

  @override
  String copyFromMonth(String month) {
    return '$month నెల నుండి';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'కాపీ చేయడానికి $count బిల్లులు',
      one: 'కాపీ చేయడానికి 1 బిల్లు',
      zero: 'కాపీ చేయడానికి ఏమీ లేదు',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return 'కాపీ చేయడానికి $countలో $chosen బిల్లులు';
  }

  @override
  String get selectAll => 'అన్నీ ఆన్ చేయండి';

  @override
  String get selectNone => 'అన్నీ ఆఫ్ చేయండి';

  @override
  String billsAlready(String month) {
    return '$month నెలలో ఇప్పటికే ఉన్నవి';
  }

  @override
  String billsNew(String month) {
    return '$month నెలలో కొత్తవి';
  }

  @override
  String endedNote(String names, String amount) {
    return 'ముగిసినవి: $names. దీంతో నెలకు $amount మిగులుతాయి.';
  }

  @override
  String useActual(String amount) {
    return 'మీరు చెల్లించిన $amount వాడండి';
  }

  @override
  String editAmountOf(String name) {
    return 'అమౌంట్ మార్చండి: $name';
  }

  @override
  String startMonth(String month) {
    return '$month నెలను మొదలుపెట్టండి';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లులు జోడించండి',
      one: '1 బిల్లు జోడించండి',
      zero: 'జోడించడానికి ఏమీ లేదు',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month నెల $count బిల్లులతో సిద్ధం',
      one: '$month నెల 1 బిల్లుతో సిద్ధం',
      zero: '$month నెల సిద్ధం',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'వేరే నెల నుండి కాపీ చేయండి';

  @override
  String endedLeft(String month, String amount) {
    return '$month నెల చివర్లో $amount మిగిలాయి';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month నెలలో $amount ఎక్కువ ఖర్చయ్యాయి';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month నెల మారింది, ఇప్పుడు దాని చివర్లో $amount మిగులుతున్నాయి';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month నెల మారింది, ఇప్పుడు అందులో $amount ఎక్కువ ఖర్చు ఉంది';
  }

  @override
  String carryLeft(String month) {
    return '$month నెలకు తీసుకెళ్లండి';
  }

  @override
  String carryOver(String month) {
    return '$month నెలలో తగ్గించండి';
  }

  @override
  String get carryFresh => 'కొత్తగా మొదలుపెట్టండి';

  @override
  String get decide => 'నిర్ణయించండి';

  @override
  String get lineCarryLeft => 'గత నెల నుండి వచ్చినవి';

  @override
  String get lineCarryOver => 'గత నెల ఎక్కువ ఖర్చయినవి';

  @override
  String get salaryIsComing => 'ఇంకా లేదు';

  @override
  String get salaryIsLate => 'ఆలస్యం';

  @override
  String get salaryStatus => 'మీ జీతం వచ్చిందా?';

  @override
  String get salaryArrived => 'అవును, వచ్చింది';

  @override
  String get salaryWaiting => 'ఇంకా రాలేదు, కానీ వస్తుంది';

  @override
  String get salaryWaitingHint => 'ఖర్చుకు మిగిలిన డబ్బులో కలిపి ఉంటుంది';

  @override
  String get salaryLate => 'ఆలస్యం అవుతోంది';

  @override
  String get salaryLateHint => 'వచ్చే వరకు లెక్కలో ఉండదు';

  @override
  String get salaryNotCounted => 'ఆలస్యం, లెక్కలో లేదు';

  @override
  String get salaryIsIn => 'వచ్చింది';

  @override
  String get salaryIsInLabel => 'నా జీతం వచ్చింది';

  @override
  String get addIncome => 'అదనపు ఆదాయం జోడించండి';

  @override
  String get editIncome => 'అదనపు ఆదాయం మార్చండి';

  @override
  String get extraIncome => 'అదనపు ఆదాయం';

  @override
  String get incomeLabel => 'ఇది దేనికి వచ్చింది?';

  @override
  String get monthStart => 'నెల మొదలయ్యే రోజు';

  @override
  String monthStartDay(int day) {
    return '$dayవ తేదీ';
  }

  @override
  String get monthStartLast => 'నెల చివరి రోజు';

  @override
  String get monthStartHint =>
      'తర్వాతి జీతం వరకు ఎంత మిగిలిందో చూడటానికి మీకు జీతం వచ్చే రోజును ఎంచుకోండి.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month నెల $from నుండి $to వరకు ఉంటుంది. అంతకు ముందు నెలలు అలాగే ఉంటాయి.';
  }

  @override
  String get monthStartBlocked =>
      'తర్వాతి నెలలో మీరు ఇప్పటికే ఏదో సేవ్ చేశారు, కాబట్టి మొదలయ్యే రోజును ఇప్పుడు మార్చలేరు.';

  @override
  String get lastPayment => 'చివరి చెల్లింపు నెల';

  @override
  String get loansTitle => 'లోన్‌లు';

  @override
  String get loanAdd => 'లోన్ జోడించండి';

  @override
  String get loanEdit => 'లోన్ మార్చండి';

  @override
  String get loansHint =>
      'ఇంకా ఎంత చెల్లించాలి, ఎప్పుడు ముగుస్తుంది, అదనంగా చెల్లిస్తే ఎంత ఆదా అవుతుందో చూడండి.';

  @override
  String get loanGone => 'ఈ లోన్ ఇప్పుడు ఇక్కడ లేదు.';

  @override
  String get loanBankCounts =>
      'Spendlight అంచనా మాత్రమే వేస్తుంది. బ్యాంకులు రోజులను వేరేలా లెక్కించవచ్చు లేదా ఫీజులు తీసుకోవచ్చు, కాబట్టి మీ బ్యాంక్ స్టేట్‌మెంట్‌లో ఉన్నదే సరైనది.';

  @override
  String loanEndsAbout(String month) {
    return 'ముగిసేది సుమారు $month';
  }

  @override
  String get loanNeverEnds => 'ఈ EMIతో లోన్ ఎప్పటికీ తీరదు';

  @override
  String loanNeverEndsBody(String amount) {
    return 'వడ్డీ నెలకు సుమారు $amount. EMI అంతకంటే ఎక్కువ ఉండాలి, లేదంటే లోన్ ఎప్పటికీ ముగియదు.';
  }

  @override
  String get loanTooFar => '100 సంవత్సరాల కంటే ఎక్కువ పడుతుంది';

  @override
  String get loanTooFarBody =>
      'ఈ EMIతో లోన్ దాదాపు ఏమీ తగ్గదు. EMIని, వడ్డీ రేటును చెక్ చేయండి.';

  @override
  String get loanNothingLeft => 'చెల్లించాల్సింది ఏమీ లేదు';

  @override
  String loanPaidOffOn(String month) {
    return '$month నెలలో పూర్తిగా తీరింది';
  }

  @override
  String get loanOwed => 'ఇంకా చెల్లించాల్సింది, సుమారు';

  @override
  String loanOwedUnpaid(String amount) {
    return 'ఈ లెక్క ప్రకారం ఇంకా $amount చెల్లించాల్సి ఉండేది.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'తీసుకున్న $amountలో';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count EMIలు',
      one: 'ఇంకా 1 EMI',
      zero: 'ఇంకా $count EMIలు',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'ఇంకా చెల్లించాల్సిన వడ్డీ, సుమారు';

  @override
  String loanRateShown(String rate) {
    return 'ఏడాదికి $rate% వడ్డీ';
  }

  @override
  String get loanNoInterest => 'వడ్డీ లేదు';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'తర్వాతిది: $date';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'తర్వాతిది: $date. బిల్లులో $amount ఉంది.';
  }

  @override
  String get loanChart => 'మీరు ఇంకా చెల్లించాల్సింది';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'ఇప్పుడు $amount, $month తర్వాత ఏమీ ఉండదు';
  }

  @override
  String get loanChartNow => 'ఇప్పటిలాగే';

  @override
  String get loanChartExtra => 'అదనంగా చెల్లిస్తే';

  @override
  String get loanFinish => 'పూర్తిగా తీరింది';

  @override
  String loanFinishTitle(String name) {
    return 'ఈ లోన్ పూర్తిగా తీరిందా: $name?';
  }

  @override
  String get loanFinishBody =>
      'తర్వాత ఇది మీ లోన్‌లలో చివరికి వెళ్తుంది. చెల్లించాల్సింది ఏమీ లేదని మీ బ్యాంక్ చెప్పాకే ఇలా చేయండి.';

  @override
  String loanFinishBill(String name) {
    return 'ఈ బిల్లు ఇకపై కొత్త నెలలకు కాపీ కాదు: $name.';
  }

  @override
  String get loanFinishGo => 'అవును, తీరింది';

  @override
  String loanFinished(String name) {
    return 'పూర్తిగా తీరింది: $name';
  }

  @override
  String get loanReopen => 'ఇంకా తీరలేదు';

  @override
  String get loanNothingLeftBody =>
      'మీ బ్యాంక్ కూడా ఇదే చెబితే, ఈ లోన్ పూర్తిగా తీరినట్టు గుర్తించండి.';

  @override
  String get loanRemove => 'లోన్ తీసేయండి';

  @override
  String loanRemoved(String name) {
    return 'తీసేశారు: $name. దాని బిల్లు, ఖర్చులు అలాగే ఉంటాయి.';
  }

  @override
  String get loanBillEndTitle => 'లోన్‌తో పాటే బిల్లును కూడా ముగించాలా?';

  @override
  String loanBillEndNone(String name, String month) {
    return 'ఈ బిల్లుకు ఇంకా చివరి చెల్లింపు లేదు: $name. ఈ లెక్క ప్రకారం అది $month నెలలో ఉంటుంది.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” బిల్లుకు చివరి చెల్లింపు $now అని ఉంది. ఈ లెక్క ప్రకారం అది $month నెలలో ఉంటుంది.';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month నెలకు మార్చండి';
  }

  @override
  String loanBillEndSet(String month) {
    return 'చివరి చెల్లింపు $month నెలకు మారింది';
  }

  @override
  String get loanNoBillTitle => 'ఈ లోన్‌కు ఏ బిల్లూ లేదు';

  @override
  String get loanNoBillBody =>
      'కాబట్టి మీ EMIలతో ఇక్కడ లోన్ తగ్గదు. అదనపు చెల్లింపులు, సవరణలతో మాత్రమే తగ్గుతుంది.';

  @override
  String get loanChooseBill => 'బిల్లు ఎంచుకోండి';

  @override
  String get loanWhatIf => 'అదనంగా చెల్లిస్తే ఏమవుతుంది?';

  @override
  String get loanOnce => 'ఒకసారి, ఇప్పుడు';

  @override
  String get loanMonthly => 'ప్రతి నెలా';

  @override
  String get loanExtraAmount => 'అదనపు అమౌంట్';

  @override
  String get loanSooner => 'అదే EMI';

  @override
  String get loanSmaller => 'అదే ముగింపు';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నెలల ముందే ముగుస్తుంది',
      one: '1 నెల ముందే ముగుస్తుంది',
      zero: '$count నెలల ముందే ముగుస్తుంది',
    );
    return '$_temp0, సుమారు $month';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'ముగిసేది ఇప్పటికీ సుమారు $month';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'వడ్డీ సుమారు $amount తగ్గుతుంది';
  }

  @override
  String get loanSavedNoInterest => 'వడ్డీ తగ్గదు';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI సుమారు $amountకు తగ్గుతుంది';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI ప్రతి నెలా కొంచెం తగ్గుతుంది, మొదట సుమారు $amountకు';
  }

  @override
  String get loanAllPaid => 'దీంతో లోన్ మొత్తం తీరిపోతుంది';

  @override
  String get loanWhatIfHint => 'ఇది చూసుకోవడానికి మాత్రమే. ఏదీ సేవ్ కాదు.';

  @override
  String get loanWhatIfBank =>
      'ముందు మీ బ్యాంక్‌ను అడగండి: కొన్ని బ్యాంకులు ఫీజు తీసుకుంటాయి. EMI అలాగే ఉండాలా, లేక ముగింపు తేదీ అలాగే ఉండాలా అన్నది కొన్ని బ్యాంకులే నిర్ణయిస్తాయి.';

  @override
  String get loanExtra => 'అదనంగా చెల్లించాను';

  @override
  String get loanExtraBody =>
      'ఇది “లోన్‌లు” కేటగిరీలో ఒక ఖర్చుగా ఒక్కసారే సేవ్ అవుతుంది, మీరు చెల్లించాల్సిన దాన్ని తగ్గిస్తుంది.';

  @override
  String get loanExtraSaved => 'అదనపు చెల్లింపు సేవ్ అయింది';

  @override
  String loanOwedAfter(String amount) {
    return 'దీని తర్వాత ఇంకా చెల్లించాల్సింది: సుమారు $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'ఈ లెక్క ప్రకారం ఇంకా చెల్లించాల్సిన $amount కంటే ఇది ఎక్కువ.';
  }

  @override
  String get loanCorrect => 'బ్యాలెన్స్ సరిచేయండి';

  @override
  String get loanCorrectBody =>
      'మీ బ్యాంక్ స్టేట్‌మెంట్ లేదా యాప్‌లో చూసి రాయండి.';

  @override
  String get loanCorrected => 'బ్యాలెన్స్ సరిచేశారు';

  @override
  String get loanBalance => 'ఇంకా చెల్లించాల్సింది';

  @override
  String get loanAsOf => 'ఏ తేదీ నాటికి';

  @override
  String get loanAsOfHint => 'ఈ తేదీ వరకు ఉన్న అన్ని EMIలు చెల్లించిన తర్వాత.';

  @override
  String get loanAsOfOld =>
      'ఈ తేదీ వరకు ఉన్న అన్ని EMIలు చెల్లించిన తర్వాత. ఆ తర్వాతి EMIలు, Spendlightలో వాటి బిల్లులను చెల్లించినట్టు గుర్తించినప్పుడు లెక్కలోకి వస్తాయి.';

  @override
  String get loanRate => 'ఏడాదికి వడ్డీ రేటు';

  @override
  String get loanRateHint => 'నో-కాస్ట్ EMI అయితే 0';

  @override
  String loanRateInvalid(String example) {
    return 'వడ్డీ రేటు రాయండి, ఉదాహరణకు $example';
  }

  @override
  String get loanRateChanged =>
      'మీ బ్యాంక్ వడ్డీ రేటు మార్చిందా? అయితే ఇప్పుడు చెల్లించాల్సింది ఎంతో కూడా రాయండి, అప్పుడు అంతకు ముందు నెలలకు పాత రేటే ఉంటుంది.';

  @override
  String get loanOriginal => 'మొదట తీసుకున్నది';

  @override
  String get notNeeded => 'తప్పనిసరి కాదు';

  @override
  String get loanBill => 'EMI బిల్లు';

  @override
  String get loanBillNew => 'కొత్త బిల్లు చేయండి';

  @override
  String get loanBillNone => 'బిల్లు వద్దు';

  @override
  String get loanBillHint =>
      'ప్రతి నెలా దీన్ని చెల్లించినట్టు గుర్తించండి, లోన్ దానంతట అదే తగ్గుతుంది.';

  @override
  String loanBillLater(String month) {
    return 'దీనికి కొత్త బిల్లు చేయడానికి, ముందు $month నెలను సెటప్ చేయండి.';
  }

  @override
  String get loanBillMissing => 'దీన్ని ఏ బిల్లుతో చెల్లిస్తారో ఎంచుకోండి.';

  @override
  String loanBillTwin(String name) {
    return '“$name” బిల్లు మీకు ఇప్పటికే ఉంది. ఈ లోన్‌ను దానితోనే చెల్లిస్తుంటే, పైన దాన్ని ఎంచుకోండి, లేదంటే EMI రెండుసార్లు లెక్కలోకి వస్తుంది.';
  }

  @override
  String get loanBillTaken =>
      'ఈ బిల్లు ఇప్పటికే వేరే లోన్‌కు ఉంది. ఇంకొకటి ఎంచుకోండి.';

  @override
  String get loanDueDay => 'నెలలో EMI తేదీ';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, సుమారు $month వరకు. వడ్డీ సుమారు $amount.';
  }

  @override
  String loanPaidSince(String date) {
    return '$date నుండి చెల్లించినవి';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: లోన్‌లో $amount తగ్గాయి, వడ్డీ $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: చెల్లించింది $interest వడ్డీ కంటే తక్కువ';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: ఇదంతా లోన్‌లోనే తగ్గింది';
  }

  @override
  String loanOfBill(String name) {
    return 'ఈ లోన్‌కు: $name';
  }

  @override
  String get loanForBill => 'ఈ లోన్ ఎప్పుడు ముగుస్తుందో చూడండి';

  @override
  String get billPaysLoan =>
      'ఈ బిల్లుతో ఒక లోన్ చెల్లిస్తున్నారు, కాబట్టి ఇది ప్రతి నెలా వస్తుంది.';

  @override
  String get noLastPayment => 'ముగింపు తేదీ లేదు';

  @override
  String endedEven(String month) {
    return '$month నెల మారింది, ఇప్పుడు ఏమీ మిగలలేదు';
  }

  @override
  String carryNothing(String month) {
    return '$month నెలకు ఏమీ తీసుకెళ్లవద్దు';
  }

  @override
  String get choiceSaved => 'మీ ఎంపిక సేవ్ అయింది';

  @override
  String get salaryStatusSaved => 'జీతం వివరం సేవ్ అయింది';

  @override
  String markedUnpaid(String name) {
    return 'మళ్లీ చెల్లించాల్సి ఉంది: $name';
  }

  @override
  String get extraPayments =>
      'పొడిగించిన ఈ నెలలో ఇవి కూడా వస్తాయి, వీటిని జోడిస్తాం:';

  @override
  String monthStartWait(String date) {
    return 'ముందు చేసిన మార్పు వల్ల ఈ నెల ఇప్పటికే పొడవుగా ఉంది. మొదలయ్యే రోజును $date నుండి మళ్లీ మార్చవచ్చు.';
  }

  @override
  String get monthStartLaterDays =>
      'ఈ నెల కొత్త ముగింపు తర్వాతి రోజులకు ఇప్పటికే ఏదో సేవ్ అయి ఉంది, కాబట్టి మొదలయ్యే రోజును ఇప్పుడు మార్చలేరు.';

  @override
  String get next => 'తర్వాత';

  @override
  String get back => 'వెనక్కి';

  @override
  String get skip => 'వదిలేయండి';

  @override
  String get done => 'పూర్తయింది';

  @override
  String get lockTitle => 'మళ్లీ స్వాగతం';

  @override
  String get lockNote => 'ఈ ఫోన్‌లో ఎప్పుడూ ఎన్‌క్రిప్ట్ అయి ఉంటుంది';

  @override
  String get enterPin => 'మీ PIN ఎంటర్ చేయండి';

  @override
  String get useBiometrics => 'వేలిముద్ర లేదా ముఖం వాడండి';

  @override
  String get forgotPin => 'PIN మర్చిపోయారా?';

  @override
  String get pinWrong => 'PIN తప్పు';

  @override
  String get unlockReason => 'Spendlight అన్‌లాక్ చేయండి';

  @override
  String get lockBrokenTitle => 'మీ PIN రీసెట్ చేయాలి';

  @override
  String get lockBroken =>
      'ఫోన్ మీ PINను చదవలేకపోయింది. కొత్తది పెట్టుకోవడానికి ఫోన్ స్క్రీన్ లాక్‌ను వాడండి. మీ డేటా భద్రంగా ఉంది.';

  @override
  String get useScreenLock => 'ఫోన్ స్క్రీన్ లాక్ వాడండి';

  @override
  String get resetReason => 'ఇది మీ ఫోనే అని చూపించి, కొత్త PIN ఎంచుకోండి';

  @override
  String get noScreenLockTitle => 'PIN రీసెట్ చేయడం కుదరదు';

  @override
  String get noScreenLockBody =>
      'ఈ ఫోన్‌కు స్క్రీన్ లాక్ లేదు, కాబట్టి ఇది మీదే అని చూపించడానికి వేరే మార్గం లేదు. మీరు PIN ప్రయత్నిస్తూ ఉండవచ్చు, లేదా అన్నీ తొలగించి మళ్లీ మొదలుపెట్టవచ్చు.';

  @override
  String choosePin(int digits) {
    return '$digits అంకెల PIN ఎంచుకోండి';
  }

  @override
  String get repeatPin => 'మరోసారి ఎంటర్ చేయండి';

  @override
  String get pinsDiffer => 'రెండు PINలు వేరుగా ఉన్నాయి. మళ్లీ ఎంచుకోండి.';

  @override
  String get pinEasy => 'ఆ PINను సులభంగా ఊహించవచ్చు. ఇంకొకటి ఎంచుకోండి.';

  @override
  String get appLock => 'యాప్ లాక్';

  @override
  String get lockOff => 'ఆఫ్';

  @override
  String get lockOn => 'ఆన్';

  @override
  String get lockIsOn => 'Spendlight తెరవడానికి మీ PIN కావాలి';

  @override
  String get lockIsOff => 'ఈ ఫోన్ ఉన్న ఎవరైనా Spendlight తెరవవచ్చు';

  @override
  String get lockIntro =>
      'మీ డబ్బు వివరాలు చూపించే ముందు PIN అడుగుతుంది. లాక్ ఉన్నా లేకపోయినా మీ డేటా ఎప్పుడూ ఎన్‌క్రిప్ట్ అయి ఉంటుంది.';

  @override
  String get setPin => 'PIN పెట్టండి';

  @override
  String get changePin => 'PIN మార్చండి';

  @override
  String get turnOffLock => 'యాప్ లాక్ ఆఫ్ చేయండి';

  @override
  String get forgottenNote =>
      'PIN మర్చిపోతే, ఈ ఫోన్ స్క్రీన్ లాక్‌తో దాన్ని రీసెట్ చేయవచ్చు.';

  @override
  String get noScreenLockNote =>
      'ఈ ఫోన్‌కు స్క్రీన్ లాక్ లేదు. PIN మర్చిపోతే, యాప్ తెరవడానికి అన్నీ తొలగించడం ఒక్కటే మార్గం.';

  @override
  String get biometricsToo => 'మీ వేలిముద్ర లేదా ముఖంతో కూడా తెరుచుకుంటుంది.';

  @override
  String get biometricsHint => 'PIN కూడా ఎప్పుడూ పనిచేస్తుంది';

  @override
  String get lockAfter => 'యాప్ నుండి బయటకు వెళ్లాక లాక్';

  @override
  String get lockNow => 'వెంటనే';

  @override
  String get lockMinute => '1 నిమిషం';

  @override
  String get lockFive => '5 నిమిషాలు';

  @override
  String get confirmTitle => 'కొనసాగడానికి మీ PIN ఎంటర్ చేయండి';

  @override
  String get hideAmounts => 'అమౌంట్‌లు దాచండి';

  @override
  String get hideAmountsHint => 'అమౌంట్‌ల బదులు చుక్కలు చూపిస్తుంది';

  @override
  String get categories => 'కేటగిరీలు';

  @override
  String get addCategory => 'కేటగిరీ జోడించండి';

  @override
  String get editCategory => 'కేటగిరీ మార్చండి';

  @override
  String get need => 'అవసరం';

  @override
  String get want => 'కోరిక';

  @override
  String get icon => 'ఐకాన్';

  @override
  String get archive => 'ఆర్కైవ్ చేయండి';

  @override
  String get unarchive => 'మళ్లీ వాడండి';

  @override
  String get archived => 'ఆర్కైవ్ చేసినవి';

  @override
  String get archivedNote =>
      'ఆర్కైవ్ చేసిన కేటగిరీలలో పాత ఖర్చులు అలాగే ఉంటాయి, కానీ కొత్త ఖర్చులకు అవి కనిపించవు.';

  @override
  String get categoriesHint => 'ఖర్చు జోడించేటప్పుడు ఇదే వరుసలో కనిపిస్తాయి.';

  @override
  String get lastCategory => 'కనీసం ఒక కేటగిరీ వాడుకలో ఉండాలి.';

  @override
  String get moveUp => 'పైకి జరపండి';

  @override
  String get moveDown => 'కిందికి జరపండి';

  @override
  String get deleteCategory => 'కేటగిరీ తొలగించండి';

  @override
  String deleteNamed(String name) {
    return 'తొలగించాలా: $name?';
  }

  @override
  String get erase => 'అన్నీ తొలగించండి';

  @override
  String get eraseHint => 'ఈ ఫోన్ నుండి మొత్తం డేటాను తీసేస్తుంది';

  @override
  String get eraseBody =>
      'ఇది ఈ ఫోన్ నుండి అన్ని అమౌంట్‌లు, ఖర్చులు, సెట్టింగ్స్‌తో పాటు మీ PINను కూడా తొలగిస్తుంది. తొలగించాక వీటిని తిరిగి తీసుకురాలేరు.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'ఏవి అలాగే ఉంటాయి';

  @override
  String get eraseFailed => 'అన్నిటినీ తొలగించలేకపోయాం. మళ్లీ ప్రయత్నించండి.';

  @override
  String get welcomeTitle => 'ఎంత మిగిలిందో తెలుసుకోండి';

  @override
  String get welcomeBody => 'మీ జీతం, బిల్లులు, లక్ష్యాలు ఒకే చోట';

  @override
  String get welcomeNote => 'యాడ్స్ లేవు, ట్రాకింగ్ లేదు';

  @override
  String get setupSalaryTitle => 'నెలకు మీ చేతికి ఎంత వస్తుంది?';

  @override
  String get setupSalaryBody => 'సుమారుగా చెప్పినా చాలు.';

  @override
  String get setupBillsTitle => 'మీరు ప్రతి నెలా ఏమేం చెల్లిస్తారు?';

  @override
  String get setupBillsBody => 'మీకు ఉన్నవాటిని నొక్కి, అమౌంట్ రాయండి.';

  @override
  String get setupStart => 'మొదలుపెట్టండి';

  @override
  String get notNow => 'ఇప్పుడు వద్దు';

  @override
  String get billRent => 'అద్దె';

  @override
  String get billHomeLoan => 'హోమ్ లోన్ EMI';

  @override
  String get billElectricity => 'కరెంట్';

  @override
  String get billWater => 'నీళ్లు';

  @override
  String get billInternet => 'ఇంటర్నెట్';

  @override
  String get billPhone => 'ఫోన్';

  @override
  String get billInsurance => 'ఇన్సూరెన్స్';

  @override
  String get billSchool => 'స్కూల్ ఫీజు';

  @override
  String get billFamily => 'ఇంటికి పంపేది';

  @override
  String get billLoan => 'లోన్ లేదా EMI';

  @override
  String get billSubscriptions => 'సబ్‌స్క్రిప్షన్‌లు';

  @override
  String get billHelp => 'ఇంటి పనివాళ్లు';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count ప్రయత్నాలు, తర్వాత కాసేపు ఆగాలి',
      one: 'ఇంకా 1 ప్రయత్నం, తర్వాత కాసేపు ఆగాలి',
      zero: 'ఇంకా $count ప్రయత్నాలు, తర్వాత కాసేపు ఆగాలి',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'చాలాసార్లు తప్పు PIN ఎంటర్ చేశారు. $time ఆగండి.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$totalలో $typed అంకెలు ఎంటర్ చేశారు';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఖర్చులు ఇందులో ఉన్నాయి. వాటిని ఇక్కడికి మార్చండి:',
      one: '1 ఖర్చు ఇందులో ఉంది. దాన్ని ఇక్కడికి మార్చండి:',
      zero: '$count ఖర్చులు ఇందులో ఉన్నాయి. వాటిని ఇక్కడికి మార్చండి:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'నిర్ధారించడానికి $word అని టైప్ చేయండి';
  }

  @override
  String setupStep(int step, int total) {
    return '$totalలో $stepవ స్టెప్';
  }

  @override
  String leftSoFar(String amount) {
    return 'ఇప్పటివరకు ఖర్చుకు $amount మిగిలాయి';
  }

  @override
  String get setupLeft => 'ఇప్పటివరకు ఖర్చుకు మిగిలింది';

  @override
  String get setupOver => 'మీ జీతం కంటే ఎక్కువ';

  @override
  String setupBillAmount(String name) {
    return 'అమౌంట్: $name';
  }

  @override
  String get categoryCash => 'క్యాష్';

  @override
  String get categoryCardBill => 'కార్డ్ బిల్లు';

  @override
  String get notSorted => 'కేటగిరీ పెట్టనివి';

  @override
  String get moneyBack => 'తిరిగి వచ్చిన డబ్బు';

  @override
  String get moneyBackHint =>
      'రీఫండ్ వచ్చినప్పుడు, లేదా ఫ్రెండ్ తన వాటా ఇచ్చినప్పుడు. ఇది మీ ఖర్చును తగ్గిస్తుంది, దీన్ని ఎప్పుడూ ఆదాయంగా లెక్కించం.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'ఈ ఖర్చుకు $amount కంటే ఎక్కువ తిరిగి రాకూడదు.';
  }

  @override
  String cameBack(String amount) {
    return '$amount తిరిగి వచ్చాయి';
  }

  @override
  String get expenseTooSmall =>
      'ఈ ఖర్చుకు ఇప్పటికే అంతకంటే ఎక్కువ తిరిగి వచ్చింది.';

  @override
  String get deletedWithBack =>
      'ఖర్చును, దానికి తిరిగి వచ్చిన డబ్బును తొలగించారు';

  @override
  String get cardTitle => 'ఇందులో ఎంత నమోదు చేశారు?';

  @override
  String get cardBody =>
      'కొన్నప్పుడే మీరు నమోదు చేసినవి ఇప్పటికే లెక్కలో ఉన్నాయి. మిగిలింది మాత్రమే జోడిస్తాం.';

  @override
  String get cardLogged => 'ఇప్పటికే నమోదు చేసినది';

  @override
  String get cardNothing =>
      'జోడించడానికి ఏమీ లేదు, ఎందుకంటే అంతా ఇప్పటికే నమోదైంది';

  @override
  String cashSaved(String amount) {
    return 'క్యాష్ $amount సేవ్ అయ్యాయి. దీంతో కొన్నవాటిని మళ్లీ నమోదు చేయకండి.';
  }

  @override
  String get balanceTitle => 'ఇప్పుడు మీ దగ్గర ఎంత ఉంది?';

  @override
  String get balanceBody =>
      'బ్యాంక్ అకౌంట్‌లో ఉన్నది, క్యాష్ కలిపి లెక్కించండి, పొదుపును వదిలేయండి. “క్యాష్” కింద నమోదు చేసిన డబ్బును కలపకండి. కార్డ్‌లపై చెల్లించాల్సిన డబ్బును అందులో నుండి తగ్గించండి. కార్డ్ బిల్లు ఇక్కడ మీ బిల్లుల్లో ఉంటే మాత్రం తగ్గించకండి.';

  @override
  String get balanceSalary => 'నా జీతం వచ్చింది';

  @override
  String get balanceBills => 'వీటిలో ఏవైనా చెల్లించారా?';

  @override
  String get balanceInHand => 'మీ దగ్గర ఉన్న డబ్బు';

  @override
  String balanceMissing(String amount) {
    return '$amount తక్కువ ఉన్నాయి. వీటిని మీరు నమోదు చేయని ఖర్చుగా లెక్కిస్తాం.';
  }

  @override
  String balanceExtra(String amount) {
    return 'అనుకున్న దానికంటే $amount ఎక్కువ ఉన్నాయి. వీటిని ఆదాయంగా కాకుండా సవరణగా జోడిస్తాం.';
  }

  @override
  String get balanceExact => 'లెక్క సరిగ్గా సరిపోయింది.';

  @override
  String get balanceSaved => 'బ్యాలెన్స్ చెక్ పూర్తయింది';

  @override
  String get balanceRemove => 'బ్యాలెన్స్ చెక్ తీసేయండి';

  @override
  String get balanceRemoved => 'బ్యాలెన్స్ చెక్ తీసేశారు';

  @override
  String get balanceDecideFirst =>
      'ముందు దీని గురించి నిర్ణయించండి, ఎందుకంటే మీ దగ్గర ఉన్న డబ్బులో ఇది కూడా భాగమే.';

  @override
  String get balanceOffer => 'కొన్ని ఖర్చులు రాయడం మర్చిపోయారా?';

  @override
  String get balanceOfferBody =>
      'ఇప్పుడు మీ దగ్గర ఎంత ఉందో రాయండి, మిగతా లెక్క యాప్ చూసుకుంటుంది.';

  @override
  String get dismiss => 'ఇప్పుడు వద్దు';

  @override
  String get checkBalance => 'మీ దగ్గర ఉన్న డబ్బుతో సరిచూడండి';

  @override
  String get lineUntracked => 'మీరు నమోదు చేయని ఖర్చు';

  @override
  String get lineAdjustment => 'బ్యాలెన్స్ చెక్‌తో వచ్చిన సవరణ';

  @override
  String paidWhenTitle(String name) {
    return 'ఎప్పుడు చెల్లించారు: $name?';
  }

  @override
  String paidWhenBody(String date) {
    return 'మీరు బ్యాలెన్స్ చెక్ చేసిన తేదీ: $date. అంతకు ముందే చెల్లించి ఉంటే, ఆ డబ్బు ఇప్పటికే లెక్కలో ఉంది.';
  }

  @override
  String get paidBefore => 'చెక్ చేయడానికి ముందు';

  @override
  String get paidAfter => 'ఆ తర్వాత';

  @override
  String get files => 'బ్యాకప్, ఫైల్‌లు';

  @override
  String get filesHint => 'సేవ్, రీస్టోర్, ఇంపోర్ట్, ఎక్స్‌పోర్ట్';

  @override
  String get fileSaved => 'ఫైల్ సేవ్ అయింది';

  @override
  String get fileFailed => 'అది కుదరలేదు. ఏదీ మారలేదు.';

  @override
  String get backupFile => 'బ్యాకప్ ఫైల్';

  @override
  String get backupFileBody =>
      'ఇందులో మీ డేటా అంతా ఉంటుంది, మీరు ఎంచుకున్న పాస్‌వర్డ్‌తో ఎన్‌క్రిప్ట్ అయి ఉంటుంది. దీన్ని ఎక్కడైనా దాచుకోవచ్చు.';

  @override
  String get backupSave => 'బ్యాకప్ ఫైల్ సేవ్ చేయండి';

  @override
  String get backupOpen => 'ఫైల్ చెక్ లేదా రీస్టోర్ చేయండి';

  @override
  String get backupRestore => 'బ్యాకప్ రీస్టోర్ చేయండి';

  @override
  String get backupSaved =>
      'బ్యాకప్ సేవ్ అయింది. అది తెరుచుకుంటుందో లేదో చూడటానికి “ఫైల్ చెక్ లేదా రీస్టోర్ చేయండి” వాడండి.';

  @override
  String get backupPasswordBody =>
      'ఈ ఫైల్‌కు పాస్‌వర్డ్ ఎంచుకోండి. దాన్ని ఎవరూ తిరిగి తీసుకురాలేరు, కాబట్టి పాస్‌వర్డ్ లేకపోతే బ్యాకప్ పోయినట్టే.';

  @override
  String get password => 'పాస్‌వర్డ్';

  @override
  String get passwordHint =>
      'ఒకదానితో ఒకటి సంబంధం లేని కొన్ని పదాలు కలిపి పెడితే మంచిది';

  @override
  String get passwordRepeat => 'పాస్‌వర్డ్ మరోసారి';

  @override
  String get passwordDiffers => 'రెండు పాస్‌వర్డ్‌లు వేరుగా ఉన్నాయి';

  @override
  String get passwordShow => 'పాస్‌వర్డ్ చూపించండి';

  @override
  String get passwordHide => 'పాస్‌వర్డ్ దాచండి';

  @override
  String get encrypting => 'ఎన్‌క్రిప్ట్ అవుతోంది…';

  @override
  String get opening => 'తెరుచుకుంటోంది…';

  @override
  String get restore => 'రీస్టోర్ చేయండి';

  @override
  String get restorePick => 'ఫైల్ ఎంచుకోండి';

  @override
  String get restorePickOther => 'వేరే ఫైల్ ఎంచుకోండి';

  @override
  String get restorePickBody =>
      'Spendlight చేసిన బ్యాకప్ ఫైల్‌ను ఎంచుకోండి. ఏదైనా మారే ముందు అందులో ఏముందో మీకు కనిపిస్తుంది.';

  @override
  String get restoreLookFirst =>
      'ఏదైనా మారే ముందు అందులో ఏముందో మీకు కనిపిస్తుంది.';

  @override
  String get restoreStepFile => 'బ్యాకప్ ఫైల్';

  @override
  String get restoreStepPassword => 'దాని పాస్‌వర్డ్';

  @override
  String get restoreStepLook => 'అందులో ఏముందో చూడండి';

  @override
  String get restoreOpen => 'తెరవండి';

  @override
  String get restoreWrongPassword =>
      'ఆ పాస్‌వర్డ్‌తో ఈ ఫైల్ తెరుచుకోవడం లేదు. పాస్‌వర్డ్ సరైనదే అని మీకు ఖచ్చితంగా తెలిస్తే, ఫైల్ పాడైంది.';

  @override
  String get restoreNewer =>
      'ఈ బ్యాకప్‌ను Spendlight కొత్త వెర్షన్ చేసింది. ముందు యాప్‌ను అప్‌డేట్ చేయండి.';

  @override
  String get restoreNotOurs => 'ఇది పూర్తి Spendlight బ్యాకప్ కాదు.';

  @override
  String get restoreFailed => 'బ్యాకప్ రీస్టోర్ కాలేదు. ఏదీ మారలేదు.';

  @override
  String get restoreFound => 'ఈ బ్యాకప్‌లో';

  @override
  String get restoreHere => 'ఇప్పుడు ఈ ఫోన్‌లో';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count లోన్‌లు',
      one: '1 లోన్',
      zero: '$count లోన్‌లు',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '“ఇచ్చిన, తీసుకున్న అప్పులు”లో $count మంది',
      one: '“ఇచ్చిన, తీసుకున్న అప్పులు”లో 1 వ్యక్తి',
      zero: '“ఇచ్చిన, తీసుకున్న అప్పులు”లో $count మంది',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count వేడుకలు',
      one: '1 వేడుక',
      zero: '$count వేడుకలు',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'రీస్టోర్ చేస్తే ఈ ఫోన్‌లో ఉన్న డేటా స్థానంలో బ్యాకప్ డేటా వస్తుంది. 30 రోజుల వరకు దీన్ని అన్‌డూ చేయవచ్చు.';

  @override
  String get restoreDone => 'బ్యాకప్ రీస్టోర్ అయింది';

  @override
  String get restoreUndo => 'రీస్టోర్‌ను అన్‌డూ చేయండి';

  @override
  String get restoreUndoBody =>
      'ఇది ఈ ఫోన్‌లో ముందు ఉన్న డేటాను తిరిగి తెస్తుంది. రీస్టోర్ తర్వాత నమోదు చేసినవన్నీ పోతాయి.';

  @override
  String get restoreUndone => 'రీస్టోర్ అన్‌డూ అయింది';

  @override
  String get csv => 'స్ప్రెడ్‌షీట్ ఫైల్ (CSV)';

  @override
  String get csvBody =>
      'వేరే ప్రోగ్రామ్‌లలో వాడటానికి. ఇందులో మీ నెలలు, బిల్లులు, ఎంట్రీలు, లక్ష్యాలు, లోన్‌లు, వేడుకలు, ఇచ్చిన లేదా తీసుకున్న అప్పులు ఉంటాయి. లిమిట్‌లు, థీమ్‌లు, మీరు వాడని కేటగిరీలు ఉండవు.';

  @override
  String get csvExport => 'CSVగా ఎక్స్‌పోర్ట్ చేయండి';

  @override
  String get csvImport => 'CSV ఫైల్ ఇంపోర్ట్ చేయండి';

  @override
  String get csvWarning =>
      'ఈ ఫైల్ ఎన్‌క్రిప్ట్ చేసి ఉండదు. ఇది ఎవరికి దొరికినా చదవగలరు.';

  @override
  String get importPickBody =>
      'Spendlight, బ్యాంక్ లేదా వేరే యాప్ నుండి ఎక్స్‌పోర్ట్ చేసిన ఫైల్‌ను ఎంచుకోండి.';

  @override
  String get importStepFile => 'ఫైల్';

  @override
  String get importStepColumns => 'ఏ కాలమ్‌లో ఏముంది';

  @override
  String get importStepCheck => 'చెక్ చేసి, ఇంపోర్ట్ చేయండి';

  @override
  String get importNew => 'ఇంపోర్ట్ చేయాల్సినవి';

  @override
  String get importHere => 'ఇక్కడ ఇప్పటికే ఉన్నవి';

  @override
  String get importBad => 'చదవలేనివి';

  @override
  String get importFirst => 'మొదటి ఎంట్రీలు';

  @override
  String get importNow => 'ఇంపోర్ట్ చేయండి';

  @override
  String get importOwn =>
      'ఈ ఫైల్ Spendlight నుండి ఎక్స్‌పోర్ట్ చేసినది. ఇక్కడ ఇప్పటికే ఉన్నవి అలాగే ఉంటాయి.';

  @override
  String get importColumns => 'ఏ కాలమ్‌లో ఏముంది?';

  @override
  String get importNone => 'ఈ ఫైల్‌లో లేదు';

  @override
  String get importDate => 'తేదీ';

  @override
  String get importOrder => 'తేదీ రాసిన తీరు';

  @override
  String get importDayFirst => 'రోజు, నెల, ఏడాది';

  @override
  String get importMonthFirst => 'నెల, రోజు, ఏడాది';

  @override
  String get importYearFirst => 'ఏడాది, నెల, రోజు';

  @override
  String get importSpent => 'ఖర్చు చేసిన డబ్బు ఇలా ఉంది';

  @override
  String get importNegative => 'మైనస్';

  @override
  String get importPositive => 'ప్లస్';

  @override
  String get importAll => 'ఈ ఫైల్‌లో ఉన్నవన్నీ';

  @override
  String get importDecimal => 'అమౌంట్‌లు ఇలా ఉన్నాయి';

  @override
  String get importHeader => 'మొదటి వరుసలో కాలమ్ పేర్లు ఉన్నాయి';

  @override
  String get importNeeds => 'కొనసాగడానికి తేదీ, అమౌంట్ కాలమ్‌లను ఎంచుకోండి.';

  @override
  String get importUnreadable => 'దీన్ని CSV ఫైల్‌గా చదవలేకపోయాం.';

  @override
  String get importTooLarge => 'ఈ ఫైల్ చాలా పెద్దది.';

  @override
  String get importBrokenOff =>
      'ఇంపోర్ట్ మధ్యలో ఆగిపోయింది, ఏదీ జోడించలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get importOtherMonths =>
      'ఈ ఫైల్‌లో నెలలు మొదలయ్యే రోజు, ఇక్కడ ఉన్న రోజు వేరు. ముందు అదే మొదలయ్యే రోజును పెట్టండి, లేదా బదులుగా బ్యాకప్ ఫైల్‌ను రీస్టోర్ చేయండి.';

  @override
  String restoreSaved(String date) {
    return 'సేవ్ చేసినది: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months నెలలు',
      one: '1 నెల',
      zero: '$months నెలలు',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries ఖర్చులు',
      one: '1 ఖర్చు',
      zero: '$entries ఖర్చులు',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'కాలమ్ $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return 'ఇంపోర్ట్ చేయాల్సినవి $valid, ఇప్పటికే ఉన్నవి $duplicates, చదవలేనివి $rejected';
  }

  @override
  String importBadDate(int line) {
    return 'లైన్ $line: తేదీ చదవలేకపోయాం';
  }

  @override
  String importBadAmount(int line) {
    return 'లైన్ $line: అమౌంట్ చదవలేకపోయాం';
  }

  @override
  String importNoAmount(int line) {
    return 'లైన్ $line: ఈ కాలమ్‌లో అమౌంట్ లేదు';
  }

  @override
  String importMoreRejected(int count) {
    return 'ఇంకా $count';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఎంట్రీలు ఇంపోర్ట్ చేయండి',
      one: '1 ఎంట్రీ ఇంపోర్ట్ చేయండి',
      zero: 'ఇంపోర్ట్ చేయడానికి ఏమీ లేదు',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఎంట్రీలు ఇంపోర్ట్ అయ్యాయి',
      one: '1 ఎంట్రీ ఇంపోర్ట్ అయింది',
      zero: '$count ఎంట్రీలు ఇంపోర్ట్ అయ్యాయి',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return 'జోడించినవి $added, ఇక్కడ ఇప్పటికే ఉన్నవి $skipped';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'ఈ ఫైల్‌లో కరెన్సీ $currency, ఇక్కడ వాడే కరెన్సీ అది కాదు.';
  }

  @override
  String importBadLine(int line) {
    return 'ఈ ఫైల్‌లో లైన్ $line చదవలేకపోయాం. ఏదీ ఇంపోర్ట్ కాలేదు.';
  }

  @override
  String balanceBillsBefore(String month) {
    return '$month నెలలోని ఇవి కూడా?';
  }

  @override
  String get balanceFinished =>
      'ఈ నెల అయిపోయింది, కాబట్టి దీని బ్యాలెన్స్‌ను ఇక చెక్ చేయలేరు.';

  @override
  String get salaryWhenTitle => 'మీ జీతం ఎప్పుడు వచ్చింది?';

  @override
  String salaryWhenBody(String date) {
    return 'మీరు బ్యాలెన్స్ చెక్ చేసిన తేదీ: $date. అప్పటికే డబ్బు వచ్చి ఉంటే, అది లెక్కలో ఉంది.';
  }

  @override
  String get arrivedBefore => 'చెక్ చేయడానికి ముందు';

  @override
  String get arrivedAfter => 'ఆ తర్వాత';

  @override
  String get spentWhenTitle =>
      'ఈ ఖర్చు మీరు బ్యాలెన్స్ చెక్ చేయడానికి ముందే చేశారా?';

  @override
  String get spentWhenBody =>
      'మీరు చెక్ చేసినప్పుడు డబ్బు తక్కువ ఉంది. ఇది అందులో భాగమైతే, ఇప్పటికే లెక్కలో ఉంది.';

  @override
  String get gaveWhenTitle =>
      'ఈ డబ్బు మీరు బ్యాలెన్స్ చెక్ చేయడానికి ముందే ఇచ్చారా?';

  @override
  String get movedWhenTitle =>
      'ఈ డబ్బు మీరు బ్యాలెన్స్ చెక్ చేయడానికి ముందే బదిలీ చేశారా?';

  @override
  String get cameWhenTitle =>
      'ఈ డబ్బు మీరు బ్యాలెన్స్ చెక్ చేయడానికి ముందే వచ్చిందా?';

  @override
  String get cameWhenBody =>
      'మీరు చెక్ చేసినప్పుడు అనుకున్న దానికంటే ఎక్కువ డబ్బు ఉంది. ఇది అందులో భాగమైతే, ఇప్పటికే లెక్కలో ఉంది.';

  @override
  String get spentBefore => 'అవును, ముందే';

  @override
  String get spentAfter => 'లేదు, తర్వాత';

  @override
  String get cardBillHint =>
      'కొన్నప్పుడు నమోదు చేయనివి మాత్రమే ఇక్కడ రాయండి. నమోదు చేసినవి ఇప్పటికే లెక్కలో ఉన్నాయి.';

  @override
  String get undoFailed => 'దాన్ని అన్‌డూ చేయలేకపోయాం.';

  @override
  String get goalNeed => 'అవసరం';

  @override
  String get goalWant => 'కోరిక';

  @override
  String get goalGift => 'బహుమతి';

  @override
  String get goalTrip => 'ట్రిప్';

  @override
  String get goalEmergency => 'ఎమర్జెన్సీ ఫండ్';

  @override
  String get goalYearly => 'ఏటా వచ్చే ఖర్చు';

  @override
  String get goalFinished => 'పూర్తయింది';

  @override
  String get goalPaused => 'ఆపి ఉంచారు';

  @override
  String get goalReached => 'మొత్తం పోగైంది';

  @override
  String get goalReachedHow =>
      'ఖర్చు చేసేటప్పుడు “లక్ష్యం నుండి చెల్లించండి” ఎంచుకోండి.';

  @override
  String get goalNoPlan => 'ఇంకా తేదీ గానీ, నెలవారీ అమౌంట్ గానీ లేదు';

  @override
  String goalNoMoney(String amount) {
    return 'నెలకు $amount కావాలి, కానీ దీనికి ఇంకా డబ్బు ప్లాన్ చేయలేదు';
  }

  @override
  String goalReadyIn(String month) {
    return '$month నెలలో సిద్ధం';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month నెలలో సిద్ధమవుతుంది, కానీ మీకు కావాల్సింది $date నాటికి';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month నెలలో సిద్ధం, కానీ ఆలస్యం';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$totalలో $amount';
  }

  @override
  String goalShare(String amount) {
    return 'ఈ నెల $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'ఈ నెల $amount, కానీ $needed కావాలి';
  }

  @override
  String get goalAdd => 'లక్ష్యం జోడించండి';

  @override
  String get goalEdit => 'లక్ష్యం మార్చండి';

  @override
  String get moveTop => 'అన్నిటికంటే పైకి జరపండి';

  @override
  String get moveBottom => 'అన్నిటికంటే కిందికి జరపండి';

  @override
  String get goalsReordered => 'వరుస మారింది';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'పూర్తయిన లక్ష్యాలు $count',
      one: 'పూర్తయిన లక్ష్యం 1',
      zero: 'పూర్తయిన లక్ష్యాలు $count',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'నెలవారీ అమౌంట్ ఇక్కడితో అయిపోతుంది: $name';
  }

  @override
  String get goalsEmpty => 'దేనికోసం పొదుపు చేస్తున్నారు?';

  @override
  String get goalsEmptyBody =>
      'ట్రిప్, బహుమతి, అత్యవసర ఖర్చు. ముఖ్యమైన లక్ష్యాన్ని అన్నిటికంటే పైన పెట్టండి, నెలవారీ అమౌంట్‌ను అదే వరుసలో పంచుతాం.';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month నెలలో ఖర్చుకు $amount మిగులుతాయి';
  }

  @override
  String goalsAllSet(String amount) {
    return 'ఈ నెల $amount పక్కన పెట్టారు';
  }

  @override
  String get goalThisMonth => 'ఈ నెల';

  @override
  String get goalThisMonthDone => 'పక్కన పెట్టారు';

  @override
  String goalNeedsNow(String amount) {
    return '$amount కావాలి';
  }

  @override
  String get goalsTitle => 'లక్ష్యాలు';

  @override
  String get goalsAmountNone => 'ప్రతి నెలా లక్ష్యాలకు ఎంత వెళ్లాలో ఎంచుకోండి.';

  @override
  String get goalsAmountChoose => 'అమౌంట్ ఎంచుకోండి';

  @override
  String get goalsAmountTitle => 'ప్రతి నెలా లక్ష్యాల కోసం';

  @override
  String get goalsAmountBody =>
      'ఇది ప్లాన్ మాత్రమే. పక్కన పెట్టానని మీరు చెప్పినప్పుడే ఆ డబ్బు పక్కన పెట్టినట్టు లెక్క.';

  @override
  String get goalsAmountLabel => 'నెలకు అమౌంట్';

  @override
  String get paceGentle => 'తక్కువ';

  @override
  String get paceSteady => 'మధ్యస్థం';

  @override
  String get paceStrong => 'ఎక్కువ';

  @override
  String get paceNote => 'బిల్లుల తర్వాత మిగిలిన దానిలో 10%, 20% లేదా 35%.';

  @override
  String setAsideAmount(String amount) {
    return '$amount పక్కన పెట్టండి';
  }

  @override
  String get setAsideTitle => 'లక్ష్యాల కోసం పక్కన పెట్టండి';

  @override
  String goalsWaiting(String amount) {
    return 'లక్ష్యాల కోసం $amount పక్కన పెట్టండి';
  }

  @override
  String get occasionsTitle => 'పండుగలు, వేడుకలు';

  @override
  String get occasionAdd => 'వేడుక జోడించండి';

  @override
  String get occasionEdit => 'వేడుక మార్చండి';

  @override
  String get occasionsEmpty => 'పండుగ లేదా పెళ్లిని ప్లాన్ చేయండి';

  @override
  String get occasionsEmptyBody => 'ఒకే బడ్జెట్, దానికంటూ ఒక ఖర్చుల లిస్ట్.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'పూర్తయిన వేడుకలు $count',
      one: 'పూర్తయిన వేడుక 1',
      zero: 'పూర్తయిన వేడుకలు $count',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'ఈ వేడుక ఇప్పుడు ఇక్కడ లేదు.';

  @override
  String get occasionDiwali => 'దీపావళి';

  @override
  String get occasionEid => 'ఈద్';

  @override
  String get occasionChristmas => 'క్రిస్మస్';

  @override
  String get occasionDurgaPuja => 'దుర్గా పూజ';

  @override
  String get occasionOnam => 'ఓనం';

  @override
  String get occasionPongal => 'సంక్రాంతి';

  @override
  String get occasionWedding => 'పెళ్లి';

  @override
  String get occasionHousewarming => 'గృహప్రవేశం';

  @override
  String get occasionBirthday => 'పుట్టినరోజు';

  @override
  String get occasionTrip => 'ట్రిప్';

  @override
  String get occasionOther => 'వేరే ఏదైనా';

  @override
  String get occasionWhat => 'ఏ వేడుక?';

  @override
  String get occasionBudget => 'బడ్జెట్';

  @override
  String get occasionBudgetHidden =>
      'అమౌంట్‌లు దాచి ఉన్నప్పుడు, గతసారి బడ్జెట్ ఇక్కడికి రాదు.';

  @override
  String get occasionStart => 'మొదటి రోజు';

  @override
  String get occasionStartMissing => 'మొదలయ్యే రోజును ఎంచుకోండి.';

  @override
  String get occasionEnd => 'చివరి రోజు';

  @override
  String get occasionCostsPick => 'మొదట పెట్టుకునే ఐటమ్‌లు';

  @override
  String get occasionCostsPickHint =>
      'వద్దనుకున్నదాన్ని నొక్కి తీసేయండి. మీ సొంత ఐటమ్‌లను, అమౌంట్‌లను తర్వాత జోడించవచ్చు.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'గతసారి ప్లాన్ చేసినట్టే $count ఐటమ్‌లు కూడా వస్తాయి.',
      one: 'గతసారి ప్లాన్ చేసినట్టే 1 ఐటమ్ కూడా వస్తుంది.',
      zero: 'గతసారి ప్లాన్ చేసినట్టే $count ఐటమ్‌లు కూడా వస్తాయి.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'పేరు అలాగే ఉంచితే, మీరు నిజంగా ఎంత చెల్లించారో పక్కనే కనిపిస్తుంది.';

  @override
  String get occasionDateMoves =>
      'చాలా పండుగలు ప్రతి ఏడాది వేరే రోజున వస్తాయి, కాబట్టి తేదీని చెక్ చేయండి.';

  @override
  String get occasionOnlyGroups =>
      'ఇది మీ ఖర్చులను ఒకచోట చూపిస్తుంది, అంతే. ఈ నెల మిగిలిన డబ్బును ఎప్పుడూ మార్చదు.';

  @override
  String get costClothes => 'బట్టలు';

  @override
  String get costSweets => 'స్వీట్లు, స్నాక్స్';

  @override
  String get costGifts => 'బహుమతులు';

  @override
  String get costLights => 'లైట్లు, డెకరేషన్';

  @override
  String get costDecorations => 'డెకరేషన్';

  @override
  String get costFlowers => 'పూలు';

  @override
  String get costPujaItems => 'పూజా సామగ్రి';

  @override
  String get costCrackers => 'టపాసులు';

  @override
  String get costCleaning => 'శుభ్రం చేయడం, పెయింటింగ్';

  @override
  String get costHelpers => 'ఇంటి పనివాళ్లకు బహుమతులు';

  @override
  String get costTravel => 'ప్రయాణం';

  @override
  String get costFeast => 'పండుగ భోజనం';

  @override
  String get costEidi => 'ఈదీ';

  @override
  String get costCharity => 'దానధర్మాలు';

  @override
  String get costTree => 'క్రిస్మస్ ట్రీ, డెకరేషన్';

  @override
  String get costCake => 'కేక్';

  @override
  String get costPandal => 'పూజ చందా';

  @override
  String get costEatingOut => 'బయట భోజనం';

  @override
  String get costPotAndRice => 'కుండ, బియ్యం, చెరకు';

  @override
  String get costHall => 'హాల్';

  @override
  String get costCatering => 'భోజనాలు, క్యాటరింగ్';

  @override
  String get costJewellery => 'నగలు';

  @override
  String get costPhotos => 'ఫోటోలు, వీడియో';

  @override
  String get costInvitations => 'శుభలేఖలు';

  @override
  String get costPriest => 'పురోహితుడు, పూజలు';

  @override
  String get costMusic => 'మ్యూజిక్';

  @override
  String get costMakeUp => 'మేకప్, మెహందీ';

  @override
  String get costGuestStay => 'అతిథులకు గదులు, ప్రయాణం';

  @override
  String get costReturnGifts => 'రిటర్న్ గిఫ్ట్‌లు';

  @override
  String get costFurniture => 'కొత్త ఇంటికి సామాన్లు';

  @override
  String get costTickets => 'టికెట్లు';

  @override
  String get costStay => 'హోటల్ లేదా బస';

  @override
  String get costLocalTravel => 'అక్కడ తిరగడానికి';

  @override
  String get costSights => 'చూసే ప్రదేశాలు, యాక్టివిటీలు';

  @override
  String get costSouvenirs => 'షాపింగ్, గుర్తుగా కొనేవి';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఇంకా $count రోజులు',
      one: 'రేపే',
      zero: 'ఇంకా $count రోజులు',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return '$count రోజుల్లో $dayవ రోజు';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల క్రితం ముగిసింది',
      one: 'నిన్న ముగిసింది',
      zero: '$count రోజుల క్రితం ముగిసింది',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'ఇప్పటివరకు ఖర్చు';

  @override
  String get occasionSpentAll => 'మొత్తం ఖర్చు';

  @override
  String occasionOfBudget(String amount) {
    return '$amount బడ్జెట్‌లో';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'ప్లాన్ చేసిన $amountలో';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$totalలో $amount ఖర్చయ్యాయి';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount ఖర్చయ్యాయి';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'మిగతావి ప్లాన్ చేసినట్టే ఖర్చయితే, బడ్జెట్‌లో $amount మిగులుతాయి.';
  }

  @override
  String get occasionWillFit =>
      'మిగతావి ప్లాన్ చేసినట్టే ఖర్చయితే, బడ్జెట్‌కు సరిగ్గా సరిపోతుంది.';

  @override
  String occasionWillOver(String amount) {
    return 'మిగతావి ప్లాన్ చేసినట్టే ఖర్చయితే, బడ్జెట్ కంటే $amount ఎక్కువ అవుతాయి.';
  }

  @override
  String occasionSpare(String amount) {
    return 'బడ్జెట్‌లో ఇంకా $amount మిగిలి ఉన్నాయి';
  }

  @override
  String occasionIsOver(String amount) {
    return 'బడ్జెట్ కంటే $amount ఎక్కువ';
  }

  @override
  String occasionUnder(String amount) {
    return 'బడ్జెట్ కంటే $amount తక్కువ';
  }

  @override
  String get occasionExact => 'సరిగ్గా బడ్జెట్ అంతే';

  @override
  String get occasionPlanned => 'మొత్తం ప్లాన్ చేసింది';

  @override
  String get occasionStillOpen => 'ఇంకా చెల్లించాల్సింది';

  @override
  String get occasionElsewhere => 'ఇతర ఖర్చులు';

  @override
  String get occasionElsewhereHint => 'పైన ఉన్న ఐటమ్‌లలో దేనికీ చెందనివి';

  @override
  String get occasionCosts => 'ఐటమ్‌లు';

  @override
  String get occasionCostAdd => 'ఐటమ్ జోడించండి';

  @override
  String get occasionCostNew => 'కొత్త ఐటమ్';

  @override
  String get occasionCostEdit => 'ఐటమ్ మార్చండి';

  @override
  String get occasionCostsNone =>
      'బట్టలు, భోజనాలు లాంటి కావాల్సినవాటి లిస్ట్ రాసుకోండి. అమౌంట్‌లు తర్వాత రాయవచ్చు.';

  @override
  String occasionCostSettle(String name) {
    return '$name: ఇంక చెల్లించాల్సింది లేదు';
  }

  @override
  String occasionCostSpend(String name) {
    return 'ఖర్చు జోడించండి: $name';
  }

  @override
  String get occasionCostPlan => 'ప్లాన్ చేసింది';

  @override
  String get occasionCostNoAmount => 'ఇంకా అమౌంట్ లేదు';

  @override
  String occasionCostOpen(String amount) {
    return 'ఇంకా $amount చెల్లించాలి';
  }

  @override
  String occasionCostOver(String amount) {
    return 'ప్లాన్ కంటే $amount ఎక్కువ';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'ప్లాన్ కంటే $amount తక్కువ';
  }

  @override
  String get occasionCostExact => 'ప్లాన్ చేసినంతే';

  @override
  String get occasionCostPaid => 'చెల్లించారు';

  @override
  String get occasionCostNothing => 'ఏమీ చెల్లించలేదు';

  @override
  String occasionCostLast(String amount) {
    return 'గతసారి $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'గతసారి దీనికి మీరు $amount చెల్లించారు.';
  }

  @override
  String get occasionCostUseLast => 'అంతే ప్లాన్ చేయండి';

  @override
  String occasionCostSoFar(String amount) {
    return 'ఇప్పటివరకు చెల్లించింది: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: సెటిల్ అయింది';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: మళ్లీ తెరిచారు';
  }

  @override
  String occasionCostDeleted(String name) {
    return 'తీసేశారు: $name. దానికి మీరు చెల్లించింది ఇక్కడ ఇంకా లెక్కలో ఉంటుంది.';
  }

  @override
  String occasionCostRemoved(String name) {
    return 'తీసేశారు: $name';
  }

  @override
  String get occasionExpenses => 'ఖర్చులు';

  @override
  String get occasionExpensesNone => 'ఇంకా ఖర్చులు లేవు';

  @override
  String get occasionExpensesNoneBody =>
      'ఇక్కడి నుండి జోడించిన ఖర్చులు ఇక్కడే కనిపిస్తాయి, వాటి ఐటమ్ లెక్కలో కలుస్తాయి.';

  @override
  String get occasionPick => 'పాత ఖర్చులు ఎంచుకోండి';

  @override
  String get occasionPickTitle => 'ఖర్చులు ఎంచుకోండి';

  @override
  String get occasionPickFor => 'అవి దేనికోసం?';

  @override
  String get occasionPickHint => 'నోట్స్, కేటగిరీలు, అమౌంట్‌లతో వెతకవచ్చు.';

  @override
  String get occasionPickNone =>
      'ప్రతి ఖర్చు ఇప్పటికే ఏదో ఒక వేడుకకు చెందింది, లేదా ఇంకా ఖర్చులే లేవు.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఖర్చులు జోడించండి',
      one: '1 ఖర్చు జోడించండి',
      zero: 'ఖర్చులు ఎంచుకోండి',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఖర్చులు జోడించారు',
      one: '1 ఖర్చు జోడించారు',
      zero: '$count ఖర్చులు జోడించారు',
    );
    return '$_temp0: $name';
  }

  @override
  String get occasionWhole => 'మొత్తం వేడుక కోసం';

  @override
  String get occasionSaving => 'పొదుపు';

  @override
  String get occasionSave => 'దీనికోసం పొదుపు చేయండి';

  @override
  String get occasionSaveBody =>
      'లక్ష్యానికి ప్రతి నెలా కొంత డబ్బు వెళ్తుంది, ఈ ఖర్చులను అందులో నుండి చెల్లించవచ్చు.';

  @override
  String get occasionGoalNew => 'కొత్త లక్ష్యం చేయండి';

  @override
  String get occasionGoalNone => 'లక్ష్యం వద్దు';

  @override
  String get occasionGoalChange => 'వేరే లక్ష్యం ఎంచుకోండి';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$name” కోసం పొదుపు చేసే లక్ష్యం: $goal';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'ఇకపై ఏ లక్ష్యమూ దీనికోసం పొదుపు చేయదు: $name';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” లక్ష్యంలో ఇంకా $amount ఉన్నాయి. వాటిని ఏం చేయాలో ఆ లక్ష్యం పేజీలో నిర్ణయించండి.';
  }

  @override
  String occasionOver(String name) {
    return '“$name” ముగిసిందా?';
  }

  @override
  String get occasionOverBody =>
      'చివరికి ఎంత ఖర్చయిందో చూడటానికి దీన్ని ముగించండి.';

  @override
  String get occasionFinish => 'ఈ వేడుకను ముగించండి';

  @override
  String get occasionFinishShort => 'ముగించండి';

  @override
  String occasionFinishTitle(String name) {
    return 'వేడుకను ముగించండి: $name';
  }

  @override
  String get occasionFinishBody =>
      'చూసుకోవడానికి ఇది ఇక్కడే ఉంటుంది, తర్వాతిదాన్ని ప్లాన్ చేయడానికి ఉపయోగపడుతుంది.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఐటమ్‌లు ఇంకా సెటిల్ కాలేదు.',
      one: '1 ఐటమ్ ఇంకా సెటిల్ కాలేదు.',
      zero: '$count ఐటమ్‌లు ఇంకా సెటిల్ కాలేదు.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'ఎక్కువ ఖర్చు దీనికే';

  @override
  String occasionDone(String name) {
    return '$name: పూర్తయింది';
  }

  @override
  String get occasionReopen => 'మళ్లీ తెరవండి';

  @override
  String occasionReopened(String name) {
    return '$name: మళ్లీ తెరిచారు';
  }

  @override
  String get occasionNext => 'తర్వాతిదాన్ని ప్లాన్ చేయండి';

  @override
  String get occasionDelete => 'ఈ వేడుకను తీసేయండి';

  @override
  String occasionDeleted(String name) {
    return 'తీసేశారు: $name. దాని ఖర్చులు అలాగే ఉన్నాయి.';
  }

  @override
  String occasionForOne(String name) {
    return '“$name” కోసమా?';
  }

  @override
  String get occasionForAny => 'ఏదైనా వేడుక కోసమా?';

  @override
  String occasionFor(String name) {
    return '“$name” కోసం';
  }

  @override
  String occasionForCost(String name, String cost) {
    return '“$name” కోసం: $cost';
  }

  @override
  String get occasionAsk => 'ఇది దేనికోసం?';

  @override
  String get occasionNotFor => 'వేడుక కోసం కాదు';

  @override
  String get goalCover => 'దీన్ని లక్ష్యం నుండి చెల్లించండి';

  @override
  String get goalTarget => 'మీకు ఎంత కావాలి?';

  @override
  String get goalOpening => 'ఇప్పటికే పొదుపు చేసినది, ఉంటే';

  @override
  String get goalPace => 'ఎలా పొదుపు చేయాలనుకుంటున్నారు?';

  @override
  String get goalByDate => 'ఒక తేదీ నాటికి';

  @override
  String get goalDate => 'ఎప్పటికి కావాలి';

  @override
  String get goalByMonth => 'ప్రతి నెలా ఇంత';

  @override
  String get goalLater => 'తర్వాత చూద్దాం';

  @override
  String get goalMonthly => 'నెలకు అమౌంట్';

  @override
  String get goalRepeat => 'మళ్లీ వస్తుంది';

  @override
  String everyMonths(int count) {
    return '$count నెలలకోసారి';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'అంటే నెలకు $amount, $month నెలలో సిద్ధం.';
  }

  @override
  String get goalNoBank =>
      'Spendlight లెక్క మాత్రమే చూస్తుంది. డబ్బును ఎక్కడికీ పంపదు.';

  @override
  String get goalInIt => 'ఇప్పుడు ఈ లక్ష్యంలో';

  @override
  String goalHolds(String amount) {
    return 'ఇప్పుడు ఇందులో $amount ఉన్నాయి';
  }

  @override
  String get goalSoFar => 'ఇప్పటివరకు పక్కన పెట్టినవి';

  @override
  String goalOf(String amount) {
    return '$amountలో';
  }

  @override
  String get goalAMonth => 'నెలకు';

  @override
  String get goalLess => 'నెలవారీ అమౌంట్ తగ్గించండి';

  @override
  String get goalMore => 'నెలవారీ అమౌంట్ పెంచండి';

  @override
  String goalPaceSaved(String amount) {
    return 'ఇప్పుడు నెలకు $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'మీకు ఇది $date నాటికి కావాలి';
  }

  @override
  String goalGets(String amount) {
    return 'దీనికి ఈ నెల $amount వస్తాయి';
  }

  @override
  String get goalPausedBody => 'దీనికి డబ్బు ప్లాన్ చేయలేదు.';

  @override
  String get goalSpentOn => 'దీనికి ఖర్చు చేసినవి';

  @override
  String get goalKept => 'బిల్లు కోసం ఉంచినవి';

  @override
  String get goalNext => 'తర్వాతిదాన్ని ప్లాన్ చేయండి';

  @override
  String goalNextFor(String date) {
    return 'కొత్త లక్ష్యం, $date నాటికి';
  }

  @override
  String get goalAddMoney => 'డబ్బు జోడించండి';

  @override
  String get goalTakeOut => 'డబ్బు బయటకు తీయండి';

  @override
  String get goalTakeOutShort => 'బయటకు తీయండి';

  @override
  String get goalPause => 'ఈ లక్ష్యాన్ని ఆపి ఉంచండి';

  @override
  String get goalResume => 'ఈ లక్ష్యాన్ని మళ్లీ కొనసాగించండి';

  @override
  String get goalEnd => 'ఈ లక్ష్యాన్ని ముగించండి';

  @override
  String goalEnded(String name) {
    return '$name: ముగిసింది';
  }

  @override
  String get goalHistory => 'హిస్టరీ';

  @override
  String get goalChartNow => 'ఇప్పుడు';

  @override
  String get goalSetAside => 'పక్కన పెట్టినవి';

  @override
  String takeOutAmount(String amount) {
    return '$amount బయటకు తీయండి';
  }

  @override
  String saveAmount(String amount) {
    return '$amount సేవ్ చేయండి';
  }

  @override
  String get goalTakenOut => 'బయటకు తీసినవి';

  @override
  String get goalPurchase => 'కొనుగోలు';

  @override
  String get goalMoveSpent =>
      'ఈ డబ్బు ఇప్పుడు లక్ష్యంలో లేదు, లేదా ఒక బిల్లు కోసం ఉంచారు, కాబట్టి ఈ లైన్ ఇక్కడే ఉండాలి.';

  @override
  String get goalMoveRemoved => 'హిస్టరీ నుండి తీసేశారు';

  @override
  String get goalMoneyFreed => 'డబ్బు ఈ నెలలోకి తిరిగి వచ్చింది';

  @override
  String get goalMoneyAdded => 'పక్కన పెట్టారు';

  @override
  String goalFree(String amount) {
    return 'మిగిలిన $amount బయటకు తీయండి';
  }

  @override
  String get goalNotEnough => 'లక్ష్యంలో అంత డబ్బు లేదు.';

  @override
  String get goalFrom => 'ఎక్కడి నుండి తీయాలి';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'దీని తర్వాత ఖర్చుకు మిగిలేది: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return '$amount ఎక్కడికి వెళ్లాలి?';
  }

  @override
  String get goalEndMonth => 'తిరిగి ఈ నెలలోకి';

  @override
  String goalEndOther(String name) {
    return 'ఈ లక్ష్యంలోకి: $name';
  }

  @override
  String get goalEndKeep => 'పొదుపుగానే ఉంచండి';

  @override
  String get needs => 'అవసరాలు';

  @override
  String get wants => 'కోరికలు';

  @override
  String get savings => 'పొదుపు';

  @override
  String budgetTitle(String month) {
    return '$month నెల లిమిట్‌లు';
  }

  @override
  String get budgetChange => 'లిమిట్‌లు మార్చండి';

  @override
  String get budgetSet => 'లిమిట్‌లు పెట్టండి';

  @override
  String get budgetCategory => 'కేటగిరీకి లిమిట్ పెట్టండి';

  @override
  String get budgetBody =>
      'లిమిట్‌లు ఒక గైడ్ మాత్రమే. అవి ప్లాన్‌లో కనిపిస్తాయి, ఖర్చుకు మిగిలిన డబ్బును ఎప్పుడూ మార్చవు.';

  @override
  String get budgetFromMine => 'గత నెల నుండి';

  @override
  String get budgetNoLimits => 'లిమిట్‌లు వద్దు';

  @override
  String budgetNeedsLow(String amount) {
    return 'అవసరాల బిల్లులే $amount ఉన్నాయి, ఇది ఈ లిమిట్ కంటే ఎక్కువ.';
  }

  @override
  String get budgetSavingsNote =>
      'పొదుపు అంటే ప్రతి నెలా లక్ష్యాల కోసం పెట్టే అమౌంటే.';

  @override
  String get budgetLimit => 'నెలకు లిమిట్';

  @override
  String get budgetRemove => 'ఈ లిమిట్ తీసేయండి';

  @override
  String percentOfPay(int percent) {
    return 'మీ జీతంలో $percent%';
  }

  @override
  String get payFrom => 'ఎక్కడి నుండి చెల్లించాలి';

  @override
  String get payFromMonth => 'ఈ నెల డబ్బు';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'లక్ష్యం నుండి $goal వస్తాయి. మిగతా $rest ఈ నెల డబ్బు నుండి.';
  }

  @override
  String get goalPaysOnce =>
      'ఈ నెలకు మాత్రమే. కాపీ చేసిన బిల్లులను మళ్లీ నెల డబ్బు నుండే చెల్లిస్తారు.';

  @override
  String fromGoal(String amount) {
    return 'లక్ష్యం నుండి $amount';
  }

  @override
  String paidFromGoals(String amount) {
    return 'లక్ష్యాల నుండి మరో $amount చెల్లించారు. పక్కన పెట్టినప్పుడే అవి లెక్కలోకి వచ్చాయి.';
  }

  @override
  String leftToGoal(String name) {
    return 'ఈ లక్ష్యంలో పెట్టండి: $name';
  }

  @override
  String get incomeFor => 'ఈ డబ్బు ఎక్కడికి వెళ్లాలి?';

  @override
  String get incomeForMonth => 'ఈ నెల';

  @override
  String balanceWithGoals(String amount) {
    return 'లక్ష్యాల కోసం ఉన్న $amount కూడా ఇందులో ఉన్నాయి';
  }

  @override
  String get everyYear => 'ప్రతి ఏడాది';

  @override
  String get everyTwoYears => '2 ఏళ్లకోసారి';

  @override
  String goalNeedsMonthly(String amount) {
    return 'నెలకు $amount కావాలి';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'అంటే నెలకు $amount. ఎప్పటికి సిద్ధమవుతుందో చూడటానికి, సేవ్ చేశాక ప్రతి నెలా లక్ష్యాలకు ఎంత వెళ్లాలో ఎంచుకోండి.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'అంటే నెలకు $amount, కానీ దీనికంటే పైన ఉన్న లక్ష్యాలకే నెలవారీ అమౌంట్ అంతా అయిపోతుంది.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'అంటే నెలకు $amount. ఇప్పుడు లక్ష్యాల కోసం పెట్టిన అమౌంట్‌తో ఇది $month నెలలో సిద్ధమవుతుంది.';
  }

  @override
  String get goalsNoSalary =>
      'లక్ష్యాలు ఈ నెల జీతం కోసం ఆగాయి. జీతం జోడించలేదు, లేదా ఆలస్యం అని గుర్తించారు.';

  @override
  String get goalsNothingLeft =>
      'ఈ నెల బిల్లులకే అంతా అయిపోతుంది, కాబట్టి లక్ష్యాలకు ఏమీ మిగలదు.';

  @override
  String goalsLittleLeft(String amount) {
    return 'బిల్లుల తర్వాత, ఈ నెల లక్ష్యాలకు $amount మాత్రమే మిగులుతాయి.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, ఇంకా చెల్లించాలి';
  }

  @override
  String get goalGone => 'ఈ లక్ష్యం ఇప్పుడు ఇక్కడ లేదు.';

  @override
  String get goalNextBody =>
      'ఈ లక్ష్యం ముగుస్తుంది, తర్వాతిసారి కోసం కొత్తది మొదలవుతుంది.';

  @override
  String goalNextBodyDate(String date) {
    return 'ఈ లక్ష్యం ముగుస్తుంది, $date కోసం కొత్తది మొదలవుతుంది.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'ఇందులో మిగిలిన $amount కూడా దానిలోకి వెళ్తాయి.';
  }

  @override
  String get goalNextGo => 'మొదలుపెట్టండి';

  @override
  String get goalNextDone => 'తర్వాతి లక్ష్యం మొదలైంది';

  @override
  String get paceNeeded => 'మీ లక్ష్యాలకు కావాల్సింది';

  @override
  String moneyBackGoal(String amount, String goal) {
    return 'ఇది “$goal” లక్ష్యం నుండి చెల్లించినది, కాబట్టి $amount తిరిగి అందులోకే వెళ్తాయి. ఖర్చుకు మిగిలిన డబ్బు మారదు.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return 'ముందుగా “$goal” లక్ష్యం నుండి చెల్లించారు, కాబట్టి $amount తిరిగి అందులోకే వెళ్తాయి. మిగతాది మాత్రమే ఈ నెల ఖర్చును తగ్గిస్తుంది.';
  }

  @override
  String intoGoal(String amount) {
    return 'లక్ష్యంలోకి $amount';
  }

  @override
  String get debtLent => 'ఇచ్చిన అప్పు';

  @override
  String get debtGotBack => 'తిరిగి వచ్చినవి';

  @override
  String get debtBorrowed => 'తీసుకున్న అప్పు';

  @override
  String get debtPaidBack => 'తిరిగి ఇచ్చినవి';

  @override
  String get debtFromBefore => 'ముందు నుండి ఉన్నది';

  @override
  String get debtToGetBack => 'మీకు రావాలి';

  @override
  String get debtToPayBack => 'మీరు ఇవ్వాలి';

  @override
  String debtGetBackAmount(String amount) {
    return 'మీకు $amount రావాలి';
  }

  @override
  String debtOweAmount(String amount) {
    return 'మీరు $amount ఇవ్వాలి';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది',
      one: '1 వ్యక్తి',
      zero: '$count మంది',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name మీకు ఇవ్వాలి';
  }

  @override
  String debtYouOwe(String name) {
    return 'మీరు ఇవ్వాలి: $name';
  }

  @override
  String get debtAllSettled => 'బాకీలు ఏమీ లేవు';

  @override
  String get debtSettled => 'సెటిల్ అయినవి';

  @override
  String get debtEmptyTitle => 'అప్పు ఇవ్వలేదు, తీసుకోలేదు';

  @override
  String get debtEmptyBody =>
      'ఫ్రెండ్‌కు ఇచ్చిన అప్పును, లేదా వారి దగ్గర తీసుకున్న అప్పును ఇక్కడ రాసుకోండి. పేరు టైప్ చేస్తే చాలు. Spendlight మీ కాంటాక్ట్‌లను ఎప్పుడూ చూడదు.';

  @override
  String get debtRule =>
      'మీరు అప్పు ఇచ్చిన డబ్బు ఖర్చుకు మిగిలిన దానిలో తగ్గుతుంది, కానీ అది ఖర్చు కాదు. తిరిగి వచ్చినప్పుడు మళ్లీ కలుస్తుంది.';

  @override
  String get debtRuleBorrowed =>
      'మీరు అప్పు తీసుకున్న డబ్బు ఖర్చుకు మిగిలిన దానిలో కలుస్తుంది, కానీ అది ఆదాయం కాదు. తిరిగి ఇచ్చినప్పుడు మళ్లీ తగ్గుతుంది.';

  @override
  String get debtPersonGone => 'ఈ వ్యక్తి ఇప్పుడు మీ లిస్ట్‌లో లేరు.';

  @override
  String debtAllBack(String amount) {
    return 'మొత్తం $amount తిరిగి వచ్చాయి';
  }

  @override
  String debtAllPaid(String amount) {
    return 'మొత్తం $amount తిరిగి ఇచ్చాను';
  }

  @override
  String debtSettledWith(String name) {
    return 'సెటిల్ అయింది: $name';
  }

  @override
  String get debtCopy => 'మెసేజ్ కాపీ చేయండి';

  @override
  String get debtCopied => 'కాపీ అయింది. ఏ చాట్‌లోనైనా పేస్ట్ చేయండి.';

  @override
  String debtMessage(String amount) {
    return 'మీరు నాకు $amount ఇవ్వాలి';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'మీరు నాకు $amount ఇవ్వాలి. దేనికంటే: $reason';
  }

  @override
  String get debtRename => 'పేరు మార్చండి';

  @override
  String get debtRemovePerson => 'లిస్ట్ నుండి తీసేయండి';

  @override
  String debtPersonRemoved(String name) {
    return 'లిస్ట్ నుండి తీసేశారు: $name';
  }

  @override
  String debtNotSettled(String name) {
    return 'మళ్లీ ఏదో బాకీ ఉంది, కాబట్టి ఈ పేరు లిస్ట్‌లోనే ఉంటుంది: $name.';
  }

  @override
  String get debtNameTaken => 'ఇప్పటికే ఈ పేరుతో వేరొకరు ఉన్నారు';

  @override
  String get debtNameHelper =>
      'టైప్ చేస్తే చాలు. మీ కాంటాక్ట్‌లను ఎప్పుడూ చదవదు.';

  @override
  String get debtNote => 'దేనికోసం?';

  @override
  String get debtWhat => 'ఏం జరిగింది';

  @override
  String get debtBefore => 'ముందు నుండి ఉన్నది';

  @override
  String get debtBeforeHint =>
      'ఈ బాకీ ముందు నుండే ఉంది, కాబట్టి ఈ నెల మిగిలిన డబ్బు మారదు.';

  @override
  String debtLentHint(String amount) {
    return 'తిరిగి వచ్చే వరకు ఖర్చుకు మిగిలిన డబ్బు $amount తగ్గుతుంది. ఇది ఖర్చు కాదు.';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'ఖర్చుకు మిగిలిన డబ్బు $amount పెరుగుతుంది. ఇది ముందు నుండి మీ డబ్బే, కాబట్టి ఆదాయం కాదు.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'మీరు తిరిగి ఇచ్చే వరకు ఖర్చుకు మిగిలిన డబ్బు $amount పెరుగుతుంది. ఇది ఆదాయం కాదు.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'ఖర్చుకు మిగిలిన డబ్బు $amount తగ్గుతుంది. అది కొంతకాలమే మీ దగ్గర ఉంది, కాబట్టి ఇది ఖర్చు కాదు.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return 'అప్పుడు $name మీకు $amount ఇవ్వాలి.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'అప్పుడు మీరు $amount ఇవ్వాలి: $name.';
  }

  @override
  String debtThenSettled(String name) {
    return 'అప్పుడు ఏ బాకీ ఉండదు: $name.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': 'మీరు ఇచ్చిన అప్పు: $name, $amount',
      'gotBack': 'మీకు తిరిగి వచ్చినవి: $name, $amount',
      'borrowed': 'మీరు తీసుకున్న అప్పు: $name, $amount',
      'other': 'మీరు తిరిగి ఇచ్చినవి: $name, $amount',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'బిల్లు పంచుకోండి';

  @override
  String get splitYourShare => 'మీ వాటా';

  @override
  String get splitWhole => 'మొత్తం బిల్లు';

  @override
  String get splitIPaid => 'నేను చెల్లించాను';

  @override
  String get splitSomeonePaid => 'ఫ్రెండ్ చెల్లించారు';

  @override
  String get splitWhoPaid => 'ఎవరు చెల్లించారు?';

  @override
  String get splitName => 'ఫ్రెండ్ పేరు';

  @override
  String get splitAdd => 'ఈ పేరు జోడించండి';

  @override
  String splitTakeOut(String name) {
    return 'తీసేయండి: $name';
  }

  @override
  String get splitEqual => 'సమాన వాటాలు';

  @override
  String get splitOwn => 'వేర్వేరు అమౌంట్‌లు';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count మంది',
      one: '1 వ్యక్తి',
      zero: '$count మంది',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'వారిలో మీరూ ఒకరు';

  @override
  String get splitFewer => 'ఒకరిని తగ్గించండి';

  @override
  String get splitMore => 'ఒకరిని పెంచండి';

  @override
  String get splitYourPart => 'మీ వాటా';

  @override
  String splitLentHint(String own, String lent) {
    return 'మీ వాటా $own మాత్రమే ఖర్చు. మిగతా $lent ఇచ్చిన అప్పు, వాళ్లు తిరిగి ఇచ్చినప్పుడు మళ్లీ కలుస్తాయి.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'మీ వాటా $own ఖర్చు, దాన్ని మీరు ఇవ్వాల్సింది: $name. తిరిగి ఇచ్చినప్పుడు మిగిలిన డబ్బు తగ్గుతుంది.';
  }

  @override
  String get splitNeedsName => 'బిల్లును మీతో పంచుకునేవారిని జోడించండి.';

  @override
  String get splitNeedsPayer => 'ఎవరు చెల్లించారో రాయండి.';

  @override
  String get splitTooMuch =>
      'మిగతావారి వాటాలు చాలా ఎక్కువగా ఉన్నాయి. బిల్లులో మీకు ఏమీ మిగలలేదు.';

  @override
  String get splitTooSmall => 'ఈ బిల్లు పంచుకోలేనంత చిన్నది.';

  @override
  String get splitStop => 'పంచుకోవద్దు';

  @override
  String get splitOnlyLend => 'అప్పు ఇవ్వడం లేదా తీసుకోవడం మాత్రమే';

  @override
  String splitPaidFor(String names) {
    return 'వీరి తరఫున మీరు చెల్లించారు: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'చెల్లించిన వ్యక్తి: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'మీ వాటా $own, ఇచ్చిన అప్పు $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. ఇచ్చిన అప్పు $amount.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. మీరు $amount ఇవ్వాలి: $name.';
  }

  @override
  String get splitDeleted => 'ఖర్చును, దానికి సంబంధించిన బాకీని తొలగించారు';

  @override
  String get splitDeletedPaid =>
      'ఖర్చు తొలగించారు. దానికి తిరిగి ఇచ్చిన లేదా తిరిగి వచ్చిన డబ్బు ఇంకా “ఇచ్చిన, తీసుకున్న అప్పులు”లో ఉంది.';

  @override
  String get splitMoneyBack =>
      'మీ సొంత వాటాకు రీఫండ్ వచ్చినప్పుడు. ఇది మీ ఖర్చును తగ్గిస్తుంది. ఫ్రెండ్ మీకు డబ్బు తిరిగి ఇస్తే, ఇక్కడ కాకుండా “ఇచ్చిన, తీసుకున్న అప్పులు”లో వారి పేరును నొక్కండి.';

  @override
  String incomeInGoal(String goal) {
    return 'ఇది ఈ లక్ష్యం కోసం పక్కన పెట్టినది: $goal. దీన్ని మార్చినా, తొలగించినా లక్ష్యం కూడా మారుతుంది.';
  }

  @override
  String get importGoalShort =>
      'ఇక్కడ ఇప్పుడు ఉన్నవాటితో కలిపితే, ఒక లక్ష్యంలో ఉన్న డబ్బు కంటే ఎక్కువ దాని నుండి చెల్లించినట్టు అవుతుంది. ఏదీ ఇంపోర్ట్ కాలేదు.';

  @override
  String get goalVeryLong => 'ఇలా అయితే 50 సంవత్సరాల కంటే ఎక్కువ పడుతుంది.';

  @override
  String get reminders => 'బిల్లు రిమైండర్‌లు';

  @override
  String get remindersTurnOn => 'బిల్లుల గురించి నాకు గుర్తు చేయండి';

  @override
  String get remindersHint =>
      'Spendlight లాక్ అయి ఉన్నా మీ ఫోన్ వీటిని చూపిస్తుంది.';

  @override
  String get remindersOffTitle => 'ఏ బిల్లూ మర్చిపోరు';

  @override
  String get remindersOffBody =>
      'గడువుకు ఒక రోజు ముందు, లేదా మీకు వీలైనప్పుడు రిమైండర్ పొందండి.';

  @override
  String get remindersBlocked =>
      'Spendlight నోటిఫికేషన్‌లు చూపించడానికి మీ ఫోన్ అనుమతించడం లేదు, కాబట్టి రిమైండర్‌లు రాలేవు.';

  @override
  String get remindersStopped =>
      'మీ ఫోన్ బ్యాక్‌గ్రౌండ్‌లో Spendlightను ఆపేస్తోంది, కాబట్టి రిమైండర్‌లు రావు.';

  @override
  String get openPhoneSettings => 'ఫోన్ సెట్టింగ్స్ తెరవండి';

  @override
  String get reminderNone => 'ప్రస్తుతం గుర్తు చేయాల్సిన బిల్లులు లేవు.';

  @override
  String reminderNext(String date, String time) {
    return 'తర్వాతి రిమైండర్: $date, సుమారు $time';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count బిల్లులకు గడువు తేదీ లేదు, కాబట్టి వాటికి రిమైండర్‌లు రావు',
      one: '1 బిల్లుకు గడువు తేదీ లేదు, కాబట్టి దానికి రిమైండర్ రాదు',
      zero: '$count బిల్లులకు గడువు తేదీ లేదు, కాబట్టి వాటికి రిమైండర్‌లు రావు',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'గడువుకు ఎన్ని రోజుల ముందు';

  @override
  String get onTheDay => 'అదే రోజు';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజులు',
      one: '1 రోజు',
      zero: '$count రోజులు',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజుల ముందు',
      one: '1 రోజు ముందు',
      zero: '$count రోజుల ముందు',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return 'సుమారు $time';
  }

  @override
  String get remindersTimeHint =>
      'బ్యాటరీ ఆదా చేయడానికి మీ ఫోన్ దీన్ని కొంచెం ఆలస్యంగా చూపించవచ్చు.';

  @override
  String get remindersNewMonth => 'కొత్త నెలను సెటప్ చేయమని కూడా గుర్తు చేయండి';

  @override
  String get remindersShow => 'రిమైండర్‌లో ఏం కనిపించాలి';

  @override
  String get remindersCount => 'ఎన్ని బిల్లులు అనేది మాత్రమే';

  @override
  String get remindersNames => 'వాటి పేర్లు';

  @override
  String get remindersAmounts => 'పేర్లు, అమౌంట్‌లు';

  @override
  String get remindersCountNote =>
      'Spendlight లాక్ అయి ఉన్నప్పుడు కూడా దీన్ని చూపించడానికి, మీ ఫోన్ బిల్లుల సంఖ్యను, వాటి తేదీలను ఎన్‌క్రిప్ట్ అయిన డేటా బయట ఉంచుతుంది.';

  @override
  String get remindersAppHides =>
      '“సెట్టింగ్స్”లో “అమౌంట్‌లు దాచండి” ఆన్‌లో ఉంది, కాబట్టి రిమైండర్‌లలో పేర్లు మాత్రమే కనిపిస్తాయి.';

  @override
  String get remindersNamesNote =>
      'Spendlight లాక్ అయి ఉన్నప్పుడు కూడా దీన్ని చూపించడానికి, మీ ఫోన్ దీన్ని ఎన్‌క్రిప్ట్ అయిన డేటా బయట ఉంచుతుంది. మీ స్క్రీన్‌పై దీన్ని ఇతరులు చూడవచ్చు.';

  @override
  String get remindersMissing => 'రిమైండర్‌లు రావడం లేదా?';

  @override
  String get remindersMissingBody =>
      'కొన్ని ఫోన్‌లు వాడుకలో లేని యాప్‌లను ఆపేస్తాయి, దాంతో రిమైండర్‌లు కూడా ఆగిపోతాయి. మీ ఫోన్ సెట్టింగ్స్‌లో Spendlight దానంతట అదే మొదలయ్యేలా, బ్యాటరీని పరిమితి లేకుండా వాడేలా అనుమతించండి. రిమైండర్‌లు రావాలంటే కనీసం రెండు నెలలకు ఒకసారి మీరు Spendlightను తెరవాలి.';

  @override
  String get reminderTest => 'టెస్ట్ రిమైండర్ పంపండి';

  @override
  String get reminderTestTitle => 'టెస్ట్ రిమైండర్';

  @override
  String get reminderTestBody => 'బిల్లు రిమైండర్‌లు మీకు అందుతాయి.';

  @override
  String get reminderTestSent =>
      'ఇప్పుడు Spendlightను మూసేయండి. ఒకటి రెండు నిమిషాల్లో టెస్ట్ వస్తుంది.';

  @override
  String get reminderHidden => 'మీకు ఒక రిమైండర్ ఉంది';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count బిల్లులు',
      one: '1 బిల్లు',
      zero: '$count బిల్లులు',
    );
    return '$_temp0, గడువు: $date';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$first నుండి $last వరకు గడువు ఉన్న బిల్లులు $count';
  }

  @override
  String get reminderOpen => 'వివరాల కోసం Spendlight తెరవండి.';

  @override
  String reminderMore(int count) {
    return 'మరో $count';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count బిల్లుల చెల్లింపు ఆటోమేటిక్‌గా జరుగుతుంది. మీ అకౌంట్‌లో సరిపడా డబ్బు ఉంచండి.',
      one: '1 బిల్లు చెల్లింపు ఆటోమేటిక్‌గా జరుగుతుంది. మీ అకౌంట్‌లో సరిపడా డబ్బు ఉంచండి.',
      zero:
          '$count బిల్లుల చెల్లింపు ఆటోమేటిక్‌గా జరుగుతుంది. మీ అకౌంట్‌లో సరిపడా డబ్బు ఉంచండి.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month నెలను ఇప్పుడు సెటప్ చేయవచ్చు.';
  }

  @override
  String get reminderSetUpBody => 'గత నెల బిల్లులను కాపీ చేయండి.';

  @override
  String get reminderLast => 'రిమైండర్‌లు వస్తూ ఉండాలంటే Spendlight తెరవండి';

  @override
  String get reminderLastBody => 'రాబోయే నెలల బిల్లులు ఇంకా ప్లాన్ చేయలేదు.';

  @override
  String get remindersOffer => 'బిల్లుల గడువుకు ముందు రిమైండర్ కావాలా?';

  @override
  String get remindersChoose => 'రిమైండర్‌లు ఎంచుకోండి';

  @override
  String get remindersNo => 'వద్దు, థాంక్స్';

  @override
  String wasDue(String date) {
    return 'గడువు దాటింది: $date';
  }

  @override
  String get reminder => 'రిమైండర్';

  @override
  String get reminderToPay => 'చెల్లించమని గుర్తు చేయండి';

  @override
  String get reminderPaidAutomatically => 'ఆటోమేటిక్ చెల్లింపు';

  @override
  String get reminderOff => 'రిమైండర్ వద్దు';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI, స్టాండింగ్ ఆర్డర్‌ల కోసం. అకౌంట్‌లో సరిపడా డబ్బు ఉండేలా ఒక రోజు లేదా ఇంకా ముందే గుర్తు చేస్తాం. చెల్లించినట్టు మీరే గుర్తించండి.';

  @override
  String get noCategory => 'కేటగిరీ లేదు';

  @override
  String get insightsHidden =>
      'మీ అమౌంట్‌లతో పాటు చార్ట్‌లు కూడా దాచి ఉన్నాయి.';

  @override
  String get showAmounts => 'అమౌంట్‌లు చూపించండి';

  @override
  String insightsNothing(String month) {
    return '$month నెలలో ఏదీ నమోదు చేయలేదు.';
  }

  @override
  String insightsSoFar(String month) {
    return 'బిల్లులు, ఖర్చు: $month నెలలో ఇప్పటివరకు';
  }

  @override
  String insightsWhole(String month) {
    return 'బిల్లులు, ఖర్చు: $month';
  }

  @override
  String get insightsAsTables => 'టేబుల్‌లుగా చూపించండి';

  @override
  String get insightsAsCharts => 'చార్ట్‌లుగా చూపించండి';

  @override
  String insightsGoals(String amount) {
    return 'లక్ష్యాల నుండి మరో $amount చెల్లించారు, అవి ఇందులో లేవు.';
  }

  @override
  String get insightsUntracked => 'మీ బ్యాలెన్స్ చెక్ నుండి';

  @override
  String get insightsNegative => 'ఖర్చు చేసిన దానికంటే ఎక్కువ తిరిగి వచ్చింది';

  @override
  String get paceNoUntracked => 'మీరు నమోదు చేయని ఖర్చు కూడా ఇందులో లేదు.';

  @override
  String get paceNoGoals => 'లక్ష్యాల నుండి చెల్లించింది ఇందులో లేదు.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'ఇప్పటివరకు: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month నెల మొదటి $count రోజులు',
      one: '$month నెల మొదటి రోజు',
      zero: '$month నెల మొదటి $count రోజులు',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'మీరు $month నెల మధ్యలో మొదలుపెట్టారు, కాబట్టి ఇప్పుడే సరిగ్గా పోల్చడం కుదరదు.';
  }

  @override
  String get insightsTrend => 'ఆరు నెలలు';

  @override
  String get insightsGroups => 'అవసరాలు, కోరికలు, పొదుపు';

  @override
  String get insightsTables => 'చార్ట్‌ల బదులు టేబుల్‌లు చూపించండి';

  @override
  String get stateEmpty => 'ఏమీ సేవ్ చేయలేదు';

  @override
  String get stateSoFar => 'ఇప్పటివరకు';

  @override
  String get stateNotSetUp => 'బిల్లులు జోడించలేదు';

  @override
  String statePartway(String date) {
    return '$date నుండి';
  }

  @override
  String get stateNothingLogged => 'ఖర్చు నమోదు చేయలేదు';

  @override
  String openMonth(String month) {
    return '$month నెలను తెరవండి';
  }

  @override
  String get dueDayShort => 'గడువు తేదీ';

  @override
  String get trendOutline => 'గీతతో మాత్రమే ఉన్న బార్ అంటే పూర్తి కాని నెల.';

  @override
  String get trendGroups =>
      'కేటగిరీలను ఇప్పుడున్న సెట్టింగ్ ప్రకారమే అవసరాలుగా లేదా కోరికలుగా లెక్కిస్తాం.';

  @override
  String chartMore(int count) {
    return 'మరో $count';
  }

  @override
  String get yearReview => 'ఏడాది రివ్యూ';

  @override
  String get yearReviewHint =>
      'ఏడాది మొత్తం ఒకే పేజీలో, PDFగా సేవ్ చేసుకోవచ్చు';

  @override
  String get yearPrevious => 'మునుపటి ఏడాది';

  @override
  String get yearNext => 'తర్వాతి ఏడాది';

  @override
  String get yearCost => 'బిల్లులు, ఖర్చు';

  @override
  String get yearCostSoFar => 'ఇప్పటివరకు బిల్లులు, ఖర్చు';

  @override
  String yearEmptyTitle(String year) {
    return '$yearలో చూపించడానికి ఇంకా ఏమీ లేదు';
  }

  @override
  String get yearEmptyBody =>
      'ఈ ఏడాదిలో ఏ నెలలోనైనా బిల్లులు లేదా ఖర్చులు ఉంటే, వాటి మొత్తం ఇక్కడ కనిపిస్తుంది.';

  @override
  String get yearMoneyIn => 'వచ్చిన డబ్బు';

  @override
  String get yearSetAside => 'పక్కన పెట్టినవి';

  @override
  String get yearTakenOut => 'లక్ష్యాల నుండి తిరిగి తీసినవి';

  @override
  String get yearLeft => 'మిగిలినవి';

  @override
  String get yearLeftSoFar => 'ఇప్పటివరకు మిగిలినవి';

  @override
  String get yearShort => 'వచ్చిన దానికంటే ఎక్కువ';

  @override
  String get yearCarry =>
      'ఒక నెల నుండి తర్వాతి నెలకు వెళ్లిన డబ్బును ఒక్కసారే లెక్కించాం.';

  @override
  String yearBroughtIn(String amount) {
    return 'వచ్చిన డబ్బులో $amount అంతకు ముందు మిగిలినవి.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'అంతకు ముందు ఎక్కువ ఖర్చు చేయడం వల్ల వచ్చిన డబ్బు $amount తగ్గింది.';
  }

  @override
  String yearUntracked(String amount) {
    return 'ఖర్చులో $amount నమోదు చేయనివి. బ్యాలెన్స్ చెక్‌లలో ఇవి తెలిశాయి.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$months: బిల్లులు జోడించలేదు, కాబట్టి ఈ నెలలు లెక్కలో లేవు.',
      one: '$months: బిల్లులు జోడించలేదు, కాబట్టి ఈ నెల లెక్కలో లేదు.',
      zero: '$months: బిల్లులు జోడించలేదు, కాబట్టి ఈ నెలలు లెక్కలో లేవు.',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$months: అన్ని ఖర్చులు నమోదు చేయలేదు, కాబట్టి ఈ నెలలు పూర్తిగా లేవు.',
      one: '$months: అన్ని ఖర్చులు నమోదు చేయలేదు, కాబట్టి ఈ నెల పూర్తిగా లేదు.',
      zero:
          '$months: అన్ని ఖర్చులు నమోదు చేయలేదు, కాబట్టి ఈ నెలలు పూర్తిగా లేవు.',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'నెలల వారీగా';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'ఎక్కువ ఖర్చయిన నెల: $month, $amount.';
  }

  @override
  String get yearCategories => 'ఎక్కడికి వెళ్లింది';

  @override
  String get yearExpenses => 'అన్నిటికంటే పెద్ద ఖర్చులు';

  @override
  String get yearExpensesHint => 'ఈ లిస్ట్‌లో బిల్లులు లేవు.';

  @override
  String yearCompared(String year) {
    return '$yearతో పోలిస్తే';
  }

  @override
  String yearComparedMonths(String months) {
    return 'రెండు ఏళ్లలోనూ పూర్తిగా ఉన్న నెలలు మాత్రమే: $months.';
  }

  @override
  String get yearNotCompared =>
      'సరిగ్గా పోల్చడం ఇంకా కుదరదు. రెండు ఏళ్లలోనూ పూర్తిగా ఉన్న మూడు నెలలు కావాలి.';

  @override
  String yearWas(String now, String before) {
    return '$now, ముందు $before';
  }

  @override
  String get yearSame => 'మార్పు లేదు';

  @override
  String get yearDearer => 'పెరిగిన బిల్లులు';

  @override
  String get yearDearerHint =>
      'ఫిక్స్‌డ్ అమౌంట్ ఉన్న బిల్లులు మాత్రమే. ప్రతిసారీ మారేవి ఇందులో లేవు.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month నెల నుండి $now, ముందు $before';
  }

  @override
  String get yearGoals => 'మొత్తం డబ్బు పోగైన లక్ష్యాలు';

  @override
  String get yearTotal => 'మొత్తం';

  @override
  String get yearPdf => 'PDFగా సేవ్ చేయండి';

  @override
  String get yearPdfHint =>
      'ప్రింట్ చేయడానికి లేదా దాచుకోవడానికి, లేత రంగుల్లో';

  @override
  String yearPdfPage(int page, int count) {
    return 'పేజీ $page / $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'ఇంకా చెల్లించని బిల్లులు, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return 'ఇంకా చెల్లించనివి $amount';
  }

  @override
  String get chartNotLogged => 'నమోదు చేయలేదు';

  @override
  String get chartEveryday => 'రోజువారీ ఖర్చు';

  @override
  String get chartNoBills => 'బిల్లులు ఇందులో లేవు';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'మొదటి $count రోజులు',
      one: 'మొదటి రోజు',
      zero: 'మొదటి $count రోజులు',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'మొత్తం $count రోజులు: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month నెలలో $amount.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month నెలలో $count రోజుల్లో $amount.';
  }

  @override
  String chartPlanned(String amount) {
    return 'ప్లాన్ చేసినవి $amount';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'ఇంకా ప్లాన్ చేసినవి $amount';
  }

  @override
  String get chartFree => 'మిగిలినవి';

  @override
  String get remindersOnBlocked => 'ఆన్‌లో ఉంది, కానీ మీ ఫోన్ బ్లాక్ చేసింది';

  @override
  String get homeWidget => 'విడ్జెట్‌లు';

  @override
  String get homeWidgetAmountsOn => 'అమౌంట్‌లు చూపిస్తుంది';

  @override
  String get homeWidgetAmountsOff => 'అమౌంట్‌లు దాచి ఉన్నాయి';

  @override
  String get homeWidgetLater => 'Spendlight తెరవండి';

  @override
  String get homeWidgetHidden => 'అమౌంట్‌లు దాచి ఉన్నాయి';

  @override
  String get homeWidgetAdd => 'హోమ్ స్క్రీన్‌కు జోడించండి';

  @override
  String get homeWidgetIsThere =>
      'ఇది మీ హోమ్ స్క్రీన్‌పై ఉంది. సైజ్ మార్చడానికి అక్కడ దాన్ని నొక్కి పట్టుకోండి.';

  @override
  String get homeWidgetByHand =>
      'దీన్ని జోడించడానికి, హోమ్ స్క్రీన్‌పై ఖాళీ చోట నొక్కి పట్టుకోండి, విడ్జెట్‌లు ఎంచుకుని, తర్వాత Spendlight ఎంచుకోండి.';

  @override
  String get homeWidgetShow => 'అమౌంట్‌లు చూపించండి';

  @override
  String get homeWidgetShowHint =>
      'అమౌంట్‌లు, పేర్లు, Spendlight లాక్ అయి ఉన్నా సరే';

  @override
  String get homeWidgetHiddenNote =>
      'అమౌంట్‌లు లేకపోతే విడ్జెట్‌లో చుక్కలు మాత్రమే ఉంటాయి, పేర్లు ఉండవు.';

  @override
  String get homeWidgetWarning =>
      'అమౌంట్‌లు ఆన్ చేస్తే, మీ హోమ్ స్క్రీన్ చూసే ఎవరికైనా అవి కనిపిస్తాయి, Spendlight లాక్ అయి ఉన్నా సరే. అప్పుడు అవి మీ ఎన్‌క్రిప్ట్ అయిన డేటా బయట ఉంటాయి.';

  @override
  String get homeWidgetAppHides =>
      '“సెట్టింగ్స్”లో “అమౌంట్‌లు దాచండి” ఆన్‌లో ఉంది, కాబట్టి విడ్జెట్ కూడా వాటిని దాచిపెడుతుంది.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'తేదీలు షేర్ అవుతాయి';

  @override
  String get eventCounterOff => 'ఏదీ షేర్ కాదు';

  @override
  String get eventCounterDates => 'తేదీలు షేర్ చేయండి';

  @override
  String get eventCounterDatesHint =>
      'బిల్లులు, లోన్‌లు, లక్ష్యాలు, దాని ఈవెంట్‌ల బడ్జెట్‌లు';

  @override
  String get eventCounterAmounts => 'అమౌంట్‌లతో';

  @override
  String get eventCounterAmountsHint =>
      'ఎంత కట్టాలి, ఎంత అనుకున్నారు, ఎంత ఖర్చయింది';

  @override
  String get eventCounterSees =>
      'అప్పుడు ప్రతి బిల్లు, లోన్, లక్ష్యం పేరు, దాన్ని కట్టాల్సిన, అది ముగిసే లేదా సిద్ధం కావాల్సిన రోజు Event Counterకు కనిపిస్తాయి. దాని ఈవెంట్‌ల కోసం ఇక్కడ చేసిన బడ్జెట్‌ల పేర్లు కూడా కనిపిస్తాయి.';

  @override
  String get eventCounterWarning =>
      'ఇవన్నీ Spendlight PIN లేకుండానే అది చూపించగలదు. అప్పుడు ఇవి మీ ఎన్‌క్రిప్ట్ అయిన డేటా బయట ఒక చిన్న ఫైల్‌లో ఉంటాయి.';

  @override
  String get eventCounterForms =>
      'షేర్ చేయడం ఆఫ్‌లో ఉన్నా, పేరు, రోజు నింపిన ఫారమ్‌ను Event Counter ఇక్కడ తెరవగలదు. మీరు “సేవ్ చేయండి” నొక్కే వరకు ఏదీ సేవ్ కాదు, మీరు ఏం చేశారో దానికి చెప్పము.';

  @override
  String get eventCounterAppHides =>
      '“సెట్టింగ్స్”లో “అమౌంట్‌లు దాచండి” ఆన్‌లో ఉంది, కాబట్టి Event Counterకు అమౌంట్‌లు కనిపించవు.';

  @override
  String get quickAddMore => 'ఖర్చు జోడించడానికి మరిన్ని మార్గాలు';

  @override
  String get quickAddIcon => 'యాప్ ఐకాన్ నుండి';

  @override
  String get quickAddIconHint =>
      'Spendlight ఐకాన్‌ను నొక్కి పట్టుకుని “ఖర్చు జోడించండి” ఎంచుకోండి.';

  @override
  String get quickAddTile => 'క్విక్ సెట్టింగ్స్ నుండి';

  @override
  String get quickAddTileHint =>
      'మీ ఫోన్ క్విక్ సెట్టింగ్స్‌ను కిందికి లాగి, టైల్స్‌ను ఎడిట్ చేసి, “ఖర్చు జోడించండి”ని జోడించండి.';

  @override
  String get quickAddLock => 'ముందు మీ PIN అడుగుతుంది';

  @override
  String get quickAddLockHint =>
      'Spendlight లాక్ అయి ఉంటే, అన్‌లాక్ చేయండి, ఖర్చు జోడించే పేజీ తెరుచుకుంటుంది.';

  @override
  String insightsNoSpending(String month) {
    return '$month నెలలో బిల్లులు గానీ, ఖర్చు గానీ లేవు.';
  }

  @override
  String backToMonth(String month) {
    return '$monthకి తిరిగి వెళ్లండి';
  }

  @override
  String get welcomeGoogle =>
      'మీ డబ్బు వివరాలను ఎన్‌క్రిప్ట్ చేసి బ్యాకప్ ఉంచుతుంది';

  @override
  String get haveBackupFile => 'నా దగ్గర బ్యాకప్ ఫైల్ ఉంది';

  @override
  String get safeNone => 'ఇంకా బ్యాకప్ లేదు';

  @override
  String get goalGiveMore => 'ఎక్కువ ఇవ్వండి';

  @override
  String get safeBody =>
      'ఈ ఫోన్ పోతే అందులోని అంతా పోతుంది. బ్యాకప్ దాన్ని తిరిగి తెస్తుంది.';

  @override
  String get safeGoogle => 'Googleతో బ్యాకప్ చేయండి';

  @override
  String get shortcutSplit => 'పంచుకోండి';

  @override
  String get shortcutEvents => 'వేడుకలు';

  @override
  String get tabBills => 'బిల్లులు';

  @override
  String get tabActivity => 'లావాదేవీలు';

  @override
  String get activityEmptyTitle => 'ఇక్కడ ఇంకా ఏమీ లేదు';

  @override
  String get activityEmptyBody =>
      'అన్ని నెలల ఖర్చులు, చెల్లించిన బిల్లులు, లక్ష్యాల డబ్బు, ఇచ్చిన లేదా తీసుకున్న అప్పులు ఇక్కడ కనిపిస్తాయి.';

  @override
  String get billPaid => 'చెల్లించిన బిల్లు';

  @override
  String billFor(String month) {
    return '$month నెల బిల్లు';
  }

  @override
  String moveItem(String name) {
    return 'జరపండి: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: ఇప్పుడు $countలో $positionవ స్థానం';
  }

  @override
  String get tabs => 'ట్యాబ్‌లు';

  @override
  String get tabsShown => 'కింద కనిపించేవి';

  @override
  String get tabsRoom => 'హోమ్, ఇంకా మూడు వరకు';

  @override
  String get tabsMonthHint => 'ఎప్పుడూ మొదట వస్తుంది';

  @override
  String get tabsBillsHint => 'అద్దె, EMIలు, మళ్లీ మళ్లీ వచ్చే ఇతర బిల్లులు';

  @override
  String tabsRemove(String name) {
    return 'తీసేయండి: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'జోడించండి: $name';
  }

  @override
  String get tabsOthers => 'కింద కనిపించనివి';

  @override
  String get tabsOthersHint =>
      'వీటిని “సెట్టింగ్స్” నుండి ఎప్పుడైనా తెరవవచ్చు.';

  @override
  String get tabsFull =>
      'హోమ్ పక్కన మూడు పడతాయి. మరొకటి జోడించడానికి ఒకటి తీసేయండి. వీటిని “సెట్టింగ్స్” నుండి ఎప్పుడైనా తెరవవచ్చు.';

  @override
  String get layoutUsual => 'మామూలు లేఅవుట్‌కు మార్చండి';

  @override
  String get layoutReset => 'మామూలు లేఅవుట్‌కు మారింది';

  @override
  String get layoutIsUsual => 'మామూలు లేఅవుట్';

  @override
  String get layoutIsOwn => 'మీ సొంత లేఅవుట్';

  @override
  String get monthLayout => 'హోమ్ పేజీ';

  @override
  String get arrangePage => 'ఈ పేజీని మీకు నచ్చినట్టు అమర్చండి';

  @override
  String get sectionTop => 'ఖర్చుకు మిగిలింది, నిర్ణయించాల్సినవి';

  @override
  String get sectionTopHint => 'ఎప్పుడూ పైనే ఉంటుంది';

  @override
  String get sectionGoals => 'లక్ష్యాల డబ్బు';

  @override
  String get sectionGoalsHint =>
      'ఈ నెల భాగాన్ని పక్కన పెట్టే వరకు కనిపిస్తుంది';

  @override
  String get sectionBillsHint => 'తర్వాత చెల్లించాల్సిన బిల్లులు';

  @override
  String get sectionLimits => 'లిమిట్‌లు';

  @override
  String get sectionLimitsHint => 'ప్రతి లిమిట్‌లో ఎంత వాడారు';

  @override
  String get sectionSpendingHint => 'ఈ నెల మీరు నమోదు చేసినవి';

  @override
  String get limitsNone => 'ఇంకా లిమిట్‌లు లేవు.';

  @override
  String showAll(int count) {
    return 'మొత్తం $count చూపించండి';
  }

  @override
  String get seeAllActivity => 'అన్ని లావాదేవీలు చూడండి';

  @override
  String get quickEntry => 'ఖర్చులు జోడించడం';

  @override
  String get quickEntrySaving => 'ఖర్చును సేవ్ చేయడానికి';

  @override
  String get quickEntryTap => 'కేటగిరీని నొక్కండి';

  @override
  String get quickEntryButton => '“సేవ్ చేయండి” బటన్ వాడండి';

  @override
  String get quickEntryColumns => 'ఒక వరుసలో ఎన్ని';

  @override
  String get quickEntryTwoFit =>
      'మీ అక్షరాల సైజ్ వల్ల ఒక వరుసలో రెండు కేటగిరీలు పడతాయి.';

  @override
  String get quickEntryOrder => 'వాటి వరుస మార్చండి';

  @override
  String get quickEntryFields => 'ఏమేం కనిపించాలి';

  @override
  String get quickEntryFieldsHint =>
      'దాచినవి మూడు చుక్కలను నొక్కితే కనిపిస్తాయి, అవసరమైనప్పుడు వాటంతట అవే కనిపిస్తాయి.';

  @override
  String get date => 'తేదీ';

  @override
  String get payFromGoal => 'లక్ష్యం నుండి చెల్లించండి';

  @override
  String get quickEntryHand => 'ఒంటి చేత్తో';

  @override
  String get leftHanded => 'ఎడమ చేతి వాటం';

  @override
  String get leftHandedHint => '+ బటన్‌ను, చెరిపే బటన్‌ను ఎడమ వైపు పెడుతుంది';

  @override
  String get more => 'మరిన్ని';

  @override
  String get pickCategory => 'కేటగిరీ ఎంచుకోండి';

  @override
  String amountLeft(String amount) {
    return '$amount మిగిలాయి';
  }

  @override
  String leftBefore(String amount) {
    return 'దీనికి ముందు $amount మిగిలి ఉన్నాయి';
  }

  @override
  String get typeAmount => 'అమౌంట్ టైప్ చేసి, కేటగిరీని నొక్కండి';

  @override
  String get newCategory => 'కొత్తది';

  @override
  String paidFrom(String goal) {
    return 'లక్ష్యం నుండి చెల్లించారు: $goal';
  }

  @override
  String get goalPaysAll => 'మొత్తం లక్ష్యం నుండే చెల్లిస్తారు.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, ఈ నెల నుండి $rest';
  }

  @override
  String cardAdds(String amount) {
    return '$amount కలుస్తాయి';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'వరుసకు $count',
      one: 'వరుసకు 1',
      zero: 'వరుసకు $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'మీ నెలలు';

  @override
  String get settingsLook => 'లుక్, లేఅవుట్';

  @override
  String get settingsPrivacy => 'ప్రైవసీ, డేటా';

  @override
  String get look => 'థీమ్, రంగులు';

  @override
  String get themeBlackHint =>
      'డార్క్‌లో పేజీ పూర్తి నలుపుగా ఉంటుంది. కొన్ని స్క్రీన్‌లలో దీనివల్ల బ్యాటరీ ఆదా అవుతుంది.';

  @override
  String get strongText => 'ముదురు అక్షరాలు';

  @override
  String get strongTextHint => 'చిన్న గ్రే అక్షరాలను సులభంగా చదవవచ్చు';

  @override
  String get accent => 'బటన్‌లు, ఎంచుకున్నవి';

  @override
  String get backgrounds => 'బ్యాక్‌గ్రౌండ్';

  @override
  String get backgroundsBlack =>
      '“పూర్తి నలుపు”తో పేజీ డార్క్‌లో నల్లగానే ఉంటుంది. ఇది షీట్‌ల, గీతల రంగును మారుస్తుంది.';

  @override
  String get colourOwn => 'మీ సొంత రంగు';

  @override
  String get coloursOriginal => 'అసలు రంగులకు మార్చండి';

  @override
  String get coloursChanged => 'రంగులు మారాయి';

  @override
  String get colourInk => 'నీలం';

  @override
  String get colourTeal => 'టీల్';

  @override
  String get colourViolet => 'వైలెట్';

  @override
  String get colourPlum => 'నేరేడు';

  @override
  String get colourLeaf => 'ఆకు';

  @override
  String get colourSlate => 'స్లేట్';

  @override
  String get colourLamplight => 'లేత నీలం';

  @override
  String get colourGrey => 'గ్రే';

  @override
  String get colourSea => 'సముద్రం';

  @override
  String get colourSage => 'లేత ఆకుపచ్చ';

  @override
  String get colourLilac => 'లేత ఊదా';

  @override
  String get colourRose => 'రోజా';

  @override
  String get hueBrown => 'బ్రౌన్';

  @override
  String get hueOlive => 'ఆలివ్';

  @override
  String get huePink => 'గులాబీ';

  @override
  String get hueRed => 'ఎరుపు';

  @override
  String get hueOrange => 'నారింజ';

  @override
  String get hueYellow => 'పసుపు';

  @override
  String get hueLime => 'నిమ్మ పచ్చ';

  @override
  String get hueGreen => 'ఆకుపచ్చ';

  @override
  String get hueTeal => 'టీల్';

  @override
  String get hueSky => 'ఆకాశ నీలం';

  @override
  String get hueBlue => 'నీలం';

  @override
  String get hueViolet => 'వైలెట్';

  @override
  String get huePurple => 'ఊదా';

  @override
  String hueGreyish(String name) {
    return 'మసక $name';
  }

  @override
  String colourHue(String name) {
    return 'రంగు: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'గాఢత: $percent%';
  }

  @override
  String get colourCode => 'కలర్ కోడ్';

  @override
  String get colourCodeHint => 'మీ దగ్గర ఉంటే, ఉదాహరణకు 2F6B5E';

  @override
  String get colourCodeWrong => '6 అక్షరాలు, అంకెలు వాడండి, ఉదాహరణకు 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'అన్నీ చదవగలిగేలా, లైట్‌లో $light రంగులో, డార్క్‌లో $dark రంగులో కనిపిస్తుంది.';
  }

  @override
  String get colourLikeAvailable =>
      'ఇది మిగిలిన డబ్బును చూపించే రంగుకు చాలా దగ్గరగా ఉంది. సరిపోయే దగ్గరి రంగును వాడుతున్నాం.';

  @override
  String get colourLikeOver =>
      'ఇది ఎక్కువ ఖర్చును చూపించే రంగుకు చాలా దగ్గరగా ఉంది. సరిపోయే దగ్గరి రంగును వాడుతున్నాం.';

  @override
  String get colourPreview => 'యాప్ ఎలా కనిపిస్తుందో ఉదాహరణ';

  @override
  String get colourExample => 'అక్షరాలు, బటన్‌లు ఇలా కనిపిస్తాయి.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'లైట్‌లో $light రంగులో, డార్క్‌లో $dark రంగులో కనిపిస్తుంది. పేజీ ఎప్పుడూ చాలా లేతగా లేదా చాలా ముదురుగా ఉంటుంది.';
  }

  @override
  String get cloud => 'Google బ్యాకప్';

  @override
  String get cloudBody =>
      'క్లౌడ్‌లో ఒక కాపీ, కొత్త ఫోన్‌లో అన్నీ తిరిగి పొందడానికి.';

  @override
  String get cloudOff => 'ఆఫ్';

  @override
  String get cloudNotHere => 'ఈ యాప్ కాపీలో ఇది అందుబాటులో లేదు';

  @override
  String get cloudIntro =>
      'మీ డేటా అంతటికీ ఎన్‌క్రిప్ట్ అయిన కాపీని Google క్లౌడ్‌లో ఉంచుతుంది. కొత్త ఫోన్‌లో మీ Google అకౌంట్‌తో, బ్యాకప్ PIN లేదా పాస్‌వర్డ్‌తో దాన్ని తిరిగి పొందవచ్చు.';

  @override
  String get cloudIntroLockTitle => 'ఈ ఫోన్‌లోనే ఎన్‌క్రిప్ట్ అవుతుంది';

  @override
  String get cloudIntroLock =>
      'మీ పేర్లు, మొత్తాలు, నోట్స్ ఎన్‌క్రిప్ట్ అయ్యాకే ఈ ఫోన్ నుండి బయటకు వెళ్తాయి. పాస్‌వర్డ్ ఎంచుకుంటే, ఈ బ్యాకప్‌ను నడిపేవాళ్లు కూడా వాటిని తెరవలేరు. PIN ఎంచుకుంటే వాళ్లు తెరవగలరు.';

  @override
  String get cloudIntroSeenTitle => 'ఏమేం కనిపించవచ్చు';

  @override
  String get cloudIntroSeen =>
      'మీ Google పేరు, ఫోటో, ఈమెయిల్ అడ్రస్, మీరు ఎప్పుడు సైన్ ఇన్ అయ్యారు, ఎప్పుడు బ్యాకప్ చేశారు, బ్యాకప్ సైజ్ ఎంత అనేవి వాళ్లు చూడగలరు.';

  @override
  String get cloudIntroLostTitle => 'ఎంచుకున్నది గుర్తుంచుకోండి';

  @override
  String get cloudIntroLost =>
      'కొత్త ఫోన్‌లో బ్యాకప్ తెరవడానికి ఇది కావాలి. మర్చిపోయిన పాస్‌వర్డ్‌ను ఎవరూ తిరిగి తీసుకురాలేరు. PIN మర్చిపోతే, 3 రోజుల తర్వాత కొత్తది ఎంచుకోవచ్చు.';

  @override
  String get cloudIntroRestore =>
      'బ్యాకప్‌కు వాడిన Google అకౌంట్‌తో సైన్ ఇన్ చేయండి. ఏదైనా మారే ముందు అందులో ఏముందో మీకు కనిపిస్తుంది.';

  @override
  String get cloudSignIn => 'Googleతో కొనసాగండి';

  @override
  String get cloudSignInAgain => 'మళ్లీ సైన్ ఇన్ చేయండి';

  @override
  String get cloudNobody => 'సైన్ ఇన్ పూర్తి కాలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudOtherAccount => 'వేరే అకౌంట్ వాడండి';

  @override
  String get cloudNone => 'ఈ Google అకౌంట్‌కు బ్యాకప్ లేదు.';

  @override
  String get cloudChoose => 'బ్యాకప్ పాస్‌వర్డ్ ఎంచుకోండి';

  @override
  String get cloudChooseBody =>
      'కొత్త ఫోన్‌లో ఇది కావాలి. దీన్ని రాసుకుని భద్రమైన చోట ఉంచండి. దీన్ని ఎవరూ తిరిగి తీసుకురాలేరు.';

  @override
  String get cloudPassword => 'బ్యాకప్ పాస్‌వర్డ్';

  @override
  String get cloudPasswordWeak =>
      'కనీసం 10 అక్షరాలు వాడండి, వాటిలో 5 వేర్వేరుగా ఉండాలి, అన్నీ అంకెలే కాకూడదు';

  @override
  String get cloudStart => 'బ్యాకప్ ఆన్ చేయండి';

  @override
  String get cloudEnter => 'మీ బ్యాకప్ పాస్‌వర్డ్ ఎంటర్ చేయండి';

  @override
  String get cloudEnterBody =>
      'బ్యాకప్ ఆన్ చేసినప్పుడు మీరు ఎంచుకున్న పాస్‌వర్డ్. ఆ తర్వాత మార్చి ఉంటే, అన్నిటికంటే కొత్తది.';

  @override
  String get cloudUnlock => 'కొనసాగండి';

  @override
  String get cloudWrong => 'అది సరైన బ్యాకప్ పాస్‌వర్డ్ కాదు.';

  @override
  String get cloudForgot => 'పాస్‌వర్డ్ మర్చిపోయాను';

  @override
  String get cloudForgotBody =>
      'క్లౌడ్‌లోని బ్యాకప్‌ను దాని పాస్‌వర్డ్ లేకుండా తెరవలేరు. దాన్ని తొలగించి కొత్తది మొదలుపెట్టవచ్చు. వేరే ఫోన్‌లో బ్యాకప్ ఇంకా ఆన్‌లో ఉంటే, తొలగించే బదులు ఆ ఫోన్‌లో కొత్త పాస్‌వర్డ్ ఎంచుకోండి.';

  @override
  String get cloudNow => 'ఇప్పుడే బ్యాకప్ చేయండి';

  @override
  String get cloudSaving => 'బ్యాకప్ అవుతోంది';

  @override
  String get cloudNever => 'ఇంకా బ్యాకప్ లేదు';

  @override
  String get cloudLastTitle => 'చివరి బ్యాకప్';

  @override
  String get cloudUnchanged => 'అప్పటి నుండి ఏదీ మారలేదు.';

  @override
  String get cloudEvery => 'దానంతట అదే బ్యాకప్';

  @override
  String get cloudEveryBody => 'మీరు యాప్ వాడుతున్నప్పుడు, ఏదైనా మారితేనే.';

  @override
  String get cloudEveryDay => 'ప్రతిరోజూ';

  @override
  String get cloudEveryWeek => 'ప్రతి వారం';

  @override
  String get cloudEveryNever => 'ఎప్పుడూ వద్దు';

  @override
  String get cloudCopies => 'బ్యాకప్‌లు';

  @override
  String get cloudCopiesBody =>
      'ఒకదాన్ని నొక్కి తెరిచి, అందులో ఏముందో చూడండి. మీరు “రీస్టోర్ చేయండి” ఎంచుకునే వరకు ఏదీ మారదు.';

  @override
  String get cloudCopiesNone => 'ఇంకా బ్యాకప్‌లు లేవు.';

  @override
  String get cloudCopyGone =>
      'దీని స్థానంలో కొత్త బ్యాకప్ వచ్చింది. మళ్లీ ఎంచుకోండి.';

  @override
  String get cloudCopyDamaged => 'ఈ బ్యాకప్ తెరుచుకోలేదు. ఇంకొకటి ఎంచుకోండి.';

  @override
  String get cloudChange => 'బ్యాకప్ పాస్‌వర్డ్ మార్చండి';

  @override
  String get cloudNewPassword => 'కొత్త పాస్‌వర్డ్';

  @override
  String get cloudChanged => 'బ్యాకప్ పాస్‌వర్డ్ మారింది';

  @override
  String get cloudChangeOpens =>
      'అప్పుడు మీ బ్యాకప్‌లన్నీ కొత్త పాస్‌వర్డ్‌తోనే తెరుచుకుంటాయి, పాతదానితో తెరుచుకోవు.';

  @override
  String get cloudChangeKnown =>
      'పాత పాస్‌వర్డ్ ఇంకెవరికైనా తెలిస్తే, దాన్ని మార్చే బదులు క్లౌడ్ బ్యాకప్‌ను తొలగించి కొత్తది మొదలుపెట్టండి.';

  @override
  String get cloudTurnOff => 'ఈ ఫోన్‌లో ఆఫ్ చేయండి';

  @override
  String get cloudTurnOffBody =>
      'ఈ ఫోన్ ఇకపై బ్యాకప్ చేయదు. క్లౌడ్‌లో ఉన్నది అలాగే ఉంటుంది, మీ బ్యాకప్ PIN లేదా పాస్‌వర్డ్‌తో దీన్ని మళ్లీ ఆన్ చేయవచ్చు.';

  @override
  String get cloudDelete => 'క్లౌడ్ బ్యాకప్‌ను తొలగించండి';

  @override
  String get cloudDeleteBody =>
      'ఇది ఈ Google అకౌంట్‌లోని అన్ని బ్యాకప్‌లను, మీ అన్ని ఫోన్‌లవీ, క్లౌడ్ నుండి తొలగిస్తుంది. ఈ ఫోన్‌లో ఉన్నది అలాగే ఉంటుంది. ముందుగా మరోసారి సైన్ ఇన్ చేయమని Google అడుగుతుంది.';

  @override
  String get cloudDeleted => 'క్లౌడ్ బ్యాకప్ తొలగించారు';

  @override
  String get cloudNeedsYou => 'మీ బ్యాకప్‌ను ఒకసారి చూడాలి';

  @override
  String get cloudLastToday => 'చివరి బ్యాకప్ ఈరోజు';

  @override
  String get cloudShrunk =>
      'మీ చివరి బ్యాకప్ కంటే ఈ ఫోన్‌లో చాలా తక్కువ సమాచారం ఉంది, కాబట్టి బ్యాకప్ చేయలేదు. ఏదైనా లేనట్టు అనిపిస్తే, అంతకు ముందు చేసిన బ్యాకప్‌ను తెరవండి. ఇదే సరైనదైతే, ఉన్నది ఉన్నట్టే బ్యాకప్ చేయండి.';

  @override
  String get cloudShrunkGo => 'ఉన్నది ఉన్నట్టే బ్యాకప్ చేయండి';

  @override
  String get cloudOtherPhone =>
      'అన్నిటికంటే కొత్త బ్యాకప్ ఈ ఫోన్‌ది కాదు. దాన్ని తెరిచి ఇక్కడ రీస్టోర్ చేయండి, లేదా ఈ ఫోన్‌లో ఉన్నదే ఉంచుకుని దాన్ని బ్యాకప్ చేయండి. రెండిటినీ కలపలేరు.';

  @override
  String get cloudOtherPhoneGo => 'ఈ ఫోన్‌లో ఉన్నదే ఉంచండి';

  @override
  String get cloudGone =>
      'బ్యాకప్‌ను తొలగించారు, లేదా వేరే ఫోన్‌లో మళ్లీ మొదలుపెట్టారు. ఈ ఫోన్ నుండి ఏదీ బ్యాకప్ కావడం లేదు.';

  @override
  String get cloudGoneGo => 'మళ్లీ సెటప్ చేయండి';

  @override
  String get cloudOffline =>
      'కనెక్షన్ లేదు. ఇంటర్నెట్ చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudAsksAgain =>
      'తర్వాతి బ్యాకప్‌కు ముందు మళ్లీ సైన్ ఇన్ చేయమని Google అడుగుతోంది.';

  @override
  String get cloudBusy =>
      'ప్రస్తుతానికి బ్యాకప్ సర్వీస్ లిమిట్ అయిపోయింది. ఈ ఫోన్‌లో ఉన్నవన్నీ భద్రంగా ఉన్నాయి. రేపు మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudChangedElsewhere =>
      'అదే సమయంలో వేరే ఫోన్ బ్యాకప్‌ను వాడింది. మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudRefused =>
      'బ్యాకప్‌ల కోసం ఈ యాప్ వెర్షన్‌ను Google అంగీకరించడం లేదు. ఈ ఫోన్‌లో ఉన్నవన్నీ భద్రంగా ఉన్నాయి.';

  @override
  String get cloudTemporary =>
      'ప్రస్తుతం Googleలో ఏదో సమస్య ఉంది. తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudTooLarge =>
      'క్లౌడ్ బ్యాకప్‌కు ఇది చాలా పెద్దది. బదులుగా బ్యాకప్ ఫైల్ సేవ్ చేయండి.';

  @override
  String get cloudHasOlder =>
      'ఈ Google అకౌంట్‌లో ఇప్పటికే బ్యాకప్‌లు ఉన్నాయి. ఒకదాన్ని తెరిచి ఇక్కడ రీస్టోర్ చేయండి, లేదా ఈ ఫోన్‌లో ఉన్నదే ఉంచుకుని దాన్ని బ్యాకప్ చేయండి. రెండిటినీ కలపలేరు.';

  @override
  String get cloudNoSignIn =>
      'Googleలో సైన్ ఇన్ కాలేదు. ఇంటర్నెట్ ఉందో లేదో, ఈ ఫోన్‌లో Google అకౌంట్ ఉందో లేదో చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudUnsurePassword =>
      'సరిగ్గా మారుతున్న సమయంలో కనెక్షన్ తెగిపోయింది. ఇప్పుడు పాత పాస్‌వర్డ్ గానీ, కొత్తది గానీ పనిచేయవచ్చు. దాన్ని మరోసారి మార్చండి, ఆ తర్వాతే రాసుకోండి.';

  @override
  String get cloudWrongAccount =>
      'అది వేరే Google అకౌంట్. అకౌంట్ మార్చాలంటే, ముందు ఈ ఫోన్‌లో బ్యాకప్ ఆఫ్ చేయండి.';

  @override
  String get cloudFailed => 'అది కుదరలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudSeeWhat => 'ఏం చేయాలో చూడండి';

  @override
  String cloudLastWhen(String moment) {
    return 'చివరి బ్యాకప్: $moment';
  }

  @override
  String momentToday(String time) {
    return 'ఈరోజు, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'నిన్న, $time';
  }

  @override
  String get fromGoogle => 'Google నుండి తెచ్చుకోండి';

  @override
  String get eraseFilesStay =>
      'మీరు సేవ్ చేసిన బ్యాకప్ ఫైల్‌లు ఉన్న చోటే ఉంటాయి.';

  @override
  String get eraseCloudStays =>
      'క్లౌడ్‌లోని మీ బ్యాకప్‌లు అలాగే ఉంటాయి, బ్యాకప్ ఫైల్‌లు కూడా అలాగే ఉంటాయి. క్లౌడ్ బ్యాకప్‌ను కూడా తొలగించాలంటే, ముందు “బ్యాకప్, ఫైల్‌లు”లో ఆ పని చేయండి.';

  @override
  String cloudLast(String date) {
    return 'చివరి బ్యాకప్ $date';
  }

  @override
  String get about => 'Spendlight గురించి';

  @override
  String get aboutBody =>
      'నెల డబ్బును ప్రైవేట్‌గా ప్లాన్ చేసుకునే యాప్. ఇది ఉచితం, ఓపెన్ సోర్స్. యాడ్స్ లేవు, ట్రాకింగ్ లేదు, అకౌంట్ అక్కర్లేదు.';

  @override
  String get aboutAdvice =>
      'లెక్క చూసుకోవడానికి Spendlight సాయం చేస్తుంది. ఆర్థిక సలహాలు ఇవ్వదు.';

  @override
  String get aboutPrivacy => 'ప్రైవసీ పాలసీ';

  @override
  String get aboutPrivacyHint => 'ఏది ఎక్కడ ఉంటుంది, ఎవరు చూడగలరు';

  @override
  String get aboutSource => 'సోర్స్ కోడ్';

  @override
  String get aboutSourceHint =>
      'దీన్ని ఎవరైనా చదవవచ్చు, వాడవచ్చు, మెరుగుపరచవచ్చు (MIT లైసెన్స్)';

  @override
  String get aboutProblem => 'సమస్య లేదా ఐడియా తెలియజేయండి';

  @override
  String get aboutProblemHint =>
      'అక్కడ మీరు రాసింది అందరూ చదవగలరు. మీ అమౌంట్‌లు రాయకండి.';

  @override
  String get aboutSecurity => 'సెక్యూరిటీ సమస్యను తెలియజేయండి';

  @override
  String get aboutLicences => 'ఇందులో వాడిన వాటి లైసెన్స్‌లు';

  @override
  String get aboutDeveloper => 'డెవలపర్';

  @override
  String get opensBrowser => 'బ్రౌజర్‌లో తెరుచుకుంటుంది';

  @override
  String get language => 'భాష';

  @override
  String get languageIntro =>
      'యాప్ మీరు ఎంచుకున్న భాషలో ఉంటుంది, లాక్ స్క్రీన్‌లో, రిమైండర్‌లలో, హోమ్ స్క్రీన్‌పై కూడా. మీరు టైప్ చేసినవి అలాగే ఉంటాయి.';

  @override
  String get languageIsNew =>
      'ఈ అనువాదాలు కొత్తవి, మాతృభాషగా మాట్లాడేవారు ఇంకా ఎవరూ వీటిని చెక్ చేయలేదు. కొన్ని పదాలు వింతగా అనిపించవచ్చు లేదా తప్పుగా ఉండవచ్చు. తేదీలు, అమౌంట్‌లు మీ ఫోన్‌లోని ప్రాంతం ప్రకారం కనిపిస్తాయి.';

  @override
  String get languageReport => 'తప్పు పదాన్ని తెలియజేయండి';

  @override
  String get setAsideNow => 'పక్కన పెట్టండి';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'ఇది మీరేనని చూపించండి';

  @override
  String get deviceAuthHint => 'మీ వేలిముద్ర, ముఖం లేదా స్క్రీన్ లాక్‌తో';

  @override
  String aboutVersion(String version) {
    return 'వెర్షన్ $version';
  }

  @override
  String get amountHidden => 'అమౌంట్ దాచి ఉంది';

  @override
  String get suggestionNo => 'వద్దు';

  @override
  String get suggestionStop => 'ఇవి ఆపండి';

  @override
  String get suggestionStopLabel => 'ఇలాంటి సూచనలు ఆపండి';

  @override
  String get pinAgain => 'ఇప్పుడు మళ్లీ మీ PIN ఎంటర్ చేయవచ్చు';

  @override
  String get iconCoffee => 'కాఫీ';

  @override
  String get iconCar => 'కారు';

  @override
  String get iconFuel => 'పెట్రోల్';

  @override
  String get iconTravel => 'ప్రయాణం';

  @override
  String get iconClothes => 'బట్టలు';

  @override
  String get iconPhone => 'ఫోన్';

  @override
  String get iconFitness => 'ఫిట్‌నెస్';

  @override
  String get iconEducation => 'చదువు';

  @override
  String get iconChildren => 'పిల్లలు';

  @override
  String get iconPets => 'పెంపుడు జంతువులు';

  @override
  String get iconGiving => 'దానం';

  @override
  String get iconGames => 'గేమ్స్';

  @override
  String get iconSubscriptions => 'సబ్‌స్క్రిప్షన్‌లు';

  @override
  String get iconWork => 'పని';

  @override
  String get suggestions => 'సూచనలు';

  @override
  String get suggestionsIntro =>
      'మీరు నమోదు చేసిన వాటి నుండి ఇవి ఈ ఫోన్‌లోనే తయారవుతాయి. మీరు నొక్కే వరకు ఏ అమౌంట్ సేవ్ కాదు, మారదు.';

  @override
  String get suggestionsOnPhone => 'ఈ ఫోన్‌లోనే తయారవుతాయి';

  @override
  String get suggestionsAllOn => 'అన్నీ ఆన్';

  @override
  String get suggestionsAllOff => 'అన్నీ ఆఫ్';

  @override
  String suggestionsSomeOn(int count) {
    return '$count ఆన్';
  }

  @override
  String get suggestionsAdding => 'ఖర్చు జోడించేటప్పుడు';

  @override
  String get suggestionsAhead => 'ముందుచూపు';

  @override
  String get suggestUsualHint => 'ఒక్కసారి నొక్కి జోడించడానికి సిద్ధంగా ఉంటాయి';

  @override
  String get suggestNotesHint => 'నోట్స్ నింపి, వాటి కేటగిరీని ఎంచుకుంటుంది';

  @override
  String get suggestBillsHint => 'ఖర్చు బిల్లులా అనిపిస్తే అడుగుతుంది';

  @override
  String get suggestTwiceHint => 'అదే ఖర్చు ఇప్పటికే ఉంటే చెబుతుంది';

  @override
  String get suggestLeavesHint => 'సేవ్ చేసే ముందు చూపిస్తుంది';

  @override
  String get suggestRangeHint => 'గత నెలల ఆధారంగా ఒక అంచనా';

  @override
  String get suggestMonthlyHint => 'వాటిని బిల్లులుగా చేయమని సూచిస్తుంది';

  @override
  String get suggestAmountsHint =>
      'బిల్లులు కాపీ చేసేటప్పుడు, మీరు నిజంగా చెల్లించిన అమౌంట్‌ను సూచిస్తుంది';

  @override
  String get suggestYearlyHint => 'వాటి కోసం పొదుపు చేయమని గుర్తు చేస్తుంది';

  @override
  String get suggestUsual => 'మీరు తరచూ చేసే ఖర్చులు';

  @override
  String get suggestNotes => 'కేటగిరీలు, నోట్స్';

  @override
  String get suggestBills => 'రెండుసార్లు లెక్కించిన బిల్లులు';

  @override
  String get suggestTwice => 'రెండుసార్లు జోడించిన ఖర్చులు';

  @override
  String get suggestLeaves => 'ఖర్చు తర్వాత ఎంత మిగులుతుంది';

  @override
  String get suggestRange => 'నెల చివర్లో ఎలా ఉండవచ్చు';

  @override
  String get suggestMonthly => 'మళ్లీ మళ్లీ వచ్చే ఖర్చులు';

  @override
  String get suggestAmounts => 'బిల్లుల అమౌంట్‌లు';

  @override
  String get suggestYearly => 'ఏటా వచ్చే ఖర్చులు';

  @override
  String get suggestionsStop => 'ఇవి ఆపండి';

  @override
  String get suggestionsStopAll => 'సూచనలు ఆపండి';

  @override
  String get suggestionsStopped => 'ఇవి ఇకపై కనిపించవు.';

  @override
  String get suggestionsAskAgain =>
      'నేను “వద్దు” అన్నవాటి గురించి మళ్లీ అడగండి';

  @override
  String get suggestionsAsksAgain => 'వీటి గురించి Spendlight మళ్లీ అడగవచ్చు.';

  @override
  String get stopUsual => 'తరచూ చేసే ఖర్చులు చూపించడం ఆపండి';

  @override
  String get stopCategories => 'కేటగిరీలు సూచించడం ఆపండి';

  @override
  String get stopNotes => 'నోట్స్ సూచించడం ఆపండి';

  @override
  String get stopBills => 'బిల్లుల గురించి అడగడం ఆపండి';

  @override
  String get usual => 'తరచూ చేసేవి';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'ఎందుకంటే గత $within రోజుల్లో మీరు $days రోజులు దీన్ని జోడించారు.';
  }

  @override
  String get usualHide => 'దీన్ని దాచండి';

  @override
  String billTick(String name) {
    return 'చెల్లించినట్టు గుర్తించండి: $name';
  }

  @override
  String billTickHint(String date) {
    return 'గడువు $date, ఇప్పటికే లెక్కలో ఉంది';
  }

  @override
  String get billTickHintNoDate =>
      'ఇంకా చెల్లించాల్సిన బిల్లు, ఇప్పటికే లెక్కలో ఉంది';

  @override
  String billTicked(String name) {
    return '$name: చెల్లించారు';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. ఇదే మీరు $timeకి కూడా జోడించారు.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. ఆ రోజు ఇదే ఖర్చు ఇప్పటికే ఉంది.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. చెల్లించినట్టు గుర్తించారు: $name, $amount.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date: $category కేటగిరీలో మీరు $amount జోడించారు. దాన్ని ఈ బిల్లు చెల్లింపుగా లెక్కించాలా: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date: $category కేటగిరీలో మీరు $amount జోడించారు. దాన్ని దీని చెల్లింపుగా లెక్కించాలా: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'ఎందుకంటే $amount బిల్లు ఇంకా చెల్లించాల్సినదిగానే ఉంది, కాబట్టి రెండూ లెక్కలోకి వస్తున్నాయి.';
  }

  @override
  String get countedTwiceYes => 'అవును, రెండూ ఒకే చెల్లింపు';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: చెల్లించారు. విడిగా ఉన్న ఖర్చును తీసేశారు.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '“$note” గత $count సార్లు: $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '“$note” ఎక్కువసార్లు: $category';
  }

  @override
  String noteWord(String word) {
    return '“$word” అనే పదం వల్ల';
  }

  @override
  String noteNotFor(String note) {
    return 'దీనికి వద్దు: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఈ నెల “$note” ఖర్చులు మరో $count, ఈ కేటగిరీలో ఉన్నాయి: $from',
      one: 'ఈ నెల “$note” ఖర్చు మరొకటి, ఈ కేటగిరీలో ఉంది: $from',
      zero: 'ఈ నెల “$note” ఖర్చులు మరో $count, ఈ కేటగిరీలో ఉన్నాయి: $from',
    );
    return 'కేటగిరీ ఇప్పుడు $to. $_temp0.';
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
          '$month నెలలో “$note” ఖర్చులు మరో $count, ఈ కేటగిరీలో ఉన్నాయి: $from',
      one: '$month నెలలో “$note” ఖర్చు మరొకటి, ఈ కేటగిరీలో ఉంది: $from',
      zero:
          '$month నెలలో “$note” ఖర్చులు మరో $count, ఈ కేటగిరీలో ఉన్నాయి: $from',
    );
    return 'కేటగిరీ ఇప్పుడు $to. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'వాటిని కూడా మార్చండి',
      one: 'దాన్ని కూడా మార్చండి',
      zero: 'వాటిని కూడా మార్చండి',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count ఖర్చుల కేటగిరీ ఇప్పుడు $to';
  }

  @override
  String leaves(String amount) {
    return '$amount మిగులుతాయి';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'రేపటి నుండి రోజుకు సుమారు $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'మిగిలిన దానికంటే $amount ఎక్కువ';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'ఇది ఈ లక్ష్యం నుండి చెల్లిస్తారు: $goal. ఈ నెల డబ్బు తగ్గదు.';
  }

  @override
  String get search => 'వెతకండి';

  @override
  String get searchHint => 'నోట్స్, బిల్లులు లేదా అమౌంట్‌లు వెతకండి';

  @override
  String get searchOften => 'తరచుగా';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count దొరికాయి',
      one: '1 దొరికింది',
      zero: '$count దొరికాయి',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. చివరిసారి: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. చివరిసారి: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” కోసం ఏమీ దొరకలేదు';
  }

  @override
  String get searchNothingHint =>
      'కొన్ని అక్షరాలు చాలు. కేటగిరీ లేదా నెల పేరుతో కూడా వెతకవచ్చు.';

  @override
  String get searchClear => 'వెతికింది చెరిపేయండి';

  @override
  String get searchOver => 'పైన,పైగా,ఎక్కువ,మించి,paina,paiga,ekkuva,minchi';

  @override
  String get searchUnder => 'కింద,లోపు,తక్కువ,kinda,lopu,takkuva,thakkuva';

  @override
  String get addAgain => 'ఈరోజు మళ్లీ జోడించండి';

  @override
  String useAmount(String amount) {
    return '$amount వాడండి';
  }

  @override
  String get amountSameTwice => 'గత 2 సార్లు మీరు ఇంతే చెల్లించారు';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'గత 3 అమౌంట్‌లలో మధ్యది: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'గత ఏడాది $month నెలలో ఇంతే అయింది';
  }

  @override
  String get alsoPaid => 'మీరు ఇవి కూడా చెల్లించారు';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'వరుసగా 3 నెలలు మీరే జోడించారు';

  @override
  String monthly(String name, String amount, String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '1': '1వ',
      '2': '2వ',
      '3': '3వ',
      '21': '21వ',
      '22': '22వ',
      '23': '23వ',
      '31': '31వ',
      'other': '$dayవ',
    });
    return '$name, ప్రతి నెలా $_temp0 తేదీ ప్రాంతంలో సుమారు $amount. దీన్ని బిల్లుగా చేయాలా?';
  }

  @override
  String get monthlyReason => 'ఎందుకంటే మీరు దీన్ని వరుసగా 3 నెలలు జోడించారు.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, $count నెలలకోసారి సుమారు $amount. దీన్ని బిల్లుగా చేయాలా?';
  }

  @override
  String seldomReason(int count) {
    return 'ఎందుకంటే మీరు దీన్ని $count నెలలకోసారి, వరుసగా 3 సార్లు జోడించారు.';
  }

  @override
  String get monthlyYes => 'బిల్లుగా చేయండి';

  @override
  String monthlyDone(String name) {
    return 'ఇప్పుడు ఇది ఒక బిల్లు: $name. మిగిలిన డబ్బు మారదు.';
  }

  @override
  String rangeLatest(int count) {
    return 'గత $count నెలల్లాగే సాగితే:';
  }

  @override
  String rangeEarlier(int count) {
    return 'అంతకు ముందు $count నెలల్లాగే సాగితే:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'చివర్లో $low నుండి $high వరకు మిగులుతాయి';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over ఎక్కువ ఖర్చు నుండి $left మిగిలే వరకు';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low నుండి $high వరకు ఎక్కువ ఖర్చు';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'ఆ నెలల చివరి $days రోజుల్లో మీరు $low నుండి $high వరకు ఖర్చు చేశారు. ఇంకా చెల్లించాల్సిన బిల్లుల డబ్బును ఇప్పటికే ఇందులో నుండి తగ్గించాం.';
  }

  @override
  String rangeGoals(String amount) {
    return 'లక్ష్యాల కోసం మీరు ప్లాన్ చేసిన $amount ఇందులో నుండి ఇంకా తీయలేదు.';
  }

  @override
  String get rangeStop => 'దీన్ని చూపించడం ఆపండి';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. వచ్చేసారి కోసం ప్రతి నెలా కొంచెం పొదుపు చేయాలా?';
  }

  @override
  String get yearlyPaidReason =>
      'ఎందుకంటే ఇన్సూరెన్స్, ఫీజులు, పన్నులు తరచూ మళ్లీ వస్తాయి.';

  @override
  String get yearlySave => 'దీనికోసం పొదుపు చేయండి';

  @override
  String get comingUp => 'రాబోయేవి';

  @override
  String coming(String name, String date, String amount) {
    return '$date ప్రాంతంలో ఇది మళ్లీ రావచ్చు: $name. గత ఏడాది $amount అయ్యాయి.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$date ప్రాంతంలో ఇది మళ్లీ రావచ్చు: $name. గతసారి $amount అయ్యాయి.';
  }

  @override
  String comingReason(String month) {
    return 'ఎందుకంటే గత ఏడాది $month నెలలో మీరు దీన్ని చెల్లించారు.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'ఎందుకంటే ఈ ఏడాది $month నెలలో మీరు దీన్ని చెల్లించారు.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'ఎందుకంటే గత 2 ఏళ్లలో $month నెలలో మీరు దీన్ని చెల్లించారు.';
  }

  @override
  String get comingNo => 'ఈ ఏడాది కాదు';

  @override
  String comingNoTo(String name) {
    return 'ఈ ఏడాది కాదు: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'దీనికోసం పొదుపు చేయండి: $name';
  }

  @override
  String get updates => 'అప్‌డేట్‌లు';

  @override
  String get updatesNewSign => 'కొత్త వెర్షన్';

  @override
  String get updatesJustNow => 'ఇప్పుడే అప్‌డేట్ అయింది';

  @override
  String get updatesChanged => 'ఏమేం మారాయో ఇక్కడ చూడండి';

  @override
  String get updatesContinue => 'కొనసాగండి';

  @override
  String updatesHave(String version, int megabytes) {
    return 'మీ దగ్గర $version ఉంది · $megabytes MB';
  }

  @override
  String get updatesNow => 'ఇప్పుడే అప్‌డేట్ చేయండి';

  @override
  String get updatesDone => 'ఇన్‌స్టాల్ చేయడానికి సిద్ధంగా ఉంది';

  @override
  String get updatesNew => 'కొత్త వెర్షన్';

  @override
  String get updatesAsk => 'Spendlight అప్‌డేట్‌ల కోసం చూడవచ్చా?';

  @override
  String get updatesAskBody =>
      'ఇది రోజుకు దాదాపు ఒకసారి కొత్త వెర్షన్ గురించి GitHubను అడుగుతుంది. ఏ వెబ్‌సైట్‌కు వెళ్లినా కనిపించినట్టే, అప్పుడు GitHubకు మీ ఫోన్ ఇంటర్నెట్ అడ్రస్ కనిపిస్తుంది. మీ గురించి గానీ, మీ డబ్బు గురించి గానీ ఏదీ పంపదు.';

  @override
  String get updatesYes => 'సరే';

  @override
  String get updatesNo => 'వద్దు';

  @override
  String get updatesAnswered =>
      'దీన్ని “సెట్టింగ్స్”లో “అప్‌డేట్‌లు” కింద మార్చవచ్చు.';

  @override
  String updatesFound(String version) {
    return 'వెర్షన్ $version వచ్చింది';
  }

  @override
  String get updatesStays =>
      'అప్‌డేట్‌తో యాప్ మాత్రమే మారుతుంది. మీ డేటా అలాగే ఉంటుంది.';

  @override
  String get updatesSee => 'కొత్తగా ఏముంది';

  @override
  String get updatesSkip => 'ఈ వెర్షన్ వదిలేయండి';

  @override
  String get updatesSkipped =>
      'మీరు ఈ వెర్షన్‌ను వదిలేశారు, కాబట్టి హోమ్‌లో దీని గురించి కనిపించదు.';

  @override
  String get updatesInstall => 'ఇన్‌స్టాల్ చేయండి';

  @override
  String get updatesNewest => 'మీ దగ్గర అన్నిటికంటే కొత్త వెర్షన్ ఉంది';

  @override
  String get updatesNever => 'Spendlight ఇంకా కొత్త వెర్షన్ కోసం చూడలేదు.';

  @override
  String updatesLooked(String moment) {
    return 'చివరిసారి చూసింది: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'వెర్షన్ $versionలో ఈ ఫోన్‌కు సరిపోయే ఫైల్ లేదు';
  }

  @override
  String get updatesNotForPhoneBody => 'ఇప్పుడు ఉన్నదాన్నే వాడుతూ ఉండవచ్చు.';

  @override
  String get updatesCheck => 'ఇప్పుడు చూడండి';

  @override
  String get updatesLooking => 'కొత్త వెర్షన్ కోసం చూస్తోంది';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytesలో $received MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent శాతం డౌన్‌లోడ్ అయింది';
  }

  @override
  String get updatesMeanwhile =>
      'ఈలోగా మీరు Spendlight వాడుకోవచ్చు. ఇది పూర్తయ్యే వరకు యాప్‌ను తెరిచే ఉంచండి.';

  @override
  String get updatesChecking => 'ఫైల్ చెక్ అవుతోంది';

  @override
  String get updatesCheckingBody =>
      'ఫైల్ పూర్తిగా ఉండాలి, Spendlight నుండి వచ్చినదే అయి ఉండాలి.';

  @override
  String get updatesAllow => 'ముందు మీ ఫోన్ దీన్ని అనుమతించాలి';

  @override
  String get updatesAllowBody =>
      'తర్వాతి పేజీలో, యాప్‌లు ఇన్‌స్టాల్ చేయడానికి Spendlightను అనుమతించి, తిరిగి ఇక్కడికి రండి. తన సొంత అప్‌డేట్‌ల కోసం మాత్రమే అది ఇలా చేస్తుంది.';

  @override
  String updatesInstalling(String version) {
    return 'వెర్షన్ $version ఇన్‌స్టాల్ అవుతోంది';
  }

  @override
  String get updatesInstallingBody =>
      'ఇన్‌స్టాల్ చేసే ముందు మీ ఫోన్ మిమ్మల్ని అడుగుతుంది. తర్వాత Spendlight మూసుకుపోతుంది, మీ డేటా అలాగే ఉంటుంది.';

  @override
  String get updatesOnGitHub => 'GitHubలో మరిన్ని';

  @override
  String get updatesNoNotes => 'ఈ వెర్షన్ గురించి వివరాలు ఏమీ రాయలేదు.';

  @override
  String get updatesTurnOn => 'అప్‌డేట్‌ల కోసం చూడండి';

  @override
  String get updatesTurnOnHint =>
      'రోజుకు దాదాపు ఒకసారి, యాప్ తెరిచి ఉన్నప్పుడు';

  @override
  String get updatesPrivacy =>
      'అప్‌డేట్‌లు GitHub నుండి వస్తాయి. ఏ వెబ్‌సైట్‌కు వెళ్లినా కనిపించినట్టే, అప్పుడు GitHubకు మీ ఫోన్ ఇంటర్నెట్ అడ్రస్ కనిపిస్తుంది. మీ గురించి గానీ, మీ డబ్బు గురించి గానీ ఏదీ పంపదు.';

  @override
  String get updatesBackup => 'ముందు బ్యాకప్ సేవ్ చేయండి';

  @override
  String get updatesBackupHint => 'గత వారం రోజుల్లో చేసిన Google బ్యాకప్ లేదు';

  @override
  String get updatesElsewhere =>
      'ఈ Spendlight కాపీ అప్‌డేట్‌ల కోసం చూడదు. దీన్ని ఎక్కడి నుండి ఇన్‌స్టాల్ చేశారో, కొత్త వెర్షన్‌లు అక్కడి నుండే వస్తాయి.';

  @override
  String get updatesOffline =>
      'కనెక్షన్ లేదు. ఇంటర్నెట్ చెక్ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get updatesTooOften =>
      'ఈ నెట్‌వర్క్ నుండి GitHubను చాలాసార్లు అడిగారు. ఒక గంట తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get updatesUnexpected => 'అది కుదరలేదు. తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get updatesWrongFile =>
      'ఫైల్ పాడైంది లేదా Spendlight నుండి వచ్చినది కాదు, కాబట్టి దాన్ని తొలగించాం. ఏదీ ఇన్‌స్టాల్ కాలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get updatesNoRoom =>
      'ఈ ఫోన్‌లో సరిపడా ఖాళీ లేదు. కొంత ఖాళీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get updatesBlocked =>
      'మీ ఫోన్ దీన్ని ఇన్‌స్టాల్ చేయలేదు. మళ్లీ ప్రయత్నించండి. ఈ ఫోన్‌ను వేరే ఎవరైనా మేనేజ్ చేస్తుంటే, వారిని అడగండి.';

  @override
  String get updatesConflict =>
      'ఈ వెర్షన్ మీ దగ్గర ఉన్న వెర్షన్‌తో సరిపోదని మీ ఫోన్ చెబుతోంది. మీ డేటా భద్రంగా ఉంది. యాప్‌ను తీసేయకండి, ఎందుకంటే అలా చేస్తే మీ డేటా తొలగిపోతుంది. దయచేసి “Spendlight గురించి” పేజీ నుండి దీన్ని మాకు తెలియజేయండి.';

  @override
  String get updatesIncompatible =>
      'ఈ వెర్షన్ ఈ ఫోన్‌లో పనిచేయదు, కాబట్టి దాని ఫైల్‌ను తొలగించాం. ఇప్పుడు ఉన్నదాన్నే వాడుతూ ఉండవచ్చు.';

  @override
  String get updatesBusy =>
      'మీ ఫోన్ ఇంకా గత ప్రయత్నంలోనే ఉంది. ఒక నిమిషం ఆగి మళ్లీ ప్రయత్నించండి.';

  @override
  String get settingsAbout => 'యాప్ గురించి';

  @override
  String get live => 'కళ్ల ముందు ఉంచిన ఖర్చు';

  @override
  String get liveKeep => 'కళ్ల ముందు ఉంచండి';

  @override
  String get liveKeepHint => 'ఎంత ఖర్చయిందో నోటిఫికేషన్ చూపిస్తుంది';

  @override
  String get liveOn => 'ఇప్పుడు కళ్ల ముందు ఉంది';

  @override
  String get liveOnHint =>
      'ఇప్పుడు కళ్ల ముందు ఉంది. ముగించడానికి ట్యాప్ చేయండి';

  @override
  String liveToday(String name) {
    return '$name, ఈరోజు';
  }

  @override
  String liveSpent(String spent) {
    return '$spent ఖర్చు';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budgetలో $spent ఖర్చు';
  }

  @override
  String get liveEnd => 'ముగించండి';

  @override
  String get liveShopping => 'షాపింగ్';

  @override
  String get liveShoppingHint => 'ఇప్పటికి మాత్రమే ఒక లిమిట్';

  @override
  String get liveShoppingBody =>
      'ఇప్పటి నుండి మీరు జోడించే ఖర్చులు ఇందులో లెక్కకు వస్తాయి. మీ ఇతర లిమిట్‌లు అలాగే ఉంటాయి.';

  @override
  String get liveLimit => 'ఇప్పటి లిమిట్';

  @override
  String get liveShows =>
      'మీరు ఇతర యాప్‌లు వాడుతున్నప్పుడు ఒక నోటిఫికేషన్ దీన్ని చూపిస్తుంది, Spendlight లాక్ అయి ఉన్నా సరే. మీ స్క్రీన్ చూసే ఎవరైనా దీన్ని చదవగలరు. అప్పుడు ఇది మీ ఎన్‌క్రిప్ట్ అయిన డేటా బయట ఉంటుంది.';

  @override
  String liveEndsAfter(String date) {
    return '“ముగించండి” ట్యాప్ చేసినా, స్వైప్ చేసి తీసేసినా ఇది ముగుస్తుంది, $date తర్వాత దానంతట అదే ముగుస్తుంది.';
  }

  @override
  String get liveEndsTonight =>
      '“ముగించండి” ట్యాప్ చేసినా, స్వైప్ చేసి తీసేసినా ఇది ముగుస్తుంది, అర్ధరాత్రి దానంతట అదే ముగుస్తుంది.';

  @override
  String get liveLock => 'లాక్ స్క్రీన్‌పై చూపించండి';

  @override
  String get liveLockHint => 'లేకపోతే ఫోన్ లాక్ అయి ఉన్నప్పుడు ఇది కనిపించదు';

  @override
  String get liveReplaces => 'ఇప్పుడు కళ్ల ముందు ఉన్నది దీనితో ముగుస్తుంది.';

  @override
  String get liveAppHides =>
      '“సెట్టింగ్స్”లో “అమౌంట్‌లు దాచండి” ఆన్‌లో ఉంది, కాబట్టి అమౌంట్‌లు కనిపించవు.';

  @override
  String get liveBlocked =>
      'దీన్ని చూపించడానికి మీ ఫోన్ Spendlightను అనుమతించడం లేదు. ఫోన్ సెట్టింగ్‌లలో నోటిఫికేషన్‌లను అనుమతించి, మళ్లీ ప్రయత్నించండి.';

  @override
  String get liveOver =>
      'ఇది ముగిసింది, కాబట్టి కళ్ల ముందు ఉంచడానికి ఏమీ లేదు.';

  @override
  String get numberKeys => 'నంబర్ బటన్లు';

  @override
  String get typeLine => 'ఒకే లైన్‌లో రాయండి';

  @override
  String get lineExample => 'టీ 20';

  @override
  String get lineLabel => 'ఏం కొన్నారు, ఎంత అయింది';

  @override
  String get lineUsual => 'నొక్కగానే చేరుతుంది';

  @override
  String get lineOther => 'వేరే కేటగిరీ?';

  @override
  String get lineNewWord =>
      'కొత్త పదం. దాని కేటగిరీని నొక్కి సేవ్ చేయండి, అది గుర్తుంటుంది.';

  @override
  String get lineNeedsAmount => 'సేవ్ చేయడానికి అమౌంట్ రాయండి';

  @override
  String lineUnclear(String sign) {
    return 'ఇందులో అమౌంట్ ఏది? దాని ముందు $sign రాయండి.';
  }

  @override
  String get allCategories => 'అన్నీ';

  @override
  String get split => 'పంచుకోండి';

  @override
  String get startWithout => 'అకౌంట్ లేకుండా మొదలుపెట్టండి';

  @override
  String get lastStep => 'చివరి స్టెప్';

  @override
  String get protectTitle => 'మీ డబ్బు వివరాలను కాపాడుకోండి';

  @override
  String get protectBody =>
      'ఈ యాప్‌కు లాక్ ఉంటే మంచిది. అమౌంట్‌లు మీకు మాత్రమే కనిపిస్తాయి.';

  @override
  String get fingerprintOrFace => 'వేలిముద్ర లేదా ముఖం';

  @override
  String get fingerprintHint => 'తాకగానే తెరుచుకుంటుంది';

  @override
  String digitPin(int digits) {
    return '$digits అంకెల PIN';
  }

  @override
  String get digitPinHint => 'వేలిముద్ర పనిచేయనప్పుడు';

  @override
  String get turnOnLock => 'లాక్ ఆన్ చేయండి';

  @override
  String get touchOrPin => 'సెన్సర్‌ను తాకండి లేదా మీ PIN ఎంటర్ చేయండి';

  @override
  String get homeUsual => 'తరచుగా కొనేవి చూపించండి';

  @override
  String get homeUsualHint =>
      'పేరు, ధరతో మూడు వరకు, ఒక్క ట్యాప్‌తో జోడించడానికి';

  @override
  String get homeWithoutPin => 'PIN లేకుండా జోడించండి';

  @override
  String get homeWithoutPinHint =>
      'అప్పుడు అన్‌లాక్ చేసిన ఈ ఫోన్ ఎవరి దగ్గర ఉన్నా ఇక్కడ ఖర్చు జోడించగలరు, కానీ Spendlight తెరవలేరు';

  @override
  String get homeAdded => 'జోడించాం';

  @override
  String homeAddedWhat(String what) {
    return 'జోడించాం: $what';
  }

  @override
  String get homeWaiting => 'మిగిలింది, కొత్త ఖర్చులు లేకుండా';

  @override
  String get homeAddHow => 'ఏమిటి, ఎంత అని రాయండి';

  @override
  String get homeAddPick => 'సేవ్ చేయడానికి దాని కేటగిరీని ట్యాప్ చేయండి';

  @override
  String homeAddOn(String category) {
    return '$category, ఈరోజు';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ఖర్చులు జోడించాం',
      one: '1 ఖర్చు జోడించాం',
      zero: '0 ఖర్చులు జోడించాం',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'హోమ్ స్క్రీన్‌లో జోడించిన ఒక ఖర్చును చదవలేకపోయాం. దయచేసి దాన్ని మళ్లీ జోడించండి.';

  @override
  String liveWaiting(String text) {
    return '$text, కొత్త ఖర్చులు లేకుండా';
  }

  @override
  String get cloudHow => 'ఇది ఎలా తెరుచుకోవాలి?';

  @override
  String get cloudHowBody => 'ప్రతి కొత్త ఫోన్‌లో ఇది ఒకసారి కావాలి.';

  @override
  String get cloudHowRow => 'ఇది ఎలా తెరుచుకుంటుంది';

  @override
  String get cloudPinEasy => 'గుర్తుంచుకోవడం సులభం';

  @override
  String get cloudPinOpens => 'మీ Google అకౌంట్‌తో, ఈ PINతో తెరుచుకుంటుంది';

  @override
  String get cloudPinLost => 'మర్చిపోయారా? యాప్‌లోనే రీసెట్ చేయవచ్చు';

  @override
  String get cloudPinSeen => 'బ్యాకప్‌ను నడిపేవాళ్లు అనుకుంటే దీన్ని తెరవగలరు';

  @override
  String get cloudPinPhones =>
      'ముందుగా మీ ఇతర ఫోన్‌లలో Spendlight అప్‌డేట్ చేయండి. ఎవరైనా కొత్త PIN అడిగితే, పాత వెర్షన్ మీకు చెప్పలేదు.';

  @override
  String get cloudPasswordStrong => 'అన్నిటికంటే బలమైనది';

  @override
  String get cloudPasswordOnly => 'పాస్‌వర్డ్ లేకుండా ఎవరూ దీన్ని తెరవలేరు';

  @override
  String get cloudPasswordLost => 'మర్చిపోతే పోయినట్టే, ఎవరూ రీసెట్ చేయలేరు';

  @override
  String get cloudOnlyPassword =>
      'ప్రస్తుతం పాస్‌వర్డ్ మాత్రమే వీలవుతుంది. ఇంకో రోజు మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudPin => 'మీ బ్యాకప్ PIN';

  @override
  String cloudPinBody(int digits) {
    return 'బ్యాకప్ కోసం మీరు ఎంచుకున్న $digits అంకెలు';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other:
          'చాలాసార్లు తప్పు PIN ఎంటర్ చేశారు. $hours గంటల తర్వాత మళ్లీ ప్రయత్నించండి.',
      one: 'చాలాసార్లు తప్పు PIN ఎంటర్ చేశారు. 1 గంట తర్వాత మళ్లీ ప్రయత్నించండి.',
      zero: 'చాలాసార్లు తప్పు PIN ఎంటర్ చేశారు. ఇప్పుడు మళ్లీ ప్రయత్నించండి.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 సార్లు తప్పు PIN ఎంటర్ చేశారు. ఈ PIN ఇక దేన్నీ తెరవదు, కాబట్టి కొత్త PIN కావాలి.';

  @override
  String cloudPinBusy(String time) {
    return 'వేరే ఫోన్ బ్యాకప్‌ను తెరవడానికి ప్రయత్నిస్తోంది. $time ఆగండి.';
  }

  @override
  String get cloudPinBusyOften =>
      'వేరే ఫోన్ మళ్లీ మళ్లీ బ్యాకప్‌ను తెరవడానికి ప్రయత్నిస్తోంది. తర్వాత రండి.';

  @override
  String get cloudBusyLock =>
      'వేరే ఫోన్ బ్యాకప్‌ను తెరవడానికి ప్రయత్నిస్తోంది. 2 నిమిషాల తర్వాత మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudPinForgot => 'బ్యాకప్ PIN మర్చిపోయారు';

  @override
  String get cloudHasPhone => 'బ్యాకప్ ఉన్న ఫోన్ మీ దగ్గర ఉంది';

  @override
  String cloudHasPhoneBody(String path) {
    return 'ఆ ఫోన్‌లో: $path. పాత PIN అక్కర్లేదు, మీ వేలు లేదా యాప్ PIN చాలు.';
  }

  @override
  String get cloudNoPhone => 'బ్యాకప్ ఉన్న ఫోన్ మీ దగ్గర లేదు';

  @override
  String get cloudNoPhoneBody =>
      'ఇక్కడ కొత్త PIN అడగండి. 3 రోజుల తర్వాత దాన్ని ఎంచుకోవచ్చు.';

  @override
  String get cloudNoPhoneTold =>
      'అప్పటివరకు ఈ బ్యాకప్ ఉన్న మీ ఇతర ఫోన్‌లకు తెలుస్తుంది, వాటి నుండి దీన్ని ఆపవచ్చు.';

  @override
  String get cloudAskPin => 'కొత్త PIN అడగండి';

  @override
  String get cloudShutNote =>
      '10 సార్లు తప్పు PIN ఎంటర్ చేస్తే, బ్యాకప్ ఒక రోజు తెరుచుకోదు.';

  @override
  String get cloudAsked => 'మీరు కొత్త PIN అడిగారు';

  @override
  String cloudAskedFrom(String moment) {
    return 'ఈ సమయం నుండి ఎంచుకోవచ్చు: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 రోజులు పూర్తయ్యాయి. ముందు బ్యాకప్‌లో ఏముందో చూస్తారు, తర్వాత కొత్త PIN ఎంచుకుంటారు.';

  @override
  String get cloudChoosePin => 'కొత్త PIN ఎంచుకోండి';

  @override
  String get cloudAskedStopped =>
      'ఈ బ్యాకప్ ఉన్న వేరే ఫోన్ దీన్ని ఆపేసింది. మీరు మళ్లీ అడగవచ్చు.';

  @override
  String cloudAskedOther(String moment) {
    return 'వేరే ఫోన్ ఇప్పటికే కొత్త PIN కోసం ఎదురుచూస్తోంది. అడిగినది: $moment. ఇక్కడ అడిగితే, ఆ ఫోన్ మళ్లీ మొదలుపెట్టాలి.';
  }

  @override
  String get cloudAskedReplaced =>
      'ఆ తర్వాత వేరే ఫోన్ కొత్త PIN అడిగింది, కాబట్టి మీ 3 రోజులు ఇక లెక్కలోకి రావు.';

  @override
  String get cloudAskedOver =>
      'మీరు అడిగిన తర్వాత ఎవరో కొత్త PIN ఎంచుకున్నారు. అది మీరే అయితే, వెనక్కి వెళ్లి దాన్నే ఎంటర్ చేయండి.';

  @override
  String get cloudIsYours => 'ఇది మీ బ్యాకప్‌నా?';

  @override
  String get cloudIsYoursBody =>
      'తేదీలు, సంఖ్యలు చూడండి. మీ Google అకౌంట్ ఉన్న వేరే ఎవరైనా ఇక్కడ మరో బ్యాకప్ పెట్టి ఉండవచ్చు.';

  @override
  String get cloudIsMine => 'అవును, ఇది నాదే';

  @override
  String get cloudNotMine => 'కాదు, నాది కాదు';

  @override
  String get cloudOpensNothing =>
      'దీనితో ఏ బ్యాకప్ తెరుచుకోదు. క్లౌడ్ బ్యాకప్‌ను తొలగించి కొత్తది మొదలుపెట్టండి.';

  @override
  String get cloudNewPin => 'బ్యాకప్ PIN';

  @override
  String get cloudPinChanged => 'బ్యాకప్ PIN సెట్ అయింది';

  @override
  String get cloudUnsurePin =>
      'సరిగ్గా మారుతున్న సమయంలో కనెక్షన్ తెగిపోయింది. ఇప్పుడు పాత PIN గానీ, కొత్తది గానీ పనిచేయవచ్చు. ఇంటర్నెట్ వచ్చాక మళ్లీ ప్రయత్నించండి.';

  @override
  String get cloudUnchecked => 'మీ కొత్త PIN ఇంకా తనిఖీ కాలేదు';

  @override
  String get cloudUncheckedBody =>
      'దీనితో బ్యాకప్ తెరుచుకుంటుందో లేదో ఈ ఫోన్ ఇంకా చూడలేకపోయింది. అప్పటివరకు పాత PIN లేదా పాస్‌వర్డ్ గుర్తుంచుకోండి.';

  @override
  String get cloudCheckNow => 'ఇప్పుడే తనిఖీ చేయండి';

  @override
  String get cloudPinFailed =>
      'కొత్త PINతో బ్యాకప్ తెరుచుకోవడం లేదు. ఇప్పుడే ఇంకో PIN లేదా పాస్‌వర్డ్ ఎంచుకోండి, లేకపోతే ఏ కొత్త ఫోన్ కూడా దీన్ని తెరవలేదు.';

  @override
  String get cloudPinUndone =>
      'PIN సెట్ చేయడం కుదరలేదు. మీ బ్యాకప్ పాస్‌వర్డ్ ఇంకా పనిచేస్తుంది.';

  @override
  String get cloudPinTaken =>
      'అదే సమయంలో వేరే ఎవరో ఈ PIN ప్రయత్నించారు, కాబట్టి ఇది భద్రం కాదు. ఇంకొకటి ఎంచుకోండి.';

  @override
  String get cloudForeign =>
      'మీ కీ లేని వేరే ఎవరో బ్యాకప్ PIN సెట్ చేశారు. దాన్ని తీసేయడానికి మీ సొంత PIN ఎంచుకోండి.';

  @override
  String get cloudForeignGo => 'ఆ ఇతర లాక్‌ను తీసేయండి';

  @override
  String get cloudForeignBody =>
      'ఇప్పుడు పనిచేస్తున్న PINను మీ బ్యాకప్ కీ లేకుండా సెట్ చేశారు, అంటే బ్యాకప్ ఉన్న ఫోన్ నుండి కాదు. ఈ ఫోన్ దాన్ని తీసేసి మీది సెట్ చేయగలదు. మీ బ్యాకప్‌లు అలాగే ఉంటాయి. మీ Google అకౌంట్ పాస్‌వర్డ్ కూడా మార్చండి.';

  @override
  String get cloudWish => 'ఎవరో కొత్త బ్యాకప్ PIN అడిగారు';

  @override
  String cloudWishBody(String asked, String due) {
    return 'అడిగినది: $asked\nమీ బ్యాకప్ ఈ సమయం నుండి తెరుచుకుంటుంది: $due\nఅది మీరు కాకపోతే, దీన్ని ఆపి, మీ Google అకౌంట్ పాస్‌వర్డ్ మార్చండి.';
  }

  @override
  String get cloudWishStop => 'దీన్ని ఆపండి';

  @override
  String get cloudWishStopped => 'ఆపేశారు. PIN అలాగే ఉంటుంది.';

  @override
  String get cloudOther => 'బ్యాకప్ ఇప్పుడు వేరే విధంగా తెరుచుకుంటుంది';

  @override
  String get cloudOtherBody =>
      'దీని PIN లేదా పాస్‌వర్డ్‌ను వేరే ఫోన్‌లో మార్చారు. అది మీరేనా?';

  @override
  String get cloudOtherYes => 'అవును, అది నేనే';

  @override
  String get cloudOtherNo => 'కాదు, కొత్తది ఎంచుకోండి';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count సార్లు తప్పు PIN ఎంటర్ చేశారు',
      one: '1 సారి తప్పు PIN ఎంటర్ చేశారు',
      zero: '$count సార్లు తప్పు PIN ఎంటర్ చేశారు',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'మీ బ్యాకప్ తెరవాలనుకున్న వేరే ఫోన్‌లో. అది మీరు కాకపోతే, PIN మార్చండి.';

  @override
  String get occasionsAll => 'అన్ని తేదీలు';

  @override
  String occasionsAllBody(String year) {
    return 'పండుగలు, మీ వేడుకలు, $year వరకు';
  }

  @override
  String get festivalsFilled => 'తేదీలు వాటంతట అవే వస్తాయి';

  @override
  String get festivalsFilledBody =>
      'Event Counter వాడే అదే సరిచూసిన జాబితా నుంచి';

  @override
  String get festivalsWhose => 'ఏ పండుగలు';

  @override
  String get festivalsWhoseBody =>
      'ఎవరి పండుగలు కనిపించాలో ఎంచుకోండి. మీరు ప్లాన్ చేసినవి ఎప్పుడూ ఉంటాయి.';

  @override
  String get festivalsNobody => 'ఏవీ లేవు';

  @override
  String get festivalsNothing =>
      'మీరు ఎవరి పండుగలు చేసుకుంటారో ఎంచుకోండి, లేదా మీ వేడుకను జోడించండి.';

  @override
  String get festivalPlan => 'ప్లాన్ చేయండి';

  @override
  String get festivalSave => 'దీనికి పొదుపు చేయండి';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount ప్లాన్';
  }

  @override
  String festivalAround(String date) {
    return 'సుమారు $date';
  }

  @override
  String festivalExpected(String date) {
    return '$date, అంచనా';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count రోజులు',
      one: 'రేపు',
      zero: 'ఈరోజు',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'గతసారి మీరు ఖర్చు చేసింది';

  @override
  String get againTitle => 'మళ్లీ అలాగే ప్లాన్ చేయాలా?';

  @override
  String againWith(String amount) {
    return '$amount తో ప్లాన్ చేయండి';
  }

  @override
  String get againPlain => 'వీటిని ప్లాన్ చేయండి';

  @override
  String get againEmpty => 'ఖాళీగా మొదలుపెట్టండి';

  @override
  String get againNothing => 'గతసారి ఏమీ చెల్లించలేదు';

  @override
  String againOffer(String amount) {
    return 'గతసారి $amount ఖర్చయింది. ప్రతి అమౌంట్ మార్చుకోవచ్చు.';
  }

  @override
  String get againEdit => 'పేరు లేదా రోజులు మార్చండి';

  @override
  String againDone(String name) {
    return '$name: ప్లాన్ అయింది';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month వరకు నెలకు $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఈ నెలతో కలిపి $count నెలలు.',
      one: 'దీనికి ఈ నెల మాత్రమే ఉంది.',
      zero: 'ఇక నెలలు మిగల్లేదు.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'ఇది $years ఏళ్లకు ఒకసారి వస్తుంది, కాబట్టి ఇప్పుడే మొదలుపెట్టడం మంచిది.';
  }

  @override
  String get earlyNoBudget => 'ముందు బడ్జెట్ ఎంచుకోండి';

  @override
  String get earlyNoBudgetBody =>
      'యాప్ ఎప్పుడూ సొంతంగా అమౌంట్ చెప్పదు. మీ బడ్జెట్ నుంచి నెలకు ఎంత పక్కన పెట్టాలో లెక్కిస్తుంది.';

  @override
  String get earlyBudget => 'బడ్జెట్ ఎంచుకోండి';

  @override
  String get earlyChange => 'అమౌంట్ మార్చండి';

  @override
  String earlySetAside(String amount, String month) {
    return '$month కోసం $amount పక్కన పెట్టండి';
  }

  @override
  String earlyDone(String month) {
    return '$month వాటా పక్కన పెట్టేశారు.';
  }

  @override
  String get earlyOtherGoal => 'ఉన్న లక్ష్యాన్ని వాడండి';

  @override
  String earlyGoalLess(String amount) {
    return 'లక్ష్యం ఇంకా $amount గానే ఉంది';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'ఈ వేడుకకు $amount కావాలి.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'దీన్ని $amount చేయండి';
  }

  @override
  String get earlySaved => 'ఇప్పటివరకు పొదుపు';

  @override
  String get monthFestivals => 'ఈ నెల పండుగలు';

  @override
  String monthFestivalsIn(String month) {
    return 'పండుగలు: $month';
  }

  @override
  String get sectionFestivals => 'పండుగలు';

  @override
  String get sectionFestivalsHint =>
      'మీరు ప్లాన్ చేసినవి, వాటికి పక్కన పెట్టినది';

  @override
  String get festivalKept => 'పక్కన పెట్టింది';

  @override
  String get festivalKeep => 'పక్కన పెట్టండి';

  @override
  String get festivalLikeLast => 'గతసారిలాగే?';

  @override
  String get festivalsKeptNote => 'పండుగల డబ్బు ఇప్పటికే పక్కన పెట్టారు';

  @override
  String keepTitle(String name) {
    return 'పక్కన పెట్టండి: $name';
  }

  @override
  String get keepBody =>
      'ఇది ఈ వేడుక లక్ష్యంలోకి వెళ్తుంది, కాబట్టి ఈ నెల ఖర్చుకు మిగలదు.';

  @override
  String keepAmount(String amount) {
    return '$amount పక్కన పెట్టండి';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: సరైన తేదీ $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: అంచనా తేదీ $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'మీరు $date కి ప్లాన్ చేశారు. సరైన రోజుకు మార్చాలా?';
  }

  @override
  String get festivalMoveDo => 'తేదీ మార్చండి';

  @override
  String get festivalMoveKeep => 'నా తేదీ ఉంచండి';

  @override
  String festivalMoved(String name, String date) {
    return '$name: ఇప్పుడు $date';
  }

  @override
  String get festivalDayKnown =>
      'ఈ రోజు సరిచూసిన పండుగల జాబితా నుంచి వచ్చింది.';

  @override
  String get festivalDayExpected =>
      'ఈ రోజు అంచనా మాత్రమే, ఇంకా ప్రకటించలేదు, కాబట్టి మారవచ్చు.';

  @override
  String festivalDayOpen(String date) {
    return 'ఇప్పటికి తెలిసింది ఇంతే: $date. ఒక రోజుతో మొదలుపెట్టండి, తర్వాత మార్చవచ్చు.';
  }

  @override
  String get suggestFestivals => 'పండుగలకు సహాయం';

  @override
  String get suggestFestivalsHint =>
      'గతసారి ఖర్చు, పక్కన పెట్టాల్సిన డబ్బు, సరైన రోజు';

  @override
  String get festivalsOfTelugu => 'తెలుగు';

  @override
  String get festivalsOfTamil => 'తమిళ';

  @override
  String get festivalsOfKannada => 'కన్నడ';

  @override
  String get festivalsOfMalayalam => 'మలయాళం';

  @override
  String get festivalsOfMarathi => 'మరాఠీ';

  @override
  String get festivalsOfBengali => 'బెంగాలీ';

  @override
  String get festivalsOfHindi => 'హిందీ';

  @override
  String get festivalsOfSikh => 'సిక్కు';

  @override
  String get festivalsOfIslam => 'ఇస్లాం';

  @override
  String get festivalsOfChristian => 'క్రైస్తవ';

  @override
  String get festivalsOfBuddhist => 'బౌద్ధ';

  @override
  String get festivalsOfJain => 'జైన';

  @override
  String get festivalsOfIndia => 'భారతదేశం అంతా';

  @override
  String get festivalsOfWorld => 'ప్రపంచమంతా';

  @override
  String get festivalUgadi => 'ఉగాది';

  @override
  String get festivalGudiPadwa => 'గుడి పడ్వా';

  @override
  String get festivalRamaNavami => 'శ్రీరామనవమి';

  @override
  String get festivalMahavirJayanti => 'మహావీర్ జయంతి';

  @override
  String get festivalAkshayaTritiya => 'అక్షయ తృతీయ';

  @override
  String get festivalBuddhaPurnima => 'బుద్ధ పూర్ణిమ';

  @override
  String get festivalRathYatra => 'రథయాత్ర';

  @override
  String get festivalBonalu => 'బోనాలు';

  @override
  String get festivalVaralakshmiVratam => 'వరలక్ష్మీ వ్రతం';

  @override
  String get festivalRakshaBandhan => 'రాఖీ పౌర్ణమి';

  @override
  String get festivalJanmashtami => 'కృష్ణాష్టమి';

  @override
  String get festivalHartalikaTeej => 'హరితాళిక తీజ్';

  @override
  String get festivalGaneshChaturthi => 'వినాయక చవితి';

  @override
  String get festivalBathukamma => 'బతుకమ్మ';

  @override
  String get festivalNavratri => 'నవరాత్రులు';

  @override
  String get festivalDurgaPuja => 'దుర్గా పూజ';

  @override
  String get festivalDasara => 'దసరా';

  @override
  String get festivalKarwaChauth => 'కర్వా చౌత్';

  @override
  String get festivalDiwali => 'దీపావళి';

  @override
  String get festivalBhaiDooj => 'భాయ్ దూజ్';

  @override
  String get festivalChhathPuja => 'ఛఠ్ పూజ';

  @override
  String get festivalGuruNanakJayanti => 'గురునానక్ జయంతి';

  @override
  String get festivalGuruGobindSinghJayanti => 'గురు గోవింద్ సింగ్ జయంతి';

  @override
  String get festivalVasantPanchami => 'వసంత పంచమి';

  @override
  String get festivalMahaShivaratri => 'మహాశివరాత్రి';

  @override
  String get festivalHoli => 'హోలీ';

  @override
  String get festivalSankranti => 'సంక్రాంతి';

  @override
  String get festivalPongal => 'పొంగల్';

  @override
  String get festivalTamilNewYear => 'తమిళ నూతన సంవత్సరం';

  @override
  String get festivalVishu => 'విషు';

  @override
  String get festivalVaisakhi => 'వైశాఖి';

  @override
  String get festivalPohelaBoishakh => 'పొయిలా బైశాఖ్';

  @override
  String get festivalOnam => 'ఓనం';

  @override
  String get festivalRamadan => 'రంజాన్ నెల';

  @override
  String get festivalEidAlFitr => 'రంజాన్';

  @override
  String get festivalEidAlAdha => 'బక్రీద్';

  @override
  String get festivalAshura => 'మొహర్రం';

  @override
  String get festivalMilad => 'మిలాద్ ఉన్ నబీ';

  @override
  String get festivalGoodFriday => 'గుడ్ ఫ్రైడే';

  @override
  String get festivalEaster => 'ఈస్టర్';

  @override
  String get festivalLunarNewYear => 'చైనీస్ నూతన సంవత్సరం';

  @override
  String get festivalHanukkah => 'హనుక్కా';

  @override
  String get festivalParsiNewYear => 'పార్సీ నూతన సంవత్సరం';

  @override
  String get festivalMothersDay => 'మదర్స్ డే';

  @override
  String get festivalFathersDay => 'ఫాదర్స్ డే';

  @override
  String get festivalNewYear => 'న్యూ ఇయర్';

  @override
  String get festivalRepublicDay => 'గణతంత్ర దినోత్సవం';

  @override
  String get festivalValentinesDay => 'వాలెంటైన్స్ డే';

  @override
  String get festivalWomensDay => 'మహిళా దినోత్సవం';

  @override
  String get festivalAmbedkarJayanti => 'అంబేద్కర్ జయంతి';

  @override
  String get festivalMaharashtraDay => 'మహారాష్ట్ర దినోత్సవం';

  @override
  String get festivalTelanganaDay => 'తెలంగాణ ఆవిర్భావ దినోత్సవం';

  @override
  String get festivalIndependenceDay => 'స్వాతంత్ర్య దినోత్సవం';

  @override
  String get festivalTeachersDay => 'ఉపాధ్యాయ దినోత్సవం';

  @override
  String get festivalKannadaRajyotsava => 'కన్నడ రాజ్యోత్సవం';

  @override
  String get festivalKeralaPiravi => 'కేరళ దినోత్సవం';

  @override
  String get festivalChildrensDay => 'బాలల దినోత్సవం';

  @override
  String get festivalChristmas => 'క్రిస్మస్';

  @override
  String get festivalMedaramJatara => 'మేడారం జాతర';

  @override
  String get festivalMahamaham => 'మహామహం';

  @override
  String get festivalMahamastakabhisheka => 'మహామస్తకాభిషేకం';

  @override
  String get festivalKumbhHaridwar => 'కుంభమేళా, హరిద్వార్';

  @override
  String get festivalKumbhNashik => 'కుంభమేళా, నాసిక్';

  @override
  String get festivalKumbhPrayagraj => 'కుంభమేళా, ప్రయాగ్‌రాజ్';

  @override
  String get festivalKumbhUjjain => 'కుంభమేళా, ఉజ్జయిని';

  @override
  String get festivalPushkaraluBhima => 'భీమా పుష్కరాలు';

  @override
  String get festivalPushkaraluGanga => 'గంగా పుష్కరాలు';

  @override
  String get festivalPushkaraluGodavari => 'గోదావరి పుష్కరాలు';

  @override
  String get festivalPushkaraluKaveri => 'కావేరి పుష్కరాలు';

  @override
  String get festivalPushkaraluKrishna => 'కృష్ణా పుష్కరాలు';

  @override
  String get festivalPushkaraluNarmada => 'నర్మదా పుష్కరాలు';

  @override
  String get festivalPushkaraluPranahita => 'ప్రాణహిత పుష్కరాలు';

  @override
  String get festivalPushkaraluPushkaravahini => 'పుష్కరవాహిని పుష్కరాలు';

  @override
  String get festivalPushkaraluSaraswati => 'సరస్వతీ పుష్కరాలు';

  @override
  String get festivalPushkaraluSindhu => 'సింధు పుష్కరాలు';

  @override
  String get festivalPushkaraluTungabhadra => 'తుంగభద్ర పుష్కరాలు';

  @override
  String get festivalPushkaraluYamuna => 'యమునా పుష్కరాలు';

  @override
  String liveOf(String budget) {
    return '$budgetలో';
  }

  @override
  String get liveSpentWord => 'ఖర్చు';

  @override
  String liveOverBy(String amount) {
    return '$amount ఎక్కువ';
  }

  @override
  String liveNext(String cost) {
    return 'తర్వాత: $cost';
  }

  @override
  String get liveDetails => 'చివరి ఖర్చులు చూపించండి';

  @override
  String get liveDetailsHint => 'పేరు, అమౌంట్‌తో మూడు వరకు';

  @override
  String get liveDetailsNextHint =>
      'పేరు, అమౌంట్‌తో మూడు వరకు, తర్వాతి ఖర్చు కూడా';

  @override
  String get liveWaitingRest => 'కొత్త ఖర్చులు లేకుండా';

  @override
  String get widgetAdd => 'జోడించండి';

  @override
  String get widgetTodayAbout => 'ఈరోజు ఇంకా ఎంత ఖర్చు చేయవచ్చు';

  @override
  String get widgetBill => 'తర్వాతి బిల్లు';

  @override
  String get widgetBillAbout => 'అక్కడే చెల్లించినట్టు గుర్తించండి';

  @override
  String get widgetQuick => 'త్వరగా జోడించండి';

  @override
  String get widgetQuickAbout => 'తరచూ చేసే నాలుగు రకాల ఖర్చులు';

  @override
  String get widgetGoalsAbout => 'ఒక్కో లక్ష్యం ఎంతవరకు వచ్చింది';

  @override
  String get widgetOccasion => 'పండుగ లేదా ట్రిప్';

  @override
  String get widgetOccasionAbout => 'మిగిలిన రోజులు, బడ్జెట్';

  @override
  String get widgetWeek => 'ఈ వారం';

  @override
  String get widgetWeekAbout => 'ఏడు రోజులు, చిన్న బార్లుగా';

  @override
  String get widgetFestivals => 'ఈ నెల పండుగలు';

  @override
  String get widgetFestivalsAbout => 'తేదీ, బడ్జెట్‌తో';

  @override
  String get widgetWhere => 'డబ్బు ఎక్కడికి వెళ్లింది';

  @override
  String get widgetWhereAbout => 'దేనికి ఎక్కువ ఖర్చయింది';

  @override
  String widgetWhereIn(String month) {
    return 'డబ్బు ఎక్కడికి వెళ్లింది: $month';
  }

  @override
  String get widgetSplit => 'ఇచ్చిపుచ్చుకోవడం';

  @override
  String get widgetSplitAbout => 'ఎవరు ఎవరికి ఇవ్వాలి';

  @override
  String get widgetLoan => 'లోన్';

  @override
  String get widgetLoanAbout => 'ఎంత లోన్ మిగిలింది';

  @override
  String get widgetSlim => 'సన్నని పట్టీ';

  @override
  String get widgetSlimAbout => 'మిగిలింది, నిండిన హోమ్ స్క్రీన్ కోసం';

  @override
  String get widgetTapToSee => 'చూడటానికి ట్యాప్ చేయండి';

  @override
  String widgetLeftOf(String amount) {
    return '$amountలో మిగిలింది';
  }

  @override
  String get widgetOverToday => 'ఈరోజు ఎక్కువ ఖర్చు';

  @override
  String get widgetBillNone => 'బాకీ బిల్లు లేదు';

  @override
  String get widgetPaidAsk => 'చెల్లించారా?';

  @override
  String get widgetGotIt => 'అందాయి';

  @override
  String get widgetGotAsk => 'డబ్బు అందిందా?';

  @override
  String get widgetGaveAsk => 'డబ్బు తిరిగి ఇచ్చారా?';

  @override
  String get widgetWaits => 'Spendlight తెరిస్తే చేరుతుంది';

  @override
  String get widgetUncounted => 'కొత్త ఖర్చులు లేకుండా';

  @override
  String get widgetGoalsNone => 'ఇంకా లక్ష్యం లేదు';

  @override
  String get widgetOccasionNone => 'ఇంకా ప్లాన్ ఏదీ లేదు';

  @override
  String get widgetPlan => 'ప్లాన్ చేయండి';

  @override
  String get widgetSplitNone => 'ఎవరికీ బాకీ లేదు';

  @override
  String get widgetLoanNone => 'లోన్ లేదు';

  @override
  String widgetLoanNext(String date) {
    return 'తర్వాతి వాయిదా: $date';
  }

  @override
  String get widgetWhich => 'ఏది చూపించాలి?';

  @override
  String get widgetNextOne => 'తర్వాత వచ్చేది';

  @override
  String get widgetNextOneHint => 'ఒకటి అయిపోగానే దానంతటదే మారుతుంది';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count నమోదులు చేరాయి',
      one: '1 నమోదు చేరింది',
      zero: '0 నమోదులు చేరాయి',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'బ్యాకప్ ఆన్‌లో ఉంది';

  @override
  String get cloudNoneTitle => 'ఇక్కడ ఇంకా బ్యాకప్ లేదు';

  @override
  String get cloudLooking => 'మీ బ్యాకప్ కోసం చూస్తోంది';

  @override
  String get linkAsk => 'దీన్ని Event Counter లో చూపాలా?';

  @override
  String get linkAskBody =>
      'అప్పుడు అది మీ ఈవెంట్లతో బడ్జెట్‌ను, బిల్లులు, లోన్లు, లక్ష్యాల రోజులను చూపుతుంది. మీ PIN లేకుండానే చూపగలదు. ‘సెట్టింగ్స్’ లో దీన్ని మార్చవచ్చు.';

  @override
  String get linkAskAll => 'అవును, మొత్తాలతో';

  @override
  String get linkAskDates => 'పేర్లు, రోజులు మాత్రమే';

  @override
  String get linkAskNo => 'చూపవద్దు';

  @override
  String get receiptWaits => 'అందింది. చేర్చడానికి Spendlight తెరవండి.';

  @override
  String get receiptFailed => 'చెల్లింపు జరగలేదు, కాబట్టి ఏమీ చేర్చలేదు.';

  @override
  String get receiptCameIn => 'ఇది మీకు వచ్చిన డబ్బు, కాబట్టి చేర్చలేదు.';

  @override
  String get receiptUnclear => 'మొత్తాన్ని సరిగ్గా చదవలేకపోయాం';

  @override
  String get receiptUnclearBody => 'Spendlight తెరిచి మీరే రాయండి.';

  @override
  String get receiptByCard =>
      'క్రెడిట్ కార్డుతో చెల్లించారు. ఇది కార్డు బిల్లులో వస్తుంది, కాబట్టి చేర్చలేదు.';

  @override
  String get receiptCount => 'అయినా చేర్చు';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'చేర్చబడింది';

  @override
  String get billOnce => 'ఒకసారి';

  @override
  String get billTimes => 'ఎన్నిసార్లు';

  @override
  String billTimesCount(int count) {
    return '$count సార్లు';
  }

  @override
  String get billTimesOpen => 'నేను ఆపే వరకు';

  @override
  String get addPaid => 'చెల్లించినది';

  @override
  String get addPlanned => 'చెల్లించాలి';

  @override
  String get planPayment => 'చెల్లింపు ప్లాన్';

  @override
  String get paysBill => 'బిల్లు చెల్లింపు';

  @override
  String get paysBillWhich => 'ఇది ఏ బిల్లు?';

  @override
  String paysBillBody(String name) {
    return 'అప్పుడు దానికి టిక్ పడుతుంది. తర్వాతి సారి $name రసీదు షేర్ చేసినప్పుడు ఇది దానంతట అదే జరుగుతుంది.';
  }

  @override
  String get goalDelete => 'ఈ లక్ష్యాన్ని తొలగించండి';

  @override
  String get goalDeleteBody =>
      'పొరపాటున చేసిన లక్ష్యం కోసం. దాని చరిత్ర కూడా పోతుంది, పక్కన పెట్టిన డబ్బు వచ్చిన నెలలకే తిరిగి వెళుతుంది.';

  @override
  String goalDeleted(String name) {
    return '$name తొలగించబడింది';
  }

  @override
  String get goalDeletePaid =>
      'ఈ లక్ష్యం నుండి ఏదో చెల్లించారు, కాబట్టి దీన్ని ముగించడం మాత్రమే కుదురుతుంది.';

  @override
  String get tabHome => 'హోమ్';

  @override
  String get tabComing => 'రాబోయేవి';

  @override
  String paceUnder(String amount) {
    return 'ప్లాన్ కంటే $amount తక్కువ';
  }

  @override
  String paceOver(String amount) {
    return 'ప్లాన్ కంటే $amount ఎక్కువ';
  }

  @override
  String get stillSpend => 'ఇంకా ఎంత ఖర్చు చేయవచ్చు';

  @override
  String amountOver(String amount) {
    return '$amount ఎక్కువ';
  }

  @override
  String get friends => 'స్నేహితులు';

  @override
  String get friendsNone => 'స్నేహితులతో బిల్లు పంచుకోండి';

  @override
  String get friendsHint => 'భోజనం, ట్రిప్ లేదా పెట్రోల్, ఎవరు ఎవరికి ఇవ్వాలి';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count చెల్లింపులు',
      one: '1 చెల్లింపు',
      zero: '0 చెల్లింపులు',
    );
    return 'తర్వాతి జీతానికి ముందు $_temp0, మొత్తం $amount';
  }

  @override
  String get comingNone =>
      'తర్వాతి జీతానికి ముందు ఇంకేమీ చెల్లించాల్సిన అవసరం లేదు';

  @override
  String get planPay => 'మీ జీతం';

  @override
  String get planPayments => 'బిల్లులు';

  @override
  String get planLater => 'తర్వాత కోసం';

  @override
  String get planAllPlaced => 'ప్రతి రూపాయికీ చోటు ఉంది';

  @override
  String planFree(String amount) {
    return '$amountకు ఇంకా చోటు లేదు';
  }

  @override
  String planTooMuch(String amount) {
    return 'ఉన్నదాని కంటే $amount ఎక్కువ ప్లాన్ చేశారు';
  }

  @override
  String planSoFar(String amount) {
    return 'ఇప్పటివరకు $amount ఖర్చు';
  }

  @override
  String get lineNewChoose => 'కొత్త పదం: వర్గం ఎంచుకోండి';

  @override
  String get notifications => 'నోటిఫికేషన్‌లు';

  @override
  String get notificationsAllowed => 'ఈ ఫోన్‌లో ఆన్';

  @override
  String get notificationsBlocked =>
      'ఈ ఫోన్‌లో ఆఫ్. ఆన్ చేయడానికి ట్యాప్ చేయండి.';

  @override
  String get receiptsSetting => 'షేర్ చేసిన రసీదులు';

  @override
  String get receiptsSettingHint =>
      'పేమెంట్ స్క్రీన్‌షాట్‌ను Spendlight తో షేర్ చేయండి, ఏమి జోడించిందో చెబుతుంది';

  @override
  String linkPlanned(String name) {
    return '$name: ప్లాన్ అయింది';
  }

  @override
  String get linkBack => 'Event Counter కు';

  @override
  String get saveSoon => 'ఈ నెల పక్కన పెట్టాల్సినవి';

  @override
  String saveBy(String date) {
    return '$date లోపు కావాలి';
  }

  @override
  String get receiptKnown => 'ఇది ముందే జోడించబడింది, ఏమీ మారలేదు.';

  @override
  String get addReceived => 'వచ్చింది';

  @override
  String get dueChoose => 'ఎంచుకోండి';

  @override
  String get incomeRepeats => 'ప్రతి నెలా';

  @override
  String get incomeRepeatsHint => 'నెల మొదలైనప్పుడు దానంతట అదే చేరుతుంది';

  @override
  String get autoMonths => 'నెలలు వాటంతట అవే మొదలవ్వాలి';

  @override
  String get autoMonthsHint => 'గత నెల బిల్లులతో';

  @override
  String monthBegan(String month) {
    return '$month గత నెల బిల్లులతో మొదలైంది';
  }

  @override
  String get monthBeganHint => 'ఇప్పుడు మారిన మొత్తాలను మార్చండి.';

  @override
  String get monthBeganLook => 'బిల్లులు చూడండి';

  @override
  String get monthBeganOk => 'అంతా సరే';

  @override
  String oldBills(String month, String names) {
    return '$monthలో టిక్ చేయనివి: $names';
  }

  @override
  String get oldBillsHint =>
      'ఇవి చెల్లించారా? EMI టిక్ చేస్తేనే లోన్ తగ్గుతుంది.';

  @override
  String get oldBillsPaid => 'అన్నీ చెల్లించాను';

  @override
  String get oldBillsLook => 'వీటిని చూడండి';

  @override
  String get cardDueAsk => 'ఈ నెల బకాయి నమోదు చేయండి';

  @override
  String get cardDue => 'ఈ నెల బకాయి';

  @override
  String get cardDueWhole => 'కార్డ్ మొత్తం బకాయి';

  @override
  String get cardDueTick =>
      'ఈ కార్డ్ బిల్లులో ఉన్నవాటిని టిక్ చేయండి. అవి ఇప్పటికే లెక్కలో ఉన్నాయి కాబట్టి తీసివేస్తాం.';

  @override
  String cardDueCounts(String amount) {
    return 'ఈ బిల్లుగా $amount లెక్కిస్తాం';
  }

  @override
  String get cardDueTooMuch => 'టిక్ చేసిన మొత్తం బకాయి కంటే ఎక్కువ.';

  @override
  String cardDueLast(String amount) {
    return 'గత నెల: $amount';
  }

  @override
  String get categoryCare => 'వ్యక్తిగత సంరక్షణ';

  @override
  String incomeAgain(String name) {
    return '$name గత నెల కూడా వచ్చింది.';
  }

  @override
  String get incomeAgainYes => 'ప్రతి నెలా చేర్చు';

  @override
  String get family => 'కుటుంబం';

  @override
  String get familyHint => 'డబ్బు ఎవరి కోసం ఖర్చవుతోంది';

  @override
  String get familyEmpty => 'మీ కుటుంబంలో ఎవరెవరు ఉన్నారు?';

  @override
  String get familyEmptyBody =>
      'ఒకసారి చేర్చండి, ఒక్కొక్కరికి నెలకు ఎంత ఖర్చవుతుందో చూడండి.';

  @override
  String get familyAdd => 'ఒకరిని చేర్చండి';

  @override
  String familyRemoved(String name) {
    return '$name తీసివేశాం. వారి కోసం ఉన్నది ఇప్పుడు అందరికీ.';
  }

  @override
  String get everyone => 'అందరూ';

  @override
  String get forWhom => 'ఇది ఎవరి కోసం?';

  @override
  String get insightsWhat => 'దేనికి';

  @override
  String get insightsWhom => 'ఎవరి కోసం';

  @override
  String memberMonth(String name, String month) {
    return '$monthలో $name: మొత్తం';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month కంటే $amount తక్కువ';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month కంటే $amount ఎక్కువ';
  }

  @override
  String memberNothing(String month) {
    return '$monthలో ఇంకా ఏమీ లేదు';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month మొదలుపెట్టడానికి $count పనులు',
      one: '$month మొదలుపెట్టడానికి 1 పని',
      zero: '$month మొదలుపెట్టడానికి ఏమీ లేదు',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ఈ నెల $count బిల్లులు, $amount',
      one: 'ఈ నెల 1 బిల్లు, $amount',
      zero: 'ఈ నెల బిల్లులు లేవు',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$monthలో టిక్ చేయలేదు';
  }

  @override
  String get startOldPaid => 'చెల్లించాను';

  @override
  String startLeft(String amount) {
    return '$amount మిగిలింది';
  }

  @override
  String startOver(String amount) {
    return '$amount ఎక్కువ ఖర్చు';
  }

  @override
  String startFrom(String month) {
    return '$month నుండి';
  }

  @override
  String startAdd(String month) {
    return '$monthలో కలపండి';
  }

  @override
  String startTake(String month) {
    return '$month నుండి తీసివేయండి';
  }

  @override
  String get startDue => 'ఈ నెల బకాయి ఎంత?';

  @override
  String get startEnter => 'నమోదు';

  @override
  String get setupMoney => 'ఆదాయం';

  @override
  String get setupPay => 'మీ జీతం';

  @override
  String get setupMorePay => 'మరో జీతం';

  @override
  String get setupOwnBill => 'మీ సొంత బిల్లు';

  @override
  String get lampIn => 'వచ్చినవి';

  @override
  String get lampOut => 'పోయినవి, బిల్లులతో';

  @override
  String get overMore => 'వచ్చిన దానికంటే ఎక్కువ పోయింది';

  @override
  String get planUnsorted => 'కార్డ్ బిల్లు, నగదు';

  @override
  String countedTwicePaid(String amount) {
    return 'ఎందుకంటే $amount బిల్లు కూడా కట్టినట్లు ఉంది, కాబట్టి రెండూ లెక్కలోకి వస్తున్నాయి.';
  }

  @override
  String get entryFor => 'ఎవరికి';

  @override
  String entryBefore(String name) {
    return 'ఇంతకు ముందు: $name';
  }

  @override
  String get entryChange => 'మొత్తం మార్చండి';

  @override
  String get addAgainShort => 'మళ్లీ చేర్చండి';
}
