import 'package:material_ui/material_ui.dart';

import '../domain/layout_prefs.dart';
import '../l10n/app_localizations.dart';

String tabName(Texts texts, AppTab tab) => switch (tab) {
  AppTab.plan => texts.tabPlan,
  AppTab.insights => texts.tabInsights,
  AppTab.bills => texts.tabBills,
  AppTab.activity => texts.tabActivity,
};

IconData tabIcon(AppTab tab) => switch (tab) {
  AppTab.plan => Icons.flag_outlined,
  AppTab.insights => Icons.bar_chart_rounded,
  AppTab.bills => Icons.receipt_long_outlined,
  AppTab.activity => Icons.history,
};

/// The page itself, for opening it from anywhere. The bar has its own copies.
String tabPath(AppTab tab) => '/${tab.name}';
