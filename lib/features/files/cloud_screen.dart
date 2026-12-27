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
import '../../ui/page_width.dart';
import '../../ui/problem_text.dart';
import '../../ui/dates.dart';
import '../../ui/google_button.dart';
import '../../ui/palette.dart';
import 'found_backup.dart';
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
            builder: (context) => PageWidth(
              child: Scaffold(
                appBar: AppBar(title: Text(texts.cloud)),
                body: FoundBackup(
                  found: found,
                  here: here,
                  onRestored: () => cloud.restored(copy, seen),
                ),
              ),
            ),
          ),
        )
        .then((_) {
          // A restore changes what is said about the latest backup.
          if (mounted && !_isSetup) _run(_loadCopies);
        })
        .ignore();
  });

  Future<bool> _confirm(String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(body)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(Texts.of(context).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(title),
            ),
          ],
        ),
      ) ??
      false;

  void _tell(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _turnOff() async {
    final texts = Texts.of(context);
    if (!await _confirm(texts.cloudTurnOff, texts.cloudTurnOffBody)) return;
    await _run(_cloud.turnOff);
  }

  Future<void> _delete(String body) async {
    final texts = Texts.of(context);
    if (!await _confirm(texts.cloudDelete, body)) return;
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
      MaterialPageRoute(
        builder: (context) => const PageWidth(child: _ChangePasswordPage()),
      ),
    );
    if ((isChanged ?? false) && mounted) _tell(texts.cloudChanged);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final cloud = ref.watch(cloudProvider);
    final view = cloud.value;
    final isWorking = _isBusy || (view?.isSaving ?? false);
    return PopScope(
      canPop: !_isBusy || _canLeave,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.cloud)),
        body: Form(
          key: _form,
          child: Column(
            children: [
              // Above the list, or it would be out of sight for buttons at the
              // end. Always the same height, so that nothing jumps.
              SizedBox(
                height: 4,
                child: isWorking || (cloud.isLoading && view == null)
                    ? const LinearProgressIndicator()
                    : null,
              ),
              if (_problem case final problem?)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: ProblemText(problem),
                    ),
                  ),
                ),
              Expanded(
                flex: 3,
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    if (view == null)
                      if (cloud.hasError)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ProblemText(texts.cloudFailed),
                        )
                      else
                        const SizedBox.shrink()
                    else if (view.isOn)
                      ..._home(view)
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: view.state == null
                              ? _intro()
                              : _passwordPart(view.state!),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _text(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
  );

  List<Widget> _intro() {
    final texts = Texts.of(context);
    return [
      if (_isSetup) ...[
        _text(texts.cloudIntroRestore),
        _text(texts.cloudIntroSeen),
      ] else ...[
        _text(texts.cloudIntro),
        _text(texts.cloudIntroLock),
        _text(texts.cloudIntroSeen),
        _text(texts.cloudIntroLost),
      ],
      const SizedBox(height: 4),
      GoogleButton(
        onPressed: _isBusy ? null : _signIn,
        text: texts.cloudSignIn,
      ),
    ];
  }

  List<Widget> _passwordPart(CloudState state) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final another = TextButton(
      onPressed: _isBusy ? null : _useAnother,
      child: Text(texts.cloudOtherAccount),
    );
    return [
      Text(state.session.email, style: styles.bodyMedium),
      const SizedBox(height: 8),
      ...switch (_hasPassword) {
        null => [
          if (!_isBusy) ...[
            FilledButton(
              onPressed: () => _run(_askGoogle),
              child: Text(texts.tryAgain),
            ),
            TextButton(onPressed: _signIn, child: Text(texts.cloudSignInAgain)),
            another,
          ],
        ],
        false when _isSetup => [_text(texts.cloudNone), another],
        false => [
          Text(texts.cloudChoose, style: styles.titleMedium),
          _text(texts.cloudChooseBody),
          NewPasswordFields(
            key: const ValueKey('new'),
            controller: _password,
            label: texts.cloudPassword,
            check: (password) =>
                isGoodBackupPassword(password) ? null : texts.cloudPasswordWeak,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isBusy ? null : _create,
            child: Text(_isBusy ? texts.encrypting : texts.cloudStart),
          ),
          another,
        ],
        true => [
          Text(texts.cloudEnter, style: styles.titleMedium),
          _text(texts.cloudEnterBody),
          PasswordField(
            key: const ValueKey('known'),
            controller: _password,
            label: texts.cloudPassword,
            onSubmitted: _unlock,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isBusy ? null : _unlock,
            child: Text(_isBusy ? texts.opening : texts.cloudUnlock),
          ),
          another,
          TextButton(
            onPressed: _isBusy
                ? null
                : () => _delete(
                    '${texts.cloudForgotBody}\n\n${texts.cloudDeleteBody}',
                  ),
            child: Text(texts.cloudForgot),
          ),
        ],
      },
    ];
  }

  List<Widget> _home(CloudView view) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final state = view.state!;
    final isWorking = _isBusy || view.isSaving;
    final lastAt = state.lastAt;
    final signIn = FilledButton(
      onPressed: isWorking
          ? null
          : () => _signIn(andSave: state.pause == null && !_isSetup),
      child: Text(texts.cloudSignInAgain),
    );
    final mustSignIn = _mustSignIn || view.problem == CloudProblem.signInAgain;

    Widget action(String title, VoidCallback onTap) => ListTile(
      enabled: !isWorking,
      onTap: onTap,
      title: Text(title, style: styles.bodyLarge),
    );
    final copies = [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(texts.cloudCopies, style: styles.titleMedium),
            ),
            Text(switch (_copies) {
              null => '',
              [] => texts.cloudCopiesNone,
              _ => texts.cloudCopiesBody,
            }, style: styles.bodyMedium),
          ],
        ),
      ),
      if (_copies == null && !isWorking)
        action(texts.tryAgain, () => _run(_loadCopies)),
      for (final copy in _copies ?? const <CloudCopy>[])
        ListTile(
          enabled: !isWorking,
          onTap: () => _open(copy),
          title: Text(
            momentName(context, copy.madeAt),
            style: styles.bodyLarge,
          ),
          subtitle: Text(
            texts.restoreHereSummary(copy.months, copy.entries),
            style: styles.labelMedium,
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
    ];
    if (_isSetup) {
      return [
        if (mustSignIn)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(width: double.infinity, child: signIn),
          ),
        ...copies,
        if (_copies?.isEmpty ?? false)
          action(texts.cloudOtherAccount, _useAnother),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(state.session.email, style: styles.bodyMedium),
            Semantics(
              liveRegion: true,
              child: Text(
                view.isSaving
                    ? texts.cloudSaving
                    : lastAt == null
                    ? texts.cloudNever
                    : texts.cloudLast(momentName(context, lastAt)),
                style: styles.titleMedium,
              ),
            ),
            if (_hasEverything && !view.isSaving && state.pause == null)
              Text(texts.cloudUnchanged, style: styles.bodyMedium),
            const SizedBox(height: 8),
            if (_problem == null)
              if (view.problem case final problem?)
                ProblemText(cloudProblemText(texts, problem)),
            if (mustSignIn) ...[signIn, const SizedBox(height: 12)],
            ...switch (state.pause) {
              null when mustSignIn => const <Widget>[],
              null => [
                FilledButton(
                  onPressed: isWorking ? null : _save,
                  child: Text(texts.cloudNow),
                ),
              ],
              CloudPause.shrunk => [
                _text(texts.cloudShrunk),
                OutlinedButton(
                  onPressed: isWorking ? null : () => _save(isConfirmed: true),
                  child: Text(texts.cloudShrunkGo),
                ),
              ],
              CloudPause.otherPhone => [
                _text(
                  state.lastId == null
                      ? texts.cloudHasOlder
                      : texts.cloudOtherPhone,
                ),
                OutlinedButton(
                  onPressed: isWorking ? null : () => _save(isConfirmed: true),
                  child: Text(texts.cloudOtherPhoneGo),
                ),
              ],
              CloudPause.deleted => [
                _text(texts.cloudGone),
                FilledButton(
                  onPressed: isWorking ? null : _startAgain,
                  child: Text(texts.cloudGoneGo),
                ),
              ],
            },
          ],
        ),
      ),
      if (state.pause != CloudPause.deleted) ...[
        const SizedBox(height: 8),
        const Divider(),
        ...copies,
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texts.cloudEvery, style: styles.titleMedium),
              Text(texts.cloudEveryBody, style: styles.bodyMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final (every, name) in [
                    (CloudEvery.day, texts.cloudEveryDay),
                    (CloudEvery.week, texts.cloudEveryWeek),
                    (CloudEvery.never, texts.cloudEveryNever),
                  ])
                    ChoiceChip(
                      label: Text(name),
                      selected: state.every == every,
                      onSelected: isWorking
                          ? null
                          : (_) => _run(() => _cloud.setEvery(every)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
      const Divider(),
      if (state.pause != CloudPause.deleted)
        action(texts.cloudChange, _changePassword),
      action(texts.cloudTurnOff, _turnOff),
      ListTile(
        enabled: !isWorking,
        onTap: () => _delete(texts.cloudDeleteBody),
        title: Text(
          texts.cloudDelete,
          style: styles.bodyLarge!.copyWith(color: Palette.of(context).over),
        ),
      ),
    ];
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
      child: Scaffold(
        appBar: AppBar(title: Text(texts.cloudChange)),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_isBusy) const LinearProgressIndicator(),
              Text(
                '${texts.cloudChangeBody} ${texts.cloudChooseBody}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              NewPasswordFields(
                controller: _password,
                label: texts.cloudPassword,
                check: (password) => isGoodBackupPassword(password)
                    ? null
                    : texts.cloudPasswordWeak,
              ),
              const SizedBox(height: 24),
              if (_problem case final problem?) ProblemText(problem),
              FilledButton(
                onPressed: _isBusy ? null : _change,
                child: Text(_isBusy ? texts.encrypting : texts.cloudChange),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
