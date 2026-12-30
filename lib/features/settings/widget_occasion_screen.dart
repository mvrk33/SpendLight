import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/widget_cards.dart';
import '../../l10n/app_localizations.dart';
import '../../state/home_widget.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';

/// Which festival or trip a widget shows.
class WidgetOccasionScreen extends ConsumerWidget {
  const WidgetOccasionScreen({required this.widget, super.key});

  /// The number that Android gave the widget. Null for one that is to be added.
  final int? widget;

  Future<void> _choose(BuildContext context, WidgetRef ref, String? id) async {
    final phone = ref.read(homeWidgetProvider);
    final container = ProviderScope.containerOf(context);
    if (context.canPop()) context.pop();
    try {
      if (widget case final widget?) {
        await phone?.chooseOccasion(widget, id);
        container.invalidate(homeWidgetStatusProvider);
      } else {
        await phone?.addCard(WidgetKind.occasion, occasion: id);
      }
    } on Object {
      // The widget stays as it is, and can be chosen for again.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final today = ref.watch(todayProvider);
    final views = ref.watch(occasionsProvider).value;
    final occasions = ref.watch(homeWidgetStatusProvider).value?.occasions;
    final chosen = occasions?[widget];
    final offered = [
      for (final view in views ?? const <OccasionView>[])
        if (!view.isDone && !view.isOver(today)) view,
    ];

    Widget row({
      required String? id,
      required AppIcon icon,
      required String title,
      required String details,
    }) {
      final isChosen =
          chosen != null &&
          (id == null
              ? !offered.any((view) => view.id == chosen)
              : id == chosen);
      return Semantics(
        inMutuallyExclusiveGroup: true,
        selected: isChosen,
        child: ListRow(
          leading: IconTile(icon),
          title: title,
          details: details,
          trailing: SizedBox(
            width: 22,
            child: isChosen
                ? LineIcon(
                    AppIcon.check,
                    size: 22,
                    color: Palette.of(context).link,
                  )
                : null,
          ),
          onTap: () => _choose(context, ref, id),
        ),
      );
    }

    return HeroPage(
      title: texts.widgetWhich,
      slivers: [
        if (views != null)
          SliverList.list(
            children: [
              const SizedBox(height: 18),
              GroupedList(
                children: [
                  row(
                    id: null,
                    icon: AppIcon.repeat,
                    title: texts.widgetNextOne,
                    details: texts.widgetNextOneHint,
                  ),
                  for (final view in offered)
                    row(
                      id: view.id,
                      icon: occasionIcon(view.row.kind),
                      title: view.name,
                      details: fullDate(context, view.row.startDay),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
