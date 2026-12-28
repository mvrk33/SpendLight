import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/loan_store.dart';
import 'providers.dart';

final loanStoreProvider = Provider(
  (ref) => LoanStore(ref.watch(databaseProvider)),
);

/// Every loan, those that are paid off last.
final loansProvider = StreamProvider.autoDispose<List<LoanView>>(
  (ref) => ref.watch(loanStoreProvider).watch(),
);
