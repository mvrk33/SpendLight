import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'field_label.dart';

/// A field that opens a list to choose from, right on top of it.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.chosen,
    required this.choices,
    required this.onChanged,
    this.helper,
    this.problem,
    super.key,
  });

  /// The page stays in sight behind a long list. Half of a choice is cut off then,
  /// so that nobody takes the ones above it for all.
  static const _longest = 8 + 7.5 * kMinInteractiveDimension;

  final String label;

  /// The field is empty while this is not one of the [choices].
  final T chosen;
  final List<(T, Widget)> choices;

  /// Null while it cannot be changed.
  final ValueChanged<T>? onChanged;

  /// Below the field, as long as nothing is wrong.
  final String? helper;

  /// What is wrong with it, below the field.
  final String? problem;

  Future<void> _open(BuildContext context) async {
    final field = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    var place = Rect.zero;
    // The field moves when the keyboard goes away, and the list goes with it.
    RelativeRect placeNow() {
      if (field.attached) {
        place =
            field.localToGlobal(Offset.zero, ancestor: overlay) & field.size;
      }
      return RelativeRect.fromRect(place, Offset.zero & overlay.size);
    }

    // Or it would come back after the choice, for a field that was left.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    // In a record, because null can be a choice and also means none was made.
    final picked = await showMenu<(T,)>(
      context: context,
      positionBuilder: (_, _) => placeNow(),
      constraints: BoxConstraints.tightFor(width: field.size.width),
      menuPadding: EdgeInsets.zero,
      semanticLabel: label,
      clipBehavior: Clip.antiAlias,
      items: [
        _Choices(
          choices: choices,
          chosen: chosen,
          // What the menu leaves free around it.
          longest: min(_longest, overlay.size.height - 100),
        ),
      ],
    );
    if (picked != null && context.mounted) onChanged!(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final name = choices
        .where((choice) => choice.$1 == chosen)
        .map((choice) => choice.$2)
        .firstOrNull;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onChanged != null,
        child: InkWell(
          onTap: onChanged == null ? null : () => _open(context),
          borderRadius: BorderRadius.circular(Radii.field),
          child: InputDecorator(
            isEmpty: name == null,
            decoration: InputDecoration(
              label: FieldLabel(label),
              helperText: helper,
              helperMaxLines: 8,
              errorText: problem,
              errorMaxLines: 3,
              enabled: onChanged != null,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.bodyLarge,
                    child: name ?? const SizedBox.shrink(),
                  ),
                ),
                LineIcon(
                  AppIcon.down,
                  size: 20,
                  color: Palette.of(context).muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// All choices in one, because the menu itself cannot show a scrollbar.
class _Choices<T> extends PopupMenuEntry<(T,)> {
  const _Choices({
    required this.choices,
    required this.chosen,
    required this.longest,
  });

  final List<(T, Widget)> choices;
  final T chosen;
  final double longest;

  @override
  double get height => longest;

  @override
  bool represents((T,)? value) => false;

  @override
  State<_Choices<T>> createState() => _ChoicesState<T>();
}

class _ChoicesState<T> extends State<_Choices<T>> {
  final _scroll = ScrollController();
  final _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chosen.currentContext case final chosen? when chosen.mounted) {
        Scrollable.ensureVisible(chosen, alignment: 0.5);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: widget.longest),
    child: RawScrollbar(
      controller: _scroll,
      thumbVisibility: true,
      thumbColor: Palette.of(context).quiet,
      thickness: 4,
      radius: const Radius.circular(2),
      crossAxisMargin: 4,
      mainAxisMargin: Radii.tile,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (value, name) in widget.choices)
              ColoredBox(
                key: value == widget.chosen ? _chosen : null,
                color: value == widget.chosen
                    ? Theme.of(context).highlightColor
                    : Colors.transparent,
                child: PopupMenuItem(
                  value: (value,),
                  child: Semantics(
                    selected: value == widget.chosen,
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(child: name),
                        if (value == widget.chosen)
                          const LineIcon(AppIcon.check, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
