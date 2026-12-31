import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/goal_store.dart';
import '../../data/stores/ledger_store.dart';
import '../../data/stores/occasion_store.dart';
import '../../data/stores/settings_store.dart';
import '../../domain/calendar.dart';
import '../../domain/debts.dart';
import '../../domain/event_link.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/money.dart';
import '../../domain/models.dart';
import '../../domain/note_key.dart';
import '../../domain/occasions.dart';
import '../../domain/quick_line.dart';
import '../../domain/spending_history.dart';
import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/entry_hints.dart';
import '../../state/family.dart';
import '../../state/event_counter.dart';
import '../../state/goals.dart';
import '../../state/insights.dart';
import '../../state/layout.dart';
import '../../state/occasions.dart';
import '../../state/pay_bill.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../state/search.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/day_choice.dart';
import '../../ui/field_label.dart';
import '../../ui/goal_field.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/member_face.dart';
import '../../ui/keypad.dart';
import '../../ui/large_text.dart';
import '../../ui/line_field.dart';
import '../../ui/list_row.dart';
import '../../ui/money_card.dart';
import '../../ui/money_format.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/paid_or_planned.dart';
import 'amount_head.dart';
import 'category_cards.dart';
import 'category_grid.dart';
import 'entry_layout.dart';
import 'entry_questions.dart';
import 'expense_slip.dart';
import 'fading_end.dart';
import 'hint_row.dart';
import 'line_layout.dart';
import 'note_field.dart';
import 'open_bills.dart';
import 'option_bar.dart';
import 'occasion_choice.dart';

enum _Field { date, note, goal }

