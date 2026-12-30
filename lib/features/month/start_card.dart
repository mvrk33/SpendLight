import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/month_starter.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// Everything there is to do when a month starts, on one card: what the cards
/// ask for, bills that were never ticked, and what the last month left over.
/// Each row goes once it is done, and the card with the last one.
class StartCard extends ConsumerWidget {
  const StartCard({
    required this.data,
    required this.carry,
    required this.oldBills,
    required this.format,
    super.key,
  });

  final MonthData data;

  /// The month whose start asks about what was left before it. That can be an
  /// earlier one that was changed.
  final ({MonthData month, int left})? carry;
  final ({MonthData month, List<FixedItemRow> bills})? oldBills;
  final MoneyFormat format;

  /// The cards whose due is not known yet.
  static List<FixedItemRow> cardsOf(
    MonthData data,
    WidgetRef ref, {
    bool isWatching = true,
  }) {
    final dues =
        (isWatching ? ref.watch(cardDuesProvider) : ref.read(cardDuesProvider))
            .value;
    return [
      for (final item in data.fixed)
        if (needsDue(data, item, dues)) item,
    ];
  }

  Future<void> _paid(BuildContext context, WidgetRef ref) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final (:month, :bills) = oldBills!;
    _isLast(ref);
    try {
      for (final bill in bills) {
        final day = bill.dueDate ?? month.period.lastDay;
        await store.markPaid(
          bill.id,
          paidAt: DateTime(
            day.year,
            day.month,
            day.day,
            12,
          ).millisecondsSinceEpoch,
        );
      }
      showUndo(messenger, texts, texts.oldBillsPaid, () async {
        for (final bill in bills) {
          await store.markOpen(bill.id);
        }
      });
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  Future<void> _bring(BuildContext context, WidgetRef ref) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final (:month, :left) = carry!;
    _isLast(ref);
    try {
      await store.decideCarry(
        month.period,
        decidedOn: left,
        carryIn: left,
        today: ref.read(todayProvider),
      );
      showUndo(
        messenger,
        texts,
        texts.choiceSaved,
        () => store.decideCarry(
          month.period,
          decidedOn: month.carryDecidedOn,
          carryIn: month.carryIn,
        ),
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  /// The card goes with the last thing on it.
  void _isLast(WidgetRef ref) {
    final things =
        cardsOf(data, ref, isWatching: false).length +
        (oldBills == null ? 0 : 1) +
        (carry == null ? 0 : 1);
    if (things == 1) ref.read(monthStarterProvider).looked().ignore();
  }

  void _look(BuildContext context, WidgetRef ref) {
    final calendar = ref.read(calendarProvider).value;
    if (calendar == null) return;
    var offset = -1;
    while (offset > -24 &&
        calendar.step(data.period, offset).start >
            oldBills!.month.period.start) {
      offset--;
    }
    ref.read(monthOffsetProvider.notifier).show(offset);
    context.push('/bills');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final cards = cardsOf(data, ref);
    final month = shortMonthName(context, data.period);
    final isBegun =
        ref.watch(monthStartsProvider).value?.begun == data.period.id;
    final things =
        cards.length + (oldBills == null ? 0 : 1) + (carry == null ? 0 : 1);
    final planned = data.fixed.fold(0, (sum, item) => sum + item.planned);

    void done() {
      ref.read(monthStarterProvider).looked().ignore();
      final calendar = ref.read(calendarProvider).value;
      if (oldBills == null || calendar == null) return;
      // Also about the months after the one that is asked about.
      ref
          .read(settingsStoreProvider)
          .setOldBillsSeen(calendar.before(ref.read(currentPeriodProvider)).id)
          .ignore();
    }

    final names = {for (final bill in oldBills?.bills ?? const []) bill.name};
    return SurfaceCard(
      radius: Radii.list,
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  things == 0
                      ? texts.monthBegan(month)
                      : texts.startThings(things, month),
                  style: styles.section,
                ),
                if (isBegun && data.fixed.isNotEmpty)
                  Text(
                    texts.startCame(data.fixed.length, format(planned)),
                    style: styles.bodySoft,
                  ),
              ],
            ),
          ),
          for (final item in cards)
            _Thing(
              icon: AppIcon.card,
              title: item.name,
              details: texts.startDue,
              action: texts.startEnter,
              isMain: true,
              onAction: () => context.push('/bills/item/${item.id}/due'),
            ),
          if (oldBills case final old?)
            _Thing(
              icon: AppIcon.receipt,
              title: [
                ...names.take(3),
                if (names.length > 3) '+${names.length - 3}',
              ].join(', '),
              details: texts.startOld(
                shortMonthName(context, old.month.period),
              ),
              action: texts.startOldPaid,
              onAction: () => _paid(context, ref),
              onTap: () => _look(context, ref),
            ),
          if (carry case final carry?)
            _Thing(
              icon: AppIcon.history,
              title: carry.left > 0
                  ? texts.startLeft(format(carry.left))
                  : texts.startOver(format(-carry.left)),
              details: texts.startFrom(
                shortMonthName(context, carry.month.previous!.period),
              ),
              action: carry.left > 0
                  ? texts.startAdd(shortMonthName(context, carry.month.period))
                  : texts.startTake(
                      shortMonthName(context, carry.month.period),
                    ),
              onAction: () => _bring(context, ref),
              // The other answers.
              onTap: () =>
                  context.push('/carry?month=${carry.month.period.id}'),
            ),
          if (isBegun || oldBills != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (isBegun)
                    LinkButton(
                      texts.monthBeganLook,
                      onPressed: () => context.push('/bills'),
                    ),
                  LinkButton(
                    things == 0 ? texts.monthBeganOk : texts.notNow,
                    isQuiet: things > 0,
                    onPressed: done,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One thing to do, with its button at the end, or below with large text.
class _Thing extends StatelessWidget {
  const _Thing({
    required this.icon,
    required this.title,
    required this.details,
    required this.action,
    required this.onAction,
    this.onTap,
    this.isMain = false,
  });

  final AppIcon icon;
  final String title;
  final String details;
  final String action;
  final VoidCallback onAction;

  /// More about it.
  final VoidCallback? onTap;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final button = PillButton(action, onPressed: onAction);
    final isLarge = hasLargeText(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: styles.rowTitle),
        Text(details, style: styles.rowDetail),
      ],
    );
    return InkWell(
      onTap: onTap ?? onAction,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(13, 7, 12, 7),
        child: isLarge
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [words, button],
              )
            : Row(
                children: [
                  IconTile(icon),
                  const SizedBox(width: 12),
                  Expanded(child: words),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.widthOf(context) * 0.42,
                    ),
                    child: button,
                  ),
                ],
              ),
      ),
    );
  }
}
