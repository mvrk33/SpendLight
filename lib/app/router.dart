import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/layout_prefs.dart';
import '../domain/models.dart';
import '../domain/yearly_costs.dart';
import '../features/activity/activity_screen.dart';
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
import '../features/files/cloud_screen.dart';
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
import '../features/plan/amount_sheet.dart';
import '../features/plan/goal_screen.dart';
import '../features/plan/goal_sheet.dart';
import '../features/plan/money_sheets.dart';
import '../features/plan/plan_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/colour_screen.dart';
import '../features/settings/look_screen.dart';
import '../features/settings/month_layout_screen.dart';
import '../features/settings/month_start_sheet.dart';
import '../features/settings/quick_entry_screen.dart';
import '../features/settings/reminders_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/suggestions_screen.dart';
import '../features/settings/tabs_screen.dart';
import '../l10n/app_localizations.dart';
import '../state/layout.dart';
import '../ui/app_page.dart';
import '../ui/icons.dart';
import '../ui/nav_bar.dart';
import '../ui/page_width.dart';
import '../ui/sheet.dart';
import '../ui/tab_look.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/month',
  routes: [
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, shell) => AppPage(
        key: state.pageKey,
        child: _TabShell(shell: shell),
      ),
      branches: [
        _branch('/month', const MonthScreen()),
        // All of them always exist, and the bar shows the chosen ones. Nothing
        // links to these paths but the bar: go_router cannot open the same one
        // twice.
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/plan',
              builder: (context, state) => const PlanScreen(),
            ),
          ],
        ),
        _branch('/tab/insights', const InsightsScreen()),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/tab/bills',
              builder: (context, state) => const BillsScreen(),
            ),
          ],
        ),
        _branch('/tab/activity', const ActivityScreen()),
      ],
    ),
    _widePage('/settings', (_) => const SettingsScreen()),
    // The same pages with a back button, for links from anywhere.
    GoRoute(
      path: '/plan',
      pageBuilder: (context, state) =>
          AppPage(key: state.pageKey, child: const PlanScreen()),
    ),
    _page('/insights', (_) => const InsightsScreen()),
    GoRoute(
      path: '/bills',
      pageBuilder: (context, state) =>
          AppPage(key: state.pageKey, child: const BillsScreen()),
    ),
    _page('/activity', (_) => const ActivityScreen()),
    _widePage(
      '/settings/look',
      (_) => const LookScreen(),
      routes: [
        _widePage('accent', (_) => const ColourScreen(isAccent: true)),
        _widePage('background', (_) => const ColourScreen(isAccent: false)),
      ],
    ),
    _widePage('/settings/suggestions', (_) => const SuggestionsScreen()),
    _widePage('/settings/about', (_) => const AboutScreen()),
    _widePage('/settings/tabs', (_) => const TabsScreen()),
    _widePage('/settings/month', (_) => const MonthLayoutScreen()),
    _page('/settings/adding', (_) => const QuickEntryScreen()),
    _widePage('/confirm', (_) => const ConfirmScreen()),
    _widePage('/settings/lock', (_) => const LockSettingsScreen()),
    _widePage('/settings/reminders', (_) => const RemindersScreen()),
    _sheet(
      '/insights/category/:id',
      (id) => CategoryMonthSheet(categoryId: id == 'none' ? null : id),
    ),
    _widePage('/erase', (_) => const EraseScreen()),
    _widePage(
      '/files',
      (_) => const FilesScreen(),
      routes: [
        _widePage('backup', (_) => const BackupScreen()),
        _widePage('restore', (_) => const RestoreScreen()),
        _widePage('cloud', (_) => const CloudScreen()),
        _widePage('import', (_) => const ImportScreen()),
      ],
    ),
    _widePage('/categories', (_) => const CategoriesScreen()),
    _sheet('/categories/new', (_) => const CategorySheet()),
    _sheet('/categories/item/:id', (id) => CategorySheet(categoryId: id)),
    GoRoute(
      path: '/new-month',
      pageBuilder: (context, state) =>
          AppPage(key: state.pageKey, child: const NewMonthScreen()),
    ),
    GoRoute(
      path: '/goals/new',
      pageBuilder: (context, state) => SheetPage(
        key: state.pageKey,
        child: GoalSheet(
          // A cost that comes once a year, to save for.
          cost: switch (state.extra) {
            final YearlyCost cost => cost,
            _ => null,
          },
        ),
      ),
    ),
    _sheet('/goals/amount', (_) => const GoalAmountSheet()),
    _sheet('/goals/set-aside', (_) => const SetAsideSheet()),
    _sheet(
      '/goals/take',
      (_) => const GoalMoveSheet(goalId: null, kind: GoalMoveKind.takeOut),
    ),
    GoRoute(
      path: '/goals/item/:id',
      pageBuilder: (context, state) => AppPage(
        key: state.pageKey,
        child: GoalScreen(goalId: state.pathParameters['id']!),
      ),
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

GoRoute _page(
  String path,
  Widget Function(String? id) build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  routes: routes,
  pageBuilder: (context, state) => AppPage(
    key: state.pageKey,
    child: PageWidth(child: build(state.pathParameters['id'])),
  ),
);

/// A page that keeps to its own width, so that its hero reaches the edges.
GoRoute _widePage(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  routes: routes,
  pageBuilder: (context, state) =>
      AppPage(key: state.pageKey, child: build(state)),
);

GoRoute _sheet(String path, Widget Function(String? id) build) => GoRoute(
  path: path,
  pageBuilder: (context, state) =>
      SheetPage(key: state.pageKey, child: build(state.pathParameters['id'])),
);

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) => PageWidth(child: screen),
    ),
  ],
);

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final tabs = (ref.watch(tabLayoutProvider).value ?? const TabLayout()).tabs;
    final branches = [0, for (final tab in tabs) 1 + tab.index];
    final selected = branches.indexOf(shell.currentIndex);
    if (selected < 0 && (ModalRoute.isCurrentOf(context) ?? true)) {
      // The page that was open has left the bar. Not while a page such as the
      // settings lies on top, because changing tabs would close it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) shell.goBranch(0);
      });
    }
    return Scaffold(
      // The pages scroll on beneath the bar and learn from the padding how much
      // of them it covers.
      extendBody: true,
      body: shell,
      bottomNavigationBar: NavBar(
        isLeftHanded:
            ref.watch(quickEntryProvider).value?.isLeftHanded ?? false,
        selected: selected < 0 ? 0 : selected,
        // Tapping the current tab again returns to its first page.
        onSelected: (index) =>
            shell.goBranch(branches[index], initialLocation: index == selected),
        onAdd: () => context.push('/entry/new'),
        tabs: [
          (icon: AppIcon.gauge, name: texts.tabMonth),
          for (final tab in tabs)
            (icon: tabIcon(tab), name: tabName(texts, tab)),
        ],
      ),
    );
  }
}
