import 'package:material_ui/material_ui.dart';

import 'balanced_text.dart';
import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'money_tint.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// One thing the app cannot decide by itself, with a button that does it.
class OfferCard extends StatelessWidget {
  const OfferCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.button,
    required this.onPressed,
    this.other,
    this.onOther,
    super.key,
  });

  final AppIcon icon;
  final String title;
  final String body;
  final String button;
  final VoidCallback onPressed;

  /// The answer that leaves all as it is, where the card would stay otherwise.
  final String? other;
  final VoidCallback? onOther;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SurfaceCard(
        radius: Radii.list,
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            IconTile(icon, tint: MoneyTint.need),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: styles.rowTitle),
                  const SizedBox(height: 2),
                  Balanced(child: Text(body, style: styles.bodySoft)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      PillButton(button, onPressed: onPressed),
                      if (other case final other?)
                        LinkButton(other, onPressed: onOther),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
