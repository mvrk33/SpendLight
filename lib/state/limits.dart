import '../data/stores/ledger_store.dart';
import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import '../ui/beam.dart';
import '../ui/category_look.dart';

/// Something that can have a limit, with what it comes to. [categoryId] is null
/// for the three groups.
typedef LimitLine = ({
  String name,
  int amount,
  int? limit,
  BeamPart part,
  bool canBeOver,
  String? categoryId,
});

/// Needs, wants and savings, then every category with a limit of its own.
List<LimitLine> limitLines(Texts texts, MonthData data, MonthSummary summary) {
  LimitLine group(String name, int amount, int? limit, BeamPart part) => (
    name: name,
    amount: amount,
    limit: limit,
    part: part,
    canBeOver: part != BeamPart.goals,
    categoryId: null,
  );
  final categories = data.categories.values.toList()
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return [
    group(texts.needs, summary.needs, data.limits['need'], BeamPart.fixed),
    group(texts.wants, summary.wants, data.limits['want'], BeamPart.spent),
    group(texts.savings, summary.savings, data.goalAmount, BeamPart.goals),
    if (summary.unsorted != 0)
      group(texts.notSorted, summary.unsorted, null, BeamPart.spent),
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
          part: BeamPart.spent,
          canBeOver: true,
          categoryId: category.id,
        ),
  ];
}
