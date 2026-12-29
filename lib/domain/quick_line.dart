/// Reads an expense that was typed in one line, such as "chai 20".
library;

import 'indian_letters.dart';
import 'money.dart';

final class QuickLine {
  const QuickLine({this.amount, this.note = '', this.isUnclear = false});

  /// In the smallest unit of the currency, always more than zero. Null when the
  /// line has none, or when it could be more than one number.
  final int? amount;

  /// What is left of the line. All of it when there is no [amount].
  final String note;

  /// Whether there are numbers of which none is clearly the amount, so that the
  /// user has to say which one it is.
  final bool isUnclear;

  @override
  bool operator ==(Object other) =>
      other is QuickLine &&
      other.amount == amount &&
      other.note == note &&
      other.isUnclear == isUnclear;

  @override
  int get hashCode => Object.hash(amount, note, isUnclear);

  @override
  String toString() => 'QuickLine($amount, "$note", isUnclear: $isUnclear)';
}

/// Words that say that the number beside them is money, with the currencies they
/// can mean. People in Bengal call rupees taka.
const _dollars = {
  'USD',
  'CAD',
  'AUD',
  'NZD',
  'SGD',
  'HKD',
  'TWD',
  'FJD',
  'JMD',
};
const _rupees = {'INR', 'LKR', 'NPR', 'PKR', 'MUR', 'SCR'};
const _names = {
  _rupees: [
    'rs', 're', 'rupee', 'rupees', 'rupaye', 'rupay', 'rupiya', 'rupaiya', //
    'rupya', 'rupai', 'rupayi', 'rupaayi', 'roopa', 'rupa',
    'रु', 'रू', 'रुपये', 'रुपए', 'रुपया', 'रुपयों', 'रुपयांचे', 'रुपयांना', //
    'ரூ', 'ரூபாய்', 'ரூபா', 'రూ', 'రూపాయలు', 'రూపాయి', 'రూపాయల', 'રૂ', //
    'રૂપિયા',
    'રૂપિયો',
    'ರೂ',
    'ರೂಪಾಯಿ',
    'ರೂಪಾಯಿಗಳು',
    'രൂ',
    'രൂപ',
    'രൂപയ്ക്ക്', //
    'ਰੁ', 'ਰੁਪਏ', 'ਰੁਪਈਏ', 'ਰੁਪਇਆ',
    '₹', '₨',
  ],
  {'INR', 'BDT'}: ['taka', 'টাকা', 'টাকার', 'টাকায়', 'টা'],
  {'BDT'}: ['৳'],
  _dollars: ['dollar', 'dollars', 'buck', 'bucks', 'डॉलर', r'$'],
  {'EUR'}: ['euro', 'euros', '€'],
  {'GBP'}: ['quid', '£'],
  {'AED', 'MAD'}: ['dirham', 'dirhams', 'dhs', 'dh'],
  {'SAR', 'QAR', 'OMR'}: ['riyal', 'riyals', 'rial', 'rials'],
  {'KWD', 'BHD', 'JOD', 'IQD'}: ['dinar', 'dinars'],
  {'JPY'}: ['yen'],
  {'CNY'}: ['yuan', 'rmb'],
  {'JPY', 'CNY'}: ['¥'],
  {'THB'}: ['baht', '฿'],
  {'MYR'}: ['ringgit', 'rm'],
  {'CHF', 'XAF', 'XOF'}: ['franc', 'francs'],
};

/// Codes of currencies, without those that are words as well, such as TRY.
const _codes = {
  'inr', 'usd', 'eur', 'gbp', 'aed', 'sgd', 'cad', 'aud', 'nzd', 'hkd', //
  'chf', 'jpy', 'cny', 'sar', 'qar', 'omr', 'kwd', 'bhd', 'lkr', 'npr', 'pkr',
  'bdt', 'myr', 'thb', 'idr', 'vnd', 'krw', 'zar', 'sek', 'nok', 'dkk', 'pln',
};

/// Smaller ones. "50 paise" is not 50.
const _small = {
  'paise', 'paisa', 'cent', 'cents', 'pence', 'p', 'ps', 'पैसे', 'पैसा', //
  'পয়সা', 'પૈસા', 'ಪೈಸೆ', 'പൈസ', 'ਪੈਸੇ', 'பைசா', 'పైసలు', 'పైసా',
};

