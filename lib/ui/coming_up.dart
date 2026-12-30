import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'money_tint.dart';
import 'surfaces.dart';
import 'palette.dart';
import 'text_styles.dart';

/// What is still to come this month, one below the other.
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
    final gap = isLarge ? 10.0 : 0.0;
    EdgeInsets space({bool before = false, bool after = false}) =>
        EdgeInsets.only(top: before ? gap : 0, bottom: after ? gap : 0);

    final tiles = <Widget>[];
    var hasStarted = false;
    for (final (index, slot) in _slots.indexed) {
      final isGone = slot.isGone;
      tiles.add(
        _Folding(
          key: slot.child.key ?? ValueKey(index),
          isGone: isGone,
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
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: tiles,
    );
    return isLarge
        ? Padding(padding: cardMargin, child: rows)
        : SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: rows,
          );
  }
}

/// Folds its child away once it [isGone], after a moment in which the check on
/// its button can be seen.
class _Folding extends StatefulWidget {
  const _Folding({
    required this.isGone,
    required this.onGone,
    required this.child,
    super.key,
  });

  final bool isGone;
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
          return ClipRect(
            clipBehavior: size < 1 ? Clip.hardEdge : Clip.none,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: size,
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
    this.needsYou = false,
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

  /// On the button with large text, such as "Mark paid".
  final String action;

  /// The button for a screen reader, with the [name] in it.
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Shows a check on the button.
  final bool isDone;

  /// The [details] stand out, as for a bill that is late.
  final bool needsYou;

  /// Opens the bill.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    // Words where there is a whole line for them, and else a tick.
    final button = isLarge
        ? PillButton(
            action,
            label: actionLabel,
            isDone: isDone,
            onPressed: onAction,
          )
        : TickButton(
            label: actionLabel ?? action,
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
          maxLines: isLarge ? 3 : 2,
          overflow: TextOverflow.ellipsis,
          style: needsYou
              ? styles.rowDetail.copyWith(
                  color: Palette.of(context).over,
                  fontWeight: FontWeight.w600,
                )
              : styles.rowDetail,
        ),
      ],
    );
    final money = MoneyText(amount, style: styles.rowMoney);

    if (isLarge) {
      return SurfaceCard(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.card),
          child: Padding(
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
          ),
        ),
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.card),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(13, 5, 8, 5),
          child: Row(
            children: [
              IconTile(icon, tint: tint),
              const SizedBox(width: 12),
              Expanded(child: words),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.widthOf(context) * 0.36,
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: money),
              ),
              const SizedBox(width: 6),
              button,
            ],
          ),
        ),
      ),
    );
  }
}
