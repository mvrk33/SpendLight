import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/festivals.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/festival_look.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Whose festivals are listed.
class WhoseSheet extends ConsumerStatefulWidget {
  const WhoseSheet({super.key});

  @override
  ConsumerState<WhoseSheet> createState() => _WhoseSheetState();
}

class _WhoseSheetState extends ConsumerState<WhoseSheet> with SavesOnce {
  Set<FestivalGroup>? _chosen;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final chosen = _chosen ??= ref.watch(festivalGroupsProvider);
    if (chosen == null) return const SizedBox(height: 200);
    void want(FestivalGroup group, bool isWanted) => setState(
      () => _chosen = isWanted
          ? {...chosen, group}
          : ({...chosen}..remove(group)),
    );

    return SheetBody(
      title: texts.festivalsWhose,
      problem: saveError,
      button: MainButton(
        texts.save,
        onPressed: isSaving
            ? null
            : () => saveOnce(
                () => ref.read(settingsStoreProvider).setFestivalGroups(chosen),
              ),
      ),
      children: [
        Balanced(
          child: Text(
            texts.festivalsWhoseBody,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).label,
          ),
        ),
        // A chip has only one line, which large words would not fit on.
        if (hasLargeText(context))
          GroupedList(
            margin: EdgeInsets.zero,
            lineStart: 65,
            children: [
              for (final group in FestivalGroup.values)
                ListRow(
                  padding: const EdgeInsetsDirectional.only(start: 5, end: 17),
                  leading: CheckCircle(
                    isOn: chosen.contains(group),
                    label: festivalGroupName(texts, group),
                    onChanged: (isWanted) => want(group, isWanted),
                  ),
                  title: festivalGroupName(texts, group),
                  onTap: () => want(group, !chosen.contains(group)),
                ),
            ],
          )
        else
          Wrap(
            spacing: 8,
            children: [
              for (final group in FestivalGroup.values)
                FilterChip(
                  label: ChipLabel(festivalGroupName(texts, group)),
                  selected: chosen.contains(group),
                  onSelected: (isWanted) => want(group, isWanted),
                ),
            ],
          ),
      ],
    );
  }
}
