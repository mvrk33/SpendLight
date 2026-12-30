import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/layout_prefs.dart';

void main() {
  group('tabs', () {
    test('only as many as have room, in the chosen order', () {
      const all = AppTab.values;
      const most = TabLayout.most;
      var tabs = TabLayout(all.take(most - 1).toList());
      expect(tabs.isFull, isFalse);
      tabs = tabs.withTab(all[most - 1]);
      expect(tabs.tabs, all.take(most));
      expect(tabs.isFull, isTrue);
      expect(tabs.withTab(all[most]), tabs);
      expect(tabs.others, all.skip(most));
      expect(tabs.moved(all[most - 1], 0).tabs.first, all[most - 1]);
      expect(tabs.moved(all.first, 99).tabs.last, all.first);
      expect(tabs.moved(all[most], 0), tabs);
      expect(tabs.without(all.first).tabs, all.take(most).skip(1));
    });

    test('of an older version stay, but not its usual ones', () {
      expect(TabLayout.fromStored(['plan', 'bills']), const TabLayout());
      expect(TabLayout.fromStored(['bills', 'plan']).tabs, [
        AppTab.bills,
        AppTab.plan,
      ]);
      const same = TabLayout([AppTab.plan, AppTab.bills]);
      expect(TabLayout.fromStored(same.toStored()), same);
    });

    test('are read back, whatever a newer version wrote', () {
      const own = TabLayout([AppTab.activity, AppTab.plan]);
      expect(TabLayout.fromStored(own.toStored()), own);
      expect(TabLayout.fromStored(<Object>[]).tabs, isEmpty);
      expect(TabLayout.fromStored(['trips', 'bills', 'bills', 3]).tabs, [
        AppTab.bills,
      ]);
      expect(TabLayout.fromStored(['trips']), const TabLayout());
      expect(
        TabLayout.fromStored(['plan', 'insights', 'bills', 'activity']).tabs,
        hasLength(TabLayout.most),
      );
      for (final odd in [null, 'plan', 3, <String, Object>{}]) {
        expect(TabLayout.fromStored(odd), const TabLayout());
      }
    });
  });

  group('sections of Month', () {
    test('are hidden and moved', () {
      const usual = MonthLayout();
      expect(usual.shown, [
        MonthSection.bills,
        MonthSection.limits,
        MonthSection.goals,
        MonthSection.festivals,
        MonthSection.spending,
      ]);
      final own = usual
          .showing(MonthSection.bills, isShown: false)
          .moved(MonthSection.spending, 0);
      expect(own.shown, [
        MonthSection.spending,
        MonthSection.limits,
        MonthSection.goals,
        MonthSection.festivals,
      ]);
      expect(MonthLayout.fromStored(own.toStored()), own);
      // A hidden one keeps its place.
      expect(own.showing(MonthSection.bills, isShown: true).order, own.order);
    });

    test('of an older version keep only what was changed', () {
      const before = ['goals', 'festivals', 'bills', 'limits', 'spending'];
      expect(
        MonthLayout.fromStored({
          'order': before,
          'hidden': ['limits'],
        }),
        const MonthLayout(),
      );
      final read = MonthLayout.fromStored({
        'order': before,
        'hidden': ['limits', 'festivals'],
      });
      expect(read.order, const MonthLayout().order);
      expect(read.hidden, {MonthSection.festivals});
      final own = const MonthLayout().showing(
        MonthSection.limits,
        isShown: false,
      );
      expect(MonthLayout.fromStored(own.toStored()), own);
    });

    test('a section that is missing takes its usual place', () {
      final read = MonthLayout.fromStored({
        'order': ['spending', 'trips', 'goals'],
        'hidden': ['spending', 7],
      });
      expect(read.order, [
        MonthSection.bills,
        MonthSection.limits,
        MonthSection.spending,
        MonthSection.goals,
        MonthSection.festivals,
      ]);
      expect(read.hidden, {MonthSection.spending});
      for (final odd in [null, 'x', <Object>[]]) {
        expect(MonthLayout.fromStored(odd), const MonthLayout());
      }
    });
  });

  test('every choice for adding expenses stands alone', () {
    const own = QuickEntry(
      columns: 3,
      hasNote: false,
      hasSaveButton: true,
      isLeftHanded: true,
      hasKeys: true,
    );
    expect(QuickEntry.fromStored(own.toStored()), own);
    expect(
      QuickEntry.fromStored({'columns': 9, 'note': 'no', 'leftHanded': true}),
      const QuickEntry(isLeftHanded: true),
    );
  });

  test('no more categories side by side than fit', () {
    int fit(double width, double scale) =>
        mostColumns(width: width, scale: scale);
    expect(fit(361, 1), 5);
    expect(fit(328, 1), 4);
    expect(fit(380, 1.15), 4);
    expect(fit(380, 1.3), 3);
    expect(fit(380, 2), 2);
    expect(categoryColumns(chosen: 2, width: 361, scale: 1), 2);
    expect(categoryColumns(chosen: 5, width: 328, scale: 1), 4);
  });
}
