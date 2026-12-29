/// Reads an expense that was typed in one line, such as "chai 20".
library;

import 'dart:math';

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

/// Where the ten digits of the app's languages begin.
const _zeros = [
  0x966, 0x9E6, 0xA66, 0xAE6, 0xBE6, 0xC66, 0xCE6, 0xD66, //
];

/// Turns the digits of Indian scripts into 0 to 9. Nothing moves.
String plainDigits(String text) => String.fromCharCodes([
  for (final unit in text.codeUnits)
    switch (_zeros.where((z) => unit >= z && unit < z + 10).firstOrNull) {
      final zero? => 0x30 + unit - zero,
      null => unit,
    },
]);

/// Words that say that the number beside them is money.
const _money = {
  'rs', 're', 'inr', 'rupee', 'rupees', 'rupaye', 'rupay', 'rupiya', 'bucks', //
  'usd', 'eur', 'gbp', 'aed', 'sgd', 'dollar', 'dollars', 'euro', 'euros',
  'रु', 'रू', 'रुपये', 'रुपए', 'रुपया', 'रुपयांचे', 'টাকা', 'টাকার', 'ரூ', //
  'ரூபாய்',
  'రూ',
  'రూపాయలు',
  'રૂ',
  'રૂપિયા',
  'ರೂ',
  'ರೂಪಾಯಿ',
  'രൂ',
  'രൂപ',
  'ਰੁ',
  'ਰੁਪਏ',
};

/// How many zeros a word after a number adds.
const _zerosOf = {
  'k': 3, 'thousand': 3, 'hazar': 3, 'hazaar': 3, 'hajar': 3, //
  'lakh': 5, 'lakhs': 5, 'lac': 5, 'lacs': 5, 'crore': 7, 'crores': 7,
  'हजार': 3, 'हज़ार': 3, 'হাজার': 3, 'હજાર': 3, 'ਹਜ਼ਾਰ': 3, 'ஆயிரம்': 3, //
  'వేలు': 3, 'వేల': 3, 'ಸಾವಿರ': 3, 'ആയിരം': 3,
  'लाख': 5, 'লাখ': 5, 'લાખ': 5, 'ਲੱਖ': 5, 'லட்சம்': 5, 'లక్ష': 5, //
  'లక్షలు': 5, 'ಲಕ್ಷ': 5, 'ലക്ഷം': 5,
};

/// A number before one of these says how much was bought, not what it cost.
const _units = {
  'kg', 'kgs', 'kilo', 'kilos', 'g', 'gm', 'gms', 'gram', 'grams', //
  'l', 'ltr', 'ltrs', 'litre', 'litres', 'liter', 'liters', 'ml',
  'km', 'kms', 'm', 'cm', 'mm', 'ft', 'inch', 'gb', 'mb', 'tb',
  'pc', 'pcs', 'piece', 'pieces', 'pack', 'packs', 'packet', 'packets',
  'plate', 'plates', 'cup', 'cups', 'dozen', 'nos', 'units', 'tickets',
  'min', 'mins', 'minutes', 'hr', 'hrs', 'hour', 'hours', 'day', 'days',
  'week', 'weeks', 'month', 'months', 'year', 'years', 'nights', 'people',
  'am', 'pm', 'किलो', 'ग्राम', 'लीटर', 'লিটার', 'কেজি', 'கிலோ', 'కిలో', //
  'કિલો', 'ಕೆಜಿ', 'കിലോ', 'ਕਿਲੋ',
};

final _spaces = RegExp(r'\s+');
final _start = RegExp(r'''^[("'\[]+''');
final _end = RegExp(r'''[)"'\],;:!?।]+$''');
final _sign = RegExp(r'\p{Sc}', unicode: true);
final _hasDigit = RegExp(r'\d');

/// "chai:20" and "chai=20" are two words, but "10:30" is one.
final _glued = RegExp(r'(?<=[^\d\s])[:=](?=\s*[\d\p{Sc}])', unicode: true);

/// A number, with what may stand directly before and after it.
final _number = RegExp(
  r'^(\p{Sc}|[^\d\s.,+*/@-]+\.?)?(\d[\d.,]*|\.\d+)'
  r'(/[-=]|\p{Sc}|[\p{L}\p{M}\u200c\u200d]+)?\.?$',
  unicode: true,
);

/// "2x60" and "20+30". Sums are not worked out.
final _sum = RegExp(r'^[\d.,]+[+*x×@][\d.,]+$');
const _operators = {'+', '*', 'x', '×', '@', '/'};
final _loose = RegExp(r'^[-–—:=,]+$');

/// One word of the line, and the number in it.
class _Word {
  _Word(this.text) : plain = plainDigits(text.toLowerCase());

  final String text;
  final String plain;

  /// Null when there is none, or none that can be read.
  int? amount;
  var isNumber = false;
  var isMoney = false;

  /// Up to which word the number goes on, as in "5 thousand rupees".
  var last = 0;
  var first = 0;
}

