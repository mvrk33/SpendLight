/// What the previews are drawn with: a phone that needs no phone.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/steady_clock.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/data/updates/installer.dart';
import 'package:spendlight/data/updates/update_download.dart';
import 'package:spendlight/data/updates/update_feed.dart';
import 'package:spendlight/domain/look.dart' show LookMode;
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/text_styles.dart';

import '../../test/app/pump_app.dart';
import '../../test/data/memory_key_vault.dart';

const _isForReadme = bool.fromEnvironment('README');

/// Tests set this many real pixels for each of the design.
const _density = 2.625;

/// The phones that the screens are drawn on.
enum Look {
  dark(Brightness.dark),
  light(Brightness.light),
  large(Brightness.light, textScale: 2),
  small(Brightness.dark, size: Size(320, 640), hasButtons: true),
  smallLarge(Brightness.dark, size: Size(320, 640), textScale: 2),

  /// Without any light in the page, which a setting does.
  black(Brightness.dark);

  const Look(
    this.brightness, {
    this.size = const Size(390, 844),
    this.textScale = 1,
    this.hasButtons = false,
  });

  final Brightness brightness;
  final Size size;
  final double textScale;

  /// Instead of the thin line at the bottom, which takes less room.
  final bool hasButtons;

  /// What the pictures of the README are drawn in.
  static const usual = [dark, light];
}