/// How many zeros a word after a number adds.
const _zeros = {
  2: [
    'hundred',
    'hundreds',
    'sau',
    'so',
    'सौ',
    'शंभर',
    'शे',
    'শো',
    'শত',
    'একশো', //
    'સો', 'ਸੌ', 'நூறு', 'వంద', 'వందలు', 'వందల', 'ನೂರು', 'നൂറ്',
  ],
  3: [
    'k', 'thousand', 'thousands', 'hazar', 'hazaar', 'hajar', 'hajaar', //
    'हजार', 'हज़ार', 'হাজার', 'હજાર', 'ਹਜ਼ਾਰ', 'ஆயிரம்', 'వేలు', 'వేల', //
    'వెయ్యి', 'ಸಾವಿರ', 'ആയിരം',
  ],
  5: [
    'lakh', 'lakhs', 'lac', 'lacs', 'लाख', 'লাখ', 'লক্ষ', 'લાખ', 'ਲੱਖ', //
    'லட்சம்', 'இலட்சம்', 'లక్ష', 'లక్షలు', 'లక్షల', 'ಲಕ್ಷ', 'ലക്ഷം',
  ],
  6: ['million', 'millions', 'mn'],
  7: [
    'crore', 'crores', 'cr', 'करोड़', 'कोटी', 'কোটি', 'કરોડ', 'ਕਰੋੜ', 'கோடி', //
    'కోటి', 'కోట్లు', 'కోట్ల', 'ಕೋಟಿ', 'കോടി',
  ],
  9: ['billion', 'billions', 'bn'],
};

/// A number before one of these says how much was bought, not what it cost.
const _units = {
  'kg', 'kgs', 'kilo', 'kilos', 'g', 'gm', 'gms', 'gram', 'grams', 'mg', //
  'l', 'ltr', 'ltrs', 'litre', 'litres', 'liter', 'liters', 'ml', 'pound',
  'pounds', 'lb', 'lbs', 'oz',
  'km', 'kms', 'm', 'cm', 'mm', 'ft', 'inch', 'inches', 'gb', 'mb', 'tb',
  'pc', 'pcs', 'piece', 'pieces', 'pack', 'packs', 'packet', 'packets',
  'plate', 'plates', 'cup', 'cups', 'dozen', 'no', 'nos', 'units', 'tickets',
  'min', 'mins', 'minutes', 'hr', 'hrs', 'hour', 'hours', 'day', 'days',
  'week', 'weeks', 'month', 'months', 'year', 'years', 'nights', 'people',
  'am', 'pm', 'star', 'th', 'st', 'nd', 'rd',
  'किलो', 'ग्राम', 'लीटर', 'लिटर', 'दर्जन', 'पैकेट', 'दिन', 'दिवस', 'महीने', //
  'किमी', 'लोग', 'কেজি', 'কিলো', 'গ্রাম', 'লিটার', 'ডজন', 'দিন', 'প্যাকেট', //
  'கிலோ', 'கிராம்', 'லிட்டர்', 'டஜன்', 'நாள்', 'நாட்கள்', 'பாக்கெட்', //
  'కిలో', 'కిలోలు', 'కేజీ', 'గ్రాములు', 'లీటర్', 'లీటర్లు', 'డజను', 'రోజులు', //
  'કિલો', 'ગ્રામ', 'લિટર', 'લીટર', 'ડઝન', 'દિવસ', 'પેકેટ', //
  'ಕೆಜಿ', 'ಕಿಲೋ', 'ಗ್ರಾಂ', 'ಲೀಟರ್', 'ಡಜನ್', 'ದಿನ', 'ಪ್ಯಾಕೆಟ್', //
  'കിലോ', 'ഗ്രാം', 'ലിറ്റർ', 'ഡസൻ', 'ദിവസം', 'പാക്കറ്റ്', //
  'ਕਿਲੋ', 'ਗ੍ਰਾਮ', 'ਲੀਟਰ', 'ਦਰਜਨ', 'ਦਿਨ', 'ਪੈਕਟ',
};

