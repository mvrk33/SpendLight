import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/suggestions.dart';
import '../../domain/yearly_costs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Costs of a year ago that may come again soon, each with a goal to make of it.
/// Nothing at all while there are none.
class ComingCosts extends ConsumerWidget {
  const ComingCosts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final costs = ref.watch(comingUpProvider);
    if (costs.isEmpty) return const SizedBox.shrink();
    final texts = Texts.of(context);
    return Section(
      header: SectionHeader(
        title: texts.comingUp,
        link: texts.suggestionsStop,
        linkLabel: texts.suggestionStopLabel,
        opensPage: false,
        onLink: () async {
          final messenger = ScaffoldMessenger.of(context);
          final undo = await ref.read(suggestionActionsProvider).stop({
            SuggestionKind.yearly,
          });
          showUndo(messenger, texts, texts.suggestionsStopped, undo);
        },
      ),
      child: GroupedList(
        children: [
          for (final cost in costs) _Cost(cost, key: ValueKey(cost.about)),
        ],
      ),
    );
  }
}

class _Cost extends ConsumerWidget {
  const _Cost(this.cost, {super.key});

  final YearlyCost cost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final words = comingUpText(
      context,
      cost,
      ref.watch(moneyFormatProvider),
      today: ref.watch(todayProvider),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 10, 17, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(AppIcon.repeat, tint: MoneyTint.saving),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MoneyText(
                        words.title,
                        style: styles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      MoneyText(
                        words.reason,
                        style: styles.rowDetail.copyWith(height: 18 / 14),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: [
                    PillButton(
                      texts.yearlySave,
                      label: texts.comingSaveFor(cost.name),
                      // The sheet says that this is settled once it has saved.
                      onPressed: () => context.push('/goals/new', extra: cost),
                    ),
                    LinkButton(
                      texts.comingNo,
                      label: texts.comingNoTo(cost.name),
                      onPressed: () => ref
                          .read(suggestionActionsProvider)
                          .settleYearly(cost),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
