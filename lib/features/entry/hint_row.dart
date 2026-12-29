import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/entry_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'entry_questions.dart';
import 'fading_end.dart';
import 'usual_tiles.dart';

/// The one row above the categories: what to do next, or one thing the app
/// offers. It keeps its height whatever it says.
class HintRow extends ConsumerStatefulWidget {
  const HintRow({
    required this.typing,
    required this.sentence,
    required this.onNote,
    required this.onBill,
    required this.onCategory,
    required this.onUsual,
    this.planned,
    this.plannedFor = '',
    this.isLine = false,
    super.key,
  });

  /// As it is now. The row waits by itself until nobody types.
  final ValueListenable<Typing> typing;

  /// Shown when there is nothing to offer.
  final String sentence;

  /// The category that was chosen for the cost of this expense. Offered in place
  /// of [sentence].
  final CategoryRow? planned;

  /// The name of that cost.
  final String plannedFor;
  final ValueChanged<String> onNote;
  final ValueChanged<FixedItemRow> onBill;
  final ValueChanged<CategoryRow> onCategory;
  final ValueChanged<UsualChip> onUsual;

  /// Below the one line for an expense. What is usual then stands on cards below
  /// the row, and the category is found without asking.
  final bool isLine;

  @override
  ConsumerState<HintRow> createState() => _HintRowState();
}

class _HintRowState extends ConsumerState<HintRow> {
  /// How long nobody has to type before something is offered, and how long that
  /// has to be there before it can be tapped.
  static const _pause = Duration(milliseconds: 300);

  /// After the page opened, when a second tap on Add may still arrive.
  static const _start = Duration(milliseconds: 400);

  late var _settled = widget.typing.value;
  Timer? _waiting;
  late final Timer _opening;
  Timer? _appearing;

  /// What was on offer last, by [EntryHint.id].
  String? _offered;

  /// What was turned off here, with the way back. It stays until the page is
  /// closed.
  Undo? _undo;
  var _hasFailed = false;

  @override
  void initState() {
    super.initState();
    widget.typing.addListener(_typed);
    _opening = Timer(_start, () {});
  }

  @override
  void didUpdateWidget(HintRow old) {
    super.didUpdateWidget(old);
    if (old.typing == widget.typing) return;
    old.typing.removeListener(_typed);
    widget.typing.addListener(_typed);
  }

  @override
  void dispose() {
    widget.typing.removeListener(_typed);
    _waiting?.cancel();
    _opening.cancel();
    _appearing?.cancel();
    super.dispose();
  }

  void _typed() {
    _waiting?.cancel();
    _waiting = Timer(_pause, () {
      if (_settled != widget.typing.value) {
        setState(() => _settled = widget.typing.value);
      }
    });
  }

  /// Runs [action] unless what was tapped has only just appeared, or is about
  /// something that was typed over since.
  void _tapped(VoidCallback action) {
    final isTooSoon = [
      _opening,
      _appearing,
      _waiting,
    ].any((timer) => timer?.isActive ?? false);
    if (!isTooSoon) action();
  }

  Future<void> _answer(Future<void> Function() save) async {
    try {
      await save();
    } on Object {
      if (mounted) setState(() => _hasFailed = true);
    }
  }

  Future<void> _stop(SuggestionKind kind) => _answer(() async {
    final undo = await ref.read(suggestionActionsProvider).stop({kind});
    if (mounted) setState(() => _undo = undo);
  });

  /// The answers that need a word of explanation, after a long press.
  Future<void> _askMore({
    required String reason,
    required String hide,
    required SuggestionKind kind,
    required Future<void> Function() onHide,
  }) async {
    final answer = await askAboutHint(context, reason: reason, hide: hide);
    switch (answer) {
      case HintAnswer.hide:
        await _answer(onHide);
      case HintAnswer.stop:
        await _stop(kind);
      case null:
    }
  }

  Future<void> _moreAboutUsual(UsualChip chip) {
    FocusManager.instance.primaryFocus?.unfocus();
    return _askMore(
      reason: usualReason(Texts.of(context), chip.usual),
      hide: Texts.of(context).usualHide,
      kind: SuggestionKind.usual,
      onHide: () => ref.read(suggestionActionsProvider).hideUsual(chip.usual),
    );
  }

