import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'text_styles.dart';

/// In place of all charts of a page while amounts are hidden. Shapes and the
/// order of categories would give away what the dots hide.
class HiddenCard extends StatelessWidget {
  const HiddenCard({required this.onShow, super.key});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(22),
    child: Column(
      children: [
        // As wide as the other cards.
        const SizedBox(width: double.infinity),
        const IconTile.category(AppIcon.eye),
        const SizedBox(height: 12),
        Text(
          Texts.of(context).insightsHidden,
          style: TextStyles.of(context).body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        PillButton(Texts.of(context).showAmounts, onPressed: onShow),
      ],
    ),
  );
}
