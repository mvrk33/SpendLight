import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/calendar.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/festival_look.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';

/// The festivals of a month that are planned, and those that were paid for the
/// last time. "Kept aside" is only said of money that is in a goal. Not there
/// while there is nothing.
class FestivalsSection extends ConsumerWidget {
  const FestivalsSection({
    required this.period,
    required this.isNow,
    super.key,
  });

  final Period period;
  final bool isNow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(festivalsOfMonthProvider(period));
    if (events.isEmpty) return const SizedBox.shrink();
    final texts = Texts.of(context);
    return Section(
      header: SectionHeader(
        title: isNow
            ? texts.monthFestivals
            : texts.monthFestivalsIn(shortMonthName(context, period)),
        link: texts.occasionsAll,
        onLink: () => context.push('/occasions'),
      ),
      child: GroupedList(
        children: [
          for (final event in events)
            _Row(
              event,
              key: ValueKey(
                event.occasion?.id ??
                    '${event.festival!.key} ${event.date!.start}',
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row(this.event, {super.key});

  final DatedEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DatedEvent(:festival, :date, :occasion, :last, :time) = event;
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    final (String? amount, String? note, Color? colour) = switch (occasion) {
      final view? => _planned(context, ref, view),
      null when last != null => (
        format(last.sum.spent),
        texts.festivalLikeLast,
        palette.link,
      ),
      null => (null, texts.festivalPlan, palette.link),
    };
    final row = ListRow(
      leading: festival == null
          ? IconTile(occasionIcon(occasion!.row.kind))
          : FestivalTile(festival),
      title: occasion?.name ?? festivalName(texts, festival!.key)!,
      details: [
        occasion == null ||
                festival != null && occasion.row.startDay == date?.start
            ? festivalDay(
                context,
                festival!,
                date!,
                planned: switch (occasion?.row) {
                  final row? => (start: row.startDay, end: row.endDay),
                  null => null,
                },
              )
            : daysOf(context, occasion.row.startDay, occasion.row.endDay),
        if (time != null)
          occasionWhen(
            texts,
            time,
            length: occasion?.length ?? date!.end.daysSince(date.start) + 1,
          ),
      ].join('\n'),
      amount: amount,
      note: note,
      noteColour: colour,
      onTap: () => context.push(pathOfEvent(ref, event)),
    );
    if (occasion == null || !_canKeep(ref, occasion)) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 9),
            child: LinkButton(
              texts.festivalKeep,
              label: texts.keepTitle(occasion.name),
              icon: AppIcon.flag,
              color: palette.savingInk,
              onPressed: () =>
                  context.push('/occasions/item/${occasion.id}/keep'),
            ),
          ),
        ),
      ],
    );
  }

  /// What is really set aside, or else only what is planned.
  (String?, String?, Color?) _planned(
    BuildContext context,
    WidgetRef ref,
    OccasionView view,
  ) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    if (ref.watch(keptForProvider)[view.id] case final kept?) {
      return (format(kept), texts.festivalKept, palette.savingInk);
    }
    final total = view.sum.budget ?? view.sum.planned;
    return total > 0
        ? (format(total), texts.occasionCostPlan, null)
        : (null, texts.occasionCostNoAmount, null);
  }

  /// Whether something is still needed that is not set aside yet.
  bool _canKeep(WidgetRef ref, OccasionView view) =>
      ref.watch(wantsFestivalHelpProvider) &&
      event.time?.phase != OccasionPhase.past &&
      (stillNeeded(view) ?? 1) > (ref.watch(keptForProvider)[view.id] ?? 0);
}
