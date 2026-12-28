import 'package:material_ui/material_ui.dart';

import 'cards.dart';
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
/// a wallet. Where their words need more room, such as with large text, they lie
/// below each other.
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

  /// How far the cards at the back are from the edges, for each one before them.
  static const _step = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _cards(
      context,
      areApart:
          hasLargeText(context) ||
          !behind.indexed.every(
            (one) => _Row.fits(
              context,
              one.$2,
              scale: _Row._smallest,
              width:
                  box.maxWidth -
                  cardMargin.horizontal -
                  2 * _step * (behind.length - one.$1),
            ),
          ),
    ),
  );

  Widget _cards(BuildContext context, {required bool areApart}) {
    final peek =
        MediaQuery.textScalerOf(context).scale(10) / 10 * _peek +
        TextStyles.of(context).moreFor(1);
    final main = MoneyCard(
      colour: colour,
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
      child: SizedBox(width: double.infinity, child: front),
    );
    final stack = areApart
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
                  left: _step * (behind.length - index),
                  right: _step * (behind.length - index),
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
      padding: cardMargin,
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

  static const _side = 18.0;
  static const _picture = 27.0;
  static const _gap = 10.0;

  /// How small an amount may become to stay beside its name.
  static const _smallest = 0.8;

  /// Whether name and amount stand beside each other in full. In the stack the
  /// amount can be a little smaller for that.
  static bool fits(
    BuildContext context,
    BackCard card, {
    required double width,
    double scale = 1,
  }) {
    final style = TextStyles.of(context).rowTitle;
    return widthOfText(context, card.name, style) +
            widthOfText(context, card.amount, style) * scale +
            _picture +
            2 * _gap +
            2 * _side <=
        width;
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: card.onTap != null,
      child: MoneyCard(
        colour: card.colour,
        padding: EdgeInsets.symmetric(
          horizontal: _side,
          vertical: height == null ? 12 : 0,
        ),
        onTap: card.onTap,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: height == null ? 1 : null,
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, box) => _words(
                context,
                isBeside:
                    height != null ||
                    fits(context, card, width: box.maxWidth + 2 * _side),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _words(BuildContext context, {required bool isBeside}) {
    final style = TextStyles.of(context).rowTitle;
    final name = Text(card.name, style: style);
    final amount = MoneyText(card.amount, style: style);
    return Row(
      spacing: _gap,
      children: [
        IconPicture(card.icon, size: _picture),
        Expanded(
          child: isBeside
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: _gap,
                  children: [
                    name,
                    Flexible(
                      child: FittedBox(fit: BoxFit.scaleDown, child: amount),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeWords(card.name, style, child: name),
                    WholeWords(
                      card.amount,
                      style,
                      isOneLine: true,
                      child: amount,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