/// A new expense is typed in one line, such as "chai 20", which finds the amount
/// and the category. Those who prefer it type the amount on number keys and tap a
/// category. An existing expense always has those, and is saved with a button, so
/// that looking at it cannot change it.
class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({
    this.entryId,
    this.likeId,
    this.occasion = nowhere,
    this.askedNumber,
    this.builtIn,
    this.isSplit = false,
    super.key,
  });

  /// The expense to change.
  final String? entryId;

  /// The expense to add once more, today. Nothing is saved before Save.
  final String? likeId;

  /// The festival or wedding, and its cost, that a new expense is for.
  final OccasionPlace occasion;

  /// What the note is filled in from, see [AskedForms].
  final String? askedNumber;

  /// The built-in category that a new expense begins with.
  final String? builtIn;

  /// Asks right away who shares the bill.
  final bool isSplit;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> with SavesOnce {
  final _fields = GlobalKey();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  /// The one line. [_typed] and [_note] are read from it.
  final _line = TextEditingController();
  final _lineFocus = FocusNode();
  final _lineKey = GlobalKey();

  /// Whether the numbers in it could mean more than one thing.
  var _isUnclear = false;

  /// Whether all categories stand in place of the likely ones.
  var _showsAll = false;

  /// Number keys for this once, because the note has numbers of its own.
  var _needsKeys = false;

  bool get _isLine =>
      _hasDraft &&
      !_needsKeys &&
      !(ref.read(quickEntryProvider).value?.hasKeys ?? false);

  EntryRow? _entry;
  var _ready = false;

  /// What was typed, with `.` for decimals whatever the region uses. A key only
  /// redraws what listens to it.
  final _typed = ValueNotifier('');

  /// The amount was saved before and nobody has changed it here yet. The first
  /// digit then begins a new one: 350 that should be 530 would become 350,530.
  var _isSavedAmount = false;
  late Day _day = ref.read(todayProvider);
  String? _categoryId;

  /// The goal that pays, as far as it can.
  String? _goalId;

  /// Whether a goal was picked just now, rather than saved earlier.
  var _isGoalNew = false;

  /// What that goal pays for this expense already, less what came back to it.
  var _goalUsed = 0;

  /// Everything that came back. It goes to the goal first.
  var _cameBack = 0;

  /// How the bill is shared. What is typed is then the whole bill, or only the
  /// own share when somebody else paid.
  BillSplit? _split;

  /// The part of [typed] that is the user's own spending.
  int _ownOf(int typed) => _split?.of(typed)?.own ?? typed;

  /// Everything the app may suggest something about.
  ///
  /// Made at the start: a page that closes before it was drawn still disposes
  /// of it, and can no longer look anything up then.
  late final ValueNotifier<Typing> _typing;
  final _nudge = ValueNotifier(0);

  /// The keys make room for the categories. A tap on the amount brings them back.
  /// An expense that exists has its amount already.
  late var _isFolded = widget.entryId != null;

  /// While a tap is being dealt with, which can take a question or two.
  var _isBusy = false;

  late OccasionPlace _occasion = widget.occasion;

  /// Whom it is for, once somebody chose. Null for everyone.
  String? _memberId;
  var _isMemberChosen = false;

  /// Whom it is for: as chosen, or as the words say.
  String? get _member => _isMemberChosen
      ? _memberId
      : memberFor(
          _note.text,
          ref.read(facesProvider),
          ref.read(historyProvider).value,
        );

  void _setMember(String? id) => _change(() {
    _memberId = id;
    _isMemberChosen = true;
  });

  /// The open bills of [category], where that is paid by ticking them.
  Widget? _openBills(CategoryRow? category, EdgeInsets padding) {
    if (!_ready || _amount == 0 || !isPaidByBill(category)) return null;
    final month = ref
        .watch(monthDataProvider(ref.watch(currentPeriodProvider)))
        .value;
    if (month == null || !month.period.contains(_day)) return null;
    final bills = [
      for (final bill in month.fixed)
        if (bill.categoryId == category!.id) bill,
    ];
    final open = [
      for (final bill in bills)
        if (bill.status == FixedStatus.open && bill.fromGoal == 0) bill,
    ];
    // All are ticked, so this is something else.
    if (bills.isNotEmpty && open.isEmpty) return null;
    return OpenBills(
      bills: open,
      padding: padding,
      onTick: isSaving ? null : _payBill,
      onAdd: isSaving
          ? null
          : () => context.pushReplacement(
              '/bills/new',
              extra: (
                name: _note.text.trim(),
                amount: _amount,
                categoryId: category!.id,
              ),
            ),
    );
  }

  /// Null without a family, where nobody is asked.
  Widget? _faces(EdgeInsets padding) {
    final family = ref.watch(facesProvider);
    if (family.isEmpty || !_ready) return null;
    ref.watch(historyProvider);
    return Padding(
      padding: padding,
      child: SurfaceCard(
        margin: EdgeInsets.zero,
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Semantics(
          container: true,
          label: Texts.of(context).forWhom,
          child: FamilyFaces(
            family: family,
            chosen: _member,
            onChanged: isSaving ? null : _setMember,
          ),
        ),
      ),
    );
  }

  /// The goal that was chosen because it saves for [_occasion].
  String? _goalOfOccasion;

  /// The category of the cost that [_occasion] is about.
  String? _categoryOfCost;

  /// Whether somebody chose who pays. No goal pays by itself after that.
  var _isPayerChosen = false;

  static OccasionPlace _placeOf(EntryRow entry) =>
      (id: entry.occasionId, costId: entry.occasionItemId);

  /// Changes what it is for. The goal that saves for that pays, and it gets the
  /// category of the cost, unless somebody chose otherwise.
  Future<void> _setOccasion(OccasionPlace place, OccasionView? view) async {
    _change(() {
      _occasion = place;
      if (_entry == null) {
        final category = view?.costs
            .where((c) => c.id == place.costId)
            .firstOrNull
            ?.row
            .categoryId;
        if (_categoryId == null || _categoryId == _categoryOfCost) {
          _categoryId = category;
        }
        _categoryOfCost = category;
      }
      if (_goalOfOccasion != null && _goalId == _goalOfOccasion) _goalId = null;
      _goalOfOccasion = null;
    });
    final id = view?.goalId;
    if (id == null || _entry != null || _goalId != null || _isPayerChosen) {
      return;
    }
    final goal = await ref
        .read(goalStoreProvider)
        .one(id, ref.read(currentPeriodProvider));
    if (!mounted || _occasion != place || _goalId != null || _isPayerChosen) {
      return;
    }
    if (goal == null || goal.balance <= 0) return;
    _change(() {
      _goalId = _goalOfOccasion = id;
      _isGoalNew = true;
    });
  }

  /// How high the keyboard of the phone was last.
  var _keyboard = 0.0;

  /// How much of [amount] the chosen goal pays. An expense that is changed keeps
  /// its share, also when the goal has more by now, unless it paid everything.
  int _fromGoal(int amount) {
    final entry = _entry;
    final goalId = _goalId;
    if (goalId == null) return 0;
    final goal = _choices.where((g) => g.id == goalId).firstOrNull;
    final most = min(amount, max(goal?.available ?? 0, 0));
    return entry != null &&
            !_isGoalNew &&
            entry.goalId == goalId &&
            entry.fromGoal < entry.amount
        ? min(most, entry.fromGoal)
        : most;
  }

  List<GoalChoice> get _choices => payingGoals(
    ref.read(goalsProvider(ref.read(currentPeriodProvider))).value ?? const [],
    current: _entry?.goalId,
    chosen: _goalId,
    used: _goalUsed,
    back: _cameBack,
  );

  Map<String, AppIcon> get _goalIcons => {
    for (final view
        in ref.read(goalsProvider(ref.read(currentPeriodProvider))).value ??
            const <GoalView>[])
      view.goal.id: goalIcon(view.goal.type),
  };

  /// Fields that are normally hidden. Once one shows, it stays: a field must not
  /// vanish while its value is being changed back.
  final _shown = <_Field>{};

  /// Whether [field] shows, given that the user wants it by default or not. What
  /// says something out of the ordinary is never hidden.
  bool _shows(_Field field, {required bool isWanted, required bool isSet}) {
    if (isSet || _entry != null) _shown.add(field);
    return isWanted || _shown.contains(field);
  }

  /// A half-typed expense is kept only for the page that is opened to type one.
  bool get _hasDraft => widget.entryId == null && widget.likeId == null;

  /// What Event Counter asked for. Such a page can lie on top of an ordinary one,
  /// so it keeps its draft apart, under this name.
  late final String? _asked = switch (ref.read(
    askedFormsProvider,
  )[widget.askedNumber]) {
    ExpenseWish(:final name) => name,
    _ => null,
  };

  Future<void> _storeDraft(Map<String, Object?>? draft) => switch (_asked) {
    final name? => _settings.setAskedDraft(name, draft),
    null => _settings.setEntryDraft(draft),
  };

  /// Nothing that another app asked for is saved without the button.
  bool get _savesWithButton =>
      !_hasDraft ||
      _asked != null ||
      (ref.read(quickEntryProvider).value?.hasSaveButton ?? false);

  Typing get _now => (
    amount: _amount,
    note: _note.text,
    day: _day,
    categoryId: _chosenId,
    hasGoal: _goalId != null || _split != null,
    // In the line, how the note goes on only matters until there is an amount.
    isNoteOpen: _isLine
        ? _lineFocus.hasFocus && _amount == 0 && !_isUnclear
        : _noteFocus.hasFocus,
    hasButton: _savesWithButton,
  );

  /// The category that was chosen, or that the line says.
  String? get _chosenId =>
      _categoryId ??
      (_isLine
          ? ref.read(lineCategoryProvider(noteKey(_note.text))).category?.id
          : null);

  void _tell() => _typing.value = _now;

  /// Changes something other than the amount.
  void _change(VoidCallback change) {
    setState(change);
    _tell();
  }

  void _type(String typed) {
    final before = _amount;
    _typed.value = typed;
    // The rest of the page only depends on whether there is an amount, and on
    // the shares of a goal and of others.
    if (before > 0 != _amount > 0 || _goalId != null || _split != null) {
      setState(() {});
    }
    _tell();
  }

  @override
  void initState() {
    super.initState();
    // Read now, because the app may be locked by the time it is needed.
    _settings = ref.read(settingsStoreProvider);
    _note.addListener(_tell);
    _noteFocus.addListener(() => _change(() {}));
    _lineFocus.addListener(
      () => _change(() {
        if (_lineFocus.hasFocus) _showsAll = false;
      }),
    );
    _lifecycle = AppLifecycleListener(
      onHide: _keepDraft,
      onShow: () => WidgetsBinding.instance.addPostFrameCallback((_) {
        // Gone when the app locked meanwhile. The draft is then still needed.
        if (mounted && _hasDraft) _storeDraft(null).ignore();
      }),
    );
    _typing = ValueNotifier(_now);
    _open();
    if (widget.isSplit) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _once(_pickSplit);
      });
    }
  }

  late final SettingsStore _settings;
  late final AppLifecycleListener _lifecycle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // The back button of the phone closes the keyboard and leaves the field
    // waiting for more. The keypad is back then, so the note is done.
    if (_keyboard > 0 && keyboard == 0 && _noteFocus.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _noteFocus.unfocus();
      });
    }
    _keyboard = keyboard;
  }

  /// Locking removes this page. A half-typed expense comes back afterwards.
  void _keepDraft() {
    if (!_hasDraft || isSaving) return;
    if (_typed.value.isEmpty && _note.text.trim().isEmpty) return;
    // Nobody is there any more to be told if it fails.
    _storeDraft({
      'typed': _typed.value,
      'day': '$_day',
      'note': _note.text,
      'goal': _goalId,
      'isPayerChosen': _isPayerChosen,
      'category': _categoryId,
      'occasion': _occasion.id,
      'cost': _occasion.costId,
      'openedFor': widget.occasion.id,
      'openedForCost': widget.occasion.costId,
      'split': _split?.toJson(),
      'member': _memberId,
      'isMemberChosen': _isMemberChosen,
    }).ignore();
  }

  Future<void> _open() async {
    try {
      await _load();
    } on Object {
      if (!mounted) return;
      if (_hasDraft) {
        // Only the draft is missing.
        _change(() => _ready = true);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Texts.of(context).readFailedTitle)),
      );
      closeSheet(context);
    }
  }

  Future<void> _load() async {
    if (widget.entryId case final id?) {
      final store = ref.read(ledgerStoreProvider);
      final debts = ref.read(debtStoreProvider);
      final entry = await store.entry(id);
      if (!mounted) return;
      if (entry == null) {
        closeSheet(context);
        return;
      }
      _cameBack = await store.cameBackFor(entry.id);
      final owed = await debts.sharesOf(entry.id);
      if (!mounted) return;
      _entry = entry;
      _split = BillSplit.fromSaved(entry.amount, owed);
      _typed.value = _typedFrom(
        SplitParts(own: entry.amount, owed: owed).typed,
      );
      _isSavedAmount = true;
      _day = entry.day;
      _categoryId = entry.categoryId;
      _note.text = entry.note;
      _goalId = entry.goalId;
      _goalUsed = max(entry.fromGoal - _cameBack, 0);
      _occasion = _placeOf(entry);
      _memberId = entry.memberId;
      _isMemberChosen = true;
    } else if (widget.likeId case final id?) {
      final like = await ref.read(activityStoreProvider).toAddAgain(id);
      if (!mounted) return;
      if (like == null) {
        closeSheet(context);
        return;
      }
      _typed.value = _typedFrom(like.amount);
      _isSavedAmount = true;
      _categoryId = like.categoryId;
      _note.text = like.note;
      _memberId = like.memberId;
      _isMemberChosen = true;
    } else {
      final asked = _asked;
      if (asked != null) {
        _note.text = asked;
        _fillLine();
      }
      final draft = asked == null
          ? await _settings.takeEntryDraft()
          : await _settings.takeAskedDraft(asked);
      if (!mounted) return;
      // Someone who is that quick has begun with something else.
      if (draft != null &&
          _typed.value.isEmpty &&
          (!_isLine || _note.text == (asked ?? ''))) {
        _typed.value = draft['typed']! as String;
        _day = Day.parse(draft['day']! as String);
        _note.text = draft['note']! as String;
        _goalId = draft['goal'] as String?;
        _categoryId = draft['category'] as String?;
        _split = BillSplit.fromJson(draft['split']);
        _isPayerChosen = draft['isPayerChosen'] == true;
        _memberId = draft['member'] as String?;
        _isMemberChosen = draft['isMemberChosen'] == true;
        _fillLine();
        // A page that was opened for something else since then is for that.
        final openedFor = (
          id: draft['openedFor'] as String?,
          costId: draft['openedForCost'] as String?,
        );
        if (widget.occasion == nowhere || widget.occasion == openedFor) {
          _occasion = (
            id: draft['occasion'] as String?,
            costId: draft['cost'] as String?,
          );
        }
      }
      if (_occasion.id case final id?) {
        // One that was to pay by itself is looked up again.
        if (!_isPayerChosen) _goalOfOccasion = _goalId;
        final view = await ref.read(occasionStoreProvider).one(id);
        if (!mounted) return;
        // Gone meanwhile.
        if (view == null) _occasion = nowhere;
        await _setOccasion(_occasion, view);
        if (!mounted) return;
      }
      if (widget.builtIn case final key?) _categoryId ??= 'builtin-$key';
    }
    _change(() {
      _ready = true;
    });
  }

  String get _currencySign {
    final (:before, :after) = ref.read(moneyFormatProvider).signAround;
    return before.trim().isEmpty ? after.trim() : before.trim();
  }

  /// Writes what is known into the line. A note that would be read as something
  /// else gets the number keys, which keep the two apart.
  void _fillLine() {
    final format = ref.read(moneyFormatProvider);
    final line = quickLineOf(
      amount: _amount,
      note: _note.text,
      currency: format.currency,
      sign: _currencySign,
      exponent: format.exponent,
      decimalSeparator: format.decimalSeparator,
      groupSeparator: format.groupSeparator,
    );
    if (line == null) {
      _needsKeys = true;
    } else {
      _writeLine(line);
    }
  }

  void _writeLine(String line) {
    _isUnclear = false;
    _line.value = TextEditingValue(
      text: line,
      selection: TextSelection.collapsed(offset: line.length),
    );
  }

  /// After every key.
  void _readLine(String line) {
    if (isSaving) return;
    final format = ref.read(moneyFormatProvider);
    final read = parseQuickLine(
      line,
      currency: format.currency,
      sign: _currencySign,
      exponent: format.exponent,
      decimalSeparator: format.decimalSeparator,
      groupSeparator: format.groupSeparator,
    );
    _change(() {
      _isUnclear = read.isUnclear;
      _note.text = read.note;
      _typed.value = switch (read.amount) {
        final amount? => _typedFrom(amount),
        null => '',
      };
      // What was chosen belonged to what stood there.
      if (line.trim().isEmpty) {
        _categoryId = _categoryOfCost;
        _isMemberChosen = false;
      }
    });
  }

  /// The large key of the keyboard saves what is complete.
  void _lineDone(CategoryRow? category) {
    if (_asked != null) {
      _lineFocus.unfocus();
    } else if (_amount > 0 && category != null) {
      _add(category);
    } else if (_amount == 0) {
      _nudge.value++;
    } else {
      // The categories are what is left to do.
      _lineFocus.unfocus();
    }
  }

  /// Changes between the line and the number keys, for good.
  void _useKeys(bool hasKeys) {
    _settings.changeQuickEntry((now) => now.change(hasKeys: hasKeys)).ignore();
    _change(() {
      _needsKeys = false;
      _isFolded = false;
      _showsAll = false;
      if (hasKeys) return;
      _fillLine();
      if (_needsKeys) {
        // As it stands. The card shows how it is read.
        _needsKeys = false;
        _writeLine('${_note.text.trim()} ${_typed.value}'.trim());
        _readLine(_line.text);
      }
    });
    if (hasKeys) FocusManager.instance.primaryFocus?.unfocus();
  }

  int get _exponent => ref.read(moneyFormatProvider).exponent;

  String _typedFrom(int minor) {
    final size = pow10(_exponent);
    final fraction = minor % size;
    return fraction == 0
        ? '${minor ~/ size}'
        : '${minor ~/ size}.${'$fraction'.padLeft(_exponent, '0')}';
  }

  int _amountOf(String typed) =>
      parseMinor(typed, exponent: _exponent, groupSeparator: '') ?? 0;

  int get _amount => _amountOf(_typed.value);

  @override
  void dispose() {
    _lifecycle.dispose();
    _typed.dispose();
    _typing.dispose();
    _nudge.dispose();
    _note.dispose();
    _noteFocus.dispose();
    _line.dispose();
    _lineFocus.dispose();
    super.dispose();
  }

  void _press(String key) {
    if (isSaving) return;
    var next = _isSavedAmount && key != '<' ? '' : _typed.value;
    if (key == '<') {
      if (next.isNotEmpty) next = next.substring(0, next.length - 1);
    } else if (key == '.') {
      if (_exponent == 0 || next.contains('.')) return;
      next = next.isEmpty ? '0.' : '$next.';
    } else {
      next = next == '0' ? key : '$next$key';
      if (parseMinor(next, exponent: _exponent, groupSeparator: '') == null) {
        return;
      }
    }
    HapticFeedback.selectionClick();
    _noteFocus.unfocus();
    if (_isSavedAmount) setState(() => _isSavedAmount = false);
    _type(next);
  }

  Future<void> _pickDay(Day today) async {
    final picked = await pickDayAround(context, today, from: _day);
    if (picked != null && mounted) _change(() => _day = picked);
  }

  Future<void> _pickPayer(MoneyFormat format) async {
    final payer = await askPayer(
      context,
      choices: _choices,
      icons: _goalIcons,
      chosen: _goalId,
      format: format.isHidden ? null : format,
    );
    if (payer == null || !mounted) return;
    _change(() {
      _goalId = payer.id;
      _isGoalNew = true;
      _isPayerChosen = true;
      _goalOfOccasion = null;
    });
  }

  Future<void> _pickSplit() async {
    final answer = await askSplit(
      context,
      typed: _amount,
      split: _split,
      onOnlyLend: _entry != null
          ? null
          : () {
              Navigator.pop(context);
              context.pushReplacement('/people/move/new');
            },
    );
    if (answer == null || !mounted) return;
    _typed.value = _typedFrom(answer.typed);
    _change(() {
      _split = answer.split;
      if (_isLine) _fillLine();
    });
  }

  /// What others owe for a bill of [typed]. Null when it cannot be shared like
  /// that, because it was made smaller since.
  List<OwedPart>? _owedFor(int typed) =>
      _split == null ? const [] : _split!.of(typed)?.owed;

  @override
  String? describeError(Object error) =>
      error is MoreCameBackException ? Texts.of(context).expenseTooSmall : null;

  /// Deals with one tap at a time, so that no question is asked twice.
  Future<void> _once(Future<void> Function() action) async {
    if (_isBusy || isSaving) return;
    _isBusy = true;
    _noteFocus.unfocus();
    _lineFocus.unfocus();
    try {
      await action();
    } finally {
      _isBusy = false;
    }
  }

  /// A tap in the grid, or on a category that was suggested.
  void _tapped(CategoryRow category) {
    if (_savesWithButton) {
      HapticFeedback.selectionClick();
      _change(() => _categoryId = category.id);
    } else if (_amount == 0) {
      HapticFeedback.lightImpact();
      _nudge.value++;
      if (_isFolded) setState(() => _isFolded = false);
    } else {
      _add(category);
    }
  }

  /// A tap on a category below the line. One for a new word saves at once.
  void _tappedBelowLine(CategoryRow category) {
    if (_amount == 0) {
      HapticFeedback.lightImpact();
      _nudge.value++;
      return;
    }
    if (!_savesWithButton) return _add(category);
    HapticFeedback.selectionClick();
    // Its bills are below, where the keyboard would be.
    if (isPaidByBill(category)) _lineFocus.unfocus();
    _change(() {
      _categoryId = category.id;
      _showsAll = false;
    });
  }

  void _add(CategoryRow category) => _once(() async {
    var amount = _amount;
    if (_owedFor(amount) == null) return _pickSplit();
    // A bill with friends is a purchase, whatever it was paid with.
    if (category.builtIn == 'cardBill' && _split == null) {
      final rest = await _askCard();
      if (rest == null || !mounted) return;
      amount = rest;
    }
    if (amount > 0) {
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final data = await ref
          .read(ledgerStoreProvider)
          .month(calendar.containing(_day), calendar);
      if (!mounted) return;
      // No money of the user was missing for what a friend paid.
      final when = _split is SomeonePaid
          ? (go: true, at: null)
          : await whenSpent(context, data, _day);
      if (!when.go || !mounted) return;
      return saveOnce(() => _saveNew(category, amount, data, when.at));
    }
    _sayNothingAdded();
    closeSheet(context);
  });

  /// What is left of a card bill, or null when the question was closed.
  Future<int?> _askCard() async {
    final logged = await askLogged(
      context,
      bill: _amount,
      format: ref.read(moneyFormatProvider),
    );
    return logged == null ? null : _amount - logged;
  }

  void _sayNothingAdded() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(Texts.of(context).cardNothing)));

  Future<void> _saveNew(
    CategoryRow category,
    int typed,
    MonthData month,
    int? recordedAt,
  ) async {
    final amount = _ownOf(typed);
    final owed = _owedFor(typed)!;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final actions = ref.read(suggestionActionsProvider);
    final shown = ref.read(shownPeriodProvider);
    final note = _note.text.trim();
    final calendar = await ref.read(settingsStoreProvider).calendar();
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    // Before it is saved, or it would find itself.
    final there = actions.repeated(
      month,
      amount: amount,
      note: note,
      categoryId: category.id,
      day: _day,
      hasGoal: _goalId != null,
    );
    final id = await store.addEntry(
      amount: amount,
      day: _day,
      calendar: calendar,
      categoryId: category.id,
      note: note,
      recordedAt: recordedAt,
      goalId: _goalId,
      fromGoal: _fromGoal(amount),
      occasion: _occasion.id == null ? null : _occasion,
      owed: owed,
      memberId: _member,
    );
    HapticFeedback.lightImpact();
    if (!mounted) return;
    final period = calendar.containing(_day);
    final name = categoryName(
      texts,
      name: category.name,
      builtIn: category.builtIn,
    );
    var saved = category.builtIn == 'cash'
        ? texts.cashSaved(format(amount))
        : period == shown
        ? texts.savedExpense(format(amount), name)
        : texts.savedExpenseIn(
            format(amount),
            name,
            monthName(context, period),
          );
    if (owed.isNotEmpty) {
      final lent = SplitParts(own: amount, owed: owed).lent;
      saved = lent > 0
          ? texts.splitSavedLent(saved, format(lent))
          : texts.splitSavedOwed(saved, owed.first.name, format(-lent));
    }
    showUndo(
      messenger,
      texts,
      there == null
          ? saved
          : repeatedText(context, there, format, saved: saved),
      () => store.deleteEntry(id),
      other: there == null
          ? null
          : (
              label: texts.suggestionsStop,
              onPressed: () => _stopTwice(messenger, texts, actions),
            ),
    );
  }

  /// From the message, so this page has closed by then.
  static Future<void> _stopTwice(
    ScaffoldMessengerState messenger,
    Texts texts,
    SuggestionActions actions,
  ) async {
    try {
      final undo = await actions.stop({SuggestionKind.twice});
      showUndo(messenger, texts, texts.suggestionsStopped, undo);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    }
  }

  Future<void> _update(EntryRow entry, int typed) async {
    final amount = _ownOf(typed);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(suggestionActionsProvider);
    final store = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final owedBefore = await ref.read(debtStoreProvider).sharesOf(entry.id);
    final place = _occasion == _placeOf(entry) ? null : _occasion;
    final before = await store.entry(entry.id) ?? entry;
    await store.updateEntry(
      entry.id,
      amount: amount,
      day: _day,
      calendar: calendar,
      // Kept as it is when its category is no longer offered.
      categoryId: _categoryId,
      note: _note.text.trim(),
      goalId: _goalId,
      fromGoal: _fromGoal(amount),
      occasion: place,
      owed: _owedFor(typed),
      memberId: Value(_member),
    );
    final MoreToMove? more;
    try {
      more = await actions.moreToMove(entry);
    } on Object {
      // The expense itself is saved, and this was only an offer.
      return;
    }
    if (!mounted) return;
    if (more == null) {
      final after = await store.entry(entry.id);
      if (after == null || !mounted) return;
      final category = ref
          .read(allCategoriesProvider)
          .value
          ?.where((c) => c.id == after.categoryId)
          .firstOrNull;
      showUndo(
        messenger,
        texts,
        texts.savedExpense(
          ref.read(moneyFormatProvider)(after.amount),
          categoryName(texts, name: category?.name, builtIn: category?.builtIn),
        ),
        () => store.updateEntry(
          before.id,
          amount: before.amount,
          day: before.day,
          calendar: calendar,
          categoryId: before.categoryId,
          note: before.note,
          goalId: before.goalId,
          fromGoal: before.fromGoal,
          occasion: place == null ? null : _placeOf(before),
          owed: owedBefore,
          memberId: Value(before.memberId),
        ),
      );
      return;
    }
    final categories = {
      for (final category
          in ref.read(allCategoriesProvider).value ??
              ref.read(categoriesProvider).value ??
              const <CategoryRow>[])
        category.id: category,
    };
    final to = categories[more.to];
    showOffer(
      messenger,
      moreToMoveText(context, more, categories, today: ref.read(todayProvider)),
      label: texts.moveThemToo(more.ids.length),
      failed: texts.saveFailed,
      isLong: true,
      onPressed: () async {
        final done = await actions.moveToo(more!);
        if (done == null) return;
        showUndo(
          messenger,
          texts,
          texts.movedTogether(
            done.moved,
            categoryName(texts, name: to?.name, builtIn: to?.builtIn),
          ),
          done.undo,
        );
      },
    );
  }

  Future<void> _delete(EntryRow entry) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final debts = ref.read(debtStoreProvider);
    final wasSplit = await debts.isSplit(entry.id);
    final before = {
      if (wasSplit)
        for (final p in await debts.all()) p.person.id: p.balance,
    };
    final ids = await store.deleteEntry(entry.id);
    // What was paid back for it is another move, and is open now by itself.
    final wasPaidBack =
        wasSplit &&
        (await debts.all()).any((p) {
          final old = before[p.person.id] ?? 0;
          return p.balance != 0 && p.balance != old && p.balance * old <= 0;
        });
    showUndo(
      messenger,
      texts,
      wasPaidBack
          ? texts.splitDeletedPaid
          : wasSplit
          ? texts.splitDeleted
          : ids.length > 1
          ? texts.deletedWithBack
          : texts.deletedExpense,
      () => store.restoreEntries(ids),
    );
  }

  // What the app suggested

  void _takeNote(String note) {
    _note.text = note;
    if (_isLine) {
      // Goes on with the amount.
      _change(_fillLine);
    } else {
      _noteFocus.unfocus();
    }
    HapticFeedback.selectionClick();
  }

  /// Ticks a bill that is counted already, instead of adding an expense.
  void _payBill(FixedItemRow bill) => _once(() async {
    final amount = _amount;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(suggestionActionsProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final data = await ref
        .read(ledgerStoreProvider)
        .month(ref.read(currentPeriodProvider), calendar);
    if (!mounted) return;
    final when = await whenPaid(context, data, bill, ref.read(todayProvider));
    if (!when.go || !mounted) return;
    await saveOnce(() async {
      final undo = await actions.tick(bill, amount: amount, at: when.at);
      HapticFeedback.lightImpact();
      showUndo(messenger, texts, texts.billTicked(bill.name), undo);
    });
  });

  void _takeUsual(UsualChip chip) {
    final amount = chip.usual.amount;
    _note.text = chip.usual.label;
    HapticFeedback.selectionClick();
    // A hidden amount would be shown in large digits.
    if (amount == null || ref.read(moneyFormatProvider).isHidden) {
      if (_isLine) _change(_fillLine);
      return;
    }
    _type(_typedFrom(amount));
    if (_isLine && _asked == null) {
      _change(_fillLine);
      _add(chip.category);
    } else if (_savesWithButton) {
      _change(() => _categoryId = chip.category.id);
    } else {
      _add(chip.category);
    }
  }

  /// Makes the payment of a bill out of the expense, and remembers whose it is.
  Future<void> _linkBill(EntryRow entry) async {
    final texts = Texts.of(context);
    final format = ref.read(moneyFormatProvider);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final settings = ref.read(settingsStoreProvider);
    final name = entry.note.trim();
    final bill = await showDialog<FixedItemRow>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(texts.paysBillWhich),
        children: [
          if (name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(texts.paysBillBody(name)),
            ),
          for (final item in ref.read(_openBillsProvider(entry.monthId)))
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.pop(context, item),
              child: Text('${item.name}, ${format(item.planned)}'),
            ),
        ],
      ),
    );
    if (bill == null || !mounted) return;
    await saveOnce(() async {
      final undo = await store.payWithEntry(billId: bill.id, entryId: entry.id);
      if (undo == null) throw StateError('They no longer fit');
      final key = noteKey(name);
      final before = (await settings.payeeBills())[key];
      if (key.isNotEmpty) await settings.linkPayee(key, bill.seriesId);
      showUndo(messenger, texts, texts.billTicked(bill.name), () async {
        await store.undoPayWithEntry(undo);
        if (key.isNotEmpty) await settings.linkPayee(key, before);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final calendar = ref.watch(calendarProvider).value;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    // Only watched, so that [_choices] is up to date.
    ref.watch(goalsProvider(ref.watch(currentPeriodProvider)));
    // Moving some of these to another category names both.
    ref.watch(allCategoriesProvider);
    final prefs = ref.watch(quickEntryProvider).value ?? const QuickEntry();
    // What is suggested depends on whether a button saves.
    ref.listen(quickEntryProvider, (_, _) => _tell());
    // A page that was left open for a day is for the new one, as long as nothing
    // was typed. One to add again is always for today.
    ref.listen(todayProvider, (before, today) {
      final isUntouched =
          widget.likeId != null ||
          _typed.value.isEmpty && _note.text.trim().isEmpty;
      if (widget.entryId == null && isUntouched && _day == before) {
        _change(() => _day = today);
      }
    });
    if (widget.entryId != null) {
      final entry = _entry;
      // Undo changes it from outside, and so does the other half of it.
      ref.listen(historyProvider, (_, _) {
        if (!_isBusy && _ready) unawaited(_reload());
      });
      if (entry == null || calendar == null) {
        return ColoredBox(color: Palette.of(context).background);
      }
      return _slipBuild(
        texts: texts,
        format: format,
        entry: entry,
        calendar: calendar,
      );
    }
    final knowsHow = ref.watch(quickEntryProvider.select((q) => !q.isLoading));
    if (calendar == null || !knowsHow || (!_ready && !_hasDraft)) {
      return EntryLayout(
        title: texts.add,
        head: const SizedBox(height: 160),
        fields: const SizedBox(height: 500, width: double.infinity),
        keypad: const SizedBox(),
      );
    }

    final today = ref.watch(todayProvider);
    final choices = _choices;
    final period = calendar.containing(_day);
    // Where it goes without saying: the month on the screen, or for an expense
    // that exists, its own.
    final usual = ref.watch(shownPeriodProvider);
    final hasDate = _shows(
      _Field.date,
      isWanted: prefs.hasDate,
      isSet: _day != today || period != usual,
    );
    final hasNote = _shows(
      _Field.note,
      isWanted: prefs.hasNote,
      isSet: _note.text.isNotEmpty,
    );
    final hasGoal =
        choices.isNotEmpty &&
        _shows(_Field.goal, isWanted: prefs.hasGoal, isSet: _goalId != null);
    final hidden = [
      if (!hasDate) _Field.date,
      if (!hasNote) _Field.note,
      if (!hasGoal && choices.isNotEmpty) _Field.goal,
    ];
    if (_isLine) {
      return _lineBuild(
        texts: texts,
        format: format,
        categories: categories,
        prefs: prefs,
        hasDate: hasDate,
        hasGoal: hasGoal,
        choices: choices,
        goesTo: period == usual
            ? null
            : texts.goesToMonth(monthName(context, period)),
      );
    }
    final hasButton = _savesWithButton;
    final chosen = categories.where((c) => c.id == _categoryId).firstOrNull;
    final hasAmount = _amount > 0;
    final canSave = hasAmount && !isSaving;
    final isCompact = EntryLayout.isCompact(context, hasButton: hasButton);
    final isBeside = EntryLayout.isBeside(context);
    final goal = choices.where((g) => g.id == _goalId).firstOrNull;
    // On a small phone it would leave no room for the categories. The row for
    // hints then says it, and the button above opens it.
    final isShort = EntryLayout.isShort(context);
    final split = _split;
    final planned = hasButton || !hasAmount
        ? null
        : categories.where((c) => c.id == _categoryOfCost).firstOrNull;
    final splitRow = split == null
        ? null
        : _PageRow(
            icon: AppIcon.split,
            tint: MoneyTint.neutral,
            title: switch (split) {
              IPaid(:final names) => texts.splitPaidFor(names.join(', ')),
              SomeonePaid(:final name) => texts.splitPaidBy(name),
            },
            details: _splitText(texts, format, split),
            onTap: () => _once(_pickSplit),
          );

    final goalRow = goal == null
        ? null
        : _PageRow(
            tint: MoneyTint.saving,
            icon: _goalIcons[goal.id] ?? AppIcon.flag,
            title: texts.paidFrom(goal.name),
            // Said before saving, because the rest comes out of the month.
            details: _shareText(texts, format),
            onTap: () => _pickPayer(format),
          );
    // Below each other they would push the categories out of sight.
    final isFolded =
        [
          goalRow != null,
          splitRow != null,
          _occasion.id != null,
        ].where((isThere) => isThere).length >
        1;
    final sidePadding = EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16);
    OccasionChoice occasionChoice({bool isInRow = false}) => OccasionChoice(
      place: _occasion,
      isNew: true,
      isInRow: isInRow,
      padding: isInRow ? EdgeInsets.zero : sidePadding,
      onChanged: isSaving ? null : _setOccasion,
    );

    return EntryLayout(
      title: texts.add,
      actions: [
        // A third button would leave no room for the title of a small phone. The
        // last one makes way for it.
        if (!hasGoal || hidden.isEmpty)
          IconButton(
            onPressed: isSaving ? null : () => _once(_pickSplit),
            icon: const LineIcon(AppIcon.people),
            color: _split == null ? null : Palette.of(context).link,
            tooltip: texts.splitBill,
          ),
        if (hasGoal)
          IconButton(
            onPressed: () => _pickPayer(format),
            icon: const LineIcon(AppIcon.flag),
            color: goal == null ? null : Palette.of(context).savingInk,
            tooltip: texts.payFromGoal,
          ),
        if (hidden.isNotEmpty)
          IconButton(
            onPressed: () => setState(() => _shown.addAll(hidden)),
            icon: const LineIcon(AppIcon.dots),
            tooltip: texts.more,
          ),
      ],
      head: GestureDetector(
        // Back to the keypad.
        onTap: () {
          _noteFocus.unfocus();
          if (_isFolded) setState(() => _isFolded = false);
        },
        excludeFromSemantics: !_isFolded,
        child: Stack(
          children: [
            AmountHead(
              typed: _typed,
              amountOf: _amountOf,
              fromGoalOf: (typed) => _fromGoal(_ownOf(typed)),
              partsOf: _split?.of,
              day: _day,
              nudge: _nudge,
              keys: _isSavedAmount ? AmountKeys.replacing : AmountKeys.typing,
              goal: goal?.name,
              categoryId: hasButton ? _categoryId : null,
              goesTo: period == usual
                  ? null
                  : texts.goesToMonth(monthName(context, period)),
              isCompact: EntryLayout.hasSmallAmount(
                context,
                hasButton: hasButton,
              ),
              isShort: isShort,
              amountRoom: isBeside
                  ? 36
                  : _hasDraft
                  ? 28
                  : 0,
            ),
            // On its side the buttons of the title are there.
            if (_hasDraft && !isBeside)
              PositionedDirectional(
                top: 0,
                end: 2,
                child: IconButton(
                  onPressed: () => _useKeys(false),
                  icon: const LineIcon(AppIcon.pencil, size: 21),
                  tooltip: texts.typeLine,
                ),
              ),
          ],
        ),
      ),
      fields: Column(
        key: _fields,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasDate || hasNote)
            _DayAndNote(
              isNoteOpen: _noteFocus.hasFocus,
              isCompact: isCompact,
              day: !hasDate
                  ? null
                  : DayChoice(
                      day: _day,
                      today: today,
                      onChanged: (day) => _change(() => _day = day),
                      onOther: () => _pickDay(today),
                    ),
              note: !hasNote
                  ? null
                  : NoteField(controller: _note, focus: _noteFocus),
            ),
          if (isFolded)
            _Facts(
              padding: sidePadding,
              children: [
                if (_ready) occasionChoice(isInRow: true),
                if (goalRow != null)
                  _FactChip(
                    icon: goalRow.icon,
                    text: _goalChipText(texts, format, goal!.name),
                    onTap: goalRow.onTap,
                  ),
                if (splitRow != null)
                  _FactChip(
                    icon: splitRow.icon,
                    // The row for hints has the shares where this is short.
                    text: isShort
                        ? splitRow.title
                        : splitRow.details ?? splitRow.title,
                    onTap: splitRow.onTap,
                  ),
              ],
            )
          else ...[
            ?goalRow,
            if (_ready) occasionChoice(),
            if (!isShort) ?splitRow,
          ],
          SizedBox(height: isCompact ? 1 : 3),
          if (!_ready)
            const SizedBox(height: 48)
          else
            Row(
              children: [
                Expanded(
                  child: HintRow(
                    typing: _typing,
                    sentence: isShort && hasAmount && split != null
                        ? _splitText(texts, format, split)!
                        : hasButton
                        ? texts.pickCategory
                        : hasAmount
                        ? texts.chooseCategory
                        : texts.typeAmount,
                    // The shares are said nowhere else on such a small phone.
                    planned: isShort && split != null ? null : planned,
                    plannedFor: _costName,
                    onNote: _takeNote,
                    onBill: _payBill,
                    onCategory: _tapped,
                    onUsual: _takeUsual,
                  ),
                ),
                // The way back to the line, in words, as the line offers the
                // keys. Once something is typed the pencil above is enough.
                if (_hasDraft &&
                    !hasAmount &&
                    // A note brings suggestions, which need the whole row.
                    _note.text.trim().isEmpty &&
                    // Where both fit. The pencil is always there.
                    widthOfText(
                              context,
                              hasButton ? texts.pickCategory : texts.typeAmount,
                              TextStyles.of(context).label,
                            ) +
                            widthOfText(
                              context,
                              texts.typeLine,
                              TextStyles.of(context).linkText,
                            ) +
                            76 <=
                        MediaQuery.widthOf(context))
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: LinkButton(
                          texts.typeLine,
                          icon: AppIcon.pencil,
                          onPressed: () => _useKeys(false),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          SizedBox(height: isCompact ? 0 : 3),
          ?_faces(
            EdgeInsets.fromLTRB(sidePadding.left, 0, sidePadding.right, 6),
          ),
          if (hasButton) ?_openBills(chosen, sidePadding.copyWith(bottom: 6)),
          CategoryGrid(
            categories: categories,
            columns: prefs.columns,
            isCompact: isCompact,
            isReady: (hasButton || hasAmount) && !isSaving,
            selected: hasButton ? _categoryId ?? '' : _categoryOfCost,
            onTap: isSaving ? null : _tapped,
            onNew: () => context.push('/categories/new'),
          ),
        ],
      ),
      keypad: Keypad(
        decimal: _exponent == 0 ? null : format.decimalSeparator,
        onPress: _press,
        eraseOnLeft: prefs.isLeftHanded,
        isLow: EntryLayout.hasLowKeys(context, hasButton),
      ),
      message: saveError,
      isKeypadFolded: _isFolded,
      onScroll: canSave && hasButton && !_isFolded
          ? () => setState(() => _isFolded = true)
          : null,
      button: !hasButton
          ? null
          : canSave && chosen == null && !isBeside && !_isFolded
          ? MainButton(
              texts.pickCategory,
              onPressed: () => setState(() => _isFolded = true),
            )
          : MainButton(
              texts.save,
              onPressed: !canSave
                  ? null
                  : chosen == null
                  ? null
                  : () => _add(chosen),
            ),
    );
  }

  /// An expense that exists, as a slip. Each change is saved at once, and the page
  /// stays for the next one.
  Widget _slipBuild({
    required Texts texts,
    required MoneyFormat format,
    required EntryRow entry,
    required MonthCalendar calendar,
  }) {
    final category = (ref.watch(allCategoriesProvider).value ?? const [])
        .where((c) => c.id == entry.categoryId)
        .firstOrNull;
    final categoryTitle = category == null
        ? texts.noCategory
        : categoryName(texts, name: category.name, builtIn: category.builtIn);
    final split = _split;
    final choices = _choices;
    final goal = choices.where((g) => g.id == _goalId).firstOrNull;
    final events = ref.watch(occasionsProvider).value ?? const <OccasionView>[];
    final event = events.where((e) => e.id == _occasion.id).firstOrNull;
    final offersEvent = events.any((e) => !e.isDone);
    final paysBill =
        (ref.watch(_mayPayBillProvider(entry)).value ?? false) &&
        ref.watch(_openBillsProvider(entry.monthId)).isNotEmpty;
    final face = ref
        .watch(facesProvider)
        .where((f) => f.id == entry.memberId)
        .firstOrNull;
    final note = entry.note.trim();
    final isBusy = isSaving || !_ready;
    VoidCallback? tap(Future<void> Function() then) =>
        isBusy ? null : () => _once(then);
    final at = DateTime.fromMillisecondsSinceEpoch(entry.createdAt);
    final more = [
      if (choices.isNotEmpty && goal == null)
        (texts.payFromGoal, () => _once(() => _pickGoal(format))),
      if (offersEvent && event == null)
        (texts.occasionForAny, () => _once(_pickEvent)),
      if (paysBill) (texts.paysBill, () => _once(() => _linkBill(entry))),
    ];
    final like = [
      ?_likeIt(entry, calendar, categoryTitle),
      ?_before(texts, entry),
    ];
    return ExpenseSlip(
      icon: categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
      name: note.isEmpty ? categoryTitle : note,
      when: [
        fullDate(context, entry.day),
        // Only then its time says when it was.
        if (Day.of(at) == entry.day)
          timeName(context, hour: at.hour, minute: at.minute),
      ].join(', '),
      // The whole bill, and below it who has which part of it.
      amount: split == null ? entry.amount : _amount,
      format: format,
      details: split == null ? null : _splitText(texts, format, split),
      message: saveError,
      onAmount: tap(_pickAmount),
      onDelete: isBusy
          ? null
          : () => _once(() => saveOnce(() => _delete(entry))),
      lines: [
        (
          label: texts.category,
          value: categoryTitle,
          onTap: tap(_pickCategory),
        ),
        (
          label: texts.date,
          value: fullDate(context, entry.day),
          onTap: tap(() async {
            await _pickDay(ref.read(todayProvider));
            await _saveNow();
          }),
        ),
        if (ref.watch(facesProvider).isNotEmpty)
          (
            label: texts.entryFor,
            value: face?.name ?? texts.everyone,
            onTap: tap(_pickMember),
          ),
        (
          label: texts.note,
          value: note.isEmpty ? '–' : note,
          onTap: tap(_pickNote),
        ),
        if (split != null)
          (
            label: texts.split,
            value: switch (split) {
              IPaid(:final names) => texts.splitPaidFor(names.join(', ')),
              SomeonePaid(:final name) => texts.splitPaidBy(name),
            },
            onTap: tap(() async {
              await _pickSplit();
              await _saveNow();
            }),
          ),
        if (goal != null)
          (
            label: texts.paidFrom(goal.name),
            value: format(entry.fromGoal),
            onTap: tap(() => _pickGoal(format)),
          ),
        if (event != null)
          (
            label: texts.shortcutEvents,
            value: [
              event.name,
              ?event.costs
                  .where((c) => c.id == _occasion.costId)
                  .firstOrNull
                  ?.name,
            ].join(', '),
            onTap: tap(_pickEvent),
          ),
      ],
      actions: [
        (
          icon: AppIcon.split,
          name: texts.split,
          onTap: tap(() async {
            await _pickSplit();
            await _saveNow();
          }),
        ),
        (
          icon: AppIcon.undo,
          name: texts.moneyBack,
          onTap: isBusy
              ? null
              : () => context.pushReplacement('/entry/${entry.id}/back'),
        ),
        (
          icon: AppIcon.repeat,
          name: texts.addAgainShort,
          onTap: isBusy
              ? null
              : () => context.pushReplacement('/entry/new?like=${entry.id}'),
        ),
        if (more.isNotEmpty)
          (
            icon: AppIcon.dots,
            name: texts.more,
            onTap: isBusy ? null : () => _askMore(texts, more),
          ),
      ],
      charts: like.isNotEmpty ? like : [?_ofMonth(texts, entry, calendar)],
    );
  }

  /// What its category cost in the last months. While there is only one, what
  /// else that category had in it.
  SlipChart? _likeIt(EntryRow entry, MonthCalendar calendar, String title) {
    final month = calendar.containing(entry.day);
    final months = ref.watch(
      categoryMonthsProvider((last: month, categoryId: entry.categoryId)),
    );
    if (months.isNotEmpty) {
      return (
        title: title,
        bars: [
          for (final one in months)
            (
              name: tinyMonthName(context, one.period),
              amount: one.amount,
              isNow: one == months.last,
            ),
        ],
      );
    }
    final history = ref.watch(historyProvider).value;
    if (history == null) return null;
    final others = [
      for (final one in history.newestFirst)
        if (one.categoryId == entry.categoryId && month.contains(one.day)) one,
    ];
    return _bars('$title, ${shortMonthName(context, month)}', entry, others);
  }

  /// Its category beside the largest others of the month, for an expense like
  /// which there was none.
  SlipChart? _ofMonth(Texts texts, EntryRow entry, MonthCalendar calendar) {
    final month = calendar.containing(entry.day);
    final data = ref.watch(monthDataProvider(month)).value;
    if (data == null) return null;
    final sums =
        data
            .summary(ref.watch(todayProvider))
            .byCategory
            .entries
            .where((e) => e.value > 0)
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final own = sums.where((e) => e.key == entry.categoryId);
    final others = sums.where((e) => e.key != entry.categoryId).take(4);
    if (own.isEmpty || others.isEmpty) return null;
    final shown = [...own, ...others]
      ..sort((a, b) => b.value.compareTo(a.value));
    return (
      title: monthName(context, month),
      bars: [
        for (final MapEntry(key: id, value: amount) in shown)
          (
            name: switch (data.categories[id]) {
              null => texts.noCategory,
              final category => categoryName(
                texts,
                name: category.name,
                builtIn: category.builtIn,
              ),
            },
            amount: amount,
            isNow: id == entry.categoryId,
          ),
      ],
    );
  }

  /// What was paid under the same name before it.
  SlipChart? _before(Texts texts, EntryRow entry) {
    final key = noteKey(entry.note);
    final history = ref.watch(historyProvider).value;
    if (key.isEmpty || history == null) return null;
    return _bars(texts.entryBefore(entry.note.trim()), entry, [
      for (final one in history.withKey(key))
        if (one.day <= entry.day) one,
    ]);
  }

  /// The expense beside the latest of [others]. Null when it is alone.
  SlipChart? _bars(String title, EntryRow entry, List<PastExpense> others) {
    final all = [
      for (final one in others)
        if (one.id != entry.id) one,
    ].take(5).toList()..sort((a, b) => a.day.compareTo(b.day));
    if (all.isEmpty) return null;
    return (
      title: title,
      bars: [
        for (final one in all)
          (name: shortDate(context, one.day), amount: one.amount, isNow: false),
        (
          name: shortDate(context, entry.day),
          amount: entry.amount,
          isNow: true,
        ),
      ],
    );
  }

  /// Saves what was just changed, if anything was, and shows it as it is stored.
  /// Also after a question about it was closed, where nothing is.
  Future<void> _saveNow() async {
    final entry = _entry;
    if (entry == null || !mounted) return;
    final owed = _owedFor(_amount);
    final saved = await ref.read(debtStoreProvider).sharesOf(entry.id);
    if (!mounted) return;
    final isSame =
        owed != null &&
        listEquals(owed, saved) &&
        _ownOf(_amount) == entry.amount &&
        _day == entry.day &&
        _categoryId == entry.categoryId &&
        _note.text.trim() == entry.note.trim() &&
        _goalId == entry.goalId &&
        _member == entry.memberId &&
        _occasion == _placeOf(entry);
    if (isSame) return;
    var amount = _amount;
    if (owed == null) {
      await _pickSplit();
      if (!mounted || _owedFor(_amount) == null) return _reload();
      amount = _amount;
    }
    if (_categoryId == 'builtin-cardBill' &&
        entry.categoryId != _categoryId &&
        _split == null) {
      final rest = await _askCard();
      if (!mounted) return;
      if (rest == null) return _reload();
      if (rest <= 0) {
        _sayNothingAdded();
        return saveOnce(() => _delete(entry));
      }
      amount = rest;
    }
    await saveOnce(() => _update(entry, amount), stays: true);
    await _reload();
  }

  /// As it is stored, such as after Undo.
  Future<void> _reload() async {
    if (!mounted || isSaving) return;
    _isGoalNew = false;
    _goalOfOccasion = null;
    try {
      await _load();
    } on Object {
      // It is there already, only older.
    }
  }

  Future<T?> _ask<T>(Widget sheet) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: sheet,
    ),
  );

  Future<void> _pickAmount() async {
    final format = ref.read(moneyFormatProvider);
    final amount = await _ask<int>(
      _AmountSheet(amount: _amount, format: format),
    );
    if (amount == null || !mounted) return;
    _change(() => _typed.value = _typedFrom(amount));
    await _saveNow();
  }

  Future<void> _pickNote() async {
    final note = await _ask<String>(_NoteSheet(note: _note.text));
    if (note == null || !mounted) return;
    _change(() => _note.text = note);
    await _saveNow();
  }

  Future<void> _pickMember() async {
    final texts = Texts.of(context);
    final picked = await _ask<({String? id})>(
      SheetBody(
        title: texts.forWhom,
        children: [
          Builder(
            builder: (context) => FamilyFaces(
              family: ref.read(facesProvider),
              chosen: _member,
              onChanged: (id) => Navigator.pop(context, (id: id)),
            ),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    _setMember(picked.id);
    await _saveNow();
  }

  Future<void> _pickGoal(MoneyFormat format) async {
    await _pickPayer(format);
    await _saveNow();
  }

  Future<void> _pickEvent() async {
    final offered = [
      for (final view
          in ref.read(occasionsProvider).value ?? const <OccasionView>[])
        if (view.id == _occasion.id || !view.isDone) view,
    ];
    final chosen = await askOccasion(
      context,
      choices: offered,
      chosen: _occasion,
    );
    if (chosen == null || !mounted) return;
    await _setOccasion(
      chosen,
      offered.where((o) => o.id == chosen.id).firstOrNull,
    );
    await _saveNow();
  }

  /// What is seldom needed.
  Future<void> _askMore(Texts texts, List<(String, VoidCallback)> more) async {
    final chosen = await _ask<VoidCallback>(
      SheetBody(
        title: texts.more,
        children: [
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              for (final (name, onTap) in more)
                Builder(
                  builder: (context) => ListRow(
                    title: name,
                    trailing: const RowArrow(),
                    onTap: () => Navigator.pop(context, onTap),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    chosen?.call();
  }

  Future<void> _pickCategory() async {
    final picked = await showModalBottomSheet<CategoryRow>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _CategorySheet(chosen: _categoryId),
    );
    if (picked == null || !mounted) return;
    _tapped(picked);
    await _saveNow();
  }

  Widget _lineBuild({
    required Texts texts,
    required MoneyFormat format,
    required List<CategoryRow> categories,
    required QuickEntry prefs,
    required bool hasDate,
    required bool hasGoal,
    required List<GoalChoice> choices,
    required String? goesTo,
  }) {
    final today = ref.watch(todayProvider);
    final amount = _amount;
    final hasAmount = amount > 0;
    final found = ref.watch(lineCategoryProvider(noteKey(_note.text)));
    final likely = ref.watch(likelyCategoriesProvider);
    final chosenId = _chosenId;
    final chosen = categories.where((c) => c.id == chosenId).firstOrNull;
    final goal = choices.where((g) => g.id == _goalId).firstOrNull;
    final split = _split;
    final isAsked = _asked != null;
    final onCategory = isSaving ? null : _tappedBelowLine;
    final sentence = _isUnclear
        ? texts.lineUnclear(_currencySign)
        : _line.text.trim().isEmpty
        ? texts.lineLabel
        : !hasAmount
        ? texts.lineNeedsAmount
        : chosen != null && !_showsAll
        ? texts.lineOther
        : found.isNew && chosen == null
        ? _savesWithButton
              ? texts.lineNewChoose
              : texts.lineNewWord
        : _savesWithButton
        ? texts.pickCategory
        : texts.chooseCategory;

    final options = [
      if (hasDate)
        Option(
          AppIcon.calendar,
          _day == today
              ? texts.today
              : _day == today.addDays(-1)
              ? texts.yesterday
              : shortDate(context, _day),
          label: '${texts.date}: ${fullDate(context, _day)}',
          isChosen: _day != today,
          onTap: () => _once(() => _pickDay(today)),
        ),
      Option(
        AppIcon.split,
        split == null
            ? texts.splitBill
            : _splitText(texts, format, split) ??
                  switch (split) {
                    IPaid(:final names) => texts.splitPaidFor(names.join(', ')),
                    SomeonePaid(:final name) => texts.splitPaidBy(name),
                  },
        isChosen: split != null,
        onTap: () => _once(_pickSplit),
      ),
      if (hasGoal)
        Option(
          AppIcon.flag,
          goal == null
              ? texts.payFromGoal
              : _goalChipText(texts, format, goal.name),
          isChosen: goal != null,
          onTap: () => _pickPayer(format),
        ),
      if (!hasDate || !hasGoal && choices.isNotEmpty)
        Option(
          AppIcon.dots,
          texts.more,
          onTap: () =>
              setState(() => _shown.addAll([_Field.date, _Field.goal])),
        ),
      if (!hasAmount)
        Option(AppIcon.numbers, texts.numberKeys, onTap: () => _useKeys(true)),
    ];

    return LineLayout(
      title: texts.add,
      top: isAsked || widget.occasion.id != null
          ? null
          : PaidOrPlanned(
              now: Adding.paid,
              onChanged: (other) => context.pushReplacement(
                other == Adding.planned
                    ? '/bills/new?plan'
                    : '/income/new?plan',
                extra: (
                  name: _note.text.trim(),
                  amount: _amount,
                  categoryId: chosenId,
                ),
              ),
            ),
      card: ({required isCompact}) => GestureDetector(
        // Back to the line.
        onTap: _lineFocus.requestFocus,
        excludeFromSemantics: true,
        child: MoneyCard(
          padding: isCompact
              ? const EdgeInsets.fromLTRB(18, 9, 12, 10)
              : const EdgeInsets.fromLTRB(20, 13, 14, 12),
          child: AmountHead(
            typed: _typed,
            amountOf: _amountOf,
            fromGoalOf: (typed) => _fromGoal(_ownOf(typed)),
            partsOf: split?.of,
            day: _day,
            nudge: _nudge,
            goal: goal?.name,
            categoryId: chosenId,
            category: chosen,
            goesTo: goesTo,
            isCompact: isCompact,
            isShort: isCompact,
            isCard: true,
          ),
        ),
      ),
      field: LineField(
        key: _lineKey,
        controller: _line,
        focus: _lineFocus,
        onChanged: _readLine,
        onDone: () => _lineDone(chosen),
      ),
      choices: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!_ready)
            const SizedBox(height: 48)
          else
            HintRow(
              typing: _typing,
              sentence: sentence,
              isLine: true,
              onNote: _takeNote,
              onBill: _payBill,
              onCategory: _tappedBelowLine,
              onUsual: _takeUsual,
            ),
          ?_faces(const EdgeInsets.fromLTRB(16, 0, 16, 10)),
          if (_showsAll)
            CategoryGrid(
              categories: categories,
              columns: prefs.columns,
              isCompact: false,
              isReady: hasAmount && !isSaving,
              selected: chosenId,
              onTap: onCategory,
              onNew: () => context.push('/categories/new'),
            )
          else if (hasAmount && _ready)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CategoryCards(
                likely: likely,
                chosen: chosen,
                onTap: onCategory,
                onAll: () {
                  _lineFocus.unfocus();
                  setState(() => _showsAll = true);
                },
              ),
            ),
          ?_openBills(chosen, const EdgeInsets.fromLTRB(16, 14, 16, 0)),
          const SizedBox(height: 12),
          OptionBar(options),
          if (_ready)
            OccasionChoice(
              place: _occasion,
              isNew: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              onChanged: isSaving ? null : _setOccasion,
            ),
        ],
      ),
      message: saveError,
      // Always in its place, so that nobody has to look for it. Without it a tap
      // on a category saves.
      button: hasAmount && chosen != null || _savesWithButton
          ? MainButton(
              texts.save,
              height: 56,
              onPressed: isSaving || !hasAmount || chosen == null
                  ? null
                  : () => _add(chosen),
            )
          : null,
    );
  }

  /// The cost it is for, by the name it has on the page of the occasion.
  String get _costName =>
      (ref.read(occasionsProvider).value ?? const <OccasionView>[])
          .expand((view) => view.costs)
          .where((cost) => cost.id == _occasion.costId)
          .firstOrNull
          ?.name ??
      '';

  String? _shareText(Texts texts, MoneyFormat format) {
    final amount = _ownOf(_amount);
    if (amount == 0) return null;
    final fromGoal = _fromGoal(amount);
    return fromGoal == amount
        ? texts.goalPaysAll
        : texts.goalPaysShare(format(fromGoal), format(amount - fromGoal));
  }

  /// How much the goal pays, where that is not all of it.
  String _goalChipText(Texts texts, MoneyFormat format, String goal) {
    final amount = _ownOf(_amount);
    final fromGoal = _fromGoal(amount);
    return fromGoal == amount
        ? texts.paidFrom(goal)
        : texts.goalWithAmount(texts.paidFrom(goal), format(fromGoal));
  }

  String? _splitText(Texts texts, MoneyFormat format, BillSplit split) {
    final typed = _amount;
    if (typed == 0) return null;
    final parts = split.of(typed);
    if (parts == null) {
      return split is IPaid && split.amounts != null
          ? texts.splitTooMuch
          : texts.splitTooSmall;
    }
    return parts.lent > 0
        ? texts.splitShares(format(parts.own), format(parts.lent))
        : texts.debtOweAmount(format(parts.own));
  }
}

/// The day and the note beside each other. The note takes the whole row while it
/// is typed, and always has its own where there is no room.
class _DayAndNote extends StatelessWidget {
  const _DayAndNote({
    required this.day,
    required this.note,
    required this.isNoteOpen,
    required this.isCompact,
  });

  final DayChoice? day;
  final Widget? note;
  final bool isNoteOpen;
  final bool isCompact;

  /// The least that a short note needs.
  static const _noteWidth = 76.0;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16),
      child: LayoutBuilder(
        builder: (context, box) {
          final day = this.day;
          final note = this.note;
          if (day == null || note == null) {
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: day ?? note,
            );
          }
          if (box.maxWidth < day.widthIn(context) + 8 + _noteWidth * scale) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Something always stands above the note, so that it keeps its
                // place and with it the keyboard.
                if (isNoteOpen)
                  const SizedBox.shrink()
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OnOneRow(day),
                    ),
                  ),
                note,
              ],
            );
          }
          return Row(
            children: [
              AnimatedSize(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: AlignmentDirectional.centerStart,
                child: isNoteOpen
                    ? const SizedBox(height: 48)
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: day,
                      ),
              ),
              Expanded(child: note),
            ],
          );
        },
      ),
    );
  }
}

