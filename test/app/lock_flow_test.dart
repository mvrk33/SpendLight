import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/security/steady_clock.dart';
import 'package:spendlight/data/security/device_auth.dart';
import 'package:spendlight/data/security/key_vault.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/features/lock/check_pin.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/plan/goal_sheet.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/lock.dart';
import 'package:spendlight/ui/lamp_page.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/pin_pad.dart';
import 'package:spendlight/ui/theme.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

/// Answers when the test says so, as a person does.
class _LateDevice extends FakeDevice {
  var now = Completer<DeviceAuthResult>();

  @override
  Future<DeviceAuthResult> ask(
    String reason, {
    required bool biometricOnly,
    required DeviceAuthWords words,
    bool staysOnLeaving = true,
  }) {
    super.ask(reason, biometricOnly: biometricOnly, words: words);
    return now.future;
  }
}

/// Shows one prompt at a time, as phones do.
class _OnePrompt extends FakeDevice {
  Completer<DeviceAuthResult>? open;
  var _staysOnLeaving = true;

  @override
  Future<DeviceAuthResult> ask(
    String reason, {
    required bool biometricOnly,
    required DeviceAuthWords words,
    bool staysOnLeaving = true,
  }) async {
    if (open != null) return DeviceAuthResult.busy;
    asked.add(biometricOnly);
    _staysOnLeaving = staysOnLeaving;
    return (open = Completer()).future;
  }

  void answerWith(DeviceAuthResult result) {
    final asking = open!;
    open = null;
    asking.complete(result);
  }

  /// The app is left. The phone may take a moment to end its prompt.
  void leave({bool isSlow = false}) {
    if (_staysOnLeaving || open == null) return;
    if (!isSlow) return answerWith(DeviceAuthResult.cancelled);
    Timer(
      const Duration(milliseconds: 700),
      () => answerWith(DeviceAuthResult.cancelled),
    );
  }
}

const pin = '135790';
final calendar = MonthCalendar(const StartDay(1));

