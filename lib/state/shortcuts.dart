import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'loans.dart';
import 'occasions.dart';

/// Where "Loans" leads: to the only one, or else to where all of them are.
final loansPathProvider = Provider.autoDispose<String>(
  (ref) => switch (ref.watch(loansProvider).value ?? const []) {
    [] => '/loans/new',
    [final loan] => '/loans/item/${loan.loan.id}',
    // The bills have a list of them.
    _ => '/bills',
  },
);

/// Where "Events" leads.
final eventsPathProvider = Provider.autoDispose<String>((ref) {
  final open = [
    for (final event in ref.watch(occasionsProvider).value ?? const [])
      if (!event.isDone) event,
  ];
  return switch (open) {
    [] => '/occasions/new',
    [final event] => '/occasions/item/${event.id}',
    // The plan has a list of them.
    _ => '/plan',
  };
});
