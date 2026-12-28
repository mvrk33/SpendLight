import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/reminder_plan.dart';
import 'package:spendlight/features/settings/choice.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/text_styles.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

/// A phone that has no room to remember anything.
class _FullLanguage extends FakeLanguage {
  @override
  Future<void> write(String? language) async => throw Exception('full');
}

void main() {
  late AppDatabase db;
  late FakeLanguage language;

  setUp(() {
    db = memoryDatabase();
    language = FakeLanguage();
  });

  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.containing(testToday);

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Locale locale = const Locale('en', 'IN'),
    MemoryKeyVault? vault,
    FakeReminders? reminders,
    List<Locale>? phoneLocales,
    Size size = const Size(1080, 2400),
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    language: language,
    textScale: textScale,
    locale: locale,
    vault: vault,
    reminders: reminders,
    phoneLocales: phoneLocales,
    size: size,
  );

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  testWidgets('a language is chosen at once, and the phone keeps it', (
    tester,
  ) async {
    await LedgerStore(db)
        .setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Language');
    // In its own letters, whatever the page speaks.
    await tapText(tester, 'हिन्दी');
    expect(language.chosen, 'hi');
    expect(find.text('भाषा'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
    expect(
      TextStyles.of(tester.element(find.text('English').last)).isTall,
      isTrue,
    );

    await tester.tap(find.byTooltip('पीछे'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('भाषा'), 100);
    final row = tester.widget<SettingRow>(
      find.ancestor(of: find.text('भाषा'), matching: find.byType(SettingRow)),
    );
    expect(row.value, 'हिन्दी');
    await tester.tap(find.byTooltip('पीछे'));
    await tester.pumpAndSettle();
    expect(find.text('अप्रैल 2027'), findsOneWidget);
    // The money is written as before.
    expect(findLeft('₹60,000'), findsOneWidget);

    // And the way back.
    await tester.tap(find.byTooltip('सेटिंग'));
    await tester.pumpAndSettle();
    await tapText(tester, 'भाषा');
    await tapText(tester, 'English');
    expect(language.chosen, 'en');
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('the app speaks English, also on a phone in Hindi', (
    tester,
  ) async {
    await open(
      tester,
      locale: const Locale('hi', 'IN'),
      phoneLocales: const [Locale('hi', 'IN'), Locale('en', 'IN')],
    );
    expect(find.text('April 2027'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Language'), 100);
    final row = tester.widget<SettingRow>(
      find.ancestor(
        of: find.text('Language'),
        matching: find.byType(SettingRow),
      ),
    );
    expect(row.value, 'English');
    await tapText(tester, 'Language');
    // Nothing was chosen, and the page shows what that means.
    final english = tester.widget<ChoiceRow>(
      find.ancestor(of: find.text('English'), matching: find.byType(ChoiceRow)),
    );
    expect(english.isChosen, isTrue);
    expect(language.chosen, isNull);
  });

  testWidgets('every language is worn in its own letters', (tester) async {
    for (final chosen in spokenLanguages) {
      language.chosen = chosen;
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      final title = lookupTexts(Locale(chosen)).tabMonth;
      final styles = TextStyles.of(tester.element(find.text(title).first));
      expect(styles.script, Script.of(chosen));
      // Only this one is read at the start.
      expect(styles.body.fontFamilyFallback, Script.of(chosen).fonts);
    }
  });

  testWidgets('the lock speaks it before anything is open', (tester) async {
    language.chosen = 'hi';
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration(minutes: 1)),
    );
    await open(tester, vault: vault);
    expect(find.text('फिर से स्वागत है'), findsOneWidget);
    await typePin(tester, '111111');
    expect(find.textContaining('PIN गलत है। 4 कोशिशें बाकी'), findsOneWidget);
    await typePin(tester, '135790');
    expect(find.text('अप्रैल 2027'), findsOneWidget);
  });

  testWidgets('a phone that cannot keep it says so and nothing changes', (
    tester,
  ) async {
    language = _FullLanguage();
    await open(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Language');
    await tapText(tester, 'हिन्दी');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('reminders are planned again in the new language', (
    tester,
  ) async {
    await LedgerStore(db).addFixed(
      period: april,
      calendar: calendar,
      name: 'Internet',
      planned: 100000,
      categoryId: 'builtin-utilities',
      dueDay: 20,
    );
    await SettingsStore(db).setReminders(const ReminderSettings(isOn: true));
    final reminders = FakeReminders();
    await open(tester, reminders: reminders);
    expect(reminders.notes!.first.title, '1 bill due 20 Apr');
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Language');
    await tapText(tester, 'हिन्दी');
    expect(reminders.notes!.first.title, '20 अप्रैल तक 1 बिल चुकाना है');
  });

  testWidgets('Hindi words find what is in the list', (tester) async {
    language.chosen = 'hi';
    final ledger = LedgerStore(db);
    for (final (amount, category, note) in [
      (45000, 'groceries', 'दूध'),
      (250000, 'shopping', 'जूते'),
    ]) {
      await ledger.addEntry(
        amount: amount,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-$category',
        note: note,
      );
    }
    await open(tester);
    await tester.tap(find.byTooltip('सेटिंग'));
    await tester.pumpAndSettle();
    await tapText(tester, 'लेन-देन');
    for (final (typed, milk, shoes) in [
      ('राशन', true, false),
      ('groceries', true, false),
      ('1000 से ज़्यादा', false, true),
      ('under 1000', true, false),
      ('अप्रैल', true, true),
      ('april', true, true),
      ('मई', false, false),
    ]) {
      await tester.enterText(find.byType(EditableText), typed);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('दूध'), milk ? findsOneWidget : findsNothing);
      expect(
        find.text('जूते'),
        shoes ? findsOneWidget : findsNothing,
        reason: typed,
      );
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the page is accessible at ${scale}x text', (tester) async {
      final handle = tester.ensureSemantics();
      for (final chosen in spokenLanguages) {
        language.chosen = chosen;
        await tester.pumpWidget(const SizedBox());
        // High enough for all of them: at the edge of the page they fade.
        await open(tester, textScale: scale, size: const Size(1080, 5200));
        final texts = lookupTexts(Locale(chosen));
        await tester.tap(find.byTooltip(texts.settings));
        await tester.pumpAndSettle();
        await tapText(tester, texts.language);
        for (final language in spokenLanguages) {
          expect(find.text(languageNames[language]!), findsOneWidget);
        }
        await expectAccessible(tester);
      }
      handle.dispose();
    });
  }
}
