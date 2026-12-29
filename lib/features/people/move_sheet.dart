import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/debt_store.dart';
import '../../domain/calendar.dart';
import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/day_choice.dart';
import '../../ui/debt_words.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/person_field.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/field_label.dart';

/// Writes down that something was lent, borrowed or given back, or changes it.
class MoveSheet extends ConsumerStatefulWidget {
  const MoveSheet({this.kind, this.personId, this.moveId, super.key});

  /// What a new one is. Null when changing one, and to ask.
  final DebtMoveKind? kind;

  /// Null to ask for the name.
  final String? personId;

  /// Set when changing one.
  final String? moveId;

  @override
  ConsumerState<MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<MoveSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late var _kind = widget.kind ?? DebtMoveKind.lent;
  late Day _day = ref.read(todayProvider);
  DebtMoveRow? _move;
  PersonRow? _person;
  var _countsInMonth = true;

  /// Whether it can be from before. Money that comes back touches the month
  /// whenever it was lent, so it is only asked about what began something, and
  /// about what was saved like that.
  bool get _canBeOld =>
      _kind == DebtMoveKind.lent ||
      _kind == DebtMoveKind.borrowed ||
      !(_move?.countsInMonth ?? true);

  bool get _counts => _countsInMonth || !_canBeOld;
  var _isReady = false;

  /// The amount that was filled in, to tell whether anything was typed.
  var _filled = '';

  /// While a tap on Save is being dealt with, which can take a question.
  var _isBusy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = ref.read(debtStoreProvider);
    final format = ref.read(moneyFormatProvider);
    final moveId = widget.moveId;
    final move = moveId == null ? null : await store.move(moveId);
    final personId = move?.personId ?? widget.personId;
    final person = personId == null ? null : await store.one(personId);
    // Somebody out of the list can still have a past.
    final row =
        person?.person ??
        (personId == null ? null : await store.person(personId));
    if (!mounted) return;
    if ((moveId != null && move == null) || (personId != null && row == null)) {
      closeSheet(context);
      return;
    }
    _person = row;
    if (move != null) {
      _move = move;
      _kind = move.kind;
      _day = move.day;
      _countsInMonth = move.countsInMonth;
      _amount.text = format.plain(move.amount);
      _note.text = move.note;
    } else if (settling(person?.balance ?? 0) case final rest?
        when rest.kind == _kind && !format.isHidden) {
      // All of it is the likeliest. Chosen as a whole, so that typing replaces
      // it. Nobody typed it, so it stays as hidden as on the page behind.
      final text = format.plain(rest.amount);
      _amount.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    }
    _filled = _amount.text;
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isBusy || isSaving || !isComplete(_form)) return;
    _isBusy = true;
    try {
      await _askAndSave();
    } finally {
      _isBusy = false;
    }
  }

  Future<void> _askAndSave() async {
    int? recordedAt;
    if (_move == null && _counts) {
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final month = await ref
          .read(ledgerStoreProvider)
          .month(calendar.containing(_day), calendar);
      if (!mounted) return;
      final when = await whenMoved(context, month, _day, _kind);
      if (!when.go || !mounted) return;
      recordedAt = when.at;
    }
    await saveOnce(() => _save(recordedAt));
  }

  Future<void> _save(int? recordedAt) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(debtStoreProvider);
    final settings = ref.read(settingsStoreProvider);
    final format = ref.read(moneyFormatProvider);
    final amount = format.parse(_amount.text)!;
    final note = _note.text.trim();
    final calendar = await settings.calendar();
    if (_move case final move?) {
      return store.update(
        move.id,
        kind: _kind,
        amount: amount,
        day: _day,
        calendar: calendar,
        note: note,
        countsInMonth: _counts,
      );
    }
    final name = _person?.name ?? tidyName(_name.text);
    await settings.setCurrency(format.currency);
    final id = await store.add(
      name: name,
      personId: _person?.id,
      kind: _kind,
      amount: amount,
      day: _day,
      calendar: calendar,
      note: note,
      countsInMonth: _counts,
      recordedAt: recordedAt,
    );
    HapticFeedback.lightImpact();
    showUndo(
      messenger,
      texts,
      texts.debtSaved(_kind.name, format(amount), name),
      () => store.remove(id),
    );
  }

  Future<void> _delete(DebtMoveRow move) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(debtStoreProvider);
    await store.remove(move.id);
    showUndo(
      messenger,
      texts,
      texts.goalMoveRemoved,
      () => store.restore(move.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    // A sheet that was left open for a day is for the new one, as long as nothing
    // was typed.
    ref.listen(todayProvider, (before, today) {
      if (widget.moveId == null && _amount.text == _filled && _day == before) {
        setState(() => _day = today);
      }
    });
    if (!_isReady) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final people = ref.watch(peopleProvider).value ?? const <PersonView>[];
    final period = ref.watch(calendarProvider).value?.containing(_day);
    final move = _move;
    final person = _person;
    return Form(
      key: _form,
      child: SheetBody(
        title: debtName(texts, _kind),
        spacing: 14,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _submit),
        children: [
          if (person == null)
            PersonField(
              controller: _name,
              label: texts.name,
              known: ref.watch(knownNamesProvider),
              autofocus: true,
              onPicked: (name) => setState(() => _name.text = name),
              onChanged: (_) => setState(() {}),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? texts.nameMissing : null,
            ),
          if (widget.kind == null)
            ChoiceField(
              label: texts.debtWhat,
              chosen: _kind,
              choices: [
                for (final kind in DebtMoveKind.values)
                  (kind, Text(debtName(texts, kind))),
              ],
              onChanged: (kind) => setState(() => _kind = kind),
            ),
          AmountField(
            controller: _amount,
            format: format,
            label: texts.amount,
            isMain: true,
            allowZero: false,
            autofocus: person != null && move == null,
            onChanged: (_) => setState(() {}),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnOneRow(
              DayChoice(
                day: _day,
                today: today,
                onChanged: (day) => setState(() => _day = day),
                onOther: () async {
                  final picked = await pickDayAround(
                    context,
                    today,
                    from: _day,
                  );
                  if (picked != null && mounted) setState(() => _day = picked);
                },
              ),
            ),
          ),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            enableSuggestions: false,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
            decoration: InputDecoration(
              label: FieldLabel(texts.debtNote),
              helperText: texts.notNeeded,
            ),
          ),
          if (_canBeOld)
            SwitchRow(
              title: texts.debtBefore,
              details: texts.debtBeforeHint,
              isOn: !_countsInMonth,
              onChanged: (isOn) => setState(() => _countsInMonth = !isOn),
            ),
          _Meaning(
            kind: _kind,
            amount: format.parse(_amount.text) ?? 0,
            countsInMonth: _counts,
            goesTo: period == null || period == ref.watch(currentPeriodProvider)
                ? null
                : texts.goesToMonth(monthName(context, period)),
            name: person?.name ?? tidyName(_name.text),
            before: _balanceBefore(people),
            format: format,
          ),
          if (move != null)
            Center(
              child: LinkButton(
                texts.delete,
                onPressed: isSaving
                    ? null
                    : () => saveOnce(() => _delete(move)),
              ),
            ),
        ],
      ),
    );
  }

  /// What is open without the one that is typed or changed here.
  int _balanceBefore(List<PersonView> people) {
    final id = _person?.id;
    final key = nameKey(_name.text);
    final now =
        people
            .where(
              (p) => id == null
                  ? nameKey(p.person.name) == key
                  : p.person.id == id,
            )
            .firstOrNull
            ?.balance ??
        0;
    final move = _move;
    return move == null
        ? now
        : now -
              balanceOf([
                DebtMove(kind: move.kind, amount: move.amount, day: move.day),
              ]);
  }
}