Future<void> loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final folder = '$root/bin/cache/artifacts/material_fonts';
  for (final (family, files) in [
    for (final name in [fontName, 'PoppinsDevanagari'])
      (
        name,
        [
          for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
            'assets/fonts/$name-$weight.ttf',
        ],
      ),
    for (final font in {for (final script in Script.values) ...script.fonts})
      if (font != 'PoppinsDevanagari') (font, ['assets/fonts/$font.ttf']),
    // For letters that the font of the app does not have.
    (
      'Roboto',
      [
        for (final weight in ['Regular', 'Medium', 'Bold'])
          '$folder/Roboto-$weight.ttf',
      ],
    ),
    ('MaterialIcons', ['$folder/MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(File(file).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

/// Draws one part of the app in each of [looks], with a phone of its own.
void scene(
  String name,
  Future<void> Function(Stage stage) draw, {
  List<Look> looks = Look.values,
}) {
  for (final look in looks) {
    testWidgets('$name in ${look.name}', (tester) async {
      // Tests draw every shadow as a hard shape otherwise.
      debugDisableShadows = false;
      final folder = Directory.systemTemp.createTempSync('spendlight_preview');
      final stage = Stage._(tester, look, name, folder);
      try {
        await draw(stage);
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDisableShadows = true;
        folder.deleteSync(recursive: true);
      }
    });
  }
}

class Stage {
  Stage._(this.tester, this.look, this._scene, this.folder);

  final WidgetTester tester;
  final Look look;
  final String _scene;

  /// Holds what a restore can be undone with, and a downloaded update.
  final Directory folder;

  final files = FakeFiles();
  final device = FakeDevice();
  final homeWidget = FakeHomeWidget();
  final eventCounter = FakeEventCounter();
  final live = FakeLiveSpending();
  final quick = FakeQuickAdd();
  final language = FakeLanguage();
  var vault = MemoryKeyVault();
  var _count = 0;

  Future<void> open(
    AppDatabase db, {
    bool isSetUp = true,
    CloudConfig? cloud,
    SteadyClock? steadyClock,
    UpdateInstaller? installer,
    UpdateFeed? updateFeed,
    UpdateDownload? updateDownload,
  }) async {
    if (look == Look.black) {
      await SettingsStore(
        db,
      ).changeLook((look) => look.change(mode: LookMode.dark, trueBlack: true));
    }
    await show(
      DatabaseOpened(db, isNew: !isSetUp),
      isSetUp: isSetUp,
      cloud: cloud,
      steadyClock: steadyClock,
      installer: installer,
      updateFeed: updateFeed,
      updateDownload: updateDownload,
    );
  }

  Future<void> show(
    OpenResult result, {
    bool isSetUp = true,
    CloudConfig? cloud,
    SteadyClock? steadyClock,
    UpdateInstaller? installer,
    UpdateFeed? updateFeed,
    UpdateDownload? updateDownload,
  }) async {
    await tester.pumpWidget(const SizedBox());
    _makeRoom(keyboard: 0);
    await pumpApp(
      tester,
      result,
      brightness: look.brightness,
      textScale: look.textScale,
      size: look.size * _density,
      isSetUp: isSetUp,
      vault: vault,
      language: language,
      device: device,
      files: files,
      homeWidget: homeWidget,
      eventCounter: eventCounter,
      live: live,
      quick: quick,
      safetyFolder: folder,
      cloud: cloud,
      steadyClock: steadyClock,
      installer: installer,
      updateFeed: updateFeed,
      updateDownload: updateDownload,
      clock: () => DateTime(2027, 4, 12, 9, 41),
    );
    await rest();
  }

  /// Something that runs apart from the app, over a home screen.
  Future<void> showSheet(Widget sheet) async {
    await tester.pumpWidget(const SizedBox());
    _makeRoom(keyboard: 0);
    tester.platformDispatcher
      ..textScaleFactorTestValue = look.textScale
      ..platformBrightnessTestValue = look.brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    tester.view
      ..physicalSize = look.size * _density
      ..devicePixelRatio = _density;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ColoredBox(color: const Color(0xFF52707F), child: sheet),
    );
    await rest();
  }

  double get _bottom => look.hasButtons ? 48 : 20;

  void _makeRoom({required double keyboard}) {
    final top = 36 * _density;
    tester.view
      ..viewPadding = FakeViewPadding(top: top, bottom: _bottom * _density)
      ..padding = FakeViewPadding(
        top: top,
        bottom: keyboard > 0 ? 0 : _bottom * _density,
      )
      ..viewInsets = FakeViewPadding(bottom: keyboard * _density);
  }

  /// Longer than any wait before a suggestion comes or can be tapped.
  Future<void> rest() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 310));
    }
    await tester.pumpAndSettle();
  }

  // Finding the way

  /// The first page may be covered by the one for an expense.
  GoRouter get _router => GoRouter.of(
    tester.element(find.byType(Scaffold, skipOffstage: false).first),
  );

  Future<void> go(String path, {Object? extra}) async {
    unawaited(_router.push(path, extra: extra));
    await rest();
  }

  Future<void> back() async {
    _router.pop();
    await rest();
  }

  /// Goes to the page of [text], or presses its button.
  Future<void> tap(String text) => reachAndTap(tester, find.text(text));

  Future<void> tapPart(String text) =>
      reachAndTap(tester, find.textContaining(text));

  /// Whether a button with only an icon is in sight.
  bool hasIcon(String tooltip) =>
      find.byTooltip(tooltip).hitTestable().evaluate().isNotEmpty;

  Future<void> tapIcon(String tooltip) async {
    await _reach(find.byTooltip(tooltip));
    await tester.tap(find.byTooltip(tooltip).hitTestable().last);
    await rest();
  }

  /// Presses a button whose work happens elsewhere, and waits for [until].
  Future<void> start(String text, {required String until}) async {
    await _reach(find.text(text));
    await tester.tap(find.text(text).hitTestable().last);
    await tester.pump();
    await settleForReal(
      tester,
      () => find.textContaining(until).evaluate().isNotEmpty,
    );
  }

  /// Scrolls until [target] can be pressed, if it cannot be yet.
  Future<void> _reach(Finder target) async {
    if (target.hitTestable().evaluate().isNotEmpty) return;
    await tester.ensureVisible(target.last);
    await rest();
  }

  /// Writes in one of the fields that are in sight, in the one that has the
  /// keyboard already, or in one that has to be scrolled to.
  Future<void> write(String text, {int? field}) async {
    final focused = find.byWidgetPredicate(
      (widget) => widget is EditableText && widget.focusNode.hasFocus,
    );
    var target = focused;
    if (field != null || focused.evaluate().isEmpty) {
      final index = field ?? 0;
      final inSight = find.byType(EditableText).hitTestable();
      // Not of the page behind a sheet.
      final onPage = find.byElementPredicate(
        (element) =>
            element.widget is EditableText &&
            (ModalRoute.of(element)?.isCurrent ?? true),
      );
      for (var i = 0; i < 12 && onPage.evaluate().length <= index; i++) {
        await scroll(240);
      }
      target = inSight.evaluate().length > index && field == null
          ? inSight.at(index)
          : onPage.at(index);
      await _reach(target);
    }
    await tester.enterText(target, text);
    await rest();
  }

  Future<void> closeKeyboard() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await rest();
  }

  Future<void> typeAmount(String keys) async {
    for (final key in keys.split('')) {
      final button = find.descendant(
        of: find.byType(Keypad),
        matching: find.text(key),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }
    await rest();
  }

  /// Whether there was something to scroll.
  Future<bool> scroll(double by) async {
    final page = find.byType(Scrollable).hitTestable();
    for (final element in page.evaluate().toList().reversed) {
      final state = (element as StatefulElement).state as ScrollableState;
      if (axisDirectionToAxis(state.axisDirection) != Axis.vertical ||
          state.position.maxScrollExtent <= 0) {
        continue;
      }
      state.position.jumpTo(
        (state.position.pixels + by).clamp(0, state.position.maxScrollExtent),
      );
      await rest();
      return true;
    }
    return false;
  }

  /// Down a long list, whose rows are only made when they come into sight.
  Future<void> scrollTo(String text) async {
    for (var i = 0; i < 60 && find.text(text).evaluate().isEmpty; i++) {
      await scroll(250);
    }
  }

  /// Down to the last line.
  Future<void> scrollToEnd() async {
    for (var i = 0; i < 6; i++) {
      await scroll(4000);
    }
  }

  /// Draws the end of a page as well, if it is longer than the screen.
  Future<void> shootEnd(String name) async {
    if (!await scroll(1)) return;
    await scrollToEnd();
    await shoot(name);
  }

  /// An offer to undo would cover part of the page.
  Future<void> clearMessages() async {
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .clearSnackBars();
    await tester.pumpAndSettle();
  }

  // Drawing

  /// Draws what is on the screen now to `build/previews`, and with [readme] to
  /// the pictures of the README when those are asked for. While something on the
  /// page never stops moving, [isStill] is false.
  Future<void> shoot(String name, {String? readme, bool isStill = true}) async {
    final keyboard = tester.testTextInput.isVisible
        ? look.size.height * 0.36
        : 0.0;
    _makeRoom(keyboard: keyboard);
    if (isStill) {
      // The pictures are files, which only arrive in real time.
      await tester.runAsync(() async {
        for (final element in find.byType(Image).evaluate()) {
          await precacheImage((element.widget as Image).image, element);
        }
      });
      await tester.pumpAndSettle();
    } else {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    final problem = tester.takeException();
    if (problem != null) fail('$_scene, $name: $problem');

    // The whole screen, including sheets above the page.
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    const sharpness = 2.0;
    _count++;
    final number = '$_count'.padLeft(2, '0');
    await tester.runAsync(() async {
      final screen = await layer.toImage(
        view.paintBounds,
        pixelRatio: sharpness / _density,
      );
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawImage(screen, Offset.zero, Paint())
        ..scale(sharpness);
      _drawPhone(canvas, keyboard);
      final whole = await recorder.endRecording().toImage(
        screen.width,
        screen.height,
      );
      final png = await whole.toByteData(format: ui.ImageByteFormat.png);
      for (final path in [
        'build/previews/$_scene/$number-$name-${look.name}.png',
        if (_isForReadme && readme != null && Look.usual.contains(look))
          'docs/images/screens/$readme-${look.name}.png',
      ]) {
        final file = File(path);
        await file.create(recursive: true);
        await file.writeAsBytes(png!.buffer.asUint8List());
      }
    });
    if (keyboard > 0) {
      _makeRoom(keyboard: 0);
      await tester.pumpAndSettle();
    }
  }

  /// What the phone itself shows: the time, its battery, a keyboard, and the
  /// way home. Without them it is easy to miss that something is too close.
  void _drawPhone(Canvas canvas, double keyboard) {
    final Size(:width, :height) = look.size;
    final white = Paint()
      ..color = look.brightness == Brightness.dark
          ? const Color(0xF2FFFFFF)
          : const Color(0xFF15171C);
    final time = TextPainter(
      text: TextSpan(
        text: '9:41',
        style: TextStyle(
          fontFamily: fontName,
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: white.color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    time.paint(canvas, Offset(24, 20 - time.height / 2));
    final battery = Rect.fromLTWH(width - 46, 14.5, 21, 11);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(battery, const Radius.circular(3.5)),
        Paint()
          ..color = const Color(0x99FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(battery.left + 2, battery.top + 2, 13, 7),
          const Radius.circular(2),
        ),
        white,
      );
    for (var bar = 0; bar < 4; bar++) {
      final size = 4.0 + bar * 2.2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(width - 72 + bar * 4.8, 25.5 - size, 3, size),
          const Radius.circular(1),
        ),
        white,
      );
    }

    final isDark = look.brightness == Brightness.dark;
    if (keyboard > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, height - keyboard, width, keyboard),
        Paint()
          ..color = isDark ? const Color(0xFF2B2E36) : const Color(0xFFD5D9E1),
      );
      final keys = Paint()
        ..color = isDark ? const Color(0xFF454953) : const Color(0xFFFFFFFF);
      final step = (keyboard - _bottom - 12) / 4;
      for (var row = 0; row < 4; row++) {
        final count = [10, 9, 7, 3][row];
        final room = width - 12 - (row == 1 ? width / 11 : 0);
        for (var key = 0; key < count; key++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                (width - room) / 2 + key * room / count + 2.5,
                height - keyboard + 9 + row * step,
                room / count - 5,
                step - 8,
              ),
              const Radius.circular(6),
            ),
            keys,
          );
        }
      }
    }
    if (look.hasButtons) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(width / 2, height - 9),
          width: 112,
          height: 4,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xB38A93A8),
    );
  }
}
