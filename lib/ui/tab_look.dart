import '../domain/layout_prefs.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'nav_bar.dart';

String tabName(Texts texts, AppTab tab) => switch (tab) {
  AppTab.plan => texts.tabPlan,
  AppTab.insights => texts.tabInsights,
  AppTab.bills => texts.tabComing,
  AppTab.activity => texts.tabActivity,
};

AppIcon tabIcon(AppTab tab) => switch (tab) {
  AppTab.plan => AppIcon.wallet,
  AppTab.insights => AppIcon.bars,
  AppTab.bills => AppIcon.calendar,
  AppTab.activity => AppIcon.history,
};

/// The page itself, for opening it from anywhere. The bar has its own copies.
String tabPath(AppTab tab) => '/${tab.name}';

/// All that stands at the bottom.
List<NavTab> navTabs(Texts texts, TabLayout layout) => [
  (icon: AppIcon.home, name: texts.tabHome),
  for (final tab in layout.tabs)
    (icon: tabIcon(tab), name: tabName(texts, tab)),
];
