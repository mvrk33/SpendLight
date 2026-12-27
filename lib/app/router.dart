import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/bills/bill_sheet.dart';
import '../features/bills/bills_screen.dart';
import '../features/budget/budget_sheet.dart';
import '../features/budget/category_limit_sheet.dart';
import '../features/categories/categories_screen.dart';
import '../features/categories/category_sheet.dart';
import '../features/entry/entry_sheet.dart';
import '../features/entry/money_back_sheet.dart';
import '../features/erase/erase_screen.dart';
import '../features/files/backup_screen.dart';
import '../features/files/files_screen.dart';
import '../features/files/import_screen.dart';
import '../features/files/restore_screen.dart';
import '../features/insights/category_month_sheet.dart';
import '../features/insights/insights_screen.dart';
import '../features/lock/confirm_screen.dart';
import '../features/lock/lock_settings_screen.dart';
import '../features/month/balance_sheet.dart';
import '../features/month/breakdown_sheet.dart';
import '../features/month/carry_sheet.dart';
import '../features/month/income_sheet.dart';
import '../features/month/month_screen.dart';
import '../features/month/salary_sheet.dart';
import '../features/month/salary_status_sheet.dart';
import '../features/new_month/new_month_screen.dart';
import '../features/plan/goal_screen.dart';
import '../features/plan/goal_sheet.dart';
import '../features/plan/money_sheets.dart';
import '../features/plan/plan_screen.dart';
import '../features/settings/month_start_sheet.dart';
import '../features/settings/reminders_screen.dart';
import '../features/settings/settings_screen.dart';
import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import '../ui/sheet.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/month',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabShell(shell: shell),
      branches: [
        _branch('/month', const MonthScreen()),
        _branch('/plan', const PlanScreen()),
        _branch('/insights', const InsightsScreen()),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(path: '/bills', builder: (context, state) => const BillsScreen()),
    GoRoute(
      path: '/confirm',
      builder: (context, state) => const ConfirmScreen(),
    ),
    GoRoute(
      path: '/settings/lock',
      builder: (context, state) => const LockSettingsScreen(),
    ),
    GoRoute(
      path: '/settings/reminders',
      builder: (context, state) => const RemindersScreen(),
    ),
    _sheet(
      '/insights/category/:id',
      (id) => CategoryMonthSheet(categoryId: id == 'none' ? null : id),
    ),
    GoRoute(path: '/erase', builder: (context, state) => const EraseScreen()),
    GoRoute(
      path: '/files',
      builder: (context, state) => const FilesScreen(),
      routes: [
        GoRoute(
          path: 'backup',
          builder: (context, state) => const BackupScreen(),
        ),
        GoRoute(
          path: 'restore',
          builder: (context, state) => const RestoreScreen(),
        ),
        GoRoute(
          path: 'import',
          builder: (context, state) => const ImportScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const CategoriesScreen(),
    ),
    _sheet('/categories/new', (_) => const CategorySheet()),
    _sheet('/categories/item/:id', (id) => CategorySheet(categoryId: id)),
    GoRoute(
      path: '/new-month',
      builder: (context, state) => const NewMonthScreen(),
    ),
    _sheet('/goals/new', (_) => const GoalSheet()),
    _sheet('/goals/amount', (_) => const GoalAmountSheet()),
    _sheet('/goals/set-aside', (_) => const SetAsideSheet()),
    _sheet(
      '/goals/take',
      (_) => const GoalMoveSheet(goalId: null, kind: GoalMoveKind.takeOut),
    ),
    GoRoute(
      path: '/goals/item/:id',
      builder: (context, state) =>
          GoalScreen(goalId: state.pathParameters['id']!),
    ),
    _sheet('/goals/item/:id/edit', (id) => GoalSheet(goalId: id)),
    _sheet('/goals/item/:id/end', (id) => EndGoalSheet(goalId: id!)),
    _sheet(
      '/goals/item/:id/add',
      (id) => GoalMoveSheet(goalId: id, kind: GoalMoveKind.setAside),
    ),
    _sheet(
      '/goals/item/:id/take',
      (id) => GoalMoveSheet(goalId: id, kind: GoalMoveKind.takeOut),
    ),
    _sheet('/budget', (_) => const BudgetSheet()),
    _sheet('/budget/new-category', (_) => const CategoryLimitSheet()),
    _sheet('/budget/category/:id', (id) => CategoryLimitSheet(categoryId: id)),
    _sheet('/bills/new', (_) => const BillSheet()),
    _sheet('/bills/item/:id', (id) => BillSheet(itemId: id)),
    _sheet('/entry/new', (_) => const EntrySheet()),
    _sheet('/entry/:id', (id) => EntrySheet(entryId: id)),
    _sheet('/entry/:id/back', (id) => MoneyBackSheet(expenseId: id)),
    _sheet('/back/:id', (id) => MoneyBackSheet(entryId: id)),
    _sheet('/balance', (_) => const BalanceSheet()),
    _sheet('/salary', (_) => const SalarySheet()),
    _sheet('/salary/status', (_) => const SalaryStatusSheet()),
    _sheet('/income/new', (_) => const IncomeSheet()),
    _sheet('/income/:id', (id) => IncomeSheet(entryId: id)),
    _sheet('/carry', (_) => const CarrySheet()),
    _sheet('/breakdown', (_) => const BreakdownSheet()),
    _sheet('/settings/month-start', (_) => const MonthStartSheet()),
  ],
);

GoRoute _sheet(String path, Widget Function(String? id) build) => GoRoute(
  path: path,
  pageBuilder: (context, state) =>
      SheetPage(key: state.pageKey, child: build(state.pathParameters['id'])),
);

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final titles = [texts.tabMonth, texts.tabPlan, texts.tabInsights];
    return Scaffold(
      body: shell,
      bottomNavigationBar: _BottomBar(
        navigation: NavigationBar(
          selectedIndex: shell.currentIndex,
          // Tapping the current tab again returns to its first page.
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined),
              label: titles[0],
            ),
            NavigationDestination(
              icon: const Icon(Icons.flag_outlined),
              label: titles[1],
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_rounded),
              label: titles[2],
            ),
          ],
        ),
      ),
    );
  }
}

/// The tabs, with Add beside them. Add is an action, not a place, so it is not
/// a tab.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.navigation});

  final Widget navigation;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Divider(),
      Row(
        children: [
          Expanded(child: navigation),
          SafeArea(
            top: false,
            left: false,
            child: Padding(
              padding: const EdgeInsets.only(left: 4, right: 16),
              child: SizedBox.square(
                dimension: 56,
                child: IconButton.filled(
                  onPressed: () => context.push('/entry/new'),
                  icon: const Icon(Icons.add, size: 28),
                  tooltip: Texts.of(context).add,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
