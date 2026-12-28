import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/debts.dart';
import '../../l10n/app_localizations.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/amount_stepper.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/person_field.dart';
import '../../ui/pill_choice.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// What was chosen. [typed] is the amount the page should have now, and without
/// a [split] the expense is an ordinary one again.
typedef SplitAnswer = ({BillSplit? split, int typed});

/// Who shares a bill, and how. Nothing is saved here: the page for the expense
/// saves it all at once.
class SplitSheet extends ConsumerStatefulWidget {
  const SplitSheet({
    required this.typed,
    required this.split,
    required this.onOnlyLend,
    super.key,
  });

  /// The amount on the page.
  final int typed;
  final BillSplit? split;

  /// For money that is lent without a bill. Null for an expense that exists.
  final VoidCallback? onOnlyLend;

  @override
  ConsumerState<SplitSheet> createState() => _SplitSheetState();
}

/// One of those who owe their part.
class _Friend {
  _Friend(this.name, [String part = ''])
    : part = TextEditingController(text: part);

  final String name;
  final TextEditingController part;
}

class _SplitSheetState extends ConsumerState<SplitSheet> {
  static const _mostPeople = 30;

  final _form = GlobalKey<FormState>();
  final _bill = TextEditingController();
  final _name = TextEditingController();
  final _payer = TextEditingController();
  final _own = TextEditingController();
  final _friends = <_Friend>[];
  var _hasPaid = true;
  var _isEqual = true;

  /// How many share a bill that somebody else paid, with the user.
  var _count = 2;

  /// Shown once somebody has tried to go on.
  String? _problem;

  MoneyFormat get _format => ref.read(moneyFormatProvider);

  @override
  void initState() {
    super.initState();
    final amount = widget.typed;
    if (amount > 0) _bill.text = _format.plain(amount);
    switch (widget.split) {
      case IPaid(:final names, :final amounts):
        _isEqual = amounts == null;
        for (final (index, name) in names.indexed) {
          _friends.add(
            _Friend(name, amounts == null ? '' : _format.plain(amounts[index])),
          );
        }
      case SomeonePaid(:final name):
        _hasPaid = false;
        // The whole bill is not known any more.
        _isEqual = false;
        _payer.text = name;
        if (amount > 0) _own.text = _format.plain(amount);
      case null:
    }
  }

  @override
  void dispose() {
    for (final friend in _friends) {
      friend.part.dispose();
    }
    _bill.dispose();
    _name.dispose();
    _payer.dispose();
    _own.dispose();
    super.dispose();
  }

  int _read(TextEditingController field) => _format.parse(field.text) ?? 0;

  /// Whether the whole bill has to be known.
  bool get _needsBill => _hasPaid || _isEqual;

  /// As it is chosen now, with the amount for the page.
  SplitAnswer get _now {
    if (_hasPaid) {
      return (
        split: IPaid(
          [for (final friend in _friends) friend.name],
          amounts: _isEqual
              ? null
              : [for (final friend in _friends) _read(friend.part)],
        ),
        typed: _read(_bill),
      );
    }
    return (
      split: SomeonePaid(tidyName(_payer.text)),
      typed: _isEqual ? splitEqually(_read(_bill), _count).first : _read(_own),
    );
  }

  void _add(String name) {
    final tidy = tidyName(name);
    if (tidy.isEmpty || _friends.length >= _mostPeople) return;
    setState(() {
      _problem = null;
      _name.clear();
      if (_friends.any((f) => nameKey(f.name) == nameKey(tidy))) return;
      _friends.add(_Friend(tidy));
    });
  }

  void _takeOut(_Friend friend) {
    setState(() => _friends.remove(friend));
    // Not before its field has gone.
    WidgetsBinding.instance.addPostFrameCallback((_) => friend.part.dispose());
  }

