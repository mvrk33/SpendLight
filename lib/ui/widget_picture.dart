import 'package:material_ui/material_ui.dart';

import '../domain/quick_entry.dart';
import '../domain/widget_cards.dart';
import 'icons.dart';
import 'lamp_colours.dart';
import 'money_card.dart';
import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';

/// The grounds of the widgets, the same as in `widget_cards.xml` on Android.
/// They stay the same by day and by night, whatever the user has chosen.
abstract final class WidgetColours {
  static const blue = Color(0xFF4455D6);
  static const green = Color(0xFF0F7A55);
  static const orange = Color(0xFFC23A12);
  static const red = Color(0xFFA92440);
  static const navy = Color(0xFF26357A);
  static const teal = Color(0xFF0B7A86);
  static const brown = Color(0xFF8A5A0B);

  /// For the bars of what the money went to, in their order.
  static const bars = [orange, green, blue, red];

  /// Null for a white card, which is dark at night.
  static Color? of(WidgetKind kind) => switch (kind) {
    WidgetKind.today || WidgetKind.goals => green,
    WidgetKind.bill => orange,
    WidgetKind.occasion => red,
    WidgetKind.week => navy,
    WidgetKind.festivals || WidgetKind.slim => blue,
    WidgetKind.split => teal,
    WidgetKind.loan => brown,
    WidgetKind.quickAdd || WidgetKind.whereItWent => null,
  };
}

/// One of the small widgets about as the phone draws it, see `CardViews.kt`. Not
/// for reading: it stands for the widget itself, so it does not grow with the
/// text of the page, and a screen reader gets the words beside it.
class WidgetPicture extends StatelessWidget {
  const WidgetPicture(
    this.kind,
    this.card, {
    this.tiles = const [],
    this.other = '',
    super.key,
  });

  final WidgetKind kind;
  final WidgetCard card;

  /// What "Quick add" offers, with the word for everything else.
  final List<QuickTile> tiles;
  final String other;

  /// As large as on a phone with four places in a row.
  static Size sizeOf(WidgetKind kind) => switch (kind) {
    WidgetKind.goals || WidgetKind.festivals => const Size(340, 168),
    WidgetKind.whereItWent => const Size(340, 186),
    WidgetKind.quickAdd => const Size(340, 92),
    WidgetKind.slim => const Size(340, 84),
    _ => const Size(168, 168),
  };

