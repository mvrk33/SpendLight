import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/theme.dart';
import 'entry_layout.dart';
import 'fading_end.dart';

/// The page for an expense that is typed in one line, above the keyboard of the
/// phone.
class LineLayout extends StatelessWidget {
  const LineLayout({
    required this.title,
    required this.card,
    required this.field,
    required this.choices,
    this.top,
    this.message,
    this.button,
    super.key,
  });

  final String title;

  /// Above the card, where there is room.
  final Widget? top;

  /// The amount and what it leaves. Smaller where there is hardly room.
  final Widget Function({required bool isCompact}) card;

  /// Needs a [GlobalKey]: it moves when the phone is turned, and must not lose
  /// the keyboard.
  final Widget field;

  /// Everything that can be tapped.
  final Widget choices;

  /// Why something was not saved. Always in sight.
  final Widget? message;
  final Widget? button;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return AnnotatedRegion(
      value: barIconsFor(palette),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: palette.background),
          Material(
            type: MaterialType.transparency,
            child: SafeArea(
              bottom: false,
              child: EntryLayout.isBeside(context)
                  ? _beside(context)
                  : _stacked(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stacked(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final scale = math.max(
        MediaQuery.textScalerOf(context).scale(10) / 10,
        1.0,
      );
      // With the keyboard, there has to be room for the line and for what is
      // offered below it.
      final isCompact = size.maxHeight < 430 * scale.clamp(1, 1.4);
      final footer = _footer(context);
      final isTiny = size.maxHeight < 330 * scale.clamp(1, 1.6);
      return Column(
        children: [
          _title(context),
          Expanded(
            child: FadingEnd(
              child: SingleChildScrollView(
                child: _narrow(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (top case final top? when !isCompact)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                          child: top,
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          isCompact ? 2 : 6,
                          16,
                          isCompact ? 10 : 12,
                        ),
                        child: card(isCompact: isCompact),
                      ),
                      _side(field),
                      // Further down nobody would find it.
                      if (isTiny) footer,
                      choices,
                      SizedBox(height: footer is SizedBox ? _end(context) : 2),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (!isTiny) _narrow(footer),
        ],
      );
    },
  );

  Widget _beside(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 2,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _title(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 4, 12),
                child: card(isCompact: true),
              ),
            ],
          ),
        ),
      ),
      Expanded(
        flex: 3,
        child: Column(
          children: [
            Expanded(
              child: FadingEnd(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 8, bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_side(field), choices],
                  ),
                ),
              ),
            ),
            // Beside a keyboard there is only room for the line. Its large key
            // saves as well.
            if (MediaQuery.viewInsetsOf(context).bottom == 0) _footer(context),
          ],
        ),
      ),
    ],
  );

  Widget _side(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: child,
  );

  Widget _title(BuildContext context) => _narrow(
    // It is large already, and must stay on one line.
    MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
        child: SheetTitle(title, isRound: true),
      ),
    ),
  );

  /// A thumb does not reach across a tablet.
  Widget _narrow(Widget child) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: entryWidest),
      child: child,
    ),
  );

  Widget _footer(BuildContext context) => message == null && button == null
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.fromLTRB(16, 6, 16, _end(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [?message, ?button],
          ),
        );

  /// Clear of the buttons of the phone, and of the keyboard.
  double _end(BuildContext context) =>
      math.max(MediaQuery.paddingOf(context).bottom, 14);
}
