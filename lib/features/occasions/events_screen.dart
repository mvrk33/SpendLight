import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/festivals.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/occasions.dart';
import '../../ui/balanced_text.dart';
import '../../ui/cards.dart';
import '../../ui/chip_label.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/festival_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/text_styles.dart';
import 'event_row.dart';

/// Every festival with its date, year by year, together with what the user has
/// planned.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  int? _year;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final years = ref.watch(eventYearsProvider);
    final year = years.contains(_year) ? _year : years.firstOrNull;
    final events = year == null ? null : ref.watch(eventsOfYearProvider(year));
    final groups = ref.watch(festivalGroupsProvider);
    final occasions = ref.watch(occasionsProvider);

    return HeroPage(
      title: texts.occasionsTitle,
      actions: [
        IconButton(
          onPressed: () => context.push('/occasions/new'),
          icon: const LineIcon(AppIcon.plus),
          tooltip: texts.occasionAdd,
        ),
      ],
      slivers: [
        if (occasions.hasError && !occasions.hasValue)
          SliverToBoxAdapter(
            child: ReadFailed(onRetry: () => ref.invalidate(occasionsProvider)),
          ),
        if (years.length > 1)
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(
                spacing: 8,
                children: [
                  for (final one in years)
                    ChoiceChip(
                      label: ChipLabel(yearName(context, one)),
                      selected: one == year,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _year = one),
                    ),
                ],
              ),
            ),
          ),
        if (events != null)
          SliverGroupedList(
            count: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return EventRow(
                event,
                key: ValueKey(
                  event.occasion?.id ??
                      '${event.festival!.key} ${event.date!.start}',
                ),
              );
            },
          )
        // Nobody's festivals, and nothing planned.
        else if (groups != null && occasions.hasValue)
          SliverToBoxAdapter(
            child: SurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Balanced(
                child: Text(
                  texts.festivalsNothing,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).bodySoft,
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: GroupedList(
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.repeat),
                  title: texts.festivalsFilled,
                  details: texts.festivalsFilledBody,
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: GroupedList(
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.sliders),
                  title: texts.festivalsWhose,
                  details: groups == null
                      ? null
                      : groups.isEmpty
                      ? texts.festivalsNobody
                      : [
                          for (final group in FestivalGroup.values)
                            if (groups.contains(group))
                              festivalGroupName(texts, group),
                        ].join(', '),
                  trailing: const RowArrow(),
                  onTap: () => context.push('/occasions/whose'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
