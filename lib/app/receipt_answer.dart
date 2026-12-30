import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import '../domain/calendar.dart';
import '../domain/payment_receipt.dart';
import '../domain/quick_entry.dart';
import '../l10n/app_localizations.dart';
import '../ui/languages.dart';
import '../ui/money_format.dart';

/// What to do with a shared picture, and what the notification says about it.
typedef ReceiptAnswer = ({
  /// Null when there is nothing to add.
  SharedReceipt? entry,

  /// Added only when the user taps the button for it.
  bool isOnlyIfWanted,
  String title,
  String body,
});

/// The answer for a picture with these [lines]. [isLocked] tells whether the user
/// has to open the app before anything is added.
ReceiptAnswer answerFor(
  List<String> lines, {
  required Texts texts,
  required Locale locale,
  required DateTime now,
  required bool isLocked,
}) {
  final today = Day.of(now);
  final receipt = readReceipt(lines, today: today);
  ReceiptAnswer nothing(String title, String body) =>
      (entry: null, isOnlyIfWanted: false, title: title, body: body);
  final amount = receipt?.amount;
  if (receipt == null || amount == null) {
    return nothing(texts.receiptUnclear, texts.receiptUnclearBody);
  }
  final name = _nameOf(receipt, texts);
  final money = MoneyFormat('INR', locale)(amount);
  final title = name == null ? money : texts.receiptTitle(money, name);
  switch (receipt.state) {
    case ReceiptState.failed:
      return nothing(title, texts.receiptFailed);
    case ReceiptState.received:
      return nothing(title, texts.receiptCameIn);
    case ReceiptState.pending || ReceiptState.unknown:
      return nothing(texts.receiptUnclear, texts.receiptUnclearBody);
    case ReceiptState.paid when !receipt.isSure:
      return nothing(texts.receiptUnclear, texts.receiptUnclearBody);
    case ReceiptState.paid:
  }
  final day = receipt.day ?? today;
  final entry = SharedReceipt(
    // The same payment has the same number in every app, and then counts once.
    id: receipt.reference == null
        ? const Uuid().v4()
        : const Uuid().v5(
            Namespace.url.value,
            'spendlight:receipt:${receipt.reference!.toUpperCase()}',
          ),
    amount: amount,
    note: name ?? '',
    isCardBill: receipt.isCardBill,
    // A clock that is wrong must not put it into a month to come.
    day: day.compareTo(today) > 0 ? today : day,
    at: now.toUtc().millisecondsSinceEpoch,
  );
  return (
    entry: entry,
    isOnlyIfWanted: receipt.isByCard,
    title: title,
    body: receipt.isByCard
        ? texts.receiptByCard
        : isLocked
        ? texts.receiptWaits
        : texts.receiptAdded,
  );
}

String? _nameOf(PaymentReceipt receipt, Texts texts) {
  if (receipt.isCardBill) {
    return [texts.categoryCardBill, ?receipt.payee].join(' ');
  }
  final name = receipt.purpose ?? receipt.payee;
  return name == null ? null : tidyName(name);
}

const _shortWords = {
  'SRI',
  'THE',
  'AND',
  'NEW',
  'OLD',
  'BIG',
  'ALL',
  'MR',
  'DR',
};

/// Many shops are written in capitals. Short words stay, as they may be letters
/// that stand for something: "SBI Life".
String tidyName(String name) => name.contains(RegExp('[a-z]'))
    ? name
    : name
          .split(' ')
          .map(
            (word) => word.length < 4 && !_shortWords.contains(word)
                ? word
                : word[0] + word.substring(1).toLowerCase(),
          )
          .join(' ');

/// Runs beside ReceiptService.kt while the app is closed. It opens no database.
Future<void> answerReceipt() async {
  WidgetsFlutterBinding.ensureInitialized();
  writePlainDigits();
  const channel = MethodChannel('spendlight/receipt');
  final asked = await channel.invokeMapMethod<String, Object?>('take');
  if (asked == null) return;
  final locale = appLocale(chosen: asked['language'] as String?, country: 'IN');
  final texts = lookupTexts(locale);
  final answer = answerFor(
    [...(asked['lines']! as List).whereType<String>()],
    texts: texts,
    locale: locale,
    now: DateTime.now(),
    isLocked: asked['isLocked']! as bool,
  );
  final entry = answer.entry;
  await channel.invokeMethod<void>('answer', {
    'id': entry?.id,
    'entry': entry == null ? null : jsonEncode(entry.toJson()),
    'isOnlyIfWanted': answer.isOnlyIfWanted,
    'title': answer.title,
    'body': answer.body,
    'added': asked['isLocked']! as bool
        ? texts.receiptWaits
        : texts.receiptAdded,
    // Where the app is open and has saved it at once.
    'saved': texts.receiptAdded,
    'known': texts.receiptKnown,
    'undo': texts.undo,
    'count': texts.receiptCount,
  });
}
