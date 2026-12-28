import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/sealed_box.dart';
import '../../data/backup/snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/problem_text.dart';
import 'backup_path.dart';
import 'cloud_screen.dart';
import 'found_backup.dart';
import '../../ui/page_start.dart';
import 'password_field.dart';
import 'steps.dart';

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
    final found = await Snapshot.unpacked(
      await SealedBox.openWithPassword(_file!.bytes, _password.text),
    );
    // Rebuilds it completely, so what is shown next can really be restored.
    await store.check(found);
    _here = await store.read();
    _found = found;
  });

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final found = _found;
    if (found != null) {
      return FoundBackup(
        found: found,
        here: _here!,
        title: texts.backupOpen,
        from: AppIcon.file,
      );
    }
    final file = _file;
    // Someone who comes from another phone may have either kind.
    final isSetup = ref.watch(needsSetupProvider).value ?? false;
    final hasGoogle =
        file == null && isSetup && ref.watch(cloudConfigProvider) != null;
    return PopScope(
      canPop: !_isBusy,
      child: HeroPage(
        title: isSetup ? texts.backupRestore : texts.backupOpen,
        actions: [if (_isBusy) const WorkingSign()],
        space: 24,
        hero: PageStart(
          picture: BackupPath(
            from: AppIcon.file,
            to: AppIcon.phone,
            state: _isBusy && file != null ? PathState.moving : PathState.off,
          ),
          text: file == null ? texts.restorePickBody : texts.restoreLookFirst,
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 18),
                Steps(
                  titles: [
                    file?.name ?? texts.restoreStepFile,
                    texts.restoreStepPassword,
                    texts.restoreStepLook,
                  ],
                  current: file == null ? 0 : 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (file != null) ...[
                        PasswordField(
                          controller: _password,
                          label: texts.password,
                          autofocus: true,
                          onSubmitted: _open,
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (_problem case final problem?) ProblemText(problem),
                      if (file == null)
                        MainButton(
                          texts.restorePick,
                          onPressed: _isBusy ? null : _pick,
                        )
                      else ...[
                        MainButton(
                          _isBusy ? texts.opening : texts.restoreOpen,
                          onPressed: _isBusy ? null : _open,
                        ),
                        LinkButton(
                          texts.restorePickOther,
                          onPressed: _isBusy ? null : _pick,
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasGoogle) ...[
                  const SizedBox(height: 10),
                  GroupedList(
                    lineStart: GroupedList.settingLine,
                    children: [
                      SettingRow(
                        icon: AppIcon.cloud,
                        title: texts.fromGoogle,
                        onTap: _isBusy
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (context) => const CloudScreen(),
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
