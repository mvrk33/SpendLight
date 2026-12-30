import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/debt_store.dart';
import '../../domain/debts.dart';
import '../../l10n/app_localizations.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';

/// Who owes the user, and whom the user owes.
class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final people = ref.watch(peopleProvider);
    final totals = ref.watch(debtTotalsProvider);
    final all = people.value;
    final isEmpty = all?.isEmpty ?? false;

    // Two large buttons would cover half of a small phone.
    final isLarge = hasLargeText(context);
    final lent = MainButton(
      texts.debtLent,
      kind: MainButtonKind.outline,
      height: 56,
      onPressed: () => context.push('/people/move/new?kind=lent'),
    );
    final borrowed = MainButton(
      texts.debtBorrowed,
      kind: MainButtonKind.outline,
      height: 56,
      onPressed: () => context.push('/people/move/new?kind=borrowed'),
    );

    return HeroPage(
      title: texts.friends,
      space: 26,
      hero: totals == null || isEmpty
          ? null
          : _Totals(totals: totals, format: format),
      footer: all == null
          ? null
          : isLarge
          ? lent
          : TwoButtons(other: borrowed, main: lent),
      slivers: [
        if (all != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: MainButton(
                texts.splitBill,
                height: 56,
                onPressed: () => context.push('/entry/new?split=1'),
              ),
            ),
          ),
        if (all != null && isLarge)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: borrowed,
            ),
          ),
        if (people.hasError && all == null)
          SliverToBoxAdapter(
            child: ReadFailed(onRetry: () => ref.invalidate(peopleProvider)),
          ),
        if (isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: AppIcon.split,
                title: texts.debtEmptyTitle,
                body: texts.debtEmptyBody,
              ),
            ),
          ),
        if (all != null)
          for (final (title, group) in [
            (texts.debtToGetBack, all.where((p) => p.balance > 0)),
            (texts.debtToPayBack, all.where((p) => p.balance < 0)),
            (texts.debtSettled, all.where((p) => p.balance == 0)),
          ])
            if (group.isNotEmpty) ..._group(title, [...group], format),
        if (all != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
              child: Balanced(
                child: Text(
                  texts.debtRule,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).rowDetail,
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _group(
    String title,
    List<PersonView> people,
    MoneyFormat format,
  ) => [
    SliverToBoxAdapter(child: SectionHeader(title: title)),
    SliverGroupedList(
      count: people.length,
      itemBuilder: (context, index) => _PersonRow(
        key: ValueKey(people[index].person.id),
        view: people[index],
        format: format,
      ),
    ),
  ];
}

/// Both sums beside each other. They are never taken off each other, because one
/// friend does not pay for another.
class _Totals extends StatelessWidget {
  const _Totals({required this.totals, required this.format});

  final DebtTotals totals;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    Widget sum(String label, int amount, {required bool isAlone}) =>
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: styles.label),
              BigAmount(
                amount,
                format: format,
                style: isAlone ? null : styles.rateMoney,
              ),
            ],
          ),
        );
    final isAlone = totals.toGetBack == 0 || totals.toPayBack == 0;
    final sums = [
      if (totals.toGetBack > 0)
        sum(texts.debtToGetBack, totals.toGetBack, isAlone: isAlone),
      if (totals.toPayBack > 0)
        sum(texts.debtToPayBack, totals.toPayBack, isAlone: isAlone),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
      child: sums.isEmpty
          ? Text(
              texts.debtAllSettled,
              style: styles.label.copyWith(fontSize: 17),
            )
          : hasLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: sums,
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [for (final sum in sums) Expanded(child: sum)],
            ),
    );
  }
}

class _PersonRow extends ConsumerWidget {
  const _PersonRow({required this.view, required this.format, super.key});

  final PersonView view;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListRow(
    leading: const IconTile(AppIcon.person),
    title: view.person.name,
    details: dayName(context, view.lastDay, ref.watch(todayProvider)),
    amount: view.balance == 0 ? null : format(view.balance.abs()),
    trailing: const RowArrow(),
    isQuiet: view.balance == 0,
    onTap: () => context.push('/people/${view.person.id}'),
  );
}
