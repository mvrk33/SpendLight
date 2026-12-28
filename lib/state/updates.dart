import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_home.dart';
import '../data/stores/settings_store.dart';
import '../data/updates/installer.dart';
import '../data/updates/update_download.dart';
import '../data/updates/update_feed.dart';
import '../data/updates/update_http.dart';
import '../domain/about.dart';
import '../domain/updates.dart';
import 'cloud.dart';
import 'lock.dart';
import 'month_hints.dart';
import 'providers.dart';
import 'suggestions.dart';

/// Null where an app cannot install its own updates, such as on an iPhone.
final updateInstallerProvider = Provider<UpdateInstaller?>(
  (ref) => Platform.isAndroid ? const PlatformUpdateInstaller() : null,
);

/// Where the copy for checks looks instead of at GitHub.
final updatesFromProvider = Provider<String>(
  (ref) => const String.fromEnvironment('UPDATES_FROM'),
);

final runningVersionProvider = Provider<AppVersion>(
  (ref) => AppVersion.tryParse(appVersion)!,
);

/// Opens every connection for updates. Nothing else in here can.
final updateConnectionProvider = Provider<OpenConnection>(
  (ref) => openConnection,
);

final updateFeedProvider = Provider<UpdateFeed>(
  (ref) => UpdateFeed(UpdateHttp(ref.watch(updateConnectionProvider))),
);

final updateDownloadProvider = Provider<UpdateDownload>(
  (ref) => UpdateDownload(UpdateHttp(ref.watch(updateConnectionProvider))),
);

/// Whether the app may look for updates by itself. Null until the user has
/// answered.
final updatesWantedProvider = StreamProvider<bool?>(
  (ref) => ref.watch(settingsStoreProvider).watchUpdates(),
);

/// When the app last looked, and what the user does not want to hear about.
final updateMemoryProvider = StreamProvider<UpdateMemory>(
  (ref) => ref.watch(settingsStoreProvider).watchUpdateMemory(),
);

/// Where an update stands. It outlives a lock, so it holds only what everybody
/// can read at GitHub.
sealed class UpdatesState {
  const UpdatesState({this.release, this.isDownloaded = false});

  /// The newer version, if one is known.
  final UpdateRelease? release;

  /// The file is there already, such as after "Cancel" in Android's question or
  /// when the app was away as the download ended. Only installing is left.
  final bool isDownloaded;
}

/// This copy does not look for updates, or that is not known yet. Then no page
/// speaks of them.
final class UpdatesOff extends UpdatesState {
  const UpdatesOff();
}

/// Nothing newer is known.
final class UpdatesIdle extends UpdatesState {
  const UpdatesIdle({this.passedOver});

  /// There is a newer version, but no sound file of it for this phone.
  final AppVersion? passedOver;
}

final class UpdatesLooking extends UpdatesState {
  const UpdatesLooking({super.release, super.isDownloaded});
}

final class UpdatesFound extends UpdatesState {
  const UpdatesFound(UpdateRelease release, {super.isDownloaded})
    : super(release: release);

  @override
  UpdateRelease get release => super.release!;
}

final class UpdatesDownloading extends UpdatesState {
  const UpdatesDownloading(UpdateRelease release, {this.received = 0})
    : super(release: release);

  /// Bytes, of the size of the file.
  final int received;

  @override
  UpdateRelease get release => super.release!;

  /// From 0 to 1.
  double get part => received / release.file.size;
}

final class UpdatesChecking extends UpdatesState {
  const UpdatesChecking(UpdateRelease release) : super(release: release);
}

/// The user first has to allow this app to install others. Asked before the
/// download, because some versions of Android close the app when that changes.
final class UpdatesNeedPermission extends UpdatesState {
  const UpdatesNeedPermission(UpdateRelease release) : super(release: release);
}

/// Android asks the user, or is at work.
final class UpdatesInstalling extends UpdatesState {
  const UpdatesInstalling(UpdateRelease release) : super(release: release);
}

/// Something that the user had asked for did not work.
final class UpdatesFailed extends UpdatesState {
  const UpdatesFailed(this.problem, {super.release, super.isDownloaded});

