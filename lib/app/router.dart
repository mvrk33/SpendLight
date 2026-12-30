import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/layout_prefs.dart';
import '../domain/models.dart';
import '../domain/widget_cards.dart';
import '../features/activity/activity_screen.dart';
import '../features/bills/bill_sheet.dart';
import '../features/bills/card_due_sheet.dart';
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
import '../features/live/live_sheet.dart';
import '../features/loans/extra_sheet.dart';
import '../features/loans/loan_screen.dart';
import '../features/loans/loan_sheet.dart';
import '../features/lock/confirm_screen.dart';
import '../features/lock/lock_settings_screen.dart';
import '../features/month/balance_sheet.dart';
import '../features/month/breakdown_sheet.dart';
import '../features/month/carry_sheet.dart';
import '../features/family/family_screen.dart';
import '../features/family/member_screen.dart';
import '../features/family/member_sheet.dart';
import '../features/month/income_sheet.dart';
import '../features/month/month_of_sheet.dart';
import '../features/month/month_screen.dart';
import '../features/month/months_sheet.dart';
import '../features/month/range_sheet.dart';
import '../features/month/salary_sheet.dart';
import '../features/month/salary_status_sheet.dart';
import '../features/month/update_moment.dart';
import '../features/new_month/new_month_screen.dart';
import '../features/occasions/again_screen.dart';
import '../features/occasions/cost_sheet.dart';
import '../features/occasions/early_screen.dart';
import '../features/occasions/events_screen.dart';
import '../features/occasions/keep_sheet.dart';
import '../features/occasions/finish_sheet.dart';
import '../features/occasions/goal_choice_sheet.dart';
import '../features/occasions/occasion_screen.dart';
import '../features/occasions/occasion_sheet.dart';
import '../features/occasions/pick_screen.dart';
import '../features/occasions/whose_sheet.dart';
import '../features/people/move_sheet.dart';
import '../features/people/name_sheet.dart';
import '../features/people/people_screen.dart';
import '../features/people/person_screen.dart';
import '../features/plan/amount_sheet.dart';
import '../features/plan/goal_screen.dart';
import '../features/plan/goal_sheet.dart';
import '../features/plan/money_sheets.dart';
import '../features/plan/plan_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/colour_screen.dart';
import '../features/settings/event_counter_screen.dart';
import '../features/settings/home_widget_screen.dart';
import '../features/settings/widget_list.dart';
import '../features/settings/widget_occasion_screen.dart';
import '../features/settings/language_screen.dart';
import '../features/settings/look_screen.dart';
import '../features/settings/month_layout_screen.dart';
import '../features/settings/month_start_sheet.dart';
import '../features/settings/quick_entry_screen.dart';
import '../features/settings/reminders_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/suggestions_screen.dart';
import '../features/settings/tabs_screen.dart';
import '../features/settings/update_card.dart';
import '../features/settings/updates_screen.dart';
import '../features/year/year_screen.dart';
import '../l10n/app_localizations.dart';
import '../state/layout.dart';
import '../ui/app_page.dart';
import '../ui/card_page.dart';
import '../ui/hero_page.dart';
import '../ui/nav_bar.dart';
import '../ui/paid_or_planned.dart';
import '../ui/sheet.dart';
import '../ui/tab_look.dart';