/// Says in plain words what saving does to the month and between the two.
class _Meaning extends StatelessWidget {
  const _Meaning({
    required this.kind,
    required this.amount,
    required this.countsInMonth,
    required this.goesTo,
    required this.name,
    required this.before,
    required this.format,
  });

  final DebtMoveKind kind;
  final int amount;
  final bool countsInMonth;

  /// Said when it is not the money of this month that changes.
  final String? goesTo;
  final String name;
  final int before;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    if (amount <= 0) return const SizedBox.shrink();
    final texts = Texts.of(context);
    final style = TextStyles.of(context).bodySoft;
    final money = format(amount);
    final after =
        before +
        balanceOf([DebtMove(kind: kind, amount: amount, day: Day(2000, 1, 1))]);
    final open = format(after.abs());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        // Otherwise the switch above says it.
        if (countsInMonth && goesTo != null)
          Balanced(child: Text(goesTo!, style: style))
        else if (countsInMonth)
          Balanced(
            child: MoneyText(
              switch (kind) {
                DebtMoveKind.lent => texts.debtLentHint(money),
                DebtMoveKind.gotBack => texts.debtGotBackHint(money),
                DebtMoveKind.borrowed => texts.debtBorrowedHint(money),
                DebtMoveKind.paidBack => texts.debtPaidBackHint(money),
              },
              strong: [money],
              style: style,
            ),
          ),
        if (name.isNotEmpty)
          Balanced(
            child: MoneyText(
              after == 0
                  ? texts.debtThenSettled(name)
                  : after > 0
                  ? texts.debtThenOwesYou(name, open)
                  : texts.debtThenYouOwe(name, open),
              strong: [if (after != 0) open],
              style: style,
            ),
          ),
      ],
    );
  }
}