  void _done() {
    final texts = Texts.of(context);
    // A name that was typed and not added is meant as well. With own amounts it
    // needs one first.
    if (_hasPaid && tidyName(_name.text).isNotEmpty) {
      _add(_name.text);
      if (!_isEqual) return;
    }
    final problem = _hasPaid
        ? (_friends.isEmpty ? texts.splitNeedsName : null)
        : tidyName(_payer.text).isEmpty
        ? texts.splitNeedsPayer
        : null;
    if (!isComplete(_form) || problem != null) {
      setState(() => _problem = problem);
      return;
    }
    final answer = _now;
    if (answer.split!.of(answer.typed) == null) {
      setState(
        () => _problem = _hasPaid && !_isEqual
            ? texts.splitTooMuch
            : texts.splitTooSmall,
      );
      return;
    }
    Navigator.pop(context, answer);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final known = ref.watch(knownNamesProvider);
    final chosen = {for (final friend in _friends) nameKey(friend.name)};
    final answer = _now;
    final parts = answer.split!.of(answer.typed);
    final problem = _problem;

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.splitBill,
        spacing: 14,
        problem: problem == null
            ? null
            : Semantics(
                liveRegion: true,
                child: Text(
                  problem,
                  style: styles.body.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
        button: MainButton(texts.done, onPressed: _done),
        children: [
          PillChoice(
            choices: [
              (true, texts.splitIPaid),
              (false, texts.splitSomeonePaid),
            ],
            chosen: _hasPaid,
            onChanged: (hasPaid) => setState(() {
              _hasPaid = hasPaid;
              _problem = null;
            }),
          ),
          if (_needsBill)
            AmountField(
              controller: _bill,
              format: format,
              label: texts.splitWhole,
              isMain: true,
              allowZero: false,
              autofocus: widget.typed == 0,
              onChanged: (_) => setState(() => _problem = null),
            ),
          if (_hasPaid)
            PersonField(
              key: const ValueKey('friend'),
              controller: _name,
              label: texts.splitName,
              known: [
                for (final name in known)
                  if (!chosen.contains(nameKey(name))) name,
              ],
              onPicked: _add,
              onAdd: () => _add(_name.text),
            )
          else
            PersonField(
              key: const ValueKey('payer'),
              controller: _payer,
              label: texts.splitWhoPaid,
              known: known,
              onPicked: (name) => setState(() => _payer.text = name),
              onChanged: (_) => setState(() => _problem = null),
            ),
          PillChoice(
            choices: [(true, texts.splitEqual), (false, texts.splitOwn)],
            chosen: _isEqual,
            onChanged: (isEqual) => setState(() {
              _isEqual = isEqual;
              _problem = null;
            }),
          ),
          if (_hasPaid)
            _Parts(
              friends: _friends,
              isEqual: _isEqual,
              parts: parts,
              format: format,
              onChanged: () => setState(() => _problem = null),
              onTakeOut: _takeOut,
            )
          else if (_isEqual)
            AmountStepper(
              amount: texts.splitPeople(_count),
              note: Text(texts.splitPeopleNote),
              lessLabel: texts.splitFewer,
              moreLabel: texts.splitMore,
              onLess: _count <= 2 ? null : () => setState(() => _count--),
              onMore: _count > _mostPeople
                  ? null
                  : () => setState(() => _count++),
            )
          else
            AmountField(
              controller: _own,
              format: format,
              label: texts.splitYourPart,
              isMain: true,
              allowZero: false,
              onChanged: (_) => setState(() => _problem = null),
            ),
          if (parts != null) _meaning(texts, styles, format, parts),
          if (widget.split != null)
            Center(
              child: LinkButton(
                texts.splitStop,
                onPressed: () => Navigator.pop<SplitAnswer>(context, (
                  split: null,
                  // What was on the page, also when it was only the own share.
                  typed: widget.typed,
                )),
              ),
            )
          else if (widget.onOnlyLend case final onOnlyLend?)
            Center(
              child: LinkButton(
                texts.splitOnlyLend,
                isQuiet: true,
                onPressed: onOnlyLend,
              ),
            ),
        ],
      ),
    );
  }

  /// What this does to the month, before anything is saved.
  Widget _meaning(
    Texts texts,
    TextStyles styles,
    MoneyFormat format,
    SplitParts parts,
  ) {
    final own = format(parts.own);
    final name = parts.owed.first.name;
    if (!_hasPaid && name.isEmpty) return const SizedBox.shrink();
    return Balanced(
      child: MoneyText(
        _hasPaid
            ? texts.splitLentHint(own, format(parts.lent))
            : texts.splitOwedHint(own, name),
        strong: [own, if (_hasPaid) format(parts.lent)],
        style: styles.bodySoft,
      ),
    );
  }
}

/// Everybody who shares the bill, with their part of it. The user is the first,
/// and has whatever the others leave.
class _Parts extends StatelessWidget {
  const _Parts({
    required this.friends,
    required this.isEqual,
    required this.parts,
    required this.format,
    required this.onChanged,
    required this.onTakeOut,
  });

  final List<_Friend> friends;
  final bool isEqual;

  /// Null while the bill cannot be shared like this.
  final SplitParts? parts;
  final MoneyFormat format;
  final VoidCallback onChanged;
  final ValueChanged<_Friend> onTakeOut;

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) return const SizedBox.shrink();
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final parts = this.parts;
    Widget line(String name, int? part) => Row(
      spacing: 12,
      children: [
        Expanded(child: Text(name, style: styles.rowTitle)),
        if (part != null)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.widthOf(context) * 0.4,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: MoneyText(format(part), style: styles.rowMoney),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: isEqual ? 0 : 10,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: line(texts.splitYourPart, parts?.own),
          ),
        ),
        for (final (index, friend) in friends.indexed)
          Row(
            key: ObjectKey(friend),
            children: [
              Expanded(
                child: isEqual
                    ? line(friend.name, parts?.owed[index].amount)
                    : AmountField(
                        controller: friend.part,
                        format: format,
                        label: friend.name,
                        allowZero: false,
                        onChanged: (_) => onChanged(),
                      ),
              ),
              IconButton(
                onPressed: () => onTakeOut(friend),
                icon: const LineIcon(AppIcon.close, size: 20),
                tooltip: texts.splitTakeOut(friend.name),
              ),
            ],
          ),
      ],
    );
  }
}
