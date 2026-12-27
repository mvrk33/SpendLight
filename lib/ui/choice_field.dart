import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';

/// A field that opens a list to choose from, right on top of it.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    required this.label,
    required this.chosen,
    required this.choices,
    required this.onChanged,
    this.helper,
    super.key,
  });

  final String label;

  /// The field is empty while this is not one of the [choices].
  final T chosen;
  final List<(T, Widget)> choices;

  /// Null while it cannot be changed.
  final ValueChanged<T>? onChanged;

  /// Below the field.
  final String? helper;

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
      // The page stays in sight behind a long list.
      constraints: BoxConstraints(
        minWidth: field.size.width,
        maxWidth: field.size.width,
        maxHeight: 400,
      ),
      // Scrolls to it.
      initialValue: (chosen,),
      semanticLabel: label,
      clipBehavior: Clip.antiAlias,
      items: [
        for (final (value, name) in choices)
          PopupMenuItem(
            value: (value,),
            child: Semantics(
              selected: value == chosen,
              child: Row(
                spacing: 12,
                children: [
                  Expanded(child: name),
                  if (value == chosen) const LineIcon(AppIcon.check, size: 20),
                ],
              ),
            ),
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
              labelText: label,
              helperText: helper,
              helperMaxLines: 8,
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