GoRouter createRouter() => GoRouter(
  initialLocation: '/month',
  // Android passes on a first page that another app has asked for.
  overridePlatformDefaultLocation: true,
  routes: [
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, shell) => AppPage(
        key: state.pageKey,
        child: UpdateMoment(child: _TabShell(shell: shell)),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/month',
              builder: (context, state) => const MonthScreen(),
            ),
          ],
        ),
        // All of them always exist, and the bar shows the chosen ones. Nothing
        // links to these paths but the bar: go_router cannot open the same one
        // twice.
        _branch('/tab/plan', const PlanScreen()),
        _branch('/tab/insights', const InsightsScreen()),
        _branch('/tab/bills', const BillsScreen()),
        _branch('/tab/activity', const ActivityScreen()),
      ],
    ),
    _page('/settings', (_) => const SettingsScreen()),
    // The same pages with a back button, for links from anywhere.
    _page('/plan', (_) => const PlanScreen()),
    _page('/insights', (_) => const InsightsScreen()),
    _page('/bills', (_) => const BillsScreen()),
    // With `?search` the keyboard is ready.
    _page(
      '/activity',
      (state) => ActivityScreen(
        isSearching: state.uri.queryParameters.containsKey('search'),
      ),
    ),
    _page(
      '/settings/look',
      (_) => const LookScreen(),
      routes: [
        _page('accent', (_) => const ColourScreen(isAccent: true)),
        _page('background', (_) => const ColourScreen(isAccent: false)),
      ],
    ),
    _page('/settings/suggestions', (_) => const SuggestionsScreen()),
    _page('/settings/updates', (_) => const UpdatesScreen()),
    _card('/update', const UpdateCardScreen()),
    _card('/updated', const UpdateCardScreen(isWelcome: true)),
    _page('/settings/about', (_) => const AboutScreen()),
    _page('/settings/language', (_) => const LanguageScreen()),
    _page('/settings/tabs', (_) => const TabsScreen()),
    _page('/settings/month', (_) => const MonthLayoutScreen()),
    _page('/settings/adding', (_) => const QuickEntryScreen()),
    _page('/settings/lock', (_) => const LockSettingsScreen()),
    _page('/settings/reminders', (_) => const RemindersScreen()),
    // Nothing leads here on an iPhone.
    _page(
      '/settings/widget',
      (_) => const HomeWidgetScreen(),
      routes: [
        // With `?for` and the number of a widget that is there, or else for one
        // that is about to be added.
        _page(
          'occasion',
          (state) => WidgetOccasionScreen(
            widget: int.tryParse(state.uri.queryParameters['for'] ?? ''),
          ),
        ),
        // What one of them looks like.
        _sheet(
          'look/:id',
          (state) => WidgetSampleSheet(
            WidgetKind.values.asNameMap()[state.id] ?? WidgetKind.today,
          ),
        ),
      ],
    ),
    _page('/settings/event-counter', (_) => const EventCounterScreen()),
    _sheet('/settings/month-start', (_) => const MonthStartSheet()),
    _page('/confirm', (_) => const ConfirmScreen()),
    _sheet(
      '/insights/category/:id',
      (state) =>
          CategoryMonthSheet(categoryId: state.id == 'none' ? null : state.id),
    ),
    _page('/year', (_) => const YearScreen()),
    _page('/erase', (_) => const EraseScreen()),
    _page(
      '/files',
      (_) => const FilesScreen(),
      routes: [
        _page('backup', (_) => const BackupScreen()),
        _page('restore', (_) => const RestoreScreen()),
        _page(
          'cloud',
          (state) =>
              CloudScreen(isFirst: state.uri.queryParameters['first'] != null),
        ),
        _page('import', (_) => const ImportScreen()),
      ],
    ),
    _page('/categories', (_) => const CategoriesScreen()),
    _sheet('/categories/new', (_) => const CategorySheet()),
    _sheet(
      '/categories/item/:id',
      (state) => CategorySheet(categoryId: state.id),
    ),
    // With `?month` for one that stays the same whatever month is shown.
    _page('/new-month', (state) => NewMonthScreen(monthId: state.month)),
    _sheet(
      '/goals/new',
      // With `?cost` for a cost that comes once a year. Only its ID: an address
      // outlives the page while the app is locked.
      (state) => GoalSheet(
        costId: state.uri.queryParameters['cost'],
        occasionId: state.uri.queryParameters['occasion'],
        askedNumber: state.asked,
      ),
    ),
    _sheet('/goals/amount', (_) => const GoalAmountSheet()),
    _sheet('/goals/set-aside', (_) => const SetAsideSheet()),
    _sheet(
      '/goals/take',
      (_) => const GoalMoveSheet(goalId: null, kind: GoalMoveKind.takeOut),
    ),
    _page('/goals/item/:id', (state) => GoalScreen(goalId: state.id!)),
    _sheet('/goals/item/:id/edit', (state) => GoalSheet(goalId: state.id)),
    _sheet('/goals/item/:id/end', (state) => EndGoalSheet(goalId: state.id!)),
    _sheet(
      '/goals/item/:id/add',
      (state) => GoalMoveSheet(goalId: state.id, kind: GoalMoveKind.setAside),
    ),
    _sheet(
      '/goals/item/:id/take',
      (state) => GoalMoveSheet(goalId: state.id, kind: GoalMoveKind.takeOut),
    ),
    _page('/occasions', (_) => const EventsScreen()),
    _sheet('/occasions/whose', isForm: false, (_) => const WhoseSheet()),
    // The one of last time, and with `?festival` the number of what it is for
    // now, see `FestivalForms`.
    _page(
      '/occasions/again',
      (state) => AgainScreen.next(
        likeId: state.uri.queryParameters['like']!,
        festivalNumber: state.uri.queryParameters['festival'],
      ),
    ),
    // With `?like` for one that begins as a copy of another. `?asked` is the
    // number of what Event Counter asked for, here and in other forms.
    _sheet(
      '/occasions/new',
      (state) => OccasionSheet(
        likeId: state.uri.queryParameters['like'],
        askedNumber: state.asked,
        festivalNumber: state.uri.queryParameters['festival'],
      ),
    ),
    _page(
      '/occasions/item/:id',
      (state) => OccasionScreen(occasionId: state.id!),
    ),
    _sheet(
      '/occasions/item/:id/edit',
      (state) => OccasionSheet(occasionId: state.id),
    ),
    _sheet(
      '/occasions/item/:id/finish',
      (state) => FinishOccasionSheet(occasionId: state.id!),
    ),
    _sheet(
      '/occasions/item/:id/goal',
      (state) => OccasionGoalSheet(occasionId: state.id!),
    ),
    _page(
      '/occasions/item/:id/again',
      (state) => AgainScreen.into(occasionId: state.id!),
    ),
    _page(
      '/occasions/item/:id/save',
      (state) => EarlyScreen(occasionId: state.id!),
    ),
    _sheet(
      '/occasions/item/:id/keep',
      (state) => KeepSheet(occasionId: state.id!),
    ),
    _page(
      '/occasions/item/:id/pick',
      (state) => PickExpensesScreen(occasionId: state.id!),
    ),
    // `new` for one that does not exist yet.
    _sheet(
      '/occasions/item/:id/cost/:cost',
      (state) => CostSheet(
        occasionId: state.id!,
        costId: switch (state.pathParameters['cost']) {
          'new' => null,
          final id => id,
        },
      ),
    ),
    // Nothing leads to these on an iPhone.
    _sheet('/live/occasion/:id', (state) => LiveSheet(occasionId: state.id)),
    _sheet('/live/shopping', (_) => const LiveSheet()),
    _page('/family', (_) => const FamilyScreen()),
    _sheet('/family/new', (_) => const MemberSheet()),
    _sheet('/family/:id', (state) => MemberSheet(memberId: state.id)),
    // `everyone` for what is for nobody in particular.
    _page(
      '/insights/member/:id',
      (state) =>
          MemberScreen(memberId: state.id == 'everyone' ? null : state.id),
    ),
    _page('/people', (_) => const PeopleScreen()),
    _page('/people/:id', (state) => PersonScreen(personId: state.id!)),
    _sheet('/people/:id/name', (state) => NameSheet(personId: state.id!)),
    // With `?kind` for what happened, or it asks, and `?person` with the ID of a
    // known one.
    _sheet(
      '/people/move/new',
      (state) => MoveSheet(
        kind: DebtMoveKind.values
            .asNameMap()[state.uri.queryParameters['kind']],
        personId: state.uri.queryParameters['person'],
      ),
    ),
    _sheet('/people/move/:id', (state) => MoveSheet(moveId: state.id)),
    _sheet('/months', isForm: false, (_) => const MonthsSheet()),
    _sheet(
      '/insights/months',
      isForm: false,
      (_) => const MonthsSheet(isForInsights: true),
    ),
    _sheet('/budget', (_) => const BudgetSheet()),
    _sheet('/budget/new-category', (_) => const CategoryLimitSheet()),
    _sheet(
      '/budget/category/:id',
      (state) => CategoryLimitSheet(categoryId: state.id),
    ),
    // With `?later` it is only saved together with the month being set up.
    _sheet(
      '/bills/new',
      (state) => BillSheet(
        monthId: state.month,
        isForLater: state.uri.queryParameters.containsKey('later'),
        // Typed on the page for an expense, and not in the address, which is
        // told to the phone.
        draft: switch (state.extra) {
          final BillDraft draft => draft,
          _ => null,
        },
        isPlan: state.uri.queryParameters.containsKey('plan'),
      ),
    ),
    _sheet('/bills/item/:id', (state) => BillSheet(itemId: state.id)),
    _sheet('/bills/item/:id/due', (state) => CardDueSheet(itemId: state.id!)),
    // A bill that is not due in the month on the screen, or in `?month`.
    _sheet(
      '/bills/series/:id',
      (state) => BillSheet(seriesId: state.id, monthId: state.month),
    ),
    _sheet(
      '/loans/new',
      // With `?bill` for a bill that is there. Only its ID, as for a goal.
      (state) => LoanSheet(billId: state.uri.queryParameters['bill']),
    ),
    _page('/loans/item/:id', (state) => LoanScreen(loanId: state.id!)),
    // With `?balance` only to take over the balance of the bank.
    _sheet(
      '/loans/item/:id/edit',
      (state) => LoanSheet(
        loanId: state.id,
        isOnlyBalance: state.uri.queryParameters.containsKey('balance'),
      ),
    ),
    _sheet('/loans/item/:id/extra', (state) => ExtraSheet(loanId: state.id!)),
    // Adding and changing an expense takes the whole screen.
    _sheet(
      '/entry/new',
      isFull: true,
      (state) => EntrySheet(
        likeId: state.uri.queryParameters['like'],
        occasion: (
          id: state.uri.queryParameters['occasion'],
          costId: state.uri.queryParameters['cost'],
        ),
        askedNumber: state.asked,
        builtIn: state.uri.queryParameters['category'],
        isSplit: state.uri.queryParameters.containsKey('split'),
      ),
    ),
    _sheet(
      '/entry/:id',
      isFull: true,
      (state) => EntrySheet(entryId: state.id),
    ),
    _sheet('/entry/:id/back', (state) => MoneyBackSheet(expenseId: state.id)),
    _sheet('/back/:id', (state) => MoneyBackSheet(entryId: state.id)),
    _sheet('/balance', (_) => const BalanceSheet()),
    _sheet(
      '/salary',
      (state) => MonthOfSheet(
        monthId: state.month,
        builder: (data) => SalarySheet(data: data),
      ),
    ),
    _sheet(
      '/salary/status',
      isForm: false,
      (state) => MonthOfSheet(
        monthId: state.month,
        builder: (data) => SalaryStatusSheet(data: data),
      ),
    ),
    // With `?plan` from the button that adds, where it is one of three.
    _sheet(
      '/income/new',
      (state) => IncomeSheet(
        isChoice: state.uri.queryParameters.containsKey('plan'),
        draft: switch (state.extra) {
          final BillDraft draft => draft,
          _ => null,
        },
      ),
    ),
    _sheet('/income/:id', (state) => IncomeSheet(entryId: state.id)),
    _sheet(
      '/carry',
      isForm: false,
      (state) => MonthOfSheet(
        monthId: state.month,
        builder: (data) => CarrySheet(data: data),
      ),
    ),
    _sheet('/breakdown', isForm: false, (_) => const BreakdownSheet()),
    _sheet('/range', (_) => const RangeSheet()),
  ],
);

