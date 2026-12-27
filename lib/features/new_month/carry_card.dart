import 'package:material_ui/material_ui.dart';

import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// Asks what happens with what the month before has left over, or is short.
class CarryCard extends StatelessWidget {
  const CarryCard({
    required this.title,
    required this.amount,
    required this.choices,
    required this.chosen,
    required this.onChosen,
    super.key,
  });

  /// The choices that are not a goal.
  static const carry = 'carry';
  static const fresh = 'fresh';

  final String title;

  /// Within [title].
  final String amount;
  final List<(String, String)> choices;
  final String? chosen;

  /// With null when the chosen one is tapped again. It can be left open.
  final ValueChanged<String?> onChosen;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return SurfaceCard(
      isLit: true,
      radius: Radii.list,
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Row(
            spacing: 10,
            children: [
              const IconTile(AppIcon.history),
              Expanded(
                child: MoneyText(
                  title,
                  strong: [amount],
                  style: styles.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final (value, name) in choices)
                _Choice(
                  name,
                  isChosen: value == chosen,
                  onTap: () => onChosen(value == chosen ? null : value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A chip whose words may take several lines, as names of goals can be long.
class _Choice extends StatelessWidget {
  const _Choice(this.text, {required this.isChosen, required this.onTap});

  final String text;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final radius = BorderRadius.circular(22);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            // 40 high, and 48 to the touch.
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: radius,
                color: isChosen
                    ? palette.chosen
                    : palette.chosen.withValues(alpha: 0),
                border: Border.all(
                  color: isChosen ? palette.chosen : palette.link,
                  width: 1.5,
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).smallButton
                      .copyWith(color: isChosen ? palette.onChosen : null),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
