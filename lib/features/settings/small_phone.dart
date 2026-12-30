import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../ui/icons.dart';
import '../../ui/money_card.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';

/// A small picture of the Month screen: in the colours it would have, or with
/// the parts it would show. Says nothing to a screen reader, so the words are
/// beside it.
class SmallPhone extends StatelessWidget {
  const SmallPhone({
    required this.palette,
    required this.width,
    this.other,
    this.sections = const [MonthSection.bills, MonthSection.spending],
    this.isFolded = false,
    super.key,
  });

  final Palette palette;

  /// For the right half, when the phone decides between two.
  final Palette? other;
  final double width;
  final List<MonthSection> sections;

  /// Scrolled down a little, so that more of the parts below can be seen.
  final bool isFolded;

  /// How wide a phone is and how much of it is shown, and how round it is.
  static const _size = Size(390, 740);
  static const _corner = 54.0;

  static double cornerFor(double width) => width * _corner / _size.width;

  @override
  Widget build(BuildContext context) {
    Widget page(Palette palette) =>
        _Page(palette: palette, sections: sections, isFolded: isFolded);
    // Laid out as large as on a real phone, and then made small.
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          width: width,
          height: width * _size.height / _size.width,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: _size,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_corner),
                child: Stack(
                  children: [
                    page(palette),
                    if (other case final other?)
                      ClipPath(clipper: const _RightHalf(), child: page(other)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RightHalf extends CustomClipper<Path> {
  const _RightHalf();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width * 0.59, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(size.width * 0.41, size.height)
    ..close();

  @override
  bool shouldReclip(_RightHalf old) => false;
}

/// The page with bars for its words, in the measures of the real parts.
class _Page extends StatelessWidget {
  const _Page({
    required this.palette,
    required this.sections,
    required this.isFolded,
  });

  final Palette palette;
  final List<MonthSection> sections;
  final bool isFolded;

  static const _gap = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return ColoredBox(
      color: p.background,
      child: Stack(
        children: [
          Positioned(
            top: isFolded ? 118 : 88,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isFolded) ...[
                  _cards(p),
                  _gap,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (final icon in [
                        AppIcon.split,
                        AppIcon.bank,
                        AppIcon.fireworks,
                        AppIcon.flag,
                      ])
                        _tile(icon, 56, p.card),
                    ],
                  ),
                  _gap,
                ],
                for (final section in sections) ...[
                  ..._section(p, section),
                  _gap,
                ],
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: isFolded ? 108 : 84,
            child: ColoredBox(color: p.background, child: _title(p)),
          ),
          // The page fades out behind the bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 50,
            child: ColoredBox(color: p.background),
          ),
          Positioned(left: 14, right: 14, bottom: 14, child: _bar(p)),
        ],
      ),
    );
  }

  Widget _title(Palette p) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 32, 22, 0),
    child: Column(
      spacing: 12,
      children: [
        SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Line(p.ink, 120, 20),
              CircleAvatar(radius: 20, backgroundColor: p.card),
            ],
          ),
        ),
        if (isFolded)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [_Line(p.muted, 90), _Line(p.ink, 120, 20)],
          ),
      ],
    ),
  );

  /// What is left on the front card, with the bills and goals behind it.
  Widget _cards(Palette p) {
    final hero = p.hero;
    Widget behind(Color color, double inset, double top) => Positioned(
      top: top,
      left: inset,
      right: inset,
      height: 90,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(Radii.money),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_Line(p.coloured.ink, 70), _Line(p.coloured.ink, 90)],
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      height: 236,
      child: Stack(
        children: [
          behind(CardColours.goals, 20, 0),
          behind(CardColours.bills, 10, 42),
          Positioned.fill(
            top: 84,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: hero.background,
                borderRadius: BorderRadius.circular(Radii.money),
                // True black would not be told from the page.
                border: hero.background == p.background
                    ? Border.all(color: p.edge, width: 2)
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _Line(hero.muted, 110),
                  _Line(hero.ink, 190, 34),
                  Row(
                    spacing: 4,
                    children: [
                      Expanded(flex: 5, child: _Line(hero.fixed)),
                      Expanded(child: _Line(hero.want)),
                      Expanded(flex: 4, child: _Line(hero.light)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _section(Palette p, MonthSection section) => switch (section) {
    MonthSection.goals => [
      _card(p, [_row(p, AppIcon.plane, 110, end: _Line(p.setAside, 90, 34))]),
    ],
    MonthSection.festivals => [
      _header(p),
      _card(p, [_row(p, AppIcon.fireworks, 110, amount: 60)]),
    ],
    MonthSection.bills => [
      _header(p),
      _card(p, [
        for (final (icon, width) in [
          (AppIcon.wallet, 80.0),
          (AppIcon.wifi, 100.0),
        ])
          _row(
            p,
            icon,
            width,
            amount: 60,
            end: CircleAvatar(
              radius: 19,
              backgroundColor: p.tonal,
              child: LineIcon(AppIcon.check, size: 20, color: p.link),
            ),
          ),
      ]),
    ],
    MonthSection.limits => [
      _header(p),
      _card(p, [
        for (final (color, part) in [(p.need, 0.75), (p.want, 0.3)])
          Padding(
            padding: const EdgeInsets.all(14),
            child: Stack(
              children: [
                _Line(p.track, double.infinity, 10),
                FractionallySizedBox(
                  widthFactor: part,
                  child: _Line(color, double.infinity, 10),
                ),
              ],
            ),
          ),
      ]),
    ],
    MonthSection.spending => [
      _header(p),
      _card(p, [
        for (final (icon, width) in [
          (AppIcon.basket, 120.0),
          (AppIcon.fork, 90.0),
          (AppIcon.bus, 105.0),
        ])
          _row(p, icon, width, amount: 60),
      ]),
    ],
  };

  Widget _header(Palette p) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [_Line(p.ink, 120, 16), _Line(p.link, 60)],
    ),
  );

  Widget _card(Palette p, List<Widget> rows) => DecoratedBox(
    decoration: p.cardBox(radius: Radii.list),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: rows),
    ),
  );

  Widget _row(
    Palette p,
    AppIcon icon,
    double width, {
    double? amount,
    Widget? end,
  }) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
    child: Row(
      spacing: 12,
      children: [
        _tile(icon, IconTile.usual, p.field),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 9,
          children: [_Line(p.ink, width), _Line(p.muted, 60, 9)],
        ),
        const Spacer(),
        if (amount != null) _Line(p.ink, amount),
        ?end,
      ],
    ),
  );

  static Widget _tile(AppIcon icon, double size, Color color) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(size * 0.33),
    ),
    child: IconPicture(icon, size: size * 0.68),
  );

  /// The tabs on their floating card, with Add in the middle.
  Widget _bar(Palette p) {
    Widget tab(AppIcon icon, {bool isOpen = false}) => Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: isOpen ? p.tonal : null,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            IconPicture(icon),
            _Line(isOpen ? p.link : p.muted, 36, 8),
          ],
        ),
      ),
    );
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: p.barBox,
      child: Row(
        children: [
          tab(AppIcon.wallet, isOpen: true),
          tab(AppIcon.plane),
          Container(
            width: 58,
            height: 58,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(21),
            ),
            child: LineIcon(AppIcon.plus, size: 28, color: p.onAccent),
          ),
          tab(AppIcon.calendar),
          tab(AppIcon.grid),
        ],
      ),
    );
  }
}

/// Stands for words or an amount.
class _Line extends StatelessWidget {
  const _Line(this.color, [this.width = double.infinity, this.height = 13]);

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(height / 2),
    ),
  );
}