extension on GoRouterState {
  String? get id => pathParameters['id'];
  String? get asked => uri.queryParameters['asked'];
  String? get month => uri.queryParameters['month'];
}

/// Every page keeps to its own width, so that its hero reaches the edges.
GoRoute _page(
  String path,
  Widget Function(GoRouterState state) build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  routes: routes,
  pageBuilder: (context, state) =>
      AppPage(key: state.pageKey, child: build(state)),
);

GoRoute _sheet(
  String path,
  Widget Function(GoRouterState state) build, {
  bool isFull = false,
  bool isForm = true,
}) => GoRoute(
  path: path,
  pageBuilder: (context, state) => SheetPage(
    key: state.pageKey,
    isFull: isFull,
    isForm: isForm,
    child: build(state),
  ),
);

GoRoute _card(String path, Widget card) => GoRoute(
  path: path,
  pageBuilder: (context, state) => CardPage(key: state.pageKey, child: card),
);

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (context, state) => screen)],
);

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final layout = ref.watch(tabLayoutProvider).value ?? const TabLayout();
    final branches = [0, for (final tab in layout.tabs) 1 + tab.index];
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
      body: TabPlace(child: shell),
      bottomNavigationBar: NavBar(
        isLeftHanded:
            ref.watch(quickEntryProvider).value?.isLeftHanded ?? false,
        selected: selected < 0 ? 0 : selected,
        // Tapping the current tab again returns to its first page.
        onSelected: (index) =>
            shell.goBranch(branches[index], initialLocation: index == selected),
        onAdd: () => context.push('/entry/new'),
        tabs: navTabs(texts, layout),
      ),
    );
  }
}
