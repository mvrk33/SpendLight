/// Understands the words on a receipt that a payment app shares as a picture,
/// such as those of PhonePe, Google Pay, Amazon Pay and CRED. Reading the picture is not done here.
library;

import 'calendar.dart';
import 'note_key.dart';

enum ReceiptState {
  paid,

  /// Nothing was taken from the account.
  failed,

  /// It may still fail.
  pending,

  /// Money that came in, which is no expense.
  received,

  /// The receipt does not say.
  unknown,
}

final class PaymentReceipt {
  const PaymentReceipt({
    required this.state,
    required this.amount,
    required this.isSure,
    this.payee,
    this.address,
    this.account,
    this.purpose,
    this.isCardBill = false,
    this.isByCard = false,
    this.day,
    this.reference,
  });

  final ReceiptState state;

  /// In the smallest unit, or null when none was found.
  final int? amount;

  /// Whether [amount] can be saved without asking: it stood beside the sign of
  /// the rupee, and no other did.
  final bool isSure;

  /// The name as it is on the receipt.
  final String? payee;

  /// The UPI ID. Null when a part of it is hidden, because two people can have the
  /// same rest.
  final String? address;

  /// The number of the customer or the phone that a bill was paid for. It is the
  /// same every month.
  final String? account;

  /// What was paid, if the receipt says so: "Electricity bill".
  final String? purpose;

  /// The bill of a credit card. It is a bill like any other and counts, because
  /// few people write down everything they buy with the card.
  final bool isCardBill;

  /// Paid with a credit card. It comes again in the bill of the card, so only one
  /// of the two may count.
  final bool isByCard;
  final Day? day;

  /// The number of the bank for this payment, which is the same in every app, or
  /// else that of the order.
  final String? reference;

  /// Whether it can be saved at once.
  bool get isReady =>
      state == ReceiptState.paid && isSure && payee != null && day != null;

  /// By which the same receiver is found again: the ID, which stays when a name is
  /// written in another way, or else the name.
  String? get payeeKey => switch ((address ?? account, payee)) {
    (final String known, _) => known.toLowerCase(),
    (null, final String payee) when nameKey(payee).isNotEmpty =>
      'name:${nameKey(payee)}',
    _ => null,
  };
}

// The sign is often read as a letter, or not at all.
final _amount = RegExp(
  r'(₹|\bRs\.?|\bINR)\s?(\d{1,3}(?:,\d{2,3})+|\d+)(\.\d{1,2})?(?![\d,])',
  caseSensitive: false,
);
final _address = RegExp(
  r'^[a-z0-9][a-z0-9._-]*@[a-z][a-z0-9]*$',
  caseSensitive: false,
);
final _hiddenAddress = RegExp(
  r'[•·*.…]{2,}.*@|@[a-z]+ on ',
  caseSensitive: false,
);

/// The best first. Below or beside each stands its number.
final _references = [
  RegExp(
    r'^(?:UTR|UP[Il1|] (?:ref|transaction)[a-z]*(?: (?:no|number|id))?)\.?\s*:?\s*',
    caseSensitive: false,
  ),
  RegExp(r'^order id\s*:?\s*', caseSensitive: false),
  RegExp(r'^.{0,20}transaction id\s*:?\s*', caseSensitive: false),
];
final _number = RegExp(r'^[A-Z0-9][A-Z0-9-]{7,}$', caseSensitive: false);
final _date = RegExp(
  r'\b(\d{1,2}) (jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*(?:,? (\d{4})\b)?',
  caseSensitive: false,
);
const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];
final _failed = RegExp(
  r'\b(?:failed|not debited|declined|unsuccessful|cancelled|reversed|refunded)\b',
  caseSensitive: false,
);
final _pending = RegExp(
  r'\b(?:pending|processing|in progress)\b',
  caseSensitive: false,
);
final _paid = RegExp(
  r'\b(?:successful|successfully|completed|payment success)\b',
  caseSensitive: false,
);
final _received = RegExp(
  r'^(?:received from|credited to|money received|paid you)\b|\bpaid you\b',
  caseSensitive: false,
);
final _paidTo = RegExp(
  r'^(?:paid|sent|money sent|transferred) to\s*:?$',
  caseSensitive: false,
);
final _toFull = RegExp(r'^to\s*:\s*(.+)$', caseSensitive: false);
// A sentence can begin with it as well: "To check the status, dial".
final _toShort = RegExp(r'^To ([A-Z][^.,!?0-9]{1,40})$');
final _asked = RegExp(
  r'^(.+?) requested money from you$',
  caseSensitive: false,
);

