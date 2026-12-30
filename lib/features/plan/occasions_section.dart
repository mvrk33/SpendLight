import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/festival_look.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';

/// Festivals, weddings and trips on the Plan page, the next one first. Finished
/// ones are folded away until someone wants to see them.
class OccasionsSection extends ConsumerStatefulWidget {
  const OccasionsSection({super.key});

  @override
  ConsumerState<OccasionsSection> createState() => _OccasionsSectionState();
}

class _OccasionsSectionState extends ConsumerState<OccasionsSection> {
  var _isOpen = false;

  Widget _row(OccasionView view) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final spent = format(view.sum.spent);
    final total = view.sum.budget ?? view.sum.planned;
    final money = total > 0
        ? texts.occasionSpentOf(spent, format(total))
        : view.sum.spent > 0
        ? texts.occasionSpentOnly(spent)
        : null;
    return ListRow(
      key: ValueKey(view.id),
      leading: switch (ref.watch(festivalMatchesProvider)?[view.id]) {
        final match? => FestivalTile(match.festival),
        null => IconTile(occasionIcon(view.row.kind)),
      },
      title: view.name,
      details: [
        if (!view.isDone)
          occasionWhen(
            texts,
            view.time(ref.watch(todayProvider)),
            length: view.length,
          ),
        ?money,
      ].join('\n'),
      trailing: const RowArrow(),
      onTap: () => context.push('/occasions/item/${view.id}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(occasionsProvider).value;
    // Nothing on the page depends on it, so it may come a moment later.
    if (all == null) return const SizedBox.shrink();
    final texts = Texts.of(context);
    final open = [
      for (final view in all)
        if (!view.isDone) view,
    ];
    final finished = all.sublist(open.length);
    void add() => context.push('/occasions/new');
    return Section(
      header: SectionHeader(
        title: texts.occasionsTitle,
        link: open.isEmpty ? null : texts.occasionAdd,
        linkIcon: AppIcon.plus,
        onLink: add,
      ),
      child: GroupedList(
        children: [
          if (open.isEmpty)
            ListRow(
              leading: const IconTile(AppIcon.fireworks),
              title: texts.occasionsEmpty,
              details: texts.occasionsEmptyBody,
              trailing: const RowArrow(),
              onTap: add,
            ),
          for (final view in open) _row(view),
          if (ref.watch(festivalListProvider).value case final list?
              when list.festivals.isNotEmpty)
            ListRow(
              leading: const IconTile(AppIcon.calendar),
              title: texts.occasionsAll,
              details: texts.occasionsAllBody(yearName(context, list.last)),
              trailing: const RowArrow(),
              onTap: () => context.push('/occasions'),
            ),
          if (finished.isNotEmpty)
            MergeSemantics(
              child: Semantics(
                expanded: _isOpen,
                child: ListRow(
                  leading: const IconTile(
                    AppIcon.check,
                    tint: MoneyTint.saving,
                  ),
                  title: texts.occasionsFinished(finished.length),
                  trailing: RotatedBox(
                    quarterTurns: _isOpen ? 2 : 0,
                    child: LineIcon(
                      AppIcon.down,
                      size: 20,
                      color: Palette.of(context).quiet,
                    ),
                  ),
                  onTap: () => setState(() => _isOpen = !_isOpen),
                ),
              ),
            ),
          if (_isOpen)
            for (final view in finished) _row(view),
        ],
      ),
    );
  }
}
