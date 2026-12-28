import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db/database_home.dart';
import '../state/lock.dart';
import '../state/providers.dart';
import '../l10n/app_localizations.dart';
import '../ui/balanced_text.dart';
import '../ui/buttons.dart';
import '../ui/cards.dart';
import '../ui/lamp_page.dart';
import '../ui/palette.dart';
import '../ui/text_styles.dart';

/// Shown when the data exists but cannot be opened. Nothing is changed unless
/// the user asks for it.
class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({required this.reason, super.key});

  final UnreadableReason reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    return LampPage(
      title: texts.recoveryTitle,
      text: texts.recoverySafe,
      light: LampSign.off,
      footer: Column(
        children: [
          SurfaceCard(
            margin: EdgeInsets.zero,
            child: SizedBox(
              width: double.infinity,
              child: Balanced(
                child: Text(
                  switch (reason) {
                    UnreadableReason.keyUnavailable =>
                      texts.recoveryKeyUnavailable,
                    UnreadableReason.keyMissing => texts.recoveryKeyMissing,
                    UnreadableReason.damaged => texts.recoveryDamaged,
                    UnreadableReason.newerVersion => texts.recoveryNewer,
                    UnreadableReason.noRoom => texts.recoveryNoRoom,
                  },
                  style: TextStyles.of(context).body
                      .copyWith(color: Palette.of(context).hero.ink),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          MainButton(
            texts.tryAgain,
            height: 56,
            onPressed: () {
              // Usually only the data has to be opened again. Asking for the
              // PIN each time would help nobody.
              if (ref.read(lockProvider).hasError) {
                ref
                  ..invalidate(databaseHomeProvider)
                  ..invalidate(lockProvider);
              }
              ref.invalidate(openResultProvider);
            },
          ),
          // Neither of these is helped by starting without the data.
          if (reason != UnreadableReason.newerVersion &&
              reason != UnreadableReason.noRoom) ...[
            const SizedBox(height: 4),
            LinkButton(
              texts.startFresh,
              onPressed: () => _confirmStartFresh(context, ref),
            ),
          ],
        ],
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