  final UpdateProblem problem;
}

final updatesProvider = NotifierProvider<UpdatesNotifier, UpdatesState>(
  UpdatesNotifier.new,
);

/// Looks for updates and installs them. Nothing is asked of the internet before
/// the user has said yes or tapped "Check now".
class UpdatesNotifier extends Notifier<UpdatesState> {
  /// Android's question is still there, but nobody has answered it. The lock
  /// must not wait for that for ever.
  static const _longestQuestion = Duration(minutes: 10);

  UpdateSource? _source;
  late UpdatePhone _phone;

  /// Of what is going on now.
  Cancel? _cancel;

  /// The look that is going on, or the last one.
  Future<void>? _looking;

  /// Whether the user waits for the look that is going on.
  var _isAsked = false;
  var _isAllowing = false;

  /// The whole and right file, and the checksum it has.
  ({File file, String sha256})? _ready;

  UpdateInstaller get _installer => ref.read(updateInstallerProvider)!;

  UpdateDownload get _download => ref.read(updateDownloadProvider);

  DateTime get _now => ref.read(clockProvider)();

  /// Null while the app is locked.
  SettingsStore? get _settings =>
      ref.read(openResultProvider).value is DatabaseOpened
      ? ref.read(settingsStoreProvider)
      : null;

  @override
  UpdatesState build() {
    ref.onDispose(() => _cancel?.cancel());
    _begin(ref.watch(updateInstallerProvider)).ignore();
    return const UpdatesOff();
  }

  Future<void> _begin(UpdateInstaller? installer) async {
    if (installer == null) return;
    // Fails where the phone has no such part. Then there are no updates.
    final phone = await installer.info();
    if (!ref.mounted) return;
    // What an earlier start or the last update has left behind.
    await _download.clear(Directory(phone.folder));
    if (!ref.mounted) return;
    final source = UpdateSource.of(
      package: phone.package,
      installer: phone.installer,
      isForPlay: phone.isForPlay,
      given: ref.read(updatesFromProvider),
    );
    if (source == null) return;
    _source = source;
    _phone = phone;
    state = const UpdatesIdle();
    // Not watched: locking must not end a download.
    ref.listen(openResultProvider, (_, _) => _recall(), fireImmediately: true);
  }

  /// What was found before the app was started again.
  Future<void> _recall() async {
    // Right as the app is unlocked, what reads the settings still says that they
    // are closed.
    await Future<void>.value();
    if (!ref.mounted) return;
    try {
      final memory = await _settings?.updateMemory();
      if (memory == null || !ref.mounted || state is! UpdatesIdle) return;
      final known = _known(memory);
      // An answer that came while the app was locked is only in the state.
      if (known case UpdatesFound() || UpdatesIdle(passedOver: _?)) {
        state = known;
      }
    } on Object catch (_) {
      // The next look finds it again.
    }
  }

  /// What the last answer said, as far as it is still true for this version.
  UpdatesState _known(UpdateMemory memory) {
    if (memory.found case final found?) {
      if (_newest([found]).release case final release?) {
        return _resting(release);
      }
    }
    final passedOver = memory.passedOver;
    return passedOver != null && passedOver > ref.read(runningVersionProvider)
        ? UpdatesIdle(passedOver: passedOver)
        : const UpdatesIdle();
  }

  /// After a look that brought no answer, so the one before still counts.
  Future<UpdatesState> _asBefore(UpdateRelease? release) async {
    if (release != null) return _resting(release);
    try {
      final memory = await _settings?.updateMemory();
      if (memory != null && ref.mounted) return _known(memory);
    } on Object catch (_) {
      // Locked in between. It is read again when the app is opened.
    }
    return const UpdatesIdle();
  }

  NewestUpdate _newest(Object? releases) => newestUpdate(
    releases,
    running: ref.read(runningVersionProvider),
    abis: _phone.abis,
    source: _source!,
  );

  void _show(UpdatesState next) {
    if (ref.mounted) state = next;
  }

