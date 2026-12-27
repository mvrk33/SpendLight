import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/sealed_box.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/palette.dart';

const _shortest = 8;

/// Makes a file with everything in it, readable only with a password.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  var _isShown = false;
  var _isBusy = false;
  var _failed = false;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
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
        snapshot.toBytes(),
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
            TextFormField(
              controller: _password,
              obscureText: !_isShown,
              enableSuggestions: false,
              autocorrect: false,
              // A phone must not swap a typed quote or dash for a nicer one.
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: texts.password,
                helperText: texts.passwordHint,
                helperMaxLines: 3,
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
              validator: (text) => (text ?? '').length < _shortest
                  ? texts.passwordShort(_shortest)
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _repeat,
              obscureText: !_isShown,
              enableSuggestions: false,
              autocorrect: false,
              // A phone must not swap a typed quote or dash for a nicer one.
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              decoration: InputDecoration(labelText: texts.passwordRepeat),
              validator: (text) =>
                  text == _password.text ? null : texts.passwordDiffers,
            ),
            const SizedBox(height: 24),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  texts.fileFailed,
                  style: styles.bodyLarge!.copyWith(
                    color: Palette.of(context).over,
                  ),
                ),
              ),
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
