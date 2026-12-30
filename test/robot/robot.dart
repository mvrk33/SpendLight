/// A user that tries everything: it taps, types, scrolls and goes back at random
/// in the real app with a full household, and checks after each step that nothing
/// is broken. Each run is repeated exactly by its seed.
///
/// flutter test test/robot/robot_test.dart --dart-define=FROM=0 --dart-define=TO=20
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/snapshot.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/member_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/event_link.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/sheet.dart';

import '../app/pump_app.dart';
import '../../tool/preview/household.dart';
import '../../tool/preview/stage.dart' show loadFonts;

const _steps = int.fromEnvironment('STEPS', defaultValue: 150);

const _pages = [
  '/bills', '/insights', '/plan', '/activity', '/activity?search',
  '/settings', '/entry/new', '/entry/new?split=1', '/bills/new', //
  '/bills/new?plan', '/goals/new', '/goals/amount', '/goals/set-aside',
  '/goals/take', '/loans', '/loans/new', '/occasions', '/occasions/new',
  '/people', '/people/move/new?kind=lent', '/people/move/new?kind=borrowed',
  '/people/move/new', '/categories', '/categories/new', '/budget',
  '/budget/new-category', '/salary', '/income/new',
  '/income/new?plan', '/salary/status', '/balance', '/breakdown',
  '/months', '/year', '/new-month', '/range', '/settings/look',
  '/settings/tabs', '/settings/month', '/settings/adding',
  '/settings/reminders', '/settings/suggestions', '/settings/language',
  '/settings/month-start', '/settings/event-counter', '/settings/about',
  '/settings/widget', '/occasions/whose', '/insights/months', '/files',
  '/live/shopping', '/family', '/family/new', '/insights/member/everyone',
];

const _texts = [
  '', '0', '1', '20', '250', '1500', '1,500', '12.5', '0.01', '99999999999', //
  '-5', '5 5', 'Chai 20', 'petrol 500', 'Ravi', 'Meera', 'Rent', 'Car loan',
  'gym 1200 yesterday', 'papa medicine 300', '₹40 milk', ' ', '🎂🎂 cake 300',
  'A name that is far longer than anybody would ever type into such a field',
];

/// Nothing but itself is left after these.
final _never = RegExp(
  r'erase|start fresh|delete everything|open a backup|restore|try again',
  caseSensitive: false,
);

/// What was found, to read afterwards.
final class Findings {
  final faults = <String, List<String>>{};
  final dead = <String, int>{};
  final alive = <String>{};
  final seen = <String, int>{};
  var steps = 0;
  var undone = 0;

  void add(String fault, String where) => (faults[fault] ??= []).add(where);
}

