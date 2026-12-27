import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import 'palette.dart';
import 'surfaces.dart';

/// How far cards stay away from the sides of the phone.
const cardMargin = EdgeInsets.symmetric(horizontal: 20);

/// The surface things lie on. A lit one stands in the light of the lamp: the
/// amounts of the month and the one suggestion.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.isLit = false,
    this.radius = Radii.card,
    this.padding = const EdgeInsets.all(15),
    this.margin = cardMargin,
    this.onTap,
    super.key,
  });

  final Widget child;
  final bool isLit;
  final double radius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// For the card as a whole. Nothing else in it can be pressed then.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final content = Padding(padding: padding, child: child);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: isLit
            ? palette.litCardBox(radius: radius)
            : palette.cardBox(radius: radius),
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null
              ? content
              : MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(radius),
                      child: content,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Rows on one card with thin lines between them. For a few rows. Long lists
/// use [SliverGroupedList], which only builds what is on the screen.
class GroupedList extends StatelessWidget {
  const GroupedList({
    required this.children,
    this.isLit = false,
    this.lineStart = tileLine,
    this.lineEnd = 17,
    this.margin = cardMargin,
    super.key,
  });

  /// Where the lines start, so that they stand under the names: below rows with
  /// an [IconTile], and below settings with their small icon.
  static const tileLine = 63.0;
  static const settingLine = 51.0;

  final List<Widget> children;
  final bool isLit;
  final double lineStart;
  final double lineEnd;
  final EdgeInsetsGeometry margin;

  /// The corners of the row at [context], for the shade of a row that is
  /// pressed: round at the ends of the card.
  static BorderRadius cornersOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Corners>()?.radius ??
      BorderRadius.zero;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    isLit: isLit,
    radius: Radii.list,
    padding: _ends,
    margin: margin,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed)
          _Place(
            key: child.key,
            isFirst: index == 0,
            isLast: index == children.length - 1,
            lineStart: lineStart,
            lineEnd: lineEnd,
            child: child,
          ),
      ],
    ),
  );
}

/// A [GroupedList] of any length, for a page that scrolls.
class SliverGroupedList extends StatelessWidget {
  const SliverGroupedList({
    required this.count,
    required this.itemBuilder,
    this.isLit = false,
    this.lineStart = GroupedList.tileLine,
    this.lineEnd = 17,
    this.margin = cardMargin,
    super.key,
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;
  final bool isLit;
  final double lineStart;
  final double lineEnd;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SliverToBoxAdapter();
    final palette = Palette.of(context);
    return SliverPadding(
      padding: margin,
      sliver: DecoratedSliver(
        decoration: isLit
            ? palette.litCardBox(radius: Radii.list)
            : palette.cardBox(radius: Radii.list),
        sliver: SliverPadding(
          padding: _ends,
          sliver: SliverList.builder(
            itemCount: count,
            itemBuilder: (context, index) {
              final child = itemBuilder(context, index);
              return _Place(
                key: child.key,
                isFirst: index == 0,
                isLast: index == count - 1,
                lineStart: lineStart,
                lineEnd: lineEnd,
                child: Material(type: MaterialType.transparency, child: child),
              );
            },
          ),
        ),
      ),
    );
  }
}

const _ends = EdgeInsets.symmetric(vertical: 4);

/// One row of a card, with the line above it.
class _Place extends StatelessWidget {
  const _Place({
    required this.isFirst,
    required this.isLast,
    required this.lineStart,
    required this.lineEnd,
    required this.child,
    super.key,
  });

  final bool isFirst;
  final bool isLast;
  final double lineStart;
  final double lineEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const round = Radius.circular(Radii.list - 4);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        _Corners(
          radius: BorderRadius.vertical(
            top: isFirst ? round : Radius.zero,
            bottom: isLast ? round : Radius.zero,
          ),
          child: child,
        ),
        // On top of the row and not between two, so that it takes no room.
        if (!isFirst)
          PositionedDirectional(
            start: lineStart,
            end: lineEnd,
            top: 0,
            height: 1,
            child: ColoredBox(color: Palette.of(context).line),
          ),
      ],
    );
  }
}

class _Corners extends InheritedWidget {
  const _Corners({required this.radius, required super.child});

  final BorderRadius radius;

  @override
  bool updateShouldNotify(_Corners old) => old.radius != radius;
}

/// What the colour of an [IconTile] says. It never says it alone: the name is
/// always next to it.
enum TileKind {
  need,
  want,
  saving,
  plain;

  /// Categories that are neither, such as cash, are plain.
  static TileKind of(Bucket? bucket) => switch (bucket) {
    Bucket.need => need,
    Bucket.want => want,
    null => plain,
  };

  Color fill(Palette palette) => switch (this) {
    need => palette.needTile,
    want => palette.wantTile,
    saving => palette.savingTile,
    plain => palette.field,
  };

  Color ink(Palette palette) => switch (this) {
    need => palette.needInk,
    want => palette.wantInk,
    saving => palette.savingInk,
    plain => palette.muted,
  };
}

/// An icon on a small tile, in front of a name. The icon gets its size and
/// colour from here.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    this.kind = TileKind.plain,
    this.size = 38,
    super.key,
  });

  final Widget icon;
  final TileKind kind;

  /// 38 in rows. 46 above the name of a category, or 42 on small phones.
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final isLarge = size > 40;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: kind.fill(palette),
          borderRadius: BorderRadius.circular(
            isLarge ? Radii.categoryTile : Radii.iconTile,
          ),
        ),
        child: SizedBox.square(
          dimension: size,
          child: IconTheme.merge(
            data: IconThemeData(
              size: isLarge ? 24 : 22,
              color: kind.ink(palette),
            ),
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}
