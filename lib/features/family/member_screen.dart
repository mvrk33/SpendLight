import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/family.dart';
import '../../state/insights.dart';
import '../../state/providers.dart';
import '../../ui/big_amount.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/member_face.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';

/// What one of the family costs: the months, what for, and each payment of the
/// month that is looked at under Spending.
class MemberScreen extends ConsumerWidget {
  const MemberScreen({required this.memberId, super.key});

  /// Null for everyone.
  final String? memberId;

  static const _most = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final family = ref.watch(facesProvider);
    final member = family.where((one) => one.id == memberId).firstOrNull;
    final name = member?.name ?? texts.everyone;
    final shown = ref.watch(shownInsightsProvider);
    if (shown == null) return HeroPage(title: name, slivers: const []);

    final ids = {for (final one in family) one.id};
    // What was for somebody who was removed is for everyone.
    bool isTheirs(String? id) =>
        member == null ? !ids.contains(id) : id == member.id;
    int costIn(MonthData month) => month
        .summary(today)
        .byMember
        .entries
        .where((one) => isTheirs(one.key))
        .fold(0, (sum, one) => sum + one.value);

    final month = shown.month;
    final now = costIn(month);
    final before = costIn(shown.before);
    final previous = shortMonthName(context, shown.before.period);
    final byCategory = <String?, ({int amount, int count})>{};
    void count(String? category, int amount) {
      final so = byCategory[category] ?? (amount: 0, count: 0);
      byCategory[category] = (amount: so.amount + amount, count: so.count + 1);
    }

    final paid = <({String name, Day day, int amount, String page})>[];
    for (final item in month.fixed) {
      if (!isTheirs(month.billMembers[item.seriesId]) ||
          item.status == FixedStatus.skipped) {
        continue;
      }
      final amount =
          (item.status == FixedStatus.paid ? item.actual : null) ??
          item.planned;
      final own = amount - item.fromGoal;
      if (own <= 0) continue;
      count(item.categoryId, own);
      paid.add((
        name: item.name,
        day: item.dueDate ?? month.period.start,
        amount: own,
        page: '/bills/item/${item.id}',
      ));
    }
    for (final entry in month.entries) {
      if (entry.kind == EntryKind.income || !isTheirs(entry.memberId)) continue;
      final own = entry.amount - entry.fromGoal;
      if (own == 0) continue;
      final amount = entry.kind == EntryKind.moneyBack ? -own : own;
      count(entry.categoryId, amount);
      final category = month.categories[entry.categoryId];
      paid.add((
        name: entry.note.isNotEmpty
            ? entry.note
            : categoryName(
                texts,
                name: category?.name,
                builtIn: category?.builtIn,
              ),
        day: entry.day,
        amount: amount,
        page: entry.kind == EntryKind.moneyBack
            ? '/back/${entry.id}'
            : '/entry/${entry.id}',
      ));
    }
    paid.sort((a, b) => b.day.compareTo(a.day));
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.amount.compareTo(a.value.amount));

    return HeroPage(
      title: name,
      slivers: [
        SliverList.list(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        MemberFace(member, size: 44),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                texts.memberMonth(
                                  name,
                                  shortMonthName(context, month.period),
                                ),
                                style: styles.bodySoft,
                              ),
                              BigAmount(now, format: format),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (before > 0 && now != before && !format.isHidden)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          now < before
                              ? texts.memberLess(format(before - now), previous)
                              : texts.memberMore(
                                  format(now - before),
                                  previous,
                                ),
                          style: styles.bodySoft,
                        ),
                      ),
                    if (!format.isHidden) ...[
                      const SizedBox(height: 14),
                      _Months(
                        months: [
                          for (final one in shown.data.months)
                            (period: one.period, amount: costIn(one)),
                        ],
                        chosen: shown.index,
                        colour: memberColour(member, Palette.of(context)),
                        format: format,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (paid.isEmpty)
              Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  texts.memberNothing(shortMonthName(context, month.period)),
                  textAlign: TextAlign.center,
                  style: styles.label,
                ),
              )
            else ...[
              Section(
                header: SectionHeader(title: texts.insightsWhat),
                child: GroupedList(
                  children: [
                    for (final MapEntry(key: id, value: sum) in categories)
                      ListRow(
                        leading: IconTile.category(
                          categoryIcon(
                            icon: month.categories[id]?.icon,
                            builtIn: month.categories[id]?.builtIn,
                          ),
                          tint: categoryTint(
                            bucket: month.categories[id]?.bucket,
                            builtIn: month.categories[id]?.builtIn,
                          ),
                        ),
                        title: categoryName(
                          texts,
                          name: month.categories[id]?.name,
                          builtIn: month.categories[id]?.builtIn,
                        ),
                        amount: format(sum.amount),
                      ),
                  ],
                ),
              ),
              Section(
                header: SectionHeader(title: texts.tabInsights),
                child: GroupedList(
                  children: [
                    for (final one in paid.take(_most))
                      ListRow(
                        title: one.name,
                        details: shortDate(context, one.day),
                        amount: format(one.amount),
                        onTap: () => context.push(one.page),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// A bar for each month. The amounts are read out with their months.
class _Months extends StatelessWidget {
  const _Months({
    required this.months,
    required this.chosen,
    required this.colour,
    required this.format,
  });

  final List<({Period period, int amount})> months;
  final int chosen;
  final Color colour;
  final MoneyFormat format;

  static const _height = 74.0;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final most = months.fold(1, (m, one) => one.amount > m ? one.amount : m);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, one) in months.indexed)
          Expanded(
            child: Semantics(
              label:
                  '${shortMonthName(context, one.period)}, ${format(one.amount)}',
              child: ExcludeSemantics(
                child: Column(
                  spacing: 5,
                  children: [
                    Container(
                      width: 26,
                      height: one.amount <= 0
                          ? 3
                          : (_height * one.amount / most).clamp(6, _height),
                      decoration: BoxDecoration(
                        color: colour.withValues(alpha: i == chosen ? 1 : 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    Text(
                      shortMonthName(
                        context,
                        one.period,
                      ).characters.take(3).string,
                      maxLines: 1,
                      style: styles.rowDetail.copyWith(
                        fontWeight: i == chosen ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
