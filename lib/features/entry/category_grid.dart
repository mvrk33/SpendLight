import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/layout_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// The categories as tiles in the order the user gave them, and a last one for
/// a category that does not exist yet.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    required this.categories,
    required this.columns,
    required this.isCompact,
    required this.isReady,
    required this.onTap,
    required this.onNew,
    this.selected,
    super.key,
  });

  final List<CategoryRow> categories;

  /// Side by side, where they fit.
  final int columns;

  /// For small phones.
  final bool isCompact;

  /// Whether a tap can save or choose already. Only for screen readers: the
  /// tiles look the same from the start.
  final bool isReady;
  final ValueChanged<CategoryRow>? onTap;
  final VoidCallback onNew;

  /// The ID of the category that is chosen, where a button saves, or that was
  /// planned.
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final size = isCompact ? 46.0 : 56.0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = categoryColumns(
            chosen: columns,
            width: constraints.maxWidth,
            scale: scale,
          );
          final width = constraints.maxWidth / count;
          // Two that are wide enough read better as lines.
          final isWide = count == 2 && width >= size + 24 + 68 * scale;
          return Wrap(
            runSpacing: isCompact ? 2 : 5,
            children: [
              for (final category in categories)
                _Cell(
                  key: ValueKey(category.id),
                  width: width,
                  minHeight: isCompact ? 64 : 80,
                  isWide: isWide,
                  name: categoryName(
                    texts,
                    name: category.name,
                    builtIn: category.builtIn,
                  ),
                  isChosen: selected == null ? null : category.id == selected,
                  isReady: isReady,
                  onTap: onTap == null ? null : () => onTap!(category),
                  tile: IconTile.category(
                    categoryIcon(
                      icon: category.icon,
                      builtIn: category.builtIn,
                    ),
                    tint: categoryTint(
                      bucket: category.bucket,
                      builtIn: category.builtIn,
                    ),
                    size: size,
                  ),
                ),
              _Cell(
                width: width,
                minHeight: isCompact ? 64 : 80,
                isWide: isWide,
                name: texts.newCategory,
                label: texts.addCategory,
                onTap: onNew,
                tile: NewTile(size: size),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A tile with its name. All of it reacts to a touch.
class _Cell extends StatefulWidget {
  const _Cell({
    required this.width,
    required this.minHeight,
    required this.isWide,
    required this.name,
    required this.tile,
    required this.onTap,
    this.label,
    this.isChosen,
    this.isReady = true,
    super.key,
  });

  final double width;
  final double minHeight;

  /// The name stands beside the tile instead of below it.
  final bool isWide;
  final String name;

  /// For a screen reader, when the name does not say enough.
  final String? label;
  final Widget tile;

  /// Null where nothing can be chosen.
  final bool? isChosen;
  final bool isReady;
  final VoidCallback? onTap;

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  var _isDown = false;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final style = TextStyles.of(context).categoryName;
    final isChosen = widget.isChosen ?? false;
    final isCalm = MediaQuery.disableAnimationsOf(context);

    final tile = AnimatedScale(
      scale: _isDown && !isCalm ? 0.94 : 1,
      duration: const Duration(milliseconds: 90),
      child: AnimatedContainer(
        duration: isCalm ? Duration.zero : const Duration(milliseconds: 120),
        // A ring around the tile, which takes no room of its own.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.categoryTile),
          border: Border.all(
            color: palette.link.withValues(alpha: isChosen ? 1 : 0),
            width: 2.5,
          ),
        ),
        child: widget.tile,
      ),
    );
    final name = Text(
      widget.name,
      semanticsLabel: widget.label,
      textAlign: widget.isWide ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textScaler: scalerForWholeWords(
        context,
        widget.name,
        // As wide as it gets, so that nothing moves when it is chosen.
        style.copyWith(fontWeight: FontWeight.w700),
        width: widget.isWide ? double.infinity : widget.width,
        isOneLine: true,
      ),
      style: isChosen
          ? style.copyWith(fontWeight: FontWeight.w700, color: palette.link)
          : style,
    );

    return SizedBox(
      width: widget.width,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: widget.isReady && widget.onTap != null,
          selected: widget.isChosen,
          inMutuallyExclusiveGroup: widget.isChosen == null ? null : true,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: (isDown) => setState(() => _isDown = isDown),
            // The tile gives way under the finger instead.
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            borderRadius: BorderRadius.circular(Radii.categoryTile),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: widget.minHeight),
              child: widget.isWide
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          tile,
                          const SizedBox(width: 10),
                          Expanded(child: name),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        tile,
                        SizedBox(height: widget.minHeight > 64 ? 3 : 1),
                        name,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
