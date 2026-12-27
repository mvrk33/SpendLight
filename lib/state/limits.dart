import '../data/stores/ledger_store.dart';
import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/money_tint.dart';

/// Something that can have a limit, with what it comes to. [categoryId] is null
/// for the three groups.
typedef LimitLine = ({
  String name,
  int amount,
  int? limit,
  MoneyTint tint,
  bool canBeOver,
  String? categoryId,
});

/// Needs, wants and savings, then every category with a limit of its own.
List<LimitLine> limitLines(Texts texts, MonthData data, MonthSummary summary) {
  LimitLine group(String name, int amount, int? limit, MoneyTint tint) => (
    name: name,
    amount: amount,
    limit: limit,
    tint: tint,
    canBeOver: tint != MoneyTint.saving,
    categoryId: null,
  );
  final categories = data.categories.values.toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return [
    group(texts.needs, summary.needs, data.limits['need'], MoneyTint.need),
    group(texts.wants, summary.wants, data.limits['want'], MoneyTint.want),
    group(texts.savings, summary.savings, data.goalAmount, MoneyTint.saving),
    if (summary.unsorted != 0)
      group(texts.notSorted, summary.unsorted, null, MoneyTint.neutral),
    for (final category in categories)
      if (category.deletedAt == null && data.limits.containsKey(category.id))
        (
          name: categoryName(
            texts,
            name: category.name,
            builtIn: category.builtIn,
          ),
          amount: summary.byCategory[category.id] ?? 0,
          limit: data.limits[category.id],
          tint: categoryTint(
            bucket: category.bucket,
            builtIn: category.builtIn,
          ),
          canBeOver: true,
          categoryId: category.id,
        ),
  ];
}
