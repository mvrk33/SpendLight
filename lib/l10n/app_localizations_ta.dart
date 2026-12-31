// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class TextsTa extends Texts {
  TextsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'மாதம்';

  @override
  String get tabPlan => 'திட்டம்';

  @override
  String get tabInsights => 'செலவு';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get insightsEmptyTitle => 'ஒப்பிட இன்னும் எதுவும் இல்லை';

  @override
  String get insightsEmptyBody =>
      'சில செலவுகளைப் பதிவு செய்ததும், பணம் எங்கே போனது என்று இங்கே தெரியும்.';

  @override
  String get theme => 'தீம்';

  @override
  String get themeSystem => 'ஃபோனில் உள்ளபடி';

  @override
  String get themeLight => 'லைட்';

  @override
  String get themeDark => 'டார்க்';

  @override
  String get themeBlack => 'முழுக் கருப்பு';

  @override
  String get privacyNote =>
      'உங்கள் டேட்டா இந்த ஃபோனிலேயே என்க்ரிப்ட் செய்யப்பட்டு இருக்கிறது. Spendlight-இல் விளம்பரங்கள் இல்லை, கண்காணிப்பும் இல்லை.';

  @override
  String get recoveryTitle => 'உங்கள் டேட்டா திறக்கவில்லை';

  @override
  String get recoverySafe =>
      'அது இன்னும் இந்த ஃபோனில்தான் இருக்கிறது, எதுவும் மாறவில்லை.';

  @override
  String get recoveryKeyUnavailable =>
      'டேட்டாவைப் பாதுகாக்கும் கீயை ஃபோன் தரவில்லை. இது தற்காலிகமாக இருக்கலாம். மீண்டும் முயற்சி செய்யுங்கள், அல்லது முதலில் ஃபோனை ரீஸ்டார்ட் செய்யுங்கள்.';

  @override
  String get recoveryKeyMissing =>
      'டேட்டாவைப் பாதுகாக்கும் கீ இந்த ஃபோனில் இல்லை. புதிய ஃபோனுக்கு மாறிய பிறகும் இப்படி நடக்கலாம்.';

  @override
  String get recoveryDamaged => 'ஃபைல் சேதமடைந்திருக்கலாம்.';

  @override
  String get recoveryNoRoom =>
      'Spendlight சேமிப்பதை ஃபோன் அனுமதிக்கவில்லை. பொதுவாக ஸ்டோரேஜ் நிரம்பியிருப்பதே காரணம். உங்கள் டேட்டா பத்திரமாக இருக்கிறது. கொஞ்சம் இடம் ஏற்படுத்தி, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get recoveryNewer =>
      'இது Spendlight-இன் புதிய வெர்ஷனில் சேமிக்கப்பட்டது. திறக்க, ஆப்பை அப்டேட் செய்யுங்கள்.';

  @override
  String get tryAgain => 'மீண்டும் முயற்சி செய்';

  @override
  String get readFailedTitle => 'இதைத் திறக்க முடியவில்லை';

  @override
  String get readFailedBody =>
      'உங்கள் டேட்டா அப்படியே இருக்கிறது. மீண்டும் முயற்சி செய்யுங்கள், அல்லது ஆப்பை மூடிவிட்டு மறுபடியும் திறங்கள்.';

  @override
  String get working => 'நடக்கிறது';

  @override
  String get startFresh => 'புதிதாகத் தொடங்கு';

  @override
  String get startFreshTitle => 'காலியான ஆப்புடன் தொடங்கலாமா?';

  @override
  String get startFreshBody =>
      'பிறகு திறக்க முடிந்தால் உதவும் என்பதால், உங்கள் பழைய டேட்டா இந்த ஃபோனிலேயே இருக்கும். ஆனால் ஆப் அதைக் காட்டாது.';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String get close => 'மூடு';

  @override
  String get undo => 'செயல்தவிர்';

  @override
  String get save => 'சேமி';

  @override
  String get delete => 'நீக்கு';

  @override
  String get add => 'செலவு சேர்';

  @override
  String get previousMonth => 'முந்தைய மாதம்';

  @override
  String get nextMonth => 'அடுத்த மாதம்';

  @override
  String dateRange(String from, String to) {
    return '$from முதல் $to வரை';
  }

  @override
  String get leftToSpend => 'செலவுக்கு மீதம்';

  @override
  String get overPlan => 'திட்டத்தை விட அதிகம்';

  @override
  String spentSoFar(String amount) {
    return 'இதுவரை செலவு $amount';
  }

  @override
  String get leftAtEnd => 'மாத இறுதியில் மீதம்';

  @override
  String get leftPlanned => 'திட்டப்படி மீதம்';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாட்களுக்குத் தினமும் $amount',
      one: '1 நாளுக்கு $amount',
      zero: '$days நாட்களுக்குத் தினமும் $amount',
    );
    return '$_temp0';
  }

  @override
  String get perDayLast => 'இன்று இந்த மாதத்தின் கடைசி நாள்';

  @override
  String get salaryNotIn => 'இன்னும் வரவில்லை';

  @override
  String get addSalaryHint =>
      'செலவுக்கு எவ்வளவு மீதம் என்று பார்க்க, உங்கள் சம்பளத்தைச் சேருங்கள்.';

  @override
  String get addSalary => 'சம்பளம் சேர்';

  @override
  String get partFixed => 'நிலையானது';

  @override
  String get partSpent => 'செலவானது';

  @override
  String beamFixed(String amount) {
    return 'நிலையானது $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'இலக்குகள் $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'செலவானது $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'மீதம் $amount';
  }

  @override
  String beamOver(String amount) {
    return 'அதிகம் $amount';
  }

  @override
  String get seeBreakdown => 'கணக்கு எப்படி வந்தது என்று பார்';

  @override
  String get seeAll => 'எல்லாம் பார்';

  @override
  String get fixedNone =>
      'வாடகை, EMI, கட்டணங்கள் போல மீண்டும் மீண்டும் வரும் பில்கள்.';

  @override
  String get fixedAllPaid => 'எல்லாம் கட்டியாகிவிட்டது.';

  @override
  String toPay(String amount) {
    return 'கட்ட வேண்டியது $amount';
  }

  @override
  String get allBills => 'எல்லா பில்களும்';

  @override
  String get stillOpen => 'இன்னும் பாக்கி';

  @override
  String get payButton => 'கட்டியதாகக் குறி';

  @override
  String get dueThisMonth => 'இந்த மாதம்';

  @override
  String get addBill => 'பில் சேர்';

  @override
  String get editBill => 'பில்லைத் திருத்து';

  @override
  String billsOpen(String month) {
    return '$month மாதம் கட்ட வேண்டியது';
  }

  @override
  String billsAllPaid(String month) {
    return '$month மாத பில்கள் எல்லாம் கட்டியாகிவிட்டது';
  }

  @override
  String billsNoneOpen(String month) {
    return '$month மாதம் கட்ட எதுவும் இல்லை';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$whole-இல் $paid கட்டியது';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்கள்',
      one: '1 பில்',
      zero: 'பில்கள் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$month மாதம் பில்கள் இல்லை';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count கட்ட வேண்டும்',
      one: 'இன்னும் 1 கட்ட வேண்டும்',
      zero: 'கட்ட வேறு எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'கட்டியதாகக் குறி: $name';
  }

  @override
  String dueOn(String date) {
    return 'கட்ட வேண்டிய தேதி: $date';
  }

  @override
  String get paid => 'கட்டியது';

  @override
  String paidPlanned(String amount) {
    return 'கட்டியது, திட்டமிட்டது $amount';
  }

  @override
  String get skipped => 'இந்த மாதம் தவிர்த்தது';

  @override
  String get noDueDay => 'தேதி குறிக்கவில்லை';

  @override
  String get billRepeat => 'எத்தனை நாளுக்கு ஒருமுறை';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வாரங்களுக்கு ஒருமுறை',
      one: 'ஒவ்வொரு வாரமும்',
      zero: 'வாரங்கள்: $count',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாதங்களுக்கு ஒருமுறை',
      one: 'ஒவ்வொரு மாதமும்',
      zero: 'மாதங்கள்: $count',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'ஒவ்வொரு ஆண்டும்';

  @override
  String get nextPayment => 'அடுத்த பேமெண்ட்';

  @override
  String get amountEach => 'ஒவ்வொரு முறையும் தொகை';

  @override
  String billTogether(int count, String month, String amount) {
    return '$month மாதம் $count பேமெண்ட்கள், மொத்தம் $amount';
  }

  @override
  String billThen(String date) {
    return 'அதன் பிறகு: $date';
  }

  @override
  String billNotIn(String month) {
    return '$month மாதம் கட்ட வேண்டியதில்லை. கட்ட வேண்டிய மாதத்தில் இது தெரியும்.';
  }

  @override
  String get billOver =>
      'கடைசி பேமெண்ட் இந்த நாளுக்கு முன்பே முடிகிறது, அதனால் இனி எதுவும் கட்ட வேண்டியதில்லை.';

  @override
  String paymentOf(String date) {
    return 'பேமெண்ட் தேதி: $date';
  }

  @override
  String get deletePayment => 'இந்த பேமெண்ட்டை நீக்கு';

  @override
  String deletedPayment(String name, String date) {
    return 'நீக்கப்பட்டது: $name, $date';
  }

  @override
  String get endBill => 'இந்த பில்லை முடி';

  @override
  String billEnded(String name) {
    return '$name: முடிந்தது';
  }

  @override
  String billsLater(String month) {
    return '$month மாதம் இல்லாதவை';
  }

  @override
  String billEach(String amount) {
    return 'ஒவ்வொரு முறையும் $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$count-இல் $paid கட்டியது';
  }

  @override
  String billNext(String date) {
    return 'அடுத்தது: $date';
  }

  @override
  String billMore(String date, int count) {
    return '$date, இன்னும் $count';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count பேமெண்ட்கள், மொத்தம் $amount';
  }

  @override
  String endedOthers(String names) {
    return 'முடிந்தவை: $names.';
  }

  @override
  String get statusOpen => 'கட்ட வேண்டியது';

  @override
  String get statusPaid => 'கட்டியது';

  @override
  String get statusSkipped => 'தவிர்த்தது';

  @override
  String get spending => 'செலவு';

  @override
  String get spendingNone => 'இந்த மாதம் எதுவும் பதிவு செய்யவில்லை';

  @override
  String get spendingNoneHint =>
      'ஏதாவது செலவு செய்யும்போது + பட்டனைத் தட்டுங்கள்.';

  @override
  String get today => 'இன்று';

  @override
  String get yesterday => 'நேற்று';

  @override
  String get pickDate => 'தேதியைத் தேர்ந்தெடு';

  @override
  String get name => 'பெயர்';

  @override
  String get amount => 'தொகை';

  @override
  String get actualAmount => 'நீங்கள் கட்டிய தொகை';

  @override
  String get plannedAmount => 'திட்டமிட்ட தொகை';

  @override
  String get category => 'வகை';

  @override
  String get dueDay => 'மாதந்தோறும் கட்ட வேண்டிய தேதி';

  @override
  String get note => 'குறிப்பு';

  @override
  String amountInvalid(String example) {
    return 'தொகையை உள்ளிடுங்கள், உதாரணமாக $example';
  }

  @override
  String get nameMissing => 'பெயரை உள்ளிடுங்கள்';

  @override
  String get salaryTitle => 'மாதச் சம்பளம்';

  @override
  String get salaryLabel => 'கைக்கு வரும் சம்பளம்';

  @override
  String fromThisMonth(String month) {
    return '$month மாதம் முதல்';
  }

  @override
  String onlyThisMonth(String month) {
    return '$month மாதம் மட்டும்';
  }

  @override
  String get currency => 'கரன்சி';

  @override
  String get currencyLocked => 'ஒரு தொகையை உள்ளிட்ட பிறகு இதை மாற்ற முடியாது';

  @override
  String savedExpense(String amount, String category) {
    return 'சேமித்தது: $category, $amount';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$month மாதத்தில் சேமித்தது: $category, $amount';
  }

  @override
  String get deletedExpense => 'செலவு நீக்கப்பட்டது';

  @override
  String deletedFixed(String name) {
    return 'நீக்கப்பட்டது: $name';
  }

  @override
  String get editExpense => 'செலவைத் திருத்து';

  @override
  String saveAsPlanned(String cost) {
    return 'சேமிக்கத் தட்டுங்கள், திட்டமிட்டபடி: $cost';
  }

  @override
  String get chooseCategory => 'சேமிக்க, ஒரு வகையைத் தட்டுங்கள்';

  @override
  String get eraseDigit => 'கடைசி எண்ணை அழி';

  @override
  String goesToMonth(String month) {
    return 'இது $month மாதத்தில் சேமிக்கப்படும்';
  }

  @override
  String deletePaidTitle(String name) {
    return 'ஏற்கனவே கட்டியது: $name';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount உங்கள் செலவில் இருக்கட்டுமா, அல்லது பேமெண்ட்டையும் அகற்றலாமா?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'இருப்பைச் சரிபார்த்த கணக்கில் $amount பேமெண்ட் சேர்ந்துள்ளது, அதனால் இதைச் செலவாக வைத்திருக்க முடியாது. பேமெண்ட்டையும் அகற்றலாமா?';
  }

  @override
  String get deletePaidLoan =>
      'எப்படியிருந்தாலும் இது இனி உங்கள் லோனுக்குக் கணக்கில் வராது, அதனால் லோன் பாக்கி மீண்டும் கூடும்.';

  @override
  String get keepAsSpending => 'செலவாக வைத்திரு';

  @override
  String get removePayment => 'பேமெண்ட்டையும் அகற்று';

  @override
  String get breakdownTitle => 'கணக்கு எப்படி வந்தது';

  @override
  String get lineLent => 'கொடுக்கல் வாங்கல்';

  @override
  String get lineSalary => 'சம்பளம்';

  @override
  String get lineSalaryExpected => 'சம்பளம், இன்னும் வரவில்லை';

  @override
  String get lineExtra => 'கூடுதல் வருமானம்';

  @override
  String get lineFixedPaid => 'பில்கள், கட்டியவை';

  @override
  String get lineFixedOpen => 'பில்கள், கட்ட வேண்டியவை';

  @override
  String get lineGoals => 'இலக்குகளுக்கு ஒதுக்கியது';

  @override
  String get lineSpent => 'செலவு';

  @override
  String get change => 'மாற்று';

  @override
  String get saveFailed =>
      'இதைச் சேமிக்க முடியவில்லை. எதுவும் மாறவில்லை, அதனால் மீண்டும் முயற்சி செய்யலாம்.';

  @override
  String get categoryGroceries => 'மளிகை';

  @override
  String get categoryEatingOut => 'வெளியே சாப்பாடு';

  @override
  String get categoryTransport => 'போக்குவரத்து';

  @override
  String get categoryShopping => 'ஷாப்பிங்';

  @override
  String get categoryHome => 'வீடு';

  @override
  String get categoryUtilities => 'மின்சாரம், தண்ணீர்';

  @override
  String get categoryHealth => 'மருத்துவம்';

  @override
  String get categoryFun => 'பொழுதுபோக்கு';

  @override
  String get categoryFamily => 'குடும்பம்';

  @override
  String get categoryGifts => 'பரிசுகள்';

  @override
  String get categoryLoans => 'லோன்கள்';

  @override
  String get categoryOther => 'மற்றவை';

  @override
  String twoMonths(String first, String second) {
    return '$first மற்றும் $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month மாதத்தைத் தயார் செய்';
  }

  @override
  String setUpHint(String month) {
    return 'எவ்வளவு மீதம் என்று பார்க்க, $month மாத பில்களை நகலெடுங்கள்.';
  }

  @override
  String get startEmpty => 'காலியாகத் தொடங்கு';

  @override
  String newMonthTitle(String month) {
    return '$month மாதத்தைத் தயார் செய்';
  }

  @override
  String leftAfterSetup(String month) {
    return '$month மாதம் செலவுக்கு மீதம்';
  }

  @override
  String get shortAfterSetup => 'இந்தத் திட்டத்தில் பற்றாக்குறை';

  @override
  String get copyFrom => 'இதிலிருந்து நகலெடு';

  @override
  String copyFromMonth(String month) {
    return '$month மாதத்திலிருந்து';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'நகலெடுக்க $count பில்கள்',
      one: 'நகலெடுக்க 1 பில்',
      zero: 'நகலெடுக்க எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return 'நகலெடுக்க $count பில்களில் $chosen';
  }

  @override
  String get selectAll => 'எல்லாவற்றையும் ஆன் செய்';

  @override
  String get selectNone => 'எல்லாவற்றையும் ஆஃப் செய்';

  @override
  String billsAlready(String month) {
    return '$month மாதத்தில் ஏற்கனவே உள்ளவை';
  }

  @override
  String billsNew(String month) {
    return '$month மாதத்தில் புதியவை';
  }

  @override
  String endedNote(String names, String amount) {
    return 'முடிந்தவை: $names. இதனால் மாதம் $amount மிச்சமாகும்.';
  }

  @override
  String useActual(String amount) {
    return 'நீங்கள் கட்டிய $amount-ஐப் பயன்படுத்து';
  }

  @override
  String editAmountOf(String name) {
    return 'தொகையை மாற்று: $name';
  }

  @override
  String startMonth(String month) {
    return '$month மாதத்தைத் தொடங்கு';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பில்களைச் சேர்',
      one: '1 பில்லைச் சேர்',
      zero: 'சேர்க்க எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month மாதம் $count பில்களுடன் தயார்',
      one: '$month மாதம் 1 பில்லுடன் தயார்',
      zero: '$month மாதம் தயார்',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'வேறு மாதத்திலிருந்து நகலெடு';

  @override
  String endedLeft(String month, String amount) {
    return '$month மாதம் $amount மீதத்துடன் முடிந்தது';
  }

  @override
  String endedOver(String month, String amount) {
    return '$month மாதம் $amount அதிகம் செலவாகி முடிந்தது';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$month மாதம் மாறியுள்ளது, இப்போது $amount மீதத்துடன் முடிகிறது';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$month மாதம் மாறியுள்ளது, இப்போது $amount அதிகம் செலவாகி முடிகிறது';
  }

  @override
  String carryLeft(String month) {
    return '$month மாதத்துக்குக் கொண்டு வா';
  }

  @override
  String carryOver(String month) {
    return '$month மாதத்தில் இதைக் கழி';
  }

  @override
  String get carryFresh => 'புதிதாகத் தொடங்கு';

  @override
  String get decide => 'முடிவு செய்';

  @override
  String get lineCarryLeft => 'போன மாதத்திலிருந்து கொண்டு வந்தது';

  @override
  String get lineCarryOver => 'போன மாதம் அதிகம் செலவானது';

  @override
  String get salaryIsComing => 'இன்னும் இல்லை';

  @override
  String get salaryIsLate => 'தாமதம்';

  @override
  String get salaryStatus => 'உங்கள் சம்பளம் வந்துவிட்டதா?';

  @override
  String get salaryArrived => 'ஆம், வந்துவிட்டது';

  @override
  String get salaryWaiting => 'இன்னும் இல்லை, ஆனால் வரும்';

  @override
  String get salaryWaitingHint => 'செலவுக்கு மீதம் உள்ளதில் இது சேரும்';

  @override
  String get salaryLate => 'தாமதமாகிறது';

  @override
  String get salaryLateHint => 'வரும் வரை கணக்கில் சேராது';

  @override
  String get salaryNotCounted => 'தாமதம், கணக்கில் இல்லை';

  @override
  String get salaryIsIn => 'வந்துவிட்டது';

  @override
  String get salaryIsInLabel => 'என் சம்பளம் வந்துவிட்டது';

  @override
  String get addIncome => 'கூடுதல் வருமானம் சேர்';

  @override
  String get editIncome => 'கூடுதல் வருமானத்தைத் திருத்து';

  @override
  String get extraIncome => 'கூடுதல் வருமானம்';

  @override
  String get incomeLabel => 'இது எதற்கான பணம்?';

  @override
  String get monthStart => 'மாதம் தொடங்கும் நாள்';

  @override
  String monthStartDay(int day) {
    return '$day-ஆம் தேதி';
  }

  @override
  String get monthStartLast => 'மாதத்தின் கடைசி நாள்';

  @override
  String get monthStartHint =>
      'அடுத்த சம்பளம் வரை எவ்வளவு மீதம் என்று பார்க்க, உங்கள் சம்பள நாளைத் தேர்ந்தெடுங்கள்.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month மாதம் $from முதல் $to வரை இருக்கும். முந்தைய மாதங்கள் அப்படியே இருக்கும்.';
  }

  @override
  String get monthStartBlocked =>
      'அதற்குப் பிறகு வரும் ஒரு மாதத்தில் ஏற்கனவே ஏதோ சேமித்திருக்கிறீர்கள், அதனால் தொடங்கும் நாளை இப்போது மாற்ற முடியாது.';

  @override
  String get lastPayment => 'கடைசி பேமெண்ட் மாதம்';

  @override
  String get loansTitle => 'லோன்கள்';

  @override
  String get loanAdd => 'லோன் சேர்';

  @override
  String get loanEdit => 'லோனைத் திருத்து';

  @override
  String get loansHint =>
      'இன்னும் எவ்வளவு பாக்கி, எப்போது முடியும், கூடுதலாகக் கட்டினால் எவ்வளவு மிச்சம் என்று பாருங்கள்.';

  @override
  String get loanGone => 'இந்த லோன் இப்போது இங்கே இல்லை.';

  @override
  String get loanBankCounts =>
      'Spendlight தோராயமாக மட்டுமே கணக்கிடுகிறது. வங்கிகள் நாள் கணக்கில் வட்டி போடலாம் அல்லது கட்டணம் வசூலிக்கலாம், அதனால் உங்கள் வங்கி ஸ்டேட்மெண்ட்டில் உள்ளதே சரியானது.';

  @override
  String loanEndsAbout(String month) {
    return '$month வாக்கில் முடியும்';
  }

  @override
  String get loanNeverEnds => 'இந்த EMI-யில் லோன் முடியவே முடியாது';

  @override
  String loanNeverEndsBody(String amount) {
    return 'வட்டி மட்டும் மாதம் சுமார் $amount. EMI அதை விட அதிகமாக இருக்க வேண்டும், இல்லாவிட்டால் லோன் முடியவே முடியாது.';
  }

  @override
  String get loanTooFar => '100 ஆண்டுகளுக்கு மேல் ஆகும்';

  @override
  String get loanTooFarBody =>
      'இந்த EMI-யில் லோன் கிட்டத்தட்ட குறைவதே இல்லை. EMI-யையும் வட்டி விகிதத்தையும் சரிபாருங்கள்.';

  @override
  String get loanNothingLeft => 'கட்ட எதுவும் பாக்கி இல்லை';

  @override
  String loanPaidOffOn(String month) {
    return '$month மாதம் முடிந்தது';
  }

  @override
  String get loanOwed => 'லோன் பாக்கி, சுமார்';

  @override
  String loanOwedUnpaid(String amount) {
    return 'இந்தக் கணக்குப்படி $amount இன்னும் பாக்கி இருந்தது.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return 'வாங்கிய லோன் $amount';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count EMI-கள்',
      one: 'இன்னும் 1 EMI',
      zero: 'EMI பாக்கி இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'இன்னும் கட்ட வேண்டிய வட்டி, சுமார்';

  @override
  String loanRateShown(String rate) {
    return 'ஆண்டுக்கு $rate% வட்டி';
  }

  @override
  String get loanNoInterest => 'வட்டி இல்லை';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'அடுத்தது: $date';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'அடுத்தது: $date. பில்லில் உள்ள தொகை $amount.';
  }

  @override
  String get loanChart => 'லோன் பாக்கி';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'இப்போது $amount, $month மாதத்துக்குப் பிறகு எதுவும் இல்லை';
  }

  @override
  String get loanChartNow => 'இப்போது உள்ளபடி';

  @override
  String get loanChartExtra => 'கூடுதலாகக் கட்டினால்';

  @override
  String get loanFinish => 'முடிந்தது';

  @override
  String loanFinishTitle(String name) {
    return '“$name” முடிந்துவிட்டதா?';
  }

  @override
  String get loanFinishBody =>
      'இது உங்கள் லோன் பட்டியலின் கடைசிக்குப் போகும். எதுவும் பாக்கி இல்லை என்று உங்கள் வங்கி சொன்ன பிறகு இதைச் செய்யுங்கள்.';

  @override
  String loanFinishBill(String name) {
    return 'இந்த பில் இனி புதிய மாதங்களுக்கு நகலெடுக்கப்படாது: $name.';
  }

  @override
  String get loanFinishGo => 'லோன் முடிந்தது';

  @override
  String loanFinished(String name) {
    return 'லோன் முடிந்தது: $name';
  }

  @override
  String get loanReopen => 'இன்னும் முடியவில்லை';

  @override
  String get loanNothingLeftBody =>
      'உங்கள் வங்கியும் இதையே சொன்னால், இந்த லோனை முடிந்ததாகக் குறியுங்கள்.';

  @override
  String get loanRemove => 'லோனை அகற்று';

  @override
  String loanRemoved(String name) {
    return 'அகற்றப்பட்டது: $name. இதன் பில்லும் செலவுகளும் அப்படியே இருக்கும்.';
  }

  @override
  String get loanBillEndTitle => 'லோனுடன் பில்லையும் முடிக்கலாமா?';

  @override
  String loanBillEndNone(String name, String month) {
    return '“$name” பில்லுக்குக் கடைசி பேமெண்ட் இன்னும் குறிக்கவில்லை. இந்தக் கணக்குப்படி அது $month மாதம்.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” பில்லின் கடைசி பேமெண்ட் $now என்று உள்ளது. இந்தக் கணக்குப்படி அது $month மாதம்.';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month என்று மாற்று';
  }

  @override
  String loanBillEndSet(String month) {
    return 'கடைசி பேமெண்ட்: $month';
  }

  @override
  String get loanNoBillTitle => 'இந்த லோனுக்கு எந்த பில்லும் இல்லை';

  @override
  String get loanNoBillBody =>
      'அதனால் உங்கள் EMI-கள் இங்கே லோனைக் குறைக்காது. கூடுதல் பேமெண்ட்களும் திருத்தங்களும் மட்டுமே குறைக்கும்.';

  @override
  String get loanChooseBill => 'பில்லைத் தேர்ந்தெடு';

  @override
  String get loanWhatIf => 'கூடுதலாகக் கட்டினால் என்ன ஆகும்?';

  @override
  String get loanOnce => 'ஒருமுறை, இப்போது';

  @override
  String get loanMonthly => 'ஒவ்வொரு மாதமும்';

  @override
  String get loanExtraAmount => 'கூடுதல் தொகை';

  @override
  String get loanSooner => 'அதே EMI';

  @override
  String get loanSmaller => 'அதே முடிவு மாதம்';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count மாதங்கள் முன்பே முடியும்',
      one: '1 மாதம் முன்பே முடியும்',
      zero: 'முடியும் மாதம் மாறாது',
    );
    return '$_temp0, $month வாக்கில்';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'அப்போதும் $month வாக்கில்தான் முடியும்';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'வட்டி சுமார் $amount குறையும்';
  }

  @override
  String get loanSavedNoInterest => 'வட்டி குறையாது';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI சுமார் $amount ஆகக் குறையும்';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI ஒவ்வொரு மாதமும் கொஞ்சம் குறையும், முதலில் சுமார் $amount ஆகும்';
  }

  @override
  String get loanAllPaid => 'இதில் முழு லோனும் முடிந்துவிடும்';

  @override
  String get loanWhatIfHint =>
      'கணக்கிட்டுப் பார்க்க மட்டுமே. எதுவும் சேமிக்கப்படாது.';

  @override
  String get loanWhatIfBank =>
      'முதலில் உங்கள் வங்கியிடம் கேளுங்கள்: சில வங்கிகள் கட்டணம் வாங்கும், சில வங்கிகள் EMI மாறாமல் இருக்குமா, முடியும் மாதம் மாறாமல் இருக்குமா என்பதைத் தாங்களே முடிவு செய்யும்.';

  @override
  String get loanExtra => 'கூடுதலாகக் கட்டியது';

  @override
  String get loanExtraBody =>
      'இது ஒருமுறை மட்டும் “லோன்கள்” வகையில் செலவாகச் சேமிக்கப்படும், லோன் பாக்கியையும் குறைக்கும்.';

  @override
  String get loanExtraSaved => 'கூடுதல் பேமெண்ட் சேமிக்கப்பட்டது';

  @override
  String loanOwedAfter(String amount) {
    return 'இதற்குப் பிறகு லோன் பாக்கி: சுமார் $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'இந்தக் கணக்குப்படி உள்ள பாக்கி $amount. இது அதை விட அதிகம்.';
  }

  @override
  String get loanCorrect => 'லோன் பாக்கியைத் திருத்து';

  @override
  String get loanCorrectBody =>
      'உங்கள் வங்கியின் ஸ்டேட்மெண்ட்டிலோ ஆப்பிலோ உள்ள தொகையை உள்ளிடுங்கள்.';

  @override
  String get loanCorrected => 'லோன் பாக்கி திருத்தப்பட்டது';

  @override
  String get loanBalance => 'லோன் பாக்கி';

  @override
  String get loanAsOf => 'எந்தத் தேதியில் உள்ள பாக்கி';

  @override
  String get loanAsOfHint => 'இந்த நாள் வரை உள்ள எல்லா EMI-களும் கட்டிய பிறகு.';

  @override
  String get loanAsOfOld =>
      'இந்த நாள் வரை உள்ள எல்லா EMI-களும் கட்டிய பிறகு. அதற்குப் பிறகு வருபவை, Spendlight-இல் அவற்றின் பில்களைக் கட்டியதாகக் குறிக்கும்போது கணக்கில் சேரும்.';

  @override
  String get loanRate => 'ஆண்டு வட்டி விகிதம்';

  @override
  String get loanRateHint => 'நோ-காஸ்ட் EMI என்றால் 0';

  @override
  String loanRateInvalid(String example) {
    return 'வட்டி விகிதத்தை உள்ளிடுங்கள், உதாரணமாக $example';
  }

  @override
  String get loanRateChanged =>
      'உங்கள் வங்கி வட்டி விகிதத்தை மாற்றிவிட்டதா? அப்படியானால் இப்போது உள்ள பாக்கியையும் உள்ளிடுங்கள், அப்போதுதான் முந்தைய மாதங்களுக்குப் பழைய விகிதமே இருக்கும்.';

  @override
  String get loanOriginal => 'முதலில் வாங்கிய லோன்';

  @override
  String get notNeeded => 'கட்டாயம் இல்லை';

  @override
  String get loanBill => 'EMI-க்கான பில்';

  @override
  String get loanBillNew => 'புதிய பில் உருவாக்கு';

  @override
  String get loanBillNone => 'பில் இல்லை';

  @override
  String get loanBillHint =>
      'ஒவ்வொரு மாதமும் இதைக் கட்டியதாகக் குறியுங்கள், லோன் தானாகவே குறையும்.';

  @override
  String loanBillLater(String month) {
    return 'இதற்குப் புதிய பில் உருவாக்க, முதலில் $month மாதத்தைத் தயார் செய்யுங்கள்.';
  }

  @override
  String get loanBillMissing =>
      'இந்த லோனை எந்த பில்லில் கட்டுகிறீர்கள் என்று தேர்ந்தெடுங்கள்.';

  @override
  String loanBillTwin(String name) {
    return 'உங்களிடம் ஏற்கனவே இந்த பில் உள்ளது: $name. அது இந்த லோனுக்கானது என்றால், மேலே அதைத் தேர்ந்தெடுங்கள், இல்லாவிட்டால் EMI இரண்டு முறை கணக்கில் சேரும்.';
  }

  @override
  String get loanBillTaken =>
      'இந்த பில் ஏற்கனவே வேறு லோனுக்கு உள்ளது. வேறொன்றைத் தேர்ந்தெடுங்கள்.';

  @override
  String get loanDueDay => 'மாதந்தோறும் EMI தேதி';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, சுமார் $month வரை. வட்டி சுமார் $amount.';
  }

  @override
  String loanPaidSince(String date) {
    return '$date முதல் கட்டியவை';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: லோனில் குறைந்தது $amount, வட்டி $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: வட்டி $interest, கட்டியது அதை விடக் குறைவு';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: முழுத் தொகையும் லோனில் குறைந்தது';
  }

  @override
  String loanOfBill(String name) {
    return 'எந்த லோனுக்கு: $name';
  }

  @override
  String get loanForBill => 'இந்த லோன் எப்போது முடியும் என்று பார்';

  @override
  String get billPaysLoan =>
      'இது லோனுக்கான பில், அதனால் ஒவ்வொரு மாதமும் வரும்.';

  @override
  String get noLastPayment => 'முடிவுத் தேதி இல்லை';

  @override
  String endedEven(String month) {
    return '$month மாதம் மாறியுள்ளது, இப்போது அதில் மீதம் எதுவும் இல்லை';
  }

  @override
  String carryNothing(String month) {
    return '$month மாதத்துக்கு எதுவும் கொண்டு வர வேண்டாம்';
  }

  @override
  String get choiceSaved => 'உங்கள் தேர்வு சேமிக்கப்பட்டது';

  @override
  String get salaryStatusSaved => 'சம்பள நிலை சேமிக்கப்பட்டது';

  @override
  String markedUnpaid(String name) {
    return 'மீண்டும் பாக்கி: $name';
  }

  @override
  String get extraPayments =>
      'நீளமான மாதத்தில் இவையும் வருகின்றன, அதனால் இவையும் சேர்க்கப்படும்:';

  @override
  String monthStartWait(String date) {
    return 'முன்பு செய்த மாற்றத்தால் இந்த மாதம் ஏற்கனவே நீளமாக உள்ளது. தொடங்கும் நாளை மீண்டும் மாற்றக்கூடிய தேதி: $date.';
  }

  @override
  String get monthStartLaterDays =>
      'இந்த மாதத்தின் புதிய முடிவுக்குப் பிறகு வரும் நாட்களில் ஏற்கனவே ஏதோ சேமிக்கப்பட்டுள்ளது, அதனால் தொடங்கும் நாளை இப்போது மாற்ற முடியாது.';

  @override
  String get next => 'அடுத்து';

  @override
  String get back => 'பின்செல்';

  @override
  String get skip => 'தவிர்';

  @override
  String get done => 'முடிந்தது';

  @override
  String get lockTitle => 'மீண்டும் வரவேற்கிறோம்';

  @override
  String get lockNote =>
      'இந்த ஃபோனில் எப்போதும் என்க்ரிப்ட் செய்யப்பட்டிருக்கும்';

  @override
  String get enterPin => 'உங்கள் PIN-ஐ உள்ளிடுங்கள்';

  @override
  String get useBiometrics => 'கைரேகை அல்லது முகத்தைப் பயன்படுத்து';

  @override
  String get forgotPin => 'PIN மறந்துவிட்டதா?';

  @override
  String get pinWrong => 'தவறான PIN';

  @override
  String get unlockReason => 'Spendlight-ஐ அன்லாக் செய்';

  @override
  String get lockBrokenTitle => 'உங்கள் PIN-ஐ ரீசெட் செய்ய வேண்டும்';

  @override
  String get lockBroken =>
      'உங்கள் PIN-ஐ ஃபோனால் படிக்க முடியவில்லை. புதிய PIN வைக்க, ஃபோனின் சொந்த ஸ்கிரீன் லாக்கைப் பயன்படுத்துங்கள். உங்கள் டேட்டா பத்திரமாக இருக்கிறது.';

  @override
  String get useScreenLock => 'ஃபோனின் ஸ்கிரீன் லாக்கைப் பயன்படுத்து';

  @override
  String get resetReason =>
      'இது உங்கள் ஃபோன் என்று உறுதிப்படுத்திவிட்டு, புதிய PIN-ஐத் தேர்ந்தெடுங்கள்';

  @override
  String get noScreenLockTitle => 'PIN-ஐ ரீசெட் செய்ய முடியாது';

  @override
  String get noScreenLockBody =>
      'இந்த ஃபோனில் ஸ்கிரீன் லாக் இல்லை, அதனால் இது உங்களுடையது என்று காட்ட வேறு வழி இல்லை. தொடர்ந்து முயற்சி செய்யலாம், அல்லது எல்லாவற்றையும் அழித்துவிட்டுப் புதிதாகத் தொடங்கலாம்.';

  @override
  String choosePin(int digits) {
    return '$digits இலக்க PIN-ஐத் தேர்ந்தெடுங்கள்';
  }

  @override
  String get repeatPin => 'அதை மீண்டும் ஒருமுறை உள்ளிடுங்கள்';

  @override
  String get pinsDiffer =>
      'இரண்டு PIN-களும் வேறு வேறாக இருந்தன. மீண்டும் தேர்ந்தெடுங்கள்.';

  @override
  String get pinEasy =>
      'அந்த PIN-ஐ எளிதில் கண்டுபிடித்துவிடலாம். வேறொன்றைத் தேர்ந்தெடுங்கள்.';

  @override
  String get appLock => 'ஆப் லாக்';

  @override
  String get lockOff => 'ஆஃப்';

  @override
  String get lockOn => 'ஆன்';

  @override
  String get lockIsOn => 'Spendlight-ஐத் திறக்க உங்கள் PIN தேவை';

  @override
  String get lockIsOff =>
      'இந்த ஃபோனை வைத்திருக்கும் யாரும் Spendlight-ஐத் திறக்கலாம்';

  @override
  String get lockIntro =>
      'உங்கள் பண விவரங்களைக் காட்டும் முன் PIN கேட்கும். லாக் இருந்தாலும் இல்லாவிட்டாலும், உங்கள் டேட்டா எப்போதும் என்க்ரிப்ட் செய்யப்பட்டிருக்கும்.';

  @override
  String get setPin => 'PIN வை';

  @override
  String get changePin => 'PIN-ஐ மாற்று';

  @override
  String get turnOffLock => 'ஆப் லாக்கை ஆஃப் செய்';

  @override
  String get forgottenNote =>
      'PIN மறந்துவிட்டால், இந்த ஃபோனின் சொந்த ஸ்கிரீன் லாக் மூலம் அதை ரீசெட் செய்யலாம்.';

  @override
  String get noScreenLockNote =>
      'இந்த ஃபோனில் ஸ்கிரீன் லாக் இல்லை. PIN மறந்துவிட்டால், உள்ளே செல்ல ஒரே வழி எல்லாவற்றையும் அழிப்பதுதான்.';

  @override
  String get biometricsToo => 'உங்கள் கைரேகை அல்லது முகத்தாலும் திறக்கலாம்.';

  @override
  String get biometricsHint => 'PIN-ஐயும் எப்போதும் பயன்படுத்தலாம்';

  @override
  String get lockAfter => 'ஆப்பை விட்டு வெளியேறிய பிறகு லாக் ஆவது';

  @override
  String get lockNow => 'உடனே';

  @override
  String get lockMinute => '1 நிமிடம்';

  @override
  String get lockFive => '5 நிமிடங்கள்';

  @override
  String get confirmTitle => 'தொடர, உங்கள் PIN-ஐ உள்ளிடுங்கள்';

  @override
  String get hideAmounts => 'தொகைகளை மறை';

  @override
  String get hideAmountsHint => 'தொகைகளுக்குப் பதிலாகப் புள்ளிகளைக் காட்டும்';

  @override
  String get categories => 'வகைகள்';

  @override
  String get addCategory => 'வகை சேர்';

  @override
  String get editCategory => 'வகையைத் திருத்து';

  @override
  String get need => 'தேவை';

  @override
  String get want => 'விருப்பம்';

  @override
  String get icon => 'ஐகான்';

  @override
  String get archive => 'காப்பகத்தில் வை';

  @override
  String get unarchive => 'மீண்டும் பயன்படுத்து';

  @override
  String get archived => 'காப்பகத்தில் உள்ளவை';

  @override
  String get archivedNote =>
      'காப்பகத்தில் உள்ள வகைகளின் பழைய செலவுகள் அப்படியே இருக்கும், ஆனால் புதிய செலவுகளுக்கு இந்த வகைகள் காட்டப்படாது.';

  @override
  String get categoriesHint => 'செலவு சேர்க்கும்போது இந்த வரிசையில் தெரியும்.';

  @override
  String get lastCategory =>
      'குறைந்தது ஒரு வகையாவது பயன்பாட்டில் இருக்க வேண்டும்.';

  @override
  String get moveUp => 'மேலே நகர்த்து';

  @override
  String get moveDown => 'கீழே நகர்த்து';

  @override
  String get deleteCategory => 'வகையை நீக்கு';

  @override
  String deleteNamed(String name) {
    return '“$name” நீக்கலாமா?';
  }

  @override
  String get erase => 'எல்லாவற்றையும் நீக்கு';

  @override
  String get eraseHint => 'இந்த ஃபோனில் உள்ள எல்லா டேட்டாவையும் அழிக்கும்';

  @override
  String get eraseBody =>
      'இது எல்லாத் தொகைகளையும், செலவுகளையும், அமைப்புகளையும், உங்கள் PIN-ஐயும் இந்த ஃபோனிலிருந்து அழித்துவிடும். அழித்ததைத் திரும்பக் கொண்டுவர முடியாது.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'எவை அப்படியே இருக்கும்';

  @override
  String get eraseFailed =>
      'எல்லாவற்றையும் நீக்க முடியவில்லை. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get welcomeTitle => 'எவ்வளவு மீதம் என்று அறியுங்கள்';

  @override
  String get welcomeBody => 'உங்கள் சம்பளம், பில்கள், இலக்குகள் ஒரே இடத்தில்';

  @override
  String get welcomeNote => 'விளம்பரம் இல்லை, கண்காணிப்பு இல்லை';

  @override
  String get setupSalaryTitle => 'மாதம் கைக்கு எவ்வளவு சம்பளம் வருகிறது?';

  @override
  String get setupSalaryBody => 'தோராயமாகச் சொன்னாலும் போதும்.';

  @override
  String get setupBillsTitle => 'மாதந்தோறும் எதற்கெல்லாம் பணம் கட்டுகிறீர்கள்?';

  @override
  String get setupBillsBody =>
      'உங்களுக்குப் பொருந்துபவற்றைத் தட்டி, தொகையை உள்ளிடுங்கள்.';

  @override
  String get setupStart => 'தொடங்கு';

  @override
  String get notNow => 'இப்போது வேண்டாம்';

  @override
  String get billRent => 'வாடகை';

  @override
  String get billHomeLoan => 'வீட்டு லோன் EMI';

  @override
  String get billElectricity => 'மின்சாரம்';

  @override
  String get billWater => 'தண்ணீர்';

  @override
  String get billInternet => 'இன்டர்நெட்';

  @override
  String get billPhone => 'ஃபோன்';

  @override
  String get billInsurance => 'இன்சூரன்ஸ்';

  @override
  String get billSchool => 'ஸ்கூல் ஃபீஸ்';

  @override
  String get billFamily => 'குடும்பத்துக்கு உதவி';

  @override
  String get billLoan => 'லோன் அல்லது EMI';

  @override
  String get billSubscriptions => 'சப்ஸ்கிரிப்ஷன்கள்';

  @override
  String get billHelp => 'வீட்டு வேலை உதவி';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'இன்னும் $count முறை முயற்சி செய்யலாம், பிறகு சிறிது நேரம் காத்திருக்க வேண்டும்',
      one: 'இன்னும் 1 முறை முயற்சி செய்யலாம், பிறகு சிறிது நேரம் காத்திருக்க வேண்டும்',
      zero: 'முயற்சிகள் முடிந்தன, சிறிது நேரம் காத்திருக்க வேண்டும்',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'பல முறை முயற்சி செய்துவிட்டீர்கள். காத்திருங்கள்: $time.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$total இலக்கங்களில் $typed உள்ளிடப்பட்டது';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செலவுகள் இதில் உள்ளன. அவற்றை இந்த வகைக்கு மாற்று:',
      one: '1 செலவு இதில் உள்ளது. அதை இந்த வகைக்கு மாற்று:',
      zero: 'எந்தச் செலவும் இதில் இல்லை. மாற்ற வேண்டிய வகை:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'உறுதிப்படுத்த $word என்று டைப் செய்யுங்கள்';
  }

  @override
  String setupStep(int step, int total) {
    return 'படி $step / $total';
  }

  @override
  String leftSoFar(String amount) {
    return 'இதுவரை செலவுக்கு மீதம் $amount';
  }

  @override
  String get setupLeft => 'இதுவரை செலவுக்கு மீதம்';

  @override
  String get setupOver => 'உங்கள் சம்பளத்தை விட அதிகம்';

  @override
  String setupBillAmount(String name) {
    return 'தொகை: $name';
  }

  @override
  String get categoryCash => 'ரொக்கம்';

  @override
  String get categoryCardBill => 'கார்டு பில்';

  @override
  String get notSorted => 'வகைப்படுத்தாதவை';

  @override
  String get moneyBack => 'திரும்ப வந்த பணம்';

  @override
  String get moneyBackHint =>
      'ரீஃபண்ட் வந்தாலோ, நண்பர் தன் பங்கைத் தந்தாலோ இதைப் பயன்படுத்துங்கள். இது உங்கள் செலவைக் குறைக்கும், வருமானமாக ஒருபோதும் கணக்கிடப்படாது.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'இந்தச் செலவுக்கு $amount வரை மட்டுமே திரும்ப வர முடியும்.';
  }

  @override
  String cameBack(String amount) {
    return '$amount திரும்ப வந்தது';
  }

  @override
  String get expenseTooSmall =>
      'இந்தச் செலவுக்கு இதை விட அதிகமாக ஏற்கனவே திரும்ப வந்துள்ளது.';

  @override
  String get deletedWithBack =>
      'செலவும் அதற்குத் திரும்ப வந்த பணமும் நீக்கப்பட்டன';

  @override
  String get cardTitle => 'எவ்வளவு பதிவு செய்திருக்கிறீர்கள்?';

  @override
  String get cardBody =>
      'வாங்கியபோதே பதிவு செய்தவை ஏற்கனவே கணக்கில் உள்ளன. மீதி மட்டும் சேர்க்கப்படும்.';

  @override
  String get cardLogged => 'ஏற்கனவே பதிவு செய்தது';

  @override
  String get cardNothing =>
      'சேர்க்க எதுவும் இல்லை, எல்லாம் ஏற்கனவே பதிவாகியுள்ளது';

  @override
  String cashSaved(String amount) {
    return '$amount ரொக்கம் சேமிக்கப்பட்டது. அதை வைத்து வாங்குவதைத் தனியாகப் பதிவு செய்ய வேண்டாம்.';
  }

  @override
  String get balanceTitle => 'இப்போது உங்களிடம் எவ்வளவு இருக்கிறது?';

  @override
  String get balanceBody =>
      'வங்கிக் கணக்கிலும் கையிலும் உள்ள பணத்தைக் கூட்டுங்கள், சேமிப்பைச் சேர்க்க வேண்டாம். “ரொக்கம்” வகையில் பதிவு செய்த பணத்தை விட்டுவிடுங்கள். கார்டுகளில் கட்ட வேண்டியதைக் கழித்துவிடுங்கள், ஆனால் கார்டு பில் இங்கே உங்கள் பில்களில் இருந்தால் கழிக்க வேண்டாம்.';

  @override
  String get balanceSalary => 'என் சம்பளம் வந்துவிட்டது';

  @override
  String get balanceBills => 'இவற்றில் எதையாவது கட்டிவிட்டீர்களா?';

  @override
  String get balanceInHand => 'உங்களிடம் உள்ள பணம்';

  @override
  String balanceMissing(String amount) {
    return '$amount குறைகிறது. நீங்கள் பதிவு செய்யாத செலவாக இது கணக்கிடப்படும்.';
  }

  @override
  String balanceExtra(String amount) {
    return 'எதிர்பார்த்ததை விட $amount அதிகம். இது வருமானமாக அல்ல, திருத்தமாகச் சேர்க்கப்படும்.';
  }

  @override
  String get balanceExact => 'கணக்கு சரியாகப் பொருந்துகிறது.';

  @override
  String get balanceSaved => 'இருப்பு சரிபார்க்கப்பட்டது';

  @override
  String get balanceRemove => 'இருப்பு சரிபார்ப்பை அகற்று';

  @override
  String get balanceRemoved => 'இருப்பு சரிபார்ப்பு அகற்றப்பட்டது';

  @override
  String get balanceDecideFirst =>
      'முதலில் இதை முடிவு செய்யுங்கள், ஏனென்றால் இதுவும் உங்களிடம் உள்ள பணத்தில் சேரும்.';

  @override
  String get balanceOffer => 'சில பதிவுகள் விட்டுப்போனதா?';

  @override
  String get balanceOfferBody =>
      'இப்போது உங்களிடம் உள்ளதை உள்ளிடுங்கள், மீதியை ஆப் கணக்கிட்டுவிடும்.';

  @override
  String get dismiss => 'இப்போது வேண்டாம்';

  @override
  String get checkBalance => 'உங்களிடம் உள்ள பணத்துடன் சரிபார்';

  @override
  String get lineUntracked => 'நீங்கள் பதிவு செய்யாத செலவு';

  @override
  String get lineAdjustment => 'இருப்பு சரிபார்ப்பில் வந்த திருத்தம்';

  @override
  String paidWhenTitle(String name) {
    return '“$name” எப்போது கட்டினீர்கள்?';
  }

  @override
  String paidWhenBody(String date) {
    return 'உங்கள் இருப்பைச் சரிபார்த்த தேதி: $date. அதற்கு முன்பே கட்டியிருந்தால், பணம் ஏற்கனவே கணக்கில் சேர்ந்துவிட்டது.';
  }

  @override
  String get paidBefore => 'சரிபார்ப்புக்கு முன்';

  @override
  String get paidAfter => 'அதற்குப் பிறகு';

  @override
  String get files => 'பேக்கப் மற்றும் ஃபைல்கள்';

  @override
  String get filesHint => 'சேமி, மீட்டெடு, இம்போர்ட், எக்ஸ்போர்ட்';

  @override
  String get fileSaved => 'ஃபைல் சேமிக்கப்பட்டது';

  @override
  String get fileFailed => 'இது நடக்கவில்லை. எதுவும் மாறவில்லை.';

  @override
  String get backupFile => 'பேக்கப் ஃபைல்';

  @override
  String get backupFileBody =>
      'இதில் எல்லாமே இருக்கும், நீங்கள் தேர்ந்தெடுக்கும் பாஸ்வேர்டால் என்க்ரிப்ட் செய்யப்படும். இதை எங்கே வேண்டுமானாலும் வைத்திருக்கலாம்.';

  @override
  String get backupSave => 'பேக்கப் ஃபைலைச் சேமி';

  @override
  String get backupOpen => 'ஃபைலைச் சரிபார் அல்லது மீட்டெடு';

  @override
  String get backupRestore => 'பேக்கப்பை மீட்டெடு';

  @override
  String get backupSaved =>
      'பேக்கப் சேமிக்கப்பட்டது. அது திறக்கிறதா என்று உறுதிசெய்ய, “ஃபைலைச் சரிபார் அல்லது மீட்டெடு” என்பதைப் பயன்படுத்துங்கள்.';

  @override
  String get backupPasswordBody =>
      'இந்த ஃபைலுக்கு ஒரு பாஸ்வேர்டைத் தேர்ந்தெடுங்கள். அதை யாராலும் மீட்டுத் தர முடியாது, அதனால் பாஸ்வேர்டு இல்லாவிட்டால் பேக்கப்பை இழந்துவிடுவீர்கள்.';

  @override
  String get password => 'பாஸ்வேர்டு';

  @override
  String get passwordHint =>
      'ஒன்றுக்கொன்று தொடர்பில்லாத பல சொற்கள் நன்றாக இருக்கும்';

  @override
  String get passwordRepeat => 'பாஸ்வேர்டு மீண்டும் ஒருமுறை';

  @override
  String get passwordDiffers => 'இரண்டு பாஸ்வேர்டுகளும் வேறு வேறாக உள்ளன';

  @override
  String get passwordShow => 'பாஸ்வேர்டைக் காட்டு';

  @override
  String get passwordHide => 'பாஸ்வேர்டை மறை';

  @override
  String get encrypting => 'என்க்ரிப்ட் ஆகிறது…';

  @override
  String get opening => 'திறக்கிறது…';

  @override
  String get restore => 'மீட்டெடு';

  @override
  String get restorePick => 'ஃபைலைத் தேர்ந்தெடு';

  @override
  String get restorePickOther => 'வேறு ஃபைலைத் தேர்ந்தெடு';

  @override
  String get restorePickBody =>
      'Spendlight உருவாக்கிய பேக்கப் ஃபைலைத் தேர்ந்தெடுங்கள். எதுவும் மாறும் முன், அதில் என்ன இருக்கிறது என்று பார்க்கலாம்.';

  @override
  String get restoreLookFirst =>
      'எதுவும் மாறும் முன், அதில் என்ன இருக்கிறது என்று பார்க்கலாம்.';

  @override
  String get restoreStepFile => 'பேக்கப் ஃபைல்';

  @override
  String get restoreStepPassword => 'அதன் பாஸ்வேர்டு';

  @override
  String get restoreStepLook => 'அதில் என்ன இருக்கிறது என்று பார்';

  @override
  String get restoreOpen => 'திற';

  @override
  String get restoreWrongPassword =>
      'அந்த பாஸ்வேர்டால் இந்த ஃபைலைத் திறக்க முடியவில்லை. பாஸ்வேர்டு சரிதான் என்று உறுதியாகத் தெரிந்தால், ஃபைல் சேதமடைந்துள்ளது.';

  @override
  String get restoreNewer =>
      'இந்த பேக்கப் Spendlight-இன் புதிய வெர்ஷனில் எடுக்கப்பட்டது. முதலில் ஆப்பை அப்டேட் செய்யுங்கள்.';

  @override
  String get restoreNotOurs => 'இது முழுமையான Spendlight பேக்கப் இல்லை.';

  @override
  String get restoreFailed =>
      'பேக்கப்பை மீட்டெடுக்க முடியவில்லை. எதுவும் மாறவில்லை.';

  @override
  String get restoreFound => 'இந்த பேக்கப்பில்';

  @override
  String get restoreHere => 'இப்போது இந்த ஃபோனில்';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count லோன்கள்',
      one: '1 லோன்',
      zero: '$count லோன்கள்',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'கொடுக்கல் வாங்கலில் $count பேர்',
      one: 'கொடுக்கல் வாங்கலில் 1 நபர்',
      zero: 'கொடுக்கல் வாங்கலில் $count பேர்',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count விசேஷங்கள்',
      one: '1 விசேஷம்',
      zero: '$count விசேஷங்கள்',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'மீட்டெடுத்தால், இந்த ஃபோனில் உள்ளதற்குப் பதிலாக பேக்கப்பில் உள்ளது வந்துவிடும். 30 நாட்களுக்குள் இதைச் செயல்தவிர்க்கலாம்.';

  @override
  String get restoreDone => 'பேக்கப் மீட்டெடுக்கப்பட்டது';

  @override
  String get restoreUndo => 'மீட்டெடுத்ததைச் செயல்தவிர்';

  @override
  String get restoreUndoBody =>
      'இது முன்பு இந்த ஃபோனில் இருந்ததைத் திரும்பக் கொண்டுவரும். மீட்டெடுத்த பிறகு சேர்த்த அனைத்தையும் இழந்துவிடுவீர்கள்.';

  @override
  String get restoreUndone => 'மீட்டெடுத்தது செயல்தவிர்க்கப்பட்டது';

  @override
  String get csv => 'ஸ்ப்ரெட்ஷீட் ஃபைல் (CSV)';

  @override
  String get csvBody =>
      'மற்ற புரோகிராம்களில் பயன்படுத்த. இதில் உங்கள் மாதங்கள், பில்கள், பதிவுகள், இலக்குகள், லோன்கள், விசேஷங்கள், கொடுத்த கடன், வாங்கிய கடன் எல்லாம் இருக்கும். ஆனால் வரம்புகள், தீம்கள், நீங்கள் பயன்படுத்தாத வகைகள் இருக்காது.';

  @override
  String get csvExport => 'CSV-ஆக எக்ஸ்போர்ட் செய்';

  @override
  String get csvImport => 'CSV ஃபைலை இம்போர்ட் செய்';

  @override
  String get csvWarning =>
      'இந்த ஃபைல் என்க்ரிப்ட் செய்யப்படவில்லை. இது யாரிடம் கிடைத்தாலும் அவர்களால் படிக்க முடியும்.';

  @override
  String get importPickBody =>
      'Spendlight, வங்கி அல்லது வேறு ஆப்பிலிருந்து எக்ஸ்போர்ட் செய்த ஃபைலைத் தேர்ந்தெடுங்கள்.';

  @override
  String get importStepFile => 'ஃபைல்';

  @override
  String get importStepColumns => 'அதன் நெடுவரிசைகளுக்கு என்ன அர்த்தம்';

  @override
  String get importStepCheck => 'சரிபார்த்து, பிறகு இம்போர்ட் செய்';

  @override
  String get importNew => 'இம்போர்ட் ஆகுபவை';

  @override
  String get importHere => 'ஏற்கனவே இங்கே உள்ளவை';

  @override
  String get importBad => 'படிக்க முடியாதவை';

  @override
  String get importFirst => 'முதல் சில பதிவுகள்';

  @override
  String get importNow => 'இம்போர்ட் செய்';

  @override
  String get importOwn =>
      'இந்த ஃபைல் Spendlight-இலிருந்து எக்ஸ்போர்ட் செய்யப்பட்டது. ஏற்கனவே இங்கே உள்ளவை அப்படியே இருக்கும்.';

  @override
  String get importColumns => 'இந்த நெடுவரிசைகளுக்கு என்ன அர்த்தம்?';

  @override
  String get importNone => 'இந்த ஃபைலில் இல்லை';

  @override
  String get importDate => 'தேதி';

  @override
  String get importOrder => 'தேதிகள் எழுதப்பட்ட விதம்';

  @override
  String get importDayFirst => 'நாள், மாதம், ஆண்டு';

  @override
  String get importMonthFirst => 'மாதம், நாள், ஆண்டு';

  @override
  String get importYearFirst => 'ஆண்டு, மாதம், நாள்';

  @override
  String get importSpent => 'நீங்கள் செலவு செய்த பணம்';

  @override
  String get importNegative => 'மைனஸில் உள்ளது';

  @override
  String get importPositive => 'பிளஸில் உள்ளது';

  @override
  String get importAll => 'இந்த ஃபைலில் உள்ள எல்லாம்';

  @override
  String get importDecimal => 'தொகைகள் எழுதப்பட்ட விதம்';

  @override
  String get importHeader => 'முதல் வரிசையில் நெடுவரிசைகளின் பெயர்கள் உள்ளன';

  @override
  String get importNeeds =>
      'தொடர, தேதி மற்றும் தொகை உள்ள நெடுவரிசைகளைத் தேர்ந்தெடுங்கள்.';

  @override
  String get importUnreadable => 'இந்த ஃபைலை CSV ஃபைலாகப் படிக்க முடியவில்லை.';

  @override
  String get importTooLarge => 'இந்த ஃபைல் மிகவும் பெரியது.';

  @override
  String get importBrokenOff =>
      'இம்போர்ட் பாதியில் நின்றுவிட்டது, எதுவும் சேர்க்கப்படவில்லை. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get importOtherMonths =>
      'இந்த ஃபைலில் மாதங்கள் வேறு நாளில் தொடங்குகின்றன. முதலில் அதே தொடக்க நாளை வையுங்கள், அல்லது அதற்குப் பதிலாக பேக்கப் ஃபைலை மீட்டெடுங்கள்.';

  @override
  String restoreSaved(String date) {
    return 'சேமித்தது: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months மாதங்கள்',
      one: '1 மாதம்',
      zero: '$months மாதங்கள்',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries செலவுகள்',
      one: '1 செலவு',
      zero: '$entries செலவுகள்',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'நெடுவரிசை $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return 'இம்போர்ட் ஆகுபவை $valid, ஏற்கனவே உள்ளவை $duplicates, படிக்க முடியாதவை $rejected';
  }

  @override
  String importBadDate(int line) {
    return 'வரி $line: தேதியைப் படிக்க முடியவில்லை';
  }

  @override
  String importBadAmount(int line) {
    return 'வரி $line: தொகையைப் படிக்க முடியவில்லை';
  }

  @override
  String importNoAmount(int line) {
    return 'வரி $line: இந்த நெடுவரிசையில் தொகை இல்லை';
  }

  @override
  String importMoreRejected(int count) {
    return 'இன்னும் $count';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவுகளை இம்போர்ட் செய்',
      one: '1 பதிவை இம்போர்ட் செய்',
      zero: 'இம்போர்ட் செய்ய எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவுகள் இம்போர்ட் ஆயின',
      one: '1 பதிவு இம்போர்ட் ஆனது',
      zero: 'எந்தப் பதிவும் இம்போர்ட் ஆகவில்லை',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return 'சேர்த்தவை $added, ஏற்கனவே இருந்தவை $skipped';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'இந்த ஃபைலில் உள்ள கரன்சி $currency, இங்கே பயன்படுத்தும் கரன்சி வேறு.';
  }

  @override
  String importBadLine(int line) {
    return 'இந்த ஃபைலின் $line-ஆம் வரியைப் படிக்க முடியவில்லை. எதுவும் இம்போர்ட் ஆகவில்லை.';
  }

  @override
  String balanceBillsBefore(String month) {
    return '$month மாத பில்களில் இவற்றைக் கட்டிவிட்டீர்களா?';
  }

  @override
  String get balanceFinished =>
      'இந்த மாதம் முடிந்துவிட்டது, அதனால் இதன் இருப்பை இனி சரிபார்க்க முடியாது.';

  @override
  String get salaryWhenTitle => 'உங்கள் சம்பளம் எப்போது வந்தது?';

  @override
  String salaryWhenBody(String date) {
    return 'உங்கள் இருப்பைச் சரிபார்த்த தேதி: $date. அப்போதே பணம் வந்திருந்தால், அது ஏற்கனவே கணக்கில் சேர்ந்துவிட்டது.';
  }

  @override
  String get arrivedBefore => 'சரிபார்ப்புக்கு முன்';

  @override
  String get arrivedAfter => 'அதற்குப் பிறகு';

  @override
  String get spentWhenTitle =>
      'இருப்பைச் சரிபார்க்கும் முன்பே இதைச் செலவு செய்தீர்களா?';

  @override
  String get spentWhenBody =>
      'நீங்கள் சரிபார்த்தபோது பணம் குறைந்தது. இது அதில் ஒரு பகுதி என்றால், ஏற்கனவே கணக்கில் உள்ளது.';

  @override
  String get gaveWhenTitle =>
      'இருப்பைச் சரிபார்க்கும் முன்பே இந்தப் பணத்தைக் கொடுத்தீர்களா?';

  @override
  String get movedWhenTitle =>
      'இருப்பைச் சரிபார்க்கும் முன்பே இந்தப் பணத்தை மாற்றினீர்களா?';

  @override
  String get cameWhenTitle =>
      'இருப்பைச் சரிபார்க்கும் முன்பே இந்தப் பணம் வந்ததா?';

  @override
  String get cameWhenBody =>
      'நீங்கள் சரிபார்த்தபோது எதிர்பார்த்ததை விட அதிகமாக இருந்தது. இது அதில் ஒரு பகுதி என்றால், ஏற்கனவே கணக்கில் உள்ளது.';

  @override
  String get spentBefore => 'ஆம், முன்பே';

  @override
  String get spentAfter => 'இல்லை, பிறகு';

  @override
  String get cardBillHint =>
      'வாங்கும்போது பதிவு செய்யாததை மட்டும் உள்ளிடுங்கள். பதிவு செய்தவை ஏற்கனவே கணக்கில் உள்ளன.';

  @override
  String get undoFailed => 'அதைச் செயல்தவிர்க்க முடியவில்லை.';

  @override
  String get goalNeed => 'தேவை';

  @override
  String get goalWant => 'விருப்பம்';

  @override
  String get goalGift => 'பரிசு';

  @override
  String get goalTrip => 'பயணம்';

  @override
  String get goalEmergency => 'அவசர நிதி';

  @override
  String get goalYearly => 'ஆண்டுச் செலவு';

  @override
  String get goalFinished => 'முடிந்தது';

  @override
  String get goalPaused => 'நிறுத்தி வைத்தது';

  @override
  String get goalReached => 'முழுவதும் சேர்ந்துவிட்டது';

  @override
  String get goalReachedHow =>
      'இதைச் செலவு செய்யும்போது “இலக்கிலிருந்து கட்டு” என்பதைத் தேர்ந்தெடுங்கள்.';

  @override
  String get goalNoPlan => 'தேதியோ மாதத் தொகையோ இன்னும் இல்லை';

  @override
  String goalNoMoney(String amount) {
    return 'மாதம் $amount தேவை, ஆனால் இதற்கு இன்னும் பணம் திட்டமிடவில்லை';
  }

  @override
  String goalReadyIn(String month) {
    return '$month மாதம் தயாராகும்';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$month மாதம் தயாராகும், ஆனால் உங்களுக்குத் தேவைப்படும் தேதி $date';
  }

  @override
  String goalTooLateShort(String month) {
    return '$month மாதம் தயாராகும், தாமதம்';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$total-இல் $amount';
  }

  @override
  String goalShare(String amount) {
    return 'இந்த மாதம் $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'இந்த மாதம் $amount, ஆனால் $needed தேவை';
  }

  @override
  String get goalAdd => 'இலக்கு சேர்';

  @override
  String get goalEdit => 'இலக்கைத் திருத்து';

  @override
  String get moveTop => 'முதலிடத்துக்கு நகர்த்து';

  @override
  String get moveBottom => 'கடைசிக்கு நகர்த்து';

  @override
  String get goalsReordered => 'வரிசை மாற்றப்பட்டது';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முடிந்த இலக்குகள்',
      one: '1 முடிந்த இலக்கு',
      zero: '$count முடிந்த இலக்குகள்',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'மாதத் தொகை இந்த இலக்குடன் தீர்ந்துவிடுகிறது: $name';
  }

  @override
  String get goalsEmpty => 'எதற்காகச் சேமிக்கிறீர்கள்?';

  @override
  String get goalsEmptyBody =>
      'ஒரு பயணம், ஒரு பரிசு, ஒரு அவசரத் தேவை. மிக முக்கியமான இலக்கை முதலில் வையுங்கள், மாதத் தொகை அதே வரிசையில் பிரித்துக் கொடுக்கப்படும்.';

  @override
  String goalsLeaves(String amount, String month) {
    return '$month மாதம் செலவுக்கு மீதம் $amount';
  }

  @override
  String goalsAllSet(String amount) {
    return 'இந்த மாதம் ஒதுக்கியது $amount';
  }

  @override
  String get goalThisMonth => 'இந்த மாதம்';

  @override
  String get goalThisMonthDone => 'ஒதுக்கியது';

  @override
  String goalNeedsNow(String amount) {
    return 'தேவை $amount';
  }

  @override
  String get goalsTitle => 'இலக்குகள்';

  @override
  String get goalsAmountNone =>
      'மாதந்தோறும் இலக்குகளுக்கு எவ்வளவு என்று தேர்ந்தெடுங்கள்.';

  @override
  String get goalsAmountChoose => 'தொகையைத் தேர்ந்தெடு';

  @override
  String get goalsAmountTitle => 'மாதந்தோறும் இலக்குகளுக்கு';

  @override
  String get goalsAmountBody =>
      'இது ஒரு திட்டம் மட்டுமே. ஒதுக்கி வைத்ததாக நீங்கள் சொன்னால்தான் பணம் ஒதுக்கியதாகக் கணக்கிடப்படும்.';

  @override
  String get goalsAmountLabel => 'மாதத் தொகை';

  @override
  String get paceGentle => 'மெதுவாக';

  @override
  String get paceSteady => 'சீராக';

  @override
  String get paceStrong => 'வேகமாக';

  @override
  String get paceNote => 'பில்கள் போக மீதமுள்ளதில் 10%, 20% அல்லது 35%.';

  @override
  String setAsideAmount(String amount) {
    return '$amount ஒதுக்கி வை';
  }

  @override
  String get setAsideTitle => 'இலக்குகளுக்கு ஒதுக்கி வை';

  @override
  String goalsWaiting(String amount) {
    return 'இலக்குகளுக்கு $amount ஒதுக்கி வையுங்கள்';
  }

  @override
  String get occasionsTitle => 'பண்டிகைகள், விசேஷங்கள்';

  @override
  String get occasionAdd => 'விசேஷம் சேர்';

  @override
  String get occasionEdit => 'விசேஷத்தைத் திருத்து';

  @override
  String get occasionsEmpty => 'பண்டிகை அல்லது கல்யாணத்துக்குத் திட்டமிடுங்கள்';

  @override
  String get occasionsEmptyBody =>
      'ஒரே பட்ஜெட், அதற்கென்று தனிச் செலவுப் பட்டியல்.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முடிந்த விசேஷங்கள்',
      one: '1 முடிந்த விசேஷம்',
      zero: '$count முடிந்த விசேஷங்கள்',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'இந்த விசேஷம் இப்போது இங்கே இல்லை.';

  @override
  String get occasionDiwali => 'தீபாவளி';

  @override
  String get occasionEid => 'ஈத் பெருநாள்';

  @override
  String get occasionChristmas => 'கிறிஸ்துமஸ்';

  @override
  String get occasionDurgaPuja => 'துர்கா பூஜை';

  @override
  String get occasionOnam => 'ஓணம்';

  @override
  String get occasionPongal => 'பொங்கல்';

  @override
  String get occasionWedding => 'கல்யாணம்';

  @override
  String get occasionHousewarming => 'கிரகப்பிரவேசம்';

  @override
  String get occasionBirthday => 'பிறந்தநாள்';

  @override
  String get occasionTrip => 'பயணம்';

  @override
  String get occasionOther => 'வேறு ஏதாவது';

  @override
  String get occasionWhat => 'என்ன விசேஷம்?';

  @override
  String get occasionBudget => 'பட்ஜெட்';

  @override
  String get occasionBudgetHidden =>
      'தொகைகள் மறைக்கப்பட்டிருக்கும்போது, போன முறை வைத்த பட்ஜெட் இங்கே வராது.';

  @override
  String get occasionStart => 'முதல் நாள்';

  @override
  String get occasionStartMissing => 'தொடங்கும் நாளைத் தேர்ந்தெடுங்கள்.';

  @override
  String get occasionEnd => 'கடைசி நாள்';

  @override
  String get occasionCostsPick => 'தொடக்கத்துக்கான திட்டச் செலவுகள்';

  @override
  String get occasionCostsPickHint =>
      'வேண்டாததைத் தட்டினால் அது சேராது. உங்களுடையவற்றையும் தொகைகளையும் பிறகு சேர்க்கலாம்.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'போன முறை திட்டமிட்டபடியே $count திட்டச் செலவுகள் வரும்.',
      one: 'போன முறை திட்டமிட்டபடியே 1 திட்டச் செலவு வரும்.',
      zero: 'போன முறையிலிருந்து எந்தத் திட்டச் செலவும் வராது.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'பெயரை மாற்றாமல் வைத்தால், உண்மையில் கட்டிய தொகையையும் பக்கத்தில் பார்க்கலாம்.';

  @override
  String get occasionDateMoves =>
      'பல பண்டிகைகள் ஒவ்வொரு ஆண்டும் வேறு நாளில் வரும், அதனால் தேதியைச் சரிபாருங்கள்.';

  @override
  String get occasionOnlyGroups =>
      'இது உங்கள் செலவுகளை ஒன்றாகத் தொகுக்க மட்டுமே. இந்த மாத மீதத்தை ஒருபோதும் மாற்றாது.';

  @override
  String get costClothes => 'துணிமணி';

  @override
  String get costSweets => 'இனிப்பு, பலகாரம்';

  @override
  String get costGifts => 'பரிசுகள்';

  @override
  String get costLights => 'விளக்குகள், அலங்காரம்';

  @override
  String get costDecorations => 'அலங்காரம்';

  @override
  String get costFlowers => 'பூக்கள்';

  @override
  String get costPujaItems => 'பூஜைப் பொருட்கள்';

  @override
  String get costCrackers => 'பட்டாசு';

  @override
  String get costCleaning => 'சுத்தம் செய்தல், பெயிண்டிங்';

  @override
  String get costHelpers => 'வீட்டு வேலை செய்பவர்களுக்குப் பரிசு';

  @override
  String get costTravel => 'பயணம்';

  @override
  String get costFeast => 'விருந்துச் சாப்பாடு';

  @override
  String get costEidi => 'ஈதி, பெருநாள் பணம்';

  @override
  String get costCharity => 'தானம்';

  @override
  String get costTree => 'கிறிஸ்துமஸ் மரம், அலங்காரம்';

  @override
  String get costCake => 'கேக்';

  @override
  String get costPandal => 'பூஜை நன்கொடை';

  @override
  String get costEatingOut => 'வெளியே சாப்பாடு';

  @override
  String get costPotAndRice => 'பானை, அரிசி, கரும்பு';

  @override
  String get costHall => 'மண்டபம்';

  @override
  String get costCatering => 'சாப்பாடு, கேட்டரிங்';

  @override
  String get costJewellery => 'நகைகள்';

  @override
  String get costPhotos => 'ஃபோட்டோ, வீடியோ';

  @override
  String get costInvitations => 'அழைப்பிதழ்கள்';

  @override
  String get costPriest => 'புரோகிதர், சடங்குகள்';

  @override
  String get costMusic => 'இசை';

  @override
  String get costMakeUp => 'மேக்கப், மெஹந்தி';

  @override
  String get costGuestStay => 'விருந்தினர் தங்குமிடம், பயணம்';

  @override
  String get costReturnGifts => 'ரிட்டர்ன் கிஃப்ட்';

  @override
  String get costFurniture => 'புது வீட்டுக்கான பொருட்கள்';

  @override
  String get costTickets => 'டிக்கெட்';

  @override
  String get costStay => 'ஹோட்டல் அல்லது தங்குமிடம்';

  @override
  String get costLocalTravel => 'உள்ளூர் பயணம்';

  @override
  String get costSights => 'சுற்றிப் பார்க்க';

  @override
  String get costSouvenirs => 'ஷாப்பிங், நினைவுப் பொருட்கள்';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்னும் $count நாட்கள்',
      one: 'நாளை',
      zero: 'இன்று',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return '$count நாட்களில் $day-ஆம் நாள்';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்களுக்கு முன் முடிந்தது',
      one: 'நேற்று முடிந்தது',
      zero: 'இன்று முடிந்தது',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'இதுவரை செலவு';

  @override
  String get occasionSpentAll => 'மொத்தச் செலவு';

  @override
  String occasionOfBudget(String amount) {
    return '$amount பட்ஜெட்டில்';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'திட்டமிட்ட $amount-இல்';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$total-இல் $amount செலவு';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount செலவு';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'மீதி திட்டமிட்டபடி செலவானால், பட்ஜெட்டில் $amount மிச்சமாகும்.';
  }

  @override
  String get occasionWillFit =>
      'மீதி திட்டமிட்டபடி செலவானால், பட்ஜெட்டுக்குச் சரியாக இருக்கும்.';

  @override
  String occasionWillOver(String amount) {
    return 'மீதி திட்டமிட்டபடி செலவானால், பட்ஜெட்டை விட $amount அதிகமாகும்.';
  }

  @override
  String occasionSpare(String amount) {
    return 'பட்ஜெட்டில் இன்னும் $amount மீதம்';
  }

  @override
  String occasionIsOver(String amount) {
    return 'பட்ஜெட்டை விட $amount அதிகம்';
  }

  @override
  String occasionUnder(String amount) {
    return 'பட்ஜெட்டை விட $amount குறைவு';
  }

  @override
  String get occasionExact => 'பட்ஜெட்டுக்குச் சரியாக உள்ளது';

  @override
  String get occasionPlanned => 'மொத்தம் திட்டமிட்டது';

  @override
  String get occasionStillOpen => 'இன்னும் பாக்கி';

  @override
  String get occasionElsewhere => 'மற்ற செலவுகள்';

  @override
  String get occasionElsewhereHint =>
      'மேலே உள்ள எந்தத் திட்டச் செலவுக்கும் அல்ல';

  @override
  String get occasionCosts => 'திட்டச் செலவுகள்';

  @override
  String get occasionCostAdd => 'திட்டச் செலவு சேர்';

  @override
  String get occasionCostNew => 'புதிய திட்டச் செலவு';

  @override
  String get occasionCostEdit => 'திட்டச் செலவைத் திருத்து';

  @override
  String get occasionCostsNone =>
      'துணிமணி, சாப்பாடு போல என்னென்ன தேவை என்று பட்டியலிடுங்கள். தொகைகளைப் பிறகு சேர்க்கலாம்.';

  @override
  String occasionCostSettle(String name) {
    return '$name: இனி கட்ட எதுவும் இல்லை';
  }

  @override
  String occasionCostSpend(String name) {
    return 'செலவு சேர்: $name';
  }

  @override
  String get occasionCostPlan => 'திட்டமிட்டது';

  @override
  String get occasionCostNoAmount => 'இன்னும் தொகை இல்லை';

  @override
  String occasionCostOpen(String amount) {
    return 'இன்னும் $amount பாக்கி';
  }

  @override
  String occasionCostOver(String amount) {
    return 'திட்டமிட்டதை விட $amount அதிகம்';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'திட்டமிட்டதை விட $amount குறைவு';
  }

  @override
  String get occasionCostExact => 'திட்டமிட்டபடியே';

  @override
  String get occasionCostPaid => 'கட்டியது';

  @override
  String get occasionCostNothing => 'எதுவும் கட்டவில்லை';

  @override
  String occasionCostLast(String amount) {
    return 'போன முறை $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'போன முறை இதற்குக் கட்டியது $amount.';
  }

  @override
  String get occasionCostUseLast => 'அதே அளவு திட்டமிடு';

  @override
  String occasionCostSoFar(String amount) {
    return 'இதுவரை கட்டியது: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: முடிந்தது';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: மீண்டும் பாக்கி';
  }

  @override
  String occasionCostDeleted(String name) {
    return 'அகற்றப்பட்டது: $name. இதற்குக் கட்டியது இங்கே தொடர்ந்து கணக்கில் இருக்கும்.';
  }

  @override
  String occasionCostRemoved(String name) {
    return 'அகற்றப்பட்டது: $name';
  }

  @override
  String get occasionExpenses => 'செலவுகள்';

  @override
  String get occasionExpensesNone => 'இன்னும் செலவுகள் இல்லை';

  @override
  String get occasionExpensesNoneBody =>
      'இங்கிருந்து சேர்ப்பவை இங்கே பட்டியலாகத் தெரியும், அவற்றின் திட்டச் செலவிலும் கணக்கில் சேரும்.';

  @override
  String get occasionPick => 'முந்தைய செலவுகளைத் தேர்ந்தெடு';

  @override
  String get occasionPickTitle => 'செலவுகளைத் தேர்ந்தெடு';

  @override
  String get occasionPickFor => 'அவை எதற்கான செலவு?';

  @override
  String get occasionPickHint => 'குறிப்புகள், வகைகள், தொகைகளைத் தேடலாம்.';

  @override
  String get occasionPickNone =>
      'எல்லாச் செலவுகளும் ஏற்கனவே ஒரு விசேஷத்தில் உள்ளன, அல்லது இன்னும் செலவுகளே இல்லை.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செலவுகளைச் சேர்',
      one: '1 செலவைச் சேர்',
      zero: 'செலவுகளைத் தேர்ந்தெடு',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செலவுகள் சேர்க்கப்பட்டன',
      one: '1 செலவு சேர்க்கப்பட்டது',
      zero: 'எந்தச் செலவும் சேர்க்கவில்லை',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'முழு விசேஷத்துக்கும்';

  @override
  String get occasionSaving => 'இதற்கான சேமிப்பு';

  @override
  String get occasionSave => 'இதற்காகச் சேமி';

  @override
  String get occasionSaveBody =>
      'ஒரு இலக்கில் மாதந்தோறும் கொஞ்சம் சேரும், அதிலிருந்து இந்தச் செலவுகளைக் கட்டலாம்.';

  @override
  String get occasionGoalNew => 'புதிய இலக்கு உருவாக்கு';

  @override
  String get occasionGoalNone => 'இலக்கு இல்லை';

  @override
  String get occasionGoalChange => 'வேறு இலக்கைத் தேர்ந்தெடு';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$name” விசேஷத்துக்காக இனி சேமிக்கும் இலக்கு: $goal';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'இதற்காக இனி எந்த இலக்கும் சேமிக்காது: $name';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” இலக்கில் இன்னும் $amount உள்ளது. அதை என்ன செய்வது என்று அந்த இலக்கின் பக்கத்தில் முடிவு செய்யலாம்.';
  }

  @override
  String occasionOver(String name) {
    return '“$name” முடிந்துவிட்டதா?';
  }

  @override
  String get occasionOverBody =>
      'மொத்தம் எவ்வளவு செலவானது என்று பார்க்க, இதை முடியுங்கள்.';

  @override
  String get occasionFinish => 'இந்த விசேஷத்தை முடி';

  @override
  String get occasionFinishShort => 'முடி';

  @override
  String occasionFinishTitle(String name) {
    return 'விசேஷத்தை முடி: $name';
  }

  @override
  String get occasionFinishBody =>
      'இது பார்ப்பதற்காக இங்கேயே இருக்கும், அடுத்ததைத் திட்டமிடவும் உதவும்.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count திட்டச் செலவுகள் இன்னும் முடியவில்லை.',
      one: '1 திட்டச் செலவு இன்னும் முடியவில்லை.',
      zero: 'எல்லாத் திட்டச் செலவுகளும் முடிந்துவிட்டன.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'அதிகம் செலவானவை';

  @override
  String occasionDone(String name) {
    return '$name: முடிந்தது';
  }

  @override
  String get occasionReopen => 'மீண்டும் திற';

  @override
  String occasionReopened(String name) {
    return '$name: மீண்டும் திறக்கப்பட்டது';
  }

  @override
  String get occasionNext => 'அடுத்ததைத் திட்டமிடு';

  @override
  String get occasionDelete => 'இந்த விசேஷத்தை அகற்று';

  @override
  String occasionDeleted(String name) {
    return 'அகற்றப்பட்டது: $name. இதன் செலவுகள் அப்படியே இருக்கும்.';
  }

  @override
  String occasionForOne(String name) {
    return '“$name” செலவா?';
  }

  @override
  String get occasionForAny => 'ஏதாவது விசேஷத்துக்கா?';

  @override
  String occasionFor(String name) {
    return 'விசேஷம்: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'விசேஷம்: $name, $cost';
  }

  @override
  String get occasionAsk => 'இது எதற்கு?';

  @override
  String get occasionNotFor => 'விசேஷத்துக்கு அல்ல';

  @override
  String get goalCover => 'இதை ஒரு இலக்கிலிருந்து ஈடுகட்டு';

  @override
  String get goalTarget => 'உங்களுக்கு எவ்வளவு தேவை?';

  @override
  String get goalOpening => 'ஏற்கனவே சேமித்தது (இருந்தால்)';

  @override
  String get goalPace => 'எப்படிச் சேமிக்க விரும்புகிறீர்கள்?';

  @override
  String get goalByDate => 'ஒரு தேதிக்குள்';

  @override
  String get goalDate => 'தயாராக வேண்டிய தேதி';

  @override
  String get goalByMonth => 'ஒவ்வொரு மாதமும்';

  @override
  String get goalLater => 'பிறகு';

  @override
  String get goalMonthly => 'மாதத் தொகை';

  @override
  String get goalRepeat => 'மீண்டும் வருமா';

  @override
  String everyMonths(int count) {
    return '$count மாதங்களுக்கு ஒருமுறை';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'அதாவது மாதம் $amount, $month மாதம் தயாராகும்.';
  }

  @override
  String get goalNoBank =>
      'Spendlight கணக்கு மட்டுமே வைக்கிறது. பணத்தை எங்கேயும் அனுப்பாது.';

  @override
  String get goalInIt => 'இப்போது இந்த இலக்கில்';

  @override
  String goalHolds(String amount) {
    return 'இப்போது இதில் $amount உள்ளது';
  }

  @override
  String get goalSoFar => 'இதுவரை ஒதுக்கியது';

  @override
  String goalOf(String amount) {
    return 'தேவை $amount';
  }

  @override
  String get goalAMonth => 'ஒரு மாதத்துக்கு';

  @override
  String get goalLess => 'மாதந்தோறும் குறைவாக';

  @override
  String get goalMore => 'மாதந்தோறும் அதிகமாக';

  @override
  String goalPaceSaved(String amount) {
    return 'இனி மாதம் $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'உங்களுக்குத் தேவைப்படும் தேதி: $date';
  }

  @override
  String goalGets(String amount) {
    return 'இந்த மாதம் இதற்குக் கிடைப்பது $amount';
  }

  @override
  String get goalPausedBody => 'இதற்குப் பணம் எதுவும் திட்டமிடவில்லை.';

  @override
  String get goalSpentOn => 'இதற்குச் செலவானது';

  @override
  String get goalKept => 'ஒரு பில்லுக்காக வைத்துள்ளது';

  @override
  String get goalNext => 'அடுத்ததைத் திட்டமிடு';

  @override
  String goalNextFor(String date) {
    return 'புதிய இலக்கு, தயாராக வேண்டிய தேதி $date';
  }

  @override
  String get goalAddMoney => 'பணம் சேர்';

  @override
  String get goalTakeOut => 'பணத்தை வெளியே எடு';

  @override
  String get goalTakeOutShort => 'வெளியே எடு';

  @override
  String get goalPause => 'இந்த இலக்கை நிறுத்தி வை';

  @override
  String get goalResume => 'இந்த இலக்கைத் தொடர்';

  @override
  String get goalEnd => 'இந்த இலக்கை முடி';

  @override
  String goalEnded(String name) {
    return '$name: முடிந்தது';
  }

  @override
  String get goalHistory => 'வரலாறு';

  @override
  String get goalChartNow => 'இப்போது';

  @override
  String get goalSetAside => 'ஒதுக்கியது';

  @override
  String takeOutAmount(String amount) {
    return '$amount வெளியே எடு';
  }

  @override
  String saveAmount(String amount) {
    return '$amount சேமி';
  }

  @override
  String get goalTakenOut => 'வெளியே எடுத்தது';

  @override
  String get goalPurchase => 'வாங்கியது';

  @override
  String get goalMoveSpent =>
      'இந்தப் பணம் இப்போது இலக்கில் இல்லை, அல்லது ஒரு பில்லுக்காக வைக்கப்பட்டுள்ளது. அதனால் இந்த வரி இருக்க வேண்டும்.';

  @override
  String get goalMoveRemoved => 'வரலாற்றிலிருந்து அகற்றப்பட்டது';

  @override
  String get goalMoneyFreed => 'பணம் இந்த மாதத்துக்குத் திரும்பிவிட்டது';

  @override
  String get goalMoneyAdded => 'ஒதுக்கி வைக்கப்பட்டது';

  @override
  String goalFree(String amount) {
    return 'மீதமுள்ள $amount வெளியே எடு';
  }

  @override
  String get goalNotEnough => 'இலக்கில் அவ்வளவு பணம் இல்லை.';

  @override
  String get goalFrom => 'எதிலிருந்து எடுக்க';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'இதற்குப் பிறகு செலவுக்கு மீதம்: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return 'இந்த $amount எங்கே போக வேண்டும்?';
  }

  @override
  String get goalEndMonth => 'இந்த மாதத்துக்கே திரும்ப';

  @override
  String goalEndOther(String name) {
    return 'இந்த இலக்குக்கு: $name';
  }

  @override
  String get goalEndKeep => 'சேமிப்பாகவே வைத்திரு';

  @override
  String get needs => 'தேவைகள்';

  @override
  String get wants => 'விருப்பங்கள்';

  @override
  String get savings => 'சேமிப்பு';

  @override
  String budgetTitle(String month) {
    return '$month மாத வரம்புகள்';
  }

  @override
  String get budgetChange => 'வரம்புகளை மாற்று';

  @override
  String get budgetSet => 'வரம்புகளை வை';

  @override
  String get budgetCategory => 'ஒரு வகைக்கு வரம்பு வை';

  @override
  String get budgetBody =>
      'வரம்புகள் ஒரு வழிகாட்டி மட்டுமே. அவை “திட்டம்” பக்கத்தில் தெரியும், செலவுக்கு மீதம் உள்ளதை ஒருபோதும் மாற்றாது.';

  @override
  String get budgetFromMine => 'போன மாதத்திலிருந்து';

  @override
  String get budgetNoLimits => 'வரம்புகள் இல்லை';

  @override
  String budgetNeedsLow(String amount) {
    return 'தேவைகளுக்கான உங்கள் பில்கள் மட்டுமே $amount, இது இந்த வரம்பை விட அதிகம்.';
  }

  @override
  String get budgetSavingsNote =>
      'சேமிப்பு என்பது மாதந்தோறும் இலக்குகளுக்கு வைக்கும் அதே தொகைதான்.';

  @override
  String get budgetLimit => 'மாத வரம்பு';

  @override
  String get budgetRemove => 'இந்த வரம்பை அகற்று';

  @override
  String percentOfPay(int percent) {
    return 'உங்கள் சம்பளத்தில் $percent%';
  }

  @override
  String get payFrom => 'எதிலிருந்து கட்ட';

  @override
  String get payFromMonth => 'இந்த மாதப் பணம்';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'இலக்கிலிருந்து $goal வரும். மீதி $rest இந்த மாதத்திலிருந்து வரும்.';
  }

  @override
  String get goalPaysOnce =>
      'இந்த மாதத்துக்கு மட்டும். நகலெடுத்த பில்களுக்கான பணம் மீண்டும் மாதத்திலிருந்தே வரும்.';

  @override
  String fromGoal(String amount) {
    return 'இலக்கிலிருந்து $amount';
  }

  @override
  String paidFromGoals(String amount) {
    return 'இலக்குகளிலிருந்து மேலும் $amount கட்டப்பட்டது. அது ஒதுக்கி வைத்தபோதே கணக்கில் சேர்ந்துவிட்டது.';
  }

  @override
  String leftToGoal(String name) {
    return 'இந்த இலக்கில் சேர்: $name';
  }

  @override
  String get incomeFor => 'இது எங்கே போக வேண்டும்?';

  @override
  String get incomeForMonth => 'இந்த மாதத்துக்கு';

  @override
  String balanceWithGoals(String amount) {
    return 'இலக்குகளுக்காக என்னிடம் உள்ள $amount இதில் சேர்ந்துள்ளது';
  }

  @override
  String get everyYear => 'ஒவ்வொரு ஆண்டும்';

  @override
  String get everyTwoYears => '2 ஆண்டுகளுக்கு ஒருமுறை';

  @override
  String goalNeedsMonthly(String amount) {
    return 'மாதம் $amount தேவை';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'அதாவது மாதம் $amount. சேமித்த பிறகு, மாதந்தோறும் இலக்குகளுக்கு எவ்வளவு என்று தேர்ந்தெடுங்கள், அப்போது இது எப்போது தயாராகும் என்று தெரியும்.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'அதாவது மாதம் $amount, ஆனால் இதற்கு மேலே உள்ள இலக்குகளே மாதத் தொகை முழுவதையும் எடுத்துக்கொள்கின்றன.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'அதாவது மாதம் $amount. இலக்குகளுக்கு இப்போது நீங்கள் வைத்துள்ள தொகைப்படி, இது $month மாதம் தயாராகும்.';
  }

  @override
  String get goalsNoSalary =>
      'இலக்குகள் இந்த மாதச் சம்பளத்துக்காகக் காத்திருக்கின்றன. அது சேர்க்கப்படவில்லை, அல்லது தாமதம் என்று குறிக்கப்பட்டுள்ளது.';

  @override
  String get goalsNothingLeft =>
      'இந்த மாதம் பில்களுக்கே எல்லாம் போய்விடுகிறது, அதனால் இலக்குகளுக்கு எதுவும் மீதமில்லை.';

  @override
  String goalsLittleLeft(String amount) {
    return 'பில்கள் போக, இந்த மாதம் இலக்குகளுக்கு $amount மட்டுமே மீதம்.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, இன்னும் கட்ட வேண்டும்';
  }

  @override
  String get goalGone => 'இந்த இலக்கு இப்போது இங்கே இல்லை.';

  @override
  String get goalNextBody =>
      'இந்த இலக்கு முடிந்து, அடுத்த முறைக்குப் புதியது தொடங்கும்.';

  @override
  String goalNextBodyDate(String date) {
    return 'இந்த இலக்கு முடிந்து, புதியது தொடங்கும். அதன் தேதி: $date.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'இதில் மீதமுள்ள $amount புதியதற்குப் போகும்.';
  }

  @override
  String get goalNextGo => 'தொடங்கு';

  @override
  String get goalNextDone => 'அடுத்தது தொடங்கிவிட்டது';

  @override
  String get paceNeeded => 'உங்கள் இலக்குகளுக்குத் தேவையான அளவு';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount “$goal” இலக்குக்கே திரும்பும், ஏனென்றால் இதற்கான பணம் அதிலிருந்துதான் வந்தது. செலவுக்கு மீதம் மாறாது.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount “$goal” இலக்குக்கே திரும்பும், ஏனென்றால் முதலில் பணம் அதிலிருந்துதான் வந்தது. மீதி மட்டுமே இந்த மாதச் செலவைக் குறைக்கும்.';
  }

  @override
  String intoGoal(String amount) {
    return 'இலக்குக்கு $amount';
  }

  @override
  String get debtLent => 'கொடுத்த கடன்';

  @override
  String get debtGotBack => 'திரும்ப வந்தது';

  @override
  String get debtBorrowed => 'வாங்கிய கடன்';

  @override
  String get debtPaidBack => 'திருப்பிக் கொடுத்தது';

  @override
  String get debtFromBefore => 'முன்பே இருந்தது';

  @override
  String get debtToGetBack => 'உங்களுக்கு வர வேண்டியது';

  @override
  String get debtToPayBack => 'நீங்கள் தர வேண்டியது';

  @override
  String debtGetBackAmount(String amount) {
    return 'உங்களுக்கு வர வேண்டியது $amount';
  }

  @override
  String debtOweAmount(String amount) {
    return 'நீங்கள் தர வேண்டியது $amount';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பேர்',
      one: '1 நபர்',
      zero: '$count பேர்',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return '$name: உங்களுக்கு வர வேண்டியது';
  }

  @override
  String debtYouOwe(String name) {
    return '$name: நீங்கள் தர வேண்டியது';
  }

  @override
  String get debtAllSettled => 'பாக்கி எதுவும் இல்லை';

  @override
  String get debtSettled => 'கணக்கு முடிந்தவர்கள்';

  @override
  String get debtEmptyTitle => 'கொடுத்ததும் இல்லை, வாங்கியதும் இல்லை';

  @override
  String get debtEmptyBody =>
      'நண்பருக்குக் கொடுத்த கடனையும், நண்பரிடம் வாங்கிய கடனையும் குறித்து வையுங்கள். பெயரை டைப் செய்தால் போதும். Spendlight உங்கள் காண்டாக்ட்களை ஒருபோதும் பார்க்காது.';

  @override
  String get debtRule =>
      'நீங்கள் கொடுக்கும் கடன், செலவுக்கு மீதம் உள்ளதிலிருந்து கழிக்கப்படும், ஆனால் அது செலவு அல்ல. திரும்ப வந்ததும் அது மறுபடியும் மீதத்தில் சேரும்.';

  @override
  String get debtRuleBorrowed =>
      'நீங்கள் வாங்கும் கடன், செலவுக்கு மீதம் உள்ளதில் சேர்க்கப்படும், ஆனால் அது வருமானம் அல்ல. திருப்பிக் கொடுக்கும்போது அது மறுபடியும் கழிக்கப்படும்.';

  @override
  String get debtPersonGone => 'இவர் இப்போது உங்கள் பட்டியலில் இல்லை.';

  @override
  String debtAllBack(String amount) {
    return '$amount முழுவதும் திரும்ப வந்தது';
  }

  @override
  String debtAllPaid(String amount) {
    return '$amount முழுவதும் திருப்பிக் கொடுத்தாகிவிட்டது';
  }

  @override
  String debtSettledWith(String name) {
    return 'கணக்கு முடிந்தது: $name';
  }

  @override
  String get debtCopy => 'மெசேஜை நகலெடு';

  @override
  String get debtCopied =>
      'நகலெடுக்கப்பட்டது. எந்தச் சாட்டிலும் பேஸ்ட் செய்யலாம்.';

  @override
  String debtMessage(String amount) {
    return 'நீங்கள் எனக்குத் தர வேண்டியது $amount';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'நீங்கள் எனக்குத் தர வேண்டியது $amount. எதற்கு: $reason';
  }

  @override
  String get debtRename => 'பெயரை மாற்று';

  @override
  String get debtRemovePerson => 'பட்டியலிலிருந்து அகற்று';

  @override
  String debtPersonRemoved(String name) {
    return 'பட்டியலிலிருந்து அகற்றப்பட்டது: $name';
  }

  @override
  String debtNotSettled(String name) {
    return 'மீண்டும் பாக்கி உள்ளது, அதனால் “$name” என்ற பெயர் பட்டியலிலேயே இருக்கும்.';
  }

  @override
  String get debtNameTaken => 'இந்தப் பெயரில் ஏற்கனவே வேறொருவர் இருக்கிறார்';

  @override
  String get debtNameHelper =>
      'டைப் செய்தால் போதும். உங்கள் காண்டாக்ட்கள் ஒருபோதும் படிக்கப்படாது.';

  @override
  String get debtNote => 'எதற்கு?';

  @override
  String get debtWhat => 'என்ன நடந்தது';

  @override
  String get debtBefore => 'முன்பே இருந்தது';

  @override
  String get debtBeforeHint =>
      'இந்தப் பாக்கி முன்பே இருந்தது, அதனால் இந்த மாத மீதம் மாறாது.';

  @override
  String debtLentHint(String amount) {
    return 'இது திரும்ப வரும் வரை, செலவுக்கு மீதம் $amount குறையும். இது செலவு அல்ல.';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'செலவுக்கு மீதம் $amount கூடும். இது முன்பே உங்கள் பணம்தான், அதனால் வருமானம் அல்ல.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'நீங்கள் திருப்பிக் கொடுக்கும் வரை, செலவுக்கு மீதம் $amount கூடும். இது வருமானம் அல்ல.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'செலவுக்கு மீதம் $amount குறையும். இது சிறிது காலம் மட்டுமே உங்களிடம் இருந்த பணம், அதனால் செலவு அல்ல.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return 'இதன் பிறகு உங்களுக்கு வர வேண்டியது: $name, $amount.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'இதன் பிறகு நீங்கள் தர வேண்டியது: $name, $amount.';
  }

  @override
  String debtThenSettled(String name) {
    return 'இதன் பிறகு பாக்கி எதுவும் இல்லை: $name.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': '$name: $amount கடன் கொடுத்தீர்கள்',
      'gotBack': '$name: $amount திரும்ப வந்தது',
      'borrowed': '$name: $amount கடன் வாங்கினீர்கள்',
      'other': '$name: $amount திருப்பிக் கொடுத்தீர்கள்',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'பில்லைப் பிரி';

  @override
  String get splitYourShare => 'உங்கள் பங்கு';

  @override
  String get splitWhole => 'முழு பில்';

  @override
  String get splitIPaid => 'நான் கட்டினேன்';

  @override
  String get splitSomeonePaid => 'நண்பர் கட்டினார்';

  @override
  String get splitWhoPaid => 'யார் கட்டியது?';

  @override
  String get splitName => 'நண்பரின் பெயர்';

  @override
  String get splitAdd => 'இந்தப் பெயரைச் சேர்';

  @override
  String splitTakeOut(String name) {
    return 'அகற்று: $name';
  }

  @override
  String get splitEqual => 'சம பங்கு';

  @override
  String get splitOwn => 'தனித்தனித் தொகை';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பேர்',
      one: '1 நபர்',
      zero: '$count பேர்',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'உங்களையும் சேர்த்து';

  @override
  String get splitFewer => 'ஒருவரைக் குறை';

  @override
  String get splitMore => 'ஒருவரைக் கூட்டு';

  @override
  String get splitYourPart => 'உங்கள் பங்கு';

  @override
  String splitLentHint(String own, String lent) {
    return 'உங்கள் பங்கு $own மட்டுமே செலவு. மீதி $lent கொடுத்த கடன், அவர்கள் திருப்பித் தந்ததும் மறுபடியும் மீதத்தில் சேரும்.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'உங்கள் பங்கு $own செலவு. கட்டியவர்: $name, இதை அவருக்கு நீங்கள் தர வேண்டும். திருப்பிக் கொடுக்கும்போது மீதம் குறையும்.';
  }

  @override
  String get splitNeedsName =>
      'உங்களுடன் பில்லைப் பிரித்துக்கொள்பவரைச் சேருங்கள்.';

  @override
  String get splitNeedsPayer => 'யார் கட்டியது என்று உள்ளிடுங்கள்.';

  @override
  String get splitTooMuch =>
      'மற்றவர்களின் பங்குகள் மிக அதிகம். பில்லில் உங்களுக்கு எதுவும் மீதமில்லை.';

  @override
  String get splitTooSmall => 'இந்த பில் பிரிக்க முடியாத அளவு சிறியது.';

  @override
  String get splitStop => 'பிரிக்க வேண்டாம்';

  @override
  String get splitOnlyLend => 'கடன் கொடுக்க அல்லது வாங்க மட்டும்';

  @override
  String splitPaidFor(String names) {
    return 'நீங்கள் இவர்களுக்காகக் கட்டியது: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'கட்டியவர்: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'உங்கள் பங்கு $own, கொடுத்த கடன் $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. கொடுத்த கடன் $amount.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. நீங்கள் தர வேண்டியது: $name, $amount.';
  }

  @override
  String get splitDeleted => 'செலவும் அதற்கான கடன் பாக்கியும் நீக்கப்பட்டன';

  @override
  String get splitDeletedPaid =>
      'செலவு நீக்கப்பட்டது. அதற்குத் திரும்ப வந்த அல்லது திருப்பிக் கொடுத்த பணம் இன்னும் “கொடுக்கல் வாங்கல்” பகுதியில் உள்ளது.';

  @override
  String get splitMoneyBack =>
      'உங்கள் சொந்தப் பங்குக்கு ரீஃபண்ட் வந்தால் இதைப் பயன்படுத்துங்கள். இது உங்கள் செலவைக் குறைக்கும். நண்பர் பணத்தைத் திருப்பித் தந்தால், இதற்குப் பதிலாக “கொடுக்கல் வாங்கல்” பகுதியில் அவர் பெயரைத் தட்டுங்கள்.';

  @override
  String incomeInGoal(String goal) {
    return 'இது ஒரு இலக்குக்காக ஒதுக்கியது: $goal. இதை மாற்றினாலோ நீக்கினாலோ இலக்கும் மாறும்.';
  }

  @override
  String get importGoalShort =>
      'இப்போது இங்கே உள்ளதுடன் சேர்த்தால், ஒரு இலக்கில் இருப்பதை விட அதிகம் கட்டியதாக ஆகும். எதுவும் இம்போர்ட் ஆகவில்லை.';

  @override
  String get goalVeryLong => 'இந்த வேகத்தில் 50 ஆண்டுகளுக்கு மேல் ஆகும்.';

  @override
  String get reminders => 'பில் நினைவூட்டல்கள்';

  @override
  String get remindersTurnOn => 'பில்களை நினைவூட்டு';

  @override
  String get remindersHint =>
      'Spendlight லாக் ஆகியிருந்தாலும் உங்கள் ஃபோன் இவற்றைக் காட்டும்.';

  @override
  String get remindersOffTitle => 'எந்த பில்லும் விட்டுப்போகாது';

  @override
  String get remindersOffBody =>
      'கட்ட வேண்டிய தேதிக்கு முந்தைய நாள், அல்லது உங்களுக்கு வசதியான நேரத்தில் நினைவூட்டல் பெறுங்கள்.';

  @override
  String get remindersBlocked =>
      'Spendlight நோட்டிஃபிகேஷன் காட்ட உங்கள் ஃபோன் அனுமதிக்கவில்லை, அதனால் நினைவூட்டல்கள் வராது.';

  @override
  String get remindersStopped =>
      'பின்னணியில் Spendlight இயங்குவதை உங்கள் ஃபோன் நிறுத்துகிறது, அதனால் நினைவூட்டல்கள் வராது.';

  @override
  String get openPhoneSettings => 'ஃபோன் அமைப்புகளைத் திற';

  @override
  String get reminderNone => 'இப்போது நினைவூட்ட எந்த பில்லும் இல்லை.';

  @override
  String reminderNext(String date, String time) {
    return 'அடுத்த நினைவூட்டல்: $date, $time அளவில்';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count பில்களுக்குக் கட்ட வேண்டிய தேதி இல்லை, அதனால் அவற்றுக்கு நினைவூட்டல் வராது',
      one: '1 பில்லுக்குக் கட்ட வேண்டிய தேதி இல்லை, அதனால் அதற்கு நினைவூட்டல் வராது',
      zero: 'எல்லா பில்களுக்கும் கட்ட வேண்டிய தேதி உள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'கட்ட வேண்டிய தேதிக்கு எத்தனை நாள் முன்பு';

  @override
  String get onTheDay => 'அதே நாளில்';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள்',
      one: '1 நாள்',
      zero: '$count நாட்கள்',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள் முன்பு',
      one: '1 நாள் முன்பு',
      zero: 'அதே நாளில்',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return '$time அளவில்';
  }

  @override
  String get remindersTimeHint =>
      'பேட்டரியைச் சேமிக்க, உங்கள் ஃபோன் இதைச் சற்றுத் தாமதமாகக் காட்டலாம்.';

  @override
  String get remindersNewMonth => 'புதிய மாதத்தைத் தயார் செய்யவும் நினைவூட்டு';

  @override
  String get remindersShow => 'நினைவூட்டலில் என்ன தெரிய வேண்டும்';

  @override
  String get remindersCount => 'எத்தனை பில்கள் என்று மட்டும்';

  @override
  String get remindersNames => 'பில்களின் பெயர்கள்';

  @override
  String get remindersAmounts => 'பெயர்களும் தொகைகளும்';

  @override
  String get remindersCountNote =>
      'Spendlight லாக் ஆகியிருக்கும்போதும் இதைக் காட்ட, பில்களின் எண்ணிக்கையையும் தேதிகளையும் உங்கள் ஃபோன் என்க்ரிப்ட் செய்யப்பட்ட டேட்டாவுக்கு வெளியே வைத்திருக்கும்.';

  @override
  String get remindersAppHides =>
      '“அமைப்புகள்” பகுதியில் “தொகைகளை மறை” ஆனில் உள்ளது, அதனால் நினைவூட்டல்களில் பெயர்கள் மட்டுமே காட்டப்படும்.';

  @override
  String get remindersNamesNote =>
      'Spendlight லாக் ஆகியிருக்கும்போதும் இதைக் காட்ட, உங்கள் ஃபோன் இதை என்க்ரிப்ட் செய்யப்பட்ட டேட்டாவுக்கு வெளியே வைத்திருக்கும். உங்கள் திரையில் மற்றவர்களும் இதைப் பார்க்கலாம்.';

  @override
  String get remindersMissing => 'நினைவூட்டல்கள் வரவில்லையா?';

  @override
  String get remindersMissingBody =>
      'சில ஃபோன்கள் பயன்படுத்தாத ஆப்களை நிறுத்திவிடும், அதனால் நினைவூட்டல்களும் நின்றுவிடும். உங்கள் ஃபோன் அமைப்புகளில், Spendlight தானாகத் தொடங்கவும் பேட்டரியைத் தடையின்றிப் பயன்படுத்தவும் அனுமதியுங்கள். நினைவூட்டல்கள் வர, இரண்டு மாதங்களுக்கு ஒருமுறையாவது Spendlight-ஐத் திறக்கவும் வேண்டும்.';

  @override
  String get reminderTest => 'சோதனை நினைவூட்டல் அனுப்பு';

  @override
  String get reminderTestTitle => 'சோதனை நினைவூட்டல்';

  @override
  String get reminderTestBody => 'பில் நினைவூட்டல்கள் உங்களுக்கு வரும்.';

  @override
  String get reminderTestSent =>
      'இப்போது Spendlight-ஐ மூடுங்கள். சோதனை நினைவூட்டல் ஓரிரு நிமிடங்களில் வரும்.';

  @override
  String get reminderHidden => 'உங்களுக்கு ஒரு நினைவூட்டல் உள்ளது';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'கட்ட வேண்டிய $count பில்கள்',
      one: 'கட்ட வேண்டிய 1 பில்',
      zero: 'கட்ட வேண்டிய பில்கள் இல்லை',
    );
    return '$_temp0: $date';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return 'கட்ட வேண்டிய $count பில்கள்: $first முதல் $last வரை';
  }

  @override
  String get reminderOpen => 'விவரங்களுக்கு Spendlight-ஐத் திறங்கள்.';

  @override
  String reminderMore(int count) {
    return 'இன்னும் $count';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count பில்கள் தானாகக் கட்டப்படும். உங்கள் கணக்கில் போதுமான பணம் வைத்திருங்கள்.',
      one: '1 பில் தானாகக் கட்டப்படும். உங்கள் கணக்கில் போதுமான பணம் வைத்திருங்கள்.',
      zero: 'தானாகக் கட்டப்படுபவை எதுவும் இல்லை.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return '$month மாதத்தைத் தயார் செய்யலாம்.';
  }

  @override
  String get reminderSetUpBody => 'போன மாத பில்களை நகலெடுங்கள்.';

  @override
  String get reminderLast =>
      'நினைவூட்டல்கள் தொடர்ந்து வர Spendlight-ஐத் திறங்கள்';

  @override
  String get reminderLastBody =>
      'வரும் மாதங்களின் பில்கள் இன்னும் திட்டமிடப்படவில்லை.';

  @override
  String get remindersOffer =>
      'பில் கட்ட வேண்டிய தேதிக்கு முன் நினைவூட்டல் வேண்டுமா?';

  @override
  String get remindersChoose => 'நினைவூட்டல்களைத் தேர்ந்தெடு';

  @override
  String get remindersNo => 'வேண்டாம், நன்றி';

  @override
  String wasDue(String date) {
    return 'கட்ட வேண்டியிருந்த தேதி: $date';
  }

  @override
  String get reminder => 'நினைவூட்டல்';

  @override
  String get reminderToPay => 'கட்ட நினைவூட்டு';

  @override
  String get reminderPaidAutomatically => 'தானாகக் கட்டப்படும்';

  @override
  String get reminderOff => 'நினைவூட்டல் இல்லை';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI, வங்கி ஆட்டோ டெபிட் ஆகியவற்றுக்கு. கணக்கில் போதுமான பணம் இருக்க, ஒரு நாளோ அதற்கு மேலோ முன்பே நினைவூட்டப்படும். கட்டியதாக நீங்களே குறியுங்கள்.';

  @override
  String get noCategory => 'வகை இல்லை';

  @override
  String get insightsHidden =>
      'உங்கள் தொகைகளுடன் சார்ட்களும் மறைக்கப்பட்டுள்ளன.';

  @override
  String get showAmounts => 'தொகைகளைக் காட்டு';

  @override
  String insightsNothing(String month) {
    return '$month மாதம் எதுவும் சேர்க்கப்படவில்லை.';
  }

  @override
  String insightsSoFar(String month) {
    return 'பில்களும் செலவும், $month மாதம் இதுவரை';
  }

  @override
  String insightsWhole(String month) {
    return 'பில்களும் செலவும், $month மாதம்';
  }

  @override
  String get insightsAsTables => 'அட்டவணையாகக் காட்டு';

  @override
  String get insightsAsCharts => 'சார்ட்டாகக் காட்டு';

  @override
  String insightsGoals(String amount) {
    return 'இலக்குகளிலிருந்து மேலும் $amount கட்டப்பட்டது, அது இதில் இல்லை.';
  }

  @override
  String get insightsUntracked => 'உங்கள் இருப்பு சரிபார்ப்பிலிருந்து';

  @override
  String get insightsNegative => 'செலவானதை விட அதிகம் திரும்ப வந்தது';

  @override
  String get paceNoUntracked => 'நீங்கள் பதிவு செய்யாத செலவும் இதில் இல்லை.';

  @override
  String get paceNoGoals => 'இலக்குகளிலிருந்து கட்டியது இதில் இல்லை.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'இதுவரை: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month மாதத்தின் முதல் $count நாட்கள்',
      one: '$month மாதத்தின் முதல் நாள்',
      zero: '$month மாதத்தின் முதல் $count நாட்கள்',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return '$month மாதத்தின் நடுவில் தொடங்கினீர்கள், அதனால் சரியாக ஒப்பிட இன்னும் எதுவும் இல்லை.';
  }

  @override
  String get insightsTrend => 'ஆறு மாதங்கள்';

  @override
  String get insightsGroups => 'தேவைகள், விருப்பங்கள், சேமிப்பு';

  @override
  String get insightsTables => 'சார்ட்களுக்குப் பதிலாக அட்டவணைகளைக் காட்டு';

  @override
  String get stateEmpty => 'எதுவும் சேமிக்கவில்லை';

  @override
  String get stateSoFar => 'இதுவரை';

  @override
  String get stateNotSetUp => 'பில்கள் சேர்க்கவில்லை';

  @override
  String statePartway(String date) {
    return '$date முதல்';
  }

  @override
  String get stateNothingLogged => 'செலவு பதிவு செய்யவில்லை';

  @override
  String openMonth(String month) {
    return '$month மாதத்தைத் திற';
  }

  @override
  String get dueDayShort => 'கட்ட வேண்டிய தேதி';

  @override
  String get trendOutline => 'வெளிக்கோடு மட்டும் உள்ளது முழுமையடையாத மாதம்.';

  @override
  String get trendGroups =>
      'வகைகள் இப்போது உள்ள அமைப்பின்படி தேவை அல்லது விருப்பமாகக் கணக்கிடப்படுகின்றன.';

  @override
  String chartMore(int count) {
    return 'இன்னும் $count';
  }

  @override
  String get yearReview => 'ஆண்டுக் கண்ணோட்டம்';

  @override
  String get yearReviewHint =>
      'முழு ஆண்டும் ஒரே பக்கத்தில், PDF-ஆகவும் சேமிக்கலாம்';

  @override
  String get yearPrevious => 'முந்தைய ஆண்டு';

  @override
  String get yearNext => 'அடுத்த ஆண்டு';

  @override
  String get yearCost => 'பில்களும் செலவும்';

  @override
  String get yearCostSoFar => 'இதுவரை பில்களும் செலவும்';

  @override
  String yearEmptyTitle(String year) {
    return '$year-க்கு இன்னும் காட்ட எதுவும் இல்லை';
  }

  @override
  String get yearEmptyBody =>
      'இந்த ஆண்டின் ஒரு மாதத்திலாவது பில்களோ செலவோ வந்ததும், அதன் மொத்தம் இங்கே தெரியும்.';

  @override
  String get yearMoneyIn => 'வந்த பணம்';

  @override
  String get yearSetAside => 'ஒதுக்கியது';

  @override
  String get yearTakenOut => 'இலக்குகளிலிருந்து திரும்ப எடுத்தது';

  @override
  String get yearLeft => 'மீதம்';

  @override
  String get yearLeftSoFar => 'இதுவரை மீதம்';

  @override
  String get yearShort => 'வந்ததை விட அதிகம் செலவானது';

  @override
  String get yearCarry =>
      'ஒரு மாதத்திலிருந்து அடுத்த மாதத்துக்குக் கொண்டு வந்தது ஒருமுறை மட்டுமே கணக்கிடப்படுகிறது.';

  @override
  String yearBroughtIn(String amount) {
    return 'வந்த பணத்தில் $amount அதற்கு முன்பிருந்த மீதம்.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'அதற்கு முன் அதிகம் செலவானதால், வந்த பணம் $amount குறைவாக உள்ளது.';
  }

  @override
  String yearUntracked(String amount) {
    return 'செலவில் $amount பதிவு செய்யப்படவில்லை. இருப்பு சரிபார்ப்புகளில் இது தெரிந்தது.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'கணக்கில் சேராத மாதங்கள்: $months. இவற்றின் பில்கள் சேர்க்கப்படவில்லை.',
      one: 'கணக்கில் சேராத மாதம்: $months. இதன் பில்கள் சேர்க்கப்படவில்லை.',
      zero: 'எல்லா மாதங்களும் கணக்கில் உள்ளன.',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'முழுமையடையாத மாதங்கள்: $months. இவற்றின் எல்லாச் செலவுகளும் பதிவு செய்யப்படவில்லை.',
      one:
          'முழுமையடையாத மாதம்: $months. இதன் எல்லாச் செலவுகளும் பதிவு செய்யப்படவில்லை.',
      zero: 'எல்லா மாதங்களும் முழுமையாக உள்ளன.',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'மாத வாரியாக';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'அதிகம் செலவான மாதம்: $month, $amount.';
  }

  @override
  String get yearCategories => 'பணம் எங்கே போனது';

  @override
  String get yearExpenses => 'மிகப் பெரிய தனிச் செலவுகள்';

  @override
  String get yearExpensesHint => 'இந்தப் பட்டியலில் பில்கள் இல்லை.';

  @override
  String yearCompared(String year) {
    return '$year உடன் ஒப்பீடு';
  }

  @override
  String yearComparedMonths(String months) {
    return 'இரண்டு ஆண்டுகளிலும் முழுமையாக உள்ள மாதங்கள் மட்டும்: $months.';
  }

  @override
  String get yearNotCompared =>
      'இன்னும் சரியாக ஒப்பிட முடியாது. இரண்டு ஆண்டுகளிலும் முழுமையாக உள்ள மூன்று மாதங்கள் தேவை.';

  @override
  String yearWas(String now, String before) {
    return '$now, முன்பு $before';
  }

  @override
  String get yearSame => 'மாற்றம் இல்லை';

  @override
  String get yearDearer => 'தொகை கூடிய பில்கள்';

  @override
  String get yearDearerHint =>
      'நிலையான தொகை உள்ள பில்கள் மட்டும். ஒவ்வொரு முறையும் மாறுபவை இதில் இல்லை.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$month மாதம் முதல் $now, முன்பு $before';
  }

  @override
  String get yearGoals => 'முழுப் பணமும் சேர்ந்த இலக்குகள்';

  @override
  String get yearTotal => 'மொத்தம்';

  @override
  String get yearPdf => 'PDF-ஆகச் சேமி';

  @override
  String get yearPdfHint =>
      'பிரிண்ட் எடுக்க அல்லது வைத்துக்கொள்ள, வெளிர் நிறங்களில்';

  @override
  String yearPdfPage(int page, int count) {
    return 'பக்கம் $page / $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'இன்னும் கட்டாத பில்கள், $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return 'இன்னும் கட்டாதது $amount';
  }

  @override
  String get chartNotLogged => 'பதிவு செய்யாதது';

  @override
  String get chartEveryday => 'அன்றாடச் செலவு';

  @override
  String get chartNoBills => 'பில்கள் இதில் இல்லை';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'முதல் $count நாட்கள்',
      one: 'முதல் நாள்',
      zero: 'முதல் $count நாட்கள்',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'எல்லா $count நாட்களும்: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$month மாதம்: $amount.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$month மாதம்: $count நாட்களில் $amount.';
  }

  @override
  String chartPlanned(String amount) {
    return 'திட்டமிட்டது $amount';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'மேலும் திட்டமிட்டது $amount';
  }

  @override
  String get chartFree => 'மீதம்';

  @override
  String get remindersOnBlocked => 'ஆன், ஆனால் உங்கள் ஃபோன் தடுக்கிறது';

  @override
  String get homeWidget => 'விட்ஜெட்டுகள்';

  @override
  String get homeWidgetAmountsOn => 'தொகைகளைக் காட்டுகிறது';

  @override
  String get homeWidgetAmountsOff => 'தொகைகள் மறைக்கப்பட்டுள்ளன';

  @override
  String get homeWidgetLater => 'Spendlight-ஐத் திற';

  @override
  String get homeWidgetHidden => 'தொகைகள் மறைக்கப்பட்டுள்ளன';

  @override
  String get homeWidgetAdd => 'ஹோம் ஸ்கிரீனில் சேர்';

  @override
  String get homeWidgetIsThere =>
      'இது உங்கள் ஹோம் ஸ்கிரீனில் உள்ளது. அளவை மாற்ற, அங்கே இதை அழுத்திப் பிடியுங்கள்.';

  @override
  String get homeWidgetByHand =>
      'இதைச் சேர்க்க, ஹோம் ஸ்கிரீனில் காலியான இடத்தை அழுத்திப் பிடித்து, “விட்ஜெட்கள்” என்பதையும் பிறகு Spendlight-ஐயும் தேர்ந்தெடுங்கள்.';

  @override
  String get homeWidgetShow => 'தொகைகளைக் காட்டு';

  @override
  String get homeWidgetShowHint =>
      'தொகைகளும் பெயர்களும், Spendlight லாக் ஆகியிருந்தாலும்';

  @override
  String get homeWidgetHiddenNote =>
      'தொகைகள் இல்லாவிட்டால் விட்ஜெட்டில் புள்ளிகள் மட்டுமே தெரியும், பெயர்கள் தெரியாது.';

  @override
  String get homeWidgetWarning =>
      'தொகைகளைக் காட்டினால், Spendlight லாக் ஆகியிருந்தாலும் உங்கள் ஹோம் ஸ்கிரீனைப் பார்க்கும் யாரும் அவற்றைப் பார்க்கலாம். அப்போது அவை உங்கள் என்க்ரிப்ட் செய்யப்பட்ட டேட்டாவுக்கு வெளியே வைக்கப்படும்.';

  @override
  String get homeWidgetAppHides =>
      '“அமைப்புகள்” பகுதியில் “தொகைகளை மறை” ஆனில் உள்ளது, அதனால் விட்ஜெட்டும் அவற்றை மறைக்கிறது.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'தேதிகள் பகிரப்படும்';

  @override
  String get eventCounterOff => 'எதுவும் பகிரப்படாது';

  @override
  String get eventCounterDates => 'தேதிகளைப் பகிர்';

  @override
  String get eventCounterDatesHint =>
      'பில்கள், லோன்கள், இலக்குகள், அதன் நிகழ்வுகளின் பட்ஜெட்கள்';

  @override
  String get eventCounterAmounts => 'தொகைகளுடன்';

  @override
  String get eventCounterAmountsHint =>
      'கட்ட வேண்டியது, திட்டமிட்டது, செலவானது';

  @override
  String get eventCounterSees =>
      'அப்போது ஒவ்வொரு பில், லோன், இலக்கின் பெயரும், அதைக் கட்ட வேண்டிய, அது முடியும் அல்லது தயாராக வேண்டிய நாளும் Event Counter-க்குத் தெரியும். அதன் நிகழ்வுகளுக்காக இங்கே உருவாக்கிய பட்ஜெட்களின் பெயர்களும் தெரியும்.';

  @override
  String get eventCounterWarning =>
      'இவை அனைத்தையும் Spendlight-இன் PIN இல்லாமலேயே அது காட்டலாம். அப்போது இவை உங்கள் என்க்ரிப்ட் செய்யப்பட்ட டேட்டாவுக்கு வெளியே ஒரு சிறிய ஃபைலில் வைக்கப்படும்.';

  @override
  String get eventCounterForms =>
      'பகிர்வது ஆஃப் ஆக இருந்தாலும், பெயரும் நாளும் நிரப்பிய ஒரு படிவத்தை Event Counter இங்கே திறக்கலாம். நீங்கள் “சேமி” என்பதைத் தட்டும் வரை எதுவும் சேமிக்கப்படாது, நீங்கள் என்ன செய்தீர்கள் என்று அதற்குச் சொல்லப்படாது.';

  @override
  String get eventCounterAppHides =>
      '“அமைப்புகள்” பகுதியில் “தொகைகளை மறை” ஆனில் உள்ளது, அதனால் Event Counter-க்குத் தொகைகள் தெரியாது.';

  @override
  String get quickAddMore => 'செலவு சேர்க்க மேலும் சில வழிகள்';

  @override
  String get quickAddIcon => 'ஆப் ஐகானிலிருந்து';

  @override
  String get quickAddIconHint =>
      'Spendlight ஐகானை அழுத்திப் பிடித்து, “செலவு சேர்” என்பதைத் தேர்ந்தெடுங்கள்.';

  @override
  String get quickAddTile => 'விரைவு அமைப்புகளிலிருந்து';

  @override
  String get quickAddTileHint =>
      'உங்கள் ஃபோனின் விரைவு அமைப்புகளைக் கீழே இழுத்து, டைல்களைத் திருத்தி, “செலவு சேர்” என்பதைச் சேருங்கள்.';

  @override
  String get quickAddLock => 'முதலில் உங்கள் PIN தேவை';

  @override
  String get quickAddLockHint =>
      'Spendlight லாக் ஆகியிருந்தால், அன்லாக் செய்ததும் செலவு சேர்க்கும் பக்கம் திறக்கும்.';

  @override
  String insightsNoSpending(String month) {
    return '$month மாதம் பில்களோ செலவோ இல்லை.';
  }

  @override
  String backToMonth(String month) {
    return '$month மாதத்துக்குத் திரும்பு';
  }

  @override
  String get welcomeGoogle =>
      'உங்கள் பண விவரங்களை என்க்ரிப்ட் செய்து பேக்கப் எடுக்கும்';

  @override
  String get haveBackupFile => 'என்னிடம் பேக்கப் ஃபைல் உள்ளது';

  @override
  String get safeNone => 'இன்னும் பேக்கப் இல்லை';

  @override
  String get goalGiveMore => 'அதிகம் கொடு';

  @override
  String get safeBody =>
      'இந்த ஃபோன் தொலைந்தால் எல்லாம் போய்விடும். பேக்கப் அதைத் திரும்பக் கொண்டுவரும்.';

  @override
  String get safeGoogle => 'Google-இல் பேக்கப் எடு';

  @override
  String get shortcutSplit => 'பிரி';

  @override
  String get shortcutEvents => 'விசேஷங்கள்';

  @override
  String get tabBills => 'பில்கள்';

  @override
  String get tabActivity => 'பதிவுகள்';

  @override
  String get activityEmptyTitle => 'இங்கே இன்னும் எதுவும் இல்லை';

  @override
  String get activityEmptyBody =>
      'எல்லா மாதங்களின் செலவுகள், கட்டிய பில்கள், இலக்குகளுக்கான பணம், கொடுத்த கடன், வாங்கிய கடன் எல்லாம் இங்கே தெரியும்.';

  @override
  String get billPaid => 'கட்டிய பில்';

  @override
  String billFor(String month) {
    return '$month மாத பில்';
  }

  @override
  String moveItem(String name) {
    return 'நகர்த்து: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: இப்போது $count-இல் $position-ஆம் இடம்';
  }

  @override
  String get tabs => 'டேப்கள்';

  @override
  String get tabsShown => 'கீழே தெரிபவை';

  @override
  String get tabsRoom => 'முகப்பு, மேலும் மூன்று வரை';

  @override
  String get tabsMonthHint => 'எப்போதும் முதலில் வரும்';

  @override
  String get tabsBillsHint => 'வாடகை, EMI போல மீண்டும் மீண்டும் வரும் பில்கள்';

  @override
  String tabsRemove(String name) {
    return 'அகற்று: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'சேர்: $name';
  }

  @override
  String get tabsOthers => 'கீழே இல்லாதவை';

  @override
  String get tabsOthersHint =>
      'இவற்றை “அமைப்புகள்” பகுதியிலிருந்து எப்போதும் திறக்கலாம்.';

  @override
  String get tabsFull =>
      'முகப்புடன் மூன்று பொருந்தும். இன்னொன்றைச் சேர்க்க ஒன்றை நீக்குங்கள். இவற்றை “அமைப்புகள்” பகுதியிலிருந்து எப்போதும் திறக்கலாம்.';

  @override
  String get layoutUsual => 'வழக்கமான லேஅவுட்டுக்குத் திரும்பு';

  @override
  String get layoutReset => 'வழக்கமான லேஅவுட்டுக்குத் திரும்பியது';

  @override
  String get layoutIsUsual => 'வழக்கமான லேஅவுட்';

  @override
  String get layoutIsOwn => 'உங்கள் சொந்த லேஅவுட்';

  @override
  String get monthLayout => 'முகப்புப் பக்கம்';

  @override
  String get arrangePage => 'இந்தப் பக்கத்தை ஒழுங்குபடுத்து';

  @override
  String get sectionTop => 'செலவுக்கு மீதம், மற்றும் முடிவு செய்ய வேண்டியவை';

  @override
  String get sectionTopHint => 'எப்போதும் மேலே இருக்கும்';

  @override
  String get sectionGoals => 'இலக்குகளுக்கான பணம்';

  @override
  String get sectionGoalsHint =>
      'இந்த மாதப் பங்கை ஒதுக்கி வைக்காத வரை தெரியும்';

  @override
  String get sectionBillsHint => 'அடுத்துக் கட்ட வேண்டிய பில்கள்';

  @override
  String get sectionLimits => 'வரம்புகள்';

  @override
  String get sectionLimitsHint =>
      'ஒவ்வொரு வரம்பிலும் எவ்வளவு பயன்படுத்தினீர்கள்';

  @override
  String get sectionSpendingHint => 'இந்த மாதம் நீங்கள் பதிவு செய்தவை';

  @override
  String get limitsNone => 'இன்னும் வரம்புகள் இல்லை.';

  @override
  String showAll(int count) {
    return 'எல்லாம் காட்டு ($count)';
  }

  @override
  String get seeAllActivity => 'எல்லாப் பதிவுகளையும் பார்';

  @override
  String get quickEntry => 'செலவு சேர்த்தல்';

  @override
  String get quickEntrySaving => 'செலவைச் சேமிக்க';

  @override
  String get quickEntryTap => 'ஒரு வகையைத் தட்டு';

  @override
  String get quickEntryButton => '“சேமி” பட்டனைப் பயன்படுத்து';

  @override
  String get quickEntryColumns => 'ஒரு வரிசையில் எத்தனை';

  @override
  String get quickEntryTwoFit =>
      'உங்கள் எழுத்து அளவில், ஒரு வரிசையில் இரண்டு வகைகள் பொருந்தும்.';

  @override
  String get quickEntryOrder => 'வரிசையை மாற்று';

  @override
  String get quickEntryFields => 'எவை தெரிய வேண்டும்';

  @override
  String get quickEntryFieldsHint =>
      'மறைத்தவை மூன்று புள்ளிகளைத் தட்டினால் தெரியும், தேவைப்படும்போது தானாகவும் தெரியும்.';

  @override
  String get date => 'தேதி';

  @override
  String get payFromGoal => 'இலக்கிலிருந்து கட்டு';

  @override
  String get quickEntryHand => 'ஒரு கையால்';

  @override
  String get leftHanded => 'இடது கைக்கு';

  @override
  String get leftHandedHint =>
      '+ பட்டனையும் அழிக்கும் பட்டனையும் இடது பக்கம் வைக்கும்';

  @override
  String get more => 'மேலும்';

  @override
  String get pickCategory => 'ஒரு வகையைத் தேர்ந்தெடு';

  @override
  String amountLeft(String amount) {
    return '$amount மீதம்';
  }

  @override
  String leftBefore(String amount) {
    return 'இதற்கு முன் $amount மீதம்';
  }

  @override
  String get typeAmount => 'தொகையை டைப் செய்து, ஒரு வகையைத் தட்டுங்கள்';

  @override
  String get newCategory => 'புதிது';

  @override
  String paidFrom(String goal) {
    return 'பணம் வந்த இலக்கு: $goal';
  }

  @override
  String get goalPaysAll => 'முழுப் பணமும் இலக்கிலிருந்து வரும்.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, மீதி $rest இந்த மாதத்திலிருந்து';
  }

  @override
  String cardAdds(String amount) {
    return '$amount சேரும்';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஒரு வரிசையில் $count',
      one: 'ஒரு வரிசையில் 1',
      zero: 'ஒரு வரிசையில் $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'உங்கள் மாதங்கள்';

  @override
  String get settingsLook => 'தோற்றம் மற்றும் லேஅவுட்';

  @override
  String get settingsPrivacy => 'பிரைவசி மற்றும் டேட்டா';

  @override
  String get look => 'தீம் மற்றும் நிறங்கள்';

  @override
  String get themeBlackHint =>
      'டார்க் தீமில் பக்கம் முழுக் கருப்பாக இருக்கும். சில திரைகளில் இது பேட்டரியைச் சேமிக்கும்.';

  @override
  String get strongText => 'அழுத்தமான எழுத்து';

  @override
  String get strongTextHint => 'சிறிய சாம்பல் நிற எழுத்தைப் படிக்க எளிதாக்கும்';

  @override
  String get accent => 'பட்டன்களும் தேர்வுகளும்';

  @override
  String get backgrounds => 'பின்னணி';

  @override
  String get backgroundsBlack =>
      '“முழுக் கருப்பு” தேர்ந்தெடுத்தால், டார்க் தீமில் பக்கம் கருப்பாகவே இருக்கும். இந்த நிறம் ஷீட்களுக்கும் கோடுகளுக்கும் வரும்.';

  @override
  String get colourOwn => 'உங்கள் சொந்த நிறம்';

  @override
  String get coloursOriginal => 'அசல் நிறங்களுக்குத் திரும்பு';

  @override
  String get coloursChanged => 'நிறங்கள் மாற்றப்பட்டன';

  @override
  String get colourInk => 'நீலம்';

  @override
  String get colourTeal => 'நீலப்பச்சை';

  @override
  String get colourViolet => 'வயலட்';

  @override
  String get colourPlum => 'பிளம்';

  @override
  String get colourLeaf => 'இலை';

  @override
  String get colourSlate => 'சிலேட்';

  @override
  String get colourLamplight => 'குளிர் நீலம்';

  @override
  String get colourGrey => 'சாம்பல்';

  @override
  String get colourSea => 'கடல்';

  @override
  String get colourSage => 'சேஜ்';

  @override
  String get colourLilac => 'லைலாக்';

  @override
  String get colourRose => 'ரோஜா';

  @override
  String get hueBrown => 'பழுப்பு';

  @override
  String get hueOlive => 'ஆலிவ்';

  @override
  String get huePink => 'பிங்க்';

  @override
  String get hueRed => 'சிவப்பு';

  @override
  String get hueOrange => 'ஆரஞ்சு';

  @override
  String get hueYellow => 'மஞ்சள்';

  @override
  String get hueLime => 'எலுமிச்சைப் பச்சை';

  @override
  String get hueGreen => 'பச்சை';

  @override
  String get hueTeal => 'நீலப்பச்சை';

  @override
  String get hueSky => 'வான நீலம்';

  @override
  String get hueBlue => 'நீலம்';

  @override
  String get hueViolet => 'வயலட்';

  @override
  String get huePurple => 'ஊதா';

  @override
  String hueGreyish(String name) {
    return 'சாம்பல் கலந்த $name';
  }

  @override
  String colourHue(String name) {
    return 'நிறம்: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'அடர்த்தி: $percent%';
  }

  @override
  String get colourCode => 'நிறக் குறியீடு';

  @override
  String get colourCodeHint => 'உங்களிடம் இருந்தால், உதாரணமாக 2F6B5E';

  @override
  String get colourCodeWrong =>
      'ஆங்கில எழுத்துகளும் எண்களுமாக மொத்தம் 6 வேண்டும், உதாரணமாக 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'எல்லாவற்றையும் எளிதாகப் படிக்க, லைட் தீமில் $light என்றும் டார்க் தீமில் $dark என்றும் காட்டப்படும்.';
  }

  @override
  String get colourLikeAvailable =>
      'அது மீதமுள்ள பணத்தைக் காட்டும் நிறத்துக்கு மிக நெருக்கமாக உள்ளது. பொருந்தக்கூடிய மிக நெருங்கிய நிறம் பயன்படுத்தப்படுகிறது.';

  @override
  String get colourLikeOver =>
      'அது அதிகம் செலவானதைக் காட்டும் நிறத்துக்கு மிக நெருக்கமாக உள்ளது. பொருந்தக்கூடிய மிக நெருங்கிய நிறம் பயன்படுத்தப்படுகிறது.';

  @override
  String get colourPreview => 'ஆப் எப்படி இருக்கும் என்பதற்கு உதாரணம்';

  @override
  String get colourExample => 'எழுத்தும் பட்டன்களும் இப்படி இருக்கும்.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'லைட் தீமில் $light என்றும் டார்க் தீமில் $dark என்றும் காட்டப்படும். பக்கம் எப்போதும் மிக வெளிர் அல்லது மிக அடர் நிறத்தில்தான் இருக்கும்.';
  }

  @override
  String get cloud => 'Google பேக்கப்';

  @override
  String get cloudBody =>
      'கிளவுடில் ஒரு நகல், புதிய ஃபோனில் எல்லாவற்றையும் திரும்பப் பெறுவதற்காக.';

  @override
  String get cloudOff => 'ஆஃப்';

  @override
  String get cloudNotHere => 'ஆப்பின் இந்த வெர்ஷனில் இது அமைக்கப்படவில்லை';

  @override
  String get cloudIntro =>
      'எல்லாவற்றின் என்க்ரிப்ட் செய்யப்பட்ட நகலை Google கிளவுடில் வைத்திருக்கும். உங்கள் Google கணக்கும் பேக்கப் PIN அல்லது பாஸ்வேர்டும் இருந்தால், புதிய ஃபோனில் அதைத் திரும்பப் பெறலாம்.';

  @override
  String get cloudIntroLockTitle => 'இந்த ஃபோனிலேயே என்க்ரிப்ட் ஆகும்';

  @override
  String get cloudIntroLock =>
      'உங்கள் பெயர்கள், தொகைகள், குறிப்புகள் என்க்ரிப்ட் ஆன பிறகுதான் இந்த ஃபோனிலிருந்து வெளியே செல்லும். பாஸ்வேர்டைத் தேர்ந்தெடுத்தால், இந்த பேக்கப்பை நடத்துபவர்களாலும் அவற்றைத் திறக்க முடியாது. PIN-ஐத் தேர்ந்தெடுத்தால் அவர்களால் திறக்க முடியும்.';

  @override
  String get cloudIntroSeenTitle => 'எவற்றைப் பார்க்க முடியும்';

  @override
  String get cloudIntroSeen =>
      'உங்கள் Google பெயர், படம், இமெயில் முகவரி, நீங்கள் எப்போது உள்நுழைகிறீர்கள், எப்போது பேக்கப் எடுக்கிறீர்கள், பேக்கப் எவ்வளவு பெரியது ஆகியவற்றை அவர்களால் பார்க்க முடியும்.';

  @override
  String get cloudIntroLostTitle => 'தேர்ந்தெடுப்பதை நினைவில் வையுங்கள்';

  @override
  String get cloudIntroLost =>
      'புதிய ஃபோனில் பேக்கப்பைத் திறக்க இது தேவை. மறந்த பாஸ்வேர்டை யாராலும் மீட்டுத் தர முடியாது. PIN மறந்துவிட்டால், 3 நாட்களுக்குப் பிறகு புதியதைத் தேர்ந்தெடுக்கலாம்.';

  @override
  String get cloudIntroRestore =>
      'பேக்கப்புக்குப் பயன்படுத்திய Google கணக்கில் உள்நுழையுங்கள். எதுவும் மாறும் முன், அதில் என்ன இருக்கிறது என்று பார்க்கலாம்.';

  @override
  String get cloudSignIn => 'Google மூலம் தொடர்';

  @override
  String get cloudSignInAgain => 'மீண்டும் உள்நுழை';

  @override
  String get cloudNobody =>
      'உள்நுழைவது முடியவில்லை. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudOtherAccount => 'வேறு கணக்கைப் பயன்படுத்து';

  @override
  String get cloudNone => 'இந்த Google கணக்கில் பேக்கப் எதுவும் இல்லை.';

  @override
  String get cloudChoose => 'பேக்கப் பாஸ்வேர்டைத் தேர்ந்தெடுங்கள்';

  @override
  String get cloudChooseBody =>
      'புதிய ஃபோனில் இது உங்களுக்குத் தேவைப்படும். எழுதி, பத்திரமான இடத்தில் வையுங்கள். இதை யாராலும் மீட்டுத் தர முடியாது.';

  @override
  String get cloudPassword => 'பேக்கப் பாஸ்வேர்டு';

  @override
  String get cloudPasswordWeak =>
      'குறைந்தது 10 எழுத்துகள் வேண்டும், அவற்றில் 5 வெவ்வேறாக இருக்க வேண்டும், எண்கள் மட்டும் இருக்கக் கூடாது';

  @override
  String get cloudStart => 'பேக்கப்பை ஆன் செய்';

  @override
  String get cloudEnter => 'உங்கள் பேக்கப் பாஸ்வேர்டை உள்ளிடுங்கள்';

  @override
  String get cloudEnterBody =>
      'பேக்கப்பை ஆன் செய்தபோது தேர்ந்தெடுத்தது, அல்லது அதன் பிறகு மாற்றியிருந்தால் கடைசியாக வைத்தது.';

  @override
  String get cloudUnlock => 'தொடர்';

  @override
  String get cloudWrong => 'இது சரியான பேக்கப் பாஸ்வேர்டு இல்லை.';

  @override
  String get cloudForgot => 'பாஸ்வேர்டை மறந்துவிட்டேன்';

  @override
  String get cloudForgotBody =>
      'கிளவுடில் உள்ள பேக்கப்பை அதன் பாஸ்வேர்டு இல்லாமல் திறக்க முடியாது. அதை நீக்கிவிட்டுப் புதியதைத் தொடங்கலாம். வேறொரு ஃபோனில் பேக்கப் இன்னும் ஆனில் இருந்தால், அதற்குப் பதிலாக அங்கே புதிய பாஸ்வேர்டைத் தேர்ந்தெடுங்கள்.';

  @override
  String get cloudNow => 'இப்போது பேக்கப் எடு';

  @override
  String get cloudSaving => 'பேக்கப் ஆகிறது';

  @override
  String get cloudNever => 'இன்னும் பேக்கப் இல்லை';

  @override
  String get cloudLastTitle => 'கடைசி பேக்கப்';

  @override
  String get cloudUnchanged => 'அதன் பிறகு எதுவும் மாறவில்லை.';

  @override
  String get cloudEvery => 'தானாக பேக்கப் எடு';

  @override
  String get cloudEveryBody =>
      'நீங்கள் ஆப்பைப் பயன்படுத்தும்போது, ஏதாவது மாறியிருந்தால் மட்டும்.';

  @override
  String get cloudEveryDay => 'ஒவ்வொரு நாளும்';

  @override
  String get cloudEveryWeek => 'ஒவ்வொரு வாரமும்';

  @override
  String get cloudEveryNever => 'ஒருபோதும் வேண்டாம்';

  @override
  String get cloudCopies => 'பேக்கப்கள்';

  @override
  String get cloudCopiesBody =>
      'ஒன்றைத் தட்டித் திறந்து, அதில் என்ன இருக்கிறது என்று பாருங்கள். “மீட்டெடு” என்பதைத் தேர்ந்தெடுக்கும் வரை எதுவும் மாறாது.';

  @override
  String get cloudCopiesNone => 'இன்னும் பேக்கப்கள் இல்லை.';

  @override
  String get cloudCopyGone =>
      'அதன் இடத்தில் புதிய பேக்கப் வந்துவிட்டது. மீண்டும் தேர்ந்தெடுங்கள்.';

  @override
  String get cloudCopyDamaged =>
      'இந்த பேக்கப்பைத் திறக்க முடியவில்லை. வேறொன்றைத் தேர்ந்தெடுங்கள்.';

  @override
  String get cloudChange => 'பேக்கப் பாஸ்வேர்டை மாற்று';

  @override
  String get cloudNewPassword => 'புதிய பாஸ்வேர்டு';

  @override
  String get cloudChanged => 'பேக்கப் பாஸ்வேர்டு மாற்றப்பட்டது';

  @override
  String get cloudChangeOpens =>
      'அதன் பிறகு உங்கள் எல்லா பேக்கப்களும் புதிய பாஸ்வேர்டால்தான் திறக்கும், பழையதால் திறக்காது.';

  @override
  String get cloudChangeKnown =>
      'பழைய பாஸ்வேர்டு வேறு யாருக்காவது தெரிந்தால், அதற்குப் பதிலாக கிளவுட் பேக்கப்பை நீக்கிவிட்டுப் புதியதைத் தொடங்குங்கள்.';

  @override
  String get cloudTurnOff => 'இந்த ஃபோனில் ஆஃப் செய்';

  @override
  String get cloudTurnOffBody =>
      'இந்த ஃபோன் இனி பேக்கப் எடுக்காது. கிளவுடில் உள்ளது அப்படியே இருக்கும், உங்கள் பேக்கப் PIN அல்லது பாஸ்வேர்டால் இதை மீண்டும் ஆன் செய்யலாம்.';

  @override
  String get cloudDelete => 'கிளவுட் பேக்கப்பை நீக்கு';

  @override
  String get cloudDeleteBody =>
      'இது இந்த Google கணக்கின் எல்லா பேக்கப்களையும் கிளவுடிலிருந்து நீக்கிவிடும், உங்கள் எல்லா ஃபோன்களுக்கும். இந்த ஃபோனில் உள்ளது அப்படியே இருக்கும். முதலில் மீண்டும் ஒருமுறை உள்நுழையும்படி Google கேட்கும்.';

  @override
  String get cloudDeleted => 'கிளவுட் பேக்கப் நீக்கப்பட்டது';

  @override
  String get cloudNeedsYou => 'உங்கள் பேக்கப்பைக் கவனிக்க வேண்டும்';

  @override
  String get cloudLastToday => 'கடைசி பேக்கப் இன்று';

  @override
  String get cloudShrunk =>
      'உங்கள் கடைசி பேக்கப்பை விட இந்த ஃபோனில் பதிவுகள் மிகவும் குறைவாக உள்ளன, அதனால் பேக்கப் எடுக்கப்படவில்லை. ஏதாவது காணாமல் போயிருந்தால், முந்தைய பேக்கப்பைத் திறங்கள். இதுவே சரி என்றால், உள்ளபடியே பேக்கப் எடுங்கள்.';

  @override
  String get cloudShrunkGo => 'உள்ளபடியே பேக்கப் எடு';

  @override
  String get cloudOtherPhone =>
      'கடைசி பேக்கப் இந்த ஃபோனிலிருந்து எடுத்ததல்ல. இங்கே மீட்டெடுக்க அதைத் திறங்கள், அல்லது இந்த ஃபோனில் உள்ளதை வைத்துக்கொண்டு அதை பேக்கப் எடுங்கள். இரண்டையும் ஒன்றாகச் சேர்க்க முடியாது.';

  @override
  String get cloudOtherPhoneGo => 'இந்த ஃபோனில் உள்ளதை வைத்துக்கொள்';

  @override
  String get cloudGone =>
      'பேக்கப் நீக்கப்பட்டது, அல்லது வேறொரு ஃபோனில் புதிதாகத் தொடங்கப்பட்டது. இந்த ஃபோனிலிருந்து எதுவும் பேக்கப் ஆகவில்லை.';

  @override
  String get cloudGoneGo => 'மீண்டும் அமை';

  @override
  String get cloudOffline =>
      'இணைப்பு இல்லை. இன்டர்நெட்டைச் சரிபார்த்து, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudAsksAgain =>
      'அடுத்த பேக்கப்புக்கு முன் மீண்டும் உள்நுழையும்படி Google கேட்கிறது.';

  @override
  String get cloudBusy =>
      'பேக்கப் சேவை இப்போதைக்கு அதன் வரம்பை எட்டிவிட்டது. இந்த ஃபோனில் உள்ள எல்லாம் பத்திரமாக இருக்கிறது. நாளை மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudChangedElsewhere =>
      'அதே நேரத்தில் வேறொரு ஃபோன் பேக்கப்பைப் பயன்படுத்தியது. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudRefused =>
      'ஆப்பின் இந்த வெர்ஷனை பேக்கப்புக்கு Google ஏற்கவில்லை. இந்த ஃபோனில் உள்ள எல்லாம் பத்திரமாக இருக்கிறது.';

  @override
  String get cloudTemporary =>
      'Google-இல் இப்போது ஒரு பிரச்சினை உள்ளது. பிறகு மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudTooLarge =>
      'கிளவுட் பேக்கப்புக்கு இது மிகவும் பெரியது. அதற்குப் பதிலாக பேக்கப் ஃபைலைச் சேமியுங்கள்.';

  @override
  String get cloudHasOlder =>
      'இந்த Google கணக்கில் ஏற்கனவே பேக்கப்கள் உள்ளன. இங்கே மீட்டெடுக்க ஒன்றைத் திறங்கள், அல்லது இந்த ஃபோனில் உள்ளதை வைத்துக்கொண்டு அதை பேக்கப் எடுங்கள். இரண்டையும் ஒன்றாகச் சேர்க்க முடியாது.';

  @override
  String get cloudNoSignIn =>
      'Google மூலம் உள்நுழைய முடியவில்லை. இன்டர்நெட் இருக்கிறதா, இந்த ஃபோனில் Google கணக்கு இருக்கிறதா என்று சரிபார்த்து, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudUnsurePassword =>
      'முக்கியமான நேரத்தில் இணைப்பு துண்டிக்கப்பட்டது. இப்போது பழைய பாஸ்வேர்டு செல்லுபடியாகலாம், அல்லது புதியது செல்லுபடியாகலாம். மீண்டும் ஒருமுறை மாற்றுங்கள், அதன் பிறகுதான் எழுதி வையுங்கள்.';

  @override
  String get cloudWrongAccount =>
      'இது வேறொரு Google கணக்கு. கணக்கை மாற்ற, முதலில் இந்த ஃபோனில் பேக்கப்பை ஆஃப் செய்யுங்கள்.';

  @override
  String get cloudFailed => 'இது நடக்கவில்லை. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudSeeWhat => 'என்ன செய்யலாம் என்று பார்';

  @override
  String cloudLastWhen(String moment) {
    return 'கடைசி பேக்கப்: $moment';
  }

  @override
  String momentToday(String time) {
    return 'இன்று, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'நேற்று, $time';
  }

  @override
  String get fromGoogle => 'Google-இலிருந்து பெறு';

  @override
  String get eraseFilesStay =>
      'நீங்கள் சேமித்த பேக்கப் ஃபைல்கள் இருக்கும் இடத்திலேயே இருக்கும்.';

  @override
  String get eraseCloudStays =>
      'கிளவுடில் உள்ள உங்கள் பேக்கப்களும், பேக்கப் ஃபைல்களும் அப்படியே இருக்கும். கிளவுட் பேக்கப்பையும் நீக்க வேண்டுமானால், முதலில் “பேக்கப் மற்றும் ஃபைல்கள்” பகுதியில் அதை நீக்குங்கள்.';

  @override
  String cloudLast(String date) {
    return 'கடைசி பேக்கப் $date';
  }

  @override
  String get about => 'Spendlight பற்றி';

  @override
  String get aboutBody =>
      'உங்கள் மாதச் செலவுகளைத் திட்டமிட ஒரு பிரைவேட் ஆப். இலவசம், ஓப்பன் சோர்ஸ். விளம்பரங்கள் இல்லை, கண்காணிப்பு இல்லை, கணக்கும் தேவையில்லை.';

  @override
  String get aboutAdvice =>
      'Spendlight கணக்கு வைக்க உதவுகிறது. இது நிதி ஆலோசனை தராது.';

  @override
  String get aboutPrivacy => 'பிரைவசி பாலிசி';

  @override
  String get aboutPrivacyHint =>
      'எது எங்கே வைக்கப்படுகிறது, யார் பார்க்க முடியும்';

  @override
  String get aboutSource => 'சோர்ஸ் கோட்';

  @override
  String get aboutSourceHint =>
      'யாரும் படிக்கலாம், பயன்படுத்தலாம், மேம்படுத்தலாம் (MIT லைசென்ஸ்)';

  @override
  String get aboutProblem => 'பிரச்சினை அல்லது யோசனையைத் தெரிவி';

  @override
  String get aboutProblemHint =>
      'அங்கே எழுதுவதை எல்லோரும் படிக்க முடியும். உங்கள் தொகைகளை எழுத வேண்டாம்.';

  @override
  String get aboutSecurity => 'பாதுகாப்புப் பிரச்சினையைத் தெரிவி';

  @override
  String get aboutLicences => 'இதில் பயன்படுத்தியவற்றின் லைசென்ஸ்கள்';

  @override
  String get aboutDeveloper => 'டெவலப்பர்';

  @override
  String get opensBrowser => 'பிரவுசரில் திறக்கும்';

  @override
  String get language => 'மொழி';

  @override
  String get languageIntro =>
      'நீங்கள் தேர்ந்தெடுக்கும் மொழியில் ஆப் இருக்கும், லாக் ஸ்கிரீன், நினைவூட்டல்கள், ஹோம் ஸ்கிரீன் எல்லாவற்றிலும் அதே மொழிதான். நீங்கள் டைப் செய்தவை அப்படியே இருக்கும்.';

  @override
  String get languageIsNew =>
      'மொழிபெயர்ப்புகள் புதியவை, இவற்றைத் தாய்மொழியாகப் பேசுபவர்கள் யாரும் இன்னும் சரிபார்க்கவில்லை. சில சொற்கள் விசித்திரமாகவோ தவறாகவோ இருக்கலாம். தேதிகளும் தொகைகளும் உங்கள் ஃபோனில் அமைத்துள்ள பகுதியின்படி இருக்கும்.';

  @override
  String get languageReport => 'தவறான சொல்லைத் தெரிவி';

  @override
  String get setAsideNow => 'ஒதுக்கி வை';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'இது நீங்கள்தான் என்று காட்டுங்கள்';

  @override
  String get deviceAuthHint =>
      'உங்கள் கைரேகை, முகம் அல்லது ஸ்கிரீன் லாக் மூலம்';

  @override
  String aboutVersion(String version) {
    return 'வெர்ஷன் $version';
  }

  @override
  String get amountHidden => 'தொகை மறைக்கப்பட்டுள்ளது';

  @override
  String get suggestionNo => 'இல்லை';

  @override
  String get suggestionStop => 'இவற்றை நிறுத்து';

  @override
  String get suggestionStopLabel => 'இதுபோன்ற பரிந்துரைகளை நிறுத்து';

  @override
  String get pinAgain => 'இப்போது உங்கள் PIN-ஐ மீண்டும் உள்ளிடலாம்';

  @override
  String get iconCoffee => 'காபி';

  @override
  String get iconCar => 'கார்';

  @override
  String get iconFuel => 'பெட்ரோல்';

  @override
  String get iconTravel => 'பயணம்';

  @override
  String get iconClothes => 'துணிமணி';

  @override
  String get iconPhone => 'ஃபோன்';

  @override
  String get iconFitness => 'ஃபிட்னஸ்';

  @override
  String get iconEducation => 'படிப்பு';

  @override
  String get iconChildren => 'குழந்தைகள்';

  @override
  String get iconPets => 'செல்லப் பிராணிகள்';

  @override
  String get iconGiving => 'தானம்';

  @override
  String get iconGames => 'விளையாட்டு';

  @override
  String get iconSubscriptions => 'சப்ஸ்கிரிப்ஷன்கள்';

  @override
  String get iconWork => 'வேலை';

  @override
  String get suggestions => 'பரிந்துரைகள்';

  @override
  String get suggestionsIntro =>
      'நீங்கள் பதிவு செய்தவற்றிலிருந்து இந்த ஃபோனிலேயே கணக்கிடப்பட்டவை. நீங்கள் தட்டும் வரை எந்தத் தொகையும் சேமிக்கப்படாது, மாறவும் மாறாது.';

  @override
  String get suggestionsOnPhone => 'இந்த ஃபோனிலேயே கணக்கிடப்பட்டது';

  @override
  String get suggestionsAllOn => 'எல்லாம் ஆன்';

  @override
  String get suggestionsAllOff => 'எல்லாம் ஆஃப்';

  @override
  String suggestionsSomeOn(int count) {
    return 'ஆனில் உள்ளவை $count';
  }

  @override
  String get suggestionsAdding => 'செலவு சேர்க்கும்போது';

  @override
  String get suggestionsAhead => 'வரப்போவதைப் பற்றி';

  @override
  String get suggestUsualHint => 'ஒரே தட்டலில் சேர்க்கத் தயார்';

  @override
  String get suggestNotesHint =>
      'குறிப்புகளை நிரப்பி, அவற்றின் வகையைத் தேர்ந்தெடுக்கும்';

  @override
  String get suggestBillsHint => 'செலவு ஒரு பில் போலத் தெரிந்தால் கேட்கும்';

  @override
  String get suggestTwiceHint => 'அதே செலவு ஏற்கனவே இருந்தால் சொல்லும்';

  @override
  String get suggestLeavesHint => 'சேமிக்கும் முன்பே காட்டும்';

  @override
  String get suggestRangeHint => 'உங்கள் கடந்த மாதங்களை வைத்து ஒரு தோராய அளவு';

  @override
  String get suggestMonthlyHint => 'இவற்றை பில்களாக ஆக்கலாமா என்று கேட்கும்';

  @override
  String get suggestAmountsHint =>
      'பில்களை நகலெடுக்கும்போது, நீங்கள் உண்மையில் கட்டிய தொகையைக் காட்டும்';

  @override
  String get suggestYearlyHint => 'இவற்றுக்காகச் சேமிக்க நினைவூட்டும்';

  @override
  String get suggestUsual => 'உங்கள் வழக்கமான செலவுகள்';

  @override
  String get suggestNotes => 'வகைகளும் குறிப்புகளும்';

  @override
  String get suggestBills => 'இரண்டு முறை கணக்கான பில்கள்';

  @override
  String get suggestTwice => 'இரண்டு முறை சேர்த்த செலவுகள்';

  @override
  String get suggestLeaves => 'செலவுக்குப் பிறகு எவ்வளவு மீதம்';

  @override
  String get suggestRange => 'மாதம் எப்படி முடியலாம்';

  @override
  String get suggestMonthly => 'மீண்டும் மீண்டும் வரும் செலவுகள்';

  @override
  String get suggestAmounts => 'பில் தொகைகள்';

  @override
  String get suggestYearly => 'ஆண்டுச் செலவுகள்';

  @override
  String get suggestionsStop => 'இவற்றை நிறுத்து';

  @override
  String get suggestionsStopAll => 'பரிந்துரைகளை நிறுத்து';

  @override
  String get suggestionsStopped => 'இவை இனி உங்களுக்குத் தெரியாது.';

  @override
  String get suggestionsAskAgain =>
      'நான் “இல்லை” என்று சொன்ன எல்லாவற்றையும் மீண்டும் கேள்';

  @override
  String get suggestionsAsksAgain =>
      'Spendlight இவற்றைப் பற்றி மீண்டும் கேட்கலாம்.';

  @override
  String get stopUsual => 'வழக்கமான செலவுகளைக் காட்டுவதை நிறுத்து';

  @override
  String get stopCategories => 'வகைகளைப் பரிந்துரைப்பதை நிறுத்து';

  @override
  String get stopNotes => 'குறிப்புகளைப் பரிந்துரைப்பதை நிறுத்து';

  @override
  String get stopBills => 'பில்களைப் பற்றிக் கேட்பதை நிறுத்து';

  @override
  String get usual => 'வழக்கமானவை';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'ஏனென்றால் கடந்த $within நாட்களில் $days நாட்கள் இதைச் சேர்த்தீர்கள்.';
  }

  @override
  String get usualHide => 'இதை மறை';

  @override
  String billTick(String name) {
    return 'கட்டியதாகக் குறி: $name';
  }

  @override
  String billTickHint(String date) {
    return 'கட்ட வேண்டிய தேதி $date, ஏற்கனவே கணக்கில் உள்ளது';
  }

  @override
  String get billTickHintNoDate => 'பாக்கி பில், ஏற்கனவே கணக்கில் உள்ளது';

  @override
  String billTicked(String name) {
    return '$name: கட்டியது';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. இதை ஏற்கனவே சேர்த்த நேரம்: $time.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. அந்த நாளில் இதே செலவு ஏற்கனவே உள்ளது.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. கட்டியதாகக் குறித்த பில்: $name, $amount.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date அன்று “$category” வகையில் $amount சேர்த்தீர்கள். அது இந்த பில்லா: $bill?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return '$date அன்று “$category” வகையில் $amount சேர்த்தீர்கள். அது இதுவா: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'ஏனென்றால் $amount பில் இன்னும் பாக்கி உள்ளது, அதனால் இரண்டும் கணக்கில் சேர்கின்றன.';
  }

  @override
  String get countedTwiceYes => 'ஆம், ஒரே பேமெண்ட்';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: கட்டியது. தனியாக இருந்த செலவு அகற்றப்பட்டது.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '“$note” கடந்த $count முறையும் “$category” வகையில் இருந்தது';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '“$note” பெரும்பாலும் “$category” வகையில் இருந்தது';
  }

  @override
  String noteWord(String word) {
    return 'காரணமான சொல்: $word';
  }

  @override
  String noteNotFor(String note) {
    return 'இதற்கு வேண்டாம்: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இந்த மாதம் “$from” வகையில் இன்னும் $count “$note” செலவுகள் உள்ளன',
      one: 'இந்த மாதம் “$from” வகையில் இன்னும் 1 “$note” செலவு உள்ளது',
      zero: 'இந்த மாதம் “$from” வகையில் வேறு “$note” செலவு இல்லை',
    );
    return '“$to” வகைக்கு மாற்றப்பட்டது. $_temp0.';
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
          '$month மாதம் “$from” வகையில் இன்னும் $count “$note” செலவுகள் உள்ளன',
      one: '$month மாதம் “$from” வகையில் இன்னும் 1 “$note” செலவு உள்ளது',
      zero: '$month மாதம் “$from” வகையில் வேறு “$note” செலவு இல்லை',
    );
    return '“$to” வகைக்கு மாற்றப்பட்டது. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'அவற்றையும் மாற்று',
      one: 'அதையும் மாற்று',
      zero: 'மாற்ற எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '“$to” வகைக்கு மாற்றிய செலவுகள்: $count';
  }

  @override
  String leaves(String amount) {
    return 'மீதம் $amount';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'நாளை முதல் தினமும் சுமார் $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'மீதத்தை விட $amount அதிகம்';
  }

  @override
  String leavesGoalPays(String goal) {
    return '“$goal” இலக்கிலிருந்து இதற்கான பணம் வரும். இந்த மாதத்திலிருந்து எதுவும் குறையாது.';
  }

  @override
  String get search => 'தேடு';

  @override
  String get searchHint => 'குறிப்பு, பில் அல்லது தொகையைத் தேடுங்கள்';

  @override
  String get searchOften => 'அடிக்கடி';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கிடைத்தன',
      one: '1 கிடைத்தது',
      zero: 'எதுவும் கிடைக்கவில்லை',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. கடைசியாக: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. கடைசியாக: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” என்று எதுவும் கிடைக்கவில்லை';
  }

  @override
  String get searchNothingHint =>
      'சில எழுத்துகள் போதும். வகையையோ மாதத்தையோ கூடத் தேடலாம்.';

  @override
  String get searchClear => 'தேடலை அழி';

  @override
  String get searchOver =>
      'மேல்,மேலே,அதிகம்,அதிகமாக,கூடுதல்,mel,mele,adhigam,athigam';

  @override
  String get searchUnder =>
      'கீழ்,கீழே,குறைவு,குறைவாக,குறைந்த,keezh,kizh,keezhe,kuraivu';

  @override
  String get addAgain => 'இன்று மீண்டும் சேர்';

  @override
  String useAmount(String amount) {
    return '$amount-ஐப் பயன்படுத்து';
  }

  @override
  String get amountSameTwice => 'கடந்த 2 முறையும் இதைத்தான் கட்டினீர்கள்';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'உங்கள் கடந்த 3 தொகைகளில் நடுவில் உள்ளது: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'கடந்த ஆண்டு $month மாதம் இவ்வளவுதான் இருந்தது';
  }

  @override
  String get alsoPaid => 'இவற்றையும் கட்டினீர்கள்';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'தொடர்ந்து 3 மாதங்கள் நீங்களே சேர்த்தவை';

  @override
  String monthly(String name, String amount, String day) {
    return '$name: ஒவ்வொரு மாதமும் $day-ஆம் தேதி வாக்கில், சுமார் $amount. இதை பில்லாக ஆக்கலாமா?';
  }

  @override
  String get monthlyReason =>
      'ஏனென்றால் தொடர்ந்து 3 மாதங்கள் இதைச் சேர்த்தீர்கள்.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name: $count மாதங்களுக்கு ஒருமுறை, சுமார் $amount. இதை பில்லாக ஆக்கலாமா?';
  }

  @override
  String seldomReason(int count) {
    return 'ஏனென்றால் $count மாதங்களுக்கு ஒருமுறை, தொடர்ந்து 3 தடவை இதைச் சேர்த்தீர்கள்.';
  }

  @override
  String get monthlyYes => 'பில்லாக ஆக்கு';

  @override
  String monthlyDone(String name) {
    return 'இப்போது இது ஒரு பில்: $name. மீதம் மாறாது.';
  }

  @override
  String rangeLatest(int count) {
    return 'உங்கள் கடந்த $count மாதங்களைப் போலவே போனால்:';
  }

  @override
  String rangeEarlier(int count) {
    return 'முந்தைய $count மாதங்களைப் போலவே போனால்:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'மாத இறுதியில் $low முதல் $high வரை மீதம்';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over வரை அதிகம் செலவாகலாம், அல்லது $left வரை மீதமாகலாம்';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low முதல் $high வரை அதிகம் செலவாகும்';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'அந்த மாதங்களின் கடைசி $days நாட்களில் $low முதல் $high வரை செலவு செய்தீர்கள். உங்கள் பாக்கி பில்கள் ஏற்கனவே கழிக்கப்பட்டுள்ளன.';
  }

  @override
  String rangeGoals(String amount) {
    return 'இலக்குகளுக்கு நீங்கள் திட்டமிட்ட $amount இதில் இன்னும் கழிக்கப்படவில்லை.';
  }

  @override
  String get rangeStop => 'இதைக் காட்டுவதை நிறுத்து';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. அடுத்த முறைக்காக மாதந்தோறும் கொஞ்சம் சேமிக்கலாமா?';
  }

  @override
  String get yearlyPaidReason =>
      'ஏனென்றால் இன்சூரன்ஸ், கட்டணங்கள், வரிகள் பெரும்பாலும் மீண்டும் வரும்.';

  @override
  String get yearlySave => 'இதற்காகச் சேமி';

  @override
  String get comingUp => 'விரைவில் வருபவை';

  @override
  String coming(String name, String date, String amount) {
    return '$name: $date வாக்கில் வரலாம். கடந்த ஆண்டு இது $amount.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: $date வாக்கில் வரலாம். போன முறை இது $amount.';
  }

  @override
  String comingReason(String month) {
    return 'ஏனென்றால் கடந்த ஆண்டு $month மாதம் இதைக் கட்டினீர்கள்.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'ஏனென்றால் இந்த ஆண்டு $month மாதம் இதைக் கட்டினீர்கள்.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'ஏனென்றால் கடந்த 2 ஆண்டுகளிலும் $month மாதம் இதைக் கட்டினீர்கள்.';
  }

  @override
  String get comingNo => 'இந்த ஆண்டு இல்லை';

  @override
  String comingNoTo(String name) {
    return 'இந்த ஆண்டு இல்லை: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'இதற்காகச் சேமி: $name';
  }

  @override
  String get updates => 'அப்டேட்கள்';

  @override
  String get updatesNewSign => 'புதிய வெர்ஷன்';

  @override
  String get updatesJustNow => 'இப்போதுதான் அப்டேட் ஆனது';

  @override
  String get updatesChanged => 'என்னென்ன மாறியுள்ளது';

  @override
  String get updatesContinue => 'தொடர்';

  @override
  String updatesHave(String version, int megabytes) {
    return 'உங்களிடம் உள்ளது $version · $megabytes MB';
  }

  @override
  String get updatesNow => 'இப்போதே அப்டேட் செய்';

  @override
  String get updatesDone => 'இன்ஸ்டால் செய்யத் தயார்';

  @override
  String get updatesNew => 'புதிய வெர்ஷன்';

  @override
  String get updatesAsk => 'Spendlight அப்டேட்களைத் தேடலாமா?';

  @override
  String get updatesAskBody =>
      'சுமார் ஒரு நாளைக்கு ஒருமுறை, புதிய வெர்ஷன் உள்ளதா என்று GitHub-இடம் கேட்கும். அப்போது உங்கள் ஃபோனின் இன்டர்நெட் முகவரி GitHub-க்குத் தெரியும், எந்த வெப்சைட்டைத் திறந்தாலும் தெரிவது போலவே. உங்களைப் பற்றியோ உங்கள் பணத்தைப் பற்றியோ எதுவும் அனுப்பப்படாது.';

  @override
  String get updatesYes => 'ஆம்';

  @override
  String get updatesNo => 'வேண்டாம்';

  @override
  String get updatesAnswered =>
      'இதை “அமைப்புகள்” பகுதியில் “அப்டேட்கள்” என்பதில் மாற்றலாம்.';

  @override
  String updatesFound(String version) {
    return 'வெர்ஷன் $version வந்துவிட்டது';
  }

  @override
  String get updatesStays =>
      'அப்டேட்டில் ஆப் மட்டுமே மாறும். உங்கள் டேட்டா அப்படியே இருக்கும்.';

  @override
  String get updatesSee => 'புதிதாக என்ன';

  @override
  String get updatesSkip => 'இந்த வெர்ஷனைத் தவிர்';

  @override
  String get updatesSkipped =>
      'இந்த வெர்ஷனைத் தவிர்த்துவிட்டீர்கள், அதனால் முகப்பில் இது காட்டப்படாது.';

  @override
  String get updatesInstall => 'இன்ஸ்டால் செய்';

  @override
  String get updatesNewest => 'உங்களிடம் இருப்பதே மிகப் புதிய வெர்ஷன்';

  @override
  String get updatesNever => 'Spendlight இன்னும் புதிய வெர்ஷனைத் தேடவில்லை.';

  @override
  String updatesLooked(String moment) {
    return 'கடைசியாகத் தேடியது: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'வெர்ஷன் $version: இந்த ஃபோனுக்கான ஃபைல் இல்லை';
  }

  @override
  String get updatesNotForPhoneBody =>
      'உங்களிடம் உள்ளதையே தொடர்ந்து பயன்படுத்தலாம்.';

  @override
  String get updatesCheck => 'இப்போது தேடு';

  @override
  String get updatesLooking => 'புதிய வெர்ஷனைத் தேடுகிறது';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$received / $megabytes MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent சதவீதம் டவுன்லோடு ஆனது';
  }

  @override
  String get updatesMeanwhile =>
      'அதுவரை நீங்கள் Spendlight-ஐப் பயன்படுத்தலாம். இது முடியும் வரை ஆப்பைத் திறந்தே வையுங்கள்.';

  @override
  String get updatesChecking => 'ஃபைலைச் சரிபார்க்கிறது';

  @override
  String get updatesCheckingBody =>
      'அது முழுமையாகவும் Spendlight-இலிருந்து வந்ததாகவும் இருக்க வேண்டும்.';

  @override
  String get updatesAllow => 'முதலில் உங்கள் ஃபோன் இதை அனுமதிக்க வேண்டும்';

  @override
  String get updatesAllowBody =>
      'அடுத்த பக்கத்தில், ஆப்களை இன்ஸ்டால் செய்ய Spendlight-ஐ அனுமதித்துவிட்டுத் திரும்பி வாருங்கள். தன் சொந்த அப்டேட்களுக்கு மட்டுமே Spendlight இதைப் பயன்படுத்தும்.';

  @override
  String updatesInstalling(String version) {
    return 'இன்ஸ்டால் ஆகிறது: வெர்ஷன் $version';
  }

  @override
  String get updatesInstallingBody =>
      'இன்ஸ்டால் செய்யும் முன் உங்கள் ஃபோன் உங்களிடம் கேட்கும். பிறகு Spendlight மூடப்படும், உங்கள் டேட்டா அப்படியே இருக்கும்.';

  @override
  String get updatesOnGitHub => 'GitHub-இல் மேலும்';

  @override
  String get updatesNoNotes => 'இந்த வெர்ஷனுக்குக் குறிப்புகள் இல்லை.';

  @override
  String get updatesTurnOn => 'அப்டேட்களைத் தேடு';

  @override
  String get updatesTurnOnHint =>
      'ஆப் திறந்திருக்கும்போது, சுமார் ஒரு நாளைக்கு ஒருமுறை';

  @override
  String get updatesPrivacy =>
      'அப்டேட்கள் GitHub-இலிருந்து வருகின்றன. அப்போது உங்கள் ஃபோனின் இன்டர்நெட் முகவரி GitHub-க்குத் தெரியும், எந்த வெப்சைட்டைத் திறந்தாலும் தெரிவது போலவே. உங்களைப் பற்றியோ உங்கள் பணத்தைப் பற்றியோ எதுவும் அனுப்பப்படாது.';

  @override
  String get updatesBackup => 'முதலில் பேக்கப்பைச் சேமி';

  @override
  String get updatesBackupHint =>
      'கடந்த ஒரு வாரத்தில் Google பேக்கப் எதுவும் இல்லை';

  @override
  String get updatesElsewhere =>
      'இந்த Spendlight அப்டேட்களைத் தேடாது. புதிய வெர்ஷன்கள், நீங்கள் இதை இன்ஸ்டால் செய்த இடத்திலிருந்தே வரும்.';

  @override
  String get updatesOffline =>
      'இணைப்பு இல்லை. இன்டர்நெட்டைச் சரிபார்த்து, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get updatesTooOften =>
      'இந்த நெட்வொர்க்கிலிருந்து GitHub-க்கு மிக அதிகமான கோரிக்கைகள் வந்துவிட்டன. ஒரு மணி நேரம் கழித்து மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get updatesUnexpected =>
      'இது நடக்கவில்லை. பிறகு மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get updatesWrongFile =>
      'ஃபைல் சேதமடைந்திருந்தது அல்லது Spendlight-இலிருந்து வந்ததல்ல, அதனால் அது நீக்கப்பட்டது. எதுவும் இன்ஸ்டால் ஆகவில்லை. மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get updatesNoRoom =>
      'இந்த ஃபோனில் போதுமான இடம் இல்லை. கொஞ்சம் இடம் ஏற்படுத்தி, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get updatesBlocked =>
      'உங்கள் ஃபோன் இதை இன்ஸ்டால் செய்யவில்லை. மீண்டும் முயற்சி செய்யுங்கள். இந்த ஃபோனை வேறு யாராவது நிர்வகித்தால், அவர்களிடம் கேளுங்கள்.';

  @override
  String get updatesConflict =>
      'இந்த வெர்ஷன் உங்களிடம் உள்ள வெர்ஷனுடன் பொருந்தவில்லை என்று உங்கள் ஃபோன் சொல்கிறது. உங்கள் டேட்டா பத்திரமாக இருக்கிறது. ஆப்பை அகற்றாதீர்கள், ஏனென்றால் அகற்றினால் உங்கள் டேட்டா நீக்கப்பட்டுவிடும். “Spendlight பற்றி” பக்கத்திலிருந்து இதைத் தெரிவியுங்கள்.';

  @override
  String get updatesIncompatible =>
      'இந்த வெர்ஷன் இந்த ஃபோனில் இயங்காது, அதனால் இதன் ஃபைல் நீக்கப்பட்டது. உங்களிடம் உள்ளதையே தொடர்ந்து பயன்படுத்தலாம்.';

  @override
  String get updatesBusy =>
      'உங்கள் ஃபோன் இன்னும் முந்தைய முயற்சியில் உள்ளது. ஒரு நிமிடம் காத்திருந்து, மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get settingsAbout => 'ஆப் பற்றி';

  @override
  String get live => 'கண்முன் வைத்த செலவு';

  @override
  String get liveKeep => 'கண்முன் வை';

  @override
  String get liveKeepHint => 'எவ்வளவு செலவு என்பதை நோட்டிஃபிகேஷன் காட்டும்';

  @override
  String get liveOn => 'இப்போது கண்முன் உள்ளது';

  @override
  String get liveOnHint => 'இப்போது கண்முன் உள்ளது. முடிக்கத் தட்டவும்';

  @override
  String liveToday(String name) {
    return '$name, இன்று';
  }

  @override
  String liveSpent(String spent) {
    return '$spent செலவு';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budget-இல் $spent செலவு';
  }

  @override
  String get liveEnd => 'முடி';

  @override
  String get liveShopping => 'ஷாப்பிங்';

  @override
  String get liveShoppingHint => 'இப்போதைக்கு மட்டும் ஒரு வரம்பு';

  @override
  String get liveShoppingBody =>
      'இனி நீங்கள் சேர்க்கும் செலவுகள் இதில் கணக்கிடப்படும். உங்கள் மற்ற வரம்புகள் அப்படியே இருக்கும்.';

  @override
  String get liveLimit => 'இப்போதைய வரம்பு';

  @override
  String get liveShows =>
      'நீங்கள் வேறு ஆப்களைப் பயன்படுத்தும்போது ஒரு நோட்டிஃபிகேஷன் இதைக் காட்டும், Spendlight லாக் ஆகியிருந்தாலும். உங்கள் திரையைப் பார்க்கும் யாரும் இதைப் படிக்கலாம். அப்போது இது உங்கள் என்க்ரிப்ட் செய்யப்பட்ட டேட்டாவுக்கு வெளியே இருக்கும்.';

  @override
  String liveEndsAfter(String date) {
    return '“முடி” என்பதைத் தட்டினால் அல்லது ஸ்வைப் செய்து நீக்கினால் இது முடியும், $date முடிந்ததும் தானாகவே முடியும்.';
  }

  @override
  String get liveEndsTonight =>
      '“முடி” என்பதைத் தட்டினால் அல்லது ஸ்வைப் செய்து நீக்கினால் இது முடியும், நள்ளிரவில் தானாகவே முடியும்.';

  @override
  String get liveLock => 'லாக் ஸ்கிரீனில் காட்டு';

  @override
  String get liveLockHint =>
      'இல்லையெனில் ஃபோன் லாக் ஆகியிருக்கும்போது இது தெரியாது';

  @override
  String get liveReplaces => 'இப்போது கண்முன் உள்ளது இதனால் முடிந்துவிடும்.';

  @override
  String get liveAppHides =>
      '“அமைப்புகள்” பகுதியில் “தொகைகளை மறை” ஆனில் உள்ளது, அதனால் தொகைகள் காட்டப்படாது.';

  @override
  String get liveBlocked =>
      'Spendlight இதைக் காட்ட உங்கள் ஃபோன் அனுமதிக்கவில்லை. ஃபோன் அமைப்புகளில் நோட்டிஃபிகேஷனை அனுமதித்து, மீண்டும் முயலவும்.';

  @override
  String get liveOver =>
      'இது முடிந்துவிட்டது, அதனால் கண்முன் வைக்க எதுவும் இல்லை.';

  @override
  String get numberKeys => 'எண் பட்டன்கள்';

  @override
  String get typeLine => 'ஒரே வரியில் எழுது';

  @override
  String get lineExample => 'டீ 20';

  @override
  String get lineLabel => 'என்ன வாங்கினீர்கள், எவ்வளவு';

  @override
  String get lineUsual => 'தட்டியதும் சேர்ந்துவிடும்';

  @override
  String get lineOther => 'வேறு வகையா?';

  @override
  String get lineNewWord =>
      'புதிய சொல். அதன் வகையைத் தட்டிச் சேமியுங்கள், அது நினைவில் இருக்கும்.';

  @override
  String get lineNeedsAmount => 'சேமிக்க, தொகையை எழுதுங்கள்';

  @override
  String lineUnclear(String sign) {
    return 'இதில் எது தொகை? அதன் முன் $sign எழுதுங்கள்.';
  }

  @override
  String get allCategories => 'எல்லாம்';

  @override
  String get split => 'பிரி';

  @override
  String get startWithout => 'கணக்கு இல்லாமல் தொடங்கு';

  @override
  String get lastStep => 'கடைசிப் படி';

  @override
  String get protectTitle => 'உங்கள் பண விவரங்களைப் பாதுகாக்கவும்';

  @override
  String get protectBody =>
      'இந்த ஆப்புக்கு லாக் இருப்பது நல்லது. தொகைகள் உங்களுக்கு மட்டுமே தெரியும்.';

  @override
  String get fingerprintOrFace => 'கைரேகை அல்லது முகம்';

  @override
  String get fingerprintHint => 'தொட்டதும் திறக்கும்';

  @override
  String digitPin(int digits) {
    return '$digits இலக்க PIN';
  }

  @override
  String get digitPinHint => 'கைரேகை வேலை செய்யாதபோது';

  @override
  String get turnOnLock => 'லாக்கை ஆன் செய்';

  @override
  String get touchOrPin => 'சென்சாரைத் தொடுங்கள் அல்லது PIN-ஐ உள்ளிடுங்கள்';

  @override
  String get homeUsual => 'அடிக்கடி வாங்குவதைக் காட்டு';

  @override
  String get homeUsualHint =>
      'பெயரும் விலையும் சேர்த்து மூன்று வரை, ஒரே தட்டலில் சேர்க்க';

  @override
  String get homeWithoutPin => 'PIN இல்லாமல் சேர்';

  @override
  String get homeWithoutPinHint =>
      'அப்போது அன்லாக் செய்த இந்த ஃபோனை வைத்திருக்கும் யாரும் இங்கே செலவு சேர்க்கலாம், ஆனால் Spendlight-ஐத் திறக்க முடியாது';

  @override
  String get homeAdded => 'சேர்க்கப்பட்டது';

  @override
  String homeAddedWhat(String what) {
    return 'சேர்க்கப்பட்டது: $what';
  }

  @override
  String get homeWaiting => 'மீதம், புதிய செலவுகள் இல்லாமல்';

  @override
  String get homeAddHow => 'என்ன, எவ்வளவு என்று எழுதவும்';

  @override
  String get homeAddPick => 'சேமிக்க அதன் வகையைத் தட்டவும்';

  @override
  String homeAddOn(String category) {
    return '$category, இன்று';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செலவுகள் சேர்க்கப்பட்டன',
      one: '1 செலவு சேர்க்கப்பட்டது',
      zero: '0 செலவுகள் சேர்க்கப்பட்டன',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'ஹோம் ஸ்கிரீனில் சேர்த்த ஒரு செலவைப் படிக்க முடியவில்லை. அதை மீண்டும் சேர்க்கவும்.';

  @override
  String liveWaiting(String text) {
    return '$text, புதிய செலவுகள் இல்லாமல்';
  }

  @override
  String get cloudHow => 'இது எப்படித் திறக்க வேண்டும்?';

  @override
  String get cloudHowBody => 'ஒவ்வொரு புதிய ஃபோனிலும் இது ஒருமுறை தேவைப்படும்.';

  @override
  String get cloudHowRow => 'இது எப்படித் திறக்கும்';

  @override
  String get cloudPinEasy => 'நினைவில் வைக்க எளிது';

  @override
  String get cloudPinOpens =>
      'உங்கள் Google கணக்கும் இந்த PIN-உம் இருந்தால் திறக்கும்';

  @override
  String get cloudPinLost => 'மறந்துவிட்டதா? ஆப்பிலேயே ரீசெட் செய்யலாம்';

  @override
  String get cloudPinSeen =>
      'பேக்கப்பை நடத்துபவர்கள் நினைத்தால் இதைத் திறக்க முடியும்';

  @override
  String get cloudPinPhones =>
      'முதலில் உங்கள் மற்ற ஃபோன்களில் Spendlight-ஐ அப்டேட் செய்யுங்கள். யாராவது புதிய PIN கேட்டால், பழைய பதிப்பால் உங்களுக்குச் சொல்ல முடியாது.';

  @override
  String get cloudPasswordStrong => 'மிக வலுவானது';

  @override
  String get cloudPasswordOnly =>
      'பாஸ்வேர்டு இல்லாமல் யாராலும் திறக்க முடியாது';

  @override
  String get cloudPasswordLost =>
      'மறந்தால் போனதுதான், யாராலும் ரீசெட் செய்ய முடியாது';

  @override
  String get cloudOnlyPassword =>
      'இப்போது பாஸ்வேர்டு மட்டுமே சாத்தியம். வேறொரு நாள் மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudPin => 'உங்கள் பேக்கப் PIN';

  @override
  String cloudPinBody(int digits) {
    return 'பேக்கப்புக்கு நீங்கள் தேர்ந்தெடுத்த $digits இலக்கங்கள்';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other:
          'பல முறை தவறான PIN உள்ளிடப்பட்டது. $hours மணி நேரத்துக்குப் பிறகு மீண்டும் முயற்சி செய்யுங்கள்.',
      one: 'பல முறை தவறான PIN உள்ளிடப்பட்டது. 1 மணி நேரத்துக்குப் பிறகு மீண்டும் முயற்சி செய்யுங்கள்.',
      zero: 'பல முறை தவறான PIN உள்ளிடப்பட்டது. இப்போது மீண்டும் முயற்சி செய்யுங்கள்.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 முறை தவறான PIN உள்ளிடப்பட்டது. இந்த PIN இனி எதையும் திறக்காது, அதனால் புதிய PIN தேவை.';

  @override
  String cloudPinBusy(String time) {
    return 'வேறொரு ஃபோன் பேக்கப்பைத் திறக்க முயற்சி செய்கிறது. காத்திருங்கள்: $time.';
  }

  @override
  String get cloudPinBusyOften =>
      'வேறொரு ஃபோன் மீண்டும் மீண்டும் பேக்கப்பைத் திறக்க முயற்சி செய்கிறது. பிறகு வாருங்கள்.';

  @override
  String get cloudBusyLock =>
      'வேறொரு ஃபோன் பேக்கப்பைத் திறக்க முயற்சி செய்கிறது. 2 நிமிடங்களுக்குப் பிறகு மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudPinForgot => 'பேக்கப் PIN மறந்ததா?';

  @override
  String get cloudHasPhone => 'பேக்கப் உள்ள ஃபோன் உங்களிடம் இருக்கிறது';

  @override
  String cloudHasPhoneBody(String path) {
    return 'அந்த ஃபோனில்: $path. பழைய PIN தேவையில்லை, உங்கள் விரல் அல்லது ஆப்பின் PIN போதும்.';
  }

  @override
  String get cloudNoPhone => 'பேக்கப் உள்ள ஃபோன் உங்களிடம் இல்லை';

  @override
  String get cloudNoPhoneBody =>
      'இங்கே புதிய PIN கேளுங்கள். 3 நாட்களுக்குப் பிறகு அதைத் தேர்ந்தெடுக்கலாம்.';

  @override
  String get cloudNoPhoneTold =>
      'அதுவரை இந்த பேக்கப் உள்ள உங்கள் மற்ற ஃபோன்களுக்குத் தெரிவிக்கப்படும், அவற்றிலிருந்து இதை நிறுத்தலாம்.';

  @override
  String get cloudAskPin => 'புதிய PIN கேளுங்கள்';

  @override
  String get cloudShutNote =>
      '10 முறை தவறான PIN உள்ளிட்டால், பேக்கப் ஒரு நாள் திறக்காது.';

  @override
  String get cloudAsked => 'புதிய PIN கேட்டிருக்கிறீர்கள்';

  @override
  String cloudAskedFrom(String moment) {
    return 'இந்த நேரத்திலிருந்து தேர்ந்தெடுக்கலாம்: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 நாட்கள் முடிந்தன. முதலில் பேக்கப்பில் என்ன இருக்கிறது என்று பார்ப்பீர்கள், பிறகு புதிய PIN-ஐத் தேர்ந்தெடுப்பீர்கள்.';

  @override
  String get cloudChoosePin => 'புதிய PIN-ஐத் தேர்ந்தெடு';

  @override
  String get cloudAskedStopped =>
      'இந்த பேக்கப் உள்ள வேறொரு ஃபோன் இதை நிறுத்திவிட்டது. நீங்கள் மீண்டும் கேட்கலாம்.';

  @override
  String cloudAskedOther(String moment) {
    return 'வேறொரு ஃபோன் ஏற்கனவே புதிய PIN-க்காகக் காத்திருக்கிறது. கேட்டது: $moment. இங்கே கேட்டால், அந்த ஃபோன் மீண்டும் தொடங்க வேண்டும்.';
  }

  @override
  String get cloudAskedReplaced =>
      'அதன் பிறகு வேறொரு ஃபோன் புதிய PIN கேட்டது, அதனால் உங்கள் 3 நாட்கள் இனி கணக்கில் வராது.';

  @override
  String get cloudAskedOver =>
      'நீங்கள் கேட்ட பிறகு யாரோ புதிய PIN-ஐ அமைத்துள்ளார்கள். அது நீங்கள்தான் என்றால், திரும்பிச் சென்று அதை உள்ளிடுங்கள்.';

  @override
  String get cloudIsYours => 'இது உங்கள் பேக்கப்பா?';

  @override
  String get cloudIsYoursBody =>
      'தேதிகளையும் எண்களையும் பாருங்கள். உங்கள் Google கணக்கு உள்ள வேறு யாராவது இங்கே வேறொரு பேக்கப்பை வைத்திருக்கலாம்.';

  @override
  String get cloudIsMine => 'ஆம், என்னுடையது';

  @override
  String get cloudNotMine => 'இல்லை, என்னுடையதல்ல';

  @override
  String get cloudOpensNothing =>
      'இது எந்த பேக்கப்பையும் திறக்கவில்லை. கிளவுட் பேக்கப்பை நீக்கிவிட்டுப் புதியதைத் தொடங்குங்கள்.';

  @override
  String get cloudNewPin => 'பேக்கப் PIN';

  @override
  String get cloudPinChanged => 'பேக்கப் PIN அமைக்கப்பட்டது';

  @override
  String get cloudUnsurePin =>
      'முக்கியமான நேரத்தில் இணைப்பு துண்டிக்கப்பட்டது. இப்போது பழைய PIN செல்லுபடியாகலாம், அல்லது புதியது செல்லுபடியாகலாம். இன்டர்நெட் வந்ததும் மீண்டும் முயற்சி செய்யுங்கள்.';

  @override
  String get cloudUnchecked => 'உங்கள் புதிய PIN இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get cloudUncheckedBody =>
      'இது பேக்கப்பைத் திறக்கிறதா என்று இந்த ஃபோனால் இன்னும் பார்க்க முடியவில்லை. அதுவரை பழைய PIN அல்லது பாஸ்வேர்டை நினைவில் வையுங்கள்.';

  @override
  String get cloudCheckNow => 'இப்போது சரிபார்';

  @override
  String get cloudPinFailed =>
      'புதிய PIN பேக்கப்பைத் திறக்கவில்லை. இப்போதே வேறு PIN அல்லது பாஸ்வேர்டைத் தேர்ந்தெடுங்கள், இல்லையென்றால் எந்தப் புதிய ஃபோனாலும் இதைத் திறக்க முடியாது.';

  @override
  String get cloudPinUndone =>
      'PIN-ஐ அமைக்க முடியவில்லை. உங்கள் பேக்கப் பாஸ்வேர்டே இன்னும் செல்லுபடியாகும்.';

  @override
  String get cloudPinTaken =>
      'அதே நேரத்தில் வேறு யாரோ இந்த PIN-ஐ முயற்சி செய்தார்கள், அதனால் இது பாதுகாப்பானதல்ல. வேறொன்றைத் தேர்ந்தெடுங்கள்.';

  @override
  String get cloudForeign =>
      'உங்கள் சாவி இல்லாத யாரோ பேக்கப்பின் PIN-ஐ அமைத்திருக்கிறார்கள். அதை அகற்ற உங்கள் சொந்த PIN-ஐத் தேர்ந்தெடுங்கள்.';

  @override
  String get cloudForeignGo => 'மற்ற லாக்கை அகற்று';

  @override
  String get cloudForeignBody =>
      'இப்போது செல்லுபடியாகும் PIN உங்கள் பேக்கப்பின் சாவி இல்லாமல் அமைக்கப்பட்டது, அதாவது பேக்கப் உள்ள ஃபோனிலிருந்து அல்ல. இந்த ஃபோனால் அதை அகற்றி உங்களுடையதை அமைக்க முடியும். உங்கள் பேக்கப்கள் அப்படியே இருக்கும். உங்கள் Google கணக்கின் பாஸ்வேர்டையும் மாற்றுங்கள்.';

  @override
  String get cloudWish => 'யாரோ புதிய பேக்கப் PIN கேட்டிருக்கிறார்கள்';

  @override
  String cloudWishBody(String asked, String due) {
    return 'கேட்டது: $asked\nஉங்கள் பேக்கப் இந்த நேரத்திலிருந்து திறக்கும்: $due\nஅது நீங்கள் இல்லையென்றால், இதை நிறுத்தி, உங்கள் Google கணக்கின் பாஸ்வேர்டை மாற்றுங்கள்.';
  }

  @override
  String get cloudWishStop => 'இதை நிறுத்து';

  @override
  String get cloudWishStopped => 'நிறுத்தப்பட்டது. PIN அப்படியே இருக்கும்.';

  @override
  String get cloudOther => 'பேக்கப் இப்போது வேறு விதமாகத் திறக்கிறது';

  @override
  String get cloudOtherBody =>
      'இதன் PIN அல்லது பாஸ்வேர்டு வேறொரு ஃபோனில் மாற்றப்பட்டது. அது நீங்களா?';

  @override
  String get cloudOtherYes => 'ஆம், நான்தான்';

  @override
  String get cloudOtherNo => 'இல்லை, புதியதைத் தேர்ந்தெடு';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count முறை தவறான PIN உள்ளிடப்பட்டது',
      one: '1 முறை தவறான PIN உள்ளிடப்பட்டது',
      zero: '$count முறை தவறான PIN உள்ளிடப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'உங்கள் பேக்கப்பைத் திறக்க முயன்ற வேறொரு ஃபோனில். அது நீங்கள் இல்லையென்றால், PIN-ஐ மாற்றுங்கள்.';

  @override
  String get occasionsAll => 'எல்லாத் தேதிகளும்';

  @override
  String occasionsAllBody(String year) {
    return 'பண்டிகைகளும் உங்கள் விசேஷங்களும், $year வரை';
  }

  @override
  String get festivalsFilled => 'தேதிகள் தானாகவே வரும்';

  @override
  String get festivalsFilledBody =>
      'Event Counter பயன்படுத்தும் அதே சரிபார்த்த பட்டியலிலிருந்து';

  @override
  String get festivalsWhose => 'எந்தப் பண்டிகைகள்';

  @override
  String get festivalsWhoseBody =>
      'யாருடைய பண்டிகைகள் வர வேண்டும் எனத் தேர்ந்தெடுங்கள். நீங்களே திட்டமிட்டவை எப்போதும் இருக்கும்.';

  @override
  String get festivalsNobody => 'எதுவும் இல்லை';

  @override
  String get festivalsNothing =>
      'நீங்கள் கொண்டாடும் பண்டிகைகளைத் தேர்ந்தெடுங்கள், அல்லது உங்கள் விசேஷத்தைச் சேருங்கள்.';

  @override
  String get festivalPlan => 'திட்டமிடு';

  @override
  String get festivalSave => 'இதற்குச் சேமி';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount திட்டம்';
  }

  @override
  String festivalAround(String date) {
    return '$date வாக்கில்';
  }

  @override
  String festivalExpected(String date) {
    return '$date, எதிர்பார்ப்பு';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள்',
      one: 'நாளை',
      zero: 'இன்று',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'போன முறை நீங்கள் செலவழித்தது';

  @override
  String get againTitle => 'மீண்டும் அதேபோல் திட்டமிடலாமா?';

  @override
  String againWith(String amount) {
    return '$amount கொண்டு திட்டமிடு';
  }

  @override
  String get againPlain => 'இவற்றைத் திட்டமிடு';

  @override
  String get againEmpty => 'காலியாகத் தொடங்கு';

  @override
  String get againNothing => 'போன முறை எதுவும் செலுத்தவில்லை';

  @override
  String againOffer(String amount) {
    return 'போன முறை $amount செலவானது. ஒவ்வொரு தொகையையும் மாற்றலாம்.';
  }

  @override
  String get againEdit => 'பெயர் அல்லது நாட்களை மாற்று';

  @override
  String againDone(String name) {
    return '$name: திட்டமிடப்பட்டது';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month வரை மாதம் $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இந்த மாதத்தையும் சேர்த்து $count மாதங்கள்.',
      one: 'இதற்கு இந்த மாதம் மட்டுமே உள்ளது.',
      zero: 'இனி மாதங்கள் இல்லை.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'இது $years ஆண்டுகளுக்கு ஒருமுறை வரும், அதனால் இப்போதே தொடங்குவது நல்லது.';
  }

  @override
  String get earlyNoBudget => 'முதலில் பட்ஜெட்டைத் தேர்ந்தெடுங்கள்';

  @override
  String get earlyNoBudgetBody =>
      'ஆப் ஒருபோதும் தானாகத் தொகையைச் சொல்லாது. உங்கள் பட்ஜெட்டிலிருந்து மாதம் எவ்வளவு ஒதுக்க வேண்டும் எனக் கணக்கிடும்.';

  @override
  String get earlyBudget => 'பட்ஜெட்டைத் தேர்ந்தெடு';

  @override
  String get earlyChange => 'தொகையை மாற்று';

  @override
  String earlySetAside(String amount, String month) {
    return '$month மாதத்துக்கு $amount ஒதுக்கி வை';
  }

  @override
  String earlyDone(String month) {
    return '$month மாதப் பங்கு ஒதுக்கப்பட்டது.';
  }

  @override
  String get earlyOtherGoal => 'இருக்கும் இலக்கைப் பயன்படுத்து';

  @override
  String earlyGoalLess(String amount) {
    return 'இலக்கு இன்னும் $amount ஆகவே உள்ளது';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'இந்த விசேஷத்துக்கு $amount தேவை.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'இதை $amount ஆக்கு';
  }

  @override
  String get earlySaved => 'இதுவரை சேமித்தது';

  @override
  String get monthFestivals => 'இந்த மாதப் பண்டிகைகள்';

  @override
  String monthFestivalsIn(String month) {
    return 'பண்டிகைகள்: $month';
  }

  @override
  String get sectionFestivals => 'பண்டிகைகள்';

  @override
  String get sectionFestivalsHint =>
      'நீங்கள் திட்டமிட்டதும், அதற்கு ஒதுக்கியதும்';

  @override
  String get festivalKept => 'ஒதுக்கியது';

  @override
  String get festivalKeep => 'ஒதுக்கி வை';

  @override
  String get festivalLikeLast => 'போன முறை போல?';

  @override
  String get festivalsKeptNote => 'பண்டிகைப் பணம் ஏற்கனவே ஒதுக்கப்பட்டது';

  @override
  String keepTitle(String name) {
    return 'ஒதுக்கி வை: $name';
  }

  @override
  String get keepBody =>
      'இது இந்த விசேஷத்தின் இலக்குக்குச் செல்லும், அதனால் இந்த மாதம் செலவழிக்க இருக்காது.';

  @override
  String keepAmount(String amount) {
    return '$amount ஒதுக்கி வை';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: சரியான தேதி $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: எதிர்பார்க்கும் தேதி $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'நீங்கள் $date எனத் திட்டமிட்டீர்கள். சரியான நாளுக்கு மாற்றலாமா?';
  }

  @override
  String get festivalMoveDo => 'தேதியை மாற்று';

  @override
  String get festivalMoveKeep => 'என் தேதியே இருக்கட்டும்';

  @override
  String festivalMoved(String name, String date) {
    return '$name: இப்போது $date';
  }

  @override
  String get festivalDayKnown =>
      'இந்த நாள் சரிபார்த்த பண்டிகைப் பட்டியலிலிருந்து வந்தது.';

  @override
  String get festivalDayExpected =>
      'இந்த நாள் எதிர்பார்ப்பு மட்டுமே, இன்னும் அறிவிக்கவில்லை, அதனால் மாறலாம்.';

  @override
  String festivalDayOpen(String date) {
    return 'இப்போது தெரிந்தது இதுதான்: $date. ஒரு நாளில் தொடங்குங்கள், பிறகு மாற்றலாம்.';
  }

  @override
  String get suggestFestivals => 'பண்டிகைகளுக்கு உதவி';

  @override
  String get suggestFestivalsHint =>
      'போன முறை செலவு, ஒதுக்க வேண்டிய பணம், சரியான நாள்';

  @override
  String get festivalsOfTelugu => 'தெலுங்கு';

  @override
  String get festivalsOfTamil => 'தமிழ்';

  @override
  String get festivalsOfKannada => 'கன்னடம்';

  @override
  String get festivalsOfMalayalam => 'மலையாளம்';

  @override
  String get festivalsOfMarathi => 'மராத்தி';

  @override
  String get festivalsOfBengali => 'வங்காளம்';

  @override
  String get festivalsOfHindi => 'இந்தி';

  @override
  String get festivalsOfSikh => 'சீக்கியர்';

  @override
  String get festivalsOfIslam => 'இஸ்லாம்';

  @override
  String get festivalsOfChristian => 'கிறிஸ்தவம்';

  @override
  String get festivalsOfBuddhist => 'பௌத்தம்';

  @override
  String get festivalsOfJain => 'சமணம்';

  @override
  String get festivalsOfIndia => 'இந்தியா முழுவதும்';

  @override
  String get festivalsOfWorld => 'உலகம் முழுவதும்';

  @override
  String get festivalUgadi => 'யுகாதி';

  @override
  String get festivalGudiPadwa => 'குடி பட்வா';

  @override
  String get festivalRamaNavami => 'ராம நவமி';

  @override
  String get festivalMahavirJayanti => 'மகாவீர் ஜெயந்தி';

  @override
  String get festivalAkshayaTritiya => 'அட்சய திருதியை';

  @override
  String get festivalBuddhaPurnima => 'புத்த பூர்ணிமா';

  @override
  String get festivalRathYatra => 'ரத யாத்திரை';

  @override
  String get festivalBonalu => 'போனாலு';

  @override
  String get festivalVaralakshmiVratam => 'வரலட்சுமி விரதம்';

  @override
  String get festivalRakshaBandhan => 'ரக்ஷா பந்தன்';

  @override
  String get festivalJanmashtami => 'கிருஷ்ண ஜெயந்தி';

  @override
  String get festivalHartalikaTeej => 'ஹர்தாலிகா தீஜ்';

  @override
  String get festivalGaneshChaturthi => 'விநாயகர் சதுர்த்தி';

  @override
  String get festivalBathukamma => 'பதுக்கம்மா';

  @override
  String get festivalNavratri => 'நவராத்திரி';

  @override
  String get festivalDurgaPuja => 'துர்கா பூஜை';

  @override
  String get festivalDasara => 'தசரா';

  @override
  String get festivalKarwaChauth => 'கர்வா சௌத்';

  @override
  String get festivalDiwali => 'தீபாவளி';

  @override
  String get festivalBhaiDooj => 'பாய் தூஜ்';

  @override
  String get festivalChhathPuja => 'சத் பூஜை';

  @override
  String get festivalGuruNanakJayanti => 'குரு நானக் ஜெயந்தி';

  @override
  String get festivalGuruGobindSinghJayanti => 'குரு கோவிந்த் சிங் ஜெயந்தி';

  @override
  String get festivalVasantPanchami => 'வசந்த பஞ்சமி';

  @override
  String get festivalMahaShivaratri => 'மகா சிவராத்திரி';

  @override
  String get festivalHoli => 'ஹோலி';

  @override
  String get festivalSankranti => 'மகர சங்கராந்தி';

  @override
  String get festivalPongal => 'பொங்கல்';

  @override
  String get festivalTamilNewYear => 'தமிழ்ப் புத்தாண்டு';

  @override
  String get festivalVishu => 'விஷு';

  @override
  String get festivalVaisakhi => 'வைசாகி';

  @override
  String get festivalPohelaBoishakh => 'பொய்லா பொய்ஷாக்';

  @override
  String get festivalOnam => 'ஓணம்';

  @override
  String get festivalRamadan => 'ரமலான்';

  @override
  String get festivalEidAlFitr => 'ஈதுல் ஃபித்ர்';

  @override
  String get festivalEidAlAdha => 'பக்ரீத்';

  @override
  String get festivalAshura => 'முஹர்ரம்';

  @override
  String get festivalMilad => 'மிலாது நபி';

  @override
  String get festivalGoodFriday => 'புனித வெள்ளி';

  @override
  String get festivalEaster => 'ஈஸ்டர்';

  @override
  String get festivalLunarNewYear => 'சீனப் புத்தாண்டு';

  @override
  String get festivalHanukkah => 'ஹனுக்கா';

  @override
  String get festivalParsiNewYear => 'பார்சி புத்தாண்டு';

  @override
  String get festivalMothersDay => 'அன்னையர் தினம்';

  @override
  String get festivalFathersDay => 'தந்தையர் தினம்';

  @override
  String get festivalNewYear => 'புத்தாண்டு';

  @override
  String get festivalRepublicDay => 'குடியரசு தினம்';

  @override
  String get festivalValentinesDay => 'காதலர் தினம்';

  @override
  String get festivalWomensDay => 'மகளிர் தினம்';

  @override
  String get festivalAmbedkarJayanti => 'அம்பேத்கர் ஜெயந்தி';

  @override
  String get festivalMaharashtraDay => 'மகாராஷ்டிர தினம்';

  @override
  String get festivalTelanganaDay => 'தெலங்கானா உதய தினம்';

  @override
  String get festivalIndependenceDay => 'சுதந்திர தினம்';

  @override
  String get festivalTeachersDay => 'ஆசிரியர் தினம்';

  @override
  String get festivalKannadaRajyotsava => 'கன்னட ராஜ்யோத்சவம்';

  @override
  String get festivalKeralaPiravi => 'கேரள தினம்';

  @override
  String get festivalChildrensDay => 'குழந்தைகள் தினம்';

  @override
  String get festivalChristmas => 'கிறிஸ்துமஸ்';

  @override
  String get festivalMedaramJatara => 'மேடாரம் ஜாத்ரா';

  @override
  String get festivalMahamaham => 'மகாமகம்';

  @override
  String get festivalMahamastakabhisheka => 'மகாமஸ்தகாபிஷேகம்';

  @override
  String get festivalKumbhHaridwar => 'கும்பமேளா, ஹரித்வார்';

  @override
  String get festivalKumbhNashik => 'கும்பமேளா, நாசிக்';

  @override
  String get festivalKumbhPrayagraj => 'கும்பமேளா, பிரயாக்ராஜ்';

  @override
  String get festivalKumbhUjjain => 'கும்பமேளா, உஜ்ஜயினி';

  @override
  String get festivalPushkaraluBhima => 'பீமா புஷ்கரம்';

  @override
  String get festivalPushkaraluGanga => 'கங்கா புஷ்கரம்';

  @override
  String get festivalPushkaraluGodavari => 'கோதாவரி புஷ்கரம்';

  @override
  String get festivalPushkaraluKaveri => 'காவேரி புஷ்கரம்';

  @override
  String get festivalPushkaraluKrishna => 'கிருஷ்ணா புஷ்கரம்';

  @override
  String get festivalPushkaraluNarmada => 'நர்மதா புஷ்கரம்';

  @override
  String get festivalPushkaraluPranahita => 'பிராணஹிதா புஷ்கரம்';

  @override
  String get festivalPushkaraluPushkaravahini => 'புஷ்கரவாஹினி புஷ்கரம்';

  @override
  String get festivalPushkaraluSaraswati => 'சரஸ்வதி புஷ்கரம்';

  @override
  String get festivalPushkaraluSindhu => 'சிந்து புஷ்கரம்';

  @override
  String get festivalPushkaraluTungabhadra => 'துங்கபத்ரா புஷ்கரம்';

  @override
  String get festivalPushkaraluYamuna => 'யமுனா புஷ்கரம்';

  @override
  String liveOf(String budget) {
    return '$budget-இல்';
  }

  @override
  String get liveSpentWord => 'செலவு';

  @override
  String liveOverBy(String amount) {
    return '$amount அதிகம்';
  }

  @override
  String liveNext(String cost) {
    return 'அடுத்து: $cost';
  }

  @override
  String get liveDetails => 'கடைசி செலவுகளைக் காட்டு';

  @override
  String get liveDetailsHint => 'பெயரும் தொகையும் சேர்த்து, மூன்று வரை';

  @override
  String get liveDetailsNextHint =>
      'பெயரும் தொகையும் சேர்த்து மூன்று வரை, அடுத்த செலவும்';

  @override
  String get liveWaitingRest => 'புதிய செலவுகள் இல்லாமல்';

  @override
  String get widgetAdd => 'சேர்';

  @override
  String get widgetTodayAbout => 'இன்று இன்னும் எவ்வளவு செலவழிக்கலாம்';

  @override
  String get widgetBill => 'அடுத்த பில்';

  @override
  String get widgetBillAbout => 'அங்கேயே கட்டியதாகக் குறிக்கலாம்';

  @override
  String get widgetQuick => 'விரைவாகச் சேர்';

  @override
  String get widgetQuickAbout => 'வழக்கமான நான்கு வகைச் செலவுகள்';

  @override
  String get widgetGoalsAbout => 'ஒவ்வொரு இலக்கும் எதுவரை வந்துள்ளது';

  @override
  String get widgetOccasion => 'பண்டிகை அல்லது பயணம்';

  @override
  String get widgetOccasionAbout => 'மீதமுள்ள நாட்களும் பட்ஜெட்டும்';

  @override
  String get widgetWeek => 'இந்த வாரம்';

  @override
  String get widgetWeekAbout => 'ஏழு நாட்கள், சிறிய பட்டைகளாக';

  @override
  String get widgetFestivals => 'இந்த மாதப் பண்டிகைகள்';

  @override
  String get widgetFestivalsAbout => 'தேதியும் பட்ஜெட்டும் சேர்த்து';

  @override
  String get widgetWhere => 'பணம் எங்கே போனது';

  @override
  String get widgetWhereAbout => 'எதற்கு அதிகம் செலவானது';

  @override
  String widgetWhereIn(String month) {
    return 'பணம் எங்கே போனது: $month';
  }

  @override
  String get widgetSplit => 'கொடுக்கல் வாங்கல்';

  @override
  String get widgetSplitAbout => 'யார் யாருக்குத் தர வேண்டும்';

  @override
  String get widgetLoan => 'கடன்';

  @override
  String get widgetLoanAbout => 'எவ்வளவு கடன் பாக்கி';

  @override
  String get widgetSlim => 'மெல்லிய பட்டை';

  @override
  String get widgetSlimAbout => 'மீதம், நிறைந்த ஹோம் ஸ்கிரீனுக்கு';

  @override
  String get widgetTapToSee => 'பார்க்கத் தட்டுங்கள்';

  @override
  String widgetLeftOf(String amount) {
    return '$amount-இல் மீதம்';
  }

  @override
  String get widgetOverToday => 'இன்று கூடுதல் செலவு';

  @override
  String get widgetBillNone => 'பாக்கி பில் இல்லை';

  @override
  String get widgetPaidAsk => 'கட்டிவிட்டீர்களா?';

  @override
  String get widgetGotIt => 'கிடைத்தது';

  @override
  String get widgetGotAsk => 'பணம் கிடைத்ததா?';

  @override
  String get widgetGaveAsk => 'திருப்பிக் கொடுத்தீர்களா?';

  @override
  String get widgetWaits => 'Spendlight-ஐத் திறந்ததும் சேரும்';

  @override
  String get widgetUncounted => 'புதிய செலவுகள் இல்லாமல்';

  @override
  String get widgetGoalsNone => 'இன்னும் இலக்கு இல்லை';

  @override
  String get widgetOccasionNone => 'இன்னும் திட்டம் இல்லை';

  @override
  String get widgetPlan => 'திட்டமிடு';

  @override
  String get widgetSplitNone => 'யாருக்கும் பாக்கி இல்லை';

  @override
  String get widgetLoanNone => 'கடன் இல்லை';

  @override
  String widgetLoanNext(String date) {
    return 'அடுத்த தவணை: $date';
  }

  @override
  String get widgetWhich => 'எதைக் காட்ட வேண்டும்?';

  @override
  String get widgetNextOne => 'அடுத்து வருவது';

  @override
  String get widgetNextOneHint => 'ஒன்று முடிந்ததும் தானாக மாறும்';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவுகள் சேர்ந்தன',
      one: '1 பதிவு சேர்ந்தது',
      zero: '0 பதிவுகள் சேர்ந்தன',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'பேக்கப் இயங்குகிறது';

  @override
  String get cloudNoneTitle => 'இங்கே இன்னும் பேக்கப் இல்லை';

  @override
  String get cloudLooking => 'உங்கள் பேக்கப் தேடப்படுகிறது';

  @override
  String get linkAsk => 'இதை Event Counter-இல் காட்டலாமா?';

  @override
  String get linkAskBody =>
      'அப்போது அது உங்கள் நிகழ்வுகளுடன் பட்ஜெட்டையும், பில், கடன், இலக்கு நாட்களையும் காட்டும். உங்கள் PIN இல்லாமலே காட்ட முடியும். ‘அமைப்புகள்’ பகுதியில் மாற்றலாம்.';

  @override
  String get linkAskAll => 'ஆம், தொகையுடன்';

  @override
  String get linkAskDates => 'பெயர், நாள் மட்டும்';

  @override
  String get linkAskNo => 'காட்ட வேண்டாம்';

  @override
  String get receiptWaits => 'கிடைத்தது. சேர்க்க Spendlight-ஐத் திறக்கவும்.';

  @override
  String get receiptFailed =>
      'பணம் செலுத்தப்படவில்லை, அதனால் எதுவும் சேர்க்கவில்லை.';

  @override
  String get receiptCameIn => 'இது உங்களுக்கு வந்த பணம், அதனால் சேர்க்கவில்லை.';

  @override
  String get receiptUnclear => 'தொகையைச் சரியாகப் படிக்க முடியவில்லை';

  @override
  String get receiptUnclearBody => 'Spendlight-ஐத் திறந்து நீங்களே எழுதுங்கள்.';

  @override
  String get receiptByCard =>
      'கிரெடிட் கார்டில் செலுத்தியது. இது கார்டு பில்லில் வரும், அதனால் சேர்க்கவில்லை.';

  @override
  String get receiptCount => 'இருந்தாலும் சேர்';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'சேர்க்கப்பட்டது';

  @override
  String get billOnce => 'ஒரு முறை';

  @override
  String get billTimes => 'எத்தனை முறை';

  @override
  String billTimesCount(int count) {
    return '$count முறை';
  }

  @override
  String get billTimesOpen => 'நான் நிறுத்தும் வரை';

  @override
  String get addPaid => 'செலுத்தியது';

  @override
  String get addPlanned => 'செலுத்த வேண்டியது';

  @override
  String get planPayment => 'கட்டணத் திட்டம்';

  @override
  String get paysBill => 'பில் கட்டணம்';

  @override
  String get paysBillWhich => 'இது எந்த பில்?';

  @override
  String paysBillBody(String name) {
    return 'பிறகு அது குறிக்கப்படும். அடுத்த முறை $name ரசீதைப் பகிரும்போது இது தானாக நடக்கும்.';
  }

  @override
  String get goalDelete => 'இந்த இலக்கை நீக்கு';

  @override
  String get goalDeleteBody =>
      'தவறாக உருவாக்கிய இலக்கிற்கு. அதன் வரலாறும் நீங்கும், ஒதுக்கிய பணம் வந்த மாதங்களுக்கே திரும்பும்.';

  @override
  String goalDeleted(String name) {
    return '$name நீக்கப்பட்டது';
  }

  @override
  String get goalDeletePaid =>
      'இந்த இலக்கிலிருந்து ஏதோ செலுத்தப்பட்டுள்ளது, அதனால் முடிக்க மட்டுமே முடியும்.';

  @override
  String get tabHome => 'முகப்பு';

  @override
  String get tabComing => 'வருபவை';

  @override
  String paceUnder(String amount) {
    return 'திட்டத்தை விட $amount குறைவு';
  }

  @override
  String paceOver(String amount) {
    return 'திட்டத்தை விட $amount அதிகம்';
  }

  @override
  String get stillSpend => 'இன்னும் எவ்வளவு செலவிடலாம்';

  @override
  String amountOver(String amount) {
    return '$amount அதிகம்';
  }

  @override
  String get friends => 'நண்பர்கள்';

  @override
  String get friendsNone => 'நண்பர்களுடன் பில்லைப் பகிருங்கள்';

  @override
  String get friendsHint =>
      'சாப்பாடு, பயணம், பெட்ரோல், யார் யாருக்குத் தர வேண்டும்';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கட்டணங்கள்',
      one: '1 கட்டணம்',
      zero: '0 கட்டணங்கள்',
    );
    return 'அடுத்த சம்பளத்துக்கு முன் $_temp0, மொத்தம் $amount';
  }

  @override
  String get comingNone =>
      'அடுத்த சம்பளத்துக்கு முன் இனி எதுவும் கட்ட வேண்டியதில்லை';

  @override
  String get planPay => 'உங்கள் சம்பளம்';

  @override
  String get planPayments => 'பில்கள்';

  @override
  String get planLater => 'பிறகுக்காக';

  @override
  String get planAllPlaced => 'ஒவ்வொரு ரூபாய்க்கும் இடம் உண்டு';

  @override
  String planFree(String amount) {
    return '$amountக்கு இன்னும் இடமில்லை';
  }

  @override
  String planTooMuch(String amount) {
    return 'இருப்பதை விட $amount அதிகம் திட்டமிடப்பட்டுள்ளது';
  }

  @override
  String planSoFar(String amount) {
    return 'இதுவரை $amount செலவு';
  }

  @override
  String get lineNewChoose => 'புதிய சொல்: வகையைத் தேர்ந்தெடுங்கள்';

  @override
  String get notifications => 'அறிவிப்புகள்';

  @override
  String get notificationsAllowed => 'இந்த போனில் ஆனில் உள்ளது';

  @override
  String get notificationsBlocked =>
      'இந்த போனில் ஆஃபில் உள்ளது. ஆன் செய்யத் தட்டுங்கள்.';

  @override
  String get receiptsSetting => 'பகிர்ந்த ரசீதுகள்';

  @override
  String get receiptsSettingHint =>
      'பேமெண்ட் ஸ்கிரீன்ஷாட்டை Spendlight உடன் பகிருங்கள், என்ன சேர்ந்தது என்று சொல்லும்';

  @override
  String linkPlanned(String name) {
    return '$name: திட்டமிடப்பட்டது';
  }

  @override
  String get linkBack => 'Event Counter-க்கு';

  @override
  String get saveSoon => 'இந்த மாதம் ஒதுக்க வேண்டியவை';

  @override
  String saveBy(String date) {
    return '$dateக்குள் தேவை';
  }

  @override
  String get receiptKnown => 'இது முன்பே சேர்க்கப்பட்டது, எதுவும் மாறவில்லை.';

  @override
  String get addReceived => 'வந்தது';

  @override
  String get dueChoose => 'தேர்வு செய்க';

  @override
  String get incomeRepeats => 'ஒவ்வொரு மாதமும்';

  @override
  String get incomeRepeatsHint => 'மாதம் தொடங்கும்போது தானாகச் சேரும்';

  @override
  String get autoMonths => 'மாதங்கள் தானாகத் தொடங்கட்டும்';

  @override
  String get autoMonthsHint => 'முந்தைய மாத பில்களுடன்';

  @override
  String monthBegan(String month) {
    return '$month முந்தைய மாத பில்களுடன் தொடங்கிவிட்டது';
  }

  @override
  String get monthBeganHint => 'இப்போது மாறிய தொகைகளை மாற்றுங்கள்.';

  @override
  String get monthBeganLook => 'பில்களைப் பார்க்க';

  @override
  String get monthBeganOk => 'எல்லாம் சரி';

  @override
  String oldBills(String month, String names) {
    return '$month மாதத்தில் டிக் செய்யாதவை: $names';
  }

  @override
  String get oldBillsHint =>
      'இவை செலுத்தப்பட்டனவா? EMI டிக் செய்தால்தான் கடன் குறையும்.';

  @override
  String get oldBillsPaid => 'எல்லாம் செலுத்தியாச்சு';

  @override
  String get oldBillsLook => 'இவற்றைப் பார்க்க';

  @override
  String get cardDueAsk => 'இந்த மாத நிலுவையை உள்ளிடுக';

  @override
  String get cardDue => 'இந்த மாத நிலுவை';

  @override
  String get cardDueWhole => 'கார்டின் முழு நிலுவை';

  @override
  String get cardDueTick =>
      'இந்த கார்டு பில்லில் உள்ளவற்றை டிக் செய்க. அவை ஏற்கெனவே கணக்கில் உள்ளதால் கழிக்கப்படும்.';

  @override
  String cardDueCounts(String amount) {
    return 'இந்த பில்லாக $amount கணக்கிடப்படும்';
  }

  @override
  String get cardDueTooMuch => 'டிக் செய்த தொகை நிலுவையைவிட அதிகம்.';

  @override
  String cardDueLast(String amount) {
    return 'கடந்த மாதம்: $amount';
  }

  @override
  String get categoryCare => 'தனிநபர் பராமரிப்பு';

  @override
  String incomeAgain(String name) {
    return '$name கடந்த மாதமும் வந்தது.';
  }

  @override
  String get incomeAgainYes => 'ஒவ்வொரு மாதமும் சேர்';

  @override
  String get family => 'குடும்பம்';

  @override
  String get familyHint => 'பணம் யாருக்காகச் செலவாகிறது';

  @override
  String get familyEmpty => 'உங்கள் குடும்பத்தில் யார் யார் இருக்கிறார்கள்?';

  @override
  String get familyEmptyBody =>
      'ஒருமுறை சேருங்கள், ஒவ்வொருவருக்கும் மாதம் எவ்வளவு ஆகிறது என்று பாருங்கள்.';

  @override
  String get familyAdd => 'ஒருவரைச் சேர்';

  @override
  String familyRemoved(String name) {
    return '$name நீக்கப்பட்டார். அவருக்கானது இப்போது அனைவருக்கும்.';
  }

  @override
  String get everyone => 'அனைவரும்';

  @override
  String get forWhom => 'இது யாருக்காக?';

  @override
  String get insightsWhat => 'எதற்காக';

  @override
  String get insightsWhom => 'யாருக்காக';

  @override
  String memberMonth(String name, String month) {
    return '$month மாதத்தில் $name: மொத்தம்';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month மாதத்தைவிட $amount குறைவு';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month மாதத்தைவிட $amount அதிகம்';
  }

  @override
  String memberNothing(String month) {
    return '$month மாதத்தில் இன்னும் எதுவும் இல்லை';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month தொடங்க $count வேலைகள்',
      one: '$month தொடங்க 1 வேலை',
      zero: '$month தொடங்க எதுவும் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இந்த மாதம் $count பில்கள், $amount',
      one: 'இந்த மாதம் 1 பில், $amount',
      zero: 'இந்த மாதம் பில் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$month மாதத்தில் டிக் செய்யவில்லை';
  }

  @override
  String get startOldPaid => 'செலுத்தியாச்சு';

  @override
  String startLeft(String amount) {
    return '$amount மீதம்';
  }

  @override
  String startOver(String amount) {
    return '$amount அதிகச் செலவு';
  }

  @override
  String startFrom(String month) {
    return '$month மாதத்திலிருந்து';
  }

  @override
  String startAdd(String month) {
    return '$month மாதத்தில் சேர்';
  }

  @override
  String startTake(String month) {
    return '$month மாதத்தில் கழி';
  }

  @override
  String get startDue => 'இந்த மாத நிலுவை எவ்வளவு?';

  @override
  String get startEnter => 'உள்ளிடு';

  @override
  String get setupMoney => 'வரவு';

  @override
  String get setupPay => 'உங்கள் சம்பளம்';

  @override
  String get setupMorePay => 'மற்றொரு சம்பளம்';

  @override
  String get setupOwnBill => 'உங்கள் சொந்த பில்';

  @override
  String get lampIn => 'வந்தது';

  @override
  String get lampOut => 'சென்றது, பில்களுடன்';

  @override
  String get overMore => 'வந்ததை விட அதிகம் சென்றது';

  @override
  String get planUnsorted => 'கார்டு பில் மற்றும் ரொக்கம்';

  @override
  String countedTwicePaid(String amount) {
    return 'ஏனெனில் $amount பில்லும் கட்டியதாக உள்ளது, அதனால் இரண்டும் கணக்கிடப்படுகின்றன.';
  }

  @override
  String get entryFor => 'யாருக்கு';

  @override
  String entryBefore(String name) {
    return 'முன்பு: $name';
  }

  @override
  String get entryChange => 'தொகையை மாற்று';

  @override
  String get addAgainShort => 'மீண்டும் சேர்';
}
