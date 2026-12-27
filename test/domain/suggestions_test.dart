import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/spending_history.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/usual_expenses.dart';

final today = Day(2027, 4, 12);

void main() {
  group('the card on the Month screen', () {
    /// Everything has something to ask, unless [has] says otherwise.
    String? first({
      Set<SuggestionKind> has = const {
        SuggestionKind.yearly,
        SuggestionKind.monthly,
        SuggestionKind.bills,
      },
      SuggestionChoices choices = const SuggestionChoices(),
      bool isCurrentMonth = true,
      bool needsSetup = false,
      bool hasOtherRow = false,
      bool hasAnsweredBill = false,
    }) => firstSuggestion(
      {for (final kind in has) kind: () => kind.name},
      choices: choices,
      today: today,
      isCurrentMonth: isCurrentMonth,
      needsSetup: needsSetup,
      hasOtherRow: hasOtherRow,
      hasAnsweredBill: hasAnsweredBill,
    );
    const others = {SuggestionKind.monthly, SuggestionKind.yearly};
    const yearly = {SuggestionKind.yearly};

    test('asks one thing, the most important first', () {
      expect(first(), 'bills');
      expect(first(has: others), 'monthly');
      expect(first(has: yearly), 'yearly');
      expect(first(has: const {}), isNull);
    });

    test('looks no further than it has to', () {
      final asked = <SuggestionKind>[];
      final found = firstSuggestion(
        {
          for (final kind in cardKinds)
            kind: () {
              asked.add(kind);
              return kind == SuggestionKind.monthly ? kind.name : null;
            },
        },
        choices: const SuggestionChoices(),
        today: today,
        isCurrentMonth: true,
        needsSetup: false,
        hasOtherRow: false,
        hasAnsweredBill: false,
      );
      expect(found, 'monthly');
      expect(asked, [SuggestionKind.bills, SuggestionKind.monthly]);
    });

    test('is empty before the set up and for other months', () {
      expect(first(needsSetup: true), isNull);
      expect(first(isCurrentMonth: false), isNull);
    });

    test('only a bill counted twice stands beside another row', () {
      expect(first(hasOtherRow: true), 'bills');
      expect(first(has: others, hasOtherRow: true), isNull);
    });

    test('waits a day after an answer, but not with a wrong number', () {
      final answered = const SuggestionChoices().answered(today);
      expect(first(has: others, choices: answered), isNull);
      expect(first(choices: answered), 'bills');
      final yesterday = answered.answered(today.addDays(-1));
      expect(first(has: others, choices: yesterday), 'monthly');
      expect(first(has: others, choices: answered.answered(null)), 'monthly');
    });

    test('says nothing right after an answer about a bill', () {
      expect(first(hasAnsweredBill: true), isNull);
      expect(first(has: others, hasAnsweredBill: true), isNull);
    });

    test('leaves out what was turned off', () {
      var choices = const SuggestionChoices();
      for (final next in ['monthly', 'yearly', null]) {
        final now = first(choices: choices)!;
        choices = choices.turned(SuggestionKind.values.byName(now), on: false);
        expect(first(choices: choices), next);
      }
    });
  });

  test('a hidden usual expense makes room for the next one', () {
    final history = SpendingHistory([
      for (var ago = 1; ago <= 5; ago++)
        for (final note in ['A', 'B', 'C', 'D', 'E'])
          PastExpense(
            id: '$note$ago',
            monthId: '2027-04',
            day: today.addDays(-ago),
            amount: 100,
            note: note,
            categoryId: 'food',
          ),
    ], coversFrom: Day(2027, 1, 1));
    List<String> labels(bool Function(String key)? isHidden) => [
      for (final usual in usualExpenses(
        history,
        today: today,
        day: today,
        minute: 600,
        offered: const {'food'},
        isHidden: isHidden,
      ))
        usual.label,
    ];
    expect(labels(null), ['A', 'B', 'C', 'D']);
    expect(labels((key) => key == 'n:b'), ['A', 'C', 'D', 'E']);
  });
}
