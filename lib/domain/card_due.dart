/// What a credit card asks for in one month, without what is counted already: a
/// purchase that was logged, or an EMI that is a bill of its own.
library;

import 'dart:math';

final class CardDue {
  const CardDue({
    required this.due,
    required this.counted,
    this.parts = const {},
  });

  /// All that the bank asks for.
  final int due;

  /// How much of it is counted already.
  final int counted;

  /// The IDs of the expenses and bills that [counted] is made of.
  final Set<String> parts;

  /// What this bill adds.
  int get rest => max(due - counted, 0);

  /// What a payment of [paid] adds. All that is counted lies in it.
  int restOf(int paid) => max(paid - counted, 0);

  /// By the ID of the bill. What is damaged is left out.
  static Map<String, CardDue> allFrom(Object? stored) => {
    if (stored is Map)
      for (final MapEntry(:key, :value) in stored.entries)
        if ((key, value)
            case (
              final String id,
              {
                'due': final int due,
                'counted': final int counted,
                'parts': final List<Object?> parts,
              },
            )
            when due >= 0 && counted >= 0)
          id: CardDue(
            due: due,
            counted: counted,
            parts: parts.whereType<String>().toSet(),
          ),
  };

  Map<String, Object?> toStored() => {
    'due': due,
    'counted': counted,
    'parts': [...parts],
  };
}

/// What tells one card from another in its name, such as the bank.
Set<String> cardWords(String name) => {
  for (final word in name.toLowerCase().split(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
  ))
    if (word.length > 1 && !_usual.contains(word)) word,
};

const _usual = {
  'card', 'cards', 'credit', 'bill', 'bank', 'payment', 'the', 'my', //
};
