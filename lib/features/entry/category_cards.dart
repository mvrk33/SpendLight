import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// The categories that are likely for an expense, and a card with all of them.
class CategoryCards extends StatelessWidget {
  const CategoryCards({
    required this.likely,
    required this.chosen,
    required this.isMany,
    required this.onTap,
    required this.onAll,
    super.key,
  });

  /// The likeliest first.
  final List<CategoryRow> likely;

  /// What the expense is for. It is always among those that show.
  final CategoryRow? chosen;

  /// Two rows, where nothing is known yet.
  final bool isMany;
  final ValueChanged<CategoryRow>? onTap;
  final VoidCallback onAll;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final columns = scale > 1.6
        ? 2
        : scale > 1.2
        ? 3
        : 4;
    // One place is for all of them.
    final room = (isMany ? math.max(columns * 2, 6) : math.max(columns, 4)) - 1;
    final shown = likely.take(room).toList();
    // In its own place where it has one, so that nothing moves for a tap.
    if (chosen case final chosen? when !shown.any((c) => c.id == chosen.id)) {
      if (shown.length == room) shown.removeLast();
      shown.insert(0, chosen);
    }
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final category in shown)
              _Card(
                key: ValueKey(category.id),
                width: width,
                icon: categoryIcon(
                  icon: category.icon,
                  builtIn: category.builtIn,
                ),
                name: categoryName(
                  texts,
                  name: category.name,
                  builtIn: category.builtIn,
                ),
                isChosen: category.id == chosen?.id,
                onTap: onTap == null ? null : () => onTap!(category),
              ),
            _Card(
              width: width,
              icon: AppIcon.grid,
              name: texts.allCategories,
              label: texts.pickCategory,
              onTap: onTap == null ? null : onAll,
            ),
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.width,
    required this.icon,
    required this.name,
    required this.onTap,
    this.label,
    this.isChosen,
    super.key,
  });

  final double width;
  final AppIcon icon;
  final String name;

  /// For a screen reader, when the name does not say enough.
  final String? label;

  /// Null where nothing can be chosen.
  final bool? isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final style = styles
        .sized(styles.categoryName, 13, line: 16)
        .copyWith(fontWeight: FontWeight.w600);
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        selected: isChosen,
        inMutuallyExclusiveGroup: isChosen == null ? null : true,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: isChosen ?? false
                  ? BorderSide(color: palette.link, width: 2.5)
                  : BorderSide.none,
            ),
          ),
          child: TapCard(
            radius: 18,
            onTap: onTap,
            child: SizedBox(
              width: width,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 78),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconPicture(icon, size: 35),
                      const SizedBox(height: 3),
                      Text(
                        name,
                        semanticsLabel: label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textScaler: scalerForWholeWords(
                          context,
                          name,
                          style,
                          width: width - 6,
                          isOneLine: true,
                        ),
                        style: style,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white card that reacts to a touch as a whole.
class TapCard extends StatelessWidget {
  const TapCard({
    required this.radius,
    required this.onTap,
    required this.child,
    this.onLongPress,
    super.key,
  });

  final double radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: Palette.of(context).cardBox(radius: radius),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    ),
  );
}
