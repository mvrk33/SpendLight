import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'db/app_database.dart';
import 'db/database_home.dart';
import 'security/key_vault.dart';
import 'stores/settings_store.dart';

final keyVaultProvider = Provider<KeyVault>((ref) => const PlatformKeyVault());

final databaseHomeProvider = FutureProvider<DatabaseHome>((ref) async {
  final support = await getApplicationSupportDirectory();
  return DatabaseHome(
    Directory(p.join(support.path, 'data')),
    ref.watch(keyVaultProvider),
  );
});

/// The open database, or the reason it could not be opened.
final openResultProvider =
    AsyncNotifierProvider<OpenResultNotifier, OpenResult>(
      OpenResultNotifier.new,
    );

class OpenResultNotifier extends AsyncNotifier<OpenResult> {
  @override
  Future<OpenResult> build() async {
    final home = await ref.watch(databaseHomeProvider.future);
    return _keep(await home.open());
  }

  /// Sets unreadable data aside. Only after the user has confirmed it.
  Future<void> startFresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final home = await ref.read(databaseHomeProvider.future);
      return _keep(await home.startFresh());
    });
  }

  OpenResult _keep(OpenResult result) {
    if (result is DatabaseOpened) ref.onDispose(result.database.close);
    return result;
  }
}

/// Only used by screens that are shown once the database is open.
final databaseProvider = Provider<AppDatabase>((ref) {
  final result = ref.watch(openResultProvider).value;
  if (result is DatabaseOpened) return result.database;
  throw StateError('The database is not open');
});

final settingsStoreProvider = Provider(
  (ref) => SettingsStore(ref.watch(databaseProvider)),
);

final themeChoiceProvider = StreamProvider<ThemeChoice>(
  (ref) => ref.watch(settingsStoreProvider).watchTheme(),
);
