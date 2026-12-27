import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_tint.dart';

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
      // Not the category Other, which people choose on purpose.
      null => texts.noCategory,
      _ => texts.categoryOther,
    };

/// Icons that can be chosen, by the name they are stored under. Names stay the
/// same for good, because saved categories use them.
const categoryIcons = {
  'groceries': AppIcon.basket,
  'eatingOut': AppIcon.fork,
  'coffee': AppIcon.cup,
  'transport': AppIcon.bus,
  'car': AppIcon.car,
  'fuel': AppIcon.pump,
  'travel': AppIcon.plane,
  'shopping': AppIcon.bag,
  'clothes': AppIcon.shirt,
  'home': AppIcon.home,
  'utilities': AppIcon.bolt,
  'phone': AppIcon.phone,
  'health': AppIcon.heart,
  'fitness': AppIcon.dumbbell,
  'education': AppIcon.cap,
  'children': AppIcon.baby,
  'pets': AppIcon.paw,
  'family': AppIcon.people,
  'gifts': AppIcon.gift,
  'giving': AppIcon.giving,
  'fun': AppIcon.ticket,
  'games': AppIcon.gamepad,
  'subscriptions': AppIcon.subscriptions,
  'loans': AppIcon.bank,
  'work': AppIcon.briefcase,
  'cash': AppIcon.cash,
  'cardBill': AppIcon.card,
  'other': AppIcon.dots,
};

AppIcon categoryIcon({String? icon, String? builtIn}) =>
    categoryIcons[icon ?? builtIn] ?? AppIcon.dots;

/// These can hold anything, so their colour takes no side.
const _neutral = {'cash', 'cardBill', 'other'};

/// The tint of the tile of a category. Without a [bucket] it is neutral.
MoneyTint categoryTint({Bucket? bucket, String? builtIn}) =>
    _neutral.contains(builtIn)
    ? MoneyTint.neutral
    : switch (bucket) {
        Bucket.need => MoneyTint.need,
        Bucket.want => MoneyTint.want,
        null => MoneyTint.neutral,
      };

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
