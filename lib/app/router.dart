import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/layout_prefs.dart';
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
import '../features/settings/tabs_screen.dart';
import '../state/layout.dart';
import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import '../ui/page_width.dart';
import '../ui/sheet.dart';
import '../ui/tab_look.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/month',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabShell(shell: shell),
      branches: [
        _branch('/month', const MonthScreen()),
        // All of them always exist, and the bar shows the chosen ones. Nothing
        // links to these paths but the bar: go_router cannot open the same one
        // twice.
        _branch('/tab/plan', const PlanScreen()),
        _branch('/tab/insights', const InsightsScreen()),
        _branch('/tab/bills', const BillsScreen()),
        _branch('/tab/activity', const ActivityScreen()),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const PageWidth(child: SettingsScreen()),
    ),
    // The same pages with a back button, for links from anywhere.
    GoRoute(
      path: '/plan',
      builder: (context, state) => const PageWidth(child: PlanScreen()),
    ),
    GoRoute(
      path: '/insights',
      builder: (context, state) => const PageWidth(child: InsightsScreen()),
    ),
    GoRoute(
      path: '/bills',
      builder: (context, state) => const PageWidth(child: BillsScreen()),
    ),
    GoRoute(
      path: '/activity',
      builder: (context, state) => const PageWidth(child: ActivityScreen()),
    ),
    GoRoute(
      path: '/settings/look',
      builder: (context, state) => const PageWidth(child: LookScreen()),
      routes: [
        GoRoute(
          path: 'accent',
          builder: (context, state) =>
              const PageWidth(child: ColourScreen(isAccent: true)),
        ),
        GoRoute(
          path: 'background',
          builder: (context, state) =>
              const PageWidth(child: ColourScreen(isAccent: false)),
        ),
      ],
    ),
    GoRoute(
      path: '/settings/about',
      builder: (context, state) => const PageWidth(child: AboutScreen()),
    ),
    GoRoute(
      path: '/settings/tabs',
      builder: (context, state) => const PageWidth(child: TabsScreen()),
    ),
    GoRoute(
      path: '/settings/month',
      builder: (context, state) => const PageWidth(child: MonthLayoutScreen()),
    ),
    GoRoute(
      path: '/settings/adding',
      builder: (context, state) => const PageWidth(child: QuickEntryScreen()),
    ),
    GoRoute(
      path: '/confirm',
      builder: (context, state) => const PageWidth(child: ConfirmScreen()),
    ),
    GoRoute(
      path: '/settings/lock',
      builder: (context, state) => const PageWidth(child: LockSettingsScreen()),
    ),
    GoRoute(
      path: '/settings/reminders',
      builder: (context, state) => const PageWidth(child: RemindersScreen()),
    ),
    _sheet(
      '/insights/category/:id',
      (id) => CategoryMonthSheet(categoryId: id == 'none' ? null : id),
    ),
    GoRoute(
      path: '/erase',
      builder: (context, state) => const PageWidth(child: EraseScreen()),
    ),
    GoRoute(
      path: '/files',
      builder: (context, state) => const PageWidth(child: FilesScreen()),
      routes: [
        GoRoute(
          path: 'backup',
          builder: (context, state) => const PageWidth(child: BackupScreen()),
        ),
        GoRoute(
          path: 'restore',
          builder: (context, state) => const PageWidth(child: RestoreScreen()),
        ),
        GoRoute(
          path: 'cloud',
          builder: (context, state) => const PageWidth(child: CloudScreen()),
        ),
        GoRoute(
          path: 'import',
          builder: (context, state) => const PageWidth(child: ImportScreen()),
        ),
      ],
    ),
    GoRoute(
      path: '/categories',
      builder: (context, state) => const PageWidth(child: CategoriesScreen()),
    ),
    _sheet('/categories/new', (_) => const CategorySheet()),
    _sheet('/categories/item/:id', (id) => CategorySheet(categoryId: id)),
    GoRoute(
      path: '/new-month',
      builder: (context, state) => const PageWidth(child: NewMonthScreen()),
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
          PageWidth(child: GoalScreen(goalId: state.pathParameters['id']!)),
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
      body: shell,
      bottomNavigationBar: _BottomBar(
        isLeftHanded:
            ref.watch(quickEntryProvider).value?.isLeftHanded ?? false,
        selected: selected < 0 ? 0 : selected,
        // Tapping the current tab again returns to its first page.
        onSelected: (index) =>
            shell.goBranch(branches[index], initialLocation: index == selected),
        destinations: [
          (Icons.calendar_today_outlined, texts.tabMonth),
          for (final tab in tabs) (tabIcon(tab), tabName(texts, tab)),
        ],
      ),
    );
  }
}

/// The tabs, with Add beside them. Add is an action, not a place, so it is not
/// a tab.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.isLeftHanded,
  });

  final List<(IconData, String)> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool isLeftHanded;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final count = destinations.length;
    final slot = (MediaQuery.sizeOf(context).width - 76) / count;
    void add() => context.push('/entry/new');

    final bar = count < 2
        ? null
        : NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: onSelected,
            destinations: [
              for (final (icon, name) in destinations)
                NavigationDestination(icon: Icon(icon), label: name),
            ],
          );
    // Alone, or without enough room beside the names of the tabs.
    if (bar == null || slot < 64 * math.min(scale, 1.3)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          SafeArea(
            top: false,
            // The tabs keep clear of the edge of the screen themselves.
            bottom: bar == null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: add,
                  icon: const Icon(Icons.add),
                  label: Text(texts.add),
                ),
              ),
            ),
          ),
          ?bar,
        ],
      );
    }
    final button = SafeArea(
      top: false,
      left: isLeftHanded,
      right: !isLeftHanded,
      child: Padding(
        padding: isLeftHanded
            ? const EdgeInsets.only(left: 16, right: 4)
            : const EdgeInsets.only(left: 4, right: 16),
        child: SizedBox.square(
          dimension: 56,
          child: IconButton.filled(
            onPressed: add,
            icon: const Icon(Icons.add, size: 28),
            tooltip: texts.add,
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(),
        Row(
          children: [
            if (isLeftHanded) button,
            Expanded(child: bar),
            if (!isLeftHanded) button,
          ],
        ),
      ],
    );
  }
}
