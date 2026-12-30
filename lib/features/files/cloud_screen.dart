import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/cloud/cloud_api.dart';
import '../../data/backup/cloud/cloud_backup.dart';
import '../../data/backup/sealed_box.dart';
import '../../data/backup/snapshot.dart';
import '../../domain/cloud_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/dates.dart';
import '../../ui/fact_row.dart';
import '../../ui/google_button.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_page.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import 'backup_path.dart';
import 'cloud_pin_pages.dart';
import '../../ui/confirm.dart';
import 'found_backup.dart';
import '../../ui/page_start.dart';
import 'password_field.dart';
import '../../ui/balanced_text.dart';

/// Turns the cloud backup on, shows how it is doing, and gets data back from it.
/// During the first setup it is only a way to get data back.
class CloudScreen extends ConsumerStatefulWidget {
  const CloudScreen({
    this.signsInAtOnce = false,
    this.isFirst = false,
    super.key,
  });

  /// Whether it follows the first questions. The app itself comes next then, as
  /// soon as there is a backup.
  final bool isFirst;

  /// Whether it was opened by a button that says so already. The page then only
  /// explains it behind the question of Google, and stays when that is
  /// cancelled.
  final bool signsInAtOnce;

  @override
  ConsumerState<CloudScreen> createState() => _CloudScreenState();
}

