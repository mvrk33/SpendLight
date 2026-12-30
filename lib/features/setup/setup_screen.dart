import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../data/stores/settings_store.dart';
import '../../domain/calendar.dart';
import '../../domain/indian_letters.dart';
import '../../domain/lock_rules.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../domain/monthly_income.dart';
import '../../domain/note_key.dart';
import '../../domain/starter_words.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/app_page.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/google_button.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp.dart';
import '../../ui/lamp_page.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/pin_pad.dart';
import '../../ui/problem_text.dart';
import '../../ui/rhythm_name.dart';
import '../../ui/room_sheet.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/theme.dart';
import '../../ui/wallet_picture.dart';
import 'own_sheet.dart';
import 'pickers.dart';

/// A welcome and three short questions, the last of them about the lock, each of
/// which can be skipped. Everything
/// is saved together at the end. What was typed is kept when the app goes away,
/// because the phone may end it there.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({
    required this.restoreScreen,
    required this.cloudScreen,
    super.key,
  });

  /// Opened by someone who comes from another phone.
  final Widget restoreScreen;

  /// Signs in with Google and looks for a backup there.
  final Widget cloudScreen;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  /// After the welcome, which is step 0. The PIN belongs to the last of them.
  static const _steps = 3;

  /// Whether this build of the app can keep a backup at Google.
  bool get _hasCloud => ref.read(cloudConfigProvider) != null;

  /// Chosen before the last step, and only set at the end.
  String? _pin;

  /// Whether the app begins with the backup at Google.
  var _wantsBackup = false;

  /// The switches of the last step.
  var _usesBiometrics = true;
  var _hasPin = true;

  /// As bright as in the pictures of the app.
  static const _welcoming = 1.0;

  final _form = GlobalKey<FormState>();
  final _salary = TextEditingController();
  final _bills = <String, TextEditingController>{};
  final _billFocus = <String, FocusNode>{};

  /// How often a bill comes that is not there every month.
  final _every = <String, int>{};

  /// Other pay, and bills that are not in the list.
  final _pays = <OwnLine>[];
  final _ownBills = <OwnLine>[];
  var _step = 0;
  String? _currency;
  var _startDay = const StartDay(1);
  bool? _hasBiometrics;
  bool? _hasScreenLock;
  var _isSaving = false;
  var _failed = false;
  var _light = LampSign.off;

  /// Whether what was typed before is back.
  var _isReady = false;
  late final SettingsStore _settings;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _settings = ref.read(settingsStoreProvider);
    _lifecycle = AppLifecycleListener(onHide: _keepDraft);
    _load();
    _checkDevice();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _step == 0) setState(() => _light = _welcoming);
    });
  }

  Future<void> _load() async {
    try {
      final draft = await _settings.setupDraft();
      if (mounted && draft != null) _takeDraft(draft as Map<String, Object?>);
    } on Object {
      // Then it all begins anew.
    }
    if (mounted) setState(() => _isReady = true);
  }

  /// Everything is read before anything is changed.
  void _takeDraft(Map<String, Object?> draft) {
    // Another region writes amounts in another way.
    if (draft['region'] != '${ref.read(deviceLocaleProvider)}') return;
    // The PIN was not kept, so nothing goes on after the step that asks for it.
    final step = (draft['step']! as int).clamp(0, 3);
    final currency = draft['currency']! as String;
    final startDay = StartDay.fromStored(draft['startDay']! as int);
    final salary = draft['salary']! as String;
    final stored = draft['bills']! as Map<String, Object?>;
    final bills = [
      for (final (:id, name: _, category: _, icon: _) in _commonBills(
        Texts.of(context),
      ))
        if (stored[id] case {
          'amount': final String amount,
          'dueDay': final int? dueDay,
        })
          (id: id, amount: amount, dueDay: dueDay),
    ];
    _currency = currency;
    _startDay = startDay;
    _wantsBackup = draft['wantsBackup'] == true;
    _salary.text = salary;
    _pays.addAll(_ownFrom(draft['pays']));
    _ownBills.addAll(_ownFrom(draft['ownBills']));
    for (final MapEntry(key: id, value: bill) in stored.entries) {
      if (bill case {'every': final int every}) _every[id] = every;
    }
    for (final bill in bills) {
      _bills[bill.id] = TextEditingController(text: bill.amount);
      _dueDays[bill.id] = bill.dueDay;
    }
    _go(step);
  }

  static List<Object?> _stored(List<OwnLine> lines) => [
    for (final (:name, :amount, :every) in lines)
      {'name': name, 'amount': amount, 'every': every},
  ];

  static List<OwnLine> _ownFrom(Object? stored) => [
    if (stored is List)
      for (final one in stored)
        if (one case {
          'name': final String name,
          'amount': final int amount,
          'every': final int every,
        })
          (name: name, amount: amount, every: every),
  ];

  void _keepDraft() {
    // Not read yet, so it is still there.
    if (!_isReady) return;
    final isUntouched = _step == 0 && _salary.text.isEmpty && _bills.isEmpty;
    // Nobody is there any more to be told if it fails.
    _settings
        .setSetupDraft(
          isUntouched
              ? null
              : {
                  'region': '${ref.read(deviceLocaleProvider)}',
                  'step': _step,
                  'wantsBackup': _wantsBackup,
                  'currency': _format.currency,
                  'startDay': _startDay.day,
                  'salary': _salary.text,
                  'bills': {
                    for (final MapEntry(key: id, value: amount)
                        in _bills.entries)
                      id: {
                        'amount': amount.text,
                        'dueDay': _dueDays[id],
                        'every': _every[id] ?? 1,
                      },
                  },
                  'pays': _stored(_pays),
                  'ownBills': _stored(_ownBills),
                },
        )
        .ignore();
  }

  Future<void> _checkDevice() async {
    final device = ref.read(deviceAuthProvider);
    final biometrics = await device.hasBiometrics();
    final screenLock = await device.hasScreenLock();
    if (!mounted) return;
    setState(() {
      _hasBiometrics = biometrics;
      _hasScreenLock = screenLock;
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _salary.dispose();
    for (final amount in _bills.values) {
      amount.dispose();
    }
    for (final focus in _billFocus.values) {
      focus.dispose();
    }
    super.dispose();
  }

  final _dueDays = <String, int?>{};

  MoneyFormat get _format {
    final locale = ref.read(deviceLocaleProvider);
    return MoneyFormat(_currency ?? ref.read(defaultCurrencyProvider), locale);
  }

  List<_Bill> _commonBills(Texts texts) => [
    (id: 'rent', name: texts.billRent, category: 'home', icon: null),
    (id: 'homeLoan', name: texts.billHomeLoan, category: 'loans', icon: null),
    (
      id: 'electricity',
      name: texts.billElectricity,
      category: 'utilities',
      icon: null,
    ),
    (
      id: 'water',
      name: texts.billWater,
      category: 'utilities',
      icon: AppIcon.drop,
    ),
    (
      id: 'internet',
      name: texts.billInternet,
      category: 'utilities',
      icon: AppIcon.wifi,
    ),
    (
      id: 'phone',
      name: texts.billPhone,
      category: 'utilities',
      icon: AppIcon.phone,
    ),
    (
      id: 'insurance',
      name: texts.billInsurance,
      category: 'health',
      icon: AppIcon.umbrella,
    ),
    (
      id: 'school',
      name: texts.billSchool,
      category: 'family',
      icon: AppIcon.cap,
    ),
    (id: 'family', name: texts.billFamily, category: 'family', icon: null),
    (id: 'loan', name: texts.billLoan, category: 'loans', icon: null),
    (
      id: 'subscriptions',
      name: texts.billSubscriptions,
      category: 'fun',
      icon: AppIcon.subscriptions,
    ),
    (id: 'help', name: texts.billHelp, category: 'home', icon: AppIcon.giving),
  ];

  /// What the words of a bill of one's own say, or else the house.
  static String _categoryOf(String name) {
    for (final word in plainLetters(noteKey(name)).split(' ')) {
      if (starterWords[word] case final category?) return 'builtin-$category';
    }
    return 'builtin-home';
  }

  Future<void> _addPay() async {
    final pay = await askOwnLine(
      context,
      title: Texts.of(context).setupMorePay,
      format: _format,
    );
    if (pay != null && mounted) setState(() => _pays.add(pay));
  }

  Future<void> _addOwnBill() async {
    final bill = await askOwnLine(
      context,
      title: Texts.of(context).setupOwnBill,
      format: _format,
      hasRhythm: true,
    );
    if (bill != null && mounted) setState(() => _ownBills.add(bill));
  }

  Future<void> _chooseRhythm(_Bill bill) async {
    final every = await askRhythm(context, title: bill.name);
    if (every != null && mounted) setState(() => _every[bill.id] = every);
  }

  void _go(int step) => setState(() {
    _step = step;
    _light = step == 0 ? _welcoming : LampSign.resting;
  });

  void _next() {
    if (isComplete(_form)) _go(_step + 1);
  }

  Future<void> _finish() async {
    if (_isSaving) return;
    final pin = _pin;
    final texts = Texts.of(context);
    final format = _format;
    setState(() {
      _isSaving = true;
      _failed = false;
    });
    try {
      if (pin != null) {
        await ref
            .read(lockProvider.notifier)
            .setPin(
              pin,
              settings: LockSettings(
                useBiometrics: _usesBiometrics && (_hasBiometrics ?? false),
                delay: const Duration(minutes: 1),
              ),
            );
      } else if (ref.read(lockProvider).value?.hasLock ?? false) {
        // Left from a try in which only the PIN could be saved.
        await ref.read(lockProvider.notifier).remove();
      }
      await ref
          .read(ledgerStoreProvider)
          .setUp(
            currency: format.currency,
            calendar: MonthCalendar(_startDay),
            today: ref.read(todayProvider),
            salary: format.parse(_salary.text),
            bills: [
              for (final bill in _commonBills(texts))
                if (_bills[bill.id] case final amount?)
                  if (format.parse(amount.text) case final planned?)
                    (
                      name: bill.name,
                      categoryId: 'builtin-${bill.category}',
                      planned: planned,
                      dueDay: _dueDays[bill.id],
                      every: _every[bill.id] ?? 1,
                    ),
              for (final bill in _ownBills)
                (
                  name: bill.name,
                  categoryId: _categoryOf(bill.name),
                  planned: bill.amount,
                  dueDay: null,
                  every: bill.every,
                ),
            ],
            incomes: [
              for (final pay in _pays)
                MonthlyIncome(
                  name: pay.name,
                  amount: pay.amount,
                  dayOfMonth: ref.read(todayProvider).day,
                ),
            ],
          );
      // The page for the backup opens as soon as the app is ready.
      if (_wantsBackup) ref.read(backupWishProvider.notifier).ask();
      ref.read(needsSetupProvider.notifier).done();
    } on Object {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _failed = true;
          _light = LampSign.resting;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    // The phone answers a moment after the first page is drawn.
    ref.watch(defaultCurrencyProvider);
    if (!_isReady) return ColoredBox(color: Palette.of(context).background);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaving) _go(_step - 1);
      },
      child: Form(
        key: _form,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          // The step before stays as it is while the next one comes over it.
          switchInCurve: Curves.easeOut,
          switchOutCurve: const Threshold(0),
          transitionBuilder: (step, coming) => FadeTransition(
            opacity: coming,
            // The buttons of two steps are in the same place, and a second tap
            // would skip a whole step.
            child: AnimatedBuilder(
              animation: coming,
              builder: (context, step) =>
                  AbsorbPointer(absorbing: !coming.isCompleted, child: step),
              child: step,
            ),
          ),
          layoutBuilder: (step, before) =>
              Stack(fit: StackFit.expand, children: [...before, ?step]),
          child: KeyedSubtree(
            // Every step starts at its top.
            key: ValueKey(_step),
            child: switch (_step) {
              0 => _welcome(texts),
              1 => _salaryStep(texts),
              2 => _billsStep(texts),
              3 => _protectStep(texts),
              _ => _pinStep(texts),
            },
          ),
        ),
      ),
    );
  }

  /// What the page answers when it closes, if anything.
  Future<Object?> _open(Widget page) =>
      Navigator.push(context, AppPage(child: page).createRoute(context))
          as Future<Object?>;

  /// Gets a backup back, or goes on with the account that has none yet. Its
  /// password is chosen once there is something to keep.
  Future<void> _useGoogle() async {
    final isNew = await _open(widget.cloudScreen);
    if (isNew != true || !mounted) return;
    _wantsBackup = true;
    _go(1);
  }

  void _startWithout() {
    _wantsBackup = false;
    _go(1);
  }

  Widget _welcome(Texts texts) => RoomSheet(
    title: texts.welcomeTitle,
    text: texts.welcomeBody,
    // The sign lights up as the page comes.
    picture: WalletPicture(light: _light),
    children: [
      if (_hasCloud) ...[
        GoogleButton(text: texts.cloudSignIn, onPressed: _useGoogle),
        const SizedBox(height: 8),
        Text(
          texts.welcomeGoogle,
          textAlign: TextAlign.center,
          style: TextStyles.of(context).rowDetail,
        ),
        const SizedBox(height: 18),
        FilledButton(
          style: quietButton(context).copyWith(
            minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
            foregroundColor: WidgetStatePropertyAll(Palette.of(context).ink),
          ),
          onPressed: _startWithout,
          child: Text(texts.startWithout, textAlign: TextAlign.center),
        ),
      ] else
        MainButton(texts.startWithout, height: 56, onPressed: _startWithout),
      const SizedBox(height: 6),
      Center(
        child: LinkButton(
          texts.haveBackupFile,
          onPressed: () => _open(widget.restoreScreen),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        texts.welcomeNote,
        textAlign: TextAlign.center,
        style: TextStyles.of(context).rowDetail,
      ),
    ],
  );

  /// Recommended, so both ways to open it are switched on already. There is no
  /// lock without a PIN: it is what remains when a finger does not work.
  Widget _protectStep(Texts texts) {
    final hasPin = _hasPin;
    return RoomSheet(
      above: texts.lastStep,
      picture: const RoomDisc(
        child: LineIcon(AppIcon.fingerprint, size: 56, color: Colors.white),
      ),
      title: texts.protectTitle,
      text: texts.protectBody,
      children: [
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProblemText(texts.saveFailed),
          ),
        if (_hasBiometrics ?? false) ...[
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              SwitchRow(
                title: texts.fingerprintOrFace,
                details: texts.fingerprintHint,
                isOn: hasPin && _usesBiometrics,
                onChanged: (on) => setState(() {
                  _usesBiometrics = on;
                  if (on) _hasPin = true;
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        GroupedList(
          margin: EdgeInsets.zero,
          children: [
            SwitchRow(
              title: texts.digitPin(shortPin),
              details: _hasBiometrics ?? false ? texts.digitPinHint : null,
              isOn: hasPin,
              onChanged: (on) => setState(() => _hasPin = on),
            ),
          ],
        ),
        const SizedBox(height: 26),
        MainButton(
          texts.turnOnLock,
          height: 56,
          onPressed: hasPin && !_isSaving ? () => _go(4) : null,
        ),
        const SizedBox(height: 6),
        Center(
          child: LinkButton(
            texts.notNow,
            onPressed: _isSaving ? null : () => _locked(null),
          ),
        ),
      ],
    );
  }

  Widget _page({
    required String title,
    required String body,
    required List<Widget> children,
    required VoidCallback? onSkip,
    Widget? answer,
    Widget? folded,
    Widget? button,
  }) {
    final texts = Texts.of(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    button ??= MainButton(texts.next, height: 56, onPressed: _next);
    final isTight = _isTight;
    return ColoredBox(
      color: Palette.of(context).background,
      // The button stays above the keyboard, so that one hand does it all.
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: HeroPage(
            title: texts.setupStep(_step, _steps),
            leading: IconButton(
              onPressed: () => _go(_step - 1),
              icon: const LineIcon(AppIcon.back),
              tooltip: texts.back,
            ),
            actions: [
              if (onSkip != null) LinkButton(texts.skip, onPressed: onSkip),
            ],
            hero: _Question(
              step: _step,
              steps: _steps,
              title: title,
              body: body,
              answer: answer,
            ),
            folded: _isCramped ? null : folded,
            space: 26,
            footer: isTight ? null : button,
            slivers: [
              // Not a lazy list: a field that is scrolled away must still be
              // checked.
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 14),
                    ...children,
                    if (isTight)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        child: button,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _salaryStep(Texts texts) {
    final format = _format;
    return _page(
      title: texts.setupSalaryTitle,
      body: texts.setupSalaryBody,
      onSkip: () {
        _salary.clear();
        _go(2);
      },
      answer: AmountField(
        // Another currency writes its amounts in another way.
        key: ValueKey(format.currency),
        controller: _salary,
        format: format,
        label: texts.salaryLabel,
        autofocus: true,
        isLarge: true,
        scrollPadding: _clear,
      ),
      children: [
        GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            SettingRow(
              icon: AppIcon.cash,
              title: texts.currency,
              // Said here too, for those who never open the list.
              details: texts.currencyLocked,
              value: format.currency,
              onTap: () => pickCurrency(
                context,
                title: texts.currency,
                hint: texts.currencyLocked,
                chosen: format.currency,
                onChosen: _useCurrency,
              ),
            ),
            SettingRow(
              icon: AppIcon.calendar,
              title: texts.monthStart,
              value: _startDay.isLast
                  ? texts.monthStartLast
                  : texts.monthStartDay(_startDay.day),
              onTap: () => pickDay(
                context,
                title: texts.monthStart,
                hint: texts.monthStartHint,
                days: 28,
                chosen: _startDay.isLast ? null : _startDay.day,
                other: texts.monthStartLast,
                onChosen: (day) => setState(
                  () => _startDay = day == null ? StartDay.last : StartDay(day),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// What was typed stays, with the marks that belong to the new currency.
  void _useCurrency(String code) => setState(() {
    final before = _format;
    _currency = code;
    for (final amount in [_salary, ..._bills.values]) {
      amount.text = _format.retyped(amount.text, before);
    }
  });

  /// On a phone on its side the button scrolls with the page.
  bool get _isTight => _isCramped || MediaQuery.sizeOf(context).height < 480;

  /// Above a keyboard there is then only room for the field itself.
  bool get _isCramped =>
      MediaQuery.sizeOf(context).height -
          MediaQuery.viewInsetsOf(context).bottom <
      320;

  /// Keeps a field between the folded lamp and the button.
  EdgeInsets get _clear => _isCramped
      ? const EdgeInsets.all(8)
      : const EdgeInsets.fromLTRB(20, 64, 20, 110);

  void _toggle(String id) => setState(() {
    if (_bills.remove(id) case final amount?) {
      _dueDays.remove(id);
      // Its field is still on the screen until the next frame.
      final focus = _billFocus.remove(id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        amount.dispose();
        focus?.dispose();
      });
    } else {
      _bills[id] = TextEditingController();
      // Also from the bill before, which would get this amount otherwise.
      final focus = _billFocus[id] = FocusNode();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (identical(_billFocus[id], focus)) focus.requestFocus();
      });
    }
  });

  Widget _billsStep(Texts texts) {
    final format = _format;
    final salary = format.parse(_salary.text);
    final today = ref.read(todayProvider);
    final summary = MonthSummary.of(
      MonthInput(
        period: MonthCalendar(_startDay).containing(today),
        salary: salary,
        fixed: [
          for (final MapEntry(:key, :value) in _bills.entries)
            FixedItem(
              id: key,
              name: key,
              planned: switch (format.parse(value.text)) {
                final amount? when amount > 0 => amount,
                _ => 0,
              },
            ),
          for (final bill in _ownBills)
            FixedItem(id: bill.name, name: bill.name, planned: bill.amount),
        ],
        entries: [
          for (final pay in _pays)
            Entry(
              id: '',
              kind: EntryKind.income,
              amount: pay.amount,
              day: today,
            ),
        ],
      ),
      today: today,
    );

    return _page(
      title: texts.setupBillsTitle,
      body: texts.setupBillsBody,
      onSkip: _bills.isEmpty ? () => _go(3) : null,
      // The lamp shows what each bill leaves, while it is typed.
      answer: salary == null
          ? null
          : Lamp.plan(
              summary: summary,
              format: format,
              label: summary.isOver ? texts.setupOver : texts.setupLeft,
            ),
      folded: salary == null
          ? null
          : FoldedLamp(summary: summary, format: format),
      children: [
        if (salary != null)
          Section(
            header: SectionHeader(
              title: texts.setupMoney,
              link: texts.setupMorePay,
              linkIcon: AppIcon.plus,
              onLink: _addPay,
            ),
            child: GroupedList(
              children: [
                ListRow(
                  leading: const IconTile(AppIcon.wallet),
                  title: texts.setupPay,
                  details: rhythmName(texts, BillRepeat.month, 1),
                  amount: format(salary),
                  trailing: const RowArrow(),
                  onTap: () => _go(1),
                ),
                for (final pay in _pays)
                  _OwnRow(
                    icon: AppIcon.wallet,
                    line: pay,
                    format: format,
                    onRemove: () => setState(() => _pays.remove(pay)),
                  ),
              ],
            ),
          ),
        SectionHeader(
          title: texts.tabBills,
          link: texts.setupOwnBill,
          linkIcon: AppIcon.plus,
          onLink: _addOwnBill,
        ),
        if (_ownBills.isNotEmpty) ...[
          GroupedList(
            children: [
              for (final bill in _ownBills)
                _OwnRow(
                  icon: billIcon(
                    bill.name,
                    builtIn: _categoryOf(bill.name)
                        .replaceFirst('builtin-', ''),
                  ),
                  line: bill,
                  format: format,
                  onRemove: () => setState(() => _ownBills.remove(bill)),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        GroupedList(
          children: [
            for (final bill in _commonBills(texts))
              _BillRow(
                key: ValueKey(bill.id),
                bill: bill,
                format: format,
                amount: _bills[bill.id],
                dueDay: _dueDays[bill.id],
                focus: _billFocus[bill.id],
                scrollPadding: _clear,
                onToggle: () => _toggle(bill.id),
                onAmount: () => setState(() {}),
                onDueDay: (day) => setState(() => _dueDays[bill.id] = day),
                every: _every[bill.id] ?? 1,
                onRhythm: _seldom.contains(bill.id)
                    ? () => _chooseRhythm(bill)
                    : null,
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _locked(String? pin) {
    _pin = pin;
    return _finish();
  }

  Widget _pinStep(Texts texts) {
    return LampPage(
      bar: LampBar(
        onBack: _isSaving ? null : () => _go(_step - 1),
        backLabel: texts.back,
      ),
      more: 40,
      title: texts.setPin,
      light: _light,
      content: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            if (_failed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ProblemText(texts.saveFailed),
              ),
            ChoosePin(
              // Starts again when nothing could be saved.
              key: ValueKey(_failed),
              onLight: (light) => setState(() => _light = light),
              onChosen: _locked,
            ),
          ],
        ),
      ),
      footer: LampWords(
        [
          switch (_hasScreenLock) {
            true => texts.forgottenNote,
            false => texts.noScreenLockNote,
            null => null,
          },
          if (_usesBiometrics && (_hasBiometrics ?? false)) texts.biometricsToo,
        ].nonNulls.join(' '),
      ),
    );
  }
}

typedef _Bill = ({String id, String name, String category, AppIcon? icon});

/// What a step asks, below the title row, and the [answer] to it.
class _Question extends StatelessWidget {
  const _Question({
    required this.step,
    required this.steps,
    required this.title,
    required this.body,
    required this.answer,
  });

  final int step;
  final int steps;
  final String title;
  final String body;
  final Widget? answer;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Progress(step: step, steps: steps),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              // Said when the step begins.
              Semantics(
                header: true,
                liveRegion: true,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.4,
                  child: Balanced(child: Text(title, style: styles.lockTitle)),
                ),
              ),
              Balanced(child: Text(body, style: styles.label)),
            ],
          ),
        ),
        if (answer case final answer?)
          answer is Lamp
              ? Padding(padding: const EdgeInsets.only(top: 14), child: answer)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 4),
                  child: answer,
                ),
      ],
    );
  }
}

/// How far the questions are. The title says it in words.
class _Progress extends StatelessWidget {
  const _Progress({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 3),
      child: Row(
        spacing: 6,
        children: [
          for (var i = 1; i <= steps; i++)
            Expanded(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: Radii.buttonShape,
                  color: i <= step ? palette.link : palette.track,
                ),
                child: const SizedBox(height: 4),
              ),
            ),
        ],
      ),
    );
  }
}

/// A bill that many people have. A tap opens the fields for it.
class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.bill,
    required this.format,
    required this.amount,
    required this.dueDay,
    required this.focus,
    required this.scrollPadding,
    required this.onToggle,
    required this.onAmount,
    required this.onDueDay,
    required this.every,
    required this.onRhythm,
    super.key,
  });

  final _Bill bill;
  final MoneyFormat format;

  /// Null as long as it was not chosen.
  final TextEditingController? amount;
  final int? dueDay;
  final FocusNode? focus;
  final EdgeInsets scrollPadding;
  final VoidCallback onToggle;
  final VoidCallback onAmount;
  final ValueChanged<int?> onDueDay;
  final int every;

  /// Null for what comes every month anyway.
  final VoidCallback? onRhythm;

  @override
  Widget build(BuildContext context) {
    final isOn = amount != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            checked: isOn,
            child: ListRow(
              title: bill.name,
              leading: IconTile(
                bill.icon ?? categoryIcon(builtIn: bill.category),
                tint: bill.category == 'fun' ? MoneyTint.want : MoneyTint.need,
              ),
              padding: const EdgeInsetsDirectional.only(start: 13, end: 8),
              // The whole row can be pressed, and says whether it is on.
              trailing: ExcludeSemantics(
                child: ExcludeFocus(
                  child: IgnorePointer(
                    child: CheckCircle(
                      isOn: isOn,
                      label: bill.name,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
              onTap: onToggle,
            ),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: amount == null
              ? const SizedBox(width: double.infinity)
              : _fields(context),
        ),
      ],
    );
  }

  Widget _fields(BuildContext context) {
    final texts = Texts.of(context);
    final day = PickField(
      label: texts.dueDayShort,
      value: dueDay == null ? texts.dueChoose : '$dueDay',
      onTap: () => pickDay(
        context,
        title: '${bill.name}: ${texts.dueDayShort}',
        days: 31,
        chosen: dueDay,
        other: texts.noDueDay,
        onChosen: onDueDay,
      ),
    );
    final field = AmountField(
      controller: amount!,
      format: format,
      label: texts.amount,
      spokenLabel: texts.setupBillAmount(bill.name),
      focus: focus,
      scrollPadding: scrollPadding,
      onChanged: (_) => onAmount(),
    );
    final isLarge = hasLargeText(context);
    final rhythm = onRhythm == null
        ? null
        : PickField(
            label: texts.billRepeat,
            value: rhythmName(texts, BillRepeat.month, every),
            onTap: onRhythm!,
          );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(isLarge ? 13 : 63, 2, 17, 13),
      child: isLarge
          ? Column(spacing: 10, children: [field, day, ?rhythm])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Expanded(flex: 3, child: field),
                    Expanded(flex: 2, child: day),
                  ],
                ),
                ?rhythm,
              ],
            ),
    );
  }
}

/// These are often paid for several months at once.
const _seldom = {'school', 'insurance', 'water', 'subscriptions'};

/// Another pay, or a bill that is not in the list, with a way to take it out
/// again.
class _OwnRow extends StatelessWidget {
  const _OwnRow({
    required this.icon,
    required this.line,
    required this.format,
    required this.onRemove,
  });

  final AppIcon icon;
  final OwnLine line;
  final MoneyFormat format;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => ListRow(
    leading: IconTile(icon),
    title: line.name,
    details: rhythmName(Texts.of(context), BillRepeat.month, line.every),
    amount: format(line.amount),
    padding: const EdgeInsetsDirectional.only(start: 13, end: 4),
    trailing: IconButton(
      onPressed: onRemove,
      icon: const LineIcon(AppIcon.close, size: 18),
      tooltip: '${Texts.of(context).delete}: ${line.name}',
    ),
  );
}
