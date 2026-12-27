import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/cloud/cloud_api.dart';
import '../../data/backup/cloud/cloud_backup.dart';
import '../../data/backup/sealed_box.dart';
import '../../data/backup/snapshot.dart';
import '../../domain/cloud_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/files.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/fact_row.dart';
import '../../ui/google_button.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import 'backup_path.dart';
import 'confirm.dart';
import 'found_backup.dart';
import 'page_parts.dart';
import 'password_field.dart';

String cloudProblemText(Texts texts, CloudProblem problem) => switch (problem) {
  CloudProblem.offline => texts.cloudOffline,
  CloudProblem.signInAgain => texts.cloudAsksAgain,
  CloudProblem.busy => texts.cloudBusy,
  CloudProblem.changedElsewhere => texts.cloudChangedElsewhere,
  CloudProblem.refused => texts.cloudRefused,
  CloudProblem.temporary => texts.cloudTemporary,
  CloudProblem.tooLarge => texts.cloudTooLarge,
  CloudProblem.otherAccount => texts.cloudWrongAccount,
  CloudProblem.noSignIn => texts.cloudNoSignIn,
  CloudProblem.unsurePassword => texts.cloudUnsurePassword,
};

/// Turns the cloud backup on, shows how it is doing, and gets data back from it.
/// During the first setup it is only a way to get data back.
class CloudScreen extends ConsumerStatefulWidget {
  const CloudScreen({super.key});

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

  /// Whether nothing has changed since the latest backup.
  var _hasEverything = false;

