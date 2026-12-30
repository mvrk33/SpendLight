/// How the user has arranged the app. Reading never fails: what is unknown,
/// for example from a newer version, is left out and the rest is kept.
library;

import 'dart:math';

/// Pages that can stand beside Home at the bottom. That one always does, so it is
/// not in here.
enum AppTab { plan, insights, bills, activity }

/// Parts of Home below what is left to spend, which always comes first together
/// with anything that needs a decision. In their usual order.
enum MonthSection { bills, goals, limits, festivals, spending }

List<T> _moved<T>(List<T> list, T item, int to) {
  final result = [...list]..remove(item);
  return result..insert(to.clamp(0, result.length), item);
}

bool _isSame<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class TabLayout {
  const TabLayout([
    this.tabs = const [AppTab.bills, AppTab.insights, AppTab.plan],
  ]);

  /// Up to version 1.8 it was a list, of two at most. The usual one of then is no
  /// choice of the user.
  factory TabLayout.fromStored(Object? stored) {
    final isOld = stored is List;
    if (stored is Map) stored = stored['tabs'];
    if (stored is! List) return const TabLayout();
    if (isOld && _isSame(stored, const ['plan', 'bills'])) {
      return const TabLayout();
    }
    final names = AppTab.values.asNameMap();
    final tabs = {for (final name in stored) ?names[name]}.take(most).toList();
    // An empty list is a choice. A list of nothing but strangers is not.
    return tabs.isEmpty && stored.isNotEmpty
        ? const TabLayout()
        : TabLayout(tabs);
  }

  /// More would leave too little room for each.
  static const most = 3;

  final List<AppTab> tabs;

  bool get isFull => tabs.length >= most;

  /// Pages that have to be reached another way.
  List<AppTab> get others => [
    for (final tab in AppTab.values)
      if (!tabs.contains(tab)) tab,
  ];

  TabLayout moved(AppTab tab, int to) =>
      tabs.contains(tab) ? TabLayout(_moved(tabs, tab, to)) : this;

  TabLayout withTab(AppTab tab) =>
      isFull || tabs.contains(tab) ? this : TabLayout([...tabs, tab]);

  TabLayout without(AppTab tab) => TabLayout([
    for (final other in tabs)
      if (other != tab) other,
  ]);

  Object toStored() => {
    'tabs': [for (final tab in tabs) tab.name],
  };

  @override
  bool operator ==(Object other) =>
      other is TabLayout && _isSame(other.tabs, tabs);

  @override
  int get hashCode => Object.hashAll(tabs);
}

final class MonthLayout {
  const MonthLayout({this.order = MonthSection.values, this.hidden = const {}});

  factory MonthLayout.fromStored(Object? stored) {
    if (stored is! Map) return const MonthLayout();
    final names = MonthSection.values.asNameMap();
    Set<MonthSection> read(Object? list) => {
      if (list is List)
        for (final name in list) ?names[name],
    };
    final order = read(stored['order']).toList();
    final hidden = read(stored['hidden']);
    if (stored['version'] == null) {
      // As it was arranged up to version 1.8, with the limits left out unless
      // somebody wanted them. Only what the user changed about it is kept.
      const before = ['goals', 'festivals', 'bills', 'limits', 'spending'];
      if (_isSame([for (final one in order) one.name], before)) order.clear();
      hidden.remove(MonthSection.limits);
    }
    // Sections that came with a later version take their usual place.
    for (final (index, section) in MonthSection.values.indexed) {
      if (order.contains(section)) continue;
      final before = MonthSection.values
          .take(index)
          .where(order.contains)
          .lastOrNull;
      order.insert(before == null ? 0 : order.indexOf(before) + 1, section);
      if (const MonthLayout().hidden.contains(section)) hidden.add(section);
    }
    return MonthLayout(order: order, hidden: hidden);
  }

  final List<MonthSection> order;
  final Set<MonthSection> hidden;

  List<MonthSection> get shown => [
    for (final section in order)
      if (!hidden.contains(section)) section,
  ];

  MonthLayout moved(MonthSection section, int to) =>
      MonthLayout(order: _moved(order, section, to), hidden: hidden);

