import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/stores/member_store.dart';
import '../domain/family.dart';
import '../domain/note_key.dart';
import '../domain/spending_history.dart';
import 'providers.dart';

final memberStoreProvider = Provider(
  (ref) => MemberStore(ref.watch(databaseProvider)),
);

/// The people in the family, in the order they were added. Without any the app
/// never asks whom something is for.
final membersProvider = StreamProvider<List<MemberRow>>(
  (ref) => ref.watch(memberStoreProvider).watchAll(),
);

/// The same, as their faces show them.
final facesProvider = Provider<List<Face>>(
  (ref) => [
    for (final one in ref.watch(membersProvider).value ?? const <MemberRow>[])
      (id: one.id, name: one.name, colour: one.colour),
  ],
);

/// Whether the page about spending shows for whom, and not what for.
final spendingForWhomProvider = NotifierProvider<SpendingForWhom, bool>(
  SpendingForWhom.new,
);

class SpendingForWhom extends Notifier<bool> {
  @override
  bool build() => false;

  // A setter would read like a value of its own.
  // ignore: use_setters_to_change_properties
  void show({required bool isWhom}) => state = isWhom;
}

/// Whom something with this [note] is for: whoever is named in it, or whom the
/// same was for before.
String? memberFor(String note, List<Face> family, SpendingHistory? history) {
  if (family.isEmpty) return null;
  final named = memberNamed(note, [
    for (final one in family) (id: one.id, name: one.name),
  ]);
  final key = noteKey(note);
  if (named != null || key.isEmpty || history == null) return named;
  final id = memberBefore(history.withKey(key).map((e) => e.memberId));
  return family.any((one) => one.id == id) ? id : null;
}
