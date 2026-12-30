import '../domain/indian_letters.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_tint.dart';

/// What a category is known by.
typedef CategoryLook = ({
  String? name,
  String? icon,
  String? builtIn,
  Bucket? bucket,
});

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
      'care' => texts.categoryCare,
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
  'care': AppIcon.scissors,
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

/// Words that say more about a bill than its category does. An internet bill and
/// electricity are both utilities. The first one that is in the name counts.
const _billWords = {
  'car': AppIcon.car,
  'internet': AppIcon.wifi,
  'broadband': AppIcon.wifi,
  'wifi': AppIcon.wifi,
  'fibre': AppIcon.wifi,
  'fiber': AppIcon.wifi,
  'water': AppIcon.drop,
  'phone': AppIcon.phone,
  'mobile': AppIcon.phone,
  'recharge': AppIcon.phone,
  'postpaid': AppIcon.phone,
  'prepaid': AppIcon.phone,
  'insurance': AppIcon.umbrella,
  'school': AppIcon.cap,
  'college': AppIcon.cap,
  'tuition': AppIcon.cap,
  'gym': AppIcon.dumbbell,
  'netflix': AppIcon.subscriptions,
  'hotstar': AppIcon.subscriptions,
  'spotify': AppIcon.subscriptions,
  'गाडी': AppIcon.car,
  'कार': AppIcon.car,
  'gaadi': AppIcon.car,
  'इंटरनेट': AppIcon.wifi,
  'वाईफाई': AppIcon.wifi,
  'ब्रॉडबैंड': AppIcon.wifi,
  'पानी': AppIcon.drop,
  'paani': AppIcon.drop,
  'pani': AppIcon.drop,
  'फोन': AppIcon.phone,
  'मोबाइल': AppIcon.phone,
  'रिचार्ज': AppIcon.phone,
  'बीमा': AppIcon.umbrella,
  'bima': AppIcon.umbrella,
  'beema': AppIcon.umbrella,
  'इंश्योरेंस': AppIcon.umbrella,
  'स्कूल': AppIcon.cap,
  'कॉलेज': AppIcon.cap,
  'ट्यूशन': AppIcon.cap,
  'जिम': AppIcon.dumbbell,
  // Last, because the internet at home is still the internet.
  'rent': AppIcon.home,
  'house': AppIcon.home,
  'home': AppIcon.home,
  'किराया': AppIcon.home,
  'kiraya': AppIcon.home,
  'घर': AppIcon.home,
  'ghar': AppIcon.home,
  'मकान': AppIcon.home,
  'makan': AppIcon.home,
};

/// The icon of a bill: by its name when that is clear, or else that of its
/// category. An [icon] that someone chose for the category always counts.
AppIcon billIcon(String name, {String? icon, String? builtIn}) {
  if (icon == null) {
    // "Wi-Fi" would be two words.
    final words = plainLetters(
      noteKey(
        name
            .toLowerCase()
            .replaceAll('wi-fi', 'wifi')
            .replaceAll('वाई-फ', 'वाईफ'),
      ),
    ).split(' ');
    for (final MapEntry(key: word, value: icon) in _billWords.entries) {
      if (words.contains(word)) return icon;
    }
  }
  return categoryIcon(icon: icon, builtIn: builtIn);
}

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