  @override
  Widget build(BuildContext context) {
    final size = sizeOf(kind);
    final colour = WidgetColours.of(kind);
    final palette = Palette.of(context);
    final body = switch (kind) {
      WidgetKind.goals ||
      WidgetKind.festivals ||
      WidgetKind.whereItWent => _List(kind, card),
      WidgetKind.quickAdd => _Quick(tiles, other),
      WidgetKind.slim => _Slim(card),
      _ => _Small(card),
    };
    return ExcludeSemantics(
      child: IgnorePointer(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox.fromSize(
            size: size,
            child: MediaQuery.withNoTextScaling(
              child: colour == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(Radii.money),
                      ),
                      child: body,
                    )
                  : MoneyCard(
                      colour: colour,
                      padding: EdgeInsets.zero,
                      child: body,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

const _white = Color(0xFFFFFFFF);
const _soft = Color(0xE6FFFFFF);

/// Smaller rather than cut off, as on the phone.
class _Line extends StatelessWidget {
  const _Line(
    this.text, {
    required this.height,
    required this.size,
    this.weight = FontWeight.w400,
    this.color = _white,
    this.isEnd = false,
  });

  final String text;
  final double height;
  final double size;
  final FontWeight weight;
  final Color color;
  final bool isEnd;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: isEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: MoneyText(
        text,
        style: DefaultTextStyle.of(context).style.copyWith(
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: 1.25,
        ),
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar(
    this.part, {
    this.colour = LampColours.left,
    this.track = const Color(0x40FFFFFF),
  });

  final int part;
  final Color colour;
  final Color track;

  @override
  Widget build(BuildContext context) => Container(
    height: 7,
    alignment: AlignmentDirectional.centerStart,
    decoration: BoxDecoration(
      color: track,
      borderRadius: BorderRadius.circular(4),
    ),
    child: FractionallySizedBox(
      widthFactor: part / wholeBar,
      heightFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colour,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    ),
  );
}

Widget _pictureOf(String? name, double size) =>
    switch (AppIcon.values.asNameMap()[name]) {
      final icon? => IconPicture(icon, size: size),
      null => SizedBox.square(dimension: size),
    };

class _Small extends StatelessWidget {
  const _Small(this.card);

  final WidgetCard card;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned(top: 9, right: 12, child: _pictureOf(card.icon, 27)),
      Padding(
        padding: const EdgeInsets.fromLTRB(15, 12, 15, 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 34),
              child: _Line(card.title, height: 19, size: 13.5),
            ),
            _Big(card, height: 38, size: 29),
            if (card.week.isNotEmpty)
              Expanded(child: _Week(card.week))
            else ...[
              if (card.line.isNotEmpty)
                _Line(card.line, height: 19, size: 13, color: _soft),
              const Spacer(),
              if (card.bar case final bar?) _Bar(bar),
              if (card.foot.isNotEmpty) ...[
                const SizedBox(height: 5),
                _Line(card.foot, height: 18, size: 12.5, color: _soft),
              ],
              if (card.tap case final tap?)
                Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: _white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 7,
                    children: [
                      LineIcon(AppIcon.check, size: 17, color: Palette.day.ink),
                      Flexible(
                        child: _Line(
                          tap.label,
                          height: 24,
                          size: 14.5,
                          weight: FontWeight.w600,
                          color: Palette.day.ink,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _Big extends StatelessWidget {
  const _Big(this.card, {required this.height, required this.size});

  final WidgetCard card;
  final double height;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.copyWith(
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: card.isOver ? Palette.header.over : _white,
    );
    return SizedBox(
      height: height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: !card.hasUnit
            ? MoneyText(card.big, style: style)
            : Text.rich(
                TextSpan(
                  children: [
                    for (final (:text, :isNumber) in numbersIn(card.big))
                      TextSpan(
                        text: text,
                        style: isNumber
                            ? null
                            : const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                      ),
                  ],
                ),
                style: style,
              ),
      ),
    );
  }
}

/// "35 days" as "35" and " days". Without a number it stays whole and large.
List<({String text, bool isNumber})> numbersIn(String text) {
  final digits = RegExp(r'\d+');
  if (!digits.hasMatch(text)) return [(text: text, isNumber: true)];
  final parts = <({String text, bool isNumber})>[];
  text.splitMapJoin(
    digits,
    onMatch: (match) {
      parts.add((text: match[0]!, isNumber: true));
      return '';
    },
    onNonMatch: (rest) {
      if (rest.isNotEmpty) parts.add((text: rest, isNumber: false));
      return '';
    },
  );
  return parts;
}

class _Week extends StatelessWidget {
  const _Week(this.bars);

  final List<({String name, int height, bool isToday})> bars;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (:name, :height, :isToday) in bars)
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FractionallySizedBox(
                    // A day without anything keeps its place.
                    heightFactor: height < 90 ? 0.09 : height / wholeBar,
                    child: Container(
                      width: 13,
                      decoration: BoxDecoration(
                        color: isToday
                            ? LampColours.left
                            : const Color(0x66FFFFFF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              _Line(name, height: 16, size: 11, isEnd: false),
            ],
          ),
        ),
    ],
  );
}

class _List extends StatelessWidget {
  const _List(this.kind, this.card);

  final WidgetKind kind;
  final WidgetCard card;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final isWhite = kind == WidgetKind.whereItWent;
    final ink = isWhite ? palette.ink : _white;
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 12, 17, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Line(
            card.title,
            height: 22,
            size: 15,
            weight: FontWeight.w600,
            color: ink,
          ),
          if (card.line.isNotEmpty)
            _Line(card.line, height: 20, size: 13, color: ink),
          for (final (index, row) in card.rows.indexed)
            Expanded(
              child: Row(
                spacing: 10,
                children: [
                  _pictureOf(row.icon, isWhite ? 26 : 32),
                  Expanded(
                    child: switch (kind) {
                      WidgetKind.goals => Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 3,
                        children: [
                          Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: _Line(
                                  row.name,
                                  height: 19,
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              Expanded(
                                child: _Line(
                                  row.end,
                                  height: 18,
                                  size: 13,
                                  isEnd: true,
                                ),
                              ),
                            ],
                          ),
                          _Bar(row.bar ?? 0),
                        ],
                      ),
                      WidgetKind.festivals => Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _Line(
                                  row.name,
                                  height: 20,
                                  size: 14.5,
                                  weight: FontWeight.w600,
                                ),
                                _Line(
                                  row.detail,
                                  height: 17,
                                  size: 12.5,
                                  color: _soft,
                                ),
                              ],
                            ),
                          ),
                          _Line(
                            row.end,
                            height: 20,
                            size: 15,
                            weight: FontWeight.w700,
                            color: row.isWish ? LampColours.left : _white,
                          ),
                        ],
                      ),
                      _ => Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            flex: 9,
                            child: _Line(
                              row.name,
                              height: 19,
                              size: 13.5,
                              weight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                          Expanded(
                            flex: 10,
                            child: _Bar(
                              row.bar ?? 0,
                              colour: WidgetColours
                                  .bars[index % WidgetColours.bars.length],
                              track: palette.track,
                            ),
                          ),
                          Expanded(
                            flex: 7,
                            child: _Line(
                              row.end,
                              height: 19,
                              size: 13.5,
                              weight: FontWeight.w700,
                              color: ink,
                              isEnd: true,
                            ),
                          ),
                        ],
                      ),
                    },
                  ),
                ],
              ),
            ),
          if (card.foot.isNotEmpty)
            _Line(card.foot, height: 18, size: 12.5, color: ink),
        ],
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick(this.tiles, this.other);

  final List<QuickTile> tiles;
  final String other;

  @override
  Widget build(BuildContext context) {
    final ink = Palette.of(context).ink;
    Widget tile(Widget child, Color ground, String label) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 3,
          children: [
            Container(
              width: 52,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ground,
                borderRadius: BorderRadius.circular(15),
              ),
              child: child,
            ),
            _Line(label, height: 16, size: 11.5, color: ink),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          for (final (index, one) in tiles.indexed)
            tile(
              _pictureOf(one.icon, 32),
              WidgetColours.bars[index % WidgetColours.bars.length].withValues(
                alpha: 0.16,
              ),
              one.label,
            ),
          tile(
            const LineIcon(AppIcon.plus, size: 24, color: _white),
            WidgetColours.blue,
            other,
          ),
        ],
      ),
    );
  }
}

class _Slim extends StatelessWidget {
  const _Slim(this.card);

  final WidgetCard card;

  @override
  Widget build(BuildContext context) {
    Widget button(AppIcon icon, Color ground, Color ink) => Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(15),
      ),
      child: LineIcon(icon, size: 22, color: ink),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        spacing: 9,
        children: [
          _pictureOf(card.icon, 42),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Line(card.title, height: 18, size: 13),
                _Big(card, height: 32, size: 25),
              ],
            ),
          ),
          button(AppIcon.table, const Color(0x33FFFFFF), _white),
          button(AppIcon.plus, LampColours.left, const Color(0xFF1F1A17)),
        ],
      ),
    );
  }
}
