import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';

/// What friends owe the user, and the other way round. Only there while
/// something is open, whichever month it is from.
class DebtsRow extends ConsumerWidget {
  const DebtsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(debtTotalsProvider);
    if (totals == null || !totals.isOpen) return const SizedBox.shrink();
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
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: GroupedList(
        children: [
          ListRow(
            leading: const IconTile(AppIcon.people),
            title: totals.toGetBack > 0 ? gets : owes,
            details: totals.toGetBack > 0 && totals.toPayBack > 0
                ? owes
                : only?.person.name ?? texts.debtWithPeople(totals.count),
            trailing: const RowArrow(),
            onTap: () => context.push(
              only == null ? '/people' : '/people/${only.person.id}',
            ),
          ),
        ],
      ),
    );
  }
}
