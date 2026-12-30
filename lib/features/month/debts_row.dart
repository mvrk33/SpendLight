import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/debts.dart';
import '../../l10n/app_localizations.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/section_header.dart';

/// What friends owe the user, and the other way round, whichever month it is
/// from. It stays while nothing is open, because splitting a bill begins here.
class FriendsSection extends ConsumerWidget {
  const FriendsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final totals = ref.watch(debtTotalsProvider);
    return Section(
      header: SectionHeader(
        title: texts.friends,
        link: texts.splitBill,
        linkIcon: AppIcon.plus,
        onLink: () => context.push('/entry/new?split=1'),
      ),
      child: GroupedList(
        children: [
          if (totals == null || !totals.isOpen)
            ListRow(
              leading: const IconTile(AppIcon.split),
              title: texts.friendsNone,
              details: texts.friendsHint,
              trailing: const RowArrow(),
              onTap: () => context.push('/people'),
            )
          else
            _open(context, ref, totals),
        ],
      ),
    );
  }

  Widget _open(BuildContext context, WidgetRef ref, DebtTotals totals) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final owes = texts.debtOweAmount(format(totals.toPayBack));
    final gets = texts.debtGetBackAmount(format(totals.toGetBack));
    // With one person the row says who.
    final only = totals.count > 1
        ? null
        : ref
              .watch(peopleProvider)
              .value
              ?.where((p) => p.balance != 0)
              .firstOrNull;
    return ListRow(
      leading: const IconTile(AppIcon.split),
      title: totals.toGetBack > 0 ? gets : owes,
      details: totals.toGetBack > 0 && totals.toPayBack > 0
          ? owes
          : only?.person.name ?? texts.debtWithPeople(totals.count),
      trailing: const RowArrow(),
      onTap: () =>
          context.push(only == null ? '/people' : '/people/${only.person.id}'),
    );
  }
}
