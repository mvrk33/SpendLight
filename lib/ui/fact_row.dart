import 'package:material_ui/material_ui.dart';

import 'balanced_text.dart';
import 'icons.dart';
import 'money_tint.dart';
import 'text_styles.dart';

/// Something to know, in a sentence or two. For a `GroupedList`.
class FactRow extends StatelessWidget {
  const FactRow(
    this.icon,
    this.text, {
    this.title,
    this.tint = MoneyTint.need,
    super.key,
  });

  final AppIcon icon;
  final String text;

  /// Says it in a few words, for those who do not read on.
  final String? title;
  final MoneyTint tint;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(13, 11, 17, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon, tint: tint),
            const SizedBox(width: 12),
            Expanded(
              child: ConstrainedBox(
                // A single line stands beside the middle of the tile.
                constraints: const BoxConstraints(minHeight: 38),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?) ...[
                      Text(title, style: styles.rowTitle),
                      const SizedBox(height: 2),
                    ],
                    Balanced(
                      child: Text(
                        text,
                        style: title == null ? styles.body : styles.bodySoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
