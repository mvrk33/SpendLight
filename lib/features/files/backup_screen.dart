import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/sealed_box.dart';
import '../../domain/cloud_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/problem_text.dart';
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
    final styles = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(texts.backupSave)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(texts.backupPasswordBody, style: styles.bodyLarge),
            const SizedBox(height: 16),
            NewPasswordFields(
              controller: _password,
              label: texts.password,
              check: (password) => isGoodBackupPassword(password)
                  ? null
                  : texts.cloudPasswordWeak,
            ),
            const SizedBox(height: 24),
            if (_failed) ProblemText(texts.fileFailed),
            if (_isBusy) const LinearProgressIndicator(),
            FilledButton(
              onPressed: _isBusy ? null : _save,
              child: Text(_isBusy ? texts.encrypting : texts.backupSave),
            ),
          ],
        ),
      ),
    );
  }
}
