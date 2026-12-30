import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/festival_look.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';

/// One day in the list of all dates.
class EventRow extends ConsumerWidget {
  const EventRow(this.event, {super.key});

  final DatedEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    final DatedEvent(:festival, :date, :occasion, :last, :time) = event;
    final planned = occasion?.sum.budget ?? occasion?.sum.planned ?? 0;
    final better = occasion == null
        ? null
        : ref.watch(betterDateProvider(occasion.id));
    final isPast = time?.phase == OccasionPhase.past;

    final (note, colour) = occasion != null
        ? (
            occasion.isDone ||
                    (isPast || planned == 0) && occasion.sum.spent > 0
                ? texts.occasionSpentOnly(format(occasion.sum.spent))
                : planned > 0
                ? texts.festivalPlannedFor(format(planned))
                : texts.occasionCostPlan,
            palette.savingInk,
          )
        : last != null
        ? (texts.occasionCostLast(format(last.sum.spent)), palette.muted)
        : (
            festival!.isRare && time?.phase != OccasionPhase.running
                ? texts.festivalSave
                : texts.festivalPlan,
            palette.link,
          );

    return ListRow(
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
        if (isPast) occasionWhen(texts, time!, length: occasion?.length ?? 1),
        if (better != null)
          texts.festivalMove(
            occasion!.name,
            festivalDay(context, festival!, better),
          ),
      ].join('\n'),
      amount: switch (time) {
        (phase: OccasionPhase.ahead, :final days) => texts.festivalInDays(days),
        (phase: OccasionPhase.running, days: _) => occasionWhen(
          texts,
          time,
          length: occasion?.length ?? date!.end.daysSince(date.start) + 1,
        ),
        _ => null,
      },
      note: note,
      noteColour: colour,
      onTap: () => context.push(pathOfEvent(ref, event)),
    );
  }
}
