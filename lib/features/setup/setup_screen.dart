import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/security/app_lock.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/page_width.dart';
import '../../ui/amount_field.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/pin_pad.dart';
import '../../ui/problem_text.dart';

/// Three short questions, each of which can be skipped. Everything is saved
/// together at the end.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({required this.restoreScreen, super.key});

  /// Opened by someone who comes from another phone.
  final Widget restoreScreen;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  static const _steps = 3;

  final _form = GlobalKey<FormState>();
  final _salary = TextEditingController();
  final _bills = <String, TextEditingController>{};
  var _step = 0;
  String? _currency;
  var _startDay = const StartDay(1);
  String? _pin;
  bool? _hasBiometrics;
  bool? _hasScreenLock;
  var _isSaving = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    _checkDevice();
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
    _salary.dispose();
    for (final amount in _bills.values) {
      amount.dispose();
    }
    super.dispose();
  }

  final _dueDays = <String, int?>{};

  static Widget _wide(BuildContext context, int flex, Widget child) =>
      MediaQuery.textScalerOf(context).scale(10) > 13
      ? SizedBox(width: double.infinity, child: child)
      : Expanded(flex: flex, child: child);

  MoneyFormat get _format {
    final locale = ref.read(deviceLocaleProvider);
    return MoneyFormat(_currency ?? ref.read(defaultCurrencyProvider), locale);
  }

  List<(String, String, String)> _commonBills(Texts texts) => [
    ('rent', texts.billRent, 'home'),
    ('homeLoan', texts.billHomeLoan, 'loans'),
    ('electricity', texts.billElectricity, 'utilities'),
    ('water', texts.billWater, 'utilities'),
    ('internet', texts.billInternet, 'utilities'),
    ('phone', texts.billPhone, 'utilities'),
    ('insurance', texts.billInsurance, 'health'),
    ('school', texts.billSchool, 'family'),
    ('family', texts.billFamily, 'family'),
    ('loan', texts.billLoan, 'loans'),
    ('subscriptions', texts.billSubscriptions, 'fun'),
    ('help', texts.billHelp, 'home'),
  ];

  void _next() {
    final wrong = _form.currentState?.validateGranularly() ?? const {};
    if (wrong.isEmpty) {
      setState(() => _step++);
    } else {
      Scrollable.ensureVisible(wrong.first.context, alignment: 0.3);
    }
  }

  Future<void> _finish({String? pin}) async {
    if (_isSaving) return;
    final texts = Texts.of(context);
    final format = _format;
    setState(() {
      _isSaving = true;
      _failed = false;
      _pin = pin;
    });
    try {
      if (pin != null) {
        await ref
            .read(lockProvider.notifier)
            .setPin(
              pin,
              settings: LockSettings(
                useBiometrics: _hasBiometrics ?? false,
                delay: const Duration(minutes: 1),
              ),
            );
      }
      await ref
          .read(ledgerStoreProvider)
          .setUp(
            currency: format.currency,
            calendar: MonthCalendar(_startDay),
            today: ref.read(todayProvider),
            salary: format.parse(_salary.text),
            bills: [
              for (final (id, name, category) in _commonBills(texts))
                if (_bills[id] case final amount?)
                  if (format.parse(amount.text) case final planned?)
                    (
                      name: name,
                      categoryId: 'builtin-$category',
                      planned: planned,
                      dueDay: _dueDays[id],
                    ),
            ],
          );
      ref.read(needsSetupProvider.notifier).done();
    } on Object {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    // The phone answers a moment after the first page is drawn.
    ref.watch(defaultCurrencyProvider);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isSaving) setState(() => _step--);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Semantics(
            liveRegion: true,
            child: Text(
              texts.setupStep(_step + 1, _steps),
              style: styles.labelMedium,
            ),
          ),
          leading: _step == 0
              ? null
              : IconButton(
                  onPressed: _isSaving ? null : () => setState(() => _step--),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: texts.back,
                ),
        ),
        body: Form(
          key: _form,
          child: switch (_step) {
            0 => _salaryStep(texts, styles),
            1 => _billsStep(texts, styles),
            _ => _lockStep(texts, styles),
          },
        ),
      ),
    );
  }

  Widget _page({
    required String title,
    required String body,
    required List<Widget> children,
    required List<Widget> actions,
  }) {
    final styles = Theme.of(context).textTheme;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            // Not a lazy list: a field that is scrolled away must still be
            // checked.
            child: SingleChildScrollView(
              // Every step starts at its top.
              key: ValueKey(_step),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: styles.headlineSmall),
                  ),
                  const SizedBox(height: 8),
                  Text(body, style: styles.bodyMedium),
                  const SizedBox(height: 16),
                  ...children,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: actions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _salaryStep(Texts texts, TextTheme styles) {
    final format = _format;
    return _page(
      title: texts.setupSalaryTitle,
      body: texts.setupSalaryBody,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey(format.currency),
          initialValue: format.currency,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: texts.currency,
            helperText: texts.currencyLocked,
            helperMaxLines: 3,
          ),
          items: [
            for (final code in {...currencies, format.currency})
              DropdownMenuItem(value: code, child: Text(code)),
          ],
          onChanged: (code) => setState(() => _currency = code),
        ),
        const SizedBox(height: 16),
        AmountField(
          controller: _salary,
          format: format,
          label: '${texts.salaryLabel} (${format.currency})',
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<StartDay>(
          initialValue: _startDay,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: texts.monthStart,
            helperText: texts.monthStartHint,
            helperMaxLines: 3,
          ),
          items: [
            for (var day = 1; day <= 28; day++)
              DropdownMenuItem(
                value: StartDay(day),
                child: Text(texts.monthStartDay(day)),
              ),
            DropdownMenuItem(
              value: StartDay.last,
              child: Text(texts.monthStartLast),
            ),
          ],
          onChanged: (day) => _startDay = day!,
        ),
      ],
      actions: [
        FilledButton(onPressed: _next, child: Text(texts.next)),
        TextButton(
          onPressed: () => setState(() {
            _salary.clear();
            _step++;
          }),
          child: Text(texts.skip),
        ),
        TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => PageWidth(child: widget.restoreScreen),
            ),
          ),
          child: Text(texts.haveBackup),
        ),
      ],
    );
  }

  Widget _billsStep(Texts texts, TextTheme styles) {
    final format = _format;
    final palette = Palette.of(context);
    final salary = format.parse(_salary.text);
    final common = _commonBills(texts);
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
        ],
      ),
      today: today,
    );

    return _page(
      title: texts.setupBillsTitle,
      body: texts.setupBillsBody,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (id, name, _) in common)
              FilterChip(
                label: Text(name),
                selected: _bills.containsKey(id),
                onSelected: (isChosen) => setState(() {
                  if (isChosen) {
                    _bills[id] = TextEditingController();
                  } else {
                    _dueDays.remove(id);
                    final amount = _bills.remove(id);
                    // Its field is still on the screen until the next frame.
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => amount?.dispose(),
                    );
                  }
                }),
              ),
          ],
        ),
        for (final (id, name, _) in common)
          if (_bills[id] case final amount?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Flex(
                key: ValueKey(id),
                // Beside each other, unless the text is large.
                direction: MediaQuery.textScalerOf(context).scale(10) > 13
                    ? Axis.vertical
                    : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  _wide(
                    context,
                    3,
                    AmountField(
                      controller: amount,
                      format: format,
                      label: name,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  _wide(
                    context,
                    2,
                    DropdownButtonFormField<int?>(
                      initialValue: _dueDays[id],
                      isExpanded: true,
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: InputDecoration(labelText: texts.dueDayShort),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(texts.noDueDayShort),
                        ),
                        for (var day = 1; day <= 31; day++)
                          DropdownMenuItem(value: day, child: Text('$day')),
                      ],
                      onChanged: (day) => _dueDays[id] = day,
                    ),
                  ),
                ],
              ),
            ),
        if (salary != null) ...[
          const SizedBox(height: 24),
          Text(
            summary.isOver
                ? texts.shortSoFar(format(-summary.left))
                : texts.leftSoFar(format(summary.left)),
            style: styles.titleMedium!.copyWith(
              color: summary.isOver ? palette.over : null,
            ),
          ),
        ],
      ],
      actions: [
        FilledButton(onPressed: _next, child: Text(texts.next)),
        if (_bills.isEmpty)
          TextButton(
            onPressed: () => setState(() => _step++),
            child: Text(texts.skip),
          ),
      ],
    );
  }

  Widget _lockStep(Texts texts, TextTheme styles) => _page(
    title: texts.setupLockTitle,
    body: texts.lockIntro,
    children: [
      if (_hasScreenLock case final hasLock?)
        Text(
          hasLock ? texts.forgottenNote : texts.noScreenLockNote,
          style: styles.bodyMedium,
        ),
      if (_hasBiometrics ?? false)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '${texts.useBiometrics}: ${texts.lockOn}. ${texts.biometricsHint}.',
            style: styles.bodyMedium,
          ),
        ),
      const SizedBox(height: 24),
      if (_failed) ProblemText(texts.saveFailed),
      if (_pin == null || _failed)
        ChoosePin(onChosen: (pin) => _finish(pin: pin)),
    ],
    actions: [
      TextButton(
        onPressed: _isSaving ? null : _finish,
        child: Text(texts.notNow),
      ),
    ],
  );
}
