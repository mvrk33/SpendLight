import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'large_text.dart';
import 'money_card.dart';
import 'money_text.dart';
import 'text_styles.dart';

/// A card that peeks out behind the front one, such as the bills.
typedef BackCard = ({
  AppIcon icon,
  String name,
  String amount,
  Color colour,
  VoidCallback? onTap,
});

/// What is left to spend on the front card, with others behind it like those in
/// a wallet. With large text they lie below each other.
class CardStack extends StatelessWidget {
  const CardStack({
    required this.front,
    required this.behind,
    this.colour,
    this.onSwipe,
    super.key,
  });

  final Widget front;

  /// From the back to the front.
  final List<BackCard> behind;

  /// Of the front card.
  final Color? colour;

  /// One further with 1, and one back with -1.
  final ValueChanged<int>? onSwipe;

  /// How much of a card behind another one is in sight.
  static const _peek = 47.0;

  @override
  Widget build(BuildContext context) {
    final isLarge = hasLargeText(context);
    final peek =
        MediaQuery.textScalerOf(context).scale(10) / 10 * _peek +
        TextStyles.of(context).moreFor(1);
    final main = MoneyCard(
      colour: colour,
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
      child: SizedBox(width: double.infinity, child: front),
    );
    final stack = isLarge
        ? Column(
            spacing: 10,
            children: [
              main,
              for (final card in behind.reversed) _Row(card, height: null),
            ],
          )
        : Stack(
            children: [
              for (final (index, card) in behind.indexed)
                Positioned(
                  top: index * peek,
                  left: 10.0 * (behind.length - index),
                  right: 10.0 * (behind.length - index),
                  // Reaches below the next one, whose corners are round.
                  height: peek + 60,
                  child: _Row(card, height: peek),
                ),
              Padding(
                padding: EdgeInsets.only(top: behind.length * peek),
                child: main,
              ),
            ],
          );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onHorizontalDragEnd: onSwipe == null
            ? null
            : (drag) {
                final speed = drag.primaryVelocity ?? 0;
                if (speed.abs() < 200) return;
                final isForward =
                    (speed < 0) ==
                    (Directionality.of(context) == TextDirection.ltr);
                onSwipe!(isForward ? 1 : -1);
              },
        child: stack,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.card, {required this.height});

  final BackCard card;

  /// Of the part in sight. Null for a card that lies by itself.
  final double? height;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: card.onTap != null,
      child: MoneyCard(
        colour: card.colour,
        padding: EdgeInsets.symmetric(
          horizontal: 18,
          vertical: height == null ? 12 : 0,
        ),
        onTap: card.onTap,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: height == null ? 1 : null,
          child: SizedBox(
            height: height,
            child: Builder(
              builder: (context) {
                final style = TextStyles.of(context).rowTitle;
                return Row(
                  spacing: 10,
                  children: [
                    IconPicture(card.icon, size: 27),
                    // The amount gets smaller before the name is cut off.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.widthOf(context) * 0.4,
                      ),
                      child: Text(
                        card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: MoneyText(card.amount, style: style),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
