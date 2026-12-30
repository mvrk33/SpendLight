import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'large_text.dart';
import 'money_card.dart';
import 'palette.dart';
import 'text_styles.dart';
import 'theme.dart';

enum MainButtonKind {
  /// What the page is for. One on a page.
  primary,

  /// Puts money away for goals.
  setAside,

  /// The other thing that can be done, next to one of the above.
  outline,
}

/// The large button of a page or sheet, as wide as it can be. Small buttons are
/// a [PillButton] or [LinkButton].
class MainButton extends StatelessWidget {
  const MainButton(
    this.text, {
    required this.onPressed,
    this.kind = MainButtonKind.primary,
    this.height = 52,
    super.key,
  });

  final String text;
  final VoidCallback? onPressed;
  final MainButtonKind kind;

  /// 56 when it stays at the bottom of a page.
  final double height;

  // Little, so that two of them fit beside each other on a small phone.
  static const _side = 12.0;

  /// As wide as its words on one line.
  double _leastWidth(BuildContext context) =>
      widthOfText(
        context,
        text,
        TextStyles.of(context).mainButton,
      ).ceilToDouble() +
      2 * _side;

  @override
  Widget build(BuildContext context) {
    final size = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, height)),
      padding: WidgetStatePropertyAll(
        const EdgeInsets.symmetric(horizontal: _side, vertical: 8),
      ),
    );
    final label = Text(
      text,
      textAlign: TextAlign.center,
      // With the margins of a page. A button beside another one has room for
      // its words, see [TwoButtons].
      textScaler: scalerForWholeWords(
        context,
        text,
        TextStyles.of(context).mainButton,
        width: MediaQuery.widthOf(context) - 2 * 22 - 2 * _side,
        isOneLine: true,
      ),
    );
    return SizedBox(
      width: double.infinity,
      child: switch (kind) {
        MainButtonKind.primary => FilledButton(
          onPressed: onPressed,
          style: size,
          child: label,
        ),
        MainButtonKind.setAside => FilledButton(
          onPressed: onPressed,
          style: size.merge(setAsideButton(context)),
          child: label,
        ),
        MainButtonKind.outline => OutlinedButton(
          onPressed: onPressed,
          style: size,
          child: label,
        ),
      },
    );
  }
}

/// A smaller choice beside the main one, as at the bottom of a goal. With large
/// text the main one goes on top, and so it does where a long word of some
/// language would be broken.
class TwoButtons extends StatelessWidget {
  const TwoButtons({
    required this.other,
    required this.main,
    this.sharesWhenLarge,
    super.key,
  });

  final MainButton other;
  final MainButton main;

  /// How much of the width each one gets with large text, for short words that
  /// have room beside each other even then.
  final ({int other, int main})? sharesWhenLarge;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final shares = hasLargeText(context)
          ? sharesWhenLarge
          : (other: 124, main: 216);
      final room = constraints.maxWidth - _gap;
      final first = other._leastWidth(context);
      final second = main._leastWidth(context);
      if (shares == null || first + second > room) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            main,
            const SizedBox(height: _gap),
            other,
          ],
        );
      }
      final usual = room * shares.other / (shares.other + shares.main);
      return Row(
        spacing: _gap,
        children: [
          SizedBox(
            width: usual.clamp(first, math.max(first, room - second)),
            child: other,
          ),
          Expanded(child: main),
        ],
      );
    },
  );
}

/// A small button on a card, such as "Mark paid". Once it [isDone] it shows a
/// check instead of its words, and keeps its size.
class PillButton extends StatelessWidget {
  const PillButton(
    this.text, {
    required this.onPressed,
    this.label,
    this.isDone = false,
    this.isNarrow = false,
    super.key,
  });

  final String text;

  /// For a screen reader, when the words do not say what they are about.
  final String? label;
  final VoidCallback? onPressed;
  final bool isDone;

  /// For small tiles, where every pixel counts.
  final bool isNarrow;

  /// How wide one with [text] is on one line, to choose a layout that has the
  /// room.
  static double widthOf(BuildContext context, String text) =>
      widthOfText(context, text, TextStyles.of(context).smallButton) +
      2 * tonalButtonSide;

