import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/backup_store.dart';
import '../data/backup/safety_copy.dart';
import '../data/backup/sealed_box.dart';
import '../data/backup/snapshot.dart';

import '../data/files/csv_store.dart';
import '../data/files/file_exchange.dart';
import 'providers.dart';

final fileExchangeProvider = Provider<FileExchange>(
  (ref) => const PlatformFileExchange(),
);

final backupStoreProvider = Provider(
  (ref) => BackupStore(ref.watch(databaseProvider)),
);

final csvStoreProvider = Provider(
  (ref) => CsvStore(ref.watch(databaseProvider)),
);

/// How slow turning a password into a key is. Only tests make it quicker.
final passwordCostProvider = Provider((ref) => PasswordCost.standard);

final safetyFolderProvider = FutureProvider<Directory>(
  (ref) async => (await ref.watch(databaseHomeProvider.future)).directory,
);

final safetyCopyProvider = FutureProvider<SafetyCopies>(
  (ref) async => SafetyCopies(
    await ref.watch(safetyFolderProvider.future),
    ref.watch(keyVaultProvider),
  ),
);

/// The ways back to before a restore, latest first.
final safetyListProvider =
    FutureProvider.autoDispose<List<({String id, DateTime madeAt})>>(
      (ref) async => (await ref.watch(safetyCopyProvider.future)).list(),
    );

/// Replaces everything on the phone with [found]. What was there before is kept
/// first, so that it can be undone. During the first setup there is nothing yet,
/// and [hasData] is false.
///
/// Takes the container, because the page that asked may be gone before it ends.
Future<void> restore(
  ProviderContainer container,
  Snapshot found, {
  required bool hasData,
}) async {
  final store = container.read(backupStoreProvider);
  final settings = container.read(settingsStoreProvider);
  final copies = hasData
      ? await container.read(safetyCopyProvider.future)
      : null;
  String? id;
  Snapshot? before;
  try {
    await store.replaceWith(
      found,
      keep: copies == null
          ? null
          : (snapshot) async {
              id = await copies.save(before = snapshot);
            },
    );
  } on Object {
    if (id case final id?) await _dropUnused(store, copies!, id, before!);
    rethrow;
  }
  await settings.markSetUp();
  container.invalidate(safetyListProvider);
}

/// Without a restore there is nothing to undo. The copy stays when it is not
/// certain that nothing was replaced, such as after the app locked in between.
Future<void> _dropUnused(
  BackupStore store,
  SafetyCopies copies,
  String id,
  Snapshot before,
) async {
  try {
    final now = await store.read();
    if (await now.fingerprint() == await before.fingerprint()) {
      await copies.delete(id);
    }
  } on Object catch (_) {
    // One copy too many does no harm.
  }
}
