import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/backup/cloud/cloud_api.dart';
import '../data/backup/cloud/cloud_backup.dart';
import '../data/backup/cloud/cloud_config.dart';
import '../data/backup/cloud/google_account.dart';
import '../data/backup/snapshot.dart';
import '../data/db/database_home.dart';
import '../domain/cloud_rules.dart';
import 'files.dart';
import 'lock.dart';
import 'providers.dart';

/// Null when this build has no cloud backup.
final cloudConfigProvider = Provider<CloudConfig?>(
  (ref) => CloudConfig.fromBuild(),
);

final googleAccountProvider = Provider<GoogleAccount?>((ref) {
  final config = ref.watch(cloudConfigProvider);
  return config == null ? null : PlatformGoogleAccount(config);
});

final cloudBackupProvider = Provider<CloudBackup?>((ref) {
  final config = ref.watch(cloudConfigProvider);
  if (config == null) return null;
  final backup = CloudBackup(
    config,
    ref.watch(keyVaultProvider),
    cost: ref.watch(passwordCostProvider),
  );
  ref.onDispose(backup.close);
  return backup;
});

final class CloudView {
  const CloudView({
    this.state,
    this.hasKey = false,
    this.isSaving = false,
    this.isLost = false,
    this.problem,
  });

  /// Null when nobody is signed in.
  final CloudState? state;

  /// Whether the backup password was given on this phone.
  final bool hasKey;
  final bool isSaving;

  /// The phone can no longer read its own sign-in.
  final bool isLost;

  /// What went wrong with the latest backup.
  final CloudProblem? problem;

  bool get isOn => state != null && hasKey;

  /// No backup is being made although the user believes so.
  bool get needsUser {
    final state = this.state;
    if (state == null) return isLost;
    if (!hasKey) return state.startedAt != null;
    return state.pause != null ||
        const {
          CloudProblem.signInAgain,
          CloudProblem.tooLarge,
          CloudProblem.refused,
        }.contains(problem) ||
        isBackupLate(
          state.every,
          last: state.checkedAt ?? state.lastAt ?? state.startedAt,
          now: DateTime.now(),
          hasFailed: problem != null,
        );
  }
}

final cloudProvider = AsyncNotifierProvider<CloudNotifier, CloudView>(
  CloudNotifier.new,
);

/// The cloud backup of this phone. Everything that talks to the cloud goes
/// through here, one after the other.
class CloudNotifier extends AsyncNotifier<CloudView> {
  static const _pauseAfterTry = Duration(hours: 1);

  Future<void> _latest = Future.value();
  DateTime? _triedAt;
  CloudProblem? _problem;

  CloudBackup get _backup => ref.read(cloudBackupProvider)!;

  @override
  Future<CloudView> build() async {
    final backup = ref.watch(cloudBackupProvider);
    if (backup == null) return const CloudView();
    // Erasing everything also takes the sign-in with it. Not watched: building
    // this again would lose sight of a backup that is still going on.
    ref.listen(openResultProvider, (_, _) => unawaited(_alone((_) async {})));
    return _look(backup);
  }

  Future<CloudView> _look(CloudBackup backup, {bool isSaving = false}) async {
    final state = await backup.state();
    if (state == null) {
      _problem = null;
      _triedAt = null;
    }
    return CloudView(
      state: state,
      hasKey: state != null && await backup.hasKey(),
      isSaving: isSaving,
      isLost: state == null && await backup.isLost(),
      problem: _problem,
    );
  }

