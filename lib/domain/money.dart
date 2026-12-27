/// Money rules. Amounts are always whole numbers of the smallest currency unit.
library;

/// Digits after the decimal point for currencies that do not use two.
///
/// This table decides how amounts are STORED. Never change an entry once
/// released: it would silently rescale existing data. `intl` has its own table,
/// but that one is for display and disagrees with ISO 4217 for some currencies.
const Map<String, int> _isoExponents = {
  'BIF': 0, 'CLP': 0, 'DJF': 0, 'GNF': 0, 'ISK': 0, 'JPY': 0, 'KMF': 0, //
  'KRW': 0, 'PYG': 0, 'RWF': 0, 'UGX': 0, 'VND': 0, 'VUV': 0, 'XAF': 0,
  'XOF': 0, 'XPF': 0,
  'BHD': 3, 'IQD': 3, 'JOD': 3, 'KWD': 3, 'LYD': 3, 'OMR': 3, 'TND': 3,
};

/// Largest single amount accepted, far inside a 64-bit integer.
const int maxAmountMinor = 10000000000000;

int currencyExponent(String code) => _isoExponents[code.toUpperCase()] ?? 2;

int pow10(int exponent) {
  var result = 1;
  for (var i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}

/// Parses typed or imported text into minor units, without floating point.
///
/// Returns null when the text is not a clear amount, including when it has
/// more decimals than the currency allows. It never rounds.
///
/// Many number keyboards offer only `.`, whatever the region uses. So `.` or
/// `,` counts as the decimal sign when it cannot be a thousands separator:
/// `12.50` is twelve and a half also where `1.250` is one thousand.
int? parseMinor(
  String input, {
  required int exponent,
  String decimalSeparator = '.',
  String groupSeparator = ',',
}) {
  var text = input.trim().replaceAll(RegExp(r'[\s\u00A0\u202F]'), '');
  var negative = false;
  if (text.startsWith('-') || text.startsWith('\u2212')) {
    negative = true;
    text = text.substring(1);
  }

  // Spaces between groups are already gone.
  final group = groupSeparator.trim().replaceAll(RegExp(r'[\u00A0\u202F]'), '');
  final parts = text.split(decimalSeparator);
  if (parts.length > 2) return null;
  var whole = parts[0];
  var fraction = parts.length == 2 ? parts[1] : '';

  if (group.isNotEmpty && whole.contains(group)) {
    final sign = RegExp.escape(group);
    if (RegExp('^[1-9]\\d{0,2}($sign\\d{2,3})*$sign\\d{3}\$').hasMatch(whole)) {
      whole = whole.replaceAll(group, '');
    }
  }
  if (parts.length == 1) {
    final other = RegExp(r'^(\d*)[.,](\d*)$').firstMatch(whole);
    if (other != null) {
      whole = other.group(1)!;
      fraction = other.group(2)!;
    }
  }

  final digits = RegExp(r'^\d*$');
  if (whole.isEmpty && fraction.isEmpty) return null;
  if (!digits.hasMatch(whole) || !digits.hasMatch(fraction)) return null;
  if (fraction.length > exponent) return null;
  if (whole.length > 15) return null;

  final minor =
      int.parse(whole.isEmpty ? '0' : whole) * pow10(exponent) +
      (exponent == 0 ? 0 : int.parse(fraction.padRight(exponent, '0')));
  if (minor > maxAmountMinor) return null;
  return negative ? -minor : minor;
}

/// Splits [total] by [weights] so that the parts add up to exactly [total].
List<int> allocate(int total, List<int> weights) {
  if (total < 0) {
    return [for (final part in allocate(-total, weights)) -part];
  }
  if (weights.any((w) => w < 0)) {
    throw ArgumentError.value(weights, 'weights', 'must not be negative');
  }
  final sum = weights.fold(0, (a, b) => a + b);
  if (sum == 0) throw ArgumentError.value(weights, 'weights', 'add up to zero');

  // BigInt keeps total * weight from overflowing.
  final bigTotal = BigInt.from(total);
  final bigSum = BigInt.from(sum);
  final parts = <int>[];
  final remainders = <BigInt>[];
  for (final weight in weights) {
    final product = bigTotal * BigInt.from(weight);
    parts.add((product ~/ bigSum).toInt());
    remainders.add(product % bigSum);
  }

  final order = List.generate(weights.length, (i) => i)
    ..sort((a, b) {
      final byRemainder = remainders[b].compareTo(remainders[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  final missing = total - parts.fold(0, (a, b) => a + b);
  for (var i = 0; i < missing; i++) {
    parts[order[i]]++;
  }
  return parts;
}

/// Division rounded up, for non-negative amounts.
int ceilDiv(int amount, int parts) => (amount + parts - 1) ~/ parts;
