import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// Colours to choose from, in as many even columns as their names have room
/// for.
class SwatchGrid extends StatelessWidget {
  const SwatchGrid({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final wanted = 76 * MediaQuery.textScalerOf(context).scale(10) / 10;
      final columns = (size.maxWidth / wanted).floor().clamp(2, 8);
      return Wrap(
        children: [
          for (final child in children)
            SizedBox(width: size.maxWidth / columns - 0.01, child: child),
        ],
      );
    },
  );
}

/// One colour to choose, with its name below. The name says the same as the
/// colour, and the check says which one is chosen.
class SwatchTile extends StatelessWidget {
  const SwatchTile._({
    required this.name,
    required this.isChosen,
    required this.onTap,
    required this.size,
    required this.radius,
    required this.picture,
  });

  /// An accent as a dot.
  SwatchTile.dot({
    required String name,
    required Color color,
    required Color check,
    required bool isChosen,
    required VoidCallback onTap,
  }) : this._(
         name: name,
         isChosen: isChosen,
         onTap: onTap,
         size: _dot,
         radius: 20,
         picture: ColoredBox(
           color: color,
           child: isChosen ? _Check(check) : null,
         ),
       );

  /// A background as the top of a page: the hero with a card over its edge. A
  /// plain dot would look the same for all of them.
  SwatchTile.page({
    required String name,
    required Palette palette,
    required bool isChosen,
    required VoidCallback onTap,
  }) : this._(
         name: name,
         isChosen: isChosen,
         onTap: onTap,
         size: _page,
         radius: Radii.field,
         picture: _PagePicture(palette: palette, isChosen: isChosen),
       );

  /// To make an own colour, before there is one. As large as the others.
  const SwatchTile.none({
    required String name,
    required VoidCallback onTap,
    bool isPage = false,
  }) : this._(
         name: name,
         isChosen: false,
         onTap: onTap,
         size: isPage ? _page : _dot,
         radius: isPage ? Radii.field : 20,
         picture: const _Plus(),
       );

  static const _dot = Size.square(40);
  static const _page = Size(60, 46);

  final String name;
  final bool isChosen;
  final VoidCallback onTap;
  final Size size;
  final double radius;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    // The ring around the chosen one stands a little away from it.
    const ring = 5.0;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.categoryTile),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: size.width + 2 * ring,
                height: size.height + 2 * ring,
                padding: const EdgeInsets.all(ring),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius + ring),
                  border: Border.all(
                    width: 2,
                    color: isChosen
                        ? palette.link
                        : palette.link.withValues(alpha: 0),
                  ),
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(radius),
                    border: Border.all(color: palette.line),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: SizedBox.expand(child: picture),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                name,
                textAlign: TextAlign.center,
                style: styles.rowDetail.copyWith(
                  color: isChosen ? palette.ink : null,
                  fontWeight: isChosen ? FontWeight.w600 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PagePicture extends StatelessWidget {
  const _PagePicture({required this.palette, required this.isChosen});

  final Palette palette;
  final bool isChosen;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(gradient: palette.pageGradient(46)),
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 24,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: palette.heroGradient,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(9),
              ),
            ),
          ),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: 15,
          bottom: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: palette.line),
            ),
            child: isChosen ? _Check(palette.ink) : null,
          ),
        ),
      ],
    ),
  );
}

class _Check extends StatelessWidget {
  const _Check(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Center(
    child: LineIcon(AppIcon.check, size: 18, stroke: 2.6, color: color),
  );
}

class _Plus extends StatelessWidget {
  const _Plus();

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return ColoredBox(
      color: palette.field,
      child: Center(
        child: LineIcon(AppIcon.plus, size: 20, color: palette.ink),
      ),
    );
  }
}
