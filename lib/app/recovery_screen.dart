import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../state/lock.dart';
import '../state/providers.dart';
import '../l10n/app_localizations.dart';

/// Shown when the data exists but cannot be opened. Nothing is changed unless
/// the user asks for it.
class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({required this.reason, super.key});

  final UnreadableReason reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(texts.recoveryTitle, style: styles.headlineSmall),
                ),
                const SizedBox(height: 12),
                Text(texts.recoverySafe, style: styles.bodyLarge),
                const SizedBox(height: 8),
                Text(switch (reason) {
                  UnreadableReason.keyUnavailable =>
                    texts.recoveryKeyUnavailable,
                  UnreadableReason.keyMissing => texts.recoveryKeyMissing,
                  UnreadableReason.damaged => texts.recoveryDamaged,
                  UnreadableReason.newerVersion => texts.recoveryNewer,
                  UnreadableReason.noRoom => texts.recoveryNoRoom,
                }, style: styles.bodyMedium),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    // Usually only the data has to be opened again. Asking for
                    // the PIN each time would help nobody.
                    if (ref.read(lockProvider).hasError) {
                      ref
                        ..invalidate(databaseHomeProvider)
                        ..invalidate(lockProvider);
                    }
                    ref.invalidate(openResultProvider);
                  },
                  child: Text(texts.tryAgain),
                ),
                const SizedBox(height: 8),
                // Neither of these is helped by starting without the data.
                if (reason != UnreadableReason.newerVersion &&
                    reason != UnreadableReason.noRoom)
                  TextButton(
                    onPressed: () => _confirmStartFresh(context, ref),
                    child: Text(texts.startFresh),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmStartFresh(BuildContext context, WidgetRef ref) async {
    final texts = Texts.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(texts.startFreshTitle),
        content: Text(texts.startFreshBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(texts.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(texts.startFresh),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(openResultProvider.notifier).startFresh();
    }
  }
}
