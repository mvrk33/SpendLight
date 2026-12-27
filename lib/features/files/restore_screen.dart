import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/sealed_box.dart';
import '../../data/backup/snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/palette.dart';

/// Opens a backup file, shows what is in it, and restores it if wanted. Also
/// the way to make sure that a backup works.
class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key});

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  final _password = TextEditingController();
  ({String name, Uint8List bytes})? _file;
  Snapshot? _found;
  Snapshot? _here;
  var _isShown = false;
  var _isBusy = false;
  String? _problem;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      await action();
    } on CannotOpenException {
      _problem = texts.restoreWrongPassword;
    } on NewerBackupException {
      _problem = texts.restoreNewer;
    } on NotABackupException {
      _problem = texts.restoreNotOurs;
    } on Object {
      _problem = texts.restoreFailed;
    }
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _pick() => _run(() async {
    final file = await ref
        .read(lockProvider.notifier)
        .duringSystemScreen(ref.read(fileExchangeProvider).pick);
    if (file == null) return;
    if (!SealedBox.isOne(file.bytes)) throw const NotABackupException();
    _file = file;
    _found = null;
  });

  Future<void> _open() => _run(() async {
    final store = ref.read(backupStoreProvider);
    final found = Snapshot.fromBytes(
      await SealedBox.openWithPassword(_file!.bytes, _password.text),
    );
    // Rebuilds it completely, so what is shown next can really be restored.
    await store.check(found);
    _here = await store.read();
    _found = found;
  });

  Future<void> _restore() => _run(() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Taken now, because this page may be gone by the time it is done.
    final container = ProviderScope.containerOf(context);
    final store = ref.read(backupStoreProvider);
    final settings = ref.read(settingsStoreProvider);
    final needsSetup = ref.read(needsSetupProvider.notifier);
    if (_hasData) {
      await (await ref.read(safetyCopyProvider.future)).save(_here!);
    }
    await store.replaceWith(_found!);
    await settings.markSetUp();
    container.invalidate(safetyListProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.restoreDone)));
    if (navigator.mounted) navigator.pop();
    needsSetup.done();
  });

  /// During the first setup there is nothing yet that could be lost.
  bool get _hasData => !(ref.read(needsSetupProvider).value ?? false);

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    final file = _file;
    final found = _found;
    final here = _here;

    return PopScope(
      canPop: !_isBusy,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.backupOpen)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_isBusy) const LinearProgressIndicator(),
            if (file == null) ...[
              Text(texts.restorePickBody, style: styles.bodyLarge),
              const SizedBox(height: 16),
            ] else if (found == null) ...[
              Text(file.name, style: styles.titleMedium),
              TextField(
                controller: _password,
                obscureText: !_isShown,
                enableSuggestions: false,
                autocorrect: false,
                smartDashesType: SmartDashesType.disabled,
                smartQuotesType: SmartQuotesType.disabled,
                onSubmitted: (_) => _open(),
                decoration: InputDecoration(
                  labelText: texts.password,
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _isShown = !_isShown),
                    icon: Icon(
                      _isShown
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    tooltip: _isShown ? texts.passwordHide : texts.passwordShow,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              Text(texts.restoreFound, style: styles.titleMedium),
              Text(
                texts.restoreSummary(
                  momentName(context, found.createdAt.toLocal()),
                  found.months,
                  found.entries,
                ),
                style: styles.bodyLarge,
              ),
              const SizedBox(height: 16),
              if (here != null && _hasData) ...[
                Text(texts.restoreHere, style: styles.titleMedium),
                Text(
                  texts.restoreHereSummary(here.months, here.entries),
                  style: styles.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(texts.restoreReplaces, style: styles.bodyLarge),
                const SizedBox(height: 16),
              ],
            ],
            if (_problem case final problem?)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    problem,
                    style: styles.bodyLarge!.copyWith(color: palette.over),
                  ),
                ),
              ),
            if (file == null)
              FilledButton(
                onPressed: _isBusy ? null : _pick,
                child: Text(texts.restorePick),
              )
            else if (found == null) ...[
              FilledButton(
                onPressed: _isBusy ? null : _open,
                child: Text(_isBusy ? texts.opening : texts.restoreOpen),
              ),
              TextButton(
                onPressed: _isBusy ? null : _pick,
                child: Text(texts.restorePickOther),
              ),
            ] else ...[
              FilledButton(
                onPressed: _isBusy ? null : _restore,
                child: Text(texts.restore),
              ),
              TextButton(
                onPressed: _isBusy ? null : () => Navigator.pop(context),
                child: Text(texts.cancel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
