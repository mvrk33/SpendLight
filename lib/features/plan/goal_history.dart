import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';

final _historyProvider = StreamProvider.autoDispose
    .family<List<GoalEvent>, String>(
      (ref, id) => ref.watch(goalStoreProvider).watchHistory(id),
    );

/// Everything that went into a goal and out of it, the newest first. The latest
/// few, until all are asked for.
class GoalHistory extends ConsumerStatefulWidget {
  const GoalHistory({required this.goalId, super.key});

  final String goalId;

  @override
  ConsumerState<GoalHistory> createState() => _GoalHistoryState();
}

class _GoalHistoryState extends ConsumerState<GoalHistory> {
  static const _few = 5;

  var _showsAll = false;

  Future<void> _remove(GoalEvent event) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final amount = ref.read(moneyFormatProvider)(event.amount);
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) {
        // A second tap must not close the page below.
        void close(bool answer) {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.pop(context, answer);
          }
        }

        return AlertDialog(
          scrollable: true,
          title: Text(_nameOf(texts, event)),
          content: MoneyText('$amount\n${fullDate(context, event.day)}'),
          actions: [
            TextButton(onPressed: () => close(false), child: Text(texts.close)),
            TextButton(onPressed: () => close(true), child: Text(texts.delete)),
          ],
        );
      },
    );
    if (isSure != true) return;
    try {
      await store.removeMoves([event.id]);
    } on NotEnoughInGoalException {
      messenger.showSnackBar(SnackBar(content: Text(texts.goalMoveSpent)));
      return;
    }
    showUndo(
      messenger,
      texts,
      texts.goalMoveRemoved,
      () => store.restoreMoves([event.id]),
    );
  }

  static String _nameOf(Texts texts, GoalEvent event) => switch (event.kind) {
    GoalEventKind.setAside => texts.goalSetAside,
    GoalEventKind.takeOut => texts.goalTakenOut,
    GoalEventKind.moneyBack => texts.moneyBack,
    _ => event.name.isEmpty ? texts.goalPurchase : event.name,
  };

  static Widget _tileOf(GoalEventKind kind) => switch (kind) {
    GoalEventKind.setAside => const IconTile(
      AppIcon.plus,
      tint: MoneyTint.saving,
    ),
    GoalEventKind.moneyBack => const IconTile(
      AppIcon.incoming,
      tint: MoneyTint.saving,
    ),
    GoalEventKind.takeOut => const IconTile(AppIcon.minus),
    GoalEventKind.expense => const IconTile(AppIcon.bag),
    GoalEventKind.bill ||
    GoalEventKind.openBill => const IconTile(AppIcon.receipt),
  };

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(_historyProvider(widget.goalId)).value;
    if (events == null || events.isEmpty) return const SliverToBoxAdapter();
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final isCut = !_showsAll && events.length > _few;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(
            title: texts.goalHistory,
            link: isCut ? texts.seeAll : null,
            linkLabel: '${texts.seeAll}: ${texts.goalHistory}',
            opensPage: false,
            onLink: () => setState(() => _showsAll = true),
          ),
        ),
        SliverGroupedList(
          count: isCut ? _few : events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            final day = fullDate(context, event.day);
            return ListRow(
              key: ValueKey(event.id),
              leading: _tileOf(event.kind),
              title: _nameOf(texts, event),
              details: event.kind == GoalEventKind.openBill
                  ? texts.goalStillToPay(day)
                  : day,
              amount: event.isIn
                  ? '+${format(event.amount)}'
                  : format(-event.amount),
              onTap: switch (event.kind) {
                GoalEventKind.expense => () => context.push(
                  '/entry/${event.id}',
                ),
                GoalEventKind.setAside ||
                GoalEventKind.takeOut => () => _remove(event),
                _ => null,
              },
            );
          },
        ),
      ],
    );
  }
}