  UpdatesState _resting(UpdateRelease? release) => release == null
      ? const UpdatesIdle()
      : UpdatesFound(release, isDownloaded: _isReady(release));

  UpdatesFailed _failed(Object error, UpdateRelease? release) => UpdatesFailed(
    error is UpdateException ? error.problem : UpdateProblem.unexpected,
    release: release,
    isDownloaded: release != null && _isReady(release),
  );

  bool _isReady(UpdateRelease release) => _ready?.sha256 == release.file.sha256;

  /// The app may lock at any moment. What is not kept then is looked up again.
  Future<void> _remember(UpdateMemory Function(UpdateMemory) change) async {
    try {
      await _settings?.changeUpdateMemory(change);
    } on Object catch (_) {}
  }

  // Looking

  /// The answer to the question on the Month screen, or, without [isCard], the
  /// switch.
  Future<void> turn({required bool on, bool isCard = false}) async {
    if (isCard) _answered();
    await _settings?.setUpdates(on);
    if (on) {
      await lookIfDue();
    } else if (state is UpdatesLooking && !_isAsked) {
      _cancel?.cancel();
    }
  }

  /// Looks when the user wants that, the app is open and the last look was long
  /// enough ago. Says nothing when it fails.
  Future<void> lookIfDue() async {
    if (!_isResting) return;
    try {
      if (ref.read(needsSetupProvider).value ?? true) return;
      final settings = _settings;
      if (settings == null || await settings.updates() != true) return;
      if (!(await settings.updateMemory()).isLookDue(_now)) return;
    } on Object catch (_) {
      // The app was locked in between.
      return;
    }
    if (ref.mounted && _isResting) await (_looking = _look(isAsked: false));
  }

  /// "Check now". Also when the switch is off, because this is asking for it.
  Future<void> checkNow() async {
    // One that goes on already then also says how it went.
    if (state is UpdatesLooking) _isAsked = true;
    if (_isResting) await (_looking = _look(isAsked: true));
  }

  /// Nothing is going on, and nothing waits for the user.
  bool get _isResting =>
      state is UpdatesIdle || state is UpdatesFound || state is UpdatesFailed;

  Future<void> _look({required bool isAsked}) async {
    final before = state.release;
    final cancel = _cancel = Cancel();
    _isAsked = isAsked;
    state = UpdatesLooking(
      release: before,
      isDownloaded: before != null && _isReady(before),
    );
    // First, so that an app that is closed meanwhile does not ask at each start.
    await _remember((memory) => memory.trying(_now));
    if (!ref.mounted) return;
    try {
      final answer = await ref
          .read(updateFeedProvider)
          .read(_source!, cancel: cancel);
      if (!ref.mounted) return;
      final newest = _newest(answer);
      await _remember(
        (memory) => memory.looked(
          _now,
          newest,
          running: ref.read(runningVersionProvider),
        ),
      );
      _show(switch (newest) {
        (:final release?, passedOver: _) => _resting(release),
        (release: _, :final passedOver) => UpdatesIdle(passedOver: passedOver),
      });
    } on UpdateCancelled {
      _show(await _asBefore(before));
    } on Object catch (e) {
      final known = await _asBefore(before);
      // Read last, because the user may have asked in the meantime.
      _show(_isAsked ? _failed(e, before) : known);
    }
  }

  // What the card on the Month screen offers

  /// Nothing else appears where the card was, right under the thumb.
  void _answered() => ref.read(hasAnsweredProvider.notifier).set(true);

  /// "Not now", for a week.
  Future<void> notNow() async {
    final version = state.release?.version;
    if (version == null) return;
    _answered();
    await _remember((memory) => memory.notNow(version, _now));
  }

  /// "Skip this version". The page still offers it.
  Future<void> skip({bool isCard = false}) async {
    final version = state.release?.version;
    if (version == null) return;
    if (isCard) _answered();
    await _remember((memory) => memory.skipping(version));
  }

  /// The large card is open, so it does not come by itself any more.
  Future<void> offered() async {
    if (state.release?.version case final version?) {
      await _remember((memory) => memory.offering(version));
    }
  }

