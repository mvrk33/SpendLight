import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'surfaces.dart';

/// How far cards stay away from the sides of the phone.
const cardMargin = EdgeInsets.symmetric(horizontal: 16);

/// The same for rows without a card, whose icons then stand below the titles.
const bareMargin = EdgeInsets.symmetric(horizontal: 9);

/// The surface things lie on.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.radius = Radii.card,
    this.padding = const EdgeInsets.all(15),
    this.margin = cardMargin,
    this.onTap,
    super.key,
  });

  final Widget child;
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
        decoration: palette.cardBox(radius: radius),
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
    this.isBare = false,
    this.lineStart = tileLine,
    this.lineEnd = 17,
    this.margin = cardMargin,
    super.key,
  });

  /// Where the lines start, so that they stand under the names: below rows with
  /// an [IconTile], and below settings with their small icon.
  static const tileLine = 69.0;
  static const settingLine = 53.0;

  final List<Widget> children;

  /// Straight on the page, without a card or lines, for what a page is mostly
  /// made of.
  final bool isBare;
  final double lineStart;
  final double lineEnd;
  final EdgeInsetsGeometry margin;

  /// The corners of the row at [context], for the shade of a row that is
  /// pressed: round at the ends of the card.
  static BorderRadius cornersOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Corners>()?.radius ??
      BorderRadius.zero;

  @override
  Widget build(BuildContext context) {
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed)
          _Place(
            key: child.key,
            isFirst: index == 0,
            isLast: index == children.length - 1,
            lineStart: lineStart,
            lineEnd: lineEnd,
            hasLine: !isBare,
            child: child,
          ),
      ],
    );
    return isBare
        ? Padding(
            padding: bareMargin,
            child: Material(type: MaterialType.transparency, child: rows),
          )
        : SurfaceCard(
            radius: Radii.list,
            padding: _ends,
            margin: margin,
            child: rows,
          );
  }
}

/// A [GroupedList] of any length, for a page that scrolls.
class SliverGroupedList extends StatelessWidget {
  const SliverGroupedList({
    required this.count,
    required this.itemBuilder,
    this.onMove,
    this.top,
    this.isBare = false,
    this.lineStart = GroupedList.tileLine,
    this.lineEnd = 17,
    this.margin = cardMargin,
    super.key,
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  /// For a list that can be put in order. Every row then needs a key and a
  /// `MoveHandle`.
  final void Function(int from, int to)? onMove;

  /// A row above the others that cannot be moved.
  final Widget? top;

  /// See [GroupedList.isBare].
  final bool isBare;
  final double lineStart;
  final double lineEnd;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final top = this.top;
    if (count == 0 && top == null) return const SliverToBoxAdapter();
    final palette = Palette.of(context);

    Widget place(Widget child, {bool isFirst = false, bool isLast = false}) =>
        _Place(
          key: child.key,
          isFirst: isFirst,
          isLast: isLast,
          lineStart: lineStart,
          lineEnd: lineEnd,
          hasLine: !isBare,
          child: Material(type: MaterialType.transparency, child: child),
        );
    Widget row(BuildContext context, int index) => place(
      itemBuilder(context, index),
      isFirst: index == 0 && top == null,
      isLast: index == count - 1,
    );

    return SliverPadding(
      padding: isBare ? bareMargin : margin,
      sliver: DecoratedSliver(
        decoration: isBare
            ? const BoxDecoration()
            : palette.cardBox(radius: Radii.list),
        sliver: SliverPadding(
          padding: _ends,
          sliver: SliverMainAxisGroup(
            slivers: [
              if (top != null)
                SliverToBoxAdapter(
                  child: place(top, isFirst: true, isLast: count == 0),
                ),
              if (onMove case final onMove?)
                SliverReorderableList(
                  itemCount: count,
                  onReorderItem: onMove,
                  itemBuilder: row,
                  // Off the card, so that it covers what it passes.
                  proxyDecorator: (child, index, animation) => DecoratedBox(
                    decoration: palette.cardBox(radius: Radii.key),
                    child: child,
                  ),
                )
              else
                SliverList.builder(itemCount: count, itemBuilder: row),
            ],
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
    required this.hasLine,
    required this.child,
    super.key,
  });

  final bool isFirst;
  final bool isLast;
  final double lineStart;
  final double lineEnd;
  final bool hasLine;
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
        if (!isFirst && hasLine)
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
