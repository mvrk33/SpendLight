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
      'cash' => texts.categoryCash,
      'cardBill' => texts.categoryCardBill,
      _ => texts.categoryOther,
    };

/// Icons that can be chosen, by the name they are stored under. Names stay the
/// same for good, because saved categories use them.
const categoryIcons = {
  'groceries': Icons.shopping_basket_outlined,
  'eatingOut': Icons.restaurant_outlined,
  'coffee': Icons.local_cafe_outlined,
  'transport': Icons.directions_bus_outlined,
  'car': Icons.directions_car_outlined,
  'fuel': Icons.local_gas_station_outlined,
  'travel': Icons.flight_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'clothes': Icons.checkroom_outlined,
  'home': Icons.home_outlined,
  'utilities': Icons.bolt_outlined,
  'phone': Icons.smartphone_outlined,
  'health': Icons.medical_services_outlined,
  'fitness': Icons.fitness_center_outlined,
  'education': Icons.school_outlined,
  'children': Icons.child_care_outlined,
  'pets': Icons.pets_outlined,
  'family': Icons.people_outline,
  'gifts': Icons.card_giftcard_outlined,
  'giving': Icons.volunteer_activism_outlined,
  'fun': Icons.movie_outlined,
  'games': Icons.sports_esports_outlined,
  'subscriptions': Icons.subscriptions_outlined,
  'loans': Icons.account_balance_outlined,
  'work': Icons.work_outline,
  'cash': Icons.payments_outlined,
  'cardBill': Icons.credit_card_outlined,
  'other': Icons.more_horiz,
};

IconData categoryIcon({String? icon, String? builtIn}) =>
    categoryIcons[icon ?? builtIn] ?? Icons.more_horiz;

/// For screen readers, and shown on a long press.
String iconName(Texts texts, String icon) => switch (icon) {
  'coffee' => texts.iconCoffee,
  'car' => texts.iconCar,
  'fuel' => texts.iconFuel,
  'travel' => texts.iconTravel,
  'clothes' => texts.iconClothes,
  'phone' => texts.iconPhone,
  'fitness' => texts.iconFitness,
  'education' => texts.iconEducation,
  'children' => texts.iconChildren,
  'pets' => texts.iconPets,
  'giving' => texts.iconGiving,
  'games' => texts.iconGames,
  'subscriptions' => texts.iconSubscriptions,
  'work' => texts.iconWork,
  _ => categoryName(texts, builtIn: icon),
};
