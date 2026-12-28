import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/debt_store.dart';
import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/pay_bill.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/debt_words.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// One person: what is open, what can happen next, and all that happened.
class PersonScreen extends ConsumerStatefulWidget {
  const PersonScreen({required this.personId, super.key});

  final String personId;

  @override
  ConsumerState<PersonScreen> createState() => _PersonScreenState();
}

class _PersonScreenState extends ConsumerState<PersonScreen> {
  String get personId => widget.personId;

  var _isBusy = false;

  /// One change at a time, so that a double tap does nothing twice.
  Future<void> _once(Future<void> Function() change) async {
    if (_isBusy) return;
    _isBusy = true;
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    try {
      await change();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      _isBusy = false;
    }
  }

  Future<void> _settle(PersonData data) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(debtStoreProvider);
    final today = ref.read(todayProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    int? recordedAt;
    if (data.balance < 0) {
      final month = await ref
          .read(ledgerStoreProvider)
          .month(calendar.containing(today), calendar);
      if (!mounted) return;
      final when = await whenSpent(context, month, today);
      if (!when.go) return;
      recordedAt = when.at;
    }
    final id = await store.settle(
      personId,
      day: today,
      calendar: calendar,
      recordedAt: recordedAt,
    );
    if (id == null) return;
    HapticFeedback.lightImpact();
    showUndo(
      messenger,
      texts,
      texts.debtSettledWith(data.person.name),
      () => store.remove(id),
    );
  }

  Future<void> _remove(PersonData data) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(debtStoreProvider);
    final name = data.person.name;
    try {
      await store.removePerson(personId);
    } on NotSettledException {
      messenger.showSnackBar(
        SnackBar(content: Text(texts.debtNotSettled(name))),
      );
      return;
    }
    showUndo(
      messenger,
      texts,
      texts.debtPersonRemoved(name),
      () => store.restorePerson(personId),
    );
    if (mounted) closeSheet(context);
  }

  /// The amount is written out, also while amounts are hidden here: the friend
  /// has to be able to read it.
  Future<void> _copy(PersonData data) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = MoneyFormat(
      ref.read(moneyFormatProvider).currency,
      ref.read(deviceLocaleProvider),
    );
    final amount = format(data.balance);
    await Clipboard.setData(
      ClipboardData(
        text: switch (data.reason) {
          final reason? => texts.debtMessageFor(amount, reason),
          null => texts.debtMessage(amount),
        },
      ),
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.debtCopied)));
  }

  void _add(DebtMoveKind kind) =>
      context.push('/people/move/new?kind=${kind.name}&person=$personId');

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final person = ref.watch(personProvider(personId));
    final data = person.value;
    if (data == null) {
      return HeroPage(
        title: texts.lineLent,
        slivers: [
          SliverToBoxAdapter(
            child: person.hasError
                ? ReadFailed(
                    onRetry: () => ref.invalidate(personProvider(personId)),
                  )
                : !person.hasValue
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                    child: Text(
                      texts.debtPersonGone,
                      textAlign: TextAlign.center,
                      style: TextStyles.of(context).bodySoft,
                    ),
                  ),
          ),
        ],
      );
    }
    final name = data.person.name;
    final rest = settling(data.balance);
    final amount = format(data.balance.abs());

    return HeroPage(
      title: name,
      space: 26,
      actions: [
        PopupMenuButton<VoidCallback>(
          icon: const LineIcon(AppIcon.more),
          tooltip: texts.more,
          position: PopupMenuPosition.under,
          onSelected: (action) => action(),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: () => context.push('/people/$personId/name'),
              child: Text(texts.debtRename),
            ),
            // Nobody who owes something goes out of sight.
            if (rest == null)
              PopupMenuItem(
                value: () => _once(() => _remove(data)),
                child: Text(texts.debtRemovePerson),
              ),
          ],
        ),
      ],
      hero: _Balance(data: data, format: format),
      footer: rest == null
          ? null
          : MainButton(
              rest.kind == DebtMoveKind.gotBack
                  ? texts.debtAllBack(amount)
                  : texts.debtAllPaid(amount),
              height: 56,
              onPressed: () => _once(() => _settle(data)),
            ),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Wrap(
              spacing: 6,
              runSpacing: hasLargeText(context) ? 6 : 0,
              children: [
                // What may come next stands first.
                for (final kind
                    in data.balance < 0
                        ? const [
                            DebtMoveKind.paidBack,
                            DebtMoveKind.borrowed,
                            DebtMoveKind.lent,
                            DebtMoveKind.gotBack,
                          ]
                        : const [
                            DebtMoveKind.gotBack,
                            DebtMoveKind.lent,
                            DebtMoveKind.borrowed,
                            DebtMoveKind.paidBack,
                          ])
                  PillButton(
                    debtName(texts, kind),
                    isNarrow: true,
                    onPressed: () => _add(kind),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: texts.goalHistory,
            link: data.balance > 0 ? texts.debtCopy : null,
            linkIcon: AppIcon.file,
            onLink: () => _once(() => _copy(data)),
          ),
        ),
        SliverGroupedList(
          count: data.moves.length,
          itemBuilder: (context, index) => _MoveRow(
            key: ValueKey(data.moves[index].row.id),
            move: data.moves[index],
            format: format,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
            child: Balanced(
              child: Text(
                data.balance < 0 ? texts.debtRuleBorrowed : texts.debtRule,
                textAlign: TextAlign.center,
                style: TextStyles.of(context).rowDetail,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.data, required this.format});

  final PersonData data;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final PersonData(:balance, person: PersonRow(:name)) = data;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              balance == 0
                  ? texts.debtAllSettled
                  : balance > 0
                  ? texts.debtOwesYou(name)
                  : texts.debtYouOwe(name),
              style: styles.label,
            ),
            if (balance != 0) BigAmount(balance.abs(), format: format),
          ],
        ),
      ),
    );
  }
}

class _MoveRow extends ConsumerWidget {
  const _MoveRow({required this.move, required this.format, super.key});

  final PersonMove move;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final row = move.row;
    final isIn = isIncoming(row.kind);
    return ListRow(
      leading: IconTile(isIn ? AppIcon.incoming : AppIcon.upload),
      title: debtName(texts, row.kind),
      details: [
        dayName(context, row.day, ref.watch(todayProvider)),
        if (move.note.isNotEmpty) move.note,
        if (!row.countsInMonth) texts.debtFromBefore,
      ].join(', '),
      amount: isIn ? '+${format(row.amount)}' : format(-row.amount),
      // A share is changed with its bill.
      onTap: () => context.push(switch (move.expense) {
        final expense? => '/entry/${expense.id}',
        null => '/people/move/${row.id}',
      }),
    );
  }
}
