import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/providers.dart';

import '../../ui/palette.dart';

/// Deletes everything after a word is typed, so it cannot happen by accident.
class EraseScreen extends ConsumerStatefulWidget {
  const EraseScreen({super.key});

  @override
  ConsumerState<EraseScreen> createState() => _EraseScreenState();
}

class _EraseScreenState extends ConsumerState<EraseScreen> {
  final _word = TextEditingController();
  var _isErasing = false;
  var _failed = false;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _erase() async {
    setState(() {
      _isErasing = true;
      _failed = false;
    });
    try {
      // The app then starts again from its first page.
      await ref.read(openResultProvider.notifier).eraseEverything();
    } on Object {
      if (mounted) {
        setState(() {
          _isErasing = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(texts.erase)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(texts.eraseTitle, style: styles.headlineSmall),
          const SizedBox(height: 8),
          Text(texts.eraseBody, style: styles.bodyLarge),
          const SizedBox(height: 8),
          Text(
            ref.watch(cloudProvider).value?.isOn ?? false
                ? texts.eraseCloudStays
                : texts.eraseFilesStay,
            style: styles.bodyLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _word,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: texts.eraseType(texts.eraseWord),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          if (_failed)
            Text(
              texts.eraseFailed,
              style: styles.bodyLarge!.copyWith(color: palette.over),
            ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.over),
            onPressed: !_isErasing && _word.text.trim() == texts.eraseWord
                ? _erase
                : null,
            child: Text(texts.erase),
          ),
        ],
      ),
    );
  }
}
