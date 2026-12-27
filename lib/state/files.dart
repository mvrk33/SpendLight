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

final safetyCopyProvider = FutureProvider<SafetyCopy>(
  (ref) async => SafetyCopy(
    await ref.watch(safetyFolderProvider.future),
    ref.watch(keyVaultProvider),
  ),
);

/// When the data from before the last restore was kept, if it still is.
final safetyCopyDateProvider = FutureProvider.autoDispose<DateTime?>(
  (ref) async => (await ref.watch(safetyCopyProvider.future)).madeAt(),
);
