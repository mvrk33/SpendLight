import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'money_tint.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What is still to come this month, beside each other and scrolling sideways.
/// Large text puts the tiles below each other.
class ComingUpStrip extends StatelessWidget {
  const ComingUpStrip({required this.children, super.key});

  /// Each a [ComingUpTile].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => hasLargeText(context)
      ? Padding(
          padding: cardMargin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: children,
          ),
        )
      : SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // For the shadows of the tiles.
          clipBehavior: Clip.none,
          padding: cardMargin,
          child: Row(spacing: 9, children: children),
        );
}

/// One bill that is still to be paid, or the salary while it is not in yet.
class ComingUpTile extends StatelessWidget {
  const ComingUpTile({
    required this.icon,
    required this.name,
    required this.details,
    required this.amount,
    required this.action,
    required this.onAction,
    this.actionLabel,
    this.tint = MoneyTint.need,
    this.isDone = false,
    this.onTap,
    super.key,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String name;

  /// When it is due.
  final String details;

  /// Written by a `MoneyFormat`.
  final String amount;

  /// On the button, such as "Mark paid".
  final String action;

  /// The button for a screen reader, with the [name] in it.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Shows a check on the button.
  final bool isDone;

  /// Opens the bill.
  final VoidCallback? onTap;

  static const _width = 166.0;
  static const _height = 104.0;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final button = PillButton(
      action,
      label: actionLabel,
      isNarrow: !isLarge,
      isDone: isDone,
      onPressed: onAction,
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: isLarge ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: styles.rowTitle.copyWith(fontSize: 16, height: 19 / 16),
        ),
        Text(
          details,
          maxLines: isLarge ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: styles.rowDetail,
        ),
      ],
    );
    final money = MoneyText(amount, style: styles.rowMoney.stretched(104));

    return SurfaceCard(
      radius: Radii.tile,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: isLarge
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [words, money],
                    ),
                    button,
                  ],
                ),
              )
            : SizedBox(
                width: _width,
                height: _height,
                child: Padding(
                  // The button is 38 high, and 48 to the touch.
                  padding: const EdgeInsetsDirectional.fromSTEB(13, 12, 10, 5),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        bottom: null,
                        child: Row(
                          spacing: 9,
                          children: [
                            IconTile(icon, tint: tint),
                            Expanded(child: words),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        top: null,
                        child: Row(
                          spacing: 4,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: money,
                              ),
                            ),
                            button,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
