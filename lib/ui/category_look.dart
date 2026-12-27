import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

String categoryName(Texts texts, {String? name, String? builtIn}) =>
    name ??
    switch (builtIn) {
      'groceries' => texts.categoryGroceries,
      'eatingOut' => texts.categoryEatingOut,
      'transport' => texts.categoryTransport,
      'shopping' => texts.categoryShopping,
      'home' => texts.categoryHome,
      'utilities' => texts.categoryUtilities,
      'health' => texts.categoryHealth,
      'fun' => texts.categoryFun,
      'family' => texts.categoryFamily,
      'gifts' => texts.categoryGifts,
      'loans' => texts.categoryLoans,
      _ => texts.categoryOther,
    };

IconData categoryIcon(String? builtIn) => switch (builtIn) {
  'groceries' => Icons.shopping_basket_outlined,
  'eatingOut' => Icons.restaurant_outlined,
  'transport' => Icons.directions_bus_outlined,
  'shopping' => Icons.shopping_bag_outlined,
  'home' => Icons.home_outlined,
  'utilities' => Icons.bolt_outlined,
  'health' => Icons.medical_services_outlined,
  'fun' => Icons.movie_outlined,
  'family' => Icons.people_outline,
  'gifts' => Icons.card_giftcard_outlined,
  'loans' => Icons.account_balance_outlined,
  _ => Icons.more_horiz,
};