void robot(int from, int to) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadFonts);
  final findings = Findings();
  for (var seed = from; seed < to; seed++) {
    testWidgets('robot $seed', (tester) async {
      await _Robot(tester, seed, findings).run();
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
  tearDownAll(() {
    Directory('build/robot').createSync(recursive: true);
    File('build/robot/$from.json').writeAsStringSync(
      const JsonEncoder.withIndent(' ').convert({
        'steps': findings.steps,
        'undone': findings.undone,
        'faults': findings.faults,
        'seen': findings.seen,
        'dead': {
          for (final MapEntry(:key, :value) in findings.dead.entries)
            if (!findings.alive.contains(key)) key: value,
        },
      }),
    );
  });
}

class _Robot {
  _Robot(this.tester, this.seed, this.findings) : dice = Random(seed);

  final WidgetTester tester;
  final int seed;
  final Findings findings;
  final Random dice;
  final trail = <String>[];
  late final AppDatabase db;
  late final ledger = LedgerStore(db);
  var today = testToday;

  T pick<T>(List<T> all) => all[dice.nextInt(all.length)];

  final errors = <String>[];

  Future<void> run() async {
    final usual = FlutterError.onError;
    FlutterError.onError = (details) {
      final lines = '${details.stack}'.split('\n');
      final own = lines
          .where(
            (l) => l.contains('package:spendlight/') && !l.contains('robot'),
          )
          .take(3)
          .map((l) => l.replaceAll(RegExp(r'^#\d+\s+'), ''))
          .join(' < ');
      final all = details.toString();
      final of = RegExp(r'[\w/]+\.dart:\d+').firstMatch(all)?.group(0) ?? '';
      errors.add('${_short(details.exception)} [$own] $of');
    };
    SavesOnce.onFailed = (error, stack) {
      final own = '$stack'
          .split('\n')
          .where((l) => l.contains('package:spendlight/'))
          .take(4)
          .map((l) => l.replaceAll(RegExp(r'^#\d+\s+'), ''))
          .join(' < ');
      findings.add(
        'NOT SAVED ${error.runtimeType} ${_short(error)} [$own]',
        _where(),
      );
    };
    try {
      await _live();
    } finally {
      SavesOnce.onFailed = null;
      FlutterError.onError = usual;
    }
  }

  Future<void> _live() async {
    final home = Household();
    db = home.db;
    await tester.runAsync(() async {
      if (seed % 5 == 4) {
        await home.live();
      } else {
        await home.addGoalsAndEverything(hasGoals: seed % 5 != 3);
      }
      final settings = SettingsStore(db);
      await settings.setLinkSharing(const LinkSharing());
      // Every third user has no family.
      if (seed % 3 != 0) {
        final members = MemberStore(db);
        final ids = [
          for (final name in ['Meera', 'Papa', 'A name that is rather long'])
            await members.add(name),
        ];
        for (final (at, bill)
            in (await db.select(db.fixedSeries).get()).indexed) {
          if (at.isOdd) await ledger.setBillMember(bill.id, ids[at % 3]);
        }
        for (final (at, note) in ['Papa tablets', 'Toys'].indexed) {
          await ledger.addEntry(
            amount: 45000,
            day: testToday,
            calendar: await settings.calendar(),
            categoryId: 'builtin-health',
            note: note,
            memberId: ids[at],
          );
        }
      }
      if (seed % 4 == 3) await settings.setHideAmounts(true);
      if (seed % 3 == 1) {
        await settings.changeQuickEntry((q) => q.change(hasKeys: true));
      }
      if (seed % 7 == 5) {
        await settings.changeQuickEntry((q) => q.change(hasSaveButton: false));
      }
      if (seed % 6 == 2) {
        await ledger.changeStartDay(
          pick(const [StartDay(25), StartDay(10), StartDay.last]),
          calendar: await settings.calendar(),
          today: testToday,
        );
      }
      if (seed % 13 == 7) {
        await settings.setCurrency(pick(['JPY', 'USD', 'KWD']));
      }
      if (seed % 11 == 6) {
        await settings.changeTabs((_) => const TabLayout([AppTab.activity]));
      }
    });
    final scale = pick([1.0, 1.0, 1.0, 1.3, 2.0]);
    final size = pick([
      const Size(1080, 2400), const Size(1080, 2400), const Size(840, 1680), //
      const Size(2100, 3360), const Size(2400, 1080),
    ]);
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: scale,
      size: size,
      brightness: pick(Brightness.values),
      eventCounter: FakeEventCounter(),
      homeWidget: FakeHomeWidget(),
      quick: FakeQuickAdd(),
      reminders: FakeReminders(),
      live: FakeLiveSpending(),
      startsMonths: seed.isEven,
      language: FakeLanguage(
        pick(const [
          null,
          null,
          'hi',
          'ta',
          'te',
          'ml',
          'bn',
          'gu',
          'kn',
          'mr',
          'pa',
        ]),
      ),
      clock: () => DateTime(today.year, today.month, today.day, 9, 10),
    );
    trail.add('scale $scale size $size');
    _collect();
    for (var i = 0; i < _steps; i++) {
      findings.steps++;
      if (i % 25 == 24) {
        _go(pick(_pages));
        await _settle();
        if (!_collect()) return;
      }
      if (!await _step()) return;
    }
    await _checkMonths('the end');
    await _checkBackup();
  }

  /// Below the router, whatever is open.
  BuildContext get _context => tester.element(find.byType(Navigator).first);

  void _go(String page) {
    trail.add('GO $page');
    try {
      final router = GoRouter.of(_context);
      router.push(page).ignore();
    } on Object catch (error) {
      findings.add('cannot open $page: ${_short(error)}', _where());
    }
  }

  String get _page {
    try {
      return GoRouter.of(_context)
          .routerDelegate
          .currentConfiguration
          .last
          .matchedLocation
          .replaceAll(RegExp(r'[0-9a-f-]{20,}'), ':id');
    } on Object {
      return '?';
    }
  }

  Future<void> _settle() async {
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 8),
      );
    } on FlutterError {
      // Something moves for as long as it is shown.
      await tester.pump(const Duration(seconds: 1));
    }
  }

  String _where() =>
      'seed $seed at $_page: ${trail.skip(max(0, trail.length - 9)).join(' > ')}';

  static String _short(Object error) => '$error'
      .split('\n')
      .where((line) => line.trim().isNotEmpty)
      .take(2)
      .join(' ')
      .replaceAll(RegExp(r'[0-9a-f]{8}-[0-9a-f-]{20,}'), ':id')
      .replaceAll(RegExp(r'#[0-9a-f]{5}'), '')
      .replaceAll(RegExp(r'\d+(\.\d+)? pixels'), 'N pixels');

  /// False when the run cannot go on.
  bool _collect() {
    final error = tester.takeException();
    if (error != null) errors.add(_short(error as Object));
    var isFine = true;
    for (final error in errors.toSet()) {
      findings.add(error, _where());
      // What overflows does not stop anybody.
      if (!error.contains('overflowed')) isFine = false;
    }
    errors.clear();
    return isFine;
  }

  List<Element> _tappable() => find
      .byWidgetPredicate(
        (w) =>
            w is InkResponse && (w.onTap != null || w.onTapDown != null) ||
            w is GestureDetector && w.onTap != null,
      )
      .hitTestable()
      .evaluate()
      .toList();

  String _labelOf(Element element) {
    final words = <String>[];
    void look(Element e) {
      switch (e.widget) {
        case Text(:final data, :final textSpan):
          words.add(data ?? textSpan?.toPlainText() ?? '');
        case Tooltip(:final message?):
          words.add(message);
        default:
      }
      e.visitChildren(look);
    }

    look(element);
    if (words.isEmpty) {
      element.visitAncestorElements((e) {
        if (e.widget case Tooltip(:final message?)) {
          words.add(message);
          return false;
        }
        return e.widget is! Scaffold;
      });
    }
    final all = words.join(' ').replaceAll(RegExp(r'\s+'), ' ');
    return all.length > 50 ? all.substring(0, 50) : all;
  }

  String _screen() => [
    for (final e in find.byType(RichText).hitTestable().evaluate())
      (e.widget as RichText).text.toPlainText(),
  ].join('|');

  Future<bool> _step() async {
    if (dice.nextInt(40) == 0) {
      today = today.addDays(pick([1, 1, 3, 10, 20, 31]));
      trail.add('DAY $today');
      final container = ProviderScope.containerOf(_context);
      (container.read(todayProvider.notifier) as FixedToday).day = today;
      await _settle();
      if (!_collect()) return false;
    }
    final before = await _dump();
    final word = lookupTexts(Localizations.localeOf(_context)).undo;
    final hadUndo = find.text(word).evaluate().isNotEmpty;
    final what = dice.nextInt(100);
    final fields = find.byType(EditableText).hitTestable().evaluate().toList();
    final pages = find.byType(Scaffold).evaluate();
    final canGoBack = pages.isNotEmpty && Navigator.canPop(pages.last);
    if (what < 8 && canGoBack) {
      trail.add('BACK');
      await tester.binding.handlePopRoute();
    } else if (what < 18) {
      final lists = find.byType(Scrollable).hitTestable().evaluate().toList();
      if (lists.isNotEmpty) {
        trail.add('SCROLL');
        await tester.dragFrom(
          tester.getCenter(find.byWidget(pick(lists).widget).first),
          Offset(0, pick([-500, -300, -200, 300])),
        );
      }
    } else if (what < 38 && fields.isNotEmpty) {
      final field = pick(fields);
      final text = pick(_texts);
      trail.add('TYPE "$text"');
      try {
        await tester.enterText(find.byWidget(field.widget).first, text);
        if (dice.nextInt(4) == 0) {
          await tester.testTextInput.receiveAction(TextInputAction.done);
        }
      } on Object {
        // Gone meanwhile.
      }
    } else {
      final all = _tappable();
      if (all.isEmpty) return true;
      // What was never tapped before comes first.
      final labels = {for (final e in all) e: '$_page ${_labelOf(e)}'};
      final fresh = [
        for (final e in all)
          if (!findings.seen.containsKey(labels[e])) e,
      ];
      final chosen = pick(fresh.isEmpty || dice.nextInt(4) == 0 ? all : fresh);
      final label = labels[chosen]!;
      if (_never.hasMatch(label)) return true;
      findings.seen[label] = (findings.seen[label] ?? 0) + 1;
      trail.add('TAP $label');
      final screen = _screen();
      final box = chosen.renderObject! as RenderBox;
      await tester.tapAt(box.localToGlobal(box.size.center(Offset.zero)));
      await _settle();
      if (_screen() != screen) {
        findings.alive.add(label);
      } else {
        findings.dead[label] = (findings.dead[label] ?? 0) + 1;
      }
    }
    await _settle();
    if (!_collect()) return false;
    // Whatever offers Undo has to put everything back.
    final undo = find.text(word).hitTestable();
    if (!hadUndo && undo.evaluate().isNotEmpty) {
      final after = await _dump();
      // It can also belong to something from before, on a page that was closed.
      if (dice.nextBool() && _difference(before, after).isNotEmpty) {
        await tester.tap(undo.last, warnIfMissed: false);
        await _settle();
        if (!_collect()) return false;
        findings.undone++;
        final again = await _dump();
        final left = _difference(before, again);
        if (left.isNotEmpty) {
          findings.add(
            'Undo leaves something: ${trail.last}',
            '$left ${_where()}',
          );
        }
        trail.add('UNDO');
      }
    }
    if (dice.nextInt(12) == 0) await _checkMonths('a step');
    return true;
  }

  static const _notKept = {
    'done_at',
    'rank',
    'created_at',
    'updated_at',
    'deleted_at',
    'recorded_at',
    'version', //
  };

  /// Every row that is not deleted, without when it was written.
  Future<Map<String, String>> _dump() async {
    final all = <String, String>{};
    await tester.runAsync(() async {
      for (final table in db.allTables) {
        final name = table.actualTableName;
        if (name == 'settings') continue;
        for (final row in await db.customSelect('SELECT * FROM $name').get()) {
          if (row.data['deleted_at'] != null) continue;
          final data = {
            for (final MapEntry(:key, :value) in row.data.entries)
              if (!_notKept.contains(key) && value != null) key: value,
          };
          final id = data['id'] ?? '${data['from_month']} ${data['subject']}';
          all['$name $id'] = '$data';
        }
      }
    });
    return all;
  }

  static List<String> _difference(
    Map<String, String> before,
    Map<String, String> after,
  ) => [
    for (final key in {...before.keys, ...after.keys})
      if (before[key] != after[key])
        // A month that was looked at is there from then on, without anything in it.
        if (!(key.startsWith('budget_months') && before[key] == null))
          '$key: ${before[key]} -> ${after[key]}',
  ];

  /// A backup that is opened on a new phone has everything, and the same sums.
  Future<void> _checkBackup() async {
    await tester.runAsync(() async {
      final other = AppDatabase(NativeDatabase.memory());
      try {
        final all = await BackupStore(db).read();
        await BackupStore(other).replaceWith(Snapshot.fromBytes(all.toBytes()));
        final again = await BackupStore(other).read();
        for (final MapEntry(:key, :value) in all.tables.entries) {
          if ('$value' != '${again.tables[key]}') {
            findings.add('a backup loses something of $key', _where());
          }
        }
        final calendar = await SettingsStore(db).calendar();
        final period = calendar.containing(today);
        final left = (await ledger.month(period, calendar)).summary(today).left;
        final there = (await LedgerStore(
          other,
        ).month(period, calendar)).summary(today).left;
        if (left != there) {
          findings.add('a backup has another sum', '$left, $there ${_where()}');
        }
      } on Object catch (error) {
        findings.add('a backup fails: ${_short(error)}', _where());
      } finally {
        await other.close();
      }
    });
  }

  /// What is left, added up a second time from the plain rows.
  Future<void> _checkMonths(String when) async {
    await tester.runAsync(() async {
      final calendar = await SettingsStore(db).calendar();
      final months = await db
          .customSelect('SELECT * FROM budget_months WHERE deleted_at IS NULL')
          .get();
      Future<int> sum(String sql, String id) async =>
          (await db.customSelect(sql.replaceAll('?', "'$id'")).getSingle())
              .read<int?>('n') ??
          0;
      for (final month in months) {
        final id = month.read<String>('id');
        final period = calendar.containing(
          Day.parse(month.read<String>('start_day')),
        );
        if (period.id != id) continue;
        final checks = await sum(
          'SELECT COUNT(*) AS n FROM balance_checks WHERE month_id = ? AND deleted_at IS NULL',
          id,
        );
        if (checks > 0) continue;
        final salary =
            month.read<int?>('salary_override') ??
            await sum(
              'SELECT amount AS n FROM (SELECT amount, 1 AS o FROM salary_rates '
              'WHERE from_month <= ? AND deleted_at IS NULL ORDER BY from_month DESC LIMIT 1) '
              'UNION ALL SELECT 0 LIMIT 1',
              id,
            );
        final isLate = month.read<String>('salary_state') == 'late';
        final expected =
            (isLate ? 0 : salary) +
            month.read<int>('carry_in') +
            await sum(
              "SELECT SUM(CASE kind WHEN 'income' THEN amount WHEN 'moneyBack' "
              'THEN amount - from_goal ELSE from_goal - amount END) AS n '
              'FROM entries WHERE month_id = ? AND deleted_at IS NULL',
              id,
            ) -
            await sum(
              "SELECT SUM(CASE status WHEN 'skipped' THEN 0 WHEN 'paid' THEN "
              'MAX(COALESCE(actual, planned) - from_goal, 0) ELSE '
              'MAX(planned - from_goal, 0) END) AS n FROM fixed_items '
              'WHERE month_id = ? AND occurrence > 0 AND deleted_at IS NULL',
              id,
            ) -
            await sum(
              "SELECT SUM(CASE kind WHEN 'setAside' THEN amount ELSE -amount END) "
              'AS n FROM goal_moves WHERE month_id = ? AND deleted_at IS NULL '
              "AND kind IN ('setAside', 'takeOut')",
              id,
            ) -
            await sum(
              "SELECT SUM(CASE WHEN kind IN ('lent', 'paidBack') THEN amount ELSE "
              '-amount END) AS n FROM debt_moves WHERE month_id = ? '
              'AND counts_in_month AND deleted_at IS NULL',
              id,
            );
        final left = (await ledger.month(period, calendar)).summary(today).left;
        if (left != expected) {
          findings.add(
            'what is left is not the sum of the rows',
            '$id: app $left, rows $expected. ${_where()}',
          );
        }
      }
    });
  }
}

extension on Household {
  Future<void> addGoalsAndEverything({required bool hasGoals}) async {
    await liveWithEverything();
    if (hasGoals) await addGoals();
  }
}
