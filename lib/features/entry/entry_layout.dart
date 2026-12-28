import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../ui/beam.dart';
import '../../ui/keypad.dart';
import '../../ui/large_text.dart';
import '../../ui/money_card.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/theme.dart';
import 'amount_head.dart';
import 'fading_end.dart';

/// Puts the parts of the page for an expense where there is room for them.
///
/// Usually the amount stands on a card, and everything to tap below it, with the
/// keypad always in reach. Where that is too high, the amount
/// scrolls along. On its side a phone has the keypad on the left and the rest on
/// the right.
class EntryLayout extends StatelessWidget {
  const EntryLayout({
    required this.title,
    required this.head,
    required this.fields,
    required this.keypad,
    this.actions = const [],
    this.message,
    this.button,
    this.isKeypadFolded = false,
    this.onScroll,
    super.key,
  });

  final String title;

  /// At the other end of the row with the title.
  final List<Widget> actions;

  final Widget head;

  /// Needs a [GlobalKey], because it moves when the room changes. The note in it
  /// would lose the keyboard it has just opened.
  final Widget fields;

  /// It hides behind the keyboard of the phone.
  final Widget keypad;

  /// Why something was not saved. Always in sight.
  final Widget? message;
  final Widget? button;

  /// Makes room for all categories once the amount is there. Never where the
  /// keypad stands beside them.
  final bool isKeypadFolded;

  /// Somebody looks for what is further down.
  final VoidCallback? onScroll;

  /// Whether the smaller parts of the design are needed for all categories to
  /// show above the keypad.
  static bool isCompact(BuildContext context, {required bool hasButton}) =>
      _room(context, hasButton: hasButton) < 776;

  /// Whether the amount has to be smaller as well.
  static bool hasSmallAmount(BuildContext context, {required bool hasButton}) =>
      isBeside(context) ||
      // The keys are lower above a button.
      _room(context, hasButton: hasButton) < (hasButton ? 860 : 820);

  /// What is there for the usual parts. Large text needs more for the same.
  static double _room(BuildContext context, {required bool hasButton}) =>
      _height(context) - (hasButton ? 64 : 0) - 120 * (_scale(context) - 1);

  /// A button takes the room of a row of keys.
  static bool hasLowKeys(BuildContext context, bool hasButton) => hasButton;

  /// Whether one line below the bar has to do, so that the names of the first
  /// categories are in sight.
  static bool isShort(BuildContext context) => isBeside(context)
      ? MediaQuery.sizeOf(context).height < 385
      : _height(context) < (hasLargeText(context) ? 1000 : 575);

  /// Between the clock and the buttons of the phone. A keyboard changes nothing
  /// about it.
  static double _height(BuildContext context) =>
      MediaQuery.sizeOf(context).height -
      MediaQuery.viewPaddingOf(context).vertical;

  static double _scale(BuildContext context) =>
      math.max(MediaQuery.textScalerOf(context).scale(10) / 10, 1);

  /// Whether the keypad stands beside the rest. The amount then has the place of
  /// the title.
  static bool isBeside(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return screen.width >= 600 && screen.height < 560;
  }

