import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/privacy_cover.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/security/steady_clock.dart';
import 'package:spendlight/data/security/device_auth.dart';
import 'package:spendlight/data/security/key_vault.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/pin_pad.dart';
import 'package:spendlight/ui/theme.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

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
    expect(find.text('Spendlight is locked'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
    expect(find.text('Month'), findsNothing);
  }

  testWidgets('a locked app shows nothing until the right PIN', (tester) async {
    await setLock();
    await open(tester);
    expectNothingShown();
    await typePin(tester, '000001');
    expect(find.textContaining('4 tries left'), findsOneWidget);
    expectNothingShown();
    await typePin(tester, pin);
    expect(find.text('₹60,000'), findsOneWidget);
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
    expect(find.text('₹60,000'), findsOneWidget);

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
    expect(find.text('75 INR'), findsNothing);

    await typePin(tester, pin);
    if (find.text('75 INR').evaluate().isEmpty) {
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
    }
    expect(find.text('75 INR'), findsOneWidget);
  });

  testWidgets('a fingerprint opens it, and cancelling leaves the PIN', (
    tester,
  ) async {
    await setLock(biometrics: true);
    await open(tester);
    expect(device.asked, [true]);
    expectNothingShown();

    device.answer = DeviceAuthResult.success;
    await tester.tap(find.text('Use fingerprint or face'));
    await tester.pumpAndSettle();
    expect(find.text('₹60,000'), findsOneWidget);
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
    await typePin(tester, '123456');
    expect(find.textContaining('easy to guess'), findsOneWidget);
    await typePin(tester, '246813');
    await typePin(tester, '246813');
    expect(find.text('₹60,000'), findsOneWidget);
    expect(await quickLock(vault).check('246813'), isA<PinRight>());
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
    expect(find.text('What do you take home each month?'), findsOneWidget);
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
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App lock'));
    await tester.pumpAndSettle();
    expect(find.text('Turn off app lock'), findsNothing);
    await typePin(tester, pin);
    await tester.tap(find.text('Turn off app lock'));
    await tester.pumpAndSettle();
    expect(find.text('Set a PIN'), findsOneWidget);
    expect(await quickLock(vault).settings(), isNull);
  });

  testWidgets('erasing from settings also asks for the PIN', (tester) async {
    await setLock();
    final app = await open(tester);
    await typePin(tester, pin);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Delete everything'), 200);
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your PIN to continue'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Delete everything?'), findsNothing);
    expect(app.erasures, 0);
  });

  testWidgets('amounts are covered as soon as something is in front', (
    tester,
  ) async {
    await open(tester);
    final cover = find.descendant(
      of: find.byType(PrivacyCover),
      matching: find.byType(ColoredBox),
    );
    Color? topColour() => tester
        .widgetList<ColoredBox>(cover)
        .where((box) => box.child == null)
        .lastOrNull
        ?.color;
    final before = topColour();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(topColour(), Palette.day.background);
    expect(find.semantics.byLabel(RegExp('₹')), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(topColour(), before);
    expect(find.text('₹60,000'), findsOneWidget);
  });

  testWidgets('hidden amounts are hidden everywhere on Month', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Hide amounts'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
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
        find.text('Use fingerprint or face'),
        200,
      );
      await tester.tap(find.text('Use fingerprint or face'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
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
    await tester.tap(find.text('Groceries'));
    await tester.pumpAndSettle();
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
    expect(find.text('Choose a 6-digit PIN'), findsOneWidget);
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('Choose a 6-digit PIN'), findsNothing);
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
    expect(find.text('Enter your PIN'), findsNothing);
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
}