  @override
  Widget build(BuildContext context) {
    final offer = ref.watch(entryHintProvider(_settled));
    final isLine = widget.isLine;
    // Gone with the first letter, and not a moment later.
    final usual =
        isLine &&
            offer is UsualHint &&
            _undo == null &&
            !_hasFailed &&
            widget.typing.value.note.isEmpty &&
            widget.typing.value.amount == 0
        ? offer
        : null;
    final hint = isLine && (offer is UsualHint || offer is CategoryHint)
        ? null
        : offer;
    // What has just appeared may lie under a thumb that was on its way to
    // something else.
    final planned = widget.planned;
    final offered = usual?.id ?? hint?.id ?? planned?.id;
    if (offered != _offered) {
      _offered = offered;
      _appearing?.cancel();
      _appearing = Timer(_pause, () {});
    }
    final texts = Texts.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final undo = _undo;

    final sentence = usual == null ? widget.sentence : texts.lineUsual;
    // Only the line has the room to say everything in large text.
    final isWhole =
        isLine &&
        hint == null &&
        planned == null &&
        undo == null &&
        !_hasFailed;
    final row = isWhole
        ? _Sentence(sentence, isWhole: true)
        : SizedBox(
            height: hasLargeText(context) ? 48 + 36 * scale : 48,
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              // The one that leaves is on top and must not be tapped any more.
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [
                  for (final old in previous)
                    IgnorePointer(
                      key: old.key,
                      child: ExcludeSemantics(child: old),
                    ),
                  ?current,
                ],
              ),
              child: _hasFailed
                  ? _Sentence(texts.saveFailed, key: const ValueKey('failed'))
                  : undo != null
                  ? _Offer(
                      key: const ValueKey('stopped'),
                      isNews: true,
                      parts: [
                        LinkButton(
                          texts.undo,
                          onPressed: () {
                            setState(() => _undo = null);
                            _answer(undo);
                          },
                        ),
                      ],
                      words: texts.suggestionsStopped,
                      areWordsFirst: true,
                    )
                  : hint == null && planned != null
                  ? _Offer(
                      key: ValueKey('planned ${planned.id}'),
                      isNews: true,
                      parts: [
                        _Chip(
                          categoryName(
                            texts,
                            name: planned.name,
                            builtIn: planned.builtIn,
                          ),
                          icon: categoryIcon(
                            icon: planned.icon,
                            builtIn: planned.builtIn,
                          ),
                          onTap: () =>
                              _tapped(() => widget.onCategory(planned)),
                        ),
                      ],
                      words: texts.saveAsPlanned(widget.plannedFor),
                    )
                  : hint == null
                  ? _Sentence(sentence, key: ValueKey(sentence))
                  : _offer(hint),
            ),
          );
    if (usual == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: UsualTiles(
            chips: usual.chips,
            onTap: (chip) => _tapped(() => widget.onUsual(chip)),
            onMore: _moreAboutUsual,
          ),
        ),
      ],
    );
  }

  Widget _offer(EntryHint hint) {
    final texts = Texts.of(context);
    final actions = ref.read(suggestionActionsProvider);
    final close = IconButton(
      onPressed: () => _tapped(() => _stop(hint.kind)),
      icon: const LineIcon(AppIcon.close, size: 18),
      color: Palette.of(context).muted,
      tooltip: stopLabel(texts, hint),
    );
    final key = ValueKey(hint.id);

    switch (hint) {
      case NotesHint(:final notes):
        return _Chips(
          key: key,
          close: close,
          chips: [
            for (final note in notes)
              _Chip(note, onTap: () => _tapped(() => widget.onNote(note))),
          ],
        );
      case UsualHint(:final chips):
        final format = ref.watch(moneyFormatProvider);
        return _Chips(
          key: key,
          title: texts.usual,
          close: close,
          chips: [
            for (final chip in chips)
              _Chip(
                usualLabel(texts, chip, format),
                onTap: () => _tapped(() => widget.onUsual(chip)),
                moreLabel: texts.more,
                onMore: () => _askMore(
                  reason: usualReason(texts, chip.usual),
                  hide: texts.usualHide,
                  kind: hint.kind,
                  onHide: () => actions.hideUsual(chip.usual),
                ),
              ),
          ],
        );
      case BillHint(:final bill):
        return _Offer(
          key: key,
          isNews: true,
          parts: [
            _Chip(
              texts.billTick(bill.name),
              icon: AppIcon.check,
              onTap: () => _tapped(() => widget.onBill(bill)),
            ),
          ],
          words: billHintText(context, bill),
          close: close,
        );
      case CategoryHint(:final remembered, :final category):
        return _Offer(
          key: key,
          isNews: true,
          parts: [
            _Chip(
              categoryName(
                texts,
                name: category.name,
                builtIn: category.builtIn,
              ),
              icon: categoryIcon(
                icon: category.icon,
                builtIn: category.builtIn,
              ),
              onTap: () => _tapped(() => widget.onCategory(category)),
              moreLabel: texts.more,
              onMore: () => _askMore(
                reason: rememberedText(texts, hint),
                hide: texts.noteNotFor(remembered.about),
                kind: hint.kind,
                onHide: () => actions.notFor(remembered),
              ),
            ),
          ],
          words: rememberedText(texts, hint),
          close: close,
        );
    }
  }
}

