import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'surfaces.dart';
import 'text_styles.dart';
import 'money_tint.dart';
import 'balanced_text.dart';

/// One thing the app offers to do, why it does so, and three answers. There is
/// never more than one on a page.
class SuggestionCard extends StatelessWidget {
  const SuggestionCard({
    required this.icon,
    required this.text,
    required this.reason,
    required this.accept,
    required this.onAccept,
    required this.onDecline,
    required this.onStop,
    this.tint = MoneyTint.neutral,
    this.margin = cardMargin,
    super.key,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String text;
  final String reason;

  /// The words on the button, such as "Make it a bill".
  final String accept;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  /// No more suggestions of this kind.
  final VoidCallback? onStop;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final words = MoneyText(
      text,
      style: styles.body.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SurfaceCard(
        isLit: true,
        radius: Radii.list,
        margin: margin,
        padding: const EdgeInsetsDirectional.fromSTEB(13, 13, 5, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon, tint: tint),
                const SizedBox(width: 10),
                Expanded(
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Four lines of large words read better as they come.
                        if (hasLargeText(context))
                          words
                        else
                          Balanced(child: words),
                        const SizedBox(height: 2),
                        Balanced(
                          child: MoneyText(
                            reason,
                            style: styles.sized(styles.rowDetail, 14, line: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 4,
                  children: [
                    PillButton(accept, onPressed: onAccept),
                    LinkButton(texts.suggestionNo, onPressed: onDecline),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: LinkButton(
                    texts.suggestionStop,
                    label: texts.suggestionStopLabel,
                    isQuiet: true,
                    onPressed: onStop,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