/// After a price, they say that it is only for one.
const _each = {
  'each', 'per', 'ea', 'apiece', 'pp', 'प्रति', 'प्रत्येक', 'हर', 'প্রতি', //
  'પ્રતિ', 'દરેક', 'ಪ್ರತಿ', 'തലാ', 'ਪ੍ਰਤੀ', 'ஒவ்வொன்றும்', 'చొప్పున',
};

/// Between two numbers, they make something of both.
const _joins = {
  '+', '*', 'x', '×', '@', '/', '-', '–', '—', '=', ',', '&', 'and', 'plus', //
  'minus', 'less', 'to', 'or', 'into', 'at', 'aur', 'और', 'या', 'से', 'आणि',
  'व', 'ते', 'আর', 'এবং', 'থেকে', 'અને', 'થી', 'ಮತ್ತು', 'ഉം', 'ਅਤੇ', 'ਤੇ', //
  'மற்றும்', 'మరియు',
};
const _times = {'+', '*', 'x', '×', '@'};

final _joiners = RegExp('[\u200C\u200D]');
String _key(String word) =>
    plainLetters(word.toLowerCase().replaceAll(_joiners, ''));
Set<String> _keys(Iterable<String> words) => {for (final w in words) _key(w)};

final _currenciesOf = {
  for (final MapEntry(key: codes, value: names) in _names.entries)
    for (final name in names) _key(name): codes,
  for (final code in _codes) code: {code.toUpperCase()},
};
final _smallKeys = _keys(_small);
final _unitKeys = _keys(_units);
final _eachKeys = _keys(_each);
final _joinKeys = _keys(_joins);
final _zerosOf = {
  for (final MapEntry(key: zeros, value: words) in _zeros.entries)
    for (final word in words) _key(word): zeros,
};

final _spaces = RegExp(r'\s+');
final _start = RegExp(r"""^[("'\[]+""");
final _end = RegExp(r"""[)"'\],;:!?।]+$""");
final _sign = RegExp(r'\p{Sc}', unicode: true);
final _hasDigit = RegExp(r'\d');

/// Such as ½, or the digits of a language that the app does not speak.
final _otherNumbers = RegExp(r'[^\P{N}0-9]', unicode: true);

/// "chai:20" and "chai=20" are two words, but "10:30" is one.
final _glued = RegExp(r'(?<=[^\d\s])[:=](?=\s*[\d\p{Sc}])', unicode: true);

/// "1 250" with the narrow spaces that are only typed inside a number, and with
/// any space.
final _narrowGroups = RegExp(
  r'(?<![\d.,])\d{1,3}(?:[\u00A0\u2009\u202F]\d{3})+(?:[.,]\d+)?(?!\d)',
);
final _wideGroups = RegExp(r'(?<![\d.,])\d{1,3}(?:\s\d{3})+(?:[.,]\d+)?(?!\d)');

/// A number, with what may stand directly before and after it.
final _number = RegExp(
  r'^(\p{Sc}|[^\d\s.,+*/@×-]+\.?)?(\d[\d.,]*|\.\d+)'
  r'(/[-=]|\p{Sc}|[\p{L}\p{M}\u200c\u200d]+)?\.?$',
  unicode: true,
);

/// "2x60", "20+30", "2x" and "@20". Sums are not worked out.
final _sum = RegExp(r'^(?:[\d.,]*[+*x×@=]\d[\d.,]*|\d[\d.,]*[+*x×@])$');

/// "1/2", "10:30", "10-12" and "10%".
final _figures = RegExp(r'^[\d.,:/–-]*\d[\d.,:/–-]*%?$');

/// "chai20" and "chai-20", where the number may well be the price.
final _endsWithNumber = RegExp(r'^[\p{L}\p{M}]+-?\d[\d.,]*$', unicode: true);
final _loose = RegExp(r'^[-–—:=,@]+$');

/// How many of something a line without a currency can begin with.
const _mostPieces = 12;

enum _Currency { none, own, other }

/// One word of the line, and the number in it.
class _Word {
  _Word(this.text) : plain = plainDigits(text.toLowerCase());

  final String text;
  final String plain;
  var isNumber = false;

  /// Null when it cannot be read.
  int? amount;
  double size = 0;
  var currency = _Currency.none;

  /// Whether the sign stands right before the number, as in "₹20". It then also
  /// keeps it apart from a number in front of that.
  var isSigned = false;

