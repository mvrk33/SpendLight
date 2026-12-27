import 'package:material_ui/material_ui.dart';

import 'large_text.dart';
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

  @override
  Widget build(BuildContext context) {
    final size = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: kind == MainButtonKind.outline ? 16 : 24,
          vertical: 8,
        ),
      ),
    );
    final label = Text(text, textAlign: TextAlign.center);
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
/// text the main one goes on top.
class TwoButtons extends StatelessWidget {
  const TwoButtons({required this.other, required this.main, super.key});

  final Widget other;
  final Widget main;

  @override
  Widget build(BuildContext context) => hasLargeText(context)
      ? Column(
          mainAxisSize: MainAxisSize.min,
          children: [main, const SizedBox(height: 10), other],
        )
      : Row(
          children: [
            Expanded(flex: 124, child: other),
            const SizedBox(width: 10),
            Expanded(flex: 216, child: main),
          ],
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

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    var style = tonalButton(context);
    if (isNarrow) {
      style = style.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 38)),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 11),
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyles.of(context).smallButton.copyWith(fontSize: 14.5),
        ),
      );
    }
    if (isDone) {
      style = style.copyWith(
        backgroundColor: WidgetStatePropertyAll(palette.check),
        foregroundColor: WidgetStatePropertyAll(palette.onCheck),
      );
    }
    final words = Text(
      text,
      semanticsLabel: label,
      textAlign: TextAlign.center,
    );
    return FilledButton(
      onPressed: isDone ? null : onPressed,
      style: style,
      child: !isDone
          ? words
          : Stack(
              alignment: Alignment.center,
              children: [
                Opacity(opacity: 0, alwaysIncludeSemantics: true, child: words),
                const Icon(Icons.check_rounded, size: 20),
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
    this.colour,
    this.weight,
    super.key,
  });

  final String text;

  /// For a screen reader, when the words do not say what they are about.
  final String? label;
  final Widget? icon;
  final bool hasArrow;

  /// Another colour than that of links, such as mint for setting aside.
  final Color? colour;

  /// Lighter than usual for what is less important than its neighbours.
  final FontWeight? weight;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(start: 8, end: 8),
      ),
      foregroundColor: colour == null ? null : WidgetStatePropertyAll(colour),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final icon?) ...[
          IconTheme.merge(data: const IconThemeData(size: 18), child: icon),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
            semanticsLabel: label,
            style: TextStyle(fontWeight: weight),
          ),
        ),
        if (hasArrow) ...[
          const SizedBox(width: 1),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ],
    ),
  );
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
                  ? Icon(Icons.check_rounded, size: 20, color: palette.onCheck)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