final _successOf = RegExp(
  r'^(.+?)(?: payment)? successful(?:ly)?$',
  caseSensitive: false,
);
final _plainWords = RegExp(
  r'^(?:transaction|payment|order|ordered|transfer|money|paid|sent|bill)$',
  caseSensitive: false,
);
final _cardBill = RegExp(
  r'\bdeposited to (?:the |your )?card\b|\bcredit card (?:bill|payment)\b',
  caseSensitive: false,
);
final _cardBank = RegExp(r'^(.+? bank) has confirmed\b', caseSensitive: false);
final _paidFor = RegExp(r'^paid for\s*:?$', caseSensitive: false);
final _ordered = RegExp(r'^ordered\s*:?$', caseSensitive: false);
final _paidFrom = RegExp(r'^paid (?:from|using|via)\b', caseSensitive: false);
final _creditCard = RegExp(r'\bcredit card\b', caseSensitive: false);
final _customer = RegExp(r'^[A-Z0-9]*\d{6,}[A-Z0-9]*$', caseSensitive: false);
final _total = RegExp(
  r'^(?:order total|total(?: amount| paid)?|amount paid|grand total)\s*:?$',
  caseSensitive: false,
);

final _initials = RegExp(r'^[A-Z][A-Za-z]?$');

/// An amount whose sign was not read, or read as a digit, which it can look like.
final _bareAmount = RegExp(r'^\d{1,3}(?:,\d{2,3})+(?:\.\d{1,2})?$|^\d{1,3}$');

/// What stands on a receipt beside the name, and ends it.
final _label = RegExp(
  r'^(?:transfer details|banking name|sent to|debited from|upi|utr|phonepe|google|'
  r'transaction|message|payment|powered by|from|completed|view|share)\b',
  caseSensitive: false,
);

/// Reads the [lines] of a receipt from top to bottom. Null when it is none. A
/// date without its year is the last one before [today].
PaymentReceipt? readReceipt(Iterable<String> lines, {required Day today}) {
  final all = [
    for (final line in lines)
      if (line.replaceAll(RegExp(r'\s+'), ' ').trim() case final text
          when text.isNotEmpty)
        text,
  ];
  final state = _stateOf(all);
  final reference = _referenceIn(all);
  // A picture of anything else can have an amount on it as well.
  if (state == ReceiptState.unknown && reference == null) return null;
  final (amount, isSure) = _amountIn(all);
  final isCardBill = all.any(_cardBill.hasMatch);
  final bill = _billIn(all);
  final purpose = _purposeIn(all);
  final (payee, address) = isCardBill || bill != null
      ? (null, null)
      : _payeeIn(all);
  final item = _itemIn(all);
  return PaymentReceipt(
    state: state,
    amount: amount,
    isSure: isSure,
    payee: isCardBill
        ? all.map((line) => _cardBank.firstMatch(line)?[1]).nonNulls.firstOrNull
        : bill?.name ?? payee ?? (item == null ? null : 'Amazon'),
    address: address,
    account: bill?.account,
    purpose: item ?? purpose,
    isCardBill: isCardBill,
    isByCard: !isCardBill && _isByCard(all),
    day: _dayIn(all, today),
    reference: reference,
  );
}

/// What was paid in all, and whether that is beyond doubt.
(int?, bool) _amountIn(List<String> lines) {
  for (final (index, line) in lines.indexed) {
    if (!_total.hasMatch(line)) continue;
    final below = lines.elementAtOrNull(index + 1);
    final total = below == null ? null : _amountsIn(below).firstOrNull;
    if (total != null && total > 0) return (total, true);
  }
  // One that stands alone counts more than one in the small print.
  final alone = <int>{};
  final inside = <int>{};
  for (final line in lines) {
    for (final amount in _amountsIn(line)) {
      if (amount == 0) continue;
      final isAlone = line.replaceFirst(_amount, '').trim().isEmpty;
      (isAlone ? alone : inside).add(amount);
    }
  }
  final found = alone.isEmpty ? inside : alone;
  if (found.isNotEmpty) return (found.first, found.length == 1);
  // To be asked about. Two thousand must never become twenty-two thousand.
  final bare = lines.where(_bareAmount.hasMatch).firstOrNull;
  return (bare == null ? null : _amountsIn('₹$bare').firstOrNull, false);
}

/// Only what stands below "Paid from", as a name can have the words as well.
bool _isByCard(List<String> lines) {
  final index = lines.indexWhere(_paidFrom.hasMatch);
  return index >= 0 && lines.skip(index).take(4).any(_creditCard.hasMatch);
}