  /// What the card needs around the amount.
  static const _cardRoom = 26.0;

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
              child: isBeside(context) ? _beside(context) : _stacked(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stacked(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final scale = _scale(context);
      final isSmall = hasSmallAmount(context, hasButton: button != null);
      final keys = isKeypadFolded
          ? 0.0
          : math.max(
              _keypadHeight(context) - MediaQuery.viewInsetsOf(context).bottom,
              0.0,
            );
      final below = keys + (button == null ? 0 : 52 + 12);
      final top =
          48 * scale.clamp(1, 1.5) +
          AmountHead.amountHeight(context, isCompact: isSmall) +
          Beam.height +
          AmountHead.wordsHeight(context, isShort: isShort(context)) +
          15 +
          _cardRoom;
      // Enough for the day, the hint, and two rows of categories.
      final hasRoom = size.maxHeight - below - top >= 205 * scale.clamp(1, 2);
      if (hasRoom) {
        return CustomMultiChildLayout(
          delegate: _Above(gap: isSmall ? 4 : 8),
          children: [
            LayoutId(id: _Part.title, child: _title(context)),
            LayoutId(id: _Part.head, child: _head),
            LayoutId(
              id: _Part.sheet,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  // Without the keys all stays up at the amount.
                  mainAxisSize: isKeypadFolded
                      ? MainAxisSize.max
                      : MainAxisSize.min,
                  children: [
                    Flexible(
                      fit: isKeypadFolded ? FlexFit.tight : FlexFit.loose,
                      child: _Scrolled(
                        onScroll: onScroll,
                        child: FadingEnd(
                          child: SingleChildScrollView(child: _narrow(fields)),
                        ),
                      ),
                    ),
                    _footer(context),
                  ],
                ),
              ),
            ),
          ],
        );
      }
      // In half a screen not even the keypad can stay.
      final isTiny = size.maxHeight - below < 48 * scale + 200;
      return Column(
        children: [
          _title(context),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: _Scrolled(
                onScroll: onScroll,
                child: FadingEnd(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _head,
                        const SizedBox(height: 8),
                        Material(
                          type: MaterialType.transparency,
                          child: Column(
                            children: [
                              _narrow(fields),
                              if (isTiny) _footer(context),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!isTiny)
            DecoratedBox(
              decoration: BoxDecoration(color: Palette.of(context).background),
              child: Material(
                type: MaterialType.transparency,
                child: _footer(context),
              ),
            ),
        ],
      );
    },
  );

  Widget _beside(BuildContext context) {
    final palette = Palette.of(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 11,
          child: HeroColours(
            child: ColoredBox(
              color: palette.hero.background,
              child: LayoutBuilder(
                builder: (context, size) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: size.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Stack(
                          children: [
                            Semantics(
                              header: true,
                              label: title,
                              child: RepaintBoundary(child: head),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: SheetTitle('', actions: actions),
                            ),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.only(bottom: _end(context, 3)),
                          child: _keypad(context, inset),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 13,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                Expanded(
                  child: FadingEnd(child: SingleChildScrollView(child: fields)),
                ),
                // Beside a keyboard there is only room for the note and what is
                // offered for it. The button is back when that is done.
                if (message != null || button != null && inset == 0)
                  Padding(
                    padding: EdgeInsets.only(bottom: _end(context, 12)),
                    child: _message(context, hasButton: inset == 0),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The only part that is painted again for each key.
  Widget get _head => _narrow(
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: MoneyCard(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
        child: RepaintBoundary(child: head),
      ),
    ),
  );

  Widget _title(BuildContext context) => _narrow(
    // It is large already, and must stay on one line.
    MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SheetTitle(title, actions: actions),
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

  Widget _footer(BuildContext context) => _narrow(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder(
          tween: Tween<double>(
            end: isKeypadFolded ? _keypadHeight(context) : 0,
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          builder: (context, folded, _) => _keypad(
            context,
            math.max(folded, MediaQuery.viewInsetsOf(context).bottom),
          ),
        ),
        _message(context),
        SizedBox(
          height: _end(
            context,
            isCompact(context, hasButton: button != null) ? 8 : 21,
          ),
        ),
      ],
    ),
  );

  Widget _message(BuildContext context, {bool hasButton = true}) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (message case final message?)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: message,
        ),
      if (button case final button? when hasButton)
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 0),
          child: button,
        ),
    ],
  );

  /// Clear of the buttons of the phone.
  double _end(BuildContext context, double least) =>
      math.max(MediaQuery.paddingOf(context).bottom, least);

  Widget _keypad(BuildContext context, double inset) => ClipRect(
    child: _Behind(
      hidden: inset,
      child: ExcludeSemantics(
        excluding: inset > 0,
        child: Padding(
          padding: EdgeInsets.fromLTRB(11, _above(context), 11, 0),
          child: keypad,
        ),
      ),
    ),
  );

  double _above(BuildContext context) =>
      isCompact(context, hasButton: button != null) ? 3 : 7;

  double _keypadHeight(BuildContext context) =>
      Keypad.heightIn(context, isLow: hasLowKeys(context, button != null)) +
      _above(context) +
      21;
}

/// Tells when somebody looks for what is further down.
class _Scrolled extends StatelessWidget {
  const _Scrolled({required this.onScroll, required this.child});

  final VoidCallback? onScroll;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      NotificationListener<UserScrollNotification>(
        onNotification: (moved) {
          if (moved.metrics.axis == Axis.vertical &&
              moved.direction == ScrollDirection.reverse) {
            onScroll?.call();
          }
          return false;
        },
        child: child,
      );
}

enum _Part { title, head, sheet }

/// The sheet is as high as its content and stands at the bottom. The amount is
/// in the middle of what is left above it.
class _Above extends MultiChildLayoutDelegate {
  _Above({required this.gap});

  /// The least between the amount and the sheet.
  final double gap;

  @override
  void performLayout(Size size) {
    final wide = BoxConstraints(minWidth: size.width, maxWidth: size.width);
    final title = layoutChild(_Part.title, wide).height;
    final head = layoutChild(_Part.head, wide).height;
    final room = math.max(size.height - title - head, 0.0);
    final sheet = layoutChild(
      _Part.sheet,
      wide.copyWith(maxHeight: math.max(room - gap, 0)),
    ).height;
    positionChild(_Part.title, Offset.zero);
    positionChild(
      _Part.head,
      Offset(0, title + math.max(room - sheet - gap, 0) / 2),
    );
    positionChild(_Part.sheet, Offset(0, size.height - sheet));
  }

  @override
  bool shouldRelayout(_Above old) => old.gap != gap;
}

/// Lets the keyboard of the phone slide over its child from below: what is
/// [hidden] takes no room any more. The rest of the page then only moves once
/// the keyboard is higher than the child.
class _Behind extends SingleChildRenderObjectWidget {
  const _Behind({required this.hidden, required super.child});

  final double hidden;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBehind(hidden);

  @override
  void updateRenderObject(BuildContext context, _RenderBehind renderObject) =>
      renderObject.hidden = hidden;
}

class _RenderBehind extends RenderProxyBox {
  _RenderBehind(this._hidden);

  double _hidden;
  set hidden(double value) {
    if (value == _hidden) return;
    _hidden = value;
    markNeedsLayout();
  }

  double _shown(double height) => math.max(height - _hidden, 0);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(child.size.width, _shown(child.size.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final whole = child!.getDryLayout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
    );
    return constraints.constrain(Size(whole.width, _shown(whole.height)));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _shown(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _shown(super.computeMaxIntrinsicHeight(width));
}