  /// The same for one that [isNarrow].
  static double narrowWidthOf(BuildContext context, String text) => math.max(
    _narrowLeast,
    widthOfText(context, text, _narrowText(context)) + 2 * _narrowSide,
  );

  static const _narrowLeast = 48.0;
  static const _narrowSide = 11.0;

  static TextStyle _narrowText(BuildContext context) =>
      TextStyles.of(context).smallButton.copyWith(fontSize: 14.5);

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    var style = tonalButton(context);
    if (isNarrow) {
      style = style.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(_narrowLeast, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: _narrowSide, vertical: 6),
        ),
        textStyle: WidgetStatePropertyAll(_narrowText(context)),
      );
    }
    if (isDone) {
      style = style.copyWith(
        backgroundColor: WidgetStatePropertyAll(palette.check),
        foregroundColor: WidgetStatePropertyAll(palette.onCheck),
      );
    }
    Widget words = Text(
      text,
      semanticsLabel: label,
      textAlign: TextAlign.center,
    );
    // Smaller rather than on two lines, where long words have no room.
    if (isNarrow) words = FittedBox(fit: BoxFit.scaleDown, child: words);
    return FilledButton(
      onPressed: isDone ? null : onPressed,
      style: style,
      child: !isDone
          ? words
          : Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, alwaysIncludeSemantics: true, child: words),
                const LineIcon(AppIcon.check, size: 18),
              ],
            ),
    );
  }
}

/// Words that open or do something, with an icon in front or an arrow behind.
class LinkButton extends StatelessWidget {
  const LinkButton(
    this.text, {
    required this.onPressed,
    this.label,
    this.icon,
    this.hasArrow = false,
    this.color,
    this.isQuiet = false,
    this.start = 8,
    this.end = 8,
    super.key,
  });

  final String text;

  /// For a screen reader, when the words do not say what they are about.
  final String? label;
  final AppIcon? icon;
  final bool hasArrow;

  /// Another colour than that of links, such as mint for setting aside.
  final Color? color;

  /// Softer than usual, for what is less important than its neighbours.
  final bool isQuiet;

  /// How far the words are from the edges that react to a touch.
  final double start;
  final double end;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? (isQuiet ? Palette.of(context).muted : null);
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.only(start: start, end: end),
        ),
        foregroundColor: color == null ? null : WidgetStatePropertyAll(color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            LineIcon(icon, size: iconSizeBeside(context, 18)),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              semanticsLabel: label,
              style: isQuiet
                  ? const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)
                  : null,
            ),
          ),
          if (hasArrow) ...[
            const SizedBox(width: 3),
            LineIcon(AppIcon.next, size: iconSizeBeside(context, 18)),
          ],
        ],
      ),
    );
  }
}

/// Ticks something off with one touch. It turns green, and what it stands beside
/// then goes away. The words of [label] are for a screen reader, and show after a
/// long press.
class TickButton extends StatelessWidget {
  const TickButton({
    required this.label,
    required this.onPressed,
    this.isDone = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        enabled: !isDone && onPressed != null,
        label: label,
        child: InkResponse(
          onTap: isDone ? null : onPressed,
          radius: 24,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDone ? CardColours.goals : palette.tonal,
                ),
                child: LineIcon(
                  AppIcon.check,
                  size: 21,
                  color: isDone ? const Color(0xFFFFFFFF) : palette.link,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round check, for a bill that is taken along or not.
class CheckCircle extends StatelessWidget {
  const CheckCircle({
    required this.isOn,
    required this.label,
    required this.onChanged,
    super.key,
  });

  final bool isOn;

  /// What it is about, for a screen reader.
  final String label;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final onChanged = this.onChanged;
    final canChange = onChanged != null;
    return Semantics(
      container: true,
      checked: isOn,
      enabled: canChange,
      label: label,
      child: InkResponse(
        onTap: canChange ? () => onChanged(!isOn) : null,
        radius: 24,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOn
                    ? palette.check.withValues(alpha: canChange ? 1 : 0.5)
                    : palette.check.withValues(alpha: 0),
                border: isOn
                    ? null
                    : Border.all(
                        color: canChange ? palette.quiet : palette.line,
                        width: 2,
                      ),
              ),
              child: isOn
                  ? LineIcon(AppIcon.check, size: 18, color: palette.onCheck)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