  /// Whether this account has a password already. Null until Google has said.
  bool? _hasPassword;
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
    if (!mounted || view.state == null) return;
    await _run(() => view.hasKey ? _loadCopies() : _askGoogle());
  }

  Future<void> _askGoogle() async => _hasPassword = await _cloud.hasPassword();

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
      if (_stage != stage || (_problem != null && !_hasForm)) _showStart();
    }
  }

  /// What the page is about at the moment. Its content differs with each.
  Object get _stage {
    final view = ref.read(cloudProvider).value;
    return (view?.state == null, view?.isOn, _hasPassword);
  }

  /// Then the page says right above the button what went wrong.
  bool get _hasForm => switch (ref.read(cloudProvider).value) {
    CloudView(state: != null, hasKey: false) =>
      (_hasPassword ?? false) || (_hasPassword == false && !_isSetup),
    _ => false,
  };

  /// The page says at its start how things are, and buttons further down would
  /// otherwise seem to do nothing.
  void _showStart() {
    if (!_scroll.hasClients || _scroll.offset <= 0) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _signIn({bool andSave = false}) => _run(() async {
    final texts = Texts.of(context);
    final hasPassword = await _cloud.signIn();
    if (hasPassword == null) {
      _problem = texts.cloudNobody;
      return;
    }
    _hasPassword = hasPassword;
    if (!(ref.read(cloudProvider).value?.isOn ?? false)) return;
    if (andSave) await _cloud.save();
    await _loadCopies();
  }, canLeave: false);

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    await _run(() async {
      final isFirst = await _cloud.create(_password.text);
      _password.clear();
      _hasPassword = true;
      if (!isFirst) return;
      await _cloud.save();
      await _loadCopies();
    }, canLeave: false);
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
    await _loadCopies();
    // Nothing there to decide about, so this phone's data can go.
    if (_copies!.isEmpty && !_isSetup) {
      await _cloud.save();
      await _loadCopies();
    }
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
      _hasPassword = null;
      _copies = null;
      if (mounted) _tell(texts.cloudDeleted);
    }, canLeave: false);
  }

  Future<void> _startAgain() => _run(() async {
    await _cloud.startAgain();
    _copies = null;
    _hasPassword = null;
    await _askGoogle();
  }, canLeave: false);

  Future<void> _useAnother() => _run(() async {
    await _cloud.leave();
    _hasPassword = null;
    _copies = null;
  }, canLeave: false);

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
    return PopScope(
      canPop: !_isBusy || _canLeave,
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
        text: _isSetup ? texts.cloudIntroRestore : texts.cloudIntro,
        children: _problemPart(_problem),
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
      state: _isBusy && _hasPassword != null ? PathState.moving : PathState.off,
    );
    final another = LinkButton(
      texts.cloudOtherAccount,
      onPressed: _isBusy ? null : _useAnother,
    );
    Widget centred(List<Widget> links) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(children: links),
    );
    return switch (_hasPassword) {
      null => (
        PageStart(
          picture: picture,
          children: [
            ..._problemPart(_problem),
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
      false when _isSetup => (
        PageStart(
          picture: picture,
          text: texts.cloudNone,
          children: _problemPart(_problem),
        ),
        [
          centred([another]),
        ],
      ),
      false => (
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
      true => (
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
        text: switch (_copies) {
          null => null,
          [] => texts.cloudCopiesNone,
          _ => texts.cloudCopiesBody,
        },
        children: [
          ..._problemPart(_problem),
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
    return (
      _status(view, isWorking: isWorking),
      [
        if (!isGone) ...[
          ExplainedSection(
            title: texts.cloudCopies,
            text: switch (_copies) {
              null => null,
              [] => texts.cloudCopiesNone,
              _ => texts.cloudCopiesBody,
            },
            child: copyList ?? const SizedBox.shrink(),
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
                      label: Text(name),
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
            if (!isGone)
              SettingRow(
                icon: AppIcon.lock,
                title: texts.cloudChange,
                onTap: isWorking ? null : _changePassword,
              ),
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
            title: momentName(context, copy.madeAt),
            details: texts.restoreHereSummary(copy.months, copy.entries),
            trailing: const RowArrow(),
            onTap: isWorking ? null : () => _open(copy),
          ),
      ],
    );
  }

  List<Widget> _problemPart(String? problem) => [
    if (problem != null) ...[const SizedBox(height: 14), _Problem(problem)],
  ];

  /// How the backup is doing, and the one thing to do about it.
  Widget _status(CloudView view, {required bool isWorking}) {
    final texts = Texts.of(context);
    final state = view.state!;
    final lastAt = state.lastAt;
    final mustSignIn = _mustSignIn || view.problem == CloudProblem.signInAgain;
    final problem =
        _problem ??
        switch (view.problem) {
          final problem? => cloudProblemText(texts, problem),
          null => null,
        };

    Widget explained(String text) => Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Text(text, textAlign: TextAlign.center),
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
        Semantics(
          liveRegion: true,
          child: view.isSaving
              ? _Moment(title: texts.cloudSaving)
              : lastAt == null
              ? _Moment(title: texts.cloudNever)
              : _Moment(
                  label: texts.cloudLastTitle,
                  title: momentName(context, lastAt),
                  text: _hasEverything && state.pause == null
                      ? texts.cloudUnchanged
                      : null,
                ),
        ),
        ..._problemPart(problem),
        if (mustSignIn)
          button(
            texts.cloudSignInAgain,
            () => _signIn(andSave: state.pause == null),
          ),
        ...switch (state.pause) {
          null when mustSignIn => const <Widget>[],
          null => [button(texts.cloudNow, _save)],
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
            Text(text, textAlign: TextAlign.center, style: styles.bodySoft),
          ],
        ],
      ),
    );
  }
}

/// What went wrong, in the middle of the start of the page.
class _Problem extends StatelessWidget {
  const _Problem(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyles.of(context).body
          .copyWith(color: Palette.of(context).over),
    ),
  );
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
      await ref.read(cloudProvider.notifier).changePassword(_password.text);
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
          title: texts.cloudChange,
          actions: [if (_isBusy) const WorkingSign()],
          space: 24,
          hero: PageStart(
            picture: BackupPath(
              state: _isBusy ? PathState.moving : PathState.off,
            ),
            text: '${texts.cloudChangeBody} ${texts.cloudChooseBody}',
          ),
          slivers: [
            SliverToBoxAdapter(
              child: PasswordCard(
                problem: _problem,
                button: MainButton(
                  _isBusy ? texts.encrypting : texts.cloudChange,
                  onPressed: _isBusy ? null : _change,
                ),
                child: NewPasswordFields(
                  controller: _password,
                  label: texts.cloudPassword,
                  onSubmitted: _change,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
