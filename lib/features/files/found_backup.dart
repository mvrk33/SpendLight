import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/palette.dart';

/// Shows what is in a backup that was opened, next to what is on this phone, and
/// restores it if wanted. The last step of every way to a backup.
class FoundBackup extends ConsumerStatefulWidget {
  const FoundBackup({
    required this.found,
    required this.here,
    this.onRestored,
    super.key,
  });

  final Snapshot found;
  final Snapshot here;

  /// Runs after everything was replaced and before the page closes.
  final Future<void> Function()? onRestored;

  @override
  ConsumerState<FoundBackup> createState() => _FoundBackupState();
}

class _FoundBackupState extends ConsumerState<FoundBackup> {
  var _isBusy = false;
  var _failed = false;

  /// During the first setup there is nothing yet that could be lost.
  bool get _hasData => !(ref.read(needsSetupProvider).value ?? false);

  Future<void> _restore() async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context);
    final needsSetup = ref.read(needsSetupProvider.notifier);
    final hasData = _hasData;
    setState(() {
      _isBusy = true;
      _failed = false;
    });
    try {
      await restore(
        container,
        widget.found,
        before: hasData ? widget.here : null,
      );
    } on Object {
      if (mounted) {
        setState(() {
          _isBusy = false;
          _failed = true;
        });
      }
      return;
    }
    try {
      await widget.onRestored?.call();
    } on Object catch (_) {
      // The data is back. The next backup then asks what to do.
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.restoreDone)));
    if (navigator.mounted) {
      hasData ? navigator.pop() : navigator.popUntil((route) => route.isFirst);
    }
    needsSetup.done();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final found = widget.found;
    final here = widget.here;
    return PopScope(
      canPop: !_isBusy,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_isBusy) const LinearProgressIndicator(),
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
          if (_hasData) ...[
            Text(texts.restoreHere, style: styles.titleMedium),
            Text(
              texts.restoreHereSummary(here.months, here.entries),
              style: styles.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(texts.restoreReplaces, style: styles.bodyLarge),
            const SizedBox(height: 16),
          ],
          if (_failed) ProblemText(texts.restoreFailed),
          FilledButton(
            onPressed: _isBusy ? null : _restore,
            child: Text(texts.restore),
          ),
          TextButton(
            onPressed: _isBusy ? null : () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
        ],
      ),
    );
  }
}

/// What went wrong, also read out by a screen reader.
class ProblemText extends StatelessWidget {
  const ProblemText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge!
            .copyWith(color: Palette.of(context).over),
      ),
    ),
  );
}
