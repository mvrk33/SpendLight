import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'balanced_text.dart';
import 'money_card.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';
import 'theme.dart';

/// A coloured page with a picture and a few words, and below them a sheet with
/// what to do. For the welcome, and for what is asked once after it.
class RoomSheet extends StatelessWidget {
  const RoomSheet({
    required this.picture,
    required this.title,
    required this.text,
    required this.children,
    this.above,
    super.key,
  });

  final Widget picture;
  final String title;
  final String text;

  /// One quiet line at the top.
  final String? above;

  /// On the sheet, below each other.
  final List<Widget> children;

  static const _widest = 440.0;

  @override
  Widget build(BuildContext context) {
    final page = Palette.of(context);
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final isBeside = size.width > size.height && size.height < 560;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final end = math.max(padding.bottom + 10, 20.0);

    final words = HeroColours(
      child: Builder(
        builder: (context) {
          final styles = TextStyles.of(context);
          return Center(
            heightFactor: isBeside ? null : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _widest),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (above case final above?) ...[
                      Text(
                        above,
                        textAlign: TextAlign.center,
                        style: styles.body,
                      ),
                      const SizedBox(height: 22),
                    ],
                    // Smaller where the buttons would be out of sight.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            size.height *
                            (isBeside ? 0.4 : 0.25) /
                            scale.clamp(1, 1.5),
                      ),
                      child: FittedBox(fit: BoxFit.scaleDown, child: picture),
                    ),
                    const SizedBox(height: 22),
                    Semantics(
                      header: true,
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.4,
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          style: styles.lockTitle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Balanced(
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: styles.label.copyWith(color: styles.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    final sheet = Material(
      color: page.background,
      shape: isBeside ? null : page.sheetShape,
      child: Center(
        heightFactor: isBeside ? null : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _widest),
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, isBeside ? 20 : 28, 24, end),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );

    return AnnotatedRegion(
      value: barIconsFor(page.hero),
      child: WaveGround(
        child: isBeside
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _half(
                    words,
                    EdgeInsets.only(
                      top: padding.top + 10,
                      left: padding.left,
                      bottom: end,
                    ),
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: page.background,
                      child: Row(
                        children: [
                          _half(
                            sheet,
                            EdgeInsets.only(
                              top: padding.top,
                              right: padding.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : LayoutBuilder(
                builder: (context, box) => ColoredBox(
                  color: const Color(0x00000000),
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: box.maxHeight,
                        minWidth: box.maxWidth,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: padding.top + 12),
                          words,
                          Padding(
                            padding: const EdgeInsets.only(top: 26),
                            child: sheet,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  /// Beside the other, in the middle of its height.
  Widget _half(Widget child, EdgeInsets padding) => Expanded(
    child: LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(box.maxHeight - padding.vertical, 0),
          ),
          child: Align(heightFactor: 1, child: child),
        ),
      ),
    ),
  );
}

/// An icon on a soft disc, on a coloured page.
class RoomDisc extends StatelessWidget {
  const RoomDisc({required this.child, this.size = 100, super.key});

  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0x2EFFFFFF),
    ),
    child: child,
  );
}
