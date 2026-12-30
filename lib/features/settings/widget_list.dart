import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_widget/home_widget.dart';
import '../../domain/widget_cards.dart';
import '../../l10n/app_localizations.dart';
import '../../state/home_widget.dart';
import '../../state/occasions.dart';
import '../../state/widget_cards.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'widget_samples.dart';

const _icons = {
  WidgetKind.today: AppIcon.wallet,
  WidgetKind.bill: AppIcon.calendar,
  WidgetKind.quickAdd: AppIcon.bag,
  WidgetKind.goals: AppIcon.plane,
  WidgetKind.occasion: AppIcon.fireworks,
  WidgetKind.week: AppIcon.bars,
  WidgetKind.festivals: AppIcon.star,
  WidgetKind.whereItWent: AppIcon.search,
  WidgetKind.split: AppIcon.split,
  WidgetKind.loan: AppIcon.bank,
  WidgetKind.slim: AppIcon.cash,
};

/// Puts one on the home screen, after asking which occasion it is for.
void _add(BuildContext context, WidgetRef ref, WidgetKind kind) {
  final hasSeveral =
      kind == WidgetKind.occasion &&
      (ref.read(occasionsProvider).value ?? const []).any((o) => !o.isDone);
  if (hasSeveral) {
    context.push('/settings/widget/occasion');
  } else {
    ref.read(homeWidgetProvider)?.addCard(kind).ignore();
  }
}

/// All the smaller widgets, each with a way to put it on the home screen. A tap
/// on the name shows what it looks like.
class WidgetList extends ConsumerWidget {
  const WidgetList(this.status, {super.key});

  final HomeWidgetStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    // Read in time, for the button of the one for an occasion.
    final occasions = ref.watch(occasionsProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupedList(
          children: [
            for (final kind in WidgetKind.values)
              if (widgetNames(texts, kind) case (:final name, :final about))
                ListRow(
                  key: ValueKey(kind),
                  leading: IconTile(_icons[kind]!),
                  title: name,
                  details: about,
                  minHeight: 64,
                  trailing: status.canAdd
                      ? PillButton(
                          texts.widgetAdd,
                          label: '$name: ${texts.homeWidgetAdd}',
                          isNarrow: true,
                          onPressed: () => _add(context, ref, kind),
                        )
                      : const RowArrow(),
                  trailingWidth: status.canAdd
                      ? PillButton.narrowWidthOf(context, texts.widgetAdd)
                      : null,
                  onTap: () =>
                      context.push('/settings/widget/look/${kind.name}'),
                ),
          ],
        ),
        // Said above when there is no other widget yet.
        if (!status.canAdd && status.isUsed)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
            child: Balanced(
              child: Text(
                texts.homeWidgetByHand,
                style: TextStyles.of(context).rowDetail,
              ),
            ),
          ),
        if (status.occasions.isNotEmpty) ...[
          const SizedBox(height: 14),
          GroupedList(
            lineStart: GroupedList.settingLine,
            children: [
              for (final MapEntry(key: widget, value: chosen)
                  in status.occasions.entries)
                SettingRow(
                  key: ValueKey(widget),
                  icon: AppIcon.calendar,
                  title: texts.widgetOccasion,
                  value:
                      occasions
                          .where((o) => o.id == chosen)
                          .firstOrNull
                          ?.name ??
                      texts.widgetNextOne,
                  onTap: () =>
                      context.push('/settings/widget/occasion?for=$widget'),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// What one of them looks like, with made-up amounts.
class WidgetSampleSheet extends ConsumerWidget {
  const WidgetSampleSheet(this.kind, {super.key});

  final WidgetKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final (:name, :about) = widgetNames(texts, kind);
    final canAdd = ref.watch(homeWidgetStatusProvider).value?.canAdd ?? false;
    ref.watch(occasionsProvider);
    return SheetBody(
      title: name,
      button: canAdd
          ? MainButton(
              texts.homeWidgetAdd,
              onPressed: () {
                final router = GoRouter.of(context);
                closeSheet(context);
                if (kind == WidgetKind.occasion) {
                  router.push('/settings/widget/occasion');
                } else {
                  ref.read(homeWidgetProvider)?.addCard(kind).ignore();
                }
              },
            )
          : null,
      children: [
        Balanced(
          child: Text(
            about,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).label,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: WidgetSample(kind, format: ref.watch(sampleFormatProvider)),
        ),
        if (!canAdd)
          Balanced(
            child: Text(
              texts.homeWidgetByHand,
              textAlign: TextAlign.center,
              style: TextStyles.of(context).bodySoft,
            ),
          ),
      ],
    );
  }
}
