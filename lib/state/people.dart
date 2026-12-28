import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/debt_store.dart';
import '../domain/debts.dart';
import 'providers.dart';

final debtStoreProvider = Provider(
  (ref) => DebtStore(ref.watch(databaseProvider)),
);

/// Everybody the user lent to or borrowed from, the latest first.
final peopleProvider = StreamProvider.autoDispose<List<PersonView>>(
  (ref) => ref.watch(debtStoreProvider).watch(),
);

/// Null within once the person is gone.
final personProvider = StreamProvider.autoDispose.family<PersonData?, String>(
  (ref, id) => ref.watch(debtStoreProvider).watchPerson(id),
);

/// What is open with everybody. Null while loading.
final debtTotalsProvider = Provider.autoDispose<DebtTotals?>((ref) {
  final people = ref.watch(peopleProvider).value;
  return people == null
      ? null
      : DebtTotals.of([for (final person in people) person.balance]);
});

/// Names to offer, those of the latest people first.
final knownNamesProvider = Provider.autoDispose<List<String>>(
  (ref) => [
    for (final view in ref.watch(peopleProvider).value ?? const <PersonView>[])
      view.person.name,
  ],
);
