import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/insights/insights_screen.dart';
import '../features/month/month_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/settings/settings_screen.dart';
import '../l10n/app_localizations.dart';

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
  ],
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
      appBar: AppBar(
        title: Text(titles[shell.currentIndex]),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: texts.settings,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Tapping the current tab again returns to its first page.
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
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
    );
  }
}