  /// The user knows now that this version has arrived.
  Future<void> welcomed() async {
    final running = ref.read(runningVersionProvider);
    await _remember((memory) => memory.welcoming(running));
  }

  // Installing

  /// Downloads the update, checks it and hands it to Android. Does only what is
  /// left to do.
  ///
  /// [isOnPage] says whether the page or the card about updates is what the user
  /// sees when the file is ready.
  /// Android's question would come up in the middle of anything else, and a yes
  /// ends the app with whatever was being typed.
  Future<void> update({bool Function() isOnPage = _always}) async {
    final release = state.release;
    if (release == null) return;
    if (state is UpdatesLooking) {
      // It can take more than a minute where the connection is bad, and nobody
      // has to wait for it.
      _cancel?.cancel();
      await _looking;
      // It may just have brought another version, which nobody has said yes to.
      if (!ref.mounted || state.release?.version != release.version) return;
    }
    if (_isResting) await _install(release, isOnPage);
  }

  static bool _always() => true;

  /// Stops the download.
  void cancel() {
    if (state is UpdatesDownloading) _cancel?.cancel();
  }

  /// Leaves the question whether this app may install others.
  void leavePermission() {
    if (state case UpdatesNeedPermission(:final release)) {
      state = _resting(release);
    }
  }

  /// Opens the settings of the phone, and goes on like [update] when the user has
  /// allowed it.
  Future<void> allow({bool Function() isOnPage = _always}) async {
    final now = state;
    if (now is! UpdatesNeedPermission || _isAllowing) return;
    _isAllowing = true;
    try {
      final isAllowed = await _duringSystemScreen(_installer.allow);
      if (!ref.mounted || state != now || !isAllowed) return;
    } on Object catch (e) {
      _show(_failed(e, now.release));
      return;
    } finally {
      _isAllowing = false;
    }
    await _install(now.release!, isOnPage);
  }

  Future<void> _install(UpdateRelease release, bool Function() isOnPage) async {
    final cancel = _cancel = Cancel();
    final sha256 = release.file.sha256;
    state = _isReady(release)
        ? UpdatesChecking(release)
        : UpdatesDownloading(release);
    try {
      if (!(await _installer.info()).canInstall) {
        _show(
          cancel.isCancelled
              ? _resting(release)
              : UpdatesNeedPermission(release),
        );
        return;
      }
      if (!ref.mounted) return;
      final file = await _fetch(release, cancel);
      _show(UpdatesChecking(release));
      if (await _installer.check(file.path) case final code?) {
        throw UpdateException(problemOfCode(code));
      }
      if (!ref.mounted) return;
      if (!_isInFront || !isOnPage()) {
        // Android shows its question only over an app that is on the screen. The
        // page then offers what is left to do.
        _show(_resting(release));
        return;
      }
      state = UpdatesInstalling(release);
      final code = await _duringSystemScreen(
        () => _installer
            .install(file.path, sha256: sha256)
            .timeout(_longestQuestion, onTimeout: () => _cancelledCode),
      );
      if (code != _cancelledCode) throw UpdateException(problemOfCode(code));
      _show(_resting(release));
    } on UpdateCancelled {
      _show(_resting(release));
    } on Object catch (e) {
      if (_failed(e, release).problem
          case UpdateProblem.wrongFile || UpdateProblem.incompatible) {
        await _forget();
      }
      _show(_failed(e, release));
    }
  }

  static const _cancelledCode = 'cancelled';

  Future<File> _fetch(UpdateRelease release, Cancel cancel) async {
    final sha256 = release.file.sha256;
    if (_ready case (:final file, sha256: final of)
        when of == sha256 && file.existsSync()) {
      return file;
    }
    _ready = null;
    var shown = 0;
    final file = await _download.fetch(
      release.file,
      source: _source!,
      folder: Directory(_phone.folder),
      cancel: cancel,
      onProgress: (received) {
        // The page is drawn again for each percent, not for each piece.
        final percent = received * 100 ~/ release.file.size;
        if (percent == shown) return;
        shown = percent;
        _show(UpdatesDownloading(release, received: received));
      },
    );
    _ready = (file: file, sha256: sha256);
    return file;
  }