  MonthLayout showing(MonthSection section, {required bool isShown}) =>
      MonthLayout(
        order: order,
        hidden: isShown ? ({...hidden}..remove(section)) : {...hidden, section},
      );

  Object toStored() => {
    'version': 2,
    'order': [for (final section in order) section.name],
    'hidden': [
      for (final section in order)
        if (hidden.contains(section)) section.name,
    ],
  };

  @override
  bool operator ==(Object other) =>
      other is MonthLayout &&
      _isSame(other.order, order) &&
      other.hidden.length == hidden.length &&
      other.hidden.containsAll(hidden);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(order), Object.hashAllUnordered(hidden));
}

/// How the sheet for a new expense looks.
final class QuickEntry {
  const QuickEntry({
    this.columns = 4,
    this.hasDate = true,
    this.hasNote = true,
    this.hasGoal = true,
    this.hasSaveButton = true,
    this.isLeftHanded = false,
    this.hasKeys = false,
  });

  factory QuickEntry.fromStored(Object? stored) {
    if (stored is! Map) return const QuickEntry();
    const usual = QuickEntry();
    bool read(String key, bool otherwise) => switch (stored[key]) {
      final bool value => value,
      _ => otherwise,
    };
    return QuickEntry(
      columns: switch (stored['columns']) {
        final int count when columnChoices.contains(count) => count,
        _ => usual.columns,
      },
      hasDate: read('date', usual.hasDate),
      hasNote: read('note', usual.hasNote),
      hasGoal: read('goal', usual.hasGoal),
      hasSaveButton: read('saveButton', usual.hasSaveButton),
      isLeftHanded: read('leftHanded', usual.isLeftHanded),
      hasKeys: read('keys', usual.hasKeys),
    );
  }

  static const columnChoices = [2, 3, 4, 5];

  /// Categories side by side, where they fit.
  final int columns;
  final bool hasDate;
  final bool hasNote;
  final bool hasGoal;

  /// A tap on a category only chooses it, and a button saves.
  final bool hasSaveButton;
  final bool isLeftHanded;

  /// Number keys and a note instead of one line such as "chai 20".
  final bool hasKeys;

  QuickEntry change({
    int? columns,
    bool? hasDate,
    bool? hasNote,
    bool? hasGoal,
    bool? hasSaveButton,
    bool? isLeftHanded,
    bool? hasKeys,
  }) => QuickEntry(
    columns: columns ?? this.columns,
    hasDate: hasDate ?? this.hasDate,
    hasNote: hasNote ?? this.hasNote,
    hasGoal: hasGoal ?? this.hasGoal,
    hasSaveButton: hasSaveButton ?? this.hasSaveButton,
    isLeftHanded: isLeftHanded ?? this.isLeftHanded,
    hasKeys: hasKeys ?? this.hasKeys,
  );

  Object toStored() => {
    'columns': columns,
    'date': hasDate,
    'note': hasNote,
    'goal': hasGoal,
    'saveButton': hasSaveButton,
    'leftHanded': isLeftHanded,
    'keys': hasKeys,
  };

  @override
  bool operator ==(Object other) =>
      other is QuickEntry &&
      other.columns == columns &&
      other.hasDate == hasDate &&
      other.hasNote == hasNote &&
      other.hasGoal == hasGoal &&
      other.hasSaveButton == hasSaveButton &&
      other.isLeftHanded == isLeftHanded &&
      other.hasKeys == hasKeys;

  @override
  int get hashCode => Object.hash(
    columns,
    hasDate,
    hasNote,
    hasGoal,
    hasSaveButton,
    isLeftHanded,
    hasKeys,
  );
}

/// How wide the page for adding an expense gets on a large screen, so that a
/// thumb still reaches everything.
const entryWidest = 560.0;

/// How much of a screen [width] wide the categories have.
double categoriesWidth(double width) => min(width, entryWidest) - 20;

/// The most categories that fit side by side in [width] with text enlarged by
/// [scale], so that no usual name breaks inside a word.
int mostColumns({required double width, required double scale}) => scale > 1.6
    ? 2
    : scale > 1.2
    ? 3
    : width / 5 >= 62 * scale + 6
    ? 5
    : 4;

int categoryColumns({
  required int chosen,
  required double width,
  required double scale,
}) => min(chosen, mostColumns(width: width, scale: scale));
