/// What the sheets of a month are made of.
library;

import 'package:material_ui/material_ui.dart';

import '../../ui/balanced_text.dart';
import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// Rows that belong together, on the ground that fields have too.
class SheetGroup extends StatelessWidget {
  const SheetGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Material(
      color: palette.field,
      borderRadius: BorderRadius.circular(Radii.key),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ColoredBox(
                  color: palette.line,
                  child: const SizedBox(height: 1),
                ),
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// One of several answers. A tap is all it takes.
class AnswerRow extends StatelessWidget {
  const AnswerRow({
    required this.icon,
    required this.text,
    required this.onTap,
    this.details,
    this.isChosen = false,
    super.key,
  });

  final AppIcon icon;
  final String text;
  final String? details;

  /// The answer that was given before.
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isChosen,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  LineIcon(icon, color: palette.link),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        Text(text, style: styles.rowTitle),
                        if (details case final details?)
                          Balanced(
                            child: Text(details, style: styles.rowDetail),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isChosen)
                    LineIcon(AppIcon.check, stroke: 2.4, color: palette.link)
                  else
                    LineIcon(AppIcon.next, size: 20, color: palette.quiet),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Something that is so or not, with a box to tick.
class TickRow extends StatelessWidget {
  const TickRow({
    required this.text,
    required this.isOn,
    required this.onChanged,
    this.details,
    this.end,
    super.key,
  });

  final String text;
  final Widget? details;

  /// At the end of the row, such as an amount.
  final Widget? end;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return CheckboxListTile(
      value: isOn,
      onChanged: (value) => onChanged(value!),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 16),
      horizontalTitleGap: 4,
      title: Text(text, style: styles.settingTitle),
      subtitle: details,
      secondary: end,
    );
  }
}