/// What is out of the ordinary about an expense, beside each other. What has no
/// room is reached by scrolling to the side.
class _Facts extends StatelessWidget {
  const _Facts({required this.padding, required this.children});

  final EdgeInsets padding;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FadingEnd(
    axis: Axis.horizontal,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Chips have no edge of their own any more with large text.
      padding: padding.copyWith(top: hasLargeText(context) ? 6 : 0),
      child: Row(spacing: 8, children: children),
    ),
  );
}

class _FactChip extends StatelessWidget {
  const _FactChip({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final AppIcon icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: LineIcon(icon, size: 20, color: Palette.of(context).onChosen),
    label: Text(text),
    selected: true,
    showCheckmark: false,
    onSelected: (_) => onTap(),
  );
}

/// Says that a goal pays, or that others share it, and how much of it.
class _PageRow extends StatelessWidget {
  const _PageRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.details,
    required this.onTap,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String title;
  final String? details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Material(
      color: Palette.of(context).field,
      borderRadius: BorderRadius.circular(Radii.tile),
      clipBehavior: Clip.antiAlias,
      child: ListRow(
        leading: IconTile(icon, tint: tint),
        title: title,
        details: details,
        trailing: const RowArrow(),
        onTap: onTap,
      ),
    ),
  );
}

