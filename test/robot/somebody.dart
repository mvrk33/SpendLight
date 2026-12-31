/// Somebody who does not know the app: only taps what can be seen, only types
/// where the cursor is, and keeps a cash book of their own to compare with.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/field_label.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../app/pump_app.dart';

final class Somebody {
  Somebody(
    this.tester, {
    this.folder = 'family',
    this.draws = false,
    this.startsMonths = false,
  });

  final WidgetTester tester;
  final String folder;
  final bool draws;
  final bool startsMonths;
  final db = memoryDatabase();
  final notes = <String>[];
  final reminders = FakeReminders();
  final files = FakeFiles();
  final eventCounter = FakeEventCounter();
  final quick = FakeQuickAdd();
  late Day today;
  var hour = 9;
  var _pictures = 0;

  void note(String text) {
    notes.add('$today $text');
    // For whoever writes the story.
    // ignore: avoid_print
    print('$today $text');
  }

  Future<void> begin(Day day) async {
    today = day;
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: true),
      isSetUp: false,
      startsMonths: startsMonths,
      size: const Size(1032, 2214),
      reminders: reminders,
      files: files,
      eventCounter: eventCounter,
      homeWidget: FakeHomeWidget(),
      quick: quick,
      live: FakeLiveSpending(),
      clock: () => DateTime(today.year, today.month, today.day, hour, 10),
    );
    await goOn(day);
  }

  /// The app is closed meanwhile, and opened again on [day].
  Future<void> goOn(Day day, {int hour = 19}) async {
    today = day;
    this.hour = hour;
    leaveApp(tester);
    final scope = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    );
    (scope.read(todayProvider.notifier) as FixedToday).day = day;
    returnToApp(tester);
    await rest();
  }

  Future<void> rest() async {
    try {
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
    } on FlutterError {
      await tester.pump(const Duration(seconds: 1));
    }
    final problem = tester.takeException();
    if (problem != null) note('BROKEN: $problem');
  }

  /// Messages go by themselves after some seconds.
  Future<void> wait() async {
    await tester.pump(const Duration(seconds: 12));
    await rest();
  }

  Finder _named(String text) => find.byElementPredicate((element) {
    final widget = element.widget;
    return switch (widget) {
      Text(:final data, :final textSpan) =>
        (data ?? textSpan?.toPlainText()) == text,
      Tooltip(:final message) => message == text,
      Semantics(:final properties) => properties.label == text,
      _ => false,
    };
  });

  bool sees(String text) => _named(text).hitTestable().evaluate().isNotEmpty;

  bool seesPart(String text) =>
      find.textContaining(text).hitTestable().evaluate().isNotEmpty;

  /// Everything that can be read right now, from top to bottom.
  List<String> page() {
    final all = <(double, double, String)>[];
    for (final element
        in find
            .byWidgetPredicate((w) => w is Text || w is EditableText)
            .hitTestable()
            .evaluate()) {
      final text = switch (element.widget) {
        Text(:final data, :final textSpan) =>
          data ?? textSpan?.toPlainText() ?? '',
        EditableText(:final controller) => '[${controller.text}]',
        _ => '',
      };
      if (text.isEmpty) continue;
      final at = (element.renderObject! as RenderBox).localToGlobal(
        Offset.zero,
      );
      all.add(((at.dy / 12).roundToDouble(), at.dx, text));
    }
    all.sort(
      (a, b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2),
    );
    return [for (final one in all) one.$3];
  }

  /// The large amount at the top of Home, in whole rupees.
  int? left() {
    final all = page();
    final at = all.indexOf('Left to spend');
    if (at >= 0) {
      // A minus of any kind.
      final sign = all[at + 1].startsWith(RegExp('[-\u2212\u200E]')) ? -1 : 1;
      final digits = all[at + 1]
          .split('.')
          .first
          .replaceAll(RegExp(r'[^0-9]'), '');
      return sign * int.parse(digits);
    }
    return null;
  }

  /// Compares it with the cash book.
  void compare(int expected) {
    if (left() != expected) {
      note('WRONG: my book says $expected, the app ${left()}');
      look('when wrong');
    }
  }

  void look([String why = '']) => note('SEES $why: ${page().join(' | ')}');

  /// Looks for [text] by scrolling, like a person. False when it is nowhere.
  Future<bool> reachText(String text) async {
    if (sees(text)) return true;
    for (final step in [-320.0, 320.0]) {
      for (var i = 0; i < 25; i++) {
        final lists = find.byType(Scrollable).hitTestable();
        if (lists.evaluate().isEmpty) return false;
        // The largest one, which is the page itself.
        final list = lists.evaluate().reduce(
          (a, b) =>
              a.size!.height * a.size!.width >= b.size!.height * b.size!.width
              ? a
              : b,
        );
        await tester.dragFrom(
          tester.getCenter(find.byElementPredicate((e) => e == list)),
          Offset(0, step),
        );
        await rest();
        if (sees(text)) return true;
      }
    }
    return false;
  }

  /// The label inside a field takes no taps itself, but the field around it does.
  Offset? _inField(String text) {
    final all = find
        .text(text)
        .evaluate()
        .where(
          (e) =>
              e.findAncestorWidgetOfExactType<InputDecorator>() != null &&
              (ModalRoute.of(e)?.isCurrent ?? true),
        );
    for (final element in all) {
      final box = element.renderObject! as RenderBox;
      final at = box.localToGlobal(box.size.center(Offset.zero));
      if (at.dy > 70 && at.dy < 690) return at;
    }
    return null;
  }

  Future<bool> tap(String text, {bool last = false}) async {
    if (!sees(text)) {
      if (_inField(text) case final at?) {
        await tester.tapAt(at);
        await rest();
        return true;
      }
    }
    if (!await reachText(text)) {
      note('STUCK: cannot find "$text"');
      look('when stuck');
      return false;
    }
    final all = _named(text).hitTestable();
    await tester.tap(last ? all.last : all.first);
    await rest();
    return true;
  }

  /// Taps the first text that begins with [text].
  Future<bool> tapPart(String text) async {
    final all = find.textContaining(text).hitTestable();
    for (var i = 0; i < 12 && all.evaluate().isEmpty; i++) {
      await tester.dragFrom(const Offset(196, 480), const Offset(0, -320));
      await rest();
    }
    if (all.evaluate().isEmpty) {
      note('STUCK: cannot find something with "$text"');
      look('when stuck');
      return false;
    }
    await tester.tap(all.first);
    await rest();
    return true;
  }

  /// Goes to whatever has the cursor. The rest of the text is replaced.
  Future<void> type(String text) async {
    final focused = find.byWidgetPredicate(
      (w) => w is EditableText && w.focusNode.hasFocus,
    );
    if (focused.evaluate().isEmpty) {
      note('STUCK: no cursor for "$text"');
      return;
    }
    tester.testTextInput.enterText(text);
    await rest();
  }

  /// Taps the field with this [label] and types.
  Future<void> fill(String label, String text) async {
    final field = find.byElementPredicate((element) {
      if (element.widget case TextField(:final decoration?)) {
        return decoration.labelText == label ||
            decoration.hintText == label ||
            switch (decoration.label) {
              Text(:final data) => data == label,
              FieldLabel(:final text) => text == label,
              _ => false,
            };
      }
      return false;
    }).hitTestable();
    for (var i = 0; i < 8 && field.evaluate().isEmpty; i++) {
      await tester.dragFrom(const Offset(196, 500), const Offset(0, -160));
      await rest();
    }
    if (field.evaluate().isEmpty) {
      note('STUCK: no field "$label"');
      look('when stuck');
      return;
    }
    await tester.tap(field.first);
    await rest();
    await type(text);
  }

  Future<void> keys(String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(_named(key).hitTestable().last);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await rest();
  }

  Future<void> back() async {
    await tester.binding.handlePopRoute();
    await rest();
  }

  /// Until the bar at the bottom is there again.
  Future<void> home() async {
    final bar = find.byType(NavBar).hitTestable();
    for (var i = 0; i < 6 && bar.evaluate().isEmpty; i++) {
      await back();
    }
    await tester.tap(
      find.descendant(of: find.byType(NavBar), matching: find.text('Home')),
    );
    await rest();
    for (var i = 0; i < 10; i++) {
      await tester.dragFrom(const Offset(196, 400), const Offset(0, 320));
    }
    await rest();
  }

  Future<void> shoot(String name) async {
    if (!draws) return;
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await rest();
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final number = '${++_pictures}'.padLeft(3, '0');
    await tester.runAsync(() async {
      final image = await layer.toImage(view.paintBounds, pixelRatio: 0.6);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/$folder/$number-$name.png');
      await file.create(recursive: true);
      await file.writeAsBytes(png!.buffer.asUint8List());
    });
  }
}
