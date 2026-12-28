import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'money_tint.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What is still to come this month, beside each other and scrolling sideways.
/// Large text puts the tiles below each other.
class ComingUpStrip extends StatefulWidget {
  const ComingUpStrip({required this.children, this.empty, super.key});

  /// Each a [ComingUpTile]. One with a key folds away when it is left out, and
  /// the others move up.
  final List<Widget> children;

  /// Takes the place of the tiles once the last one has gone.
  final Widget? empty;

  @override
  State<ComingUpStrip> createState() => _ComingUpStripState();
}

typedef _Slot = ({Widget child, bool isGone});

class _ComingUpStripState extends State<ComingUpStrip> {
  late List<_Slot> _slots = _present;

  List<_Slot> get _present => [
    for (final child in widget.children) (child: child, isGone: false),
  ];

  @override
  void didUpdateWidget(ComingUpStrip old) {
    super.didUpdateWidget(old);
    final before = _slots;
    _slots = _present;
    if (MediaQuery.disableAnimationsOf(context)) return;
    final keys = {for (final child in widget.children) child.key};
    // Those that are gone stay behind the one they followed until they have
    // folded away.
    Key? follows;
    for (final slot in before) {
      final key = slot.child.key;
      if (key != null && !keys.contains(key)) {
        final at = _slots.indexWhere((s) => s.child.key == follows);
        _slots.insert(at + 1, (child: slot.child, isGone: true));
      }
      follows = key;
    }
  }

  void _remove(Key? key) => setState(() {
    _slots = [
      for (final slot in _slots)
        if (!slot.isGone || slot.child.key != key) slot,
    ];
  });

  @override
  Widget build(BuildContext context) {
    if (_slots.isEmpty) return widget.empty ?? const SizedBox.shrink();
    final isLarge = hasLargeText(context);
    final gap = isLarge ? 10.0 : 9.0;
    EdgeInsetsGeometry space({bool before = false, bool after = false}) =>
        isLarge
        ? EdgeInsets.only(top: before ? gap : 0, bottom: after ? gap : 0)
        : EdgeInsetsDirectional.only(
            start: before ? gap : 0,
            end: after ? gap : 0,
          );

    final tiles = <Widget>[];
    var hasStarted = false;
    for (final (index, slot) in _slots.indexed) {
      final isGone = slot.isGone;
      tiles.add(
        _Folding(
          key: slot.child.key ?? ValueKey(index),
          isGone: isGone,
          axis: isLarge ? Axis.vertical : Axis.horizontal,
          onGone: () => _remove(slot.child.key),
          child: Padding(
            // The space of one that goes away goes with it.
            padding: space(
              before: hasStarted,
              after:
                  isGone &&
                  !hasStarted &&
                  _slots.skip(index).any((slot) => !slot.isGone),
            ),
            child: slot.child,
          ),
        ),
      );
      hasStarted = hasStarted || !isGone;
    }
    return isLarge
        ? Padding(
            padding: cardMargin,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: tiles,
            ),
          )
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            // For the shadows of the tiles.
            clipBehavior: Clip.none,
            padding: cardMargin,
            child: Row(children: tiles),
          );
  }
}

/// Folds its child away once it [isGone], after a moment in which the check on
/// its button can be seen.
class _Folding extends StatefulWidget {
  const _Folding({
    required this.isGone,
    required this.axis,
    required this.onGone,
    required this.child,
    super.key,
  });

  final bool isGone;
  final Axis axis;
  final VoidCallback onGone;
  final Widget child;

  @override
  State<_Folding> createState() => _FoldingState();
}

class _FoldingState extends State<_Folding>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
        value: 1,
      )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed) widget.onGone();
      });
  late final Animation<double> _size = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.7, curve: Curves.easeInOutCubic),
  );

  @override
  void didUpdateWidget(_Folding old) {
    super.didUpdateWidget(old);
    if (widget.isGone == old.isGone) return;
    if (widget.isGone) {
      _controller.reverse();
    } else {
      // Undo brought it back.
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: widget.isGone,
    child: IgnorePointer(
      ignoring: widget.isGone,
      child: AnimatedBuilder(
        animation: _size,
        builder: (context, child) {
          final size = _size.value;
          final isSideways = widget.axis == Axis.horizontal;
          return ClipRect(
            // The shadow lies outside of it.
            clipBehavior: size < 1 ? Clip.hardEdge : Clip.none,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              widthFactor: isSideways ? size : null,
              heightFactor: isSideways ? 1 : size,
              child: Opacity(opacity: size, child: child),
            ),
          );
        },
        child: widget.child,
      ),
    ),
  );
}

/// One bill that is still to be paid, or the salary while it is not in yet.
class ComingUpTile extends StatelessWidget {
  const ComingUpTile({
    required this.icon,
    required this.name,
    required this.details,
    required this.amount,
    required this.action,
    required this.onAction,
    this.actionLabel,
    this.tint = MoneyTint.need,
    this.isDone = false,
    this.onTap,
    super.key,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String name;

  /// When it is due.
  final String details;

  /// Written by a `MoneyFormat`.
  final String amount;

  /// On the button, such as "Mark paid".
  final String action;

  /// The button for a screen reader, with the [name] in it.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Shows a check on the button.
  final bool isDone;

  /// Opens the bill.
  final VoidCallback? onTap;

  static const _width = 166.0;
  static const _height = 104.0;

  /// Wide enough for ten lakh beside "Mark paid". A longer amount shrinks.
  static const _widest = 250.0;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final button = PillButton(
      action,
      label: actionLabel,
      isNarrow: !isLarge,
      isDone: isDone,
      onPressed: onAction,
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: isLarge ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: styles.sized(styles.rowTitle, 16, line: 19),
        ),
        Text(
          details,
          maxLines: isLarge ? 3 : 1,
          overflow: TextOverflow.ellipsis,
          style: styles.rowDetail,
        ),
      ],
    );
    final money = MoneyText(amount, style: styles.rowMoney.stretched(104));

    return SurfaceCard(
      radius: Radii.tile,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.tile),
        child: isLarge
            ? Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [words, money],
                    ),
                    button,
                  ],
                ),
              )
            : ConstrainedBox(
                constraints: BoxConstraints.tightFor(
                  // Somewhat larger text needs somewhat more room.
                  height:
                      _height +
                      (styles.isTall ? 5 : 0) +
                      math.max(MediaQuery.textScalerOf(context).scale(45), 45) -
                      45,
                ).copyWith(minWidth: _width, maxWidth: _widest),
                child: IntrinsicWidth(
                  child: Padding(
                    // The button is 38 high, and 48 to the touch.
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      13,
                      12,
                      10,
                      5,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // The tile is as wide as this needs. A long name is
                        // cut instead.
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Row(
                            spacing: 4,
                            children: [
                              Expanded(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: money,
                                ),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 114,
                                ),
                                child: button,
                              ),
                            ],
                          ),
                        ),
                        Positioned.fill(
                          bottom: null,
                          child: Row(
                            spacing: 9,
                            children: [
                              IconTile(icon, tint: tint),
                              Expanded(child: words),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