  /// Whether it says how much was bought.
  var isPieces = false;

  /// From which word to which the number goes, as in "rs 5 thousand".
  var first = 0;
  var last = 0;
}

/// Splits [text] into its amount and its note, in any order: "chai 20",
/// "20 chai", "petrol ₹500", "1.5k rent".
///
/// It never gives an amount that may be wrong. Rather there is none, and
/// [QuickLine.isUnclear] says so:
/// - A number that is part of a word belongs to the name: "7up", "500ml",
///   "covid-19". So "chai20" has no amount either.
/// - So does one before a unit: "rice 5 kg 300" costs 300.
/// - A number with the user's own currency beside it is the amount, unless another
///   number or a sum touches it: "shoes ₹1 250", "₹20 + 30". One in front of the
///   sign may stay, as in "iphone 15 ₹500".
/// - Another currency is never taken for the own one, nor are paise for rupees.
/// - Among plain numbers it is the last word, after pieces of something: "2 idli
///   60". Or the first, as in "60 for 2 idli". "chai 20 vada 30" is unclear.
/// - Two that touch ("shoes 1 250"), sums ("2 x 60"), prices for one ("20 each"),
///   and a word such as "lakh" without its number are unclear.
/// - A number with a minus, or with more decimals than the currency has, is not
///   rounded or turned around either.
///
/// [sign] is how the user's [currency] is written.
QuickLine parseQuickLine(
  String text, {
  String currency = 'INR',
  String sign = '₹',
  int exponent = 2,
  String decimalSeparator = '.',
  String groupSeparator = ',',
}) {
  final whole = text.trim().replaceAll(_spaces, ' ');
  if (whole.isEmpty) return const QuickLine();
  final unclear = QuickLine(note: whole, isUnclear: true);
  final own = _key(sign.trim()).replaceFirst(RegExp(r'\.$'), '');

  _Currency currencyOf(String word) {
    final key = _key(word).replaceFirst(RegExp(r'\.$'), '');
    if (key.isEmpty) return _Currency.none;
    if (key == own || key == currency.toLowerCase() || key == '¤') {
      return _Currency.own;
    }
    if (_currenciesOf[key] case final codes?) {
      return codes.contains(currency) ? _Currency.own : _Currency.other;
    }
    return _sign.hasMatch(key) ? _Currency.other : _Currency.none;
  }

  String join(Match match) => match[0]!.replaceAll(_spaces, '');
  var line = text.trim().replaceAllMapped(_narrowGroups, join);
  if (groupSeparator.trim().isEmpty) {
    // Beside the currency nothing else can be meant where people write it so.
    line = line.replaceAllMapped(_wideGroups, (match) {
      final before = line.substring(0, match.start).trimRight();
      final after = line.substring(match.end).trimLeft();
      final isMoney = [
        before.split(_spaces).last,
        after.split(_spaces).first,
      ].any((word) => currencyOf(word) == _Currency.own);
      return isMoney ? join(match) : match[0]!;
    });
  }
  // "US$20", for those who have it as their sign.
  if (own.length > 1 && _sign.hasMatch(own)) {
    line = line.replaceAll(
      RegExp(RegExp.escape(sign.trim()), caseSensitive: false),
      '¤',
    );
  }
  final words = [
    for (final word in line.replaceAll(_glued, ' ').split(_spaces))
      if (word.isNotEmpty) _Word(word),
  ];
  String bare(int at) =>
      words[at].plain.replaceFirst(_start, '').replaceFirst(_end, '');
  String keyAt(int at) => at < 0 || at >= words.length
      ? ''
      : _loose.hasMatch(words[at].plain)
      ? words[at].plain
      : _key(bare(at).replaceFirst(RegExp(r'\.$'), ''));

  final usedZeros = <int>{};
  var mayBePrice = false;
  for (var i = 0; i < words.length; i++) {
    final word = words[i]
      ..first = i
      ..last = i;
    final plain = bare(i);
    if (_otherNumbers.hasMatch(plain)) return unclear;
    if (!_hasDigit.hasMatch(plain)) continue;
    if (_sum.hasMatch(plain) || RegExp(r'^[-−+]').hasMatch(plain)) {
      return unclear;
    }
    final match = _number.firstMatch(plain);
    final before = match?[1] ?? '';
    final after = match?[3] ?? '';
    final signs = [
      if (before.isNotEmpty) currencyOf(before),
      if (after.startsWith('/'))
        _Currency.own
      else if (after.isNotEmpty && !_zerosOf.containsKey(_key(after)))
        currencyOf(after),
    ];
    if (match == null || signs.contains(_Currency.none)) {
      // Something with a price in it that cannot be read, such as "₹50/kg".
      if (_sign.hasMatch(plain) || plain.contains('¤')) return unclear;
      if (RegExp(r'\d/\p{L}', unicode: true).hasMatch(plain)) return unclear;
      if (_smallKeys.contains(_key(after))) return unclear;
      if (_endsWithNumber.hasMatch(plain)) mayBePrice = true;
      continue;
    }
    if (signs.isNotEmpty) {
      word
        ..currency = signs.contains(_Currency.other)
            ? _Currency.other
            : _Currency.own
        ..isSigned = before.isNotEmpty;
    }
    var zeros = _zerosOf[_key(after)] ?? 0;
    if (after.isEmpty) {
      if (_zerosOf[keyAt(i + 1)] case final more?) {
        zeros = more;
        word.last = i + 1;
        usedZeros.add(i + 1);
      }
    }
    final number = match[2]!.replaceFirst(RegExp(r'[.,]+$'), '');
    word
      ..isNumber = true
      ..amount = parseMinor(
        number,
        exponent: exponent + zeros,
        decimalSeparator: decimalSeparator,
        groupSeparator: groupSeparator,
      )
      ..size = double.tryParse(number) ?? double.infinity
      ..isPieces =
          word.currency == _Currency.none &&
          zeros == 0 &&
          _unitKeys.contains(keyAt(i + 1));
  }

  // A currency that stands by itself belongs to the number beside it.
  _Word? plainAt({int? first, int? last}) => words
      .where(
        (word) =>
            word.isNumber &&
            word.currency == _Currency.none &&
            (first == null || word.first == first) &&
            (last == null || word.last == last),
      )
      .firstOrNull;
  for (var i = 0; i < words.length; i++) {
    if (words[i].isNumber) continue;
    final key = keyAt(i);
    final before = plainAt(last: i - 1);
    if (before != null && _smallKeys.contains(key)) return unclear;
    // "50 rs/kg".
    if (before != null && key.contains('/')) {
      if (currencyOf(key.split('/').first) != _Currency.none) return unclear;
    }
    final next = plainAt(first: i + 1);
    // "2 pounds" are a weight, and "pounds 20" money.
    final isPounds = key.startsWith('pound') && before == null;
    final found = isPounds
        ? (currency == 'GBP' ? _Currency.own : _Currency.other)
        : currency == 'GBP' && key.startsWith('pound')
        ? _Currency.own
        : currencyOf(key);
    if (found == _Currency.none) continue;
    // "2 rs 20" could be either.
    if (before != null && next != null) return unclear;
    if (next != null) {
      next
        ..currency = found
        ..isSigned = true
        ..isPieces = false
        ..first = i;
    } else if (before != null) {
      before
        ..currency = found
        ..isPieces = false
        ..last = i;
    }
  }

  // Everything with digits of its own that is not a name.
  final figures = [
    for (final (i, word) in words.indexed)
      if (word.isNumber && word.amount != 0 ||
          !word.isNumber && _figures.hasMatch(bare(i)))
        word,
  ];
  final numbers = figures.where((word) => word.isNumber).toList();
  final prices = numbers.where((word) => !word.isPieces).toList();
  if (prices.isEmpty) return QuickLine(note: whole);
  if (prices.any((word) => word.amount == null)) return unclear;

  for (var i = 1; i < figures.length; i++) {
    final (one, other) = (figures[i - 1], figures[i]);
    final gap = other.first - one.last;
    // "iphone 15 ₹500", where the sign keeps them apart.
    if (gap == 1 &&
        !(other.currency == _Currency.own &&
            other.isSigned &&
            other.first == other.last &&
            one.currency == _Currency.none &&
            one.first == one.last)) {
      return unclear;
    }
    if (gap == 2 && _joinKeys.contains(keyAt(other.first - 1))) return unclear;
    // "3 chai x 20".
    if (_times.contains(keyAt(other.first - 1))) return unclear;
  }
  for (final word in prices) {
    if (_eachKeys.contains(keyAt(word.last + 1))) return unclear;
  }

  final owned = prices.where((word) => word.currency == _Currency.own).toList();
  if (owned.length > 1) return unclear;
  final _Word chosen;
  if (owned.length == 1) {
    chosen = owned.single;
  } else if (prices.any((word) => word.currency == _Currency.other)) {
    return unclear;
  } else if (prices.length == 1) {
    chosen = prices.single;
    // "3 chai20".
    if (mayBePrice && chosen.last != words.length - 1) return unclear;
  } else {
    bool arePieces(Iterable<_Word> others) => others.every(
      (word) => word.first == word.last && word.size <= _mostPieces,
    );
    final last = prices.last;
    final first = prices.first;
    final isLargest = prices.every(
      (word) => word == last || word.amount! < last.amount!,
    );
    if (last.last == words.length - 1) {
      // "2 idli 60", but not "chai 20 vada 30".
      if (first.first != 0 || !isLargest) return unclear;
      if (!arePieces(prices.take(prices.length - 1))) return unclear;
      chosen = last;
    } else {
      // "60 for 2 idli".
      if (first.first != 0 || keyAt(first.last + 1) != 'for') return unclear;
      if (!arePieces(prices.skip(1))) return unclear;
      chosen = first;
    }
  }

  // "2 and a half lakh". In front of a sign it can only be a name.
  for (var i = 0; i < words.length; i++) {
    final key = keyAt(i);
    if (usedZeros.contains(i) || !_zerosOf.containsKey(key)) continue;
    // Short ones are names or words as well: "special k", "so".
    if (const {'k', 'so', 'mn', 'bn', 'cr'}.contains(key)) {
      if (i == chosen.last + 1) return unclear;
      continue;
    }
    final isName = chosen.currency == _Currency.own && i < chosen.first - 1;
    if (!isName) return unclear;
  }

  final amount = chosen.amount!;
  if (amount <= 0) return unclear;

  final rest = [
    for (var i = 0; i < words.length; i++)
      if (i < chosen.first || i > chosen.last) words[i].text,
  ];
  // "chai - 20" and "20 for chai".
  while (rest.isNotEmpty && _loose.hasMatch(rest.last)) {
    rest.removeLast();
  }
  while (rest.isNotEmpty &&
      (_loose.hasMatch(rest.first) ||
          chosen.first == 0 &&
              rest.length > 1 &&
              rest.first.toLowerCase() == 'for')) {
    rest.removeAt(0);
  }
  return QuickLine(
    amount: amount,
    note: rest.join(' ').replaceFirst(RegExp(r'[,;:]+$'), ''),
  );
}

