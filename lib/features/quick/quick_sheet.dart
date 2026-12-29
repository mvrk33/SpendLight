import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../data/quick/quick_add.dart';
import '../../domain/calendar.dart';
import '../../domain/note_memory.dart';
import '../../domain/quick_entry.dart';
import '../../domain/quick_line.dart';
import '../../domain/spending_history.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_card.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// One line for one expense, such as "petrol 500", over the home screen.
///
/// It knows only the words that everybody uses. What the app has learned from the
/// user is in the database, which is closed here.
class QuickSheet extends StatefulWidget {
  const QuickSheet({required this.host, required this.settings, super.key});

  final QuickSheetHost host;
  final QuickSettings settings;

  @override
  State<QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends State<QuickSheet> {
  final _line = TextEditingController();

  /// Kept for a second try, so that it cannot be there twice.
  final _id = const Uuid().v4();
  String? _chosen;
  var _isSaving = false;
  var _hasFailed = false;

  late final _format = MoneyFormat(
    widget.settings.currency,
    _localeOf(widget.settings.region),
  );

  static Locale _localeOf(String tag) {
    final parts = tag.split('-');
    return Locale(parts.first, parts.length > 1 ? parts.last : null);
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  QuickLine get _read => parseQuickLine(
    _line.text,
    sign: '${_format.signAround.before}${_format.signAround.after}'.trim(),
    exponent: _format.exponent,
    decimalSeparator: _format.decimalSeparator,
    groupSeparator: _format.groupSeparator,
  );

  static String _idOf(String builtIn) => 'builtin-$builtIn';

  /// The built-in category that the words of [note] say.
  String? _guess(String note) {
    final builtIns = widget.settings.builtIns;
    final id = categoryFor(
      SpendingHistory.empty,
      note,
      offered: {for (final key in builtIns) _idOf(key)},
      builtIn: (key) => builtIns.contains(key) ? _idOf(key) : null,
    )?.categoryId;
    return builtIns.where((key) => _idOf(key) == id).firstOrNull;
  }

  Future<void> _save(int amount, String note, String category) async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
      _hasFailed = false;
    });
    final texts = Texts.of(context);
    final now = DateTime.now();
    final name = note.isEmpty ? categoryName(texts, builtIn: category) : note;
    try {
      final isAdded = await widget.host.add(
        QuickEntry(
          id: _id,
          amount: amount,
          note: note,
          categoryId: _idOf(category),
          day: Day.of(now),
          at: now.millisecondsSinceEpoch,
        ),
        said: '$name ${_format(amount)}',
      );
      if (!isAdded) throw StateError('Not allowed any more');
      unawaited(HapticFeedback.lightImpact());
      await widget.host.close();
    } on Object {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _hasFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final line = _read;
    final amount = line.amount;
    final guess = _guess(line.note);
    final category = _chosen ?? guess;
    final canSave = amount != null && category != null && !_isSaving;
    final said = line.isUnclear
        ? texts.homeAddUnclear
        : amount == null
        ? texts.homeAddHow
        : category == null
        ? texts.homeAddPick
        : texts.homeAddOn(categoryName(texts, builtIn: category));

    void pick(String key) {
      HapticFeedback.selectionClick();
      // A word it does not know: its category was all that was missing.
      if (category == null && amount != null) {
        _save(amount, line.note, key);
      } else {
        setState(() => _chosen = key);
      }
    }

    final view = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: const Color(0x00000000),
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: texts.close,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.host.close().ignore(),
                child: const ColoredBox(
                  color: Color(0x99060A16),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
          // Behind the round corners of the sheet as well.
          ColoredBox(
            color: const Color(0x99060A16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight:
                    (view.size.height -
                            view.viewInsets.bottom -
                            view.viewPadding.top -
                            24)
                        .clamp(120, double.infinity),
              ),
              child: Material(
                color: palette.surface,
                shape: palette.sheetShape,
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  // The line that is typed stays in sight above the keyboard.
                  reverse: true,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    16 + view.padding.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Card(
                        amount: _format(amount ?? 0),
                        said: said,
                        icon: category == null || amount == null
                            ? null
                            : categoryIcon(builtIn: category),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _line,
                        autofocus: true,
                        maxLength: 80,
                        // Keyboards learn from what is typed.
                        enableIMEPersonalizedLearning: false,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: texts.homeAddHint,
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() => _hasFailed = false),
                        onEditingComplete: () {
                          if (canSave) _save(amount, line.note, category);
                        },
                      ),
                      if (amount != null) ...[
                        const SizedBox(height: 10),
                        _Categories(
                          keys: [
                            // What it found stands first.
                            ?guess,
                            for (final key in widget.settings.builtIns)
                              if (key != guess) key,
                          ],
                          chosen: category,
                          onPick: _isSaving ? null : pick,
                        ),
                      ],
                      if (_hasFailed) ...[
                        const SizedBox(height: 10),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            texts.saveFailed,
                            style: styles.body.copyWith(color: palette.over),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      MainButton(
                        texts.save,
                        onPressed: canSave
                            ? () => _save(amount, line.note, category)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.amount, required this.said, required this.icon});

  final String amount;
  final String said;
  final AppIcon? icon;

  @override
  Widget build(BuildContext context) => MoneyCard(
    padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
    child: Builder(
      builder: (context) {
        final styles = TextStyles.of(context);
        return Row(
          spacing: 12,
          children: [
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(amount, style: styles.rateMoney),
                      ),
                      Balanced(child: Text(said, style: styles.label)),
                    ],
                  ),
                ),
              ),
            ),
            // Keeps its place, so that nothing jumps while typing.
            SizedBox.square(
              dimension: 52,
              child: switch (icon) {
                final icon? => IconPicture(icon, size: 52),
                null => null,
              },
            ),
          ],
        );
      },
    ),
  );
}

/// All that can be chosen here, in one row that scrolls to the side.
class _Categories extends StatelessWidget {
  const _Categories({
    required this.keys,
    required this.chosen,
    required this.onPick,
  });

  final List<String> keys;
  final String? chosen;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final style = TextStyles.of(context).categoryName;
    final width = hasLargeText(context) ? 118.0 : 78.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final key in keys)
              Semantics(
                button: true,
                selected: key == chosen,
                child: Material(
                  color: palette.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Radii.button),
                    side: BorderSide(
                      color: key == chosen ? palette.link : palette.line,
                      width: key == chosen ? 2 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPick == null ? null : () => onPick!(key),
                    child: Container(
                      width: width,
                      constraints: const BoxConstraints(minHeight: 64),
                      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4,
                        children: [
                          IconPicture(categoryIcon(builtIn: key), size: 28),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              categoryName(texts, builtIn: key),
                              style: style,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