class _CloudScreenState extends ConsumerState<CloudScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _scroll = ScrollController();
  var _isBusy = false;

  /// Looking something up can take long on a bad connection, and leaving then
  /// does no harm.
  var _canLeave = true;
  String? _problem;
  var _mustSignIn = false;

  /// Closes the page after the first backup.
  var _isDone = false;

  /// Whether nothing has changed since the latest backup.
  var _hasEverything = false;

  /// How the backup of this account opens. Null until Google has said.
  CloudWay? _way;

  /// Whether the database can guard a PIN.
  var _offersPin = false;

  /// What was chosen for a new backup, and whether its password is next.
  var _chosen = CloudOpens.pin;
  var _wantsPassword = false;
  List<CloudCopy>? _copies;

  CloudNotifier get _cloud => ref.read(cloudProvider.notifier);
  bool get _isSetup => ref.read(needsSetupProvider).value ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void dispose() {
    _password.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _begin() async {
    if (!mounted) return;
    final CloudView view;
    try {
      view = await ref.read(cloudProvider.future);
    } on Object {
      return;
    }
    if (!mounted) return;
    if (view.state == null) {
      // Once for this page, which lives as long as it is open.
      if (widget.signsInAtOnce) await _signIn();
      return;
    }
    await _run(() async {
      if (view.check == PinCheck.waiting) {
        try {
          await _cloud.settle();
        } on Object {
          // What became of the new PIN is said on the page.
        }
      }
      if (!(ref.read(cloudProvider).value?.hasKey ?? false)) {
        return _askGoogle();
      }
      await _loadCopies();
      await _cloud.watch();
    });
  }

  Future<void> _askGoogle() async => _follow(await _cloud.way());

  Future<void> _follow(CloudWay way) async {
    _offersPin =
        way.opens == CloudOpens.nothing &&
        !_isSetup &&
        await _cloud.offersPin();
    _way = way;
  }

  Future<void> _loadCopies() async {
    final cloud = _cloud;
    _copies = await cloud.copies();
    final hasEverything = await cloud.hasEverything();
    if (mounted) _hasEverything = hasEverything;
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool canLeave = true,
  }) async {
    if (_isBusy || !mounted) return;
    final texts = Texts.of(context);
    final stage = _stage;
    setState(() {
      _isBusy = true;
      _canLeave = canLeave;
      _problem = null;
      _mustSignIn = false;
    });
    try {
      await action();
    } on CloudException catch (e) {
      _problem = cloudProblemText(texts, e.problem);
      _mustSignIn = e.problem == CloudProblem.signInAgain;
    } on NewerBackupException {
      _problem = texts.restoreNewer;
    } on Object {
      _problem = texts.cloudFailed;
    }
    if (mounted) {
      setState(() {
        _isBusy = false;
        _canLeave = true;
      });
      if (_isDone) {
        // Once the page may be left again.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.maybePop(context);
        });
        return;
      }
      if (_stage != stage || (_problem != null && !_hasForm)) {
        showStart(context, _scroll);
      }
    }
  }

  /// What the page is about at the moment. Its content differs with each.
  Object get _stage {
    final view = ref.read(cloudProvider).value;
    return (view?.state == null, view?.isOn, _way?.opens, _wantsPassword);
  }

  /// Then the page says right above the button what went wrong.
  bool get _hasForm => switch (ref.read(cloudProvider).value) {
    CloudView(state: != null, hasKey: false) => switch (_way?.opens) {
      CloudOpens.password || CloudOpens.pin => true,
      CloudOpens.nothing => !_isSetup && !_asksHow,
      _ => false,
    },
    _ => false,
  };

  /// Whether a new backup waits for the choice between a PIN and a password.
  bool get _asksHow =>
      _way?.opens == CloudOpens.nothing && _offersPin && !_wantsPassword;

  Future<void> _signIn({bool andSave = false}) => _run(() async {
    final texts = Texts.of(context);
    final way = await _cloud.signIn();
    if (way == null) {
      _problem = texts.cloudNobody;
      return;
    }
    await _follow(way);
    if (!(ref.read(cloudProvider).value?.isOn ?? false)) return;
    if (andSave) await _cloud.save();
    await _loadCopies();
  }, canLeave: false);

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      final isFirst = await _cloud.create(_password.text);
      _password.clear();
      await _begun(isFirst: isFirst);
    }, canLeave: false);
  }

  Future<void> _begun({required bool isFirst}) async {
    // Another phone was quicker, and its PIN or password counts.
    if (!isFirst) return _askGoogle();
    await _cloud.save();
    if (widget.isFirst && mounted) {
      _tell(Texts.of(context).cloudBegun);
      _isDone = true;
      return;
    }
    await _loadCopies();
  }

  /// Goes on with the way to open a new backup that was chosen.
  Future<void> _continue() async {
    if (_chosen == CloudOpens.password) {
      setState(() {
        _wantsPassword = true;
        _problem = null;
      });
      showStart(context, _scroll);
      return;
    }
    final pin = await ChooseBackupPin.ask(context);
    if (pin == null) return;
    await _run(
      () async => _begun(isFirst: await _cloud.createPin(pin)),
      canLeave: false,
    );
  }

  Future<PinAnswer?> _enterPin(String pin) async {
    PinAnswer? answer;
    await _run(() async {
      try {
        answer = await _cloud.unlockWithPin(pin);
      } on CloudException catch (e) {
        // It can open in another way by now.
        if (e.problem == CloudProblem.changedElsewhere) await _askGoogle();
        rethrow;
      }
      if (answer is RightPin) await _opened();
    }, canLeave: false);
    return answer;
  }

  /// After the PIN or password was right.
  Future<void> _opened() async {
    await _loadCopies();
    // Nothing there to decide about, so this phone's data can go.
    if (_copies!.isEmpty && !_isSetup) {
      await _cloud.save();
      await _loadCopies();
    }
  }

  Future<void> _forgotPin() async {
    final end = await Navigator.push<ForgottenEnd>(
      context,
      MaterialPageRoute(builder: (_) => ForgottenPinPage(reset: _way!.reset)),
    );
    if (!mounted) return;
    switch (end) {
      case ForgottenEnd.open:
        await _run(_opened);
      case ForgottenEnd.delete:
        await _delete(Texts.of(context).cloudDeleteBody);
      case null:
        await _run(_askGoogle);
    }
  }

  Future<void> _unlock() => _run(() async {
    final texts = Texts.of(context);
    try {
      await _cloud.unlock(_password.text);
    } on CannotOpenException {
      _problem = texts.cloudWrong;
      return;
    }
    _password.clear();
    await _opened();
  }, canLeave: false);

  Future<void> _save({bool isConfirmed = false}) => _run(() async {
    // It goes on when the page is left.
    await _cloud.save(isConfirmed: isConfirmed);
    if (mounted && ref.read(cloudProvider).value?.problem == null) {
      await _loadCopies();
    }
  });

  Future<void> _open(CloudCopy copy) => _run(() async {
    final texts = Texts.of(context);
    final navigator = Navigator.of(context);
    final cloud = _cloud;
    final store = ref.read(backupStoreProvider);
    final seen = _copies!;
    final Snapshot found;
    try {
      found = await cloud.open(copy);
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.changedElsewhere || !mounted) rethrow;
      await _loadCopies();
      _problem = texts.cloudCopyGone;
      return;
    } on CannotOpenException {
      _problem = texts.cloudCopyDamaged;
      return;
    } on NotABackupException {
      _problem = texts.cloudCopyDamaged;
      return;
    }
    if (!mounted) return;
    final here = await store.read();
    if (!mounted) return;
    // Not waited for: this page is ready again as soon as the other is open.
    navigator
        .push(
          MaterialPageRoute<void>(
            builder: (context) => FoundBackup(
              found: found,
              here: here,
              title: texts.cloud,
              from: AppIcon.cloud,
              onRestored: () => cloud.restored(copy, seen),
            ),
          ),
        )
        .then((_) {
          // A restore changes what is said about the latest backup.
          if (mounted && !_isSetup) _run(_loadCopies);
        })
        .ignore();
  });

  void _tell(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _turnOff() async {
    final texts = Texts.of(context);
    if (!await confirm(context, texts.cloudTurnOff, texts.cloudTurnOffBody)) {
      return;
    }
    await _run(_cloud.turnOff);
  }

  Future<void> _delete(String body) async {
    final texts = Texts.of(context);
    if (!await confirm(context, texts.cloudDelete, body, isDangerous: true)) {
      return;
    }
    await _run(() async {
      if (!await _cloud.deleteEverything()) {
        _problem = texts.cloudNobody;
        return;
      }
      _forget();
      if (mounted) _tell(texts.cloudDeleted);
    }, canLeave: false);
  }

  Future<void> _startAgain() => _run(() async {
    await _cloud.startAgain();
    _forget();
    await _askGoogle();
  }, canLeave: false);

  Future<void> _useAnother() => _run(() async {
    await _cloud.leave();
    // It belongs to the account that was left.
    _password.clear();
    _forget();
  }, canLeave: false);

  void _forget() {
    _way = null;
    _copies = null;
    _wantsPassword = false;
    _chosen = CloudOpens.pin;
  }

  /// Asks who is there, before the way into the backup changes.
  Future<bool> _isOwner() async =>
      !(ref.read(lockProvider).value?.hasLock ?? false) ||
      (await context.push<bool>('/confirm') ?? false);

  Future<void> _changePin() async {
    if (await _isOwner() && mounted) await _askPin();
  }

  Future<void> _askPin() async {
    final texts = Texts.of(context);
    final pin = await ChooseBackupPin.ask(context);
    if (pin == null || !mounted) return;
    await _run(() async {
      await setOrRepair(context, _cloud, () => _cloud.setPin(pin), pin: pin);
      if (mounted && ref.read(cloudProvider).value?.check == PinCheck.good) {
        _tell(texts.cloudPinChanged);
      }
    }, canLeave: false);
  }

  /// Between a PIN and a password.
  Future<void> _changeWay() async {
    if (!await _isOwner() || !mounted) return;
    final hasPin = ref.read(cloudProvider).value?.state?.guard.hasPin ?? false;
    if (!hasPin) {
      final texts = Texts.of(context);
      var isOffered = false;
      await _run(() async {
        isOffered = await _cloud.offersPin();
        if (!isOffered) _problem = texts.cloudOnlyPassword;
      });
      if (!isOffered || !mounted) return;
    }
    final way = await Navigator.push<CloudOpens>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ChangeWayPage(now: hasPin ? CloudOpens.pin : CloudOpens.password),
      ),
    );
    if (!mounted) return;
    if (way == CloudOpens.pin) await _askPin();
    if (way == CloudOpens.password) await _changePassword();
  }

  Future<void> _stopWish() async {
    final texts = Texts.of(context);
    if (!await _isOwner() || !mounted) return;
    await _run(() async {
      await _cloud.stopWish();
      if (mounted) _tell(texts.cloudWishStopped);
    });
  }

  Future<void> _changePassword() async {
    final texts = Texts.of(context);
    final isChanged = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const _ChangePasswordPage()),
    );
    if ((isChanged ?? false) && mounted) _tell(texts.cloudChanged);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final cloud = ref.watch(cloudProvider);
    final view = cloud.value;
    final isWorking =
        _isBusy ||
        (view?.isSaving ?? false) ||
        (cloud.isLoading && view == null);
    if (view case CloudView(:final state?, hasKey: false)
        when _way?.opens == CloudOpens.pin) {
      return PopScope(
        canPop: !_isBusy || _canLeave,
        child: BackupPinPage(
          digits: _way!.digits,
          email: state.session.email,
          hasAsked: const {
            PinResetState.waiting,
            PinResetState.stopped,
            PinResetState.replaced,
            PinResetState.over,
          }.contains(_way!.reset.state),
          problem: _problem,
          isBusy: isWorking,
          onEntered: _enterPin,
          onForgot: _forgotPin,
          onAnother: _useAnother,
          onSignIn: _mustSignIn ? _signIn : null,
        ),
      );
    }
    if (_quiet(view, isWorking: isWorking) case final page?) return page;
    final (hero, content) = switch (view) {
      null => (
        PageStart(
          picture: const BackupPath(),
          text: cloud.hasError ? texts.cloudFailed : null,
        ),
        const <Widget>[],
      ),
      CloudView(state: null) => _intro(),
      CloudView(:final state?, hasKey: false) => _passwordPart(state),
      _ when _isSetup => _choice(view, isWorking: isWorking),
      _ => _home(view, isWorking: isWorking),
    };
    // Back from the password to the choice.
    final canGoBack = _wantsPassword && !(view?.isOn ?? false);
    return PopScope(
      canPop: !canGoBack && (!_isBusy || _canLeave),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !canGoBack || _isBusy) return;
        setState(() {
          _wantsPassword = false;
          _problem = null;
        });
      },
      child: Form(
        key: _form,
        child: HeroPage(
          title: texts.cloud,
          note: view?.state?.session.email,
          actions: [if (isWorking) const WorkingSign()],
          controller: _scroll,
          space: 24,
          hero: hero,
          footer: view != null && view.state == null
              ? SizedBox(
                  width: double.infinity,
                  child: GoogleButton(
                    onPressed: _isBusy ? null : _signIn,
                    text: texts.cloudSignIn,
                  ),
                )
              : null,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: content,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A whole page in the middle of the screen for what has only a few words to
  /// say. Null for all else.
  Widget? _quiet(CloudView? view, {required bool isWorking}) {
    final texts = Texts.of(context);
    final state = view?.state;
    if (view == null || state == null) return null;
    final way = _way?.opens;
    final isNothing = view.hasKey
        ? _isSetup && (_copies?.isEmpty ?? false) && view.problem == null
        : way == CloudOpens.nothing && _isSetup;
    final isUnknown = !view.hasKey && way == null;
    if (!isNothing && !isUnknown) return null;
    if (_mustSignIn && view.hasKey) return null;
    return PopScope(
      canPop: !_isBusy || _canLeave,
      child: LampPage(
        bar: LampBar(
          onBack: () => Navigator.maybePop(context),
          backLabel: texts.back,
          action: isWorking ? const WorkingSign() : null,
        ),
        picture: AppIcon.cloud,
        title: isNothing
            ? texts.cloudNoneTitle
            : _problem == null
            ? texts.cloudLooking
            : texts.cloud,
        text: _problem ?? (isNothing ? texts.cloudNone : null),
        footer: Column(
          children: [
            if (isNothing && !view.hasKey)
              MainButton(
                texts.setupStart,
                // The backup begins as soon as the first questions are done.
                onPressed: isWorking
                    ? null
                    : () => Navigator.pop(context, true),
              )
            else if (isUnknown && !isWorking) ...[
              MainButton(texts.tryAgain, onPressed: () => _run(_askGoogle)),
              LinkButton(texts.cloudSignInAgain, onPressed: _signIn),
            ],
            LampWords(state.session.email),
            LinkButton(
              texts.cloudOtherAccount,
              isQuiet: true,
              onPressed: isWorking ? null : _useAnother,
            ),
          ],
        ),
      ),
    );
  }

  /// Every stage has the start of the page and what comes below it.
  (Widget, List<Widget>) _intro() {
    final texts = Texts.of(context);
    final seen = FactRow(
      AppIcon.eye,
      title: texts.cloudIntroSeenTitle,
      texts.cloudIntroSeen,
    );
    return (
      PageStart(
        picture: BackupPath(
          from: _isSetup ? AppIcon.cloud : AppIcon.phone,
          to: _isSetup ? AppIcon.phone : AppIcon.cloud,
        ),
        problem: _problem,
        text: _isSetup ? texts.cloudIntroRestore : texts.cloudIntro,
      ),
      [
        const SizedBox(height: 18),
        GroupedList(
          children: _isSetup
              ? [seen]
              : [
                  FactRow(
                    AppIcon.lock,
                    title: texts.cloudIntroLockTitle,
                    texts.cloudIntroLock,
                  ),
                  FactRow(
                    AppIcon.pencil,
                    title: texts.cloudIntroLostTitle,
                    texts.cloudIntroLost,
                  ),
                  seen,
                ],
        ),
      ],
    );
  }

  (Widget, List<Widget>) _passwordPart(CloudState state) {
    final texts = Texts.of(context);
    final picture = BackupPath(
      from: _isSetup ? AppIcon.cloud : AppIcon.phone,
      to: _isSetup ? AppIcon.phone : AppIcon.cloud,
      state: _isBusy && _way != null ? PathState.moving : PathState.off,
    );
    final another = LinkButton(
      texts.cloudOtherAccount,
      onPressed: _isBusy ? null : _useAnother,
    );
    Widget centred(List<Widget> links) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(children: links),
    );
    return switch (_way?.opens) {
      null => (
        PageStart(
          picture: picture,
          problem: _problem,
          children: [
            if (!_isBusy) ...[
              const SizedBox(height: 16),
              MainButton(texts.tryAgain, onPressed: () => _run(_askGoogle)),
            ],
          ],
        ),
        [
          if (!_isBusy)
            centred([
              LinkButton(texts.cloudSignInAgain, onPressed: _signIn),
              another,
            ]),
        ],
      ),
      CloudOpens.newer || CloudOpens.pin => (
        PageStart(picture: picture, problem: texts.restoreNewer),
        [
          centred([another]),
        ],
      ),
      CloudOpens.nothing when _isSetup => (
        PageStart(picture: picture, problem: _problem, text: texts.cloudNone),
        [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
            child: MainButton(
              texts.setupStart,
              // The backup begins as soon as the first questions are done.
              onPressed: () => Navigator.pop(context, true),
            ),
          ),
          centred([another]),
        ],
      ),
      CloudOpens.nothing when _asksHow => (
        WayStart(problem: _problem),
        [
          const SizedBox(height: 18),
          WaysToOpen(
            chosen: _chosen,
            onChosen: _isBusy ? null : (way) => setState(() => _chosen = way),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: MainButton(
              _isBusy ? texts.encrypting : texts.cloudUnlock,
              onPressed: _isBusy ? null : _continue,
            ),
          ),
          centred([another]),
        ],
      ),
      CloudOpens.nothing => (
        PageStart(
          picture: picture,
          title: texts.cloudChoose,
          text: texts.cloudChooseBody,
        ),
        [
          PasswordCard(
            key: const ValueKey('new'),
            problem: _problem,
            button: MainButton(
              _isBusy ? texts.encrypting : texts.cloudStart,
              onPressed: _isBusy ? null : _create,
            ),
            child: NewPasswordFields(
              controller: _password,
              label: texts.cloudPassword,
              onSubmitted: _create,
            ),
          ),
          centred([another]),
        ],
      ),
      CloudOpens.password => (
        PageStart(
          picture: picture,
          title: texts.cloudEnter,
          text: texts.cloudEnterBody,
        ),
        [
          PasswordCard(
            key: const ValueKey('known'),
            problem: _problem,
            button: MainButton(
              _isBusy ? texts.opening : texts.cloudUnlock,
              onPressed: _isBusy ? null : _unlock,
            ),
            child: PasswordField(
              controller: _password,
              label: texts.cloudPassword,
              onSubmitted: _unlock,
            ),
          ),
          centred([
            another,
            LinkButton(
              texts.cloudForgot,
              isQuiet: true,
              onPressed: _isBusy
                  ? null
                  : () => _delete(
                      '${texts.cloudForgotBody}\n\n${texts.cloudDeleteBody}',
                    ),
            ),
          ]),
        ],
      ),
    };
  }

  /// During the first setup, where it is only about getting data back.
  (Widget, List<Widget>) _choice(CloudView view, {required bool isWorking}) {
    final texts = Texts.of(context);
    return (
      PageStart(
        picture: BackupPath(
          from: AppIcon.cloud,
          to: AppIcon.phone,
          state: isWorking ? PathState.moving : PathState.off,
        ),
        problem: _problem,
        text: switch (_copies) {
          null => null,
          [] => texts.cloudCopiesNone,
          _ => texts.cloudCopiesBody,
        },
        children: [
          if (_mustSignIn || view.problem == CloudProblem.signInAgain) ...[
            const SizedBox(height: 14),
            MainButton(
              texts.cloudSignInAgain,
              onPressed: isWorking ? null : _signIn,
            ),
          ],
        ],
      ),
      [
        const SizedBox(height: 18),
        ?_copyList(isWorking: isWorking),
        if (_copies?.isEmpty ?? false)
          Center(
            child: LinkButton(
              texts.cloudOtherAccount,
              onPressed: isWorking ? null : _useAnother,
            ),
          ),
      ],
    );
  }

  (Widget, List<Widget>) _home(CloudView view, {required bool isWorking}) {
    final texts = Texts.of(context);
    final state = view.state!;
    final isGone = state.pause == CloudPause.deleted;
    final copyList = _copyList(isWorking: isWorking);
    // Only signing in brings them, and that button stands at the top.
    final isSignedOut =
        _copies == null &&
        (_mustSignIn || view.problem == CloudProblem.signInAgain);
    return (
      _status(view, isWorking: isWorking),
      [
        if (!isGone)
          for (final notice in _notices(view, isWorking: isWorking))
            Padding(padding: const EdgeInsets.only(top: 14), child: notice),
        if (!isGone) ...[
          if (!isSignedOut)
            ExplainedSection(
              title: texts.cloudCopies,
              text: switch (_copies) {
                null => null,
                [] => texts.cloudCopiesNone,
                _ => texts.cloudCopiesBody,
              },
              child:
                  copyList ??
                  (_copies == null && state.lastId != null
                      ? const _CopiesToCome()
                      : const SizedBox.shrink()),
            ),
          ExplainedSection(
            title: texts.cloudEvery,
            text: texts.cloudEveryBody,
            child: Padding(
              padding: cardMargin,
              child: Wrap(
                spacing: 8,
                runSpacing: hasLargeText(context) ? 8 : 0,
                children: [
                  for (final (every, name) in [
                    (CloudEvery.day, texts.cloudEveryDay),
                    (CloudEvery.week, texts.cloudEveryWeek),
                    (CloudEvery.never, texts.cloudEveryNever),
                  ])
                    ChoiceChip(
                      label: ChipLabel(name),
                      selected: state.every == every,
                      // It would push the others aside.
                      showCheckmark: false,
                      onSelected: isWorking
                          ? null
                          : (_) => _run(() => _cloud.setEvery(every)),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            if (!isGone) ...[
              SettingRow(
                icon: AppIcon.pencil,
                title: state.guard.hasPin ? texts.changePin : texts.cloudChange,
                onTap: isWorking
                    ? null
                    : state.guard.hasPin
                    ? _changePin
                    : _changePassword,
              ),
              SettingRow(
                icon: AppIcon.lock,
                title: texts.cloudHowRow,
                details: state.guard.hasPin
                    ? texts.cloudNewPin
                    : texts.cloudPassword,
                onTap: isWorking ? null : _changeWay,
              ),
            ],
            SettingRow(
              icon: AppIcon.cloudOff,
              title: texts.cloudTurnOff,
              onTap: isWorking ? null : _turnOff,
            ),
          ],
        ),
        const SizedBox(height: 6),
        // Apart from the others, so that nobody meets it by accident.
        Center(
          child: LinkButton(
            texts.cloudDelete,
            color: isWorking ? null : Palette.of(context).over,
            onPressed: isWorking ? null : () => _delete(texts.cloudDeleteBody),
          ),
        ),
      ],
    );
  }

  /// What others did about the way into the backup, and what became of a new PIN.
  List<Widget> _notices(CloudView view, {required bool isWorking}) {
    final texts = Texts.of(context);
    final CloudGuard(:wishAt, :other, :tries) = view.state!.guard;
    String moment(DateTime at) =>
        momentName(context, at.toLocal(), ref.watch(todayProvider));
    Widget button(
      String text,
      Future<void> Function() onPressed, {
      bool isMain = true,
    }) => MainButton(
      text,
      kind: isMain ? MainButtonKind.primary : MainButtonKind.outline,
      onPressed: isWorking ? null : onPressed,
    );
    return [
      if (wishAt != null)
        NoticeCard(
          icon: AppIcon.bell,
          title: texts.cloudWish,
          body: [
            texts.cloudWishBody(
              moment(wishAt),
              moment(wishAt.add(pinResetWait)),
            ),
          ],
          children: [button(texts.cloudWishStop, _stopWish)],
        ),
      if (other != null)
        NoticeCard(
          icon: AppIcon.key,
          title: texts.cloudOther,
          body: [texts.cloudOtherBody],
          children: [
            button(texts.cloudOtherYes, () => _run(_cloud.acceptOther)),
            button(texts.cloudOtherNo, _changeWay, isMain: false),
          ],
        ),
      ...switch (view.check) {
        PinCheck.good => const [],
        PinCheck.waiting => [
          NoticeCard(
            icon: AppIcon.lock,
            title: texts.cloudUnchecked,
            body: [texts.cloudUncheckedBody],
            children: [
              button(
                texts.cloudCheckNow,
                () => _run(_cloud.settle),
                isMain: false,
              ),
            ],
          ),
        ],
        PinCheck.undone => [
          NoticeCard(
            icon: AppIcon.info,
            body: [texts.cloudPinUndone],
            children: [
              button(texts.done, () => _run(_cloud.forgetCheck), isMain: false),
            ],
          ),
        ],
        PinCheck.failed => [
          NoticeCard(
            icon: AppIcon.forbidden,
            body: [texts.cloudPinFailed],
            children: [button(texts.cloudChoosePin, _changeWay)],
          ),
        ],
      },
      if (tries > 0)
        NoticeCard(
          icon: AppIcon.numbers,
          title: texts.cloudTries(tries),
          body: [texts.cloudTriesBody],
          children: [
            if (tries >= pinTriesADay)
              button(texts.changePin, _changePin, isMain: wishAt == null),
          ],
        ),
    ];
  }

  /// Null while there is nothing to show.
  Widget? _copyList({required bool isWorking}) {
    final texts = Texts.of(context);
    final copies = _copies;
    if (copies == null) {
      return isWorking
          ? null
          : Center(
              child: PillButton(
                texts.tryAgain,
                onPressed: () => _run(_loadCopies),
              ),
            );
    }
    if (copies.isEmpty) return null;
    return GroupedList(
      children: [
        for (final copy in copies)
          ListRow(
            leading: const IconTile(AppIcon.history, tint: MoneyTint.need),
            title: momentName(context, copy.madeAt, ref.watch(todayProvider)),
            details: texts.restoreHereSummary(copy.months, copy.entries),
            trailing: const RowArrow(),
            onTap: isWorking ? null : () => _open(copy),
          ),
      ],
    );
  }

  /// How the backup is doing, and the one thing to do about it.
  Widget _status(CloudView view, {required bool isWorking}) {
    final texts = Texts.of(context);
    final state = view.state!;
    final lastAt = state.lastAt;
    final mustSignIn = _mustSignIn || view.problem == CloudProblem.signInAgain;
    final isUpToDate = _hasEverything && state.pause == null;
    // The words below say it better when the last one is no longer there, or when
    // there are only those of another phone.
    final hasMoment =
        view.isSaving ||
        (state.pause != CloudPause.deleted &&
            (lastAt != null || state.pause == null));
    final problem =
        _problem ??
        switch (view.problem) {
          final problem? => cloudProblemText(texts, problem),
          null => null,
        };

    Widget explained(String text) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Balanced(child: Text(text, textAlign: TextAlign.center)),
    );
    Widget button(
      String text,
      VoidCallback onPressed, [
      MainButtonKind kind = MainButtonKind.primary,
    ]) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: MainButton(
        text,
        kind: kind,
        onPressed: isWorking ? null : onPressed,
      ),
    );

    return PageStart(
      picture: BackupPath(
        state: isWorking
            ? PathState.moving
            : state.pause != null || problem != null
            ? PathState.stuck
            : lastAt == null
            ? PathState.off
            : PathState.done,
      ),
      children: [
        if (hasMoment)
          Semantics(
            liveRegion: true,
            child: view.isSaving
                ? _Moment(title: texts.cloudSaving)
                : lastAt == null
                ? _Moment(title: texts.cloudNever)
                : _Moment(
                    label: texts.cloudLastTitle,
                    title: momentName(
                      context,
                      lastAt,
                      ref.watch(todayProvider),
                    ),
                    text: isUpToDate ? texts.cloudUnchanged : null,
                  ),
          ),
        if (problem != null) ...[
          const SizedBox(height: 14),
          CentredProblem(problem),
        ],
        if (mustSignIn)
          button(
            texts.cloudSignInAgain,
            () => _signIn(andSave: state.pause == null),
          ),
        ...switch (state.pause) {
          null when mustSignIn => const <Widget>[],
          null => [
            button(
              texts.cloudNow,
              _save,
              // It can be done, but nothing waits for it.
              isUpToDate && problem == null
                  ? MainButtonKind.outline
                  : MainButtonKind.primary,
            ),
          ],
          CloudPause.shrunk => [
            explained(texts.cloudShrunk),
            button(
              texts.cloudShrunkGo,
              () => _save(isConfirmed: true),
              MainButtonKind.outline,
            ),
          ],
          CloudPause.otherPhone => [
            explained(
              state.lastId == null
                  ? texts.cloudHasOlder
                  : texts.cloudOtherPhone,
            ),
            button(
              texts.cloudOtherPhoneGo,
              () => _save(isConfirmed: true),
              MainButtonKind.outline,
            ),
          ],
          CloudPause.deleted => [
            explained(texts.cloudGone),
            button(texts.cloudGoneGo, _startAgain),
          ],
        },
      ],
    );
  }
}

/// When it was, large, with a line above and below it.
class _Moment extends StatelessWidget {
  const _Moment({required this.title, this.label, this.text});

  final String title;
  final String? label;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Column(
        children: [
          if (label case final label?) Text(label, style: styles.label),
          Text(title, textAlign: TextAlign.center, style: styles.pageTitle),
          if (text case final text?) ...[
            const SizedBox(height: 3),
            Balanced(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: styles.bodySoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Holds the place of the list of backups until Google has answered.
class _CopiesToCome extends StatelessWidget {
  const _CopiesToCome();

  @override
  Widget build(BuildContext context) {
    final color = Palette.of(context).line;
    Widget bar(double width, double height, double radius) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: SizedBox(width: width, height: height),
    );
    return ExcludeSemantics(
      child: GroupedList(
        children: [
          for (final width in [150.0, 126.0])
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(13, 10, 17, 9),
              child: Row(
                spacing: 12,
                children: [
                  bar(40, 40, 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 7,
                    children: [bar(width, 11, 6), bar(100, 9, 5)],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChangePasswordPage extends ConsumerStatefulWidget {
  const _ChangePasswordPage();

  @override
  ConsumerState<_ChangePasswordPage> createState() =>
      _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<_ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  var _isBusy = false;
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    final texts = Texts.of(context);
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      final cloud = ref.read(cloudProvider.notifier);
      final password = _password.text;
      await setOrRepair(
        context,
        cloud,
        () => cloud.changePassword(password),
        password: password,
      );
      if (mounted) Navigator.pop(context, true);
      return;
    } on CloudException catch (e) {
      _problem = cloudProblemText(texts, e.problem);
    } on Object {
      _problem = texts.cloudFailed;
    }
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PopScope(
      canPop: !_isBusy,
      child: Form(
        key: _form,
        child: HeroPage(
          title: texts.cloudPassword,
          actions: [if (_isBusy) const WorkingSign()],
          space: 24,
          hero: PageStart(
            picture: BackupPath(
              state: _isBusy ? PathState.moving : PathState.off,
            ),
            text: texts.cloudChooseBody,
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  GroupedList(
                    children: [
                      FactRow(AppIcon.history, texts.cloudChangeOpens),
                      FactRow(AppIcon.eye, texts.cloudChangeKnown),
                    ],
                  ),
                  PasswordCard(
                    problem: _problem,
                    button: MainButton(
                      _isBusy ? texts.encrypting : texts.cloudChange,
                      onPressed: _isBusy ? null : _change,
                    ),
                    child: NewPasswordFields(
                      controller: _password,
                      label: texts.cloudNewPassword,
                      onSubmitted: _change,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
