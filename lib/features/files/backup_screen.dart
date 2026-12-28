import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/sealed_box.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import 'backup_path.dart';
import '../../ui/page_start.dart';
import 'password_field.dart';

/// Makes a file with everything in it, readable only with a password.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  var _isBusy = false;
  var _failed = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isBusy = true;
      _failed = false;
    });
    try {
      final snapshot = await ref.read(backupStoreProvider).read();
      final file = await SealedBox.sealWithPassword(
        await snapshot.packed(),
        _password.text,
        cost: ref.read(passwordCostProvider),
      );
      final isSaved = await ref
          .read(lockProvider.notifier)
          .duringSystemScreen(
            () => ref
                .read(fileExchangeProvider)
                .save(
                  'spendlight-${ref.read(todayProvider)}.slbackup',
                  file,
                  'application/octet-stream',
                ),
          );
      if (!mounted) return;
      if (isSaved) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(texts.backupSaved)));
        Navigator.pop(context);
        return;
      }
      setState(() => _isBusy = false);
    } on Object {
      if (mounted) {
        setState(() {
          _isBusy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    // The phone would otherwise ask where to save it on some other page.
    return PopScope(
      canPop: !_isBusy,
      child: Form(
        key: _form,
        child: HeroPage(
          title: texts.backupSave,
          actions: [if (_isBusy) const WorkingSign()],
          space: 24,
          hero: PageStart(
            picture: BackupPath(
              to: AppIcon.file,
              state: _isBusy ? PathState.moving : PathState.off,
            ),
            text: texts.backupPasswordBody,
          ),
          slivers: [
            SliverToBoxAdapter(
              child: PasswordCard(
                problem: _failed ? texts.fileFailed : null,
                button: MainButton(
                  _isBusy ? texts.encrypting : texts.backupSave,
                  onPressed: _isBusy ? null : _save,
                ),
                child: NewPasswordFields(
                  controller: _password,
                  label: texts.password,
                  onSubmitted: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
