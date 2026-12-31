// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class TextsGu extends Texts {
  TextsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'Spendlight';

  @override
  String get tabMonth => 'મહિનો';

  @override
  String get tabPlan => 'પ્લાન';

  @override
  String get tabInsights => 'ખર્ચ';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get insightsEmptyTitle => 'સરખામણી માટે હજી કંઈ નથી';

  @override
  String get insightsEmptyBody =>
      'થોડા ખર્ચ ઉમેર્યા પછી અહીં દેખાશે કે પૈસા ક્યાં ગયા.';

  @override
  String get theme => 'થીમ';

  @override
  String get themeSystem => 'ફોન પ્રમાણે';

  @override
  String get themeLight => 'લાઇટ';

  @override
  String get themeDark => 'ડાર્ક';

  @override
  String get themeBlack => 'એકદમ કાળી';

  @override
  String get privacyNote =>
      'તમારો ડેટા આ ફોનમાં એન્ક્રિપ્ટ થઈને રહે છે. Spendlight માં જાહેરાત નથી અને ટ્રેકિંગ પણ નથી.';

  @override
  String get recoveryTitle => 'તમારો ડેટા ખૂલ્યો નહીં';

  @override
  String get recoverySafe => 'તે હજી આ ફોનમાં જ છે અને કંઈ બદલાયું નથી.';

  @override
  String get recoveryKeyUnavailable =>
      'ડેટાને સુરક્ષિત રાખતી ચાવી ફોને આપી નહીં. આ થોડી વાર માટે હોઈ શકે. ફરી પ્રયાસ કરો, અથવા પહેલાં ફોન રિસ્ટાર્ટ કરો.';

  @override
  String get recoveryKeyMissing =>
      'ડેટાને સુરક્ષિત રાખતી ચાવી આ ફોનમાં નથી. નવો ફોન લીધા પછી પણ આવું થાય છે.';

  @override
  String get recoveryDamaged => 'ફાઇલ કદાચ બગડી ગઈ છે.';

  @override
  String get recoveryNoRoom =>
      'ફોને Spendlight ને સેવ કરવા દીધું નહીં. મોટા ભાગે સ્ટોરેજ ભરાઈ ગયું હોય ત્યારે આવું થાય છે. તમારો ડેટા બરાબર છે. થોડી જગ્યા કરો અને ફરી પ્રયાસ કરો.';

  @override
  String get recoveryNewer =>
      'આ ડેટા Spendlight ના વધુ નવા વર્ઝનમાં સેવ થયો હતો. તેને ખોલવા માટે એપ અપડેટ કરો.';

  @override
  String get tryAgain => 'ફરી પ્રયાસ કરો';

  @override
  String get readFailedTitle => 'આ ખૂલી શક્યું નહીં';

  @override
  String get readFailedBody =>
      'તમારો ડેટા હજી ત્યાં જ છે. ફરી પ્રયાસ કરો, અથવા એપ બંધ કરીને ફરી ખોલો.';

  @override
  String get working => 'કામ ચાલુ છે';

  @override
  String get startFresh => 'નવેસરથી શરૂ કરો';

  @override
  String get startFreshTitle => 'ખાલી એપથી શરૂ કરવું છે?';

  @override
  String get startFreshBody =>
      'તમારો જૂનો ડેટા આ ફોનમાં જ રહેશે, કદાચ પછીથી ખૂલી શકે. પણ એપ તેને બતાવશે નહીં.';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get close => 'બંધ કરો';

  @override
  String get undo => 'પાછું ફેરવો';

  @override
  String get save => 'સેવ કરો';

  @override
  String get delete => 'ડિલીટ કરો';

  @override
  String get add => 'ખર્ચ ઉમેરો';

  @override
  String get previousMonth => 'પાછલો મહિનો';

  @override
  String get nextMonth => 'આગલો મહિનો';

  @override
  String dateRange(String from, String to) {
    return '$from થી $to';
  }

  @override
  String get leftToSpend => 'ખર્ચવા માટે બચ્યા';

  @override
  String get overPlan => 'પ્લાન કરતાં વધુ';

  @override
  String spentSoFar(String amount) {
    return 'અત્યાર સુધી $amount ખર્ચ્યા';
  }

  @override
  String get leftAtEnd => 'અંતે બચ્યા';

  @override
  String get leftPlanned => 'આટલા બચવા જોઈએ';

  @override
  String perDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days દિવસ',
      one: '1 દિવસ',
      zero: '$days દિવસ',
    );
    return '$_temp0 સુધી રોજના $amount';
  }

  @override
  String get perDayLast => 'આજે આ મહિનાનો છેલ્લો દિવસ છે';

  @override
  String get salaryNotIn => 'હજી આવ્યો નથી';

  @override
  String get addSalaryHint =>
      'ખર્ચવા માટે કેટલા બચ્યા તે જોવા તમારો પગાર ઉમેરો.';

  @override
  String get addSalary => 'પગાર ઉમેરો';

  @override
  String get partFixed => 'ફિક્સ';

  @override
  String get partSpent => 'ખર્ચ';

  @override
  String beamFixed(String amount) {
    return 'ફિક્સ $amount';
  }

  @override
  String beamGoals(String amount) {
    return 'લક્ષ્યો $amount';
  }

  @override
  String beamSpent(String amount) {
    return 'ખર્ચ $amount';
  }

  @override
  String beamLeft(String amount) {
    return 'બચ્યા $amount';
  }

  @override
  String beamOver(String amount) {
    return 'વધુ $amount';
  }

  @override
  String get seeBreakdown => 'હિસાબ કેવી રીતે થયો તે જુઓ';

  @override
  String get seeAll => 'બધું જુઓ';

  @override
  String get fixedNone => 'ભાડું, EMI, ફી અને ફરી ફરી આવતાં બીજાં બિલ.';

  @override
  String get fixedAllPaid => 'બધું ચૂકવાઈ ગયું છે.';

  @override
  String toPay(String amount) {
    return '$amount ચૂકવવાના';
  }

  @override
  String get allBills => 'બધાં બિલ';

  @override
  String get stillOpen => 'હજી બાકી';

  @override
  String get payButton => 'ચૂકવી દીધું';

  @override
  String get dueThisMonth => 'આ મહિને';

  @override
  String get addBill => 'બિલ ઉમેરો';

  @override
  String get editBill => 'બિલ બદલો';

  @override
  String billsOpen(String month) {
    return '$monthમાં ચૂકવવાનું બાકી';
  }

  @override
  String billsAllPaid(String month) {
    return '$monthનું બધું ચૂકવાઈ ગયું';
  }

  @override
  String billsNoneOpen(String month) {
    return '$monthમાં કંઈ ચૂકવવાનું નથી';
  }

  @override
  String billsPaidOf(String paid, String whole) {
    return '$wholeમાંથી $paid ચૂકવ્યા';
  }

  @override
  String billsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિલ',
      one: '1 બિલ',
      zero: '$count બિલ',
    );
    return '$_temp0';
  }

  @override
  String billsNone(String month) {
    return '$monthમાં કોઈ બિલ નથી';
  }

  @override
  String fixedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'બીજાં $count ચૂકવવાનાં',
      one: 'બીજું 1 ચૂકવવાનું',
      zero: 'બીજું કંઈ ચૂકવવાનું નથી',
    );
    return '$_temp0';
  }

  @override
  String markPaid(String name) {
    return 'ચૂકવેલું માર્ક કરો: $name';
  }

  @override
  String dueOn(String date) {
    return '$date સુધીમાં ચૂકવો';
  }

  @override
  String get paid => 'ચૂકવ્યું';

  @override
  String paidPlanned(String amount) {
    return 'ચૂકવ્યું, પ્લાન $amountનો હતો';
  }

  @override
  String get skipped => 'આ મહિને છોડ્યું';

  @override
  String get noDueDay => 'તારીખ નક્કી નથી';

  @override
  String get billRepeat => 'કેટલા સમયે';

  @override
  String repeatWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'દર $count અઠવાડિયે',
      one: 'દર અઠવાડિયે',
      zero: 'દર $count અઠવાડિયે',
    );
    return '$_temp0';
  }

  @override
  String repeatMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'દર $count મહિને',
      one: 'દર મહિને',
      zero: 'દર $count મહિને',
    );
    return '$_temp0';
  }

  @override
  String get repeatYear => 'દર વર્ષે';

  @override
  String get nextPayment => 'આગલી ચુકવણી';

  @override
  String get amountEach => 'દરેક વખતની રકમ';

  @override
  String billTogether(int count, String month, String amount) {
    return '$monthમાં $count ચુકવણી, કુલ $amount';
  }

  @override
  String billThen(String date) {
    return 'ત્યાર પછી $dateના રોજ';
  }

  @override
  String billNotIn(String month) {
    return '$monthમાં ચૂકવવાનું નથી. જે મહિનામાં ચૂકવવાનું હશે ત્યારે દેખાશે.';
  }

  @override
  String get billOver =>
      'છેલ્લી ચુકવણી આ તારીખ પહેલાંની છે, એટલે હવે કંઈ ચૂકવવાનું નથી.';

  @override
  String paymentOf(String date) {
    return '$dateની ચુકવણી';
  }

  @override
  String get deletePayment => 'આ ચુકવણી ડિલીટ કરો';

  @override
  String deletedPayment(String name, String date) {
    return '$name: $dateની ચુકવણી ડિલીટ કરી';
  }

  @override
  String get endBill => 'આ બિલ પૂરું કરો';

  @override
  String billEnded(String name) {
    return '$name: બિલ પૂરું થયું';
  }

  @override
  String billsLater(String month) {
    return '$monthમાં નહીં';
  }

  @override
  String billEach(String amount) {
    return 'દરેક વખતે $amount';
  }

  @override
  String billPaidOf(int paid, int count) {
    return '$countમાંથી $paid ચૂકવી';
  }

  @override
  String billNext(String date) {
    return 'હવે પછી $date';
  }

  @override
  String billMore(String date, int count) {
    return '$date, બીજી $count';
  }

  @override
  String billCopies(int count, String amount) {
    return '$count ચુકવણી, કુલ $amount';
  }

  @override
  String endedOthers(String names) {
    return 'હવે પૂરું: $names.';
  }

  @override
  String get statusOpen => 'ચૂકવવાનું';

  @override
  String get statusPaid => 'ચૂકવ્યું';

  @override
  String get statusSkipped => 'છોડ્યું';

  @override
  String get spending => 'ખર્ચ';

  @override
  String get spendingNone => 'આ મહિને કોઈ ખર્ચ ઉમેર્યો નથી';

  @override
  String get spendingNoneHint => 'જ્યારે પણ કંઈ ખર્ચો ત્યારે + પર ટેપ કરો.';

  @override
  String get today => 'આજે';

  @override
  String get yesterday => 'ગઈકાલે';

  @override
  String get pickDate => 'તારીખ પસંદ કરો';

  @override
  String get name => 'નામ';

  @override
  String get amount => 'રકમ';

  @override
  String get actualAmount => 'તમે ચૂકવેલી રકમ';

  @override
  String get plannedAmount => 'પ્લાન કરેલી રકમ';

  @override
  String get category => 'કેટેગરી';

  @override
  String get dueDay => 'મહિનાની કઈ તારીખ સુધીમાં';

  @override
  String get note => 'નોંધ';

  @override
  String amountInvalid(String example) {
    return 'રકમ લખો, જેમ કે $example';
  }

  @override
  String get nameMissing => 'નામ લખો';

  @override
  String get salaryTitle => 'માસિક પગાર';

  @override
  String get salaryLabel => 'હાથમાં આવતો પગાર';

  @override
  String fromThisMonth(String month) {
    return '$monthથી આગળ';
  }

  @override
  String onlyThisMonth(String month) {
    return 'ફક્ત $month';
  }

  @override
  String get currency => 'ચલણ';

  @override
  String get currencyLocked => 'એક વાર રકમ લખ્યા પછી આ બદલાતું નથી';

  @override
  String savedExpense(String amount, String category) {
    return '$category: $amount સેવ કર્યા';
  }

  @override
  String savedExpenseIn(String amount, String category, String month) {
    return '$category: $amount $monthમાં સેવ કર્યા';
  }

  @override
  String get deletedExpense => 'ખર્ચ ડિલીટ કર્યો';

  @override
  String deletedFixed(String name) {
    return 'ડિલીટ કર્યું: $name';
  }

  @override
  String get editExpense => 'ખર્ચ બદલો';

  @override
  String saveAsPlanned(String cost) {
    return 'પ્લાન પ્રમાણે સેવ કરવા ટેપ કરો: $cost';
  }

  @override
  String get chooseCategory => 'સેવ કરવા કેટેગરી પર ટેપ કરો';

  @override
  String get eraseDigit => 'છેલ્લો અંક ભૂંસો';

  @override
  String goesToMonth(String month) {
    return '$monthમાં સેવ થશે';
  }

  @override
  String deletePaidTitle(String name) {
    return 'પહેલેથી ચૂકવેલું છે: $name';
  }

  @override
  String deletePaidBody(String amount) {
    return '$amount ખર્ચમાં રહેવા દેવા છે, કે ચુકવણી પણ કાઢી નાખવી છે?';
  }

  @override
  String deletePaidChecked(String amount) {
    return 'બેલેન્સ ચેકની ગણતરીમાં $amount ની આ ચુકવણી સામેલ છે, એટલે તેને ખર્ચમાં રહેવા દઈ શકાશે નહીં. ચુકવણી પણ કાઢી નાખવી છે?';
  }

  @override
  String get deletePaidLoan =>
      'બેમાંથી જે પણ કરો, તે હવે તમારી લોનમાં નહીં ગણાય, એટલે લોનની બાકી રકમ ફરી વધશે.';

  @override
  String get keepAsSpending => 'ખર્ચમાં રાખો';

  @override
  String get removePayment => 'ચુકવણી પણ કાઢી નાખો';

  @override
  String get breakdownTitle => 'હિસાબ કેવી રીતે થયો';

  @override
  String get lineLent => 'ઉધાર લેવડદેવડ';

  @override
  String get lineSalary => 'પગાર';

  @override
  String get lineSalaryExpected => 'પગાર, હજી મળ્યો નથી';

  @override
  String get lineExtra => 'વધારાની આવક';

  @override
  String get lineFixedPaid => 'બિલ, ચૂકવેલાં';

  @override
  String get lineFixedOpen => 'બિલ, ચૂકવવાનાં બાકી';

  @override
  String get lineGoals => 'લક્ષ્યો માટે અલગ રાખ્યા';

  @override
  String get lineSpent => 'ખર્ચ';

  @override
  String get change => 'બદલો';

  @override
  String get saveFailed =>
      'આ સેવ થઈ શક્યું નહીં. કંઈ બદલાયું નથી, એટલે તમે ફરી પ્રયાસ કરી શકો છો.';

  @override
  String get categoryGroceries => 'કરિયાણું';

  @override
  String get categoryEatingOut => 'બહારનું જમવાનું';

  @override
  String get categoryTransport => 'આવવા-જવાનું';

  @override
  String get categoryShopping => 'શોપિંગ';

  @override
  String get categoryHome => 'ઘર';

  @override
  String get categoryUtilities => 'લાઇટ-પાણી';

  @override
  String get categoryHealth => 'આરોગ્ય';

  @override
  String get categoryFun => 'મનોરંજન';

  @override
  String get categoryFamily => 'પરિવાર';

  @override
  String get categoryGifts => 'ભેટ';

  @override
  String get categoryLoans => 'લોન';

  @override
  String get categoryOther => 'અન્ય';

  @override
  String twoMonths(String first, String second) {
    return '$first અને $second';
  }

  @override
  String setUpMonth(String month) {
    return '$month તૈયાર કરો';
  }

  @override
  String setUpHint(String month) {
    return '$monthનાં બિલ કૉપિ કરો અને જુઓ કે કેટલા બચશે.';
  }

  @override
  String get startEmpty => 'ખાલી શરૂ કરો';

  @override
  String newMonthTitle(String month) {
    return '$month તૈયાર કરો';
  }

  @override
  String leftAfterSetup(String month) {
    return '$monthમાં ખર્ચવા માટે બચ્યા';
  }

  @override
  String get shortAfterSetup => 'આ પ્લાનમાં આટલા ઘટશે';

  @override
  String get copyFrom => 'ક્યાંથી કૉપિ કરવું';

  @override
  String copyFromMonth(String month) {
    return '$monthમાંથી';
  }

  @override
  String billsToCopy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'કૉપિ કરવા માટે $count બિલ',
      one: 'કૉપિ કરવા માટે 1 બિલ',
      zero: 'કૉપિ કરવા માટે કંઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String billsToCopySome(int chosen, int count) {
    return 'કૉપિ કરવા માટે $countમાંથી $chosen બિલ';
  }

  @override
  String get selectAll => 'બધાં ચાલુ કરો';

  @override
  String get selectNone => 'બધાં બંધ કરો';

  @override
  String billsAlready(String month) {
    return '$monthમાં પહેલેથી છે';
  }

  @override
  String billsNew(String month) {
    return '$monthમાં નવાં';
  }

  @override
  String endedNote(String names, String amount) {
    return 'હવે પૂરું: $names. તેથી દર મહિને $amount બચશે.';
  }

  @override
  String useActual(String amount) {
    return '$amount રાખો, જે તમે ચૂકવ્યા';
  }

  @override
  String editAmountOf(String name) {
    return 'રકમ બદલો: $name';
  }

  @override
  String startMonth(String month) {
    return '$month શરૂ કરો';
  }

  @override
  String addCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિલ ઉમેરો',
      one: '1 બિલ ઉમેરો',
      zero: 'ઉમેરવા માટે કંઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String monthStarted(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month $count બિલ સાથે તૈયાર છે',
      one: '$month 1 બિલ સાથે તૈયાર છે',
      zero: '$month તૈયાર છે',
    );
    return '$_temp0';
  }

  @override
  String get copyFromAnother => 'બીજા મહિનામાંથી કૉપિ કરો';

  @override
  String endedLeft(String month, String amount) {
    return '$monthના અંતે $amount બચ્યા';
  }

  @override
  String endedOver(String month, String amount) {
    return '$monthમાં $amount વધુ ખર્ચાયા';
  }

  @override
  String carryChangedLeft(String month, String amount) {
    return '$monthમાં ફેરફાર થયો છે, હવે તેના અંતે $amount બચે છે';
  }

  @override
  String carryChangedOver(String month, String amount) {
    return '$monthમાં ફેરફાર થયો છે, હવે તેમાં $amount વધુ ખર્ચાયા છે';
  }

  @override
  String carryLeft(String month) {
    return 'આ પૈસા $monthમાં લાવો';
  }

  @override
  String carryOver(String month) {
    return 'આ રકમ $monthમાંથી બાદ કરો';
  }

  @override
  String get carryFresh => 'નવેસરથી શરૂ કરો';

  @override
  String get decide => 'નક્કી કરો';

  @override
  String get lineCarryLeft => 'ગયા મહિનામાંથી લાવ્યા';

  @override
  String get lineCarryOver => 'ગયા મહિને વધુ ખર્ચ્યા';

  @override
  String get salaryIsComing => 'હજી નહીં';

  @override
  String get salaryIsLate => 'મોડો';

  @override
  String get salaryStatus => 'તમારો પગાર આવી ગયો?';

  @override
  String get salaryArrived => 'હા, આવી ગયો';

  @override
  String get salaryWaiting => 'હજી નહીં, પણ આવવાનો છે';

  @override
  String get salaryWaitingHint => 'ખર્ચવા માટે બચેલા પૈસામાં ગણાય છે';

  @override
  String get salaryLate => 'મોડો છે';

  @override
  String get salaryLateHint => 'આવે ત્યાં સુધી ગણાશે નહીં';

  @override
  String get salaryNotCounted => 'મોડો છે, ગણ્યો નથી';

  @override
  String get salaryIsIn => 'આવી ગયો';

  @override
  String get salaryIsInLabel => 'મારો પગાર આવી ગયો છે';

  @override
  String get addIncome => 'વધારાની આવક ઉમેરો';

  @override
  String get editIncome => 'વધારાની આવક બદલો';

  @override
  String get extraIncome => 'વધારાની આવક';

  @override
  String get incomeLabel => 'આ શેની આવક છે?';

  @override
  String get monthStart => 'મહિનો ક્યારે શરૂ થાય';

  @override
  String monthStartDay(int day) {
    return 'તારીખ $day';
  }

  @override
  String get monthStartLast => 'મહિનાનો છેલ્લો દિવસ';

  @override
  String get monthStartHint =>
      'તમારા પગારની તારીખ પસંદ કરો, જેથી આગલા પગાર સુધી કેટલા બચ્યા તે દેખાય.';

  @override
  String monthStartPreview(String month, String from, String to) {
    return '$month: $from થી $to સુધી ચાલશે. પહેલાંના મહિના જેમ છે તેમ જ રહેશે.';
  }

  @override
  String get monthStartBlocked =>
      'તમે પછીના કોઈ મહિનામાં કંઈક સેવ કરી દીધું છે, એટલે શરૂઆતની તારીખ હમણાં બદલી શકાશે નહીં.';

  @override
  String get lastPayment => 'છેલ્લી ચુકવણીનો મહિનો';

  @override
  String get loansTitle => 'લોન';

  @override
  String get loanAdd => 'લોન ઉમેરો';

  @override
  String get loanEdit => 'લોન બદલો';

  @override
  String get loansHint =>
      'હજી કેટલા ચૂકવવાના બાકી છે, લોન ક્યારે પૂરી થશે અને વધારે ચૂકવવાથી કેટલી બચત થશે તે જુઓ.';

  @override
  String get loanGone => 'આ લોન હવે અહીં નથી.';

  @override
  String get loanBankCounts =>
      'Spendlight ફક્ત અંદાજ આપે છે. બેંક દિવસો અલગ રીતે ગણી શકે કે ફી લઈ શકે, એટલે તમારી બેંકનું સ્ટેટમેન્ટ જ સાચું ગણાય.';

  @override
  String loanEndsAbout(String month) {
    return 'લગભગ $monthમાં પૂરી થશે';
  }

  @override
  String get loanNeverEnds => 'આ EMI થી લોન ક્યારેય પૂરી નહીં થાય';

  @override
  String loanNeverEndsBody(String amount) {
    return 'મહિનાનું વ્યાજ લગભગ $amount છે. EMI તેનાથી વધારે હોવો જોઈએ, નહીં તો લોન ક્યારેય પૂરી નહીં થાય.';
  }

  @override
  String get loanTooFar => '100 વર્ષથી વધુ લાગશે';

  @override
  String get loanTooFarBody =>
      'આ EMI થી લોન લગભગ ઘટતી જ નથી. EMI અને વ્યાજ દર તપાસો.';

  @override
  String get loanNothingLeft => 'હવે કંઈ ચૂકવવાનું બાકી નથી';

  @override
  String loanPaidOffOn(String month) {
    return '$monthમાં પૂરી ચૂકવાઈ';
  }

  @override
  String get loanOwed => 'ચૂકવવાના બાકી, આશરે';

  @override
  String loanOwedUnpaid(String amount) {
    return 'આ હિસાબ પ્રમાણે $amount ચૂકવવાના બાકી હતા.';
  }

  @override
  String loanOfBorrowed(String amount) {
    return '$amountની લોનમાંથી';
  }

  @override
  String loanEmisLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'હજી $count EMI બાકી',
      one: 'હજી 1 EMI બાકી',
      zero: 'હવે કોઈ EMI બાકી નથી',
    );
    return '$_temp0';
  }

  @override
  String get loanInterestLeft => 'વ્યાજ ચૂકવવાનું બાકી, આશરે';

  @override
  String loanRateShown(String rate) {
    return 'વર્ષે $rate% ના દરે';
  }

  @override
  String get loanNoInterest => 'વ્યાજ વગર';

  @override
  String get loanEmi => 'EMI';

  @override
  String loanNextEmi(String date) {
    return 'હવે પછીનો $dateના રોજ';
  }

  @override
  String loanNextEmiBill(String date, String amount) {
    return 'હવે પછીનો $dateના રોજ. બિલમાં $amount લખેલા છે.';
  }

  @override
  String get loanChart => 'ચૂકવવાના બાકી';

  @override
  String loanChartSpoken(String amount, String month) {
    return 'હમણાં $amount, અને $month પછી કંઈ નહીં';
  }

  @override
  String get loanChartNow => 'હમણાં જેમ છે તેમ';

  @override
  String get loanChartExtra => 'વધારે ચૂકવીને';

  @override
  String get loanFinish => 'પૂરી ચૂકવાઈ ગઈ';

  @override
  String loanFinishTitle(String name) {
    return 'લોન પૂરી ચૂકવાઈ ગઈ? $name';
  }

  @override
  String get loanFinishBody =>
      'પછી તે તમારી લોનની યાદીમાં છેલ્લે જશે. બેંક કહે કે કંઈ બાકી નથી, ત્યાર પછી જ આ કરો.';

  @override
  String loanFinishBill(String name) {
    return 'આ બિલ હવે નવા મહિનામાં કૉપિ નહીં થાય: $name.';
  }

  @override
  String get loanFinishGo => 'હા, પૂરી ચૂકવાઈ ગઈ';

  @override
  String loanFinished(String name) {
    return 'પૂરી ચૂકવાઈ ગઈ: $name';
  }

  @override
  String get loanReopen => 'હજી પૂરી ચૂકવાઈ નથી';

  @override
  String get loanNothingLeftBody =>
      'તમારી બેંક પણ આમ જ કહેતી હોય, તો આ લોનને પૂરી ચૂકવાયેલી માર્ક કરો.';

  @override
  String get loanRemove => 'લોન કાઢી નાખો';

  @override
  String loanRemoved(String name) {
    return 'લોન કાઢી નાખી: $name. તેનું બિલ અને ખર્ચ રહેશે.';
  }

  @override
  String get loanBillEndTitle => 'લોન સાથે બિલ પણ પૂરું કરવું છે?';

  @override
  String loanBillEndNone(String name, String month) {
    return '“$name” બિલની છેલ્લી ચુકવણી હજી નક્કી નથી. આ હિસાબ પ્રમાણે તે $monthમાં છે.';
  }

  @override
  String loanBillEndOther(String name, String now, String month) {
    return '“$name” બિલની છેલ્લી ચુકવણી $now રાખેલી છે. આ હિસાબ પ્રમાણે તે $monthમાં છે.';
  }

  @override
  String loanBillEndGo(String month) {
    return '$month રાખો';
  }

  @override
  String loanBillEndSet(String month) {
    return 'છેલ્લી ચુકવણી $month રાખી';
  }

  @override
  String get loanNoBillTitle => 'આ લોન કોઈ બિલથી ચૂકવાતી નથી';

  @override
  String get loanNoBillBody =>
      'એટલે તમારા EMI થી અહીં લોન ઘટતી નથી. ફક્ત વધારાની ચુકવણી અને સુધારાથી જ ઘટે છે.';

  @override
  String get loanChooseBill => 'બિલ પસંદ કરો';

  @override
  String get loanWhatIf => 'વધારે ચૂકવું તો શું થાય?';

  @override
  String get loanOnce => 'એક વાર, હમણાં';

  @override
  String get loanMonthly => 'દર મહિને';

  @override
  String get loanExtraAmount => 'વધારાની રકમ';

  @override
  String get loanSooner => 'EMI એટલો જ';

  @override
  String get loanSmaller => 'મુદત એટલી જ';

  @override
  String loanSavedMonths(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મહિના વહેલી પૂરી થશે',
      one: '1 મહિનો વહેલી પૂરી થશે',
      zero: 'એ જ સમયે પૂરી થશે',
    );
    return '$_temp0, લગભગ $monthમાં';
  }

  @override
  String loanSavedNoMonths(String month) {
    return 'તો પણ લગભગ $monthમાં જ પૂરી થશે';
  }

  @override
  String loanSavedInterest(String amount) {
    return 'લગભગ $amount ઓછું વ્યાજ';
  }

  @override
  String get loanSavedNoInterest => 'વ્યાજમાં કોઈ ઘટાડો નહીં';

  @override
  String loanSmallerEmi(String amount) {
    return 'EMI ઘટીને લગભગ $amount થશે';
  }

  @override
  String loanSmallerEmis(String amount) {
    return 'EMI દર મહિને થોડો ઘટશે, પહેલાં લગભગ $amount થશે';
  }

  @override
  String get loanAllPaid => 'આનાથી આખી લોન ચૂકવાઈ જશે';

  @override
  String get loanWhatIfHint => 'ફક્ત ગણી જોવા માટે. કંઈ સેવ થતું નથી.';

  @override
  String get loanWhatIfBank =>
      'પહેલાં તમારી બેંકને પૂછો: કેટલીક બેંક ફી લે છે, અને EMI એટલો જ રહેશે કે મુદત, તે કેટલીક બેંક પોતે નક્કી કરે છે.';

  @override
  String get loanExtra => 'વધારે ચૂકવ્યા';

  @override
  String get loanExtraBody =>
      'આ એક જ વાર, લોન કેટેગરીના ખર્ચ તરીકે સેવ થશે અને તમારી બાકી લોન ઘટાડશે.';

  @override
  String get loanExtraSaved => 'વધારાની ચુકવણી સેવ કરી';

  @override
  String loanOwedAfter(String amount) {
    return 'આ પછી ચૂકવવાના બાકી: લગભગ $amount';
  }

  @override
  String loanExtraMore(String amount) {
    return 'આ હિસાબ પ્રમાણે $amount જ બાકી છે, આ રકમ તેનાથી વધારે છે.';
  }

  @override
  String get loanCorrect => 'બેલેન્સ સુધારો';

  @override
  String get loanCorrectBody =>
      'બેંકના સ્ટેટમેન્ટ કે બેંકની એપમાંથી જોઈને લખો.';

  @override
  String get loanCorrected => 'બેલેન્સ સુધાર્યું';

  @override
  String get loanBalance => 'ચૂકવવાના બાકી';

  @override
  String get loanAsOf => 'કઈ તારીખે બાકી';

  @override
  String get loanAsOfHint => 'આ તારીખ સુધીના બધા EMI ચૂકવાઈ ગયા પછી.';

  @override
  String get loanAsOfOld =>
      'આ તારીખ સુધીના બધા EMI ચૂકવાઈ ગયા પછી. ત્યાર પછીના EMI ત્યારે ગણાશે જ્યારે Spendlight માં તેમનાં બિલ ચૂકવેલાં માર્ક થાય.';

  @override
  String get loanRate => 'વાર્ષિક વ્યાજ દર';

  @override
  String get loanRateHint => 'નો-કોસ્ટ EMI માટે 0';

  @override
  String loanRateInvalid(String example) {
    return 'વ્યાજ દર લખો, જેમ કે $example';
  }

  @override
  String get loanRateChanged =>
      'બેંકે વ્યાજ દર બદલ્યો છે? તો હમણાં કેટલા બાકી છે તે પણ લખો, જેથી પહેલાંના મહિનાઓમાં જૂનો દર જ રહે.';

  @override
  String get loanOriginal => 'શરૂઆતમાં લીધેલી લોન';

  @override
  String get notNeeded => 'જરૂરી નથી';

  @override
  String get loanBill => 'EMI નું બિલ';

  @override
  String get loanBillNew => 'નવું બિલ બનાવો';

  @override
  String get loanBillNone => 'કોઈ બિલ નહીં';

  @override
  String get loanBillHint =>
      'દર મહિને તેને ચૂકવેલું માર્ક કરો, લોન આપોઆપ ઘટતી જશે.';

  @override
  String loanBillLater(String month) {
    return 'આના માટે નવું બિલ બનાવવા પહેલાં $month તૈયાર કરો.';
  }

  @override
  String get loanBillMissing => 'આ લોન કયા બિલથી ચૂકવાય છે તે પસંદ કરો.';

  @override
  String loanBillTwin(String name) {
    return 'તમારી પાસે “$name” બિલ પહેલેથી છે. જો આ લોન તેનાથી ચૂકવાતી હોય, તો ઉપર તેને પસંદ કરો, નહીં તો EMI બે વાર ગણાશે.';
  }

  @override
  String get loanBillTaken => 'આ બિલથી બીજી લોન ચૂકવાય છે. બીજું બિલ પસંદ કરો.';

  @override
  String get loanDueDay => 'મહિનામાં EMI ની તારીખ';

  @override
  String loanEffect(String emis, String month, String amount) {
    return '$emis, લગભગ $month સુધી. વ્યાજ લગભગ $amount.';
  }

  @override
  String loanPaidSince(String date) {
    return '$date પછી ચૂકવ્યા';
  }

  @override
  String loanStepEmi(String date, String amount, String interest) {
    return '$date: લોનમાંથી $amount ઘટ્યા, વ્યાજ $interest';
  }

  @override
  String loanStepGrew(String date, String interest) {
    return '$date: $interestના વ્યાજ કરતાં ઓછા';
  }

  @override
  String loanStepExtra(String date) {
    return '$date: પૂરી રકમ લોનમાંથી ઘટી';
  }

  @override
  String loanOfBill(String name) {
    return 'આની ચુકવણી: $name';
  }

  @override
  String get loanForBill => 'આ લોન ક્યારે પૂરી થશે તે જુઓ';

  @override
  String get billPaysLoan => 'આ બિલથી લોન ચૂકવાય છે, એટલે તે દર મહિને આવે છે.';

  @override
  String get noLastPayment => 'છેલ્લી ચુકવણી નક્કી નથી';

  @override
  String endedEven(String month) {
    return '$monthમાં ફેરફાર થયો છે, હવે તેમાં કંઈ બચતું નથી';
  }

  @override
  String carryNothing(String month) {
    return '$monthમાં કંઈ ન લાવો';
  }

  @override
  String get choiceSaved => 'પસંદગી સેવ કરી';

  @override
  String get salaryStatusSaved => 'પગારની સ્થિતિ સેવ કરી';

  @override
  String markedUnpaid(String name) {
    return 'ફરી ચૂકવવાનું બાકી: $name';
  }

  @override
  String get extraPayments => 'લાંબા થયેલા મહિનામાં આ પણ આવે છે, એટલે ઉમેરાશે:';

  @override
  String monthStartWait(String date) {
    return 'અગાઉના ફેરફારને લીધે આ મહિનો પહેલેથી લાંબો છે. શરૂઆતની તારીખ તમે $dateથી ફરી બદલી શકશો.';
  }

  @override
  String get monthStartLaterDays =>
      'આ મહિનાના નવા અંત પછીના દિવસો માટે કંઈક સેવ કરેલું છે, એટલે શરૂઆતની તારીખ હમણાં બદલી શકાશે નહીં.';

  @override
  String get next => 'આગળ';

  @override
  String get back => 'પાછળ';

  @override
  String get skip => 'છોડો';

  @override
  String get done => 'થઈ ગયું';

  @override
  String get lockTitle => 'ફરી સ્વાગત છે';

  @override
  String get lockNote => 'આ ફોનમાં હંમેશાં એન્ક્રિપ્ટેડ';

  @override
  String get enterPin => 'તમારો PIN નાખો';

  @override
  String get useBiometrics => 'ફિંગરપ્રિન્ટ કે ચહેરો વાપરો';

  @override
  String get forgotPin => 'PIN ભૂલી ગયા?';

  @override
  String get pinWrong => 'PIN ખોટો છે';

  @override
  String get unlockReason => 'Spendlight અનલૉક કરો';

  @override
  String get lockBrokenTitle => 'તમારો PIN રીસેટ કરવો પડશે';

  @override
  String get lockBroken =>
      'ફોન તમારો PIN વાંચી શક્યો નહીં. ફોનના પોતાના સ્ક્રીન લૉકથી નવો PIN સેટ કરો. તમારો ડેટા સુરક્ષિત છે.';

  @override
  String get useScreenLock => 'ફોનનો સ્ક્રીન લૉક વાપરો';

  @override
  String get resetReason => 'આ ફોન તમારો છે તે બતાવો, પછી નવો PIN પસંદ કરો';

  @override
  String get noScreenLockTitle => 'PIN રીસેટ થઈ શકશે નહીં';

  @override
  String get noScreenLockBody =>
      'આ ફોનમાં સ્ક્રીન લૉક નથી, એટલે ફોન તમારો છે તે બતાવવાનો બીજો કોઈ રસ્તો નથી. તમે PIN નાખવાનો પ્રયાસ ચાલુ રાખી શકો છો, અથવા બધું ડિલીટ કરીને નવેસરથી શરૂ કરી શકો છો.';

  @override
  String choosePin(int digits) {
    return '$digits અંકનો PIN પસંદ કરો';
  }

  @override
  String get repeatPin => 'ફરી એક વાર નાખો';

  @override
  String get pinsDiffer => 'બંને PIN અલગ હતા. ફરીથી પસંદ કરો.';

  @override
  String get pinEasy => 'આ PIN સહેલાઈથી ધારી શકાય એવો છે. બીજો પસંદ કરો.';

  @override
  String get appLock => 'એપ લૉક';

  @override
  String get lockOff => 'બંધ';

  @override
  String get lockOn => 'ચાલુ';

  @override
  String get lockIsOn => 'Spendlight ખોલવા માટે તમારો PIN જોઈશે';

  @override
  String get lockIsOff =>
      'જેની પાસે આ ફોન હોય તે કોઈ પણ Spendlight ખોલી શકે છે';

  @override
  String get lockIntro =>
      'તમારા પૈસાની વિગતો બતાવતાં પહેલાં એપ PIN માગશે. લૉક હોય કે ન હોય, તમારો ડેટા હંમેશાં એન્ક્રિપ્ટેડ રહે છે.';

  @override
  String get setPin => 'PIN સેટ કરો';

  @override
  String get changePin => 'PIN બદલો';

  @override
  String get turnOffLock => 'એપ લૉક બંધ કરો';

  @override
  String get forgottenNote =>
      'PIN ભૂલી જાઓ તો આ ફોનના પોતાના સ્ક્રીન લૉકથી તેને રીસેટ કરી શકો છો.';

  @override
  String get noScreenLockNote =>
      'આ ફોનમાં સ્ક્રીન લૉક નથી. PIN ભૂલી જાઓ તો બધું ડિલીટ કરવું એ જ એપમાં જવાનો એકમાત્ર રસ્તો છે.';

  @override
  String get biometricsToo => 'તમારા ફિંગરપ્રિન્ટ કે ચહેરાથી પણ તે ખૂલશે.';

  @override
  String get biometricsHint => 'PIN પણ હંમેશાં ચાલે છે';

  @override
  String get lockAfter => 'એપમાંથી નીકળ્યા પછી લૉક કરો';

  @override
  String get lockNow => 'તરત જ';

  @override
  String get lockMinute => '1 મિનિટ';

  @override
  String get lockFive => '5 મિનિટ';

  @override
  String get confirmTitle => 'આગળ વધવા તમારો PIN નાખો';

  @override
  String get hideAmounts => 'રકમ છુપાવો';

  @override
  String get hideAmountsHint => 'રકમની જગ્યાએ ટપકાં દેખાય છે';

  @override
  String get categories => 'કેટેગરી';

  @override
  String get addCategory => 'કેટેગરી ઉમેરો';

  @override
  String get editCategory => 'કેટેગરી બદલો';

  @override
  String get need => 'જરૂરિયાત';

  @override
  String get want => 'ઇચ્છા';

  @override
  String get icon => 'આઇકન';

  @override
  String get archive => 'આર્કાઇવ કરો';

  @override
  String get unarchive => 'ફરી વાપરો';

  @override
  String get archived => 'આર્કાઇવ કરેલી';

  @override
  String get archivedNote =>
      'આર્કાઇવ કરેલી કેટેગરીના જૂના ખર્ચ રહે છે, પણ નવા ખર્ચ માટે તે દેખાતી નથી.';

  @override
  String get categoriesHint => 'ખર્ચ ઉમેરતી વખતે આ જ ક્રમમાં દેખાશે.';

  @override
  String get lastCategory => 'ઓછામાં ઓછી એક કેટેગરી વપરાશમાં રાખો.';

  @override
  String get moveUp => 'ઉપર ખસેડો';

  @override
  String get moveDown => 'નીચે ખસેડો';

  @override
  String get deleteCategory => 'કેટેગરી ડિલીટ કરો';

  @override
  String deleteNamed(String name) {
    return 'ડિલીટ કરવું છે? $name';
  }

  @override
  String get erase => 'બધું ડિલીટ કરો';

  @override
  String get eraseHint => 'આ ફોનમાંથી બધો ડેટા કાઢી નાખે છે';

  @override
  String get eraseBody =>
      'આનાથી આ ફોનમાંથી દરેક રકમ, દરેક ખર્ચ, બધાં સેટિંગ્સ અને તમારો PIN ડિલીટ થઈ જશે. આ પાછું ફેરવી શકાશે નહીં.';

  @override
  String get eraseWord => 'DELETE';

  @override
  String get eraseStays => 'શું રહેશે';

  @override
  String get eraseFailed => 'બધું ડિલીટ થઈ શક્યું નહીં. ફરી પ્રયાસ કરો.';

  @override
  String get welcomeTitle => 'જાણો, કેટલા બચ્યા છે';

  @override
  String get welcomeBody => 'તમારો પગાર, બિલ અને લક્ષ્યો એક જ જગ્યાએ';

  @override
  String get welcomeNote => 'જાહેરાત નહીં, ટ્રેકિંગ નહીં';

  @override
  String get setupSalaryTitle => 'દર મહિને હાથમાં કેટલા આવે છે?';

  @override
  String get setupSalaryBody => 'અંદાજ પણ ચાલશે.';

  @override
  String get setupBillsTitle => 'દર મહિને તમે શું ચૂકવો છો?';

  @override
  String get setupBillsBody => 'જે લાગુ પડે તેના પર ટેપ કરો અને રકમ લખો.';

  @override
  String get setupStart => 'શરૂ કરો';

  @override
  String get notNow => 'હમણાં નહીં';

  @override
  String get billRent => 'ભાડું';

  @override
  String get billHomeLoan => 'હોમ લોન EMI';

  @override
  String get billElectricity => 'લાઇટ બિલ';

  @override
  String get billWater => 'પાણી';

  @override
  String get billInternet => 'ઇન્ટરનેટ';

  @override
  String get billPhone => 'ફોન';

  @override
  String get billInsurance => 'વીમો';

  @override
  String get billSchool => 'સ્કૂલ ફી';

  @override
  String get billFamily => 'પરિવારને મદદ';

  @override
  String get billLoan => 'લોન કે EMI';

  @override
  String get billSubscriptions => 'સબસ્ક્રિપ્શન';

  @override
  String get billHelp => 'ઘરકામની મદદ';

  @override
  String pinTriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'રાહ જોવી પડે તે પહેલાં $count પ્રયાસ બાકી',
      one: 'રાહ જોવી પડે તે પહેલાં 1 પ્રયાસ બાકી',
      zero: 'રાહ જોવી પડે તે પહેલાં કોઈ પ્રયાસ બાકી નથી',
    );
    return '$_temp0';
  }

  @override
  String pinWait(String time) {
    return 'ઘણા બધા પ્રયાસ થયા. $time રાહ જુઓ.';
  }

  @override
  String pinProgress(int typed, int total) {
    return '$totalમાંથી $typed અંક નાખ્યા';
  }

  @override
  String categoryInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'તેમાં $count ખર્ચ છે. તેમને અહીં ખસેડો:',
      one: 'તેમાં 1 ખર્ચ છે. તેને અહીં ખસેડો:',
      zero: 'તેમાં કોઈ ખર્ચ નથી. અહીં ખસેડો:',
    );
    return '$_temp0';
  }

  @override
  String eraseType(String word) {
    return 'ખાતરી કરવા $word લખો';
  }

  @override
  String setupStep(int step, int total) {
    return 'સ્ટેપ $step, કુલ $total';
  }

  @override
  String leftSoFar(String amount) {
    return 'અત્યાર સુધી ખર્ચવા માટે $amount બચ્યા';
  }

  @override
  String get setupLeft => 'અત્યાર સુધી ખર્ચવા માટે બચ્યા';

  @override
  String get setupOver => 'તમારા પગાર કરતાં વધુ';

  @override
  String setupBillAmount(String name) {
    return 'રકમ: $name';
  }

  @override
  String get categoryCash => 'રોકડ';

  @override
  String get categoryCardBill => 'કાર્ડ બિલ';

  @override
  String get notSorted => 'કેટેગરી વગર';

  @override
  String get moneyBack => 'પાછા મળેલા પૈસા';

  @override
  String get moneyBackHint =>
      'રિફંડ મળે કે મિત્ર પોતાનો ભાગ આપે ત્યારે. આનાથી તમારો ખર્ચ ઘટે છે, અને આ પૈસા ક્યારેય આવકમાં ગણાતા નથી.';

  @override
  String moneyBackTooMuch(String amount) {
    return 'આ ખર્ચ માટે $amountથી વધારે પાછા આવી શકે નહીં.';
  }

  @override
  String cameBack(String amount) {
    return '$amount પાછા મળ્યા';
  }

  @override
  String get expenseTooSmall =>
      'આ ખર્ચ માટે આનાથી વધારે પૈસા પહેલેથી પાછા મળી ગયા છે.';

  @override
  String get deletedWithBack => 'ખર્ચ અને તેના પાછા મળેલા પૈસા ડિલીટ કર્યા';

  @override
  String get cardTitle => 'આમાંથી કેટલા પહેલેથી ઉમેરેલા છે?';

  @override
  String get cardBody =>
      'ખરીદી વખતે તમે ઉમેરેલા ખર્ચ પહેલેથી ગણાઈ ગયા છે. ફક્ત બાકીની રકમ ઉમેરાશે.';

  @override
  String get cardLogged => 'પહેલેથી ઉમેરેલા';

  @override
  String get cardNothing =>
      'કંઈ ઉમેરવાનું નથી, કારણ કે બધું પહેલેથી ઉમેરેલું છે';

  @override
  String cashSaved(String amount) {
    return '$amount રોકડમાં સેવ કર્યા. આ રોકડથી જે ખરીદો તે ફરી અલગથી ઉમેરશો નહીં.';
  }

  @override
  String get balanceTitle => 'હમણાં તમારી પાસે કેટલા છે?';

  @override
  String get balanceBody =>
      'બેંક ખાતું અને રોકડ ગણો, બચત નહીં. રોકડ કેટેગરીમાં ઉમેરેલી રોકડ ન ગણો. કાર્ડ પર ચૂકવવાના બાકી હોય તે બાદ કરો, સિવાય કે કાર્ડ બિલ અહીં તમારાં બિલમાં હોય.';

  @override
  String get balanceSalary => 'મારો પગાર આવી ગયો છે';

  @override
  String get balanceBills => 'આમાંથી કંઈ ચૂકવાઈ ગયું છે?';

  @override
  String get balanceInHand => 'તમારી પાસેના પૈસા';

  @override
  String balanceMissing(String amount) {
    return '$amount ઘટે છે. આ રકમ તમે ન ઉમેરેલા ખર્ચ તરીકે ગણાશે.';
  }

  @override
  String balanceExtra(String amount) {
    return 'ધાર્યા કરતાં $amount વધારે છે. આ રકમ આવક તરીકે નહીં, પણ સુધારા તરીકે ઉમેરાશે.';
  }

  @override
  String get balanceExact => 'હિસાબ બરાબર મળે છે.';

  @override
  String get balanceSaved => 'બેલેન્સ ચેક કર્યું';

  @override
  String get balanceRemove => 'બેલેન્સ ચેક કાઢી નાખો';

  @override
  String get balanceRemoved => 'બેલેન્સ ચેક કાઢી નાખ્યું';

  @override
  String get balanceDecideFirst =>
      'પહેલાં આના વિશે નક્કી કરો, કારણ કે તે તમારી પાસેના પૈસાનો ભાગ છે.';

  @override
  String get balanceOffer => 'થોડા ખર્ચ ઉમેરવાના રહી ગયા?';

  @override
  String get balanceOfferBody =>
      'હમણાં તમારી પાસે કેટલા છે તે લખો, બાકીનો હિસાબ એપ કરી આપશે.';

  @override
  String get dismiss => 'હમણાં નહીં';

  @override
  String get checkBalance => 'તમારી પાસેના પૈસા સાથે સરખાવો';

  @override
  String get lineUntracked => 'તમે ન ઉમેરેલો ખર્ચ';

  @override
  String get lineAdjustment => 'બેલેન્સ ચેકથી થયેલો સુધારો';

  @override
  String paidWhenTitle(String name) {
    return 'આ ક્યારે ચૂકવ્યું? $name';
  }

  @override
  String paidWhenBody(String date) {
    return 'તમે $dateના રોજ બેલેન્સ ચેક કર્યું હતું. જો તે પહેલાં ચૂકવ્યું હોય, તો આ પૈસા પહેલેથી ગણાઈ ગયા છે.';
  }

  @override
  String get paidBefore => 'ચેક કર્યું તે પહેલાં';

  @override
  String get paidAfter => 'તે પછી';

  @override
  String get files => 'બેકઅપ અને ફાઇલો';

  @override
  String get filesHint => 'સેવ, રિસ્ટોર, ઇમ્પોર્ટ અને એક્સપોર્ટ કરો';

  @override
  String get fileSaved => 'ફાઇલ સેવ કરી';

  @override
  String get fileFailed => 'આ થઈ શક્યું નહીં. કંઈ બદલાયું નથી.';

  @override
  String get backupFile => 'બેકઅપ ફાઇલ';

  @override
  String get backupFileBody =>
      'આમાં બધું હોય છે, તમે પસંદ કરેલા પાસવર્ડથી એન્ક્રિપ્ટ કરેલું. તેને ક્યાંય પણ રાખી શકો છો.';

  @override
  String get backupSave => 'બેકઅપ ફાઇલ સેવ કરો';

  @override
  String get backupOpen => 'ફાઇલ તપાસો કે રિસ્ટોર કરો';

  @override
  String get backupRestore => 'બેકઅપ રિસ્ટોર કરો';

  @override
  String get backupSaved =>
      'બેકઅપ સેવ કર્યું. તે ખૂલે છે કે નહીં તેની ખાતરી કરવા “ફાઇલ તપાસો કે રિસ્ટોર કરો” વાપરો.';

  @override
  String get backupPasswordBody =>
      'આ ફાઇલ માટે પાસવર્ડ પસંદ કરો. પાસવર્ડ ભૂલી જાઓ તો કોઈ તેને પાછો મેળવી આપી શકશે નહીં, એટલે પાસવર્ડ વગર બેકઅપ કાયમ માટે ગુમાવશો.';

  @override
  String get password => 'પાસવર્ડ';

  @override
  String get passwordHint =>
      'એકબીજા સાથે સંબંધ ન હોય તેવા થોડા શબ્દો સૌથી સારા';

  @override
  String get passwordRepeat => 'પાસવર્ડ ફરી એક વાર';

  @override
  String get passwordDiffers => 'બંને પાસવર્ડ અલગ છે';

  @override
  String get passwordShow => 'પાસવર્ડ બતાવો';

  @override
  String get passwordHide => 'પાસવર્ડ છુપાવો';

  @override
  String get encrypting => 'એન્ક્રિપ્ટ થઈ રહ્યું છે…';

  @override
  String get opening => 'ખૂલી રહ્યું છે…';

  @override
  String get restore => 'રિસ્ટોર કરો';

  @override
  String get restorePick => 'ફાઇલ પસંદ કરો';

  @override
  String get restorePickOther => 'બીજી ફાઇલ પસંદ કરો';

  @override
  String get restorePickBody =>
      'Spendlight એ બનાવેલી બેકઅપ ફાઇલ પસંદ કરો. કંઈ પણ બદલાય તે પહેલાં તમે જોઈ શકશો કે તેમાં શું છે.';

  @override
  String get restoreLookFirst =>
      'કંઈ પણ બદલાય તે પહેલાં તમે જોઈ શકશો કે તેમાં શું છે.';

  @override
  String get restoreStepFile => 'બેકઅપ ફાઇલ';

  @override
  String get restoreStepPassword => 'તેનો પાસવર્ડ';

  @override
  String get restoreStepLook => 'તેમાં શું છે તે જુઓ';

  @override
  String get restoreOpen => 'ખોલો';

  @override
  String get restoreWrongPassword =>
      'આ પાસવર્ડથી ફાઇલ ખૂલતી નથી. પાસવર્ડ સાચો જ હોવાની ખાતરી હોય, તો ફાઇલ બગડેલી છે.';

  @override
  String get restoreNewer =>
      'આ બેકઅપ Spendlight ના વધુ નવા વર્ઝનમાં બન્યું છે. પહેલાં એપ અપડેટ કરો.';

  @override
  String get restoreNotOurs => 'આ Spendlight નું પૂરું બેકઅપ નથી.';

  @override
  String get restoreFailed => 'બેકઅપ રિસ્ટોર થઈ શક્યું નહીં. કંઈ બદલાયું નથી.';

  @override
  String get restoreFound => 'આ બેકઅપમાં';

  @override
  String get restoreHere => 'હમણાં આ ફોનમાં';

  @override
  String restoreLoans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count લોન',
      one: '1 લોન',
      zero: '$count લોન',
    );
    return '$_temp0';
  }

  @override
  String restorePeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ઉધાર લેવડદેવડમાં $count વ્યક્તિ',
      one: 'ઉધાર લેવડદેવડમાં 1 વ્યક્તિ',
      zero: 'ઉધાર લેવડદેવડમાં $count વ્યક્તિ',
    );
    return '$_temp0';
  }

  @override
  String restoreEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પ્રસંગો',
      one: '1 પ્રસંગ',
      zero: '$count પ્રસંગ',
    );
    return '$_temp0';
  }

  @override
  String get restoreReplaces =>
      'રિસ્ટોર કરવાથી આ ફોનમાં જે છે તેની જગ્યાએ બેકઅપનો ડેટા આવી જશે. 30 દિવસ સુધી તમે તેને પાછું ફેરવી શકો છો.';

  @override
  String get restoreDone => 'બેકઅપ રિસ્ટોર થયું';

  @override
  String get restoreUndo => 'રિસ્ટોર પાછું ફેરવો';

  @override
  String get restoreUndoBody =>
      'આનાથી આ ફોનમાં પહેલાં જે હતું તે પાછું આવશે. રિસ્ટોર કર્યા પછી જે કંઈ ઉમેર્યું છે તે જતું રહેશે.';

  @override
  String get restoreUndone => 'રિસ્ટોર પાછું ફેરવ્યું';

  @override
  String get csv => 'સ્પ્રેડશીટ ફાઇલ (CSV)';

  @override
  String get csvBody =>
      'બીજા પ્રોગ્રામમાં વાપરવા માટે. તેમાં તમારા મહિના, બિલ, એન્ટ્રી, લક્ષ્યો, લોન, પ્રસંગો અને ઉધાર આપેલા કે લીધેલા પૈસા હોય છે, પણ લિમિટ, થીમ કે તમે ન વાપરેલી કેટેગરી હોતી નથી.';

  @override
  String get csvExport => 'CSV તરીકે એક્સપોર્ટ કરો';

  @override
  String get csvImport => 'CSV ફાઇલ ઇમ્પોર્ટ કરો';

  @override
  String get csvWarning =>
      'આ ફાઇલ એન્ક્રિપ્ટ કરેલી નથી. જેને પણ આ ફાઇલ મળે તે તેને વાંચી શકે છે.';

  @override
  String get importPickBody =>
      'Spendlight, બેંક કે બીજી એપમાંથી એક્સપોર્ટ કરેલી ફાઇલ પસંદ કરો.';

  @override
  String get importStepFile => 'ફાઇલ';

  @override
  String get importStepColumns => 'કઈ કૉલમમાં શું છે';

  @override
  String get importStepCheck => 'તપાસો, પછી ઇમ્પોર્ટ કરો';

  @override
  String get importNew => 'ઇમ્પોર્ટ થશે';

  @override
  String get importHere => 'પહેલેથી અહીં છે';

  @override
  String get importBad => 'વંચાયું નહીં';

  @override
  String get importFirst => 'પહેલી થોડી એન્ટ્રી';

  @override
  String get importNow => 'ઇમ્પોર્ટ કરો';

  @override
  String get importOwn =>
      'આ ફાઇલ Spendlight માંથી એક્સપોર્ટ થઈ છે. જે પહેલેથી અહીં છે તે જેમ છે તેમ જ રહેશે.';

  @override
  String get importColumns => 'કઈ કૉલમમાં શું છે?';

  @override
  String get importNone => 'આ ફાઇલમાં નથી';

  @override
  String get importDate => 'તારીખ';

  @override
  String get importOrder => 'તારીખ આ રીતે લખેલી છે';

  @override
  String get importDayFirst => 'દિવસ, મહિનો, વર્ષ';

  @override
  String get importMonthFirst => 'મહિનો, દિવસ, વર્ષ';

  @override
  String get importYearFirst => 'વર્ષ, મહિનો, દિવસ';

  @override
  String get importSpent => 'ખર્ચેલા પૈસા આ રીતે લખેલા છે';

  @override
  String get importNegative => 'માઇનસમાં';

  @override
  String get importPositive => 'પ્લસમાં';

  @override
  String get importAll => 'આ ફાઇલમાંનું બધું';

  @override
  String get importDecimal => 'રકમ આવી દેખાય છે';

  @override
  String get importHeader => 'પહેલી લાઇનમાં કૉલમનાં નામ છે';

  @override
  String get importNeeds => 'આગળ વધવા તારીખ અને રકમની કૉલમ પસંદ કરો.';

  @override
  String get importUnreadable => 'આ ફાઇલ CSV ફાઇલ તરીકે વાંચી શકાઈ નહીં.';

  @override
  String get importTooLarge => 'આ ફાઇલ ખૂબ મોટી છે.';

  @override
  String get importBrokenOff =>
      'ઇમ્પોર્ટ વચ્ચે અટકી ગયું અને કંઈ ઉમેરાયું નથી. ફરી પ્રયાસ કરો.';

  @override
  String get importOtherMonths =>
      'આ ફાઇલમાં મહિનો અહીં કરતાં જુદી તારીખે શરૂ થાય છે. પહેલાં શરૂઆતની એ જ તારીખ રાખો, અથવા તેને બદલે બેકઅપ ફાઇલ રિસ્ટોર કરો.';

  @override
  String restoreSaved(String date) {
    return 'સેવ કર્યાની તારીખ: $date';
  }

  @override
  String restoreHereSummary(int months, int entries) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months મહિના',
      one: '1 મહિનો',
      zero: '$months મહિના',
    );
    String _temp1 = intl.Intl.pluralLogic(
      entries,
      locale: localeName,
      other: '$entries ખર્ચ',
      one: '1 ખર્ચ',
      zero: '$entries ખર્ચ',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String importColumn(int number) {
    return 'કૉલમ $number';
  }

  @override
  String importCounts(int valid, int duplicates, int rejected) {
    return '$valid ઇમ્પોર્ટ થશે, $duplicates પહેલેથી અહીં છે, $rejected વંચાઈ નહીં';
  }

  @override
  String importBadDate(int line) {
    return 'લાઇન $line: તારીખ વંચાઈ નહીં';
  }

  @override
  String importBadAmount(int line) {
    return 'લાઇન $line: રકમ વંચાઈ નહીં';
  }

  @override
  String importNoAmount(int line) {
    return 'લાઇન $line: આ કૉલમમાં રકમ નથી';
  }

  @override
  String importMoreRejected(int count) {
    return 'અને બીજી $count';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એન્ટ્રી ઇમ્પોર્ટ કરો',
      one: '1 એન્ટ્રી ઇમ્પોર્ટ કરો',
      zero: 'ઇમ્પોર્ટ કરવા માટે કંઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એન્ટ્રી ઇમ્પોર્ટ થઈ',
      one: '1 એન્ટ્રી ઇમ્પોર્ટ થઈ',
      zero: 'કોઈ એન્ટ્રી ઇમ્પોર્ટ થઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String importOwnDone(int added, int skipped) {
    return '$added ઉમેરાઈ, $skipped પહેલેથી અહીં હતી';
  }

  @override
  String importOtherCurrency(String currency) {
    return 'આ ફાઇલ $currencyમાં છે, જે અહીં વપરાતું ચલણ નથી.';
  }

  @override
  String importBadLine(int line) {
    return 'આ ફાઇલની લાઇન $line વાંચી શકાઈ નહીં. કંઈ ઇમ્પોર્ટ થયું નથી.';
  }

  @override
  String balanceBillsBefore(String month) {
    return 'અને $monthનાં આ બિલ?';
  }

  @override
  String get balanceFinished =>
      'આ મહિનો પૂરો થઈ ગયો છે, એટલે તેનું બેલેન્સ હવે ચેક થઈ શકશે નહીં.';

  @override
  String get salaryWhenTitle => 'તમારો પગાર ક્યારે આવ્યો?';

  @override
  String salaryWhenBody(String date) {
    return 'તમે $dateના રોજ બેલેન્સ ચેક કર્યું હતું. જો પૈસા ત્યારે આવી ગયા હતા, તો તે ગણાઈ ગયા છે.';
  }

  @override
  String get arrivedBefore => 'ચેક કર્યું તે પહેલાં';

  @override
  String get arrivedAfter => 'તે પછી';

  @override
  String get spentWhenTitle => 'આ ખર્ચ બેલેન્સ ચેક કર્યા પહેલાં કર્યો હતો?';

  @override
  String get spentWhenBody =>
      'તમે ચેક કર્યું ત્યારે પૈસા ઘટતા હતા. જો આ ખર્ચ તેનો જ ભાગ હોય, તો તે પહેલેથી ગણાઈ ગયો છે.';

  @override
  String get gaveWhenTitle => 'આ પૈસા બેલેન્સ ચેક કર્યા પહેલાં આપ્યા હતા?';

  @override
  String get movedWhenTitle =>
      'આ પૈસા બેલેન્સ ચેક કર્યા પહેલાં ટ્રાન્સફર કર્યા હતા?';

  @override
  String get cameWhenTitle => 'આ પૈસા બેલેન્સ ચેક કર્યા પહેલાં આવ્યા હતા?';

  @override
  String get cameWhenBody =>
      'તમે ચેક કર્યું ત્યારે ધાર્યા કરતાં વધારે પૈસા હતા. જો આ પૈસા તેનો જ ભાગ હોય, તો તે પહેલેથી ગણાઈ ગયા છે.';

  @override
  String get spentBefore => 'હા, પહેલાં';

  @override
  String get spentAfter => 'ના, પછી';

  @override
  String get cardBillHint =>
      'ફક્ત એટલી જ રકમ લખો જે તમે ખરીદી વખતે ઉમેરતા નથી. ઉમેરેલી ખરીદી પહેલેથી ગણાઈ ગઈ છે.';

  @override
  String get undoFailed => 'આ પાછું ફેરવી શકાયું નહીં.';

  @override
  String get goalNeed => 'જરૂરિયાત';

  @override
  String get goalWant => 'ઇચ્છા';

  @override
  String get goalGift => 'ભેટ';

  @override
  String get goalTrip => 'પ્રવાસ';

  @override
  String get goalEmergency => 'ઇમરજન્સી ફંડ';

  @override
  String get goalYearly => 'વાર્ષિક ખર્ચ';

  @override
  String get goalFinished => 'પૂરું થયું';

  @override
  String get goalPaused => 'રોકેલું';

  @override
  String get goalReached => 'પૂરી રકમ ભેગી થઈ';

  @override
  String get goalReachedHow =>
      'આ પૈસા ખર્ચો ત્યારે “લક્ષ્યમાંથી ચૂકવો” પસંદ કરો.';

  @override
  String get goalNoPlan => 'હજી તારીખ કે માસિક રકમ નક્કી નથી';

  @override
  String goalNoMoney(String amount) {
    return 'મહિને $amount જોઈએ, પણ હજી તેના માટે પૈસા પ્લાન કર્યા નથી';
  }

  @override
  String goalReadyIn(String month) {
    return '$monthમાં તૈયાર';
  }

  @override
  String goalTooLate(String month, String date) {
    return '$monthમાં તૈયાર થશે, પણ તમારે $date સુધીમાં જોઈએ છે';
  }

  @override
  String goalTooLateShort(String month) {
    return '$monthમાં તૈયાર, બહુ મોડું';
  }

  @override
  String ofAmount(String amount, String total) {
    return '$totalમાંથી $amount';
  }

  @override
  String goalShare(String amount) {
    return 'આ મહિને $amount';
  }

  @override
  String goalShareShort(String amount, String needed) {
    return 'આ મહિને $amount, પણ $needed જોઈએ';
  }

  @override
  String get goalAdd => 'લક્ષ્ય ઉમેરો';

  @override
  String get goalEdit => 'લક્ષ્ય બદલો';

  @override
  String get moveTop => 'સૌથી ઉપર ખસેડો';

  @override
  String get moveBottom => 'સૌથી નીચે ખસેડો';

  @override
  String get goalsReordered => 'ક્રમ બદલ્યો';

  @override
  String goalsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પૂરાં થયેલાં લક્ષ્યો',
      one: '1 પૂરું થયેલું લક્ષ્ય',
      zero: 'કોઈ લક્ષ્ય પૂરું થયું નથી',
    );
    return '$_temp0';
  }

  @override
  String goalsRunOut(String name) {
    return 'માસિક રકમ અહીં પૂરી થઈ જાય છે: $name';
  }

  @override
  String get goalsEmpty => 'તમે શેના માટે બચત કરો છો?';

  @override
  String get goalsEmptyBody =>
      'પ્રવાસ, ભેટ કે મુશ્કેલ સમય માટે. સૌથી મહત્વનું લક્ષ્ય પહેલું રાખો, માસિક રકમ એ જ ક્રમમાં વહેંચાશે.';

  @override
  String goalsLeaves(String amount, String month) {
    return '$monthમાં ખર્ચવા માટે $amount બચશે';
  }

  @override
  String goalsAllSet(String amount) {
    return 'આ મહિને $amount અલગ રાખ્યા';
  }

  @override
  String get goalThisMonth => 'આ મહિને';

  @override
  String get goalThisMonthDone => 'અલગ રાખ્યા';

  @override
  String goalNeedsNow(String amount) {
    return '$amount જોઈએ';
  }

  @override
  String get goalsTitle => 'લક્ષ્યો';

  @override
  String get goalsAmountNone =>
      'દર મહિને લક્ષ્યો માટે કેટલી રકમ જશે તે પસંદ કરો.';

  @override
  String get goalsAmountChoose => 'રકમ પસંદ કરો';

  @override
  String get goalsAmountTitle => 'દર મહિને લક્ષ્યો માટે';

  @override
  String get goalsAmountBody =>
      'આ એક પ્લાન છે. તમે કહો ત્યારે જ પૈસા અલગ રાખેલા ગણાય છે.';

  @override
  String get goalsAmountLabel => 'મહિનાની રકમ';

  @override
  String get paceGentle => 'ધીમે ધીમે';

  @override
  String get paceSteady => 'મધ્યમ';

  @override
  String get paceStrong => 'ઝડપથી';

  @override
  String get paceNote => 'બિલ પછી જે બચે તેના 10%, 20% કે 35%.';

  @override
  String setAsideAmount(String amount) {
    return '$amount અલગ રાખો';
  }

  @override
  String get setAsideTitle => 'લક્ષ્યો માટે અલગ રાખો';

  @override
  String goalsWaiting(String amount) {
    return 'લક્ષ્યો માટે $amount અલગ રાખો';
  }

  @override
  String get occasionsTitle => 'તહેવારો અને પ્રસંગો';

  @override
  String get occasionAdd => 'પ્રસંગ ઉમેરો';

  @override
  String get occasionEdit => 'પ્રસંગ બદલો';

  @override
  String get occasionsEmpty => 'તહેવાર કે લગ્નનો પ્લાન બનાવો';

  @override
  String get occasionsEmptyBody => 'એક બજેટ, અને તેની પોતાની ખર્ચની યાદી.';

  @override
  String occasionsFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count પૂરા થયેલા પ્રસંગો',
      one: '1 પૂરો થયેલો પ્રસંગ',
      zero: 'કોઈ પ્રસંગ પૂરો થયો નથી',
    );
    return '$_temp0';
  }

  @override
  String get occasionGone => 'આ પ્રસંગ હવે અહીં નથી.';

  @override
  String get occasionDiwali => 'દિવાળી';

  @override
  String get occasionEid => 'ઈદ';

  @override
  String get occasionChristmas => 'ક્રિસમસ';

  @override
  String get occasionDurgaPuja => 'દુર્ગા પૂજા';

  @override
  String get occasionOnam => 'ઓણમ';

  @override
  String get occasionPongal => 'પોંગલ';

  @override
  String get occasionWedding => 'લગ્ન';

  @override
  String get occasionHousewarming => 'વાસ્તુ';

  @override
  String get occasionBirthday => 'જન્મદિવસ';

  @override
  String get occasionTrip => 'પ્રવાસ';

  @override
  String get occasionOther => 'બીજું કંઈક';

  @override
  String get occasionWhat => 'કયો પ્રસંગ છે?';

  @override
  String get occasionBudget => 'બજેટ';

  @override
  String get occasionBudgetHidden =>
      'રકમ છુપાવેલી હોય ત્યારે ગઈ વખતનું બજેટ સાથે આવતું નથી.';

  @override
  String get occasionStart => 'પહેલો દિવસ';

  @override
  String get occasionStartMissing => 'કયા દિવસે શરૂ થાય છે તે પસંદ કરો.';

  @override
  String get occasionEnd => 'છેલ્લો દિવસ';

  @override
  String get occasionCostsPick => 'શરૂઆત માટે ખર્ચની યાદી';

  @override
  String get occasionCostsPickHint =>
      'જે ન જોઈતું હોય તેના પર ટેપ કરો. તમારી પોતાની આઇટમ અને રકમ પછીથી ઉમેરી શકો છો.';

  @override
  String occasionCostsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ગઈ વખતે પ્લાન કરેલી $count આઇટમ સાથે આવશે.',
      one: 'ગઈ વખતે પ્લાન કરેલી 1 આઇટમ સાથે આવશે.',
      zero: 'ગઈ વખતની કોઈ આઇટમ સાથે આવતી નથી.',
    );
    return '$_temp0';
  }

  @override
  String get occasionCostsPaid =>
      'નામ એ જ રાખશો તો બાજુમાં દેખાશે કે ખરેખર કેટલા ચૂકવ્યા હતા.';

  @override
  String get occasionDateMoves =>
      'ઘણા તહેવારો દર વર્ષે જુદી તારીખે આવે છે, એટલે તારીખ તપાસી લો.';

  @override
  String get occasionOnlyGroups =>
      'આ ફક્ત તમારા ખર્ચને એક જગ્યાએ ભેગા કરે છે. તેનાથી આ મહિને કેટલા બચ્યા તે ક્યારેય બદલાતું નથી.';

  @override
  String get costClothes => 'કપડાં';

  @override
  String get costSweets => 'મીઠાઈ અને નાસ્તો';

  @override
  String get costGifts => 'ભેટ';

  @override
  String get costLights => 'લાઇટ અને શણગાર';

  @override
  String get costDecorations => 'શણગાર';

  @override
  String get costFlowers => 'ફૂલો';

  @override
  String get costPujaItems => 'પૂજાનો સામાન';

  @override
  String get costCrackers => 'ફટાકડા';

  @override
  String get costCleaning => 'સફાઈ અને રંગકામ';

  @override
  String get costHelpers => 'ઘરકામ કરનારાં માટે ભેટ';

  @override
  String get costTravel => 'મુસાફરી';

  @override
  String get costFeast => 'તહેવારનું જમણ';

  @override
  String get costEidi => 'ઈદી';

  @override
  String get costCharity => 'દાન';

  @override
  String get costTree => 'ક્રિસમસ ટ્રી અને શણગાર';

  @override
  String get costCake => 'કેક';

  @override
  String get costPandal => 'પૂજાનો ફાળો';

  @override
  String get costEatingOut => 'બહારનું જમવાનું';

  @override
  String get costPotAndRice => 'માટલું, ચોખા અને શેરડી';

  @override
  String get costHall => 'હોલ';

  @override
  String get costCatering => 'જમવાનું અને કેટરિંગ';

  @override
  String get costJewellery => 'ઘરેણાં';

  @override
  String get costPhotos => 'ફોટા અને વીડિયો';

  @override
  String get costInvitations => 'કંકોતરી અને આમંત્રણ';

  @override
  String get costPriest => 'મહારાજ અને વિધિ';

  @override
  String get costMusic => 'સંગીત';

  @override
  String get costMakeUp => 'મેકઅપ અને મહેંદી';

  @override
  String get costGuestStay => 'મહેમાનોના રહેવા-આવવાનો ખર્ચ';

  @override
  String get costReturnGifts => 'રિટર્ન ગિફ્ટ';

  @override
  String get costFurniture => 'નવા ઘરનો સામાન';

  @override
  String get costTickets => 'ટિકિટ';

  @override
  String get costStay => 'હોટેલ કે રહેવાનું';

  @override
  String get costLocalTravel => 'ત્યાં આવવા-જવાનું';

  @override
  String get costSights => 'સાઇટસીઇંગ અને એક્ટિવિટી';

  @override
  String get costSouvenirs => 'શોપિંગ અને યાદગીરી';

  @override
  String occasionDaysToGo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ બાકી',
      one: 'આવતીકાલે',
      zero: 'આજે',
    );
    return '$_temp0';
  }

  @override
  String occasionDayOf(int day, int count) {
    return 'દિવસ $day, કુલ $count';
  }

  @override
  String occasionDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ પહેલાં પૂરો થયો',
      one: 'ગઈકાલે પૂરો થયો',
      zero: 'આજે પૂરો થયો',
    );
    return '$_temp0';
  }

  @override
  String get occasionSpent => 'અત્યાર સુધી ખર્ચ્યા';

  @override
  String get occasionSpentAll => 'કુલ ખર્ચ્યા';

  @override
  String occasionOfBudget(String amount) {
    return '$amount બજેટમાંથી';
  }

  @override
  String occasionOfPlanned(String amount) {
    return 'પ્લાન કરેલા $amountમાંથી';
  }

  @override
  String occasionSpentOf(String amount, String total) {
    return '$totalમાંથી $amount ખર્ચ્યા';
  }

  @override
  String occasionSpentOnly(String amount) {
    return '$amount ખર્ચ્યા';
  }

  @override
  String occasionWillSpare(String amount) {
    return 'બાકીનો ખર્ચ પ્લાન પ્રમાણે થાય, તો બજેટમાંથી $amount બચશે.';
  }

  @override
  String get occasionWillFit =>
      'બાકીનો ખર્ચ પ્લાન પ્રમાણે થાય, તો તે બજેટમાં બરાબર બેસી જશે.';

  @override
  String occasionWillOver(String amount) {
    return 'બાકીનો ખર્ચ પ્લાન પ્રમાણે થાય, તો બજેટ કરતાં $amount વધુ થશે.';
  }

  @override
  String occasionSpare(String amount) {
    return 'બજેટમાંથી હજી $amount બચ્યા છે';
  }

  @override
  String occasionIsOver(String amount) {
    return 'બજેટ કરતાં $amount વધુ';
  }

  @override
  String occasionUnder(String amount) {
    return 'બજેટ કરતાં $amount ઓછા';
  }

  @override
  String get occasionExact => 'બરાબર બજેટ જેટલા';

  @override
  String get occasionPlanned => 'કુલ પ્લાન';

  @override
  String get occasionStillOpen => 'હજી બાકી';

  @override
  String get occasionElsewhere => 'બીજા ખર્ચ';

  @override
  String get occasionElsewhereHint => 'ઉપરની કોઈ આઇટમ માટે નહીં';

  @override
  String get occasionCosts => 'ખર્ચની યાદી';

  @override
  String get occasionCostAdd => 'આઇટમ ઉમેરો';

  @override
  String get occasionCostNew => 'નવી આઇટમ';

  @override
  String get occasionCostEdit => 'આઇટમ બદલો';

  @override
  String get occasionCostsNone =>
      'જે જોઈશે તેની યાદી બનાવો, જેમ કે કપડાં કે જમવાનું. રકમ પછીથી લખી શકાય.';

  @override
  String occasionCostSettle(String name) {
    return '$name: હવે કંઈ ચૂકવવાનું નથી';
  }

  @override
  String occasionCostSpend(String name) {
    return 'આના માટે ખર્ચ ઉમેરો: $name';
  }

  @override
  String get occasionCostPlan => 'પ્લાન';

  @override
  String get occasionCostNoAmount => 'હજી રકમ નથી';

  @override
  String occasionCostOpen(String amount) {
    return '$amount હજી બાકી';
  }

  @override
  String occasionCostOver(String amount) {
    return 'પ્લાન કરતાં $amount વધુ';
  }

  @override
  String occasionCostUnder(String amount) {
    return 'પ્લાન કરતાં $amount ઓછા';
  }

  @override
  String get occasionCostExact => 'પ્લાન પ્રમાણે';

  @override
  String get occasionCostPaid => 'ચૂકવ્યા';

  @override
  String get occasionCostNothing => 'કંઈ ચૂકવ્યું નથી';

  @override
  String occasionCostLast(String amount) {
    return 'ગઈ વખતે $amount';
  }

  @override
  String occasionCostLastPaid(String amount) {
    return 'ગઈ વખતે તમે આના માટે $amount ચૂકવ્યા હતા.';
  }

  @override
  String get occasionCostUseLast => 'એટલો જ પ્લાન રાખો';

  @override
  String occasionCostSoFar(String amount) {
    return 'અત્યાર સુધી ચૂકવ્યા: $amount';
  }

  @override
  String occasionCostSettled(String name) {
    return '$name: હિસાબ પૂરો';
  }

  @override
  String occasionCostReopened(String name) {
    return '$name: ફરી બાકી';
  }

  @override
  String occasionCostDeleted(String name) {
    return 'કાઢી નાખ્યું: $name. તેના માટે જે ચૂકવ્યું તે અહીં હજી ગણાય છે.';
  }

  @override
  String occasionCostRemoved(String name) {
    return 'કાઢી નાખ્યું: $name';
  }

  @override
  String get occasionExpenses => 'ખર્ચ';

  @override
  String get occasionExpensesNone => 'હજી કોઈ ખર્ચ નથી';

  @override
  String get occasionExpensesNoneBody =>
      'અહીંથી જે ઉમેરશો તે અહીં દેખાશે અને તેની આઇટમમાં ગણાશે.';

  @override
  String get occasionPick => 'પહેલાંના ખર્ચ પસંદ કરો';

  @override
  String get occasionPickTitle => 'ખર્ચ પસંદ કરો';

  @override
  String get occasionPickFor => 'આ શેના માટે હતા?';

  @override
  String get occasionPickHint => 'તમે નોંધ, કેટેગરી અને રકમથી શોધી શકો છો.';

  @override
  String get occasionPickNone =>
      'દરેક ખર્ચ પહેલેથી કોઈ પ્રસંગમાં છે, અથવા હજી કોઈ ખર્ચ નથી.';

  @override
  String occasionPickAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ખર્ચ ઉમેરો',
      one: '1 ખર્ચ ઉમેરો',
      zero: 'ખર્ચ પસંદ કરો',
    );
    return '$_temp0';
  }

  @override
  String occasionPicked(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ખર્ચ ઉમેર્યા',
      one: '1 ખર્ચ ઉમેર્યો',
      zero: 'કોઈ ખર્ચ ઉમેર્યો નથી',
    );
    return '$name: $_temp0';
  }

  @override
  String get occasionWhole => 'આખો પ્રસંગ';

  @override
  String get occasionSaving => 'બચત';

  @override
  String get occasionSave => 'આના માટે બચત કરો';

  @override
  String get occasionSaveBody =>
      'લક્ષ્યમાં દર મહિને થોડા પૈસા જાય છે, અને તેમાંથી આ ખર્ચ ચૂકવી શકાય છે.';

  @override
  String get occasionGoalNew => 'નવું લક્ષ્ય બનાવો';

  @override
  String get occasionGoalNone => 'કોઈ લક્ષ્ય નહીં';

  @override
  String get occasionGoalChange => 'બીજું લક્ષ્ય પસંદ કરો';

  @override
  String occasionGoalSet(String goal, String name) {
    return '“$goal” લક્ષ્યમાં હવે આના માટે બચત થાય છે: $name';
  }

  @override
  String occasionGoalUnset(String name) {
    return 'હવે કોઈ લક્ષ્યમાં આના માટે બચત થતી નથી: $name';
  }

  @override
  String occasionGoalLeft(String amount, String name) {
    return '“$name” લક્ષ્યમાં હજી $amount છે. તેનું શું કરવું તે તમે લક્ષ્યના પેજ પર નક્કી કરો.';
  }

  @override
  String occasionOver(String name) {
    return 'આ પ્રસંગ પતી ગયો? $name';
  }

  @override
  String get occasionOverBody =>
      'છેવટે કેટલો ખર્ચ થયો તે જોવા માટે તેને પૂરો કરો.';

  @override
  String get occasionFinish => 'આ પ્રસંગ પૂરો કરો';

  @override
  String get occasionFinishShort => 'પૂરો કરો';

  @override
  String occasionFinishTitle(String name) {
    return 'પ્રસંગ પૂરો કરો: $name';
  }

  @override
  String get occasionFinishBody =>
      'તે જોવા માટે અહીં રહેશે અને આગલી વખતના પ્લાનમાં કામ લાગશે.';

  @override
  String occasionFinishOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આઇટમનો હિસાબ હજી બાકી છે.',
      one: '1 આઇટમનો હિસાબ હજી બાકી છે.',
      zero: 'બધી આઇટમનો હિસાબ પૂરો છે.',
    );
    return '$_temp0';
  }

  @override
  String get occasionMost => 'સૌથી વધુ ખર્ચ આમાં થયો';

  @override
  String occasionDone(String name) {
    return '$name: પૂરો થયો';
  }

  @override
  String get occasionReopen => 'ફરી ખોલો';

  @override
  String occasionReopened(String name) {
    return '$name: ફરી ખોલ્યો';
  }

  @override
  String get occasionNext => 'આગલી વખતનો પ્લાન બનાવો';

  @override
  String get occasionDelete => 'આ પ્રસંગ કાઢી નાખો';

  @override
  String occasionDeleted(String name) {
    return 'કાઢી નાખ્યો: $name. તેના ખર્ચ હજી છે.';
  }

  @override
  String occasionForOne(String name) {
    return 'આના માટે? $name';
  }

  @override
  String get occasionForAny => 'કોઈ પ્રસંગ માટે?';

  @override
  String occasionFor(String name) {
    return 'આના માટે: $name';
  }

  @override
  String occasionForCost(String name, String cost) {
    return 'આના માટે: $name, $cost';
  }

  @override
  String get occasionAsk => 'આ શેના માટે છે?';

  @override
  String get occasionNotFor => 'કોઈ પ્રસંગ માટે નહીં';

  @override
  String get goalCover => 'આ રકમ કોઈ લક્ષ્યમાંથી લો';

  @override
  String get goalTarget => 'તમારે કેટલા જોઈએ છે?';

  @override
  String get goalOpening => 'પહેલેથી બચાવેલા, જો હોય તો';

  @override
  String get goalPace => 'કેવી રીતે બચત કરવી છે?';

  @override
  String get goalByDate => 'તારીખ સુધીમાં';

  @override
  String get goalDate => 'ક્યાં સુધીમાં તૈયાર';

  @override
  String get goalByMonth => 'દર મહિને';

  @override
  String get goalLater => 'પછીથી';

  @override
  String get goalMonthly => 'મહિનાની રકમ';

  @override
  String get goalRepeat => 'ફરી આવે છે';

  @override
  String everyMonths(int count) {
    return 'દર $count મહિને';
  }

  @override
  String goalEffect(String amount, String month) {
    return 'એટલે મહિને $amount, $monthમાં તૈયાર.';
  }

  @override
  String get goalNoBank =>
      'Spendlight ફક્ત હિસાબ રાખે છે. તે કોઈ પૈસા ટ્રાન્સફર કરતી નથી.';

  @override
  String get goalInIt => 'હમણાં આ લક્ષ્યમાં';

  @override
  String goalHolds(String amount) {
    return 'હમણાં તેમાં $amount';
  }

  @override
  String get goalSoFar => 'અત્યાર સુધી અલગ રાખ્યા';

  @override
  String goalOf(String amount) {
    return '$amountમાંથી';
  }

  @override
  String get goalAMonth => 'મહિને';

  @override
  String get goalLess => 'દર મહિને ઓછા';

  @override
  String get goalMore => 'દર મહિને વધુ';

  @override
  String goalPaceSaved(String amount) {
    return 'હવે મહિને $amount';
  }

  @override
  String goalNeededBy(String date) {
    return 'તમારે $date સુધીમાં જોઈએ છે';
  }

  @override
  String goalGets(String amount) {
    return 'આ મહિને તેમાં $amount જશે';
  }

  @override
  String get goalPausedBody => 'તેના માટે પૈસા પ્લાન કર્યા નથી.';

  @override
  String get goalSpentOn => 'આના પર ખર્ચ્યા';

  @override
  String get goalKept => 'બિલ માટે રાખેલા';

  @override
  String get goalNext => 'આગલી વખતનો પ્લાન બનાવો';

  @override
  String goalNextFor(String date) {
    return 'નવું લક્ષ્ય, $date સુધીમાં તૈયાર';
  }

  @override
  String get goalAddMoney => 'પૈસા ઉમેરો';

  @override
  String get goalTakeOut => 'પૈસા બહાર કાઢો';

  @override
  String get goalTakeOutShort => 'બહાર કાઢો';

  @override
  String get goalPause => 'આ લક્ષ્ય થોડા સમય માટે રોકો';

  @override
  String get goalResume => 'આ લક્ષ્ય ફરી શરૂ કરો';

  @override
  String get goalEnd => 'આ લક્ષ્ય પૂરું કરો';

  @override
  String goalEnded(String name) {
    return '$name: પૂરું થયું';
  }

  @override
  String get goalHistory => 'હિસ્ટ્રી';

  @override
  String get goalChartNow => 'હમણાં';

  @override
  String get goalSetAside => 'અલગ રાખ્યા';

  @override
  String takeOutAmount(String amount) {
    return '$amount બહાર કાઢો';
  }

  @override
  String saveAmount(String amount) {
    return '$amount સેવ કરો';
  }

  @override
  String get goalTakenOut => 'બહાર કાઢ્યા';

  @override
  String get goalPurchase => 'ખરીદી';

  @override
  String get goalMoveSpent =>
      'આ પૈસા હવે લક્ષ્યમાં નથી, અથવા કોઈ બિલ માટે રાખેલા છે, એટલે આ એન્ટ્રી રહેવી જ જોઈએ.';

  @override
  String get goalMoveRemoved => 'હિસ્ટ્રીમાંથી કાઢી નાખ્યું';

  @override
  String get goalMoneyFreed => 'પૈસા આ મહિનામાં પાછા આવી ગયા';

  @override
  String get goalMoneyAdded => 'અલગ રાખ્યા';

  @override
  String goalFree(String amount) {
    return 'બાકીના $amount બહાર કાઢો';
  }

  @override
  String get goalNotEnough => 'લક્ષ્યમાં એટલા પૈસા નથી.';

  @override
  String get goalFrom => 'ક્યાંથી લેવા';

  @override
  String goalWithAmount(String name, String amount) {
    return '$name: $amount';
  }

  @override
  String goalLeftAfter(String amount) {
    return 'આ પછી ખર્ચવા માટે બચશે: $amount';
  }

  @override
  String goalEndTitle(String amount) {
    return '$amount ક્યાં જવા જોઈએ?';
  }

  @override
  String get goalEndMonth => 'પાછા આ મહિનામાં';

  @override
  String goalEndOther(String name) {
    return 'આ લક્ષ્યમાં: $name';
  }

  @override
  String get goalEndKeep => 'બચતમાં જ રાખો';

  @override
  String get needs => 'જરૂરિયાતો';

  @override
  String get wants => 'ઇચ્છાઓ';

  @override
  String get savings => 'બચત';

  @override
  String budgetTitle(String month) {
    return '$monthની લિમિટ';
  }

  @override
  String get budgetChange => 'લિમિટ બદલો';

  @override
  String get budgetSet => 'લિમિટ સેટ કરો';

  @override
  String get budgetCategory => 'કેટેગરીની લિમિટ સેટ કરો';

  @override
  String get budgetBody =>
      'લિમિટ ફક્ત માર્ગદર્શન માટે છે. તે પ્લાનમાં દેખાય છે અને ખર્ચવા માટે કેટલા બચ્યા તે ક્યારેય બદલતી નથી.';

  @override
  String get budgetFromMine => 'ગયા મહિના પ્રમાણે';

  @override
  String get budgetNoLimits => 'કોઈ લિમિટ નહીં';

  @override
  String budgetNeedsLow(String amount) {
    return 'ફક્ત જરૂરિયાતનાં બિલ જ $amountનાં છે, જે આનાથી વધારે છે.';
  }

  @override
  String get budgetSavingsNote =>
      'બચતની રકમ એ જ છે જે દર મહિને લક્ષ્યો માટે રાખેલી છે.';

  @override
  String get budgetLimit => 'મહિનાની લિમિટ';

  @override
  String get budgetRemove => 'આ લિમિટ કાઢી નાખો';

  @override
  String percentOfPay(int percent) {
    return 'તમારા પગારના $percent%';
  }

  @override
  String get payFrom => 'ક્યાંથી ચૂકવવું';

  @override
  String get payFromMonth => 'આ મહિનાના પૈસા';

  @override
  String goalPaysPart(String goal, String rest) {
    return 'લક્ષ્યમાંથી $goal ચૂકવાશે. બાકીના $rest આ મહિનામાંથી જશે.';
  }

  @override
  String get goalPaysOnce =>
      'ફક્ત આ મહિના માટે. કૉપિ થયેલાં બિલ ફરી મહિનાના પૈસામાંથી ચૂકવાશે.';

  @override
  String fromGoal(String amount) {
    return 'લક્ષ્યમાંથી $amount';
  }

  @override
  String paidFromGoals(String amount) {
    return 'લક્ષ્યોમાંથી બીજા $amount ચૂકવાયા. તે અલગ રાખ્યા ત્યારે જ ગણાઈ ગયા હતા.';
  }

  @override
  String leftToGoal(String name) {
    return 'આ લક્ષ્યમાં મૂકો: $name';
  }

  @override
  String get incomeFor => 'આ પૈસા ક્યાં જવા જોઈએ?';

  @override
  String get incomeForMonth => 'આ મહિનામાં';

  @override
  String balanceWithGoals(String amount) {
    return 'આમાં લક્ષ્યો માટે મારી પાસેના $amount પણ છે';
  }

  @override
  String get everyYear => 'દર વર્ષે';

  @override
  String get everyTwoYears => 'દર 2 વર્ષે';

  @override
  String goalNeedsMonthly(String amount) {
    return 'મહિને $amount જોઈએ';
  }

  @override
  String goalEffectAlone(String amount) {
    return 'એટલે મહિને $amount. સેવ કર્યા પછી, દર મહિને લક્ષ્યો માટે કેટલી રકમ જશે તે પસંદ કરો, એટલે ક્યારે તૈયાર થશે તે દેખાશે.';
  }

  @override
  String goalEffectNoRoom(String amount) {
    return 'એટલે મહિને $amount, પણ માસિક રકમ ઉપરનાં લક્ષ્યોમાં જ વપરાઈ જાય છે.';
  }

  @override
  String goalEffectShort(String amount, String month) {
    return 'એટલે મહિને $amount. હમણાં લક્ષ્યો માટે જે રકમ છે તે પ્રમાણે તે $monthમાં તૈયાર થશે.';
  }

  @override
  String get goalsNoSalary =>
      'લક્ષ્યો આ મહિનાના પગારની રાહ જુએ છે. પગાર ઉમેર્યો નથી અથવા મોડો છે એમ માર્ક કરેલું છે.';

  @override
  String get goalsNothingLeft =>
      'આ મહિને બધા પૈસા બિલમાં જાય છે, એટલે લક્ષ્યો માટે કંઈ બચતું નથી.';

  @override
  String goalsLittleLeft(String amount) {
    return 'બિલ પછી આ મહિને લક્ષ્યો માટે ફક્ત $amount બચે છે.';
  }

  @override
  String goalStillToPay(String date) {
    return '$date, હજી ચૂકવવાનું બાકી';
  }

  @override
  String get goalGone => 'આ લક્ષ્ય હવે અહીં નથી.';

  @override
  String get goalNextBody =>
      'આ લક્ષ્ય પૂરું થશે અને આગલી વખત માટે નવું શરૂ થશે.';

  @override
  String goalNextBodyDate(String date) {
    return 'આ લક્ષ્ય પૂરું થશે અને $date માટે નવું શરૂ થશે.';
  }

  @override
  String goalNextMoney(String amount) {
    return 'તેમાં હજી જે $amount છે તે નવા લક્ષ્યમાં જશે.';
  }

  @override
  String get goalNextGo => 'શરૂ કરો';

  @override
  String get goalNextDone => 'આગલું લક્ષ્ય શરૂ થયું';

  @override
  String get paceNeeded => 'તમારાં લક્ષ્યો માટે જોઈતી રકમ';

  @override
  String moneyBackGoal(String amount, String goal) {
    return '$amount પાછા “$goal” લક્ષ્યમાં જશે, કારણ કે ખર્ચ તેમાંથી ચૂકવાયો હતો. ખર્ચવા માટે બચેલા પૈસા એટલા જ રહેશે.';
  }

  @override
  String moneyBackPart(String amount, String goal) {
    return '$amount પાછા “$goal” લક્ષ્યમાં જશે, કારણ કે ખર્ચ પહેલાં તેમાંથી ચૂકવાયો હતો. ફક્ત બાકીની રકમથી આ મહિનાનો ખર્ચ ઘટશે.';
  }

  @override
  String intoGoal(String amount) {
    return 'લક્ષ્યમાં $amount';
  }

  @override
  String get debtLent => 'ઉધાર આપ્યા';

  @override
  String get debtGotBack => 'પાછા મળ્યા';

  @override
  String get debtBorrowed => 'ઉધાર લીધા';

  @override
  String get debtPaidBack => 'પાછા આપ્યા';

  @override
  String get debtFromBefore => 'પહેલાંના';

  @override
  String get debtToGetBack => 'તમારે લેવાના';

  @override
  String get debtToPayBack => 'તમારે આપવાના';

  @override
  String debtGetBackAmount(String amount) {
    return 'તમારે $amount લેવાના છે';
  }

  @override
  String debtOweAmount(String amount) {
    return 'તમારે $amount આપવાના છે';
  }

  @override
  String debtWithPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count વ્યક્તિ',
      one: '1 વ્યક્તિ',
      zero: 'કોઈ વ્યક્તિ નહીં',
    );
    return '$_temp0';
  }

  @override
  String debtOwesYou(String name) {
    return 'તમારે લેવાના: $name';
  }

  @override
  String debtYouOwe(String name) {
    return 'તમારે આપવાના: $name';
  }

  @override
  String get debtAllSettled => 'કોઈ હિસાબ બાકી નથી';

  @override
  String get debtSettled => 'હિસાબ પૂરો';

  @override
  String get debtEmptyTitle => 'ઉધાર આપ્યા નથી, લીધા પણ નથી';

  @override
  String get debtEmptyBody =>
      'મિત્રને ઉધાર આપો કે તેની પાસેથી લો, તે અહીં લખી રાખો. ફક્ત નામ લખવાનું છે. Spendlight ક્યારેય તમારા કૉન્ટેક્ટ જોતી નથી.';

  @override
  String get debtRule =>
      'તમે ઉધાર આપો તે પૈસા ખર્ચવા માટે બચેલા પૈસામાંથી ઓછા થાય છે, પણ તે ખર્ચ નથી. પાછા મળે ત્યારે ફરી ઉમેરાઈ જાય છે.';

  @override
  String get debtRuleBorrowed =>
      'તમે ઉધાર લો તે પૈસા ખર્ચવા માટે બચેલા પૈસામાં ઉમેરાય છે, પણ તે આવક નથી. પાછા આપો ત્યારે ફરી ઓછા થાય છે.';

  @override
  String get debtPersonGone => 'આ વ્યક્તિ હવે તમારી યાદીમાં નથી.';

  @override
  String debtAllBack(String amount) {
    return 'પૂરા $amount પાછા મળ્યા';
  }

  @override
  String debtAllPaid(String amount) {
    return 'પૂરા $amount પાછા આપ્યા';
  }

  @override
  String debtSettledWith(String name) {
    return 'હિસાબ પૂરો: $name';
  }

  @override
  String get debtCopy => 'મેસેજ કૉપિ કરો';

  @override
  String get debtCopied => 'કૉપિ થયું. કોઈ પણ ચેટમાં પેસ્ટ કરો.';

  @override
  String debtMessage(String amount) {
    return 'તમારે મને $amount આપવાના છે';
  }

  @override
  String debtMessageFor(String amount, String reason) {
    return 'તમારે મને $amount આપવાના છે ($reason)';
  }

  @override
  String get debtRename => 'નામ બદલો';

  @override
  String get debtRemovePerson => 'યાદીમાંથી કાઢી નાખો';

  @override
  String debtPersonRemoved(String name) {
    return 'યાદીમાંથી કાઢી નાખ્યું: $name';
  }

  @override
  String debtNotSettled(String name) {
    return 'કોઈ હિસાબ ફરી બાકી છે, એટલે આ નામ યાદીમાં રહેશે: $name.';
  }

  @override
  String get debtNameTaken => 'આ નામની બીજી વ્યક્તિ પહેલેથી છે';

  @override
  String get debtNameHelper =>
      'ફક્ત નામ લખો. તમારા કૉન્ટેક્ટ ક્યારેય વંચાતા નથી.';

  @override
  String get debtNote => 'શેના માટે?';

  @override
  String get debtWhat => 'શું થયું';

  @override
  String get debtBefore => 'પહેલાંના';

  @override
  String get debtBeforeHint =>
      'આ પહેલેથી બાકી હતા, એટલે આ મહિને બચેલા પૈસા એટલા જ રહેશે.';

  @override
  String debtLentHint(String amount) {
    return 'પાછા મળે ત્યાં સુધી ખર્ચવા માટે $amount ઓછા બચશે. આ ખર્ચ નથી.';
  }

  @override
  String debtGotBackHint(String amount) {
    return 'ખર્ચવા માટે $amount વધારે બચશે. આ પહેલેથી તમારા જ હતા, એટલે આવક નથી.';
  }

  @override
  String debtBorrowedHint(String amount) {
    return 'પાછા આપો ત્યાં સુધી ખર્ચવા માટે $amount વધારે બચશે. આ આવક નથી.';
  }

  @override
  String debtPaidBackHint(String amount) {
    return 'ખર્ચવા માટે $amount ઓછા બચશે. આ તમારી પાસે થોડા સમય માટે જ હતા, એટલે ખર્ચ નથી.';
  }

  @override
  String debtThenOwesYou(String name, String amount) {
    return 'પછી તમારે આમની પાસેથી $amount લેવાના રહેશે: $name.';
  }

  @override
  String debtThenYouOwe(String name, String amount) {
    return 'પછી તમારે આમને $amount આપવાના રહેશે: $name.';
  }

  @override
  String debtThenSettled(String name) {
    return 'પછી આમની સાથે કોઈ હિસાબ બાકી નહીં રહે: $name.';
  }

  @override
  String debtSaved(String kind, String amount, String name) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'lent': '$name: $amount ઉધાર આપ્યા',
      'gotBack': '$name: $amount પાછા મળ્યા',
      'borrowed': '$name: $amount ઉધાર લીધા',
      'other': '$name: $amount પાછા આપ્યા',
    });
    return '$_temp0';
  }

  @override
  String get splitBill => 'બિલ વહેંચો';

  @override
  String get splitYourShare => 'તમારો ભાગ';

  @override
  String get splitWhole => 'આખું બિલ';

  @override
  String get splitIPaid => 'મેં ચૂકવ્યું';

  @override
  String get splitSomeonePaid => 'મિત્રે ચૂકવ્યું';

  @override
  String get splitWhoPaid => 'કોણે ચૂકવ્યું?';

  @override
  String get splitName => 'મિત્રનું નામ';

  @override
  String get splitAdd => 'આ નામ ઉમેરો';

  @override
  String splitTakeOut(String name) {
    return 'કાઢી નાખો: $name';
  }

  @override
  String get splitEqual => 'સરખા ભાગ';

  @override
  String get splitOwn => 'અલગ અલગ રકમ';

  @override
  String splitPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count વ્યક્તિ',
      one: '1 વ્યક્તિ',
      zero: 'કોઈ વ્યક્તિ નહીં',
    );
    return '$_temp0';
  }

  @override
  String get splitPeopleNote => 'તમે પણ તેમાં ગણાઓ છો';

  @override
  String get splitFewer => 'એક વ્યક્તિ ઓછી';

  @override
  String get splitMore => 'એક વ્યક્તિ વધુ';

  @override
  String get splitYourPart => 'તમારો ભાગ';

  @override
  String splitLentHint(String own, String lent) {
    return 'ફક્ત તમારા ભાગના $own ખર્ચ છે. બાકીના $lent ઉધાર આપેલા છે, અને તમને પાછા મળે ત્યારે ફરી ઉમેરાશે.';
  }

  @override
  String splitOwedHint(String own, String name) {
    return 'તમારા ભાગના $own ખર્ચ છે, અને તે તમારે આમને આપવાના છે: $name. પાછા આપો ત્યારે બચેલા પૈસા ઘટશે.';
  }

  @override
  String get splitNeedsName => 'બિલ કોની સાથે વહેંચવાનું છે તે ઉમેરો.';

  @override
  String get splitNeedsPayer => 'કોણે ચૂકવ્યું તે લખો.';

  @override
  String get splitTooMuch =>
      'બીજાના ભાગ બહુ મોટા છે. તમારા માટે બિલમાં કંઈ બચતું નથી.';

  @override
  String get splitTooSmall => 'આ બિલ વહેંચવા માટે બહુ નાનું છે.';

  @override
  String get splitStop => 'વહેંચવું નથી';

  @override
  String get splitOnlyLend => 'ફક્ત ઉધાર આપો કે લો';

  @override
  String splitPaidFor(String names) {
    return 'તમે આમના માટે ચૂકવ્યું: $names';
  }

  @override
  String splitPaidBy(String name) {
    return 'ચૂકવનાર: $name';
  }

  @override
  String splitShares(String own, String lent) {
    return 'તમારો ભાગ $own, ઉધાર આપ્યા $lent';
  }

  @override
  String splitSavedLent(String saved, String amount) {
    return '$saved. $amount ઉધાર આપ્યા.';
  }

  @override
  String splitSavedOwed(String saved, String name, String amount) {
    return '$saved. તમારે આમને $amount આપવાના છે: $name.';
  }

  @override
  String get splitDeleted => 'ખર્ચ અને તેનો ઉધાર હિસાબ ડિલીટ કર્યો';

  @override
  String get splitDeletedPaid =>
      'ખર્ચ ડિલીટ કર્યો. તેના માટે જે પૈસા પાછા ચૂકવાયા તે હજી “ઉધાર લેવડદેવડ” માં છે.';

  @override
  String get splitMoneyBack =>
      'તમારા પોતાના ભાગના રિફંડ માટે. તેનાથી તમારો ખર્ચ ઘટે છે. મિત્ર પૈસા પાછા આપે ત્યારે આને બદલે “ઉધાર લેવડદેવડ” માં તેમના નામ પર ટેપ કરો.';

  @override
  String incomeInGoal(String goal) {
    return 'આ રકમ “$goal” લક્ષ્ય માટે અલગ રાખી હતી. તમે તેને બદલો કે ડિલીટ કરો તો લક્ષ્ય પણ બદલાશે.';
  }

  @override
  String get importGoalShort =>
      'અહીં પહેલેથી જે છે તેની સાથે ગણીએ તો એક લક્ષ્યમાંથી, તેમાં હોય તેના કરતાં વધારે પૈસા ચૂકવાયા હોત. કંઈ ઇમ્પોર્ટ થયું નથી.';

  @override
  String get goalVeryLong => 'આ ઝડપે 50 વર્ષથી વધુ લાગશે.';

  @override
  String get reminders => 'બિલ રિમાઇન્ડર';

  @override
  String get remindersTurnOn => 'મને બિલ યાદ કરાવો';

  @override
  String get remindersHint =>
      'Spendlight લૉક હોય ત્યારે પણ તમારો ફોન તે બતાવે છે.';

  @override
  String get remindersOffTitle => 'કોઈ બિલ ભુલાશે નહીં';

  @override
  String get remindersOffBody =>
      'ચૂકવવાની તારીખના એક દિવસ પહેલાં, અથવા તમને ફાવે ત્યારે રિમાઇન્ડર મેળવો.';

  @override
  String get remindersBlocked =>
      'તમારો ફોન Spendlight ને નોટિફિકેશન બતાવવા દેતો નથી, એટલે રિમાઇન્ડર આવી શકશે નહીં.';

  @override
  String get remindersStopped =>
      'તમારો ફોન Spendlight ને બેકગ્રાઉન્ડમાં બંધ કરી દે છે, એટલે રિમાઇન્ડર આવશે નહીં.';

  @override
  String get openPhoneSettings => 'ફોનનાં સેટિંગ્સ ખોલો';

  @override
  String get reminderNone => 'હમણાં યાદ કરાવવા જેવું કોઈ બિલ નથી.';

  @override
  String reminderNext(String date, String time) {
    return 'આગલું રિમાઇન્ડર: $date, લગભગ $time';
  }

  @override
  String remindersNoDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિલની ચૂકવવાની તારીખ નથી, એટલે તેમનાં રિમાઇન્ડર નહીં આવે',
      one: '1 બિલની ચૂકવવાની તારીખ નથી, એટલે તેનું રિમાઇન્ડર નહીં આવે',
      zero: 'બધાં બિલની ચૂકવવાની તારીખ છે',
    );
    return '$_temp0';
  }

  @override
  String get remindersWhen => 'ચૂકવવાની તારીખના કેટલા સમય પહેલાં';

  @override
  String get onTheDay => 'એ જ દિવસે';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ',
      one: '1 દિવસ',
      zero: '$count દિવસ',
    );
    return '$_temp0';
  }

  @override
  String daysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ પહેલાં',
      one: '1 દિવસ પહેલાં',
      zero: 'એ જ દિવસે',
    );
    return '$_temp0';
  }

  @override
  String remindersTime(String time) {
    return 'લગભગ $time';
  }

  @override
  String get remindersTimeHint =>
      'બેટરી બચાવવા તમારો ફોન તેને થોડું મોડું બતાવી શકે છે.';

  @override
  String get remindersNewMonth => 'નવો મહિનો તૈયાર કરવાનું પણ યાદ કરાવો';

  @override
  String get remindersShow => 'રિમાઇન્ડરમાં શું દેખાય';

  @override
  String get remindersCount => 'ફક્ત કેટલાં બિલ છે તે';

  @override
  String get remindersNames => 'બિલનાં નામ';

  @override
  String get remindersAmounts => 'નામ અને રકમ';

  @override
  String get remindersCountNote =>
      'Spendlight લૉક હોય ત્યારે આ બતાવવા માટે, તમારો ફોન બિલની સંખ્યા અને તેમની તારીખો એન્ક્રિપ્ટેડ ડેટાની બહાર રાખે છે.';

  @override
  String get remindersAppHides =>
      '“સેટિંગ્સ” માં “રકમ છુપાવો” ચાલુ છે, એટલે રિમાઇન્ડરમાં ફક્ત નામ દેખાય છે.';

  @override
  String get remindersNamesNote =>
      'Spendlight લૉક હોય ત્યારે આ બતાવવા માટે, તમારો ફોન તેને એન્ક્રિપ્ટેડ ડેટાની બહાર રાખે છે. બીજા લોકો તેને તમારી સ્ક્રીન પર જોઈ શકે છે.';

  @override
  String get remindersMissing => 'રિમાઇન્ડર આવતાં નથી?';

  @override
  String get remindersMissingBody =>
      'કેટલાક ફોન વપરાતી ન હોય તેવી એપ બંધ કરી દે છે, જેનાથી રિમાઇન્ડર પણ અટકી જાય છે. તમારા ફોનનાં સેટિંગ્સમાં Spendlight ને આપોઆપ શરૂ થવા દો અને બેટરી કોઈ મર્યાદા વગર વાપરવા દો. રિમાઇન્ડર માટે ઓછામાં ઓછું દર બે મહિને એક વાર Spendlight ખોલવી પણ જરૂરી છે.';

  @override
  String get reminderTest => 'ટેસ્ટ રિમાઇન્ડર મોકલો';

  @override
  String get reminderTestTitle => 'ટેસ્ટ રિમાઇન્ડર';

  @override
  String get reminderTestBody => 'બિલ રિમાઇન્ડર તમારા સુધી પહોંચી શકે છે.';

  @override
  String get reminderTestSent =>
      'હવે Spendlight બંધ કરો. એક-બે મિનિટમાં ટેસ્ટ આવશે.';

  @override
  String get reminderHidden => 'તમારા માટે એક રિમાઇન્ડર છે';

  @override
  String reminderDue(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count બિલ ચૂકવવાનાં છે',
      one: '1 બિલ ચૂકવવાનું છે',
      zero: 'કોઈ બિલ ચૂકવવાનું નથી',
    );
    return '$_temp0, $date સુધીમાં';
  }

  @override
  String reminderDueSeveral(int count, String first, String last) {
    return '$first થી $last સુધીમાં $count બિલ ચૂકવવાનાં છે';
  }

  @override
  String get reminderOpen => 'વિગતો માટે Spendlight ખોલો.';

  @override
  String reminderMore(int count) {
    return 'બીજાં $count';
  }

  @override
  String reminderAutomatic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આપોઆપ ચૂકવાશે. ખાતામાં પૂરતા પૈસા રાખો.',
      one: '1 આપોઆપ ચૂકવાશે. ખાતામાં પૂરતા પૈસા રાખો.',
      zero: 'કોઈ બિલ આપોઆપ ચૂકવાતું નથી.',
    );
    return '$_temp0';
  }

  @override
  String reminderAlsoSetUp(String month) {
    return 'હવે $month તૈયાર કરી શકાય છે.';
  }

  @override
  String get reminderSetUpBody => 'ગયા મહિનાનાં બિલ કૉપિ કરો.';

  @override
  String get reminderLast => 'રિમાઇન્ડર મળતાં રહે તે માટે Spendlight ખોલો';

  @override
  String get reminderLastBody => 'આવતા મહિનાઓનાં બિલનો પ્લાન હજી બન્યો નથી.';

  @override
  String get remindersOffer => 'બિલ ચૂકવવાની તારીખ પહેલાં રિમાઇન્ડર જોઈએ છે?';

  @override
  String get remindersChoose => 'રિમાઇન્ડર પસંદ કરો';

  @override
  String get remindersNo => 'ના, આભાર';

  @override
  String wasDue(String date) {
    return '$date સુધીમાં ચૂકવવાનું હતું';
  }

  @override
  String get reminder => 'રિમાઇન્ડર';

  @override
  String get reminderToPay => 'ચૂકવવાનું યાદ કરાવો';

  @override
  String get reminderPaidAutomatically => 'આપોઆપ ચૂકવાય છે';

  @override
  String get reminderOff => 'રિમાઇન્ડર નહીં';

  @override
  String get reminderAutomaticHint =>
      'UPI AutoPay, EMI અને સ્ટેન્ડિંગ ઇન્સ્ટ્રક્શન માટે. ખાતામાં પૂરતા પૈસા રહે તે માટે એક કે વધુ દિવસ પહેલાં યાદ કરાવાશે. ચૂકવેલું છે એમ તમારે જાતે માર્ક કરવાનું છે.';

  @override
  String get noCategory => 'કેટેગરી વગર';

  @override
  String get insightsHidden => 'રકમ છુપાવેલી છે, એટલે ચાર્ટ પણ છુપાયેલા છે.';

  @override
  String get showAmounts => 'રકમ બતાવો';

  @override
  String insightsNothing(String month) {
    return '$month માટે કંઈ ઉમેર્યું નથી.';
  }

  @override
  String insightsSoFar(String month) {
    return 'બિલ અને ખર્ચ, $monthમાં અત્યાર સુધી';
  }

  @override
  String insightsWhole(String month) {
    return 'બિલ અને ખર્ચ, $month';
  }

  @override
  String get insightsAsTables => 'ટેબલમાં બતાવો';

  @override
  String get insightsAsCharts => 'ચાર્ટમાં બતાવો';

  @override
  String insightsGoals(String amount) {
    return 'લક્ષ્યોમાંથી બીજા $amount ચૂકવાયા, જે આમાં ગણ્યા નથી.';
  }

  @override
  String get insightsUntracked => 'તમારા બેલેન્સ ચેકમાંથી';

  @override
  String get insightsNegative => 'ખર્ચ્યા તેના કરતાં વધારે પાછા મળ્યા';

  @override
  String get paceNoUntracked => 'તમે ન ઉમેરેલો ખર્ચ પણ આમાં ગણ્યો નથી.';

  @override
  String get paceNoGoals => 'લક્ષ્યોમાંથી જે ચૂકવાયું તે આમાં ગણ્યું નથી.';

  @override
  String paceLine(String what, String amount) {
    return '$what: $amount';
  }

  @override
  String paceSoFar(String amount) {
    return 'અત્યાર સુધી: $amount';
  }

  @override
  String paceFirst(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$monthના પહેલા $count દિવસ',
      one: '$monthનો પહેલો દિવસ',
      zero: '$monthના પહેલા $count દિવસ',
    );
    return '$_temp0';
  }

  @override
  String pacePartway(String month) {
    return 'તમે $monthની વચ્ચેથી શરૂઆત કરી, એટલે હજી સાચી સરખામણી થઈ શકે એમ નથી.';
  }

  @override
  String get insightsTrend => 'છ મહિના';

  @override
  String get insightsGroups => 'જરૂરિયાતો, ઇચ્છાઓ અને બચત';

  @override
  String get insightsTables => 'ચાર્ટને બદલે ટેબલ બતાવો';

  @override
  String get stateEmpty => 'કંઈ સેવ કર્યું નથી';

  @override
  String get stateSoFar => 'અત્યાર સુધી';

  @override
  String get stateNotSetUp => 'બિલ ઉમેર્યાં નથી';

  @override
  String statePartway(String date) {
    return '$dateથી';
  }

  @override
  String get stateNothingLogged => 'ખર્ચ ઉમેર્યો નથી';

  @override
  String openMonth(String month) {
    return '$month ખોલો';
  }

  @override
  String get dueDayShort => 'ચૂકવવાની તારીખ';

  @override
  String get trendOutline => 'ફક્ત કિનારીવાળો બાર એટલે અધૂરો મહિનો.';

  @override
  String get trendGroups =>
      'કેટેગરી હમણાં જે રીતે સેટ છે તે પ્રમાણે જરૂરિયાત કે ઇચ્છામાં ગણાય છે.';

  @override
  String chartMore(int count) {
    return 'બીજી $count';
  }

  @override
  String get yearReview => 'વર્ષનું સરવૈયું';

  @override
  String get yearReviewHint =>
      'આખું વર્ષ એક પેજ પર, જેને PDF તરીકે સેવ કરી શકો છો';

  @override
  String get yearPrevious => 'પાછલું વર્ષ';

  @override
  String get yearNext => 'આગલું વર્ષ';

  @override
  String get yearCost => 'બિલ અને ખર્ચ';

  @override
  String get yearCostSoFar => 'અત્યાર સુધીનાં બિલ અને ખર્ચ';

  @override
  String yearEmptyTitle(String year) {
    return '$year માટે બતાવવા જેવું હજી કંઈ નથી';
  }

  @override
  String get yearEmptyBody =>
      'આ વર્ષના કોઈ મહિનામાં બિલ કે ખર્ચ ઉમેરાશે, ત્યારે તેનો સરવાળો અહીં દેખાશે.';

  @override
  String get yearMoneyIn => 'આવેલા પૈસા';

  @override
  String get yearSetAside => 'અલગ રાખ્યા';

  @override
  String get yearTakenOut => 'લક્ષ્યોમાંથી પાછા કાઢ્યા';

  @override
  String get yearLeft => 'બચ્યા';

  @override
  String get yearLeftSoFar => 'અત્યાર સુધી બચ્યા';

  @override
  String get yearShort => 'આવ્યા તેના કરતાં વધુ ગયા';

  @override
  String get yearCarry =>
      'એક મહિનામાંથી બીજા મહિનામાં ગયેલા પૈસા એક જ વાર ગણ્યા છે.';

  @override
  String yearBroughtIn(String amount) {
    return 'આવેલા પૈસામાંથી $amount પહેલાંના બચેલા હતા.';
  }

  @override
  String yearOverspentBefore(String amount) {
    return 'આવેલા પૈસા $amount ઓછા છે, કારણ કે એટલો પહેલાં વધુ ખર્ચ થયો હતો.';
  }

  @override
  String yearUntracked(String amount) {
    return 'ખર્ચમાંથી $amount તમે ઉમેર્યા ન હતા. તે બેલેન્સ ચેકથી મળ્યા.';
  }

  @override
  String yearLeftOut(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ગણ્યા નથી: $months, કારણ કે તેમનાં બિલ ઉમેર્યાં ન હતાં.',
      one: 'ગણ્યો નથી: $months, કારણ કે તેનાં બિલ ઉમેર્યાં ન હતાં.',
      zero: 'બધા મહિના ગણ્યા છે. $months',
    );
    return '$_temp0';
  }

  @override
  String yearPartial(int count, String months) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'અધૂરા મહિના: $months, કારણ કે બધો ખર્ચ ઉમેર્યો ન હતો.',
      one: 'અધૂરો મહિનો: $months, કારણ કે બધો ખર્ચ ઉમેર્યો ન હતો.',
      zero: 'બધા મહિના પૂરા છે. $months',
    );
    return '$_temp0';
  }

  @override
  String get yearMonths => 'મહિના પ્રમાણે';

  @override
  String yearMostExpensive(String month, String amount) {
    return 'સૌથી ખર્ચાળ મહિનો: $month, $amount.';
  }

  @override
  String get yearCategories => 'પૈસા ક્યાં ગયા';

  @override
  String get yearExpenses => 'સૌથી મોટા ખર્ચ';

  @override
  String get yearExpensesHint => 'આ યાદીમાં બિલ નથી.';

  @override
  String yearCompared(String year) {
    return '$year સાથે સરખામણી';
  }

  @override
  String yearComparedMonths(String months) {
    return 'ફક્ત તે મહિના જે બંને વર્ષમાં પૂરા છે: $months.';
  }

  @override
  String get yearNotCompared =>
      'હજી સાચી સરખામણી થઈ શકે એમ નથી. તેના માટે બંને વર્ષમાં પૂરા હોય તેવા ત્રણ મહિના જોઈએ.';

  @override
  String yearWas(String now, String before) {
    return '$now, પહેલાં $before';
  }

  @override
  String get yearSame => 'કોઈ ફેરફાર નથી';

  @override
  String get yearDearer => 'વધેલાં બિલ';

  @override
  String get yearDearerHint =>
      'ફક્ત ફિક્સ રકમવાળાં બિલ. દર વખતે બદલાતાં બિલ ગણ્યાં નથી.';

  @override
  String yearDearerLine(String now, String month, String before) {
    return '$monthથી $now, પહેલાં $before';
  }

  @override
  String get yearGoals => 'પૂરી રકમ ભેગી થઈ હોય તેવાં લક્ષ્યો';

  @override
  String get yearTotal => 'કુલ';

  @override
  String get yearPdf => 'PDF તરીકે સેવ કરો';

  @override
  String get yearPdfHint => 'પ્રિન્ટ કરવા કે સાચવવા, હળવા રંગોમાં';

  @override
  String yearPdfPage(int page, int count) {
    return 'પેજ $page, કુલ $count';
  }

  @override
  String chartBillsOpen(String amount) {
    return 'હજી ન ચૂકવેલાં બિલ, $amount';
  }

  @override
  String chartPartOpen(String amount) {
    return '$amount હજી ચૂકવ્યા નથી';
  }

  @override
  String get chartNotLogged => 'ઉમેર્યો નથી';

  @override
  String get chartEveryday => 'રોજનો ખર્ચ';

  @override
  String get chartNoBills => 'બિલ ગણ્યાં નથી';

  @override
  String chartFirstDays(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'પહેલા $count દિવસ',
      one: 'પહેલો દિવસ',
      zero: 'પહેલા $count દિવસ',
    );
    return '$_temp0: $amount.';
  }

  @override
  String chartAllDays(int count, String amount) {
    return 'બધા $count દિવસ: $amount.';
  }

  @override
  String chartMonthHad(String month, String amount) {
    return '$monthમાં $amount ખર્ચાયા હતા.';
  }

  @override
  String chartMonthHadIn(String month, String amount, int count) {
    return '$monthમાં $count દિવસમાં $amount ખર્ચાયા હતા.';
  }

  @override
  String chartPlanned(String amount) {
    return '$amount પ્લાન કરેલા';
  }

  @override
  String chartPlannedMore(String amount) {
    return 'બીજા $amount પ્લાન કરેલા';
  }

  @override
  String get chartFree => 'બચેલા';

  @override
  String get remindersOnBlocked => 'ચાલુ છે, પણ તમારા ફોને રોક્યાં છે';

  @override
  String get homeWidget => 'વિજેટ';

  @override
  String get homeWidgetAmountsOn => 'રકમ દેખાય છે';

  @override
  String get homeWidgetAmountsOff => 'રકમ છુપાવેલી છે';

  @override
  String get homeWidgetLater => 'Spendlight ખોલો';

  @override
  String get homeWidgetHidden => 'રકમ છુપાવેલી છે';

  @override
  String get homeWidgetAdd => 'હોમ સ્ક્રીન પર ઉમેરો';

  @override
  String get homeWidgetIsThere =>
      'તે તમારી હોમ સ્ક્રીન પર છે. કદ બદલવા તેને ત્યાં દબાવી રાખો.';

  @override
  String get homeWidgetByHand =>
      'ઉમેરવા માટે હોમ સ્ક્રીનની ખાલી જગ્યા દબાવી રાખો, “વિજેટ” પસંદ કરો અને પછી Spendlight.';

  @override
  String get homeWidgetShow => 'રકમ બતાવો';

  @override
  String get homeWidgetShowHint => 'રકમ અને નામ, Spendlight લૉક હોય ત્યારે પણ';

  @override
  String get homeWidgetHiddenNote =>
      'રકમ ન બતાવો તો વિજેટમાં ટપકાં દેખાય છે, કોઈ નામ નહીં.';

  @override
  String get homeWidgetWarning =>
      'રકમ ચાલુ હોય ત્યારે તમારી હોમ સ્ક્રીન જોનાર કોઈ પણ તેને જોઈ શકે છે, Spendlight લૉક હોય ત્યારે પણ. ત્યારે તે તમારા એન્ક્રિપ્ટેડ ડેટાની બહાર રહે છે.';

  @override
  String get homeWidgetAppHides =>
      '“સેટિંગ્સ” માં “રકમ છુપાવો” ચાલુ છે, એટલે વિજેટ પણ રકમ છુપાવે છે.';

  @override
  String get eventCounter => 'Event Counter';

  @override
  String get eventCounterOn => 'તારીખો શેર થાય છે';

  @override
  String get eventCounterOff => 'કંઈ શેર થતું નથી';

  @override
  String get eventCounterDates => 'તારીખો શેર કરો';

  @override
  String get eventCounterDatesHint =>
      'બિલ, લોન અને લક્ષ્ય, અને તેની ઇવેન્ટના બજેટ';

  @override
  String get eventCounterAmounts => 'રકમ સાથે';

  @override
  String get eventCounterAmountsHint =>
      'કેટલા ભરવાના, કેટલા નક્કી કર્યા અને કેટલા ખર્ચાયા';

  @override
  String get eventCounterSees =>
      'ત્યારે Event Counter ને દરેક બિલ, લોન અને લક્ષ્યનું નામ દેખાય છે, અને તે ક્યારે ભરવાનું, ક્યારે પૂરું થવાનું કે ક્યારે તૈયાર હોવું જોઈએ તે દિવસ પણ. તેની ઇવેન્ટ માટે અહીં બનાવેલા બજેટના નામ પણ દેખાય છે.';

  @override
  String get eventCounterWarning =>
      'તે આ બધું Spendlight ના PIN વગર બતાવી શકે છે. ત્યારે તે તમારા એન્ક્રિપ્ટેડ ડેટાની બહાર એક નાની ફાઇલમાં રહે છે.';

  @override
  String get eventCounterForms =>
      'શેર કરવાનું બંધ હોય ત્યારે પણ Event Counter અહીં નામ અને દિવસ ભરેલું ફોર્મ ખોલી શકે છે. તમે “સેવ કરો” ન દબાવો ત્યાં સુધી કંઈ સેવ થતું નથી, અને તમે શું કર્યું તે તેને જણાવાતું નથી.';

  @override
  String get eventCounterAppHides =>
      '“સેટિંગ્સ” માં “રકમ છુપાવો” ચાલુ છે, એટલે Event Counter ને રકમ દેખાતી નથી.';

  @override
  String get quickAddMore => 'ખર્ચ ઉમેરવાની બીજી રીતો';

  @override
  String get quickAddIcon => 'એપના આઇકનથી';

  @override
  String get quickAddIconHint =>
      'Spendlight ના આઇકનને દબાવી રાખો અને “ખર્ચ ઉમેરો” પસંદ કરો.';

  @override
  String get quickAddTile => 'ક્વિક સેટિંગ્સમાંથી';

  @override
  String get quickAddTileHint =>
      'તમારા ફોનનાં ક્વિક સેટિંગ્સ નીચે ખેંચો, ટાઇલ બદલવાનું ખોલો અને “ખર્ચ ઉમેરો” ટાઇલ ઉમેરો.';

  @override
  String get quickAddLock => 'તો પણ પહેલાં તમારો PIN નાખવો પડશે';

  @override
  String get quickAddLockHint =>
      'Spendlight લૉક હોય તો તેને અનલૉક કરો, એટલે ખર્ચ ઉમેરવાનું પેજ ખૂલશે.';

  @override
  String insightsNoSpending(String month) {
    return '$monthમાં કોઈ બિલ કે ખર્ચ નથી.';
  }

  @override
  String backToMonth(String month) {
    return '$month પર પાછા જાઓ';
  }

  @override
  String get welcomeGoogle => 'તમારા હિસાબનો એન્ક્રિપ્ટેડ બેકઅપ રાખે છે';

  @override
  String get haveBackupFile => 'મારી પાસે બેકઅપ ફાઇલ છે';

  @override
  String get safeNone => 'હજી કોઈ બેકઅપ નથી';

  @override
  String get goalGiveMore => 'વધુ આપો';

  @override
  String get safeBody =>
      'આ ફોન ખોવાઈ જાય, તો બધું જતું રહે. બેકઅપ તેને પાછું લાવે છે.';

  @override
  String get safeGoogle => 'Google સાથે બેકઅપ લો';

  @override
  String get shortcutSplit => 'વહેંચો';

  @override
  String get shortcutEvents => 'પ્રસંગો';

  @override
  String get tabBills => 'બિલ';

  @override
  String get tabActivity => 'વ્યવહારો';

  @override
  String get activityEmptyTitle => 'અહીં હજી કંઈ નથી';

  @override
  String get activityEmptyBody =>
      'બધા મહિનાના ખર્ચ, ચૂકવેલાં બિલ, લક્ષ્યો માટેના પૈસા અને ઉધાર આપેલા કે લીધેલા પૈસા અહીં દેખાશે.';

  @override
  String get billPaid => 'ચૂકવેલું બિલ';

  @override
  String billFor(String month) {
    return '$monthનું બિલ';
  }

  @override
  String moveItem(String name) {
    return 'ખસેડો: $name';
  }

  @override
  String movedTo(String name, int position, int count) {
    return '$name: હવે $position નંબર પર, કુલ $count';
  }

  @override
  String get tabs => 'ટેબ';

  @override
  String get tabsShown => 'નીચે દેખાય છે';

  @override
  String get tabsRoom => 'હોમ, અને બીજાં ત્રણ પેજ સુધી';

  @override
  String get tabsMonthHint => 'હંમેશાં પહેલી આવે છે';

  @override
  String get tabsBillsHint => 'ભાડું, EMI અને ફરી ફરી આવતાં બીજાં બિલ';

  @override
  String tabsRemove(String name) {
    return 'કાઢી નાખો: $name';
  }

  @override
  String tabsAdd(String name) {
    return 'ઉમેરો: $name';
  }

  @override
  String get tabsOthers => 'નીચે દેખાતી નથી';

  @override
  String get tabsOthersHint => 'આ તમે હજી પણ “સેટિંગ્સ” માંથી ખોલી શકો છો.';

  @override
  String get tabsFull =>
      'હોમ સાથે ત્રણ સમાય છે. બીજું ઉમેરવા એક કાઢો. આ તમે “સેટિંગ્સ” માંથી ગમે ત્યારે ખોલી શકો છો.';

  @override
  String get layoutUsual => 'મૂળ ગોઠવણી પર પાછા જાઓ';

  @override
  String get layoutReset => 'મૂળ ગોઠવણી પાછી આવી ગઈ';

  @override
  String get layoutIsUsual => 'મૂળ ગોઠવણી';

  @override
  String get layoutIsOwn => 'તમારી પોતાની ગોઠવણી';

  @override
  String get monthLayout => 'હોમ પેજ';

  @override
  String get arrangePage => 'આ પેજ ગોઠવો';

  @override
  String get sectionTop => 'ખર્ચવા માટે બચ્યા, અને જે નક્કી કરવાનું હોય તે';

  @override
  String get sectionTopHint => 'હંમેશાં સૌથી ઉપર';

  @override
  String get sectionGoals => 'લક્ષ્યો માટે પૈસા';

  @override
  String get sectionGoalsHint => 'આ મહિનાનો ભાગ અલગ ન રાખો ત્યાં સુધી દેખાય છે';

  @override
  String get sectionBillsHint => 'હવે પછી ચૂકવવાનાં બિલ';

  @override
  String get sectionLimits => 'લિમિટ';

  @override
  String get sectionLimitsHint => 'દરેક લિમિટમાંથી કેટલી વપરાઈ';

  @override
  String get sectionSpendingHint => 'આ મહિને તમે ઉમેરેલા ખર્ચ';

  @override
  String get limitsNone => 'હજી કોઈ લિમિટ નથી.';

  @override
  String showAll(int count) {
    return 'બધું બતાવો ($count)';
  }

  @override
  String get seeAllActivity => 'બધા વ્યવહારો જુઓ';

  @override
  String get quickEntry => 'ખર્ચ ઉમેરવાની રીત';

  @override
  String get quickEntrySaving => 'ખર્ચ સેવ કરવા માટે';

  @override
  String get quickEntryTap => 'કેટેગરી પર ટેપ કરો';

  @override
  String get quickEntryButton => 'સેવ બટન વાપરો';

  @override
  String get quickEntryColumns => 'એક લાઇનમાં કેટલી';

  @override
  String get quickEntryTwoFit =>
      'તમારા અક્ષરોના કદ સાથે એક લાઇનમાં બે કેટેગરી સમાય છે.';

  @override
  String get quickEntryOrder => 'તેમનો ક્રમ બદલો';

  @override
  String get quickEntryFields => 'વિગતોનાં ખાનાં';

  @override
  String get quickEntryFieldsHint =>
      'છુપાવેલું ખાનું ત્રણ ટપકાં પર ટેપ કરવાથી મળે છે, અને જરૂર પડે ત્યારે આપોઆપ દેખાય છે.';

  @override
  String get date => 'તારીખ';

  @override
  String get payFromGoal => 'લક્ષ્યમાંથી ચૂકવો';

  @override
  String get quickEntryHand => 'એક હાથે';

  @override
  String get leftHanded => 'ડાબા હાથ માટે';

  @override
  String get leftHandedHint => 'ઉમેરવાનું અને ભૂંસવાનું બટન ડાબી બાજુ રાખે છે';

  @override
  String get more => 'વધુ';

  @override
  String get pickCategory => 'કેટેગરી પસંદ કરો';

  @override
  String amountLeft(String amount) {
    return '$amount બચ્યા';
  }

  @override
  String leftBefore(String amount) {
    return 'આ પહેલાં $amount બચ્યા હતા';
  }

  @override
  String get typeAmount => 'રકમ લખો, પછી કેટેગરી પર ટેપ કરો';

  @override
  String get newCategory => 'નવી';

  @override
  String paidFrom(String goal) {
    return 'આમાંથી ચૂકવ્યા: $goal';
  }

  @override
  String get goalPaysAll => 'પૂરી રકમ લક્ષ્યમાંથી ચૂકવાશે.';

  @override
  String goalPaysShare(String goal, String rest) {
    return '$goal, અને આ મહિનામાંથી $rest';
  }

  @override
  String cardAdds(String amount) {
    return '$amount ઉમેરાશે';
  }

  @override
  String sideBySide(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'એક લાઇનમાં $count',
      one: 'એક લાઇનમાં 1',
      zero: 'એક લાઇનમાં $count',
    );
    return '$_temp0';
  }

  @override
  String get settingsMonths => 'તમારા મહિના';

  @override
  String get settingsLook => 'દેખાવ અને ગોઠવણી';

  @override
  String get settingsPrivacy => 'પ્રાઇવસી અને ડેટા';

  @override
  String get look => 'થીમ અને રંગો';

  @override
  String get themeBlackHint =>
      'અંધારામાં પેજ એકદમ કાળું રહે છે. કેટલીક સ્ક્રીન પર આનાથી બેટરી બચે છે.';

  @override
  String get strongText => 'ઘાટા અક્ષર';

  @override
  String get strongTextHint => 'નાના ગ્રે અક્ષર વાંચવા સહેલા બને છે';

  @override
  String get accent => 'બટન અને પસંદ કરેલી વસ્તુઓ';

  @override
  String get backgrounds => 'બેકગ્રાઉન્ડ';

  @override
  String get backgroundsBlack =>
      '“એકદમ કાળી” થીમમાં પેજ અંધારામાં કાળું જ રહે છે. આનાથી શીટ અને લાઇનનો રંગ બદલાય છે.';

  @override
  String get colourOwn => 'તમારો પોતાનો';

  @override
  String get coloursOriginal => 'મૂળ રંગો પર પાછા જાઓ';

  @override
  String get coloursChanged => 'રંગો બદલ્યા';

  @override
  String get colourInk => 'ભૂરો';

  @override
  String get colourTeal => 'મોરપીંછ';

  @override
  String get colourViolet => 'વાયોલેટ';

  @override
  String get colourPlum => 'જાંબુડી';

  @override
  String get colourLeaf => 'લીલું પાન';

  @override
  String get colourSlate => 'સ્લેટ';

  @override
  String get colourLamplight => 'આછો વાદળી';

  @override
  String get colourGrey => 'ગ્રે';

  @override
  String get colourSea => 'દરિયાઈ';

  @override
  String get colourSage => 'સેજ ગ્રીન';

  @override
  String get colourLilac => 'આછો જાંબલી';

  @override
  String get colourRose => 'ગુલાબ';

  @override
  String get hueBrown => 'કથ્થઈ';

  @override
  String get hueOlive => 'ઓલિવ';

  @override
  String get huePink => 'ગુલાબી';

  @override
  String get hueRed => 'લાલ';

  @override
  String get hueOrange => 'નારંગી';

  @override
  String get hueYellow => 'પીળો';

  @override
  String get hueLime => 'પોપટી';

  @override
  String get hueGreen => 'લીલો';

  @override
  String get hueTeal => 'મોરપીંછ';

  @override
  String get hueSky => 'આસમાની';

  @override
  String get hueBlue => 'વાદળી';

  @override
  String get hueViolet => 'વાયોલેટ';

  @override
  String get huePurple => 'જાંબલી';

  @override
  String hueGreyish(String name) {
    return 'ગ્રે જેવો $name';
  }

  @override
  String colourHue(String name) {
    return 'રંગ: $name';
  }

  @override
  String colourStrength(int percent) {
    return 'ઘેરાશ: $percent%';
  }

  @override
  String get colourCode => 'રંગનો કોડ';

  @override
  String get colourCodeHint => 'જો તમારી પાસે હોય તો, જેમ કે 2F6B5E';

  @override
  String get colourCodeWrong => '6 અક્ષર અને આંકડા વાપરો, જેમ કે 2F6B5E';

  @override
  String colourShownAs(String light, String dark) {
    return 'લાઇટમાં $light અને ડાર્કમાં $dark તરીકે દેખાય છે, જેથી બધું વાંચી શકાય.';
  }

  @override
  String get colourLikeAvailable =>
      'આ રંગ તમારી પાસે બચેલા પૈસાના રંગની બહુ નજીક છે. તેને બદલે ચાલે તેવો સૌથી નજીકનો રંગ વાપર્યો છે.';

  @override
  String get colourLikeOver =>
      'આ રંગ વધુ ખર્ચના રંગની બહુ નજીક છે. તેને બદલે ચાલે તેવો સૌથી નજીકનો રંગ વાપર્યો છે.';

  @override
  String get colourPreview => 'એપ કેવી દેખાશે તેનું ઉદાહરણ';

  @override
  String get colourExample => 'અક્ષર અને બટન આવાં દેખાય છે.';

  @override
  String backgroundShownAs(String light, String dark) {
    return 'લાઇટમાં $light અને ડાર્કમાં $dark તરીકે દેખાય છે. પેજ હંમેશાં બહુ આછું કે બહુ ઘેરું હોય છે.';
  }

  @override
  String get cloud => 'Google બેકઅપ';

  @override
  String get cloudBody =>
      'ક્લાઉડમાં એક કૉપિ, જેથી નવા ફોનમાં બધું પાછું મળી શકે.';

  @override
  String get cloudOff => 'બંધ';

  @override
  String get cloudNotHere => 'એપના આ વર્ઝનમાં સેટ કરેલું નથી';

  @override
  String get cloudIntro =>
      'બધા ડેટાની એન્ક્રિપ્ટ કરેલી કૉપિ Google ના ક્લાઉડમાં રાખે છે. નવા ફોનમાં તે તમારા Google એકાઉન્ટ અને બેકઅપ PIN અથવા પાસવર્ડથી પાછી મળે છે.';

  @override
  String get cloudIntroLockTitle => 'આ ફોનમાં જ એન્ક્રિપ્ટ થાય છે';

  @override
  String get cloudIntroLock =>
      'તમારાં નામ, રકમ અને નોંધ આ ફોનમાંથી એન્ક્રિપ્ટ થઈને જ બહાર જાય છે. પાસવર્ડ પસંદ કરો તો આ બેકઅપ ચલાવનારા પણ તે ખોલી શકતા નથી. PIN પસંદ કરો તો તેઓ ખોલી શકે.';

  @override
  String get cloudIntroSeenTitle => 'શું જોઈ શકાય છે';

  @override
  String get cloudIntroSeen =>
      'તેઓ તમારું Google નામ, ફોટો અને ઇમેઇલ એડ્રેસ, તમે ક્યારે સાઇન ઇન કરો છો અને બેકઅપ લો છો, અને બેકઅપ કેટલું મોટું છે તે જોઈ શકે છે.';

  @override
  String get cloudIntroLostTitle => 'જે પસંદ કરો તે યાદ રાખો';

  @override
  String get cloudIntroLost =>
      'નવા ફોનમાં બેકઅપ ખોલવા તેની જરૂર પડશે. ભુલાયેલો પાસવર્ડ કોઈ પાછો મેળવી આપી શકશે નહીં. ભુલાયેલા PIN ને બદલે 3 દિવસ પછી નવો પસંદ કરી શકાય છે.';

  @override
  String get cloudIntroRestore =>
      'જે Google એકાઉન્ટથી બેકઅપ લીધું હતું તેનાથી જ સાઇન ઇન કરો. કંઈ પણ બદલાય તે પહેલાં તમે જોઈ શકશો કે તેમાં શું છે.';

  @override
  String get cloudSignIn => 'Google થી આગળ વધો';

  @override
  String get cloudSignInAgain => 'ફરી સાઇન ઇન કરો';

  @override
  String get cloudNobody => 'સાઇન ઇન પૂરું થયું નહીં. ફરી પ્રયાસ કરો.';

  @override
  String get cloudOtherAccount => 'બીજું એકાઉન્ટ વાપરો';

  @override
  String get cloudNone => 'આ Google એકાઉન્ટ માટે કોઈ બેકઅપ નથી.';

  @override
  String get cloudChoose => 'બેકઅપ પાસવર્ડ પસંદ કરો';

  @override
  String get cloudChooseBody =>
      'નવા ફોનમાં તેની જરૂર પડશે. તેને લખી લો અને સુરક્ષિત જગ્યાએ રાખો. ભુલાઈ જાય તો કોઈ તેને પાછો મેળવી આપી શકશે નહીં.';

  @override
  String get cloudPassword => 'બેકઅપ પાસવર્ડ';

  @override
  String get cloudPasswordWeak =>
      'ઓછામાં ઓછા 10 અક્ષર વાપરો, જેમાં 5 અલગ અલગ હોય, અને ફક્ત આંકડા ન હોય';

  @override
  String get cloudStart => 'બેકઅપ ચાલુ કરો';

  @override
  String get cloudEnter => 'તમારો બેકઅપ પાસવર્ડ નાખો';

  @override
  String get cloudEnterBody =>
      'બેકઅપ ચાલુ કરતી વખતે પસંદ કરેલો પાસવર્ડ, અથવા પછી બદલ્યો હોય તો સૌથી છેલ્લો.';

  @override
  String get cloudUnlock => 'આગળ વધો';

  @override
  String get cloudWrong => 'આ બેકઅપ પાસવર્ડ સાચો નથી.';

  @override
  String get cloudForgot => 'પાસવર્ડ યાદ નથી';

  @override
  String get cloudForgotBody =>
      'ક્લાઉડમાંનું બેકઅપ તેના પાસવર્ડ વગર ખૂલી શકતું નથી. તમે તેને ડિલીટ કરીને નવું શરૂ કરી શકો છો. જો બીજા ફોનમાં બેકઅપ હજી ચાલુ હોય, તો તેને બદલે ત્યાં નવો પાસવર્ડ પસંદ કરો.';

  @override
  String get cloudNow => 'હમણાં બેકઅપ લો';

  @override
  String get cloudSaving => 'બેકઅપ લેવાઈ રહ્યું છે';

  @override
  String get cloudNever => 'હજી કોઈ બેકઅપ નથી';

  @override
  String get cloudLastTitle => 'છેલ્લું બેકઅપ';

  @override
  String get cloudUnchanged => 'ત્યાર પછી કંઈ બદલાયું નથી.';

  @override
  String get cloudEvery => 'આપોઆપ બેકઅપ લો';

  @override
  String get cloudEveryBody =>
      'તમે એપ વાપરતા હો ત્યારે, અને કંઈક બદલાયું હોય તો જ.';

  @override
  String get cloudEveryDay => 'દરરોજ';

  @override
  String get cloudEveryWeek => 'દર અઠવાડિયે';

  @override
  String get cloudEveryNever => 'ક્યારેય નહીં';

  @override
  String get cloudCopies => 'બેકઅપ';

  @override
  String get cloudCopiesBody =>
      'કોઈ એક પર ટેપ કરીને ખોલો અને તેમાં શું છે તે જુઓ. તમે “રિસ્ટોર કરો” પસંદ ન કરો ત્યાં સુધી કંઈ બદલાશે નહીં.';

  @override
  String get cloudCopiesNone => 'હજી કોઈ બેકઅપ નથી.';

  @override
  String get cloudCopyGone =>
      'તેની જગ્યાએ વધુ નવું બેકઅપ આવી ગયું છે. ફરી પસંદ કરો.';

  @override
  String get cloudCopyDamaged => 'આ બેકઅપ ખૂલી શક્યું નહીં. બીજું પસંદ કરો.';

  @override
  String get cloudChange => 'બેકઅપ પાસવર્ડ બદલો';

  @override
  String get cloudNewPassword => 'નવો પાસવર્ડ';

  @override
  String get cloudChanged => 'બેકઅપ પાસવર્ડ બદલ્યો';

  @override
  String get cloudChangeOpens =>
      'ત્યાર પછી તમારાં બધાં બેકઅપ નવા પાસવર્ડથી ખૂલશે, જૂના પાસવર્ડથી નહીં.';

  @override
  String get cloudChangeKnown =>
      'જો બીજું કોઈ જૂનો પાસવર્ડ જાણતું હોય, તો તેને બદલે ક્લાઉડ બેકઅપ ડિલીટ કરો અને નવું શરૂ કરો.';

  @override
  String get cloudTurnOff => 'આ ફોનમાં બંધ કરો';

  @override
  String get cloudTurnOffBody =>
      'આ ફોન હવે બેકઅપ નહીં લે. ક્લાઉડમાં જે છે તે રહેશે, અને તમારા બેકઅપ PIN અથવા પાસવર્ડથી તેને ફરી ચાલુ કરી શકો છો.';

  @override
  String get cloudDelete => 'ક્લાઉડ બેકઅપ ડિલીટ કરો';

  @override
  String get cloudDeleteBody =>
      'આનાથી આ Google એકાઉન્ટનાં બધાં બેકઅપ ક્લાઉડમાંથી ડિલીટ થશે, તમારા બધા ફોન માટે. આ ફોનમાં જે છે તે રહેશે. તે પહેલાં Google તમને ફરી એક વાર સાઇન ઇન કરવાનું કહેશે.';

  @override
  String get cloudDeleted => 'ક્લાઉડ બેકઅપ ડિલીટ કર્યું';

  @override
  String get cloudNeedsYou => 'તમારા બેકઅપ પર ધ્યાન આપવાની જરૂર છે';

  @override
  String get cloudLastToday => 'છેલ્લું બેકઅપ આજે';

  @override
  String get cloudShrunk =>
      'આ ફોનમાં છેલ્લા બેકઅપ કરતાં ઘણી ઓછી એન્ટ્રી છે, એટલે બેકઅપ લેવાયું નથી. કંઈ ખૂટતું હોય તો પહેલાંનું બેકઅપ ખોલો. આ બરાબર હોય તો જેમ છે તેમ બેકઅપ લો.';

  @override
  String get cloudShrunkGo => 'જેમ છે તેમ બેકઅપ લો';

  @override
  String get cloudOtherPhone =>
      'સૌથી છેલ્લું બેકઅપ આ ફોનનું નથી. તેને અહીં રિસ્ટોર કરવા ખોલો, અથવા આ ફોનમાં જે છે તે રાખો અને તેનું બેકઅપ લો. બંનેને ભેગાં કરી શકાતાં નથી.';

  @override
  String get cloudOtherPhoneGo => 'આ ફોનમાં જે છે તે રાખો';

  @override
  String get cloudGone =>
      'બેકઅપ ડિલીટ થયું છે, અથવા બીજા ફોનમાં ફરીથી શરૂ થયું છે. આ ફોનમાંથી હમણાં કંઈ બેકઅપ થતું નથી.';

  @override
  String get cloudGoneGo => 'ફરીથી સેટ કરો';

  @override
  String get cloudOffline => 'કનેક્શન નથી. ઇન્ટરનેટ તપાસો અને ફરી પ્રયાસ કરો.';

  @override
  String get cloudAsksAgain =>
      'આગલા બેકઅપ પહેલાં Google તમને ફરી સાઇન ઇન કરવાનું કહે છે.';

  @override
  String get cloudBusy =>
      'બેકઅપ સેવાની હમણાંની લિમિટ પૂરી થઈ ગઈ છે. આ ફોનમાંનું બધું સુરક્ષિત છે. આવતીકાલે ફરી પ્રયાસ કરો.';

  @override
  String get cloudChangedElsewhere =>
      'એ જ સમયે બીજા ફોને બેકઅપ વાપર્યું. ફરી પ્રયાસ કરો.';

  @override
  String get cloudRefused =>
      'Google એપના આ વર્ઝનને બેકઅપ માટે સ્વીકારતું નથી. આ ફોનમાંનું બધું સુરક્ષિત છે.';

  @override
  String get cloudTemporary =>
      'Google માં હમણાં કોઈ સમસ્યા છે. થોડી વાર પછી ફરી પ્રયાસ કરો.';

  @override
  String get cloudTooLarge =>
      'ક્લાઉડ બેકઅપ માટે આ બહુ મોટું છે. તેને બદલે બેકઅપ ફાઇલ સેવ કરો.';

  @override
  String get cloudHasOlder =>
      'આ Google એકાઉન્ટમાં પહેલેથી બેકઅપ છે. કોઈ એકને અહીં રિસ્ટોર કરવા ખોલો, અથવા આ ફોનમાં જે છે તે રાખો અને તેનું બેકઅપ લો. બંનેને ભેગાં કરી શકાતાં નથી.';

  @override
  String get cloudNoSignIn =>
      'Google માં સાઇન ઇન થઈ શક્યું નહીં. ઇન્ટરનેટ તપાસો, આ ફોનમાં Google એકાઉન્ટ છે કે નહીં તે જુઓ, અને ફરી પ્રયાસ કરો.';

  @override
  String get cloudUnsurePassword =>
      'કનેક્શન ખોટા સમયે તૂટી ગયું. હમણાં જૂનો પાસવર્ડ ચાલતો હોય કે નવો, તે નક્કી નથી. તેને ફરી એક વાર બદલો, અને ત્યાર પછી જ લખી લો.';

  @override
  String get cloudWrongAccount =>
      'આ બીજું Google એકાઉન્ટ છે. એકાઉન્ટ બદલવા પહેલાં આ ફોનમાં બેકઅપ બંધ કરો.';

  @override
  String get cloudFailed => 'આ થઈ શક્યું નહીં. ફરી પ્રયાસ કરો.';

  @override
  String get cloudSeeWhat => 'શું કરવું તે જુઓ';

  @override
  String cloudLastWhen(String moment) {
    return 'છેલ્લું બેકઅપ: $moment';
  }

  @override
  String momentToday(String time) {
    return 'આજે, $time';
  }

  @override
  String momentYesterday(String time) {
    return 'ગઈકાલે, $time';
  }

  @override
  String get fromGoogle => 'Google માંથી પાછું મેળવો';

  @override
  String get eraseFilesStay =>
      'તમે સેવ કરેલી બેકઅપ ફાઇલો જ્યાં છે ત્યાં જ રહેશે.';

  @override
  String get eraseCloudStays =>
      'ક્લાઉડમાંનાં તમારાં બેકઅપ રહેશે, અને બેકઅપ ફાઇલો પણ. ક્લાઉડ બેકઅપ પણ ડિલીટ કરવું હોય, તો પહેલાં “બેકઅપ અને ફાઇલો” માં જઈને તે કરો.';

  @override
  String cloudLast(String date) {
    return 'છેલ્લું બેકઅપ $date';
  }

  @override
  String get about => 'Spendlight વિશે';

  @override
  String get aboutBody =>
      'મહિનાના પૈસાનો પ્લાન બનાવવાની ખાનગી એપ. ફ્રી અને ઓપન સોર્સ. જાહેરાત નહીં, ટ્રેકિંગ નહીં અને એકાઉન્ટની જરૂર નહીં.';

  @override
  String get aboutAdvice =>
      'Spendlight હિસાબ રાખવામાં મદદ કરે છે. તે નાણાકીય સલાહ આપતી નથી.';

  @override
  String get aboutPrivacy => 'પ્રાઇવસી પૉલિસી';

  @override
  String get aboutPrivacyHint => 'શું ક્યાં રખાય છે અને કોણ જોઈ શકે છે';

  @override
  String get aboutSource => 'સોર્સ કોડ';

  @override
  String get aboutSourceHint =>
      'કોઈ પણ તેને વાંચી, વાપરી અને સુધારી શકે છે (MIT લાઇસન્સ)';

  @override
  String get aboutProblem => 'સમસ્યા કે નવો વિચાર જણાવો';

  @override
  String get aboutProblemHint =>
      'ત્યાં તમે જે લખો તે બધા વાંચી શકે છે. તમારી રકમ લખશો નહીં.';

  @override
  String get aboutSecurity => 'સુરક્ષાની સમસ્યા જણાવો';

  @override
  String get aboutLicences => 'એપ જેનાથી બની છે તેનાં લાઇસન્સ';

  @override
  String get aboutDeveloper => 'ડેવલપર';

  @override
  String get opensBrowser => 'બ્રાઉઝર ખૂલશે';

  @override
  String get language => 'ભાષા';

  @override
  String get languageIntro =>
      'તમે પસંદ કરેલી ભાષા એપમાં બધે દેખાય છે, લૉક સ્ક્રીન, રિમાઇન્ડર અને હોમ સ્ક્રીન પર પણ. તમે જાતે લખેલું જેમ છે તેમ જ રહે છે.';

  @override
  String get languageIsNew =>
      'આ અનુવાદ નવો છે અને ગુજરાતી જેમની માતૃભાષા છે તેવી કોઈ વ્યક્તિએ હજી તેને તપાસ્યો નથી. કેટલાક શબ્દો અજુગતા કે ખોટા લાગી શકે. તારીખ અને રકમ તમારા ફોનના પ્રદેશ પ્રમાણે દેખાય છે.';

  @override
  String get languageReport => 'ખોટો શબ્દ જણાવો';

  @override
  String get setAsideNow => 'અલગ રાખો';

  @override
  String twoSentences(String first, String second) {
    return '$first. $second.';
  }

  @override
  String get deviceAuthTitle => 'આ તમે જ છો તે બતાવો';

  @override
  String get deviceAuthHint => 'તમારા ફિંગરપ્રિન્ટ, ચહેરા કે સ્ક્રીન લૉકથી';

  @override
  String aboutVersion(String version) {
    return 'વર્ઝન $version';
  }

  @override
  String get amountHidden => 'રકમ છુપાવેલી છે';

  @override
  String get suggestionNo => 'ના';

  @override
  String get suggestionStop => 'આ બંધ કરો';

  @override
  String get suggestionStopLabel => 'આવાં સૂચનો બંધ કરો';

  @override
  String get pinAgain => 'હવે તમે ફરી તમારો PIN નાખી શકો છો';

  @override
  String get iconCoffee => 'કૉફી';

  @override
  String get iconCar => 'કાર';

  @override
  String get iconFuel => 'પેટ્રોલ';

  @override
  String get iconTravel => 'મુસાફરી';

  @override
  String get iconClothes => 'કપડાં';

  @override
  String get iconPhone => 'ફોન';

  @override
  String get iconFitness => 'ફિટનેસ';

  @override
  String get iconEducation => 'શિક્ષણ';

  @override
  String get iconChildren => 'બાળકો';

  @override
  String get iconPets => 'પાળતુ પ્રાણી';

  @override
  String get iconGiving => 'દાન';

  @override
  String get iconGames => 'ગેમ્સ';

  @override
  String get iconSubscriptions => 'સબસ્ક્રિપ્શન';

  @override
  String get iconWork => 'કામ';

  @override
  String get suggestions => 'સૂચનો';

  @override
  String get suggestionsIntro =>
      'તમે જે ઉમેર્યું છે તેના પરથી આ ફોનમાં જ તૈયાર થાય છે. તમે ટેપ ન કરો ત્યાં સુધી કોઈ રકમ સેવ થતી કે બદલાતી નથી.';

  @override
  String get suggestionsOnPhone => 'આ ફોનમાં જ તૈયાર થાય છે';

  @override
  String get suggestionsAllOn => 'બધાં ચાલુ';

  @override
  String get suggestionsAllOff => 'બધાં બંધ';

  @override
  String suggestionsSomeOn(int count) {
    return '$count ચાલુ';
  }

  @override
  String get suggestionsAdding => 'ખર્ચ ઉમેરતી વખતે';

  @override
  String get suggestionsAhead => 'આગળ શું આવશે';

  @override
  String get suggestUsualHint => 'એક ટેપમાં ઉમેરવા તૈયાર';

  @override
  String get suggestNotesHint => 'નોંધ ભરી આપે છે અને તેની કેટેગરી પસંદ કરે છે';

  @override
  String get suggestBillsHint => 'ખર્ચ કોઈ બિલ જેવો લાગે ત્યારે પૂછે છે';

  @override
  String get suggestTwiceHint => 'એ જ ખર્ચ પહેલેથી હોય ત્યારે જણાવે છે';

  @override
  String get suggestLeavesHint => 'સેવ કરતાં પહેલાં બતાવે છે';

  @override
  String get suggestRangeHint => 'પાછલા મહિનાઓ પરથી અંદાજ, આટલાથી આટલા';

  @override
  String get suggestMonthlyHint => 'તેમને બિલ બનાવવા છે કે નહીં તે પૂછે છે';

  @override
  String get suggestAmountsHint =>
      'બિલ કૉપિ કરતી વખતે ખરેખર ચૂકવેલી રકમ સૂચવે છે';

  @override
  String get suggestYearlyHint => 'તેમના માટે બચત કરવાનું યાદ કરાવે છે';

  @override
  String get suggestUsual => 'તમારા રેગ્યુલર ખર્ચ';

  @override
  String get suggestNotes => 'કેટેગરી અને નોંધ';

  @override
  String get suggestBills => 'બે વાર ગણાયેલાં બિલ';

  @override
  String get suggestTwice => 'બે વાર ઉમેરાયેલા ખર્ચ';

  @override
  String get suggestLeaves => 'ખર્ચ પછી કેટલા બચશે';

  @override
  String get suggestRange => 'મહિનો કેવો પૂરો થઈ શકે';

  @override
  String get suggestMonthly => 'ફરી ફરી આવતા ખર્ચ';

  @override
  String get suggestAmounts => 'બિલની રકમ';

  @override
  String get suggestYearly => 'વાર્ષિક ખર્ચ';

  @override
  String get suggestionsStop => 'આ બંધ કરો';

  @override
  String get suggestionsStopAll => 'સૂચનો બંધ કરો';

  @override
  String get suggestionsStopped => 'હવે આ તમને નહીં દેખાય.';

  @override
  String get suggestionsAskAgain =>
      'જેના માટે મેં “ના” કહ્યું હતું તે બધું ફરી પૂછો';

  @override
  String get suggestionsAsksAgain => 'Spendlight આના વિશે ફરી પૂછી શકે છે.';

  @override
  String get stopUsual => 'રેગ્યુલર ખર્ચ બતાવવાનું બંધ કરો';

  @override
  String get stopCategories => 'કેટેગરી સૂચવવાનું બંધ કરો';

  @override
  String get stopNotes => 'નોંધ સૂચવવાનું બંધ કરો';

  @override
  String get stopBills => 'બિલ વિશે પૂછવાનું બંધ કરો';

  @override
  String get usual => 'રેગ્યુલર';

  @override
  String usualWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String usualReason(int days, int within) {
    return 'કારણ કે છેલ્લા $within દિવસમાં $days દિવસ તમે આ ઉમેર્યું છે.';
  }

  @override
  String get usualHide => 'આ છુપાવો';

  @override
  String billTick(String name) {
    return 'ચૂકવેલું માર્ક કરો: $name';
  }

  @override
  String billTickHint(String date) {
    return '$date સુધીમાં ચૂકવવાનું બિલ, પહેલેથી ગણેલું છે';
  }

  @override
  String get billTickHintNoDate => 'બાકી બિલ, પહેલેથી ગણેલું છે';

  @override
  String billTicked(String name) {
    return '$name: ચૂકવ્યું';
  }

  @override
  String savedAlsoAt(String saved, String time) {
    return '$saved. તમે આ જ ખર્ચ આ સમયે પણ ઉમેર્યો હતો: $time.';
  }

  @override
  String savedAlreadyThere(String saved) {
    return '$saved. તે દિવસ માટે આ જ ખર્ચ પહેલેથી છે.';
  }

  @override
  String savedBillPaid(String saved, String name, String amount) {
    return '$saved. ચૂકવેલું માર્ક કરેલું છે: $name, $amount.';
  }

  @override
  String countedTwice(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return 'તમે $dateના રોજ “$category” કેટેગરીમાં $amount ઉમેર્યા. શું તે “$bill” બિલની ચુકવણી હતી?';
  }

  @override
  String countedTwiceBill(
    String amount,
    String category,
    String date,
    String bill,
  ) {
    return 'તમે $dateના રોજ “$category” કેટેગરીમાં $amount ઉમેર્યા. શું તે આની ચુકવણી હતી: $bill?';
  }

  @override
  String countedTwiceReason(String amount) {
    return 'કારણ કે $amountનું બિલ હજી બાકી છે, એટલે બંને ગણાય છે.';
  }

  @override
  String get countedTwiceYes => 'હા, એ જ ચુકવણી';

  @override
  String countedTwiceDone(String bill) {
    return '$bill: ચૂકવ્યું. અલગ ઉમેરેલો ખર્ચ કાઢી નાખ્યો.';
  }

  @override
  String noteWasAlways(String note, String category, int count) {
    return '“$note” છેલ્લી $count વખત આ કેટેગરીમાં હતું: $category';
  }

  @override
  String noteWasMostly(String note, String category) {
    return '“$note” મોટા ભાગે આ કેટેગરીમાં હતું: $category';
  }

  @override
  String noteWord(String word) {
    return '“$word” શબ્દને લીધે';
  }

  @override
  String noteNotFor(String note) {
    return 'આના માટે નહીં: $note';
  }

  @override
  String movedMore(String to, int count, String note, String from) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'આ મહિને “$note” ના બીજા $count ખર્ચ આ કેટેગરીમાં છે: $from',
      one: 'આ મહિને “$note” નો બીજો 1 ખર્ચ આ કેટેગરીમાં છે: $from',
      zero: 'આ મહિને “$note” ના બીજા કોઈ ખર્ચ આ કેટેગરીમાં નથી: $from',
    );
    return 'કેટેગરી હવે $to છે. $_temp0.';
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
      other: '$monthમાં “$note” ના બીજા $count ખર્ચ આ કેટેગરીમાં છે: $from',
      one: '$monthમાં “$note” નો બીજો 1 ખર્ચ આ કેટેગરીમાં છે: $from',
      zero: '$monthમાં “$note” ના બીજા કોઈ ખર્ચ આ કેટેગરીમાં નથી: $from',
    );
    return 'કેટેગરી હવે $to છે. $_temp0.';
  }

  @override
  String moveThemToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'તેમને પણ ખસેડો',
      one: 'તેને પણ ખસેડો',
      zero: 'કંઈ ખસેડવાનું નથી',
    );
    return '$_temp0';
  }

  @override
  String movedTogether(int count, String to) {
    return '$count ખસેડ્યા, હવે કેટેગરી $to';
  }

  @override
  String leaves(String amount) {
    return '$amount બચશે';
  }

  @override
  String leavesPerDay(String perDay) {
    return 'આવતીકાલથી રોજના લગભગ $perDay';
  }

  @override
  String leavesTooMuch(String amount) {
    return 'બચ્યા છે તેના કરતાં $amount વધારે';
  }

  @override
  String leavesGoalPays(String goal) {
    return 'આ લક્ષ્યમાંથી ચૂકવાશે: $goal. આ મહિનામાંથી કંઈ નહીં જાય.';
  }

  @override
  String get search => 'શોધો';

  @override
  String get searchHint => 'નોંધ, બિલ કે રકમ શોધો';

  @override
  String get searchOften => 'વારંવાર';

  @override
  String searchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મળ્યાં',
      one: '1 મળ્યું',
      zero: 'કંઈ મળ્યું નહીં',
    );
    return '$_temp0';
  }

  @override
  String searchLast(String found, String date, String amount) {
    return '$found. છેલ્લે: $date, $amount';
  }

  @override
  String searchLastNoAmount(String found, String date) {
    return '$found. છેલ્લે: $date';
  }

  @override
  String searchNothing(String text) {
    return '“$text” માટે કંઈ મળ્યું નહીં';
  }

  @override
  String get searchNothingHint =>
      'થોડા અક્ષર પૂરતા છે. તમે કેટેગરી કે મહિનો પણ શોધી શકો છો.';

  @override
  String get searchClear => 'શોધ સાફ કરો';

  @override
  String get searchOver => 'વધુ,વધારે,ઉપર,vadhu,vadhare,upar';

  @override
  String get searchUnder => 'ઓછા,ઓછું,ઓછી,નીચે,ochha,ochhu,niche';

  @override
  String get addAgain => 'આજે ફરી ઉમેરો';

  @override
  String useAmount(String amount) {
    return '$amount વાપરો';
  }

  @override
  String get amountSameTwice => 'છેલ્લી 2 વખત તમે આટલા જ ચૂકવ્યા હતા';

  @override
  String amountMiddle(String low, String middle, String high) {
    return 'છેલ્લી 3 રકમમાંથી વચ્ચેની: $low, $middle, $high';
  }

  @override
  String amountSeason(String month) {
    return 'ગયા વર્ષે $monthમાં આટલી રકમ હતી';
  }

  @override
  String get alsoPaid => 'તમે આ પણ ચૂકવ્યું';

  @override
  String nameWithAmount(String name, String amount) {
    return '$name $amount';
  }

  @override
  String get alsoPaidHint => 'સતત 3 મહિના જાતે ઉમેરેલું';

  @override
  String monthly(String name, String amount, String day) {
    return '$name, દર મહિને $day તારીખની આસપાસ લગભગ $amount. આને બિલ બનાવવું છે?';
  }

  @override
  String get monthlyReason => 'કારણ કે તમે આ સતત 3 મહિના ઉમેર્યું છે.';

  @override
  String seldom(String name, String amount, int count) {
    return '$name, દર $count મહિને લગભગ $amount. આને બિલ બનાવવું છે?';
  }

  @override
  String seldomReason(int count) {
    return 'કારણ કે તમે આ સતત 3 વખત દર $count મહિને ઉમેર્યું છે.';
  }

  @override
  String get monthlyYes => 'બિલ બનાવો';

  @override
  String monthlyDone(String name) {
    return 'હવે બિલ છે: $name. બચેલા પૈસા એટલા જ રહેશે.';
  }

  @override
  String rangeLatest(int count) {
    return 'તમારા છેલ્લા $count મહિના જેવું ચાલે તો:';
  }

  @override
  String rangeEarlier(int count) {
    return 'પહેલાંના $count મહિના જેવું ચાલે તો:';
  }

  @override
  String rangeLeft(String low, String high) {
    return 'અંતે $low થી $high બચશે';
  }

  @override
  String rangeOverToLeft(String over, String left) {
    return '$over વધુ ખર્ચાય ત્યાંથી લઈને $left બચે ત્યાં સુધી';
  }

  @override
  String rangeOver(String low, String high) {
    return '$low થી $high વધુ ખર્ચ';
  }

  @override
  String rangeSpent(int days, String low, String high) {
    return 'તે મહિનાઓના છેલ્લા $days દિવસમાં તમે $low થી $high ખર્ચ્યા હતા. તમારાં બાકી બિલ પહેલેથી બાદ કરેલાં છે.';
  }

  @override
  String rangeGoals(String amount) {
    return 'તમે લક્ષ્યો માટે પ્લાન કરેલા $amount આમાંથી હજી બાદ કર્યા નથી.';
  }

  @override
  String get rangeStop => 'આ બતાવવાનું બંધ કરો';

  @override
  String yearlyPaid(String name, String amount) {
    return '$name, $amount. આગલી વખત માટે દર મહિને થોડી બચત કરવી છે?';
  }

  @override
  String get yearlyPaidReason =>
      'કારણ કે વીમો, ફી અને ટેક્સ ઘણી વાર ફરી આવે છે.';

  @override
  String get yearlySave => 'આના માટે બચત કરો';

  @override
  String get comingUp => 'આવનારા ખર્ચ';

  @override
  String coming(String name, String date, String amount) {
    return '$name: $dateની આસપાસ આવી શકે. ગયા વર્ષે $amount હતા.';
  }

  @override
  String comingThisYear(String name, String date, String amount) {
    return '$name: $dateની આસપાસ આવી શકે. ગઈ વખતે $amount હતા.';
  }

  @override
  String comingReason(String month) {
    return 'કારણ કે તમે ગયા વર્ષે $monthમાં આ ચૂકવ્યું હતું.';
  }

  @override
  String comingReasonThisYear(String month) {
    return 'કારણ કે તમે આ વર્ષે $monthમાં આ ચૂકવ્યું હતું.';
  }

  @override
  String comingReasonTwice(String month) {
    return 'કારણ કે છેલ્લાં 2 વર્ષ તમે $monthમાં આ ચૂકવ્યું હતું.';
  }

  @override
  String get comingNo => 'આ વર્ષે નહીં';

  @override
  String comingNoTo(String name) {
    return 'આ વર્ષે નહીં: $name';
  }

  @override
  String comingSaveFor(String name) {
    return 'આના માટે બચત કરો: $name';
  }

  @override
  String get updates => 'અપડેટ';

  @override
  String get updatesNewSign => 'નવું વર્ઝન';

  @override
  String get updatesJustNow => 'હમણાં જ અપડેટ થયું';

  @override
  String get updatesChanged => 'આટલું બદલાયું છે';

  @override
  String get updatesContinue => 'આગળ વધો';

  @override
  String updatesHave(String version, int megabytes) {
    return 'તમારી પાસે $version છે · $megabytes MB';
  }

  @override
  String get updatesNow => 'હમણાં અપડેટ કરો';

  @override
  String get updatesDone => 'ઇન્સ્ટોલ કરવા માટે તૈયાર';

  @override
  String get updatesNew => 'નવું વર્ઝન';

  @override
  String get updatesAsk => 'Spendlight અપડેટ શોધી શકે?';

  @override
  String get updatesAskBody =>
      'લગભગ દિવસમાં એક વાર તે GitHub ને સૌથી નવા વર્ઝન વિશે પૂછે છે. ત્યારે GitHub ને તમારા ફોનનું ઇન્ટરનેટ એડ્રેસ દેખાય છે, જેમ કોઈ પણ વેબસાઇટ ખોલો ત્યારે થાય. તમારા વિશે કે તમારા પૈસા વિશે કંઈ મોકલાતું નથી.';

  @override
  String get updatesYes => 'હા';

  @override
  String get updatesNo => 'ના';

  @override
  String get updatesAnswered =>
      'આ તમે “સેટિંગ્સ” માં “અપડેટ” માં જઈને બદલી શકો છો.';

  @override
  String updatesFound(String version) {
    return 'વર્ઝન $version આવી ગયું છે';
  }

  @override
  String get updatesStays => 'અપડેટથી ફક્ત એપ બદલાય છે. તમારો ડેટા એમ જ રહેશે.';

  @override
  String get updatesSee => 'નવું શું છે';

  @override
  String get updatesSkip => 'આ વર્ઝન છોડો';

  @override
  String get updatesSkipped =>
      'તમે આ વર્ઝન છોડ્યું છે, એટલે હોમ પર તે દેખાતું નથી.';

  @override
  String get updatesInstall => 'ઇન્સ્ટોલ કરો';

  @override
  String get updatesNewest => 'તમારી પાસે સૌથી નવું વર્ઝન છે';

  @override
  String get updatesNever => 'Spendlight એ હજી નવું વર્ઝન શોધ્યું નથી.';

  @override
  String updatesLooked(String moment) {
    return 'છેલ્લે તપાસ્યું: $moment';
  }

  @override
  String updatesNotForPhone(String version) {
    return 'વર્ઝન $versionમાં આ ફોન માટે ફાઇલ નથી';
  }

  @override
  String get updatesNotForPhoneBody =>
      'તમારી પાસે જે વર્ઝન છે તે વાપરતા રહી શકો છો.';

  @override
  String get updatesCheck => 'હમણાં તપાસો';

  @override
  String get updatesLooking => 'નવું વર્ઝન શોધાઈ રહ્યું છે';

  @override
  String updatesReceived(int received, int megabytes) {
    return '$megabytesમાંથી $received MB';
  }

  @override
  String updatesPercent(int percent) {
    return '$percent ટકા ડાઉનલોડ થયું';
  }

  @override
  String get updatesMeanwhile =>
      'ત્યાં સુધી તમે Spendlight વાપરી શકો છો. આ પૂરું થાય ત્યાં સુધી તેને ખુલ્લી રાખો.';

  @override
  String get updatesChecking => 'ફાઇલ તપાસાઈ રહી છે';

  @override
  String get updatesCheckingBody =>
      'ફાઇલ પૂરી હોવી જોઈએ અને Spendlight તરફથી જ આવેલી હોવી જોઈએ.';

  @override
  String get updatesAllow => 'પહેલાં તમારા ફોને આની પરવાનગી આપવી પડશે';

  @override
  String get updatesAllowBody =>
      'આગલા પેજ પર Spendlight ને એપ ઇન્સ્ટોલ કરવાની પરવાનગી આપો, જે તે ફક્ત પોતાની અપડેટ માટે વાપરે છે, અને પછી પાછા આવો.';

  @override
  String updatesInstalling(String version) {
    return 'વર્ઝન $version ઇન્સ્ટોલ થઈ રહ્યું છે';
  }

  @override
  String get updatesInstallingBody =>
      'ઇન્સ્ટોલ કરતાં પહેલાં તમારો ફોન તમને પૂછશે. પછી Spendlight બંધ થશે, અને તમારો ડેટા રહેશે.';

  @override
  String get updatesOnGitHub => 'GitHub પર વધુ જુઓ';

  @override
  String get updatesNoNotes => 'આ વર્ઝન માટે કોઈ માહિતી લખેલી નથી.';

  @override
  String get updatesTurnOn => 'અપડેટ શોધો';

  @override
  String get updatesTurnOnHint => 'લગભગ દિવસમાં એક વાર, એપ ખુલ્લી હોય ત્યારે';

  @override
  String get updatesPrivacy =>
      'અપડેટ GitHub પરથી આવે છે. ત્યારે GitHub ને તમારા ફોનનું ઇન્ટરનેટ એડ્રેસ દેખાય છે, જેમ કોઈ પણ વેબસાઇટ ખોલો ત્યારે થાય. તમારા વિશે કે તમારા પૈસા વિશે કંઈ મોકલાતું નથી.';

  @override
  String get updatesBackup => 'પહેલાં બેકઅપ સેવ કરો';

  @override
  String get updatesBackupHint => 'છેલ્લા અઠવાડિયાનું કોઈ Google બેકઅપ નથી';

  @override
  String get updatesElsewhere =>
      'Spendlight ની આ કૉપિ અપડેટ શોધતી નથી. તમે જ્યાંથી ઇન્સ્ટોલ કરી હતી ત્યાંથી જ નવાં વર્ઝન આવશે.';

  @override
  String get updatesOffline =>
      'કનેક્શન નથી. ઇન્ટરનેટ તપાસો અને ફરી પ્રયાસ કરો.';

  @override
  String get updatesTooOften =>
      'આ નેટવર્ક પરથી GitHub ને ઘણી બધી વાર પુછાયું છે. એક કલાક પછી ફરી પ્રયાસ કરો.';

  @override
  String get updatesUnexpected =>
      'આ થઈ શક્યું નહીં. થોડી વાર પછી ફરી પ્રયાસ કરો.';

  @override
  String get updatesWrongFile =>
      'ફાઇલ બગડેલી હતી અથવા Spendlight ની ન હતી, એટલે તેને ડિલીટ કરી. કંઈ ઇન્સ્ટોલ થયું નથી. ફરી પ્રયાસ કરો.';

  @override
  String get updatesNoRoom =>
      'આ ફોનમાં પૂરતી જગ્યા નથી. થોડી જગ્યા કરો, પછી ફરી પ્રયાસ કરો.';

  @override
  String get updatesBlocked =>
      'તમારા ફોને તેને ઇન્સ્ટોલ કર્યું નહીં. ફરી પ્રયાસ કરો. આ ફોન બીજું કોઈ મેનેજ કરતું હોય, તો તેમને પૂછો.';

  @override
  String get updatesConflict =>
      'તમારો ફોન કહે છે કે આ વર્ઝન તમારી પાસેના વર્ઝન સાથે મેળ ખાતું નથી. તમારો ડેટા સુરક્ષિત છે. એપ કાઢી નાખશો નહીં, કારણ કે તેનાથી તમારો ડેટા ડિલીટ થઈ જશે. કૃપા કરીને “Spendlight વિશે” પેજ પરથી આની જાણ કરો.';

  @override
  String get updatesIncompatible =>
      'આ વર્ઝન આ ફોનમાં ચાલતું નથી, એટલે તેની ફાઇલ ડિલીટ કરી છે. તમારી પાસે જે વર્ઝન છે તે વાપરતા રહી શકો છો.';

  @override
  String get updatesBusy =>
      'તમારો ફોન હજી છેલ્લા પ્રયાસમાં વ્યસ્ત છે. એક મિનિટ રાહ જુઓ, પછી ફરી પ્રયાસ કરો.';

  @override
  String get settingsAbout => 'ઍપ વિશે';

  @override
  String get live => 'નજર સામે રાખેલો ખર્ચ';

  @override
  String get liveKeep => 'નજર સામે રાખો';

  @override
  String get liveKeepHint => 'કેટલો ખર્ચ થયો તે નોટિફિકેશનમાં દેખાશે';

  @override
  String get liveOn => 'અત્યારે નજર સામે છે';

  @override
  String get liveOnHint => 'અત્યારે નજર સામે છે. પૂરું કરવા ટૅપ કરો';

  @override
  String liveToday(String name) {
    return '$name, આજે';
  }

  @override
  String liveSpent(String spent) {
    return '$spent ખર્ચ';
  }

  @override
  String liveSpentOf(String spent, String budget) {
    return '$budget માંથી $spent ખર્ચ';
  }

  @override
  String get liveEnd => 'પૂરું કરો';

  @override
  String get liveShopping => 'શોપિંગ';

  @override
  String get liveShoppingHint => 'ફક્ત અત્યાર માટે લિમિટ';

  @override
  String get liveShoppingBody =>
      'હવેથી તમે જે ખર્ચ ઉમેરો તે આમાં ગણાય છે. તમારી બીજી લિમિટ જેમ છે તેમ રહે છે.';

  @override
  String get liveLimit => 'અત્યારની લિમિટ';

  @override
  String get liveShows =>
      'તમે બીજી ઍપ વાપરો ત્યારે એક નોટિફિકેશન આ બતાવે છે, Spendlight લૉક હોય ત્યારે પણ. તમારી સ્ક્રીન જોનાર કોઈ પણ તેને વાંચી શકે છે. ત્યારે તે તમારા એન્ક્રિપ્ટેડ ડેટાની બહાર રહે છે.';

  @override
  String liveEndsAfter(String date) {
    return '“પૂરું કરો” પર ટૅપ કરવાથી કે સ્વાઇપ કરીને હટાવવાથી તે પૂરું થાય છે, અને $date પછી આપોઆપ.';
  }

  @override
  String get liveEndsTonight =>
      '“પૂરું કરો” પર ટૅપ કરવાથી કે સ્વાઇપ કરીને હટાવવાથી તે પૂરું થાય છે, અને મધરાતે આપોઆપ.';

  @override
  String get liveLock => 'લૉક સ્ક્રીન પર બતાવો';

  @override
  String get liveLockHint => 'નહીં તો ફોન લૉક હોય ત્યારે તે દેખાતું નથી';

  @override
  String get liveReplaces => 'અત્યારે જે નજર સામે છે તે આનાથી પૂરું થશે.';

  @override
  String get liveAppHides =>
      '“સેટિંગ્સ” માં “રકમ છુપાવો” ચાલુ છે, એટલે કોઈ રકમ દેખાતી નથી.';

  @override
  String get liveBlocked =>
      'તમારો ફોન Spendlight ને આ બતાવવા દેતો નથી. ફોનના સેટિંગમાં નોટિફિકેશનની પરવાનગી આપો, પછી ફરી પ્રયાસ કરો.';

  @override
  String get liveOver =>
      'આ પૂરું થઈ ગયું છે, એટલે નજર સામે રાખવા જેવું કંઈ નથી.';

  @override
  String get numberKeys => 'નંબર બટન';

  @override
  String get typeLine => 'એક લાઇનમાં લખો';

  @override
  String get lineExample => 'ચા 20';

  @override
  String get lineLabel => 'શું ખરીદ્યું અને કેટલામાં';

  @override
  String get lineUsual => 'ટેપ કરતાં જ ઉમેરાશે';

  @override
  String get lineOther => 'બીજી કેટેગરી?';

  @override
  String get lineNewWord =>
      'નવો શબ્દ. કેટેગરી પર ટેપ કરીને સેવ કરો, તે યાદ રહેશે.';

  @override
  String get lineNeedsAmount => 'સેવ કરવા રકમ લખો';

  @override
  String lineUnclear(String sign) {
    return 'કઈ રકમ છે? તેની આગળ $sign લખો.';
  }

  @override
  String get allCategories => 'બધી';

  @override
  String get split => 'વહેંચો';

  @override
  String get startWithout => 'એકાઉન્ટ વગર શરૂ કરો';

  @override
  String get lastStep => 'છેલ્લું સ્ટેપ';

  @override
  String get protectTitle => 'તમારો હિસાબ સુરક્ષિત રાખો';

  @override
  String get protectBody =>
      'આ એપ માટે લૉક રાખવું સારું છે. રકમ ફક્ત તમને દેખાશે.';

  @override
  String get fingerprintOrFace => 'ફિંગરપ્રિન્ટ કે ચહેરો';

  @override
  String get fingerprintHint => 'અડતાં જ ખૂલે છે';

  @override
  String digitPin(int digits) {
    return '$digits અંકનો PIN';
  }

  @override
  String get digitPinHint => 'જ્યારે ફિંગરપ્રિન્ટ કામ ન કરે';

  @override
  String get turnOnLock => 'લૉક ચાલુ કરો';

  @override
  String get touchOrPin => 'સેન્સરને અડો અથવા તમારો PIN નાખો';

  @override
  String get homeUsual => 'તમે વારંવાર ખરીદો છો તે બતાવો';

  @override
  String get homeUsualHint =>
      'નામ અને કિંમત સાથે ત્રણ વસ્તુ સુધી, એક ટૅપમાં ઉમેરવા માટે';

  @override
  String get homeWithoutPin => 'PIN વિના ઉમેરો';

  @override
  String get homeWithoutPinHint =>
      'પછી આ અનલૉક કરેલો ફોન જેની પાસે હોય તે અહીં ખર્ચ ઉમેરી શકે છે, પણ Spendlight ખોલી શકતા નથી';

  @override
  String get homeAdded => 'ઉમેર્યું';

  @override
  String homeAddedWhat(String what) {
    return 'ઉમેર્યું: $what';
  }

  @override
  String get homeWaiting => 'બાકી, નવા ખર્ચ વિના';

  @override
  String get homeAddHow => 'શું લીધું અને કેટલાનું, તે લખો';

  @override
  String get homeAddPick => 'સેવ કરવા તેની કેટેગરી પર ટૅપ કરો';

  @override
  String homeAddOn(String category) {
    return '$category, આજે';
  }

  @override
  String homeTaken(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ખર્ચ ઉમેરાયા',
      one: '1 ખર્ચ ઉમેરાયો',
      zero: '0 ખર્ચ ઉમેરાયા',
    );
    return '$_temp0';
  }

  @override
  String get homeLost =>
      'હોમ સ્ક્રીનનો એક ખર્ચ વાંચી શકાયો નહીં. કૃપા કરીને તે ફરી ઉમેરો.';

  @override
  String liveWaiting(String text) {
    return '$text, નવા ખર્ચ વિના';
  }

  @override
  String get cloudHow => 'તે કેવી રીતે ખૂલે?';

  @override
  String get cloudHowBody => 'દરેક નવા ફોનમાં એક વાર તેની જરૂર પડે છે.';

  @override
  String get cloudHowRow => 'તે કેવી રીતે ખૂલે છે';

  @override
  String get cloudPinEasy => 'યાદ રાખવો સહેલો';

  @override
  String get cloudPinOpens => 'તમારા Google એકાઉન્ટ અને આ PIN થી ખૂલે છે';

  @override
  String get cloudPinLost => 'ભૂલી ગયા? એપમાં જ રીસેટ કરી શકો છો';

  @override
  String get cloudPinSeen => 'બેકઅપ ચલાવનારા ધારે તો તેને ખોલી શકે';

  @override
  String get cloudPinPhones =>
      'પહેલાં તમારા બીજા ફોનમાં Spendlight અપડેટ કરો. કોઈ નવો PIN માગે, તો જૂનું વર્ઝન તમને જણાવી શકતું નથી.';

  @override
  String get cloudPasswordStrong => 'સૌથી મજબૂત';

  @override
  String get cloudPasswordOnly => 'પાસવર્ડ વગર તેને કોઈ ખોલી શકતું નથી';

  @override
  String get cloudPasswordLost =>
      'ભૂલ્યા એટલે ગયો, તેને કોઈ રીસેટ કરી શકતું નથી';

  @override
  String get cloudOnlyPassword =>
      'હમણાં ફક્ત પાસવર્ડ પસંદ કરી શકાય છે. બીજા કોઈ દિવસે ફરી પ્રયાસ કરો.';

  @override
  String get cloudPin => 'તમારો બેકઅપ PIN';

  @override
  String cloudPinBody(int digits) {
    return 'બેકઅપ માટે તમે પસંદ કરેલા $digits અંક';
  }

  @override
  String cloudPinShut(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'ઘણી વાર ખોટો PIN નખાયો. $hours કલાક પછી ફરી પ્રયાસ કરો.',
      one: 'ઘણી વાર ખોટો PIN નખાયો. 1 કલાક પછી ફરી પ્રયાસ કરો.',
      zero: 'ઘણી વાર ખોટો PIN નખાયો. હવે ફરી પ્રયાસ કરો.',
    );
    return '$_temp0';
  }

  @override
  String get cloudPinUsedUp =>
      '30 વાર ખોટો PIN નખાયો. આ PIN થી હવે કંઈ ખૂલશે નહીં, તેથી નવો PIN જોઈશે.';

  @override
  String cloudPinBusy(String time) {
    return 'બીજો ફોન બેકઅપ ખોલવાનો પ્રયાસ કરે છે. $time રાહ જુઓ.';
  }

  @override
  String get cloudPinBusyOften =>
      'બીજો ફોન વારંવાર બેકઅપ ખોલવાનો પ્રયાસ કરે છે. પછી આવો.';

  @override
  String get cloudBusyLock =>
      'બીજો ફોન બેકઅપ ખોલવાનો પ્રયાસ કરે છે. 2 મિનિટ પછી ફરી પ્રયાસ કરો.';

  @override
  String get cloudPinForgot => 'બેકઅપ PIN ભૂલી ગયા';

  @override
  String get cloudHasPhone => 'બેકઅપવાળો ફોન તમારી પાસે છે';

  @override
  String cloudHasPhoneBody(String path) {
    return 'તે ફોનમાં: $path. જૂનો PIN નહીં જોઈએ, ફક્ત તમારી આંગળી અથવા એપનો PIN.';
  }

  @override
  String get cloudNoPhone => 'બેકઅપવાળો ફોન તમારી પાસે નથી';

  @override
  String get cloudNoPhoneBody =>
      'અહીં નવો PIN માગો. 3 દિવસ પછી તમે તેને પસંદ કરી શકશો.';

  @override
  String get cloudNoPhoneTold =>
      'ત્યાં સુધી આ બેકઅપવાળા તમારા બીજા ફોનને જણાવાય છે, અને તેઓ આને રોકી શકે છે.';

  @override
  String get cloudAskPin => 'નવો PIN માગો';

  @override
  String get cloudShutNote =>
      '10 વાર ખોટો PIN નાખ્યા પછી બેકઅપ એક દિવસ ખૂલતું નથી.';

  @override
  String get cloudAsked => 'તમે નવો PIN માગ્યો છે';

  @override
  String cloudAskedFrom(String moment) {
    return 'ત્યારથી પસંદ કરી શકશો: $moment';
  }

  @override
  String get cloudAskedReady =>
      '3 દિવસ પૂરા થયા. પહેલાં તમે જોશો કે બેકઅપમાં શું છે, પછી નવો PIN પસંદ કરશો.';

  @override
  String get cloudChoosePin => 'નવો PIN પસંદ કરો';

  @override
  String get cloudAskedStopped =>
      'આ બેકઅપવાળા બીજા ફોને તેને રોકી દીધું. તમે ફરી માગી શકો છો.';

  @override
  String cloudAskedOther(String moment) {
    return 'બીજો ફોન પહેલેથી નવા PIN ની રાહ જુએ છે. તેણે માગ્યો: $moment. અહીં માગશો તો તે ફોને ફરી શરૂ કરવું પડશે.';
  }

  @override
  String get cloudAskedReplaced =>
      'ત્યાર પછી બીજા ફોને નવો PIN માગ્યો, તેથી તમારા 3 દિવસ હવે ગણાશે નહીં.';

  @override
  String get cloudAskedOver =>
      'તમે માગ્યા પછી કોઈએ નવો PIN પસંદ કર્યો છે. તે તમે જ હો, તો પાછા જઈને તે નાખો.';

  @override
  String get cloudIsYours => 'શું આ તમારું બેકઅપ છે?';

  @override
  String get cloudIsYoursBody =>
      'તારીખો અને આંકડા જુઓ. તમારું Google એકાઉન્ટ જેની પાસે હોય તેવું બીજું કોઈ અહીં જુદું બેકઅપ મૂકી શક્યું હોય.';

  @override
  String get cloudIsMine => 'હા, આ મારું છે';

  @override
  String get cloudNotMine => 'ના, મારું નથી';

  @override
  String get cloudOpensNothing =>
      'આનાથી કોઈ બેકઅપ ખૂલતું નથી. ક્લાઉડ બેકઅપ ડિલીટ કરો અને નવું શરૂ કરો.';

  @override
  String get cloudNewPin => 'બેકઅપ PIN';

  @override
  String get cloudPinChanged => 'બેકઅપ PIN સેટ થયો';

  @override
  String get cloudUnsurePin =>
      'કનેક્શન ખોટા સમયે તૂટી ગયું. હમણાં જૂનો PIN ચાલતો હોય કે નવો, તે નક્કી નથી. ઇન્ટરનેટ આવે ત્યારે ફરી પ્રયાસ કરો.';

  @override
  String get cloudUnchecked => 'તમારો નવો PIN હજી તપાસાયો નથી';

  @override
  String get cloudUncheckedBody =>
      'આનાથી બેકઅપ ખૂલે છે કે નહીં તે આ ફોન હજી તપાસી શક્યો નથી. ત્યાં સુધી જૂનો PIN અથવા પાસવર્ડ યાદ રાખો.';

  @override
  String get cloudCheckNow => 'હમણાં તપાસો';

  @override
  String get cloudPinFailed =>
      'નવા PIN થી બેકઅપ ખૂલતું નથી. હમણાં બીજો PIN અથવા પાસવર્ડ પસંદ કરો, નહીં તો કોઈ નવો ફોન તેને ખોલી શકશે નહીં.';

  @override
  String get cloudPinUndone =>
      'PIN સેટ થઈ શક્યો નહીં. તમારો બેકઅપ પાસવર્ડ હજી ચાલે છે.';

  @override
  String get cloudPinTaken =>
      'એ જ સમયે બીજા કોઈએ આ PIN અજમાવ્યો, તેથી તે સલામત નથી. બીજો પસંદ કરો.';

  @override
  String get cloudForeign =>
      'બેકઅપનો PIN એવા કોઈએ સેટ કર્યો છે જેની પાસે તમારી ચાવી નથી. તેને હટાવવા તમારો પોતાનો પસંદ કરો.';

  @override
  String get cloudForeignGo => 'બીજું લૉક હટાવો';

  @override
  String get cloudForeignBody =>
      'હમણાં ચાલતો PIN તમારા બેકઅપની ચાવી વગર સેટ થયો છે, એટલે કે બેકઅપવાળા ફોનથી નહીં. આ ફોન તેને હટાવીને તમારો સેટ કરી શકે છે. તમારાં બેકઅપ રહેશે. તમારા Google એકાઉન્ટનો પાસવર્ડ પણ બદલો.';

  @override
  String get cloudWish => 'કોઈએ નવો બેકઅપ PIN માગ્યો છે';

  @override
  String cloudWishBody(String asked, String due) {
    return 'માગ્યો: $asked\nતમારું બેકઅપ ત્યારથી ખૂલશે: $due\nતે તમે ન હો, તો તેને રોકો અને તમારા Google એકાઉન્ટનો પાસવર્ડ બદલો.';
  }

  @override
  String get cloudWishStop => 'તેને રોકો';

  @override
  String get cloudWishStopped => 'રોકી દીધું. PIN એ જ રહેશે.';

  @override
  String get cloudOther => 'બેકઅપ હવે બીજી રીતે ખૂલે છે';

  @override
  String get cloudOtherBody =>
      'તેનો PIN અથવા પાસવર્ડ બીજા ફોનમાં બદલાયો. શું તે તમે હતા?';

  @override
  String get cloudOtherYes => 'હા, તે હું જ હતો';

  @override
  String get cloudOtherNo => 'ના, નવો પસંદ કરો';

  @override
  String cloudTries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count વાર ખોટો PIN નખાયો',
      one: '1 વાર ખોટો PIN નખાયો',
      zero: '$count વાર ખોટો PIN નખાયો',
    );
    return '$_temp0';
  }

  @override
  String get cloudTriesBody =>
      'તમારું બેકઅપ ખોલવા માગતા બીજા ફોનમાં. તે તમે ન હો, તો PIN બદલો.';

  @override
  String get occasionsAll => 'બધી તારીખો';

  @override
  String occasionsAllBody(String year) {
    return 'તહેવારો અને તમારા પ્રસંગો, $year સુધી';
  }

  @override
  String get festivalsFilled => 'તારીખો આપોઆપ આવે છે';

  @override
  String get festivalsFilledBody => 'Event Counter ની એ જ ચકાસેલી યાદીમાંથી';

  @override
  String get festivalsWhose => 'કયા તહેવારો';

  @override
  String get festivalsWhoseBody =>
      'કોના તહેવારો દેખાય તે પસંદ કરો. તમે પોતે પ્લાન કરેલું હંમેશાં દેખાય છે.';

  @override
  String get festivalsNobody => 'કોઈ નહીં';

  @override
  String get festivalsNothing =>
      'તમે કોના તહેવારો ઊજવો છો તે પસંદ કરો, અથવા તમારો પ્રસંગ ઉમેરો.';

  @override
  String get festivalPlan => 'પ્લાન કરો';

  @override
  String get festivalSave => 'આના માટે બચાવો';

  @override
  String festivalPlannedFor(String amount) {
    return '$amount પ્લાન';
  }

  @override
  String festivalAround(String date) {
    return 'આશરે $date';
  }

  @override
  String festivalExpected(String date) {
    return '$date, અંદાજે';
  }

  @override
  String festivalInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ',
      one: 'આવતીકાલે',
      zero: 'આજે',
    );
    return '$_temp0';
  }

  @override
  String get occasionLastSpent => 'ગઈ વખતે તમારો ખર્ચ';

  @override
  String get againTitle => 'ફરી એવો જ પ્લાન રાખવો છે?';

  @override
  String againWith(String amount) {
    return '$amount થી પ્લાન કરો';
  }

  @override
  String get againPlain => 'આનો પ્લાન કરો';

  @override
  String get againEmpty => 'ખાલીથી શરૂ કરો';

  @override
  String get againNothing => 'ગઈ વખતે કંઈ ચૂકવ્યું નહોતું';

  @override
  String againOffer(String amount) {
    return 'ગઈ વખતે $amount ખર્ચ થયો હતો. દરેક રકમ બદલી શકાય છે.';
  }

  @override
  String get againEdit => 'નામ કે દિવસો બદલો';

  @override
  String againDone(String name) {
    return '$name: પ્લાન થઈ ગયો';
  }

  @override
  String earlyMonthly(String amount, String month) {
    return '$month સુધી દર મહિને $amount';
  }

  @override
  String earlyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'આ મહિના સાથે $count મહિના.',
      one: 'આના માટે ફક્ત આ મહિનો બાકી છે.',
      zero: 'હવે કોઈ મહિનો બાકી નથી.',
    );
    return '$_temp0';
  }

  @override
  String earlyRare(int years) {
    return 'આ $years વર્ષે એક વાર આવે છે, એટલે અત્યારથી શરૂ કરવું સારું.';
  }

  @override
  String get earlyNoBudget => 'પહેલાં બજેટ નક્કી કરો';

  @override
  String get earlyNoBudgetBody =>
      'એપ ક્યારેય જાતે રકમ બનાવતી નથી. તમારા બજેટ પરથી દર મહિને કેટલું અલગ રાખવું તે ગણે છે.';

  @override
  String get earlyBudget => 'બજેટ નક્કી કરો';

  @override
  String get earlyChange => 'રકમ બદલો';

  @override
  String earlySetAside(String amount, String month) {
    return '$month માટે $amount અલગ રાખો';
  }

  @override
  String earlyDone(String month) {
    return '$month નો ભાગ અલગ રાખી દીધો છે.';
  }

  @override
  String get earlyOtherGoal => 'હાલનું લક્ષ્ય વાપરો';

  @override
  String earlyGoalLess(String amount) {
    return 'લક્ષ્ય હજી $amount નું છે';
  }

  @override
  String earlyGoalLessBody(String amount) {
    return 'આ પ્રસંગ માટે $amount જોઈએ.';
  }

  @override
  String earlyGoalRaise(String amount) {
    return 'તેને $amount કરો';
  }

  @override
  String get earlySaved => 'અત્યાર સુધીની બચત';

  @override
  String get monthFestivals => 'આ મહિનાના તહેવારો';

  @override
  String monthFestivalsIn(String month) {
    return 'તહેવારો: $month';
  }

  @override
  String get sectionFestivals => 'તહેવારો';

  @override
  String get sectionFestivalsHint =>
      'તમારો પ્લાન, અને તેના માટે શું અલગ રાખ્યું છે';

  @override
  String get festivalKept => 'અલગ રાખેલું';

  @override
  String get festivalKeep => 'અલગ રાખો';

  @override
  String get festivalLikeLast => 'ગઈ વખત જેટલું?';

  @override
  String get festivalsKeptNote => 'તહેવારોના પૈસા પહેલેથી અલગ રાખ્યા છે';

  @override
  String keepTitle(String name) {
    return 'અલગ રાખો: $name';
  }

  @override
  String get keepBody =>
      'આ આ પ્રસંગના લક્ષ્યમાં જાય છે, એટલે આ મહિને ખર્ચ માટે બચતું નથી.';

  @override
  String keepAmount(String amount) {
    return '$amount અલગ રાખો';
  }

  @override
  String festivalMove(String name, String date) {
    return '$name: સાચી તારીખ $date';
  }

  @override
  String festivalMoveExpected(String name, String date) {
    return '$name: અંદાજિત તારીખ $date';
  }

  @override
  String festivalMoveBody(String date) {
    return 'તમારો પ્લાન $date નો છે. સાચા દિવસે ખસેડવો છે?';
  }

  @override
  String get festivalMoveDo => 'તારીખ બદલો';

  @override
  String get festivalMoveKeep => 'મારી તારીખ રાખો';

  @override
  String festivalMoved(String name, String date) {
    return '$name: હવે $date';
  }

  @override
  String get festivalDayKnown => 'આ દિવસ તહેવારોની ચકાસેલી યાદીમાંથી છે.';

  @override
  String get festivalDayExpected =>
      'આ દિવસ અંદાજિત છે, હજી જાહેર થયો નથી, એટલે બદલાઈ શકે છે.';

  @override
  String festivalDayOpen(String date) {
    return 'હમણાં આટલી જ ખબર છે: $date. કોઈ દિવસથી શરૂ કરો, પછી બદલી શકાશે.';
  }

  @override
  String get suggestFestivals => 'તહેવારોમાં મદદ';

  @override
  String get suggestFestivalsHint =>
      'ગઈ વખતનો ખર્ચ, અલગ રાખવાના પૈસા અને સાચો દિવસ';

  @override
  String get festivalsOfTelugu => 'તેલુગુ';

  @override
  String get festivalsOfTamil => 'તમિલ';

  @override
  String get festivalsOfKannada => 'કન્નડ';

  @override
  String get festivalsOfMalayalam => 'મલયાલમ';

  @override
  String get festivalsOfMarathi => 'મરાઠી';

  @override
  String get festivalsOfBengali => 'બંગાળી';

  @override
  String get festivalsOfHindi => 'હિન્દી';

  @override
  String get festivalsOfSikh => 'શીખ';

  @override
  String get festivalsOfIslam => 'ઇસ્લામ';

  @override
  String get festivalsOfChristian => 'ખ્રિસ્તી';

  @override
  String get festivalsOfBuddhist => 'બૌદ્ધ';

  @override
  String get festivalsOfJain => 'જૈન';

  @override
  String get festivalsOfIndia => 'આખું ભારત';

  @override
  String get festivalsOfWorld => 'આખી દુનિયા';

  @override
  String get festivalUgadi => 'ઉગાદી';

  @override
  String get festivalGudiPadwa => 'ગુડી પડવો';

  @override
  String get festivalRamaNavami => 'રામ નવમી';

  @override
  String get festivalMahavirJayanti => 'મહાવીર જયંતી';

  @override
  String get festivalAkshayaTritiya => 'અખાત્રીજ';

  @override
  String get festivalBuddhaPurnima => 'બુદ્ધ પૂર્ણિમા';

  @override
  String get festivalRathYatra => 'રથયાત્રા';

  @override
  String get festivalBonalu => 'બોનાલુ';

  @override
  String get festivalVaralakshmiVratam => 'વરલક્ષ્મી વ્રત';

  @override
  String get festivalRakshaBandhan => 'રક્ષાબંધન';

  @override
  String get festivalJanmashtami => 'જન્માષ્ટમી';

  @override
  String get festivalHartalikaTeej => 'હરતાલિકા ત્રીજ';

  @override
  String get festivalGaneshChaturthi => 'ગણેશ ચતુર્થી';

  @override
  String get festivalBathukamma => 'બતુકમ્મા';

  @override
  String get festivalNavratri => 'નવરાત્રી';

  @override
  String get festivalDurgaPuja => 'દુર્ગા પૂજા';

  @override
  String get festivalDasara => 'દશેરા';

  @override
  String get festivalKarwaChauth => 'કરવા ચોથ';

  @override
  String get festivalDiwali => 'દિવાળી';

  @override
  String get festivalBhaiDooj => 'ભાઈબીજ';

  @override
  String get festivalChhathPuja => 'છઠ પૂજા';

  @override
  String get festivalGuruNanakJayanti => 'ગુરુ નાનક જયંતી';

  @override
  String get festivalGuruGobindSinghJayanti => 'ગુરુ ગોવિંદ સિંહ જયંતી';

  @override
  String get festivalVasantPanchami => 'વસંત પંચમી';

  @override
  String get festivalMahaShivaratri => 'મહાશિવરાત્રી';

  @override
  String get festivalHoli => 'હોળી';

  @override
  String get festivalSankranti => 'ઉત્તરાયણ';

  @override
  String get festivalPongal => 'પોંગલ';

  @override
  String get festivalTamilNewYear => 'તમિલ નવું વર્ષ';

  @override
  String get festivalVishu => 'વિષુ';

  @override
  String get festivalVaisakhi => 'વૈશાખી';

  @override
  String get festivalPohelaBoishakh => 'પોઇલા બૈશાખ';

  @override
  String get festivalOnam => 'ઓણમ';

  @override
  String get festivalRamadan => 'રમઝાન';

  @override
  String get festivalEidAlFitr => 'ઈદ-ઉલ-ફિત્ર';

  @override
  String get festivalEidAlAdha => 'બકરી ઈદ';

  @override
  String get festivalAshura => 'મહોરમ';

  @override
  String get festivalMilad => 'ઈદ-એ-મિલાદ';

  @override
  String get festivalGoodFriday => 'ગુડ ફ્રાઇડે';

  @override
  String get festivalEaster => 'ઈસ્ટર';

  @override
  String get festivalLunarNewYear => 'ચીની નવું વર્ષ';

  @override
  String get festivalHanukkah => 'હનુક્કા';

  @override
  String get festivalParsiNewYear => 'પતેતી';

  @override
  String get festivalMothersDay => 'મધર્સ ડે';

  @override
  String get festivalFathersDay => 'ફાધર્સ ડે';

  @override
  String get festivalNewYear => 'નવું વર્ષ';

  @override
  String get festivalRepublicDay => 'પ્રજાસત્તાક દિવસ';

  @override
  String get festivalValentinesDay => 'વેલેન્ટાઇન ડે';

  @override
  String get festivalWomensDay => 'મહિલા દિવસ';

  @override
  String get festivalAmbedkarJayanti => 'આંબેડકર જયંતી';

  @override
  String get festivalMaharashtraDay => 'મહારાષ્ટ્ર દિવસ';

  @override
  String get festivalTelanganaDay => 'તેલંગાણા સ્થાપના દિવસ';

  @override
  String get festivalIndependenceDay => 'સ્વતંત્રતા દિવસ';

  @override
  String get festivalTeachersDay => 'શિક્ષક દિવસ';

  @override
  String get festivalKannadaRajyotsava => 'કન્નડ રાજ્યોત્સવ';

  @override
  String get festivalKeralaPiravi => 'કેરળ સ્થાપના દિવસ';

  @override
  String get festivalChildrensDay => 'બાળ દિવસ';

  @override
  String get festivalChristmas => 'ક્રિસમસ';

  @override
  String get festivalMedaramJatara => 'મેડારમ જાતરા';

  @override
  String get festivalMahamaham => 'મહામહમ';

  @override
  String get festivalMahamastakabhisheka => 'મહામસ્તકાભિષેક';

  @override
  String get festivalKumbhHaridwar => 'કુંભ મેળો, હરિદ્વાર';

  @override
  String get festivalKumbhNashik => 'કુંભ મેળો, નાસિક';

  @override
  String get festivalKumbhPrayagraj => 'કુંભ મેળો, પ્રયાગરાજ';

  @override
  String get festivalKumbhUjjain => 'કુંભ મેળો, ઉજ્જૈન';

  @override
  String get festivalPushkaraluBhima => 'ભીમા પુષ્કરમ';

  @override
  String get festivalPushkaraluGanga => 'ગંગા પુષ્કરમ';

  @override
  String get festivalPushkaraluGodavari => 'ગોદાવરી પુષ્કરમ';

  @override
  String get festivalPushkaraluKaveri => 'કાવેરી પુષ્કરમ';

  @override
  String get festivalPushkaraluKrishna => 'કૃષ્ણા પુષ્કરમ';

  @override
  String get festivalPushkaraluNarmada => 'નર્મદા પુષ્કરમ';

  @override
  String get festivalPushkaraluPranahita => 'પ્રાણહિતા પુષ્કરમ';

  @override
  String get festivalPushkaraluPushkaravahini => 'પુષ્કરવાહિની પુષ્કરમ';

  @override
  String get festivalPushkaraluSaraswati => 'સરસ્વતી પુષ્કરમ';

  @override
  String get festivalPushkaraluSindhu => 'સિંધુ પુષ્કરમ';

  @override
  String get festivalPushkaraluTungabhadra => 'તુંગભદ્રા પુષ્કરમ';

  @override
  String get festivalPushkaraluYamuna => 'યમુના પુષ્કરમ';

  @override
  String liveOf(String budget) {
    return '$budget માંથી';
  }

  @override
  String get liveSpentWord => 'ખર્ચ';

  @override
  String liveOverBy(String amount) {
    return '$amount વધુ';
  }

  @override
  String liveNext(String cost) {
    return 'આગળ: $cost';
  }

  @override
  String get liveDetails => 'છેલ્લા ખર્ચ બતાવો';

  @override
  String get liveDetailsHint => 'નામ અને રકમ સાથે, ત્રણ સુધી';

  @override
  String get liveDetailsNextHint =>
      'નામ અને રકમ સાથે ત્રણ સુધી, અને આગળનો ખર્ચ';

  @override
  String get liveWaitingRest => 'નવા ખર્ચ વિના';

  @override
  String get widgetAdd => 'ઉમેરો';

  @override
  String get widgetTodayAbout => 'આજે હજી કેટલું ખર્ચી શકાય';

  @override
  String get widgetBill => 'હવે પછીનું બિલ';

  @override
  String get widgetBillAbout => 'ત્યાં જ ચૂકવ્યું નોંધો';

  @override
  String get widgetQuick => 'ઝટપટ ઉમેરો';

  @override
  String get widgetQuickAbout => 'રોજિંદા ખર્ચના ચાર પ્રકાર';

  @override
  String get widgetGoalsAbout => 'દરેક લક્ષ્ય ક્યાં સુધી પહોંચ્યું';

  @override
  String get widgetOccasion => 'તહેવાર કે પ્રવાસ';

  @override
  String get widgetOccasionAbout => 'બાકી દિવસ અને બજેટ';

  @override
  String get widgetWeek => 'આ અઠવાડિયે';

  @override
  String get widgetWeekAbout => 'સાત દિવસ, નાની પટ્ટીઓમાં';

  @override
  String get widgetFestivals => 'આ મહિનાના તહેવાર';

  @override
  String get widgetFestivalsAbout => 'તારીખ અને બજેટ સાથે';

  @override
  String get widgetWhere => 'પૈસા ક્યાં ગયા';

  @override
  String get widgetWhereAbout => 'સૌથી વધુ ખર્ચ શેમાં થયો';

  @override
  String widgetWhereIn(String month) {
    return 'પૈસા ક્યાં ગયા: $month';
  }

  @override
  String get widgetSplit => 'લેણ-દેણ';

  @override
  String get widgetSplitAbout => 'કોણે કોને આપવાના છે';

  @override
  String get widgetLoan => 'લોન';

  @override
  String get widgetLoanAbout => 'કેટલી લોન બાકી છે';

  @override
  String get widgetSlim => 'પાતળી પટ્ટી';

  @override
  String get widgetSlimAbout => 'બાકી પૈસા, ભરેલી હોમ સ્ક્રીન માટે';

  @override
  String get widgetTapToSee => 'જોવા માટે ટૅપ કરો';

  @override
  String widgetLeftOf(String amount) {
    return '$amountમાંથી બાકી';
  }

  @override
  String get widgetOverToday => 'આજે વધારે ખર્ચ';

  @override
  String get widgetBillNone => 'કોઈ બિલ બાકી નથી';

  @override
  String get widgetPaidAsk => 'ચૂકવી દીધું?';

  @override
  String get widgetGotIt => 'મળી ગયા';

  @override
  String get widgetGotAsk => 'પૈસા મળી ગયા?';

  @override
  String get widgetGaveAsk => 'પૈસા પાછા આપ્યા?';

  @override
  String get widgetWaits => 'Spendlight ખોલતાં ઉમેરાશે';

  @override
  String get widgetUncounted => 'નવા ખર્ચ વિના';

  @override
  String get widgetGoalsNone => 'હજી કોઈ લક્ષ્ય નથી';

  @override
  String get widgetOccasionNone => 'હજી કોઈ પ્લાન નથી';

  @override
  String get widgetPlan => 'પ્લાન કરો';

  @override
  String get widgetSplitNone => 'કોઈનું કંઈ બાકી નથી';

  @override
  String get widgetLoanNone => 'કોઈ લોન નથી';

  @override
  String widgetLoanNext(String date) {
    return 'હવે પછીનો હપ્તો: $date';
  }

  @override
  String get widgetWhich => 'કયું બતાવવું છે?';

  @override
  String get widgetNextOne => 'જે પહેલાં આવે તે';

  @override
  String get widgetNextOneHint => 'એક પૂરો થાય એટલે આપમેળે બદલાય';

  @override
  String homeTakenSeveral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count નોંધ ઉમેરાઈ',
      one: '1 નોંધ ઉમેરાઈ',
      zero: '0 નોંધ ઉમેરાઈ',
    );
    return '$_temp0';
  }

  @override
  String get cloudBegun => 'બૅકઅપ ચાલુ છે';

  @override
  String get cloudNoneTitle => 'અહીં હજી કોઈ બૅકઅપ નથી';

  @override
  String get cloudLooking => 'તમારું બૅકઅપ શોધાઈ રહ્યું છે';

  @override
  String get linkAsk => 'આ Event Counter માં બતાવવું છે?';

  @override
  String get linkAskBody =>
      'પછી તે તમારી ઇવેન્ટ સાથે બજેટ, અને બિલ, લોન અને લક્ષ્યોના દિવસ બતાવશે. તે તમારા PIN વગર બતાવી શકે છે. ‘સેટિંગ્સ’ માં આ બદલી શકો છો.';

  @override
  String get linkAskAll => 'હા, રકમ સાથે';

  @override
  String get linkAskDates => 'ફક્ત નામ અને દિવસ';

  @override
  String get linkAskNo => 'ન બતાવો';

  @override
  String get receiptWaits => 'મળી ગયું. ઉમેરવા Spendlight ખોલો.';

  @override
  String get receiptFailed => 'ચુકવણી થઈ નથી, એટલે કંઈ ઉમેર્યું નથી.';

  @override
  String get receiptCameIn => 'આ પૈસા તમને મળ્યા છે, એટલે ઉમેર્યા નથી.';

  @override
  String get receiptUnclear => 'રકમ બરાબર વાંચી શકાઈ નથી';

  @override
  String get receiptUnclearBody => 'Spendlight ખોલીને જાતે લખો.';

  @override
  String get receiptByCard =>
      'ક્રેડિટ કાર્ડથી ચૂકવ્યું. તે કાર્ડના બિલમાં આવશે, એટલે ઉમેર્યું નથી.';

  @override
  String get receiptCount => 'તો પણ ઉમેરો';

  @override
  String receiptTitle(String amount, String name) {
    return '$amount, $name';
  }

  @override
  String get receiptAdded => 'ઉમેર્યું';

  @override
  String get billOnce => 'એક વાર';

  @override
  String get billTimes => 'કેટલી વાર';

  @override
  String billTimesCount(int count) {
    return '$count વાર';
  }

  @override
  String get billTimesOpen => 'હું બંધ ન કરું ત્યાં સુધી';

  @override
  String get addPaid => 'ચૂકવ્યું';

  @override
  String get addPlanned => 'ચૂકવવાનું';

  @override
  String get planPayment => 'ચુકવણીનું આયોજન';

  @override
  String get paysBill => 'બિલની ચુકવણી';

  @override
  String get paysBillWhich => 'આ કયું બિલ હતું?';

  @override
  String paysBillBody(String name) {
    return 'પછી તેના પર નિશાની થશે. હવે પછી $name ની રસીદ શેર કરશો ત્યારે આ આપમેળે થશે.';
  }

  @override
  String get goalDelete => 'આ લક્ષ્ય કાઢી નાખો';

  @override
  String get goalDeleteBody =>
      'ભૂલથી બનેલા લક્ષ્ય માટે. તેનો ઇતિહાસ પણ જશે, અને અલગ રાખેલી રકમ જે મહિનાઓમાંથી આવી હતી ત્યાં પાછી જશે.';

  @override
  String goalDeleted(String name) {
    return '$name કાઢી નાખ્યું';
  }

  @override
  String get goalDeletePaid =>
      'આ લક્ષ્યમાંથી કંઈક ચૂકવાયું છે, એટલે તેને ફક્ત પૂરું કરી શકાય.';

  @override
  String get tabHome => 'હોમ';

  @override
  String get tabComing => 'આગળ';

  @override
  String paceUnder(String amount) {
    return 'પ્લાન કરતાં $amount ઓછા';
  }

  @override
  String paceOver(String amount) {
    return 'પ્લાન કરતાં $amount વધુ';
  }

  @override
  String get stillSpend => 'હજી કેટલું ખર્ચી શકો';

  @override
  String amountOver(String amount) {
    return '$amount વધુ';
  }

  @override
  String get friends => 'મિત્રો';

  @override
  String get friendsNone => 'મિત્રો સાથે બિલ વહેંચો';

  @override
  String get friendsHint => 'ડિનર, ટ્રિપ કે પેટ્રોલ, અને કોણે કોને આપવાના';

  @override
  String comingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ચુકવણી',
      one: '1 ચુકવણી',
      zero: '0 ચુકવણી',
    );
    return 'આગલા પગાર પહેલાં $_temp0, કુલ $amount';
  }

  @override
  String get comingNone => 'આગલા પગાર પહેલાં હવે કંઈ ચૂકવવાનું નથી';

  @override
  String get planPay => 'તમારો પગાર';

  @override
  String get planPayments => 'બિલ';

  @override
  String get planLater => 'પછી માટે';

  @override
  String get planAllPlaced => 'દરેક રૂપિયાની જગ્યા નક્કી છે';

  @override
  String planFree(String amount) {
    return '$amount ની જગ્યા હજી નક્કી નથી';
  }

  @override
  String planTooMuch(String amount) {
    return 'જેટલું છે તેના કરતાં $amount વધુ પ્લાન';
  }

  @override
  String planSoFar(String amount) {
    return 'અત્યાર સુધી $amount ખર્ચ';
  }

  @override
  String get lineNewChoose => 'નવો શબ્દ: કૅટેગરી પસંદ કરો';

  @override
  String get notifications => 'નોટિફિકેશન';

  @override
  String get notificationsAllowed => 'આ ફોનમાં ચાલુ';

  @override
  String get notificationsBlocked => 'આ ફોનમાં બંધ. ચાલુ કરવા ટૅપ કરો.';

  @override
  String get receiptsSetting => 'શેર કરેલી રસીદો';

  @override
  String get receiptsSettingHint =>
      'પેમેન્ટનો સ્ક્રીનશૉટ Spendlight સાથે શેર કરો, શું ઉમેરાયું તે જણાવશે';

  @override
  String linkPlanned(String name) {
    return '$name: પ્લાન થઈ ગયો';
  }

  @override
  String get linkBack => 'Event Counter પર';

  @override
  String get saveSoon => 'આ મહિને અલગ રાખવાના';

  @override
  String saveBy(String date) {
    return '$date સુધીમાં જોઈએ';
  }

  @override
  String get receiptKnown => 'આ પહેલેથી ઉમેરાયું છે, કંઈ બદલાયું નથી.';

  @override
  String get addReceived => 'મળ્યા';

  @override
  String get dueChoose => 'પસંદ કરો';

  @override
  String get incomeRepeats => 'દર મહિને';

  @override
  String get incomeRepeatsHint => 'મહિનો શરૂ થાય ત્યારે આપમેળે ઉમેરાશે';

  @override
  String get autoMonths => 'મહિના આપમેળે શરૂ થાય';

  @override
  String get autoMonthsHint => 'પાછલા મહિનાના બિલ સાથે';

  @override
  String monthBegan(String month) {
    return '$month પાછલા મહિનાના બિલ સાથે શરૂ થયો છે';
  }

  @override
  String get monthBeganHint => 'જે રકમ હવે જુદી છે તે બદલી લો.';

  @override
  String get monthBeganLook => 'બિલ જુઓ';

  @override
  String get monthBeganOk => 'બધું બરાબર છે';

  @override
  String oldBills(String month, String names) {
    return '$monthમાં ટિક નથી કર્યા: $names';
  }

  @override
  String get oldBillsHint =>
      'શું આ ચૂકવાઈ ગયા? EMI ટિક કરો ત્યારે જ લોન ઘટે છે.';

  @override
  String get oldBillsPaid => 'બધા ચૂકવ્યા';

  @override
  String get oldBillsLook => 'આ જુઓ';

  @override
  String get cardDueAsk => 'આ મહિનાનું બાકી લખો';

  @override
  String get cardDue => 'આ મહિનાનું બાકી';

  @override
  String get cardDueWhole => 'કાર્ડનું પૂરું બાકી';

  @override
  String get cardDueTick =>
      'આ કાર્ડ બિલમાં જે સામેલ છે તેને ટિક કરો. તે પહેલેથી ગણાયું છે, તેથી બાદ થાય છે.';

  @override
  String cardDueCounts(String amount) {
    return 'આ બિલમાં $amount ગણાશે';
  }

  @override
  String get cardDueTooMuch => 'ટિક કરેલી રકમ બાકી કરતાં વધુ છે.';

  @override
  String cardDueLast(String amount) {
    return 'પાછલો મહિનો: $amount';
  }

  @override
  String get categoryCare => 'અંગત સંભાળ';

  @override
  String incomeAgain(String name) {
    return '$name ગયા મહિને પણ આવ્યા હતા.';
  }

  @override
  String get incomeAgainYes => 'દર મહિને ઉમેરો';

  @override
  String get family => 'કુટુંબ';

  @override
  String get familyHint => 'પૈસા કોના માટે ખર્ચાય છે';

  @override
  String get familyEmpty => 'તમારા કુટુંબમાં કોણ કોણ છે?';

  @override
  String get familyEmptyBody =>
      'એક વાર ઉમેરો અને જુઓ કે દરેક પાછળ મહિને કેટલો ખર્ચ થાય છે.';

  @override
  String get familyAdd => 'કોઈને ઉમેરો';

  @override
  String familyRemoved(String name) {
    return '$name દૂર કર્યા. જે તેમના માટે હતું તે હવે બધા માટે છે.';
  }

  @override
  String get everyone => 'બધા';

  @override
  String get forWhom => 'આ કોના માટે છે?';

  @override
  String get insightsWhat => 'શેના માટે';

  @override
  String get insightsWhom => 'કોના માટે';

  @override
  String memberMonth(String name, String month) {
    return '$monthમાં $name માટે';
  }

  @override
  String memberLess(String amount, String month) {
    return '$month કરતાં $amount ઓછા';
  }

  @override
  String memberMore(String amount, String month) {
    return '$month કરતાં $amount વધુ';
  }

  @override
  String memberNothing(String month) {
    return '$monthમાં હજી કંઈ નથી';
  }

  @override
  String startThings(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month શરૂ કરવા $count કામ',
      one: '$month શરૂ કરવા 1 કામ',
      zero: '$month શરૂ કરવા કંઈ નથી',
    );
    return '$_temp0';
  }

  @override
  String startCame(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'આ મહિને $count બિલ, $amount',
      one: 'આ મહિને 1 બિલ, $amount',
      zero: 'આ મહિને કોઈ બિલ નથી',
    );
    return '$_temp0';
  }

  @override
  String startOld(String month) {
    return '$monthમાં ટિક નથી કર્યું';
  }

  @override
  String get startOldPaid => 'ચૂકવાઈ ગયું';

  @override
  String startLeft(String amount) {
    return '$amount બચ્યા';
  }

  @override
  String startOver(String amount) {
    return '$amount વધુ ખર્ચ';
  }

  @override
  String startFrom(String month) {
    return '$monthથી';
  }

  @override
  String startAdd(String month) {
    return '$monthમાં ઉમેરો';
  }

  @override
  String startTake(String month) {
    return '$monthમાંથી બાદ કરો';
  }

  @override
  String get startDue => 'આ મહિને કેટલું બાકી છે?';

  @override
  String get startEnter => 'લખો';

  @override
  String get setupMoney => 'આવક';

  @override
  String get setupPay => 'તમારો પગાર';

  @override
  String get setupMorePay => 'બીજો પગાર';

  @override
  String get setupOwnBill => 'તમારું પોતાનું બિલ';

  @override
  String get lampIn => 'આવ્યા';

  @override
  String get lampOut => 'ગયા, બિલ સાથે';

  @override
  String get overMore => 'આવ્યા તેના કરતાં વધુ ગયા';

  @override
  String get planUnsorted => 'કાર્ડ બિલ અને રોકડ';

  @override
  String countedTwicePaid(String amount) {
    return 'કારણ કે $amountનું બિલ પણ ચૂકવેલું છે, એટલે બંને ગણાય છે.';
  }

  @override
  String get entryFor => 'કોના માટે';

  @override
  String entryBefore(String name) {
    return 'પહેલાં: $name';
  }

  @override
  String get entryChange => 'રકમ બદલો';

  @override
  String get addAgainShort => 'ફરી ઉમેરો';
}