/// Asked again for each version of the expense.
final _mayPayBillProvider = FutureProvider.autoDispose.family<bool, EntryRow>(
  (ref, entry) => ref.watch(ledgerStoreProvider).mayPayBill(entry),
);

/// The bills of a month that nobody has paid yet, and no goal pays.
final _openBillsProvider = Provider.autoDispose
    .family<List<FixedItemRow>, String>((ref, monthId) {
      final data = ref.watch(shownMonthProvider).value;
      return [
        if (data != null && data.period.id == monthId)
          for (final item in data.fixed)
            if (item.status == FixedStatus.open && item.fromGoal == 0) item,
      ];
    });

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.amount, required this.format});

  final int amount;
  final MoneyFormat format;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.format.plain(widget.amount),
  );

  @override
  void initState() {
    super.initState();
    // The first digit begins a new one.
    _amount.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _amount.text.length,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Form(
      key: _form,
      child: SheetBody(
        title: texts.entryChange,
        button: MainButton(
          texts.save,
          onPressed: () {
            if (!isComplete(_form)) return;
            Navigator.pop(context, widget.format.parse(_amount.text));
          },
        ),
        children: [
          AmountField(
            controller: _amount,
            format: widget.format,
            label: texts.amount,
            allowZero: false,
            autofocus: true,
            isMain: true,
          ),
        ],
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.note});

  final String note;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _note = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _note.text.trim());

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return SheetBody(
      title: texts.note,
      button: MainButton(texts.save, onPressed: _done),
      children: [
        TextField(
          controller: _note,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _done(),
          // Keyboards learn from what is typed. Notes should stay private.
          enableSuggestions: false,
          autocorrect: false,
          enableIMEPersonalizedLearning: false,
          inputFormatters: [LengthLimitingTextInputFormatter(200)],
          decoration: InputDecoration(label: FieldLabel(texts.note)),
        ),
      ],
    );
  }
}

/// All categories, to give an expense that exists another one.
class _CategorySheet extends ConsumerWidget {
  const _CategorySheet({required this.chosen});

  final String? chosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SheetBody(
    title: Texts.of(context).pickCategory,
    children: [
      CategoryGrid(
        categories: ref.watch(categoriesProvider).value ?? const [],
        columns: ref.watch(quickEntryProvider).value?.columns ?? 4,
        isCompact: false,
        isReady: true,
        selected: chosen,
        onTap: (category) => Navigator.pop(context, category),
        onNew: () => context.push('/categories/new'),
      ),
    ],
  );
}