void main() {
  late AppDatabase db;
  late MemoryKeyVault vault;
  late FakeDevice device;

  setUp(() async {
    db = memoryDatabase();
    vault = MemoryKeyVault();
    device = FakeDevice();
    await LedgerStore(db).setSalary(
      6000000,
      period: calendar.containing(testToday),
      onlyThisMonth: false,
    );
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> setLock({
    bool biometrics = false,
    Duration delay = const Duration(minutes: 1),
  }) =>
      quickLock(vault)
          .setPin(pin, LockSettings(useBiometrics: biometrics, delay: delay));

  Future<FakeOpen> open(
    WidgetTester tester, {
    double textScale = 1,
    SteadyClock? steadyClock,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    vault: vault,
    device: device,
    textScale: textScale,
    steadyClock: steadyClock,
  );

  void expectNothingShown() {
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
    expect(find.text('Home'), findsNothing);
  }

  testWidgets('a locked app shows nothing until the right PIN', (tester) async {
    await setLock();
    await open(tester);
    expectNothingShown();
    await typePin(tester, '000001');
    expect(find.textContaining('4 tries left'), findsOneWidget);
    expectNothingShown();
    await typePin(tester, pin);
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('after five wrong tries even the right PIN has to wait', (
    tester,
  ) async {
    await setLock();
    await open(tester);
    for (var i = 0; i < 5; i++) {
      await typePin(tester, '000001');
    }
    expect(find.textContaining('Too many tries. Wait 0:'), findsOneWidget);
    await typePin(tester, pin);
    expectNothingShown();

    // Restarting the app does not end the pause.
    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.textContaining('Too many tries'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a pause that is over ends when the app comes back', (
    tester,
  ) async {
    await setLock();
    var elapsed = 0;
    final lock = AppLock(
      vault,
      hasher: (pin, salt) async => utf8.encode('$pin$salt'),
      clock: () async => (elapsed: elapsed, boot: 'a'),
    );
    for (var i = 0; i < 5; i++) {
      await lock.check('000001');
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appLockProvider.overrideWithValue(lock)],
        child: MaterialApp(
          theme: themeFor(Palette.day),
          localizationsDelegates: Texts.localizationsDelegates,
          home: Scaffold(
            body: CheckPin(check: lock.check, onLight: (_) {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Too many tries'), findsOneWidget);
    leaveApp(tester);
    elapsed += 10000;
    returnToApp(tester);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Wait 0:20'), findsOneWidget);
    leaveApp(tester);
    elapsed += 21000;
    returnToApp(tester);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Too many tries'), findsNothing);
    final texts = Texts.of(tester.element(find.byType(CheckPin)));
    expect(find.text(texts.pinAgain), findsOneWidget);
  });

  testWidgets('leaving locks after the chosen time, not before', (
    tester,
  ) async {
    await setLock();
    await open(tester);
    await typePin(tester, pin);

    leaveApp(tester);
    await tester.pump(const Duration(seconds: 30));
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(findLeft('₹60,000'), findsOneWidget);

    leaveApp(tester);
    await tester.pump(const Duration(seconds: 61));
    returnToApp(tester);
    await tester.pumpAndSettle();
    expectNothingShown();
  });

  testWidgets('a half-typed expense survives locking', (tester) async {
    await setLock(delay: Duration.zero);
    await open(tester);
    await typePin(tester, pin);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, '7').last);
    await tester.tap(find.widgetWithText(InkWell, '5').last);
    await tester.pump();

    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expectNothingShown();
    expect(find.text('₹75'), findsNothing);

    await typePin(tester, pin);
    if (find.text('₹75').evaluate().isEmpty) {
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
    }
    expect(find.text('₹75'), findsOneWidget);
  });

  testWidgets('bills typed for a new month survive locking', (tester) async {
    final april = calendar.containing(testToday);
    final march = calendar.before(april);
    final store = LedgerStore(db);
    await store.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 1800000,
      categoryId: 'builtin-home',
    );
    await setLock(delay: Duration.zero);
    await open(tester);
    await typePin(tester, pin);
    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    for (final (name, amount) in [('Gym', '1000'), ('Netflix', '500')]) {
      await reachAndTap(tester, find.text('Add a bill'));
      await tester.enterText(find.byType(TextFormField).first, name);
      await tester.enterText(find.byType(TextFormField).at(1), amount);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }
    await reachAndTap(tester, find.text('Netflix'));

    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expectNothingShown();
    await typePin(tester, pin);
    expect(find.text('New in April'), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
    await tester.tap(find.text('Start April'));
    await tester.pumpAndSettle();
    final data = await store.month(april, calendar);
    expect(
      {for (final item in data.fixed) item.name: item.planned},
      {'Rent': 1800000, 'Gym': 100000},
    );
    expect(await SettingsStore(db).takeTypedBills(april.id), isEmpty);
  });

  testWidgets('a fingerprint opens it, and cancelling leaves the PIN', (
    tester,
  ) async {
    await setLock(biometrics: true);
    await open(tester);
    expect(device.asked, [true]);
    expectNothingShown();

    device.answer = DeviceAuthResult.success;
    await tester.tap(find.bySemanticsLabel('Use fingerprint or face'));
    await tester.pumpAndSettle();
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('a forgotten PIN needs the phone\'s own lock', (tester) async {
    await setLock();
    await open(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expectNothingShown();

    device.answer = DeviceAuthResult.success;
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('₹'), findsNothing);
    await typePin(tester, '1234');
    expect(find.textContaining('easy to guess'), findsOneWidget);
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(findLeft('₹60,000'), findsOneWidget);
    expect(await quickLock(vault).check('4826'), isA<PinRight>());
  });

  testWidgets('pressing Forgot twice asks once', (tester) async {
    await setLock();
    final phone = _LateDevice();
    device = phone;
    await open(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pump();
    expect(phone.asked, [false]);
    phone.now.complete(DeviceAuthResult.cancelled);
    await tester.pumpAndSettle();
    phone.now = Completer()..complete(DeviceAuthResult.cancelled);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expect(phone.asked, [false, false]);
  });

  testWidgets('without a phone lock the only other way is to erase', (
    tester,
  ) async {
    device.screenLock = false;
    await setLock();
    final app = await open(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'delete');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
    await tester.pumpAndSettle();
    expect(app.erasures, 0);

    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
    await tester.pumpAndSettle();
    expect(app.erasures, 1);
    expect(find.text('Know what is left'), findsOneWidget);
  });

  testWidgets('a lock the phone cannot read stays shut', (tester) async {
    await setLock();
    vault.failure = KeyVaultProblem.keyLost;
    await open(tester);
    expect(find.textContaining('could not read your PIN'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
  });

  testWidgets('turning the lock off asks for the PIN first', (tester) async {
    await setLock();
    await open(tester);
    await typePin(tester, pin);
    await openMore(tester);
    await reachAndTap(tester, find.text('App lock'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock'), findsNothing);
    await typePin(tester, pin);
    await tester.tap(find.text('Turn off app lock'));
    await tester.pumpAndSettle();
    expect(find.text('Set a PIN'), findsOneWidget);
    expect(await quickLock(vault).settings(), isNull);
  });

  testWidgets('what needs the owner asks for the finger first', (tester) async {
    device.answer = DeviceAuthResult.success;
    await setLock(biometrics: true);
    await open(tester);
    await openMore(tester);
    device.asked.clear();
    await reachAndTap(tester, find.text('App lock'));
    await tester.pumpAndSettle();
    expect(device.asked, [true]);
    // No PIN was typed.
    expect(find.text('Turn off app lock'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Not known by the phone: then the keys are there.
    device.answer = DeviceAuthResult.lockedOut;
    await reachAndTap(tester, find.text('App lock'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock'), findsNothing);
    await typePin(tester, pin);
    expect(find.text('Turn off app lock'), findsOneWidget);
  });

  testWidgets('whoever comes back to the lock is asked for the finger again', (
    tester,
  ) async {
    await setLock(biometrics: true);
    await open(tester);
    expect(device.asked, [true]);
    leaveApp(tester);
    await tester.pump();
    device.answer = DeviceAuthResult.success;
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(device.asked, [true, true]);
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  for (final isSlow in [false, true]) {
    testWidgets('a lock that comes behind a prompt still takes the finger, '
        '${isSlow ? 'also if the prompt ends late' : 'when it ends at once'}', (
      tester,
    ) async {
      final phone = _OnePrompt();
      device = phone;
      await setLock(biometrics: true, delay: Duration.zero);
      await open(tester);
      phone.answerWith(DeviceAuthResult.success);
      await tester.pumpAndSettle();
      await openMore(tester);
      await reachAndTap(tester, find.text('App lock'));
      await tester.pumpAndSettle();
      expect(phone.open, isNotNull);

      leaveApp(tester);
      phone.leave(isSlow: isSlow);
      await tester.pump();
      returnToApp(tester);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.byType(LockScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(phone.open, isNotNull, reason: 'Nobody asks for the finger');
      phone.answerWith(DeviceAuthResult.success);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LockScreen), findsNothing);
      // The page that was open asks again who it is, and then the way is free.
      phone.answerWith(DeviceAuthResult.success);
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(phone.open, isNull);
    });
  }

  testWidgets('after the phone\'s own page for a forgotten PIN nothing asks', (
    tester,
  ) async {
    final phone = _OnePrompt();
    device = phone;
    await setLock(biometrics: true);
    await open(tester);
    phone.answerWith(DeviceAuthResult.cancelled);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pump();
    expect(phone.asked, [true, false]);
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pump();
    phone.answerWith(DeviceAuthResult.success);
    await tester.pumpAndSettle();
    expect(find.text('Choose a 4-digit PIN'), findsOneWidget);
    expect(phone.asked, [true, false]);
  });

  testWidgets('six digits can be chosen on a phone on its side too', (
    tester,
  ) async {
    await open(tester);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavBar))).go('/settings/lock');
    await tester.pumpAndSettle();
    tester.view.physicalSize =
        const Size(800, 360) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Set a PIN'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('6-digit PIN')).bottom, lessThan(360));
  });

  testWidgets('a PIN has four digits, or six for who wants them', (
    tester,
  ) async {
    await open(tester);
    await openMore(tester);
    await reachAndTap(tester, find.text('App lock'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set a PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a 4-digit PIN'), findsOneWidget);
    await typePin(tester, '1212');
    expect(find.textContaining('easy to guess'), findsOneWidget);
    await typePin(tester, '4826');
    expect(find.text('6-digit PIN'), findsNothing);
    await typePin(tester, '4826');
    expect(find.text('Turn off app lock'), findsOneWidget);
    expect((await quickLock(vault).settings())!.digits, 4);

    // A change of the settings does not make it a PIN of six.
    await tester.tap(find.text('Immediately'));
    await tester.pumpAndSettle();
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    await typePin(tester, '4826');
    expect(find.byType(LockScreen), findsNothing);

    await tester.tap(find.text('Change PIN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6-digit PIN'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a 6-digit PIN'), findsOneWidget);
    await typePin(tester, pin);
    await typePin(tester, pin);
    expect((await quickLock(vault).settings())!.digits, 6);
  });

  testWidgets('erasing from settings also asks for the PIN', (tester) async {
    await setLock();
    final app = await open(tester);
    await typePin(tester, pin);
    await openMore(tester);
    await reachAndTap(tester, find.text('Delete everything'));
    expect(find.text('Enter your PIN to\u00a0continue'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Delete everything?'), findsNothing);
    expect(app.erasures, 0);
  });

  testWidgets('an answer that comes late closes no other page', (tester) async {
    final phone = _LateDevice()..biometrics = true;
    device = phone;
    await setLock(biometrics: true);
    await open(tester);
    // The PIN is one tap away while the phone asks.
    await tester.tap(find.text('Enter your PIN'));
    await tester.pumpAndSettle();
    await typePin(tester, pin);
    await openMore(tester);
    phone.asked.clear();
    await reachAndTap(tester, find.text('App lock'));
    await tester.pump();
    // The phone asks once by itself, however often the sign is pressed.
    await tester.tap(find.bySemanticsLabel('Use fingerprint or face'));
    await tester.tap(find.bySemanticsLabel('Use fingerprint or face'));
    await tester.pump();
    expect(phone.asked, [true]);
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 50));
    phone.now.complete(DeviceAuthResult.success);
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock'), findsNothing);
    expect(find.text('App lock'), findsOneWidget);
  });

  testWidgets('amounts are covered as soon as something is in front', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(LampRoom), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    // The whole screen, and in the very first frame.
    final cover = find.byType(LampRoom);
    expect(
      tester.getRect(cover),
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio),
    );
    final seen = tester.widget<FadeTransition>(
      find.ancestor(of: cover, matching: find.byType(FadeTransition)).first,
    );
    expect(seen.opacity.value, 1);
    expect(find.text('₹60,000').hitTestable(), findsNothing);
    expect(find.semantics.byLabel(RegExp('₹')), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(cover, findsNothing);
    expect(findLeft('₹60,000'), findsOneWidget);
  });

  testWidgets('the sign stays in its place between the cover and the lock', (
    tester,
  ) async {
    await setLock();
    await open(tester);
    final ofLock = tester.getRect(find.byType(RoomSign));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    final ofCover = tester.getRect(
      find.descendant(
        of: find.byType(LampRoom),
        matching: find.byType(RoomSign),
      ),
    );
    expect(ofCover, rectMoreOrLessEquals(ofLock, epsilon: 0.5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });

  testWidgets('each digit turns the lamp up, and a wrong PIN turns it off', (
    tester,
  ) async {
    double light() => tester.widget<RoomSign>(find.byType(RoomSign)).light;
    await setLock();
    await open(tester);
    var before = light();
    expect(before, LampSign.resting);
    for (final digit in ['1', '3', '5']) {
      await tester.tap(find.widgetWithText(InkWell, digit));
      await tester.pump();
      expect(light(), greaterThan(before));
      before = light();
    }
    for (final digit in ['1', '3', '5']) {
      await tester.tap(find.widgetWithText(InkWell, digit));
      await tester.pump();
    }
    await tester.pump();
    expect(light(), LampSign.off);
    await tester.pump(const Duration(seconds: 1));
    expect(light(), LampSign.resting);

    // It stays off as long as nobody can try.
    for (var i = 0; i < 4; i++) {
      await typePin(tester, '000001');
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Too many tries'), findsOneWidget);
    expect(light(), LampSign.off);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the room stays in front until the month is there', (
    tester,
  ) async {
    await setLock();
    await open(tester);
    for (final digit in pin.split('')) {
      await tester.tap(find.widgetWithText(InkWell, digit));
      await tester.pump();
    }
    for (var i = 0; i < 20 && find.byType(NavBar).evaluate().isEmpty; i++) {
      expect(
        find.byType(RoomSign),
        findsOneWidget,
        reason: 'nothing may flash between the lock and the month',
      );
      await tester.pump();
    }
    expect(find.byType(LampRoom), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(LampRoom), findsNothing);
    expect(find.text('₹60,000'), findsWidgets);
  });

  testWidgets('all keys are in sight on a small phone', (tester) async {
    await setLock(biometrics: true);
    await open(tester);
    for (final size in [const Size(360, 640), const Size(320, 640)]) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      await tester.pumpAndSettle();
      expect(find.text('0').hitTestable(), findsOneWidget);
      expect(find.text('Forgot PIN?').hitTestable(), findsOneWidget);
    }
    // Beside the sign in landscape.
    tester.view.physicalSize = const Size(800, 360);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getCenter(find.text('5')).dx,
      greaterThan(tester.getRect(find.byType(RoomSign)).right),
    );
    for (final text in ['1', '0', 'Forgot PIN?']) {
      expect(find.text(text).hitTestable(), findsOneWidget);
    }
    expect(
      tester.getRect(find.widgetWithText(InkWell, '0')).bottom,
      lessThan(360),
    );
    await typePin(tester, pin);
    expect(find.byType(NavBar), findsOneWidget);
  });

  testWidgets('hidden amounts are hidden everywhere on Month', (tester) async {
    await open(tester);
    await openMore(tester);
    await reachAndTap(tester, find.text('Hide amounts'));
    await openMonth(tester);
    expect(find.textContaining('₹'), findsNothing);
    expect(find.textContaining('60,000'), findsNothing);
    expect(find.text('••••'), findsWidgets);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('lock screens are accessible at ${scale}x text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await setLock(biometrics: true);
      device.biometrics = true;
      await open(tester, textScale: scale);
      await expectAccessible(tester);
      device.answer = DeviceAuthResult.success;
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Use fingerprint or face'),
        200,
      );
      await tester.tap(find.bySemanticsLabel('Use fingerprint or face'));
      await tester.pumpAndSettle();
      await openMore(tester);
      await expectAccessible(tester);
      await tester.scrollUntilVisible(find.text('App lock'), 200);
      await tester.tap(find.text('App lock'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('no message about money stays on top of the lock', (
    tester,
  ) async {
    await setLock(delay: Duration.zero);
    await open(tester);
    await typePin(tester, pin);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(InkWell, '7').last);
    await tester.pump();
    await saveAs(tester, 'Groceries');
    expect(find.textContaining('for Groceries saved'), findsOneWidget);
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expectNothingShown();
    expect(find.textContaining('Groceries'), findsNothing);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('leaving while choosing a new PIN asks again who it is', (
    tester,
  ) async {
    await setLock();
    device.answer = DeviceAuthResult.success;
    await open(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a 4-digit PIN'), findsOneWidget);
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('Choose a 4-digit PIN'), findsNothing);
    expectNothingShown();
  });

  testWidgets('back goes one page back in front of the lock too', (
    tester,
  ) async {
    device.screenLock = false;
    await setLock();
    await open(tester);
    await tester.tap(find.text('Forgot PIN?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be undone'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expectNothingShown();
  });

  testWidgets('an old mistake is not shown while the next PIN is checked', (
    tester,
  ) async {
    final answer = Completer<void>();
    var message = 'Wrong PIN';
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Palette.day),
        localizationsDelegates: Texts.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => PinPad(
              message: message,
              onEntered: (_) async {
                await answer.future;
                setState(() => message = 'Wrong again');
              },
            ),
          ),
        ),
      ),
    );
    expect(find.text('Wrong PIN'), findsOneWidget);
    for (final digit in '246813'.split('')) {
      await tester.tap(find.widgetWithText(InkWell, digit));
      await tester.pump();
      expect(find.text('Wrong PIN'), findsNothing);
    }
    answer.complete();
    await tester.pumpAndSettle();
    expect(find.text('Wrong again'), findsOneWidget);
  });

  testWidgets('setting the clock back does not keep the app open', (
    tester,
  ) async {
    await setLock();
    var elapsed = 1000;
    var boot = 'a';
    await open(tester, steadyClock: () async => (elapsed: elapsed, boot: boot));
    await typePin(tester, pin);
    expect(find.text('Welcome back'), findsNothing);
    // By the time of day only an instant has gone by.
    leaveApp(tester);
    elapsed += const Duration(seconds: 20).inMilliseconds;
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.byType(NavBar), findsOneWidget);

    leaveApp(tester);
    elapsed += const Duration(hours: 1).inMilliseconds;
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.byType(NavBar), findsNothing);

    await typePin(tester, pin);
    leaveApp(tester);
    boot = 'b';
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.byType(NavBar), findsNothing);
  });

  testWidgets('a cost to save for is there again, and not kept meanwhile', (
    tester,
  ) async {
    await LedgerStore(db).addEntry(
      amount: 1420000,
      day: Day(2026, 5, 31),
      calendar: calendar,
      categoryId: 'builtin-transport',
      note: 'Car insurance',
    );
    await setLock(delay: Duration.zero);
    await open(tester);
    await typePin(tester, pin);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Save for it'));
    final router = GoRouter.of(tester.element(find.byType(GoalSheet)));
    void expectFilledIn() {
      expect(find.text('Car insurance'), findsOneWidget);
      expect(find.text('14,200'), findsOneWidget);
      expect(find.text('Every year'), findsOneWidget);
    }

    expectFilledIn();
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
    expectNothingShown();
    final pages = router.routerDelegate.currentConfiguration;
    expect(pages.matches.last, isA<ImperativeRouteMatch>());
    expect((pages.matches.last as ImperativeRouteMatch).matches.extra, isNull);
    expect(pages.matches.last.matchedLocation, isNot(contains('Car')));

    await typePin(tester, pin);
    expectFilledIn();
    await reachAndTap(tester, find.text('Save'));
    // Saving it has answered the question.
    final choices = await SettingsStore(db).suggestions();
    expect(choices.no, isNotEmpty);
  });

  testWidgets('a message that comes while it is locked is seen', (
    tester,
  ) async {
    await setLock();
    await open(tester);
    expectNothingShown();
    final messenger = ScaffoldMessenger.of(
      tester.element(find.byType(LockScreen)),
    );
    final texts = Texts.of(tester.element(find.byType(LockScreen)));
    messenger.showSnackBar(SnackBar(content: Text(texts.importBrokenOff)));
    await tester.pumpAndSettle();
    expect(find.text(texts.importBrokenOff).hitTestable(), findsOneWidget);
  });
}
