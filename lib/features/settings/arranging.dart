import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// Says where something ended up after it was moved, for people who do not see
/// it jump. Until then it says [usual], so that nothing below it moves.
class MovedNote extends StatelessWidget {
  const MovedNote(this.moved, {required this.usual, super.key});

  final String? moved;
  final String usual;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: moved != null,
    child: Text(moved ?? usual, style: TextStyles.of(context).bodySoft),
  );
}

/// A name with its controls, which move below it where they would leave it too
/// little room.
class ArrangeRow extends StatelessWidget {
  const ArrangeRow({
    required this.name,
    this.controls = const [],
    this.icon,
    this.hint,
    super.key,
  });

  final String name;
  final String? hint;
  final AppIcon? icon;
  final List<Widget> controls;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final hint = this.hint;
    final icon = this.icon;
    final isBelow = controls.length > 1 && hasLargeText(context);
    final label = Row(
      spacing: 12,
      children: [
        if (icon != null) IconTile(icon, tint: MoneyTint.need),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WholeWords(
                name,
                styles.rowTitle,
                child: Text(name, style: styles.rowTitle),
              ),
              if (hint != null)
                Balanced(child: Text(hint, style: styles.rowDetail)),
            ],
          ),
        ),
      ],
    );
    final buttons = Row(mainAxisSize: MainAxisSize.min, children: controls);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 57),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          icon == null ? 18 : 13,
          7,
          5,
          7,
        ),
        child: isBelow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: label,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: buttons,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: label),
                  const SizedBox(width: 6),
                  buttons,
                ],
              ),
      ),
    );
  }
}

/// At the end of a page on which something can be arranged.
class UsualLayoutButton extends StatelessWidget {
  const UsualLayoutButton({required this.onPressed, super.key});

  /// Null when nothing was changed.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: LinkButton(
        Texts.of(context).layoutUsual,
        icon: AppIcon.undo,
        onPressed: onPressed,
      ),
    ),
  );
}