/// "Electricity bill" of "Electricity bill payment successful".
String? _purposeIn(List<String> lines) {
  for (final line in lines) {
    final what = _successOf.firstMatch(line)?[1]?.trim();
    if (what != null && !_plainWords.hasMatch(what)) return what;
  }
  return null;
}

/// The lines between a heading and the account that it was paid from.
Iterable<String>? _below(List<String> lines, RegExp heading) {
  final index = lines.indexWhere(heading.hasMatch);
  return index < 0
      ? null
      : lines.skip(index + 1).takeWhile((line) => !_paidFrom.hasMatch(line));
}

({String? account, String? name})? _billIn(List<String> lines) {
  final below = _below(lines, _paidFor)?.toList();
  if (below == null) return null;
  final index = below.indexWhere(_customer.hasMatch);
  final name = below
      .skip(index + 1)
      .where((line) => !_initials.hasMatch(line))
      .firstOrNull;
  return (
    account: index < 0 ? null : below[index],
    // The rest is where: "Jio, Telangana".
    name: name?.split(',').first.trim(),
  );
}

/// What was ordered, without its details.
String? _itemIn(List<String> lines) => _below(
  lines,
  _ordered,
)?.where((line) => line.length > 2).firstOrNull?.split('|').first.trim();

ReceiptState _stateOf(List<String> lines) {
  // A failed one also says that it was started, so that comes first.
  if (lines.any(_failed.hasMatch)) return ReceiptState.failed;
  if (lines.any(_pending.hasMatch)) return ReceiptState.pending;
  if (lines.any(_received.hasMatch)) return ReceiptState.received;
  return lines.any(_paid.hasMatch) ? ReceiptState.paid : ReceiptState.unknown;
}

Iterable<int> _amountsIn(String line) => _amount.allMatches(line).map((match) {
  final whole = int.parse(match[2]!.replaceAll(',', ''));
  final part = (match[3] ?? '.').substring(1).padRight(2, '0');
  return whole * 100 + int.parse(part);
});

String? _referenceIn(List<String> lines) {
  for (final label in _references) {
    for (final (index, line) in lines.indexed) {
      final match = label.firstMatch(line);
      if (match == null) continue;
      // Beside its label, or below it.
      for (final text in [
        line.substring(match.end),
        lines.elementAtOrNull(index + 1) ?? '',
      ]) {
        final number = text.replaceFirst(RegExp(r'[,;]$'), '').trim();
        if (_number.hasMatch(number) && number.contains(RegExp(r'\d'))) {
          return number;
        }
      }
    }
  }
  return null;
}

Day? _dayIn(List<String> lines, Day today) {
  for (final line in lines) {
    final match = _date.firstMatch(line);
    if (match == null) continue;
    final month = _months.indexOf(match[2]!.toLowerCase()) + 1;
    final day = int.parse(match[1]!);
    final said = int.tryParse(match[3] ?? '');
    for (final year in said == null ? [today.year, today.year - 1] : [said]) {
      if (DateTime.utc(year, month, day).month != month) continue;
      final found = Day(year, month, day);
      if (said != null || found.compareTo(today) <= 0) return found;
    }
  }
  return null;
}

(String?, String?) _payeeIn(List<String> lines) {
  String? address;
  bool takeAddress(String line) {
    if (_hiddenAddress.hasMatch(line)) return true;
    if (!_address.hasMatch(line)) return false;
    address ??= line;
    return true;
  }

  // PhonePe: a heading, then the name on one line or more, and the ID.
  final heading = lines.indexWhere(_paidTo.hasMatch);
  if (heading >= 0) {
    final name = <String>[];
    for (final line in lines.skip(heading + 1)) {
      if (takeAddress(line) || _label.hasMatch(line)) break;
      final words = line.replaceAll(_amount, '').trim();
      if (words.isNotEmpty) name.add(words);
    }
    // The round picture beside it has the first letters of the name.
    final whole = name.where((words) => !_initials.hasMatch(words)).toList();
    final words = whole.isEmpty ? name : whole;
    if (words.isNotEmpty) return (words.join(' '), address);
  }
  // Google Pay: the full name is further down, and a short one at the top.
  for (final pattern in [_toFull, _asked, _toShort]) {
    for (final (index, line) in lines.indexed) {
      if (pattern.firstMatch(line)?[1] case final name?) {
        final below = lines.elementAtOrNull(index + 1);
        if (below != null) takeAddress(below);
        return (name, address);
      }
    }
  }
  return (null, null);
}