  Future<void> _forget() async {
    _ready = null;
    if (ref.mounted) await _download.clear(Directory(_phone.folder));
  }

  Future<T> _duringSystemScreen<T>(Future<T> Function() action) =>
      ref.read(lockProvider.notifier).duringSystemScreen(action);

  bool get _isInFront =>
      _settings != null &&
      !const {
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
      }.contains(WidgetsBinding.instance.lifecycleState);
}

/// What the Month screen says about updates.
sealed class UpdateCard {
  const UpdateCard();

  /// Stays the same as long as it says the same.
  String get id;
}

/// "May Spendlight look for updates?" Asked once.
final class AskAboutUpdates extends UpdateCard {
  const AskAboutUpdates();

  @override
  String get id => 'ask';
}

/// There is a new version. The card opens the large one.
final class UpdateWaiting extends UpdateCard {
  const UpdateWaiting(this.release);

  final UpdateRelease release;

  @override
  String get id => 'version ${release.version}';
}

/// Null when there is nothing to say, or when anything about money is waiting.
final updateCardProvider = Provider.autoDispose<UpdateCard?>((ref) {
  final updates = ref.watch(updatesProvider);
  if (updates is UpdatesOff || ref.watch(isFirstStartProvider)) return null;
  final wanted = ref.watch(updatesWantedProvider);
  final memory = ref.watch(updateMemoryProvider).value;
  if (!wanted.hasValue || memory == null || wanted.value == false) return null;
  final release = updates.release;
  if (wanted.value == true &&
      (release == null ||
          !memory.mayOffer(release.version, ref.watch(clockProvider)()))) {
    return null;
  }
  if (!ref.watch(isMonthQuietProvider)) return null;
  return wanted.value == null
      ? const AskAboutUpdates()
      : UpdateWaiting(release!);
});

/// True once something was done since the app was opened: a touch, or whatever a
/// reminder, the widget or a shortcut opened it for. The large card then leaves
/// the user alone.
final hasBegunProvider = NotifierProvider<HasBegun, bool>(HasBegun.new);

class HasBegun extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(onHide: ref.invalidateSelf);
    ref.onDispose(listener.dispose);
    return false;
  }

  void set() => state = true;
}

/// Why the large card would come by itself.
enum UpdateGreeting {
  /// There is a new version. Once for each.
  offer,

  /// The new version has arrived. Once, and only when it is known what is new.
  welcome,
}

/// Null when the large card has nothing to say by itself, or when a question
/// about money waits. A suggestion does not hold it back, or many would never
/// see it.
final updateGreetingProvider = Provider.autoDispose<UpdateGreeting?>((ref) {
  if (ref.watch(hasBegunProvider)) return null;
  final updates = ref.watch(updatesProvider);
  if (updates is UpdatesOff || ref.watch(isFirstStartProvider)) return null;
  final memory = ref.watch(updateMemoryProvider).value;
  if (memory == null || !ref.watch(hasNoMoneyQuestionProvider)) return null;
  // It contacts nobody, so it needs no answer about looking for updates.
  if (memory.mayWelcome(ref.watch(runningVersionProvider))) {
    return UpdateGreeting.welcome;
  }
  // Not in the middle of an update that goes on already.
  if (updates is! UpdatesFound || memory.offered == updates.release.version) {
    return null;
  }
  return (ref.watch(updatesWantedProvider).value ?? false) &&
          memory.mayOffer(updates.release.version, ref.watch(clockProvider)())
      ? UpdateGreeting.offer
      : null;
});

/// Whether to offer a backup before an update. Only when the Google backup is on
/// and has not been certain for a week: nobody knows about files that were saved.
final offersBackupFirstProvider = Provider.autoDispose<bool>((ref) {
  final cloud = ref.watch(cloudProvider).value;
  final state = cloud?.state;
  if (cloud == null || state == null || !cloud.isOn) return false;
  final last = state.checkedAt ?? state.lastAt;
  return last == null ||
      ref.watch(clockProvider)().difference(last) >= const Duration(days: 7);
});