  Future<T> _alone<T>(Future<T> Function(CloudBackup backup) action) {
    final backup = _backup;
    final result = _latest.then((_) async {
      try {
        return await action(backup);
      } finally {
        if (ref.mounted) {
          state = await AsyncValue.guard(() => _look(backup));
        }
      }
    });
    _latest = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<String?> _choose() => ref
      .read(lockProvider.notifier)
      .duringSystemScreen(ref.read(googleAccountProvider)!.choose);

  /// Says whether a password was chosen for this account before. Null when
  /// nobody signed in.
  Future<bool?> signIn() async {
    final token = await _choose();
    if (token == null) return null;
    return _alone((backup) async {
      final hasPassword = await backup.signIn(token);
      _problem = null;
      return hasPassword;
    });
  }

  Future<bool> hasPassword() => _alone((backup) => backup.hasPassword());

  /// False when another phone chose a password in the meantime.
  Future<bool> create(String password) =>
      _alone((backup) => backup.create(password));

  /// Opens the backups of this account with their password. When there are
  /// some, the user first decides what to do with them.
  Future<void> unlock(String password) => _alone((backup) async {
    await backup.unlock(password);
    final latest = (await backup.list()).firstOrNull;
    if (latest != null && latest.id != (await backup.state())!.lastId) {
      await backup.wait(CloudPause.otherPhone);
    }
  });

  Future<void> changePassword(String password) =>
      _alone((backup) => backup.changePassword(password));

  Future<void> setEvery(CloudEvery every) => _alone(
    (backup) async =>
        backup.keepState((await backup.state())!.change(every: every)),
  );

  Future<List<CloudCopy>> copies() => _alone((backup) => backup.list());

  /// Whether the latest backup has everything that is on this phone now.
  Future<bool> hasEverything() async {
    final print = state.value?.state?.lastPrint;
    if (print == null) return false;
    return await (await ref.read(backupStoreProvider).read()).fingerprint() ==
        print;
  }

  /// Downloads a backup and makes sure that all of it can be restored.
  Future<Snapshot> open(CloudCopy copy) => _alone((backup) async {
    final found = await backup.load(copy);
    await ref.read(backupStoreProvider).check(found);
    return found;
  });

  /// Backups go on after [copy], one of [seen], was restored.
  Future<void> restored(CloudCopy copy, List<CloudCopy> seen) {
    final canUndo = !(ref.read(needsSetupProvider).value ?? false);
    final reading = _readNow();
    return _alone((backup) async {
      final here = await reading;
      await backup.goOnFrom(
        copy,
        seen: seen,
        print: await here.fingerprint(),
        count: here.size,
        canUndo: canUndo,
      );
    });
  }

  /// Read at once, because the app can lock while its turn has not come. When it
  /// fails, whoever waits for it is told.
  Future<Snapshot> _readNow() => ref.read(backupStoreProvider).read()..ignore();

  /// The restore of [restoredAt] was undone, whether it came from here or from a
  /// file. Kept at once, because the app can be closed while a backup is still
  /// going on, and once more after that, because a backup answers the question
  /// that this may ask.
  Future<void> undone(DateTime restoredAt) async {
    final backup = ref.read(cloudBackupProvider);
    if (backup == null) return;
    final count = (await _readNow()).size;
    final mustAsk = await backup.goBack(count: count, restoredAt: restoredAt);
    _alone(
      (backup) =>
          backup.goBack(count: count, restoredAt: restoredAt, mustAsk: mustAsk),
    ).ignore();
  }

  /// Backs up now. What went wrong is in [CloudView.problem], and a question to
  /// the user in the state's pause.
  Future<void> save({bool isConfirmed = false}) =>
      _save(isConfirmed: isConfirmed);

  /// Backs up if it is time to and something has changed.
  Future<void> saveIfDue() async {
    if (ref.read(cloudBackupProvider) == null) return;
    final view = await future;
    final state = view.state;
    final now = DateTime.now();
    final triedAt = _triedAt;
    if (state == null ||
        !view.hasKey ||
        state.pause != null ||
        !isBackupDue(state.every, last: state.checkedAt, now: now) ||
        (triedAt != null && now.difference(triedAt).abs() < _pauseAfterTry)) {
      return;
    }
    await _save(onlyIfChanged: true);
  }

  Future<void> _save({bool isConfirmed = false, bool onlyIfChanged = false}) =>
      _alone((backup) async {
        // The app can lock or be erased while this waited.
        if (ref.read(openResultProvider).value is! DatabaseOpened) return;
        _triedAt = DateTime.now();
        state = AsyncData(await _look(backup, isSaving: true));
        try {
          await backup.save(
            await ref.read(backupStoreProvider).read(),
            isConfirmed: isConfirmed,
            onlyIfChanged: onlyIfChanged,
          );
          _problem = null;
        } on CloudPausedException {
          // The state says so.
          _problem = null;
        } on CloudException catch (e) {
          _problem = e.problem;
        } on Object {
          if (ref.read(openResultProvider).value is DatabaseOpened) {
            _problem = CloudProblem.temporary;
          } else {
            // The app locked in between. That is not a failure.
            _triedAt = null;
          }
        }
      });

  /// Leaves a backup behind that was deleted or replaced on another phone.
  Future<void> startAgain() => _alone((backup) => backup.forgetKey());

  /// What is in the cloud stays.
  Future<void> turnOff() => _alone((backup) async {
    await backup.turnOff();
    await ref.read(googleAccountProvider)!.forget();
  });

  /// Signs out of an account that has no backup of this phone.
  Future<void> leave() => _alone((backup) async {
    await backup.leave();
    await ref.read(googleAccountProvider)!.forget();
  });

  /// Deletes everything in the cloud. False when nobody signed in, which Google
  /// wants to have happened just before.
  Future<bool> deleteEverything() async {
    final token = await _choose();
    if (token == null) return false;
    return _alone((backup) async {
      await backup.signIn(token, onlySame: true);

      await backup.deleteEverything();
      await ref.read(googleAccountProvider)!.forget();
      return true;
    });
  }
}
