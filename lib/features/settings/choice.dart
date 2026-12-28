import 'package:material_ui/material_ui.dart';

import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/palette.dart';
import '../../ui/scripts.dart';
import '../../ui/text_styles.dart';

/// One of a few, of which exactly one is chosen, as a row of a [GroupedList].
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.name,
    required this.isChosen,
    required this.onTap,
    this.details,
    this.language,
    super.key,
  });

  final String name;

  /// Below the name.
  final String? details;

  /// Of the [name], for a screen reader, if that is not the one of the page.
  final String? language;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: InkWell(
        onTap: onTap,
        borderRadius: GroupedList.cornersOf(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(17, 9, 17, 9),
            child: Row(
              spacing: 14,
              children: [
                ChoiceDot(isChosen: isChosen),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        locale: language == null ? null : Locale(language!),
                        style: language == null
                            ? styles.settingTitle
                            : styles.settingTitle.writtenIn(
                                Script.of(language!),
                              ),
                      ),
                      if (details case final details?)
                        Text(details, style: styles.rowDetail),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Marks the one that is chosen, by a check as well as by its colour.
class ChoiceDot extends StatelessWidget {
  const ChoiceDot({required this.isChosen, super.key});

  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isChosen ? palette.check : null,
        border: isChosen ? null : Border.all(color: palette.quiet, width: 2),
      ),
      child: isChosen
          ? LineIcon(AppIcon.check, size: 14, stroke: 3, color: palette.onCheck)
          : null,
    );
  }
}