/// Splits [text] into its amount and its note, in any order: "chai 20",
/// "20 chai", "petrol ₹500", "1.5k rent".
///
/// It would rather find no amount than a wrong one:
/// - A number that is part of a word belongs to the name: "7up", "500ml",
///   "covid-19". So "chai20" has no amount either.
/// - So does one before a unit: "rice 5 kg 300" costs 300.
/// - A number with a currency beside it is the amount, whatever else there is.
/// - Among several plain numbers it is the last word, or the first when none is
///   last, but only when it is the largest of them: "2 idli 60". Otherwise ("100 pipers 90"), with two
///   beside each other ("shoes 1 250") and with sums ("2 x 60"), there is no
///   amount, and [QuickLine.isUnclear] says so.
/// - A number with a minus, or with more decimals than the currency has, is not
///   rounded or turned around either.
///
/// [sign] is what the user's currency is written with, for those without a sign
/// of their own, such as "CHF".
QuickLine parseQuickLine(
  String text, {
  String sign = '',
  int exponent = 2,
  String decimalSeparator = '.',
  String groupSeparator = ',',
}) {
  final own = sign.trim().toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  bool isCurrency(String word) =>
      _money.contains(word) || own.isNotEmpty && word == own;
  final whole = text.trim().replaceAll(_spaces, ' ');
  if (whole.isEmpty) return const QuickLine();
  final words = [
    for (final word in whole.replaceAll(_glued, ' ').split(' '))
      if (word.isNotEmpty) _Word(word),
  ];
  final none = QuickLine(note: whole);
  final unclear = QuickLine(note: whole, isUnclear: true);

  int? read(String number, int zeros) => parseMinor(
    number.replaceFirst(RegExp(r'[.,]+$'), ''),
    exponent: exponent + zeros,
    decimalSeparator: decimalSeparator,
    groupSeparator: groupSeparator,
  );
  String bare(int at) =>
      words[at].plain.replaceFirst(_start, '').replaceFirst(_end, '');
  String wordAt(int at) => at < 0 || at >= words.length
      ? ''
      : bare(at).replaceFirst(RegExp(r'\.$'), '');

  var hasSum = false;
  for (var i = 0; i < words.length; i++) {
    final word = words[i]
      ..first = i
      ..last = i;
    final plain = bare(i);
    if (_sum.hasMatch(plain)) hasSum = true;
    // Not an amount, but not a part of a name either.
    if (RegExp(r'^[-−+][\d.]').hasMatch(plain)) word.isNumber = true;
    final match = _number.firstMatch(plain);
    if (match == null) continue;
    final before = (match[1] ?? '').replaceFirst(RegExp(r'\.$'), '');
    final after = match[3] ?? '';
    final isSigned = _sign.hasMatch(before);
    if (before.isNotEmpty && !isSigned && !isCurrency(before)) continue;
    var zeros = 0;
    if (_zerosOf[after] case final more?) {
      zeros = more;
    } else if (after.startsWith('/') ||
        _sign.hasMatch(after) ||
        isCurrency(after)) {
      word.isMoney = true;
    } else if (after.isNotEmpty) {
      continue;
    }
    if (before.isNotEmpty) word.isMoney = true;
    if (zeros == 0 && after.isEmpty) {
      if (_zerosOf[wordAt(i + 1)] case final more?) {
        zeros = more;
        word.last++;
      }
    }
    final next = wordAt(word.last + 1);
    if (!word.isMoney && zeros == 0 && _units.contains(next)) continue;
    word
      ..isNumber = true
      ..amount = read(match[2]!, zeros);
  }

  // A currency that stands by itself belongs to the number beside it.
  bool isAmount(int at) =>
      at >= 0 && at < words.length && words[at].isNumber && !words[at].isMoney;
  for (var i = 0; i < words.length; i++) {
    final plain = wordAt(i);
    final isSign = plain.length == 1 && _sign.hasMatch(plain);
    if (!isSign && !isCurrency(plain)) continue;
    final before = [
      for (var at = 0; at < i; at++)
        if (isAmount(at) && words[at].last == i - 1) at,
    ].firstOrNull;
    if (isAmount(i + 1)) {
      // "2 rs 20" could be either. A sign stands before its number.
      if (before != null && !isSign) return unclear;
      words[i + 1]
        ..isMoney = true
        ..first = i;
    } else if (before != null) {
      words[before]
        ..isMoney = true
        ..last = i;
    }
  }

  final numbers = [
    for (final word in words)
      // Nothing costs zero, so "zero" can only be a name.
      if (word.isNumber && word.amount != 0) word,
  ];
  if (numbers.isEmpty) return hasSum ? unclear : none;
  final marked = numbers.where((word) => word.isMoney).toList();
  final _Word chosen;
  if (marked.length > 1) {
    return unclear;
  } else if (marked.length == 1) {
    chosen = marked.single;
  } else if (hasSum) {
    return unclear;
  } else if (numbers.length == 1) {
    chosen = numbers.single;
  } else {
    if (numbers.any((word) => word.amount == null)) return unclear;
    for (var i = 1; i < numbers.length; i++) {
      final gap = numbers[i].first - numbers[i - 1].last;
      if (gap == 1) return unclear;
      if (gap == 2 && _operators.contains(wordAt(numbers[i].first - 1))) {
        return unclear;
      }
    }
    final most = numbers.map((word) => word.amount!).reduce(max);
    final largest = numbers.where((word) => word.amount == most).toList();
    if (largest.length > 1) return unclear;
    chosen = largest.single;
    final hasEnd = numbers.last.last == words.length - 1;
    // With one at both ends the last one is the price, or nothing is.
    if (chosen != numbers.last && (hasEnd || chosen.first != 0)) return unclear;
    if (chosen == numbers.last && !hasEnd) return unclear;
  }
  final amount = chosen.amount;
  if (amount == null || amount <= 0) return unclear;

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
  required String sign,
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