TextStyle _small(BuildContext context) =>
    TextStyles.of(context).rowDetail.copyWith(fontSize: 14.5);

class _Sentence extends StatelessWidget {
  const _Sentence(this.text, {this.isWhole = false, super.key});

  final String text;

  /// Takes the lines it needs.
  final bool isWhole;

  @override
  Widget build(BuildContext context) => Container(
    constraints: isWhole ? const BoxConstraints(minHeight: 48) : null,
    padding: EdgeInsets.symmetric(horizontal: 18, vertical: isWhole ? 6 : 0),
    alignment: isWhole ? null : AlignmentDirectional.centerStart,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: isWhole ? 1 : null,
      child: Text(
        text,
        maxLines: isWhole ? null : 2,
        overflow: isWhole ? null : TextOverflow.ellipsis,
        style: _small(context),
      ),
    ),
  );
}

/// One chip and why it is there. Large text puts the reason below it.
class _Offer extends StatelessWidget {
  const _Offer({
    required this.parts,
    required this.words,
    this.areWordsFirst = false,
    this.isNews = false,
    this.close,
    super.key,
  });

  final List<Widget> parts;
  final String words;
  final bool areWordsFirst;

  /// Read out when it appears.
  final bool isNews;
  final Widget? close;

  @override
  Widget build(BuildContext context) {
    final text = MediaQuery.withClampedTextScaling(
      // A little smaller rather than cut off on the narrowest phones.
      maxScaleFactor: 1.6,
      child: Balanced(
        child: Text(
          words,
          style: _small(context),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    final row = !hasLargeText(context)
        ? Row(
            children: [
              if (areWordsFirst)
                Flexible(child: text)
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.widthOf(context) * 0.46,
                  ),
                  child: parts.single,
                ),
              const SizedBox(width: 7),
              if (areWordsFirst) ...parts else Expanded(child: text),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!areWordsFirst) SizedBox(height: 48, child: parts.single),
              Expanded(child: text),
              if (areWordsFirst) SizedBox(height: 48, child: parts.single),
            ],
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: isNews,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 18, end: 2),
        child: Row(
          children: [
            Expanded(child: row),
            ?close,
          ],
        ),
      ),
    );
  }
}

/// A few chips beside each other. More than fit can be moved sideways.
class _Chips extends StatelessWidget {
  const _Chips({
    required this.chips,
    required this.close,
    this.title,
    super.key,
  });

  final String? title;
  final List<Widget> chips;
  final Widget close;

  /// Uses the height that the row has with large text anyway.
  Widget _twoRows(BuildContext context) {
    final half = (chips.length / 2).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 7,
          children: [
            if (title case final title?) Text(title, style: _small(context)),
            ...chips.take(half),
          ],
        ),
        Row(spacing: 7, children: chips.skip(half).toList()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Row(
      children: [
        Expanded(
          child: FadingEnd(
            axis: Axis.horizontal,
            length: 24,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.only(start: 18, end: 2),
              child: hasLargeText(context)
                  ? _twoRows(context)
                  : Row(
                      spacing: 7,
                      children: [
                        if (title case final title?)
                          Text(title, style: _small(context)),
                        ...chips,
                      ],
                    ),
            ),
          ),
        ),
        close,
        const SizedBox(width: 2),
      ],
    ),
  );
}

/// Something to tap. 38 high, and 48 to the touch.
class _Chip extends StatelessWidget {
  const _Chip(
    this.text, {
    required this.onTap,
    this.icon,
    this.moreLabel,
    this.onMore,
  });

  final String text;
  final AppIcon? icon;
  final VoidCallback onTap;

  /// Opens what else can be done about it, after a long press. A screen reader
  /// offers it under [moreLabel].
  final String? moreLabel;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        customSemanticsActions: onMore == null
            ? null
            : {CustomSemanticsAction(label: moreLabel!): onMore!},
        child: InkWell(
          onTap: onTap,
          onLongPress: onMore,
          customBorder: Radii.buttonShape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: palette.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(Radii.button),
                    ),
                    side: BorderSide(color: palette.need, width: 1.5),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 38,
                    maxWidth: 240,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: icon == null ? 13 : 11,
                      end: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon case final icon?) ...[
                          LineIcon(icon, size: 20, color: palette.link),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyles.of(context).smallButton,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