/// The line that says [amount] for [note], to go on with what was entered
/// elsewhere. Null when no line would be read like that, as with a note that has
/// numbers of its own. Without an amount there is room to type one.
String? quickLineOf({
  required int amount,
  required String note,
  String currency = 'INR',
  String sign = '₹',
  int exponent = 2,
  String decimalSeparator = '.',
  String groupSeparator = ',',
}) {
  final name = note.trim().replaceAll(_spaces, ' ');
  final size = pow10(exponent);
  final fraction = amount % size;
  final number = fraction == 0
      ? '${amount ~/ size}'
      : '${amount ~/ size}$decimalSeparator'
            '${'$fraction'.padLeft(exponent, '0')}';
  final wanted = QuickLine(amount: amount == 0 ? null : amount, note: name);
  for (final line in [
    if (amount == 0)
      name.isEmpty ? '' : '$name '
    else ...[
      name.isEmpty ? number : '$name $number',
      '$name $sign$number',
    ],
  ]) {
    final read = parseQuickLine(
      line,
      currency: currency,
      sign: sign,
      exponent: exponent,
      decimalSeparator: decimalSeparator,
      groupSeparator: groupSeparator,
    );
    if (read == wanted) return line;
  }
  return null;
}

/// Whether [text] has a digit of any of the app's languages.
bool hasDigits(String text) => _hasDigit.hasMatch(plainDigits(text));
