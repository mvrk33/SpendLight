import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/backup_store.dart';
import '../data/backup/safety_copy.dart';
import '../data/backup/sealed_box.dart';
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
