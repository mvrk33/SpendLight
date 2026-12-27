import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/activity_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/layout.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/log_tile.dart';
import '../../ui/sheet.dart';

/// Everything that happened, from every month, newest first. It shows no
/// totals: those are a matter of months.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final rows = ref.watch(activityProvider);
    final limit = ref.watch(activityLimitProvider);
    final calendar = ref.watch(calendarProvider).value;
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final categories = {
      for (final category in ref.watch(allCategoriesProvider).value ?? const [])
        category.id: category,
    };

    Widget tile(ActivityRow row) {
      final category = categories[row.categoryId];
      final month = calendar!.containing(row.day);
      return LogTile(
        kind: row.kind,
        text: row.text,
        amount: row.amount,
        format: format,
        category: categoryName(
          texts,
          name: category?.name,
          builtIn: category?.builtIn,
        ),
        icon: categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
        fromGoal: row.fromGoal,
        cameBack: row.cameBack,
        billMonth: row.kind == LogKind.bill && month.id != row.monthId
            ? monthName(context, calendar.withId(row.monthId))
            : null,
        onTap: switch (row.kind) {
          LogKind.expense => () => context.push('/entry/${row.id}'),
          LogKind.moneyBack => () => context.push('/back/${row.id}'),
          LogKind.income => () => context.push('/income/${row.id}'),
          LogKind.bill => () => context.push('/bills/item/${row.id}'),
          LogKind.setAside || LogKind.takeOut =>
            row.goalId == null
                ? null
                : () => context.push('/goals/item/${row.goalId}'),
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(texts.tabActivity),
        actions: const [SettingsButton(), SizedBox(width: 4)],
      ),
      body: rows == null || calendar == null
          ? const SizedBox.shrink()
          : rows.isEmpty
          ? EmptyState(
              title: texts.activityEmptyTitle,
              body: texts.activityEmptyBody,
            )
          : ListView.builder(
              itemCount: rows.length + 1,
              itemBuilder: (context, index) {
                if (index == rows.length) return const SizedBox(height: 24);
                if (index >= rows.length - 20 && rows.length == limit) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    // Only once for each list, however many rows ask.
                    if (context.mounted &&
                        ref.read(activityLimitProvider) == limit) {
                      ref.read(activityLimitProvider.notifier).more();
                    }
                  });
                }
                final row = rows[index];
                final before = index == 0 ? null : rows[index - 1];
                final month = calendar.containing(row.day);
                final isNewMonth =
                    before == null ||
                    calendar.containing(before.day).id != month.id;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isNewMonth)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                        child: Semantics(
                          header: true,
                          child: Text(
                            monthName(context, month),
                            style: styles.titleMedium,
                          ),
                        ),
                      ),
                    if (before?.day != row.day)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: Text(
                          dayName(context, row.day, today),
                          style: styles.labelMedium,
                        ),
                      ),
                    tile(row),
                  ],
                );
              },
            ),
    );
  }
}
