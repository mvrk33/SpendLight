import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// A better amount for a bill, or the way back from it.
class Offer {
  const Offer({required this.action, required this.onTap, this.reason});

  final String action;
  final VoidCallback onTap;

  /// Why this amount. Null when [action] says it.
  final String? reason;
}

/// One thing that can be taken into the new month: a round check, its name, and
/// its amount in a field.
class BillRow extends StatelessWidget {
  const BillRow({
    required this.name,
    required this.details,
    required this.icon,
    required this.tint,
    required this.isOn,
    required this.onChanged,
    this.amount,
    this.onEdit,
    this.offer,
    this.isOffer = false,
    super.key,
  });

  final String name;
  final String details;
  final AppIcon icon;
  final MoneyTint tint;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  /// Written by a `MoneyFormat`.
  final String? amount;

  /// Without this the amount is only text, and part of what switches the row.
  final VoidCallback? onEdit;
  final Offer? offer;

  /// Something new, which must not look switched off before it was looked at.
  final bool isOffer;

  bool get _isQuiet => !isOn && !isOffer;

  /// Small phones and large text need the room of the tile for the name.
  static bool _hasTile(BuildContext context) =>
      !hasLargeText(context) && MediaQuery.widthOf(context) >= 350;

  /// Where the names start, and with them the lines between the rows.
  static double lineStart(BuildContext context) => _hasTile(context) ? 112 : 59;

  static const lineEnd = 9.0;

  /// The end of the text in a row without a field.
  static const _textEnd = 17.0;
  static const _gap = 8.0;

  TextStyle _money(BuildContext context) {
    final styles = TextStyles.of(context);
    return (amount ?? '').length > 10
        ? styles.rowMoneySmall
        : styles.fieldMoney;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final amount = this.amount;
      final isLarge = hasLargeText(context);
      final start = lineStart(context);
      final hasField = amount != null && onEdit != null;

      // As wide as the amount will be, with what is around it in its field.
      final money = amount == null
          ? 0.0
          : math.min(
              widthOfText(context, amount, _money(context)),
              box.maxWidth * 0.4,
            );
      final end = hasField
          ? math.max(_fieldWidth(context), money + _aroundMoney) + lineEnd
          : money + _textEnd;
      final rest = box.maxWidth - start - _gap - end;
      final isAlone =
          !isLarge &&
          amount != null &&
          widthOfLongestWord(
                context,
                details,
                TextStyles.of(context).rowDetail,
              ) >
              rest;
      final isTight =
          isAlone ||
          !isLarge &&
              amount != null &&
              !namesFit(
                context,
                name,
                TextStyles.of(context).rowTitle,
                width: rest,
              );
      final field = hasField ? _field(context, money) : null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (field == null)
            _words(context, isTight: isTight, isAlone: isAlone)
          else if (isLarge) ...[
            _words(context),
            Padding(
              // The figures stand below the name, and not the field.
              padding: EdgeInsetsDirectional.only(
                start: start - 13,
                end: lineEnd,
                bottom: 4,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: field,
              ),
            ),
          ] else if (isTight)
            Stack(
              alignment: AlignmentDirectional.bottomEnd,
              children: [
                _words(context, isTight: true, isAlone: isAlone, keepFree: end),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: lineEnd),
                  child: field,
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(child: _words(context)),
                field,
                const SizedBox(width: lineEnd),
              ],
            ),
          if (offer case final offer?)
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: start,
                end: lineEnd,
                bottom: 4,
              ),
              child: _OfferRow(offer),
            ),
        ],
      );
    },
  );

  /// The check and the words are one thing, for a finger and a screen reader.
  /// In a tight row the name has a line of its own, with [keepFree] below it for
  /// the field. So have the details when [isAlone].
  Widget _words(
    BuildContext context, {
    bool isTight = false,
    bool isAlone = false,
    double keepFree = 0,
  }) {
    final styles = TextStyles.of(context);
    final quiet = Palette.of(context).quiet;
    TextStyle seen(TextStyle style) =>
        _isQuiet ? style.copyWith(color: quiet) : style;
    final isLarge = hasLargeText(context);
    final amount = switch (this.amount) {
      final amount? when onEdit == null => MoneyText(
        amount,
        style: seen(_money(context)),
      ),
      _ => null,
    };
    final details = this.details.isEmpty
        ? null
        : Balanced(
            child: MoneyText(this.details, style: seen(styles.rowDetail)),
          );

    return MergeSemantics(
      child: Semantics(
        checked: isOn,
        child: InkWell(
          onTap: () => onChanged(!isOn),
          borderRadius: GroupedList.cornersOf(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 57),
            child: Row(
              children: [
                const SizedBox(width: 5),
                ExcludeFocus(
                  child: ExcludeSemantics(
                    child: CheckCircle(
                      isOn: isOn,
                      label: name,
                      onChanged: onChanged,
                    ),
                  ),
                ),
                if (_hasTile(context)) ...[
                  const SizedBox(width: 3),
                  IconTile(icon, tint: _isQuiet ? MoneyTint.neutral : tint),
                  const SizedBox(width: 12),
                ] else
                  const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 7,
                      bottom: keepFree > 0 ? 0 : 7,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoneyText(name, style: seen(styles.rowTitle)),
                        if (isAlone) ?details,
                        if (isTight)
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: keepFree > 0 ? 48 : 0,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: isAlone
                                      ? const SizedBox.shrink()
                                      : details ?? const SizedBox.shrink(),
                                ),
                                const SizedBox(width: _gap),
                                amount ?? SizedBox(width: keepFree),
                              ],
                            ),
                          )
                        else
                          ?details,
                        if (isLarge) ?amount,
                      ],
                    ),
                  ),
                ),
                if (amount != null && !isLarge && !isTight) ...[
                  const SizedBox(width: _gap),
                  amount,
                ],
                SizedBox(width: onEdit == null ? _textEnd : _gap),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _aroundMoney = 13.0 + 7 + 16 + 11;

  static double _fieldWidth(BuildContext context) =>
      MediaQuery.widthOf(context) < 350 ? 96 : 112;

  Widget _field(BuildContext context, double money) {
    final palette = Palette.of(context);
    return MergeSemantics(
      child: Semantics(
        label: Texts.of(context).editAmountOf(name),
        child: TextButton(
          onPressed: onEdit,
          // 40 high, and 48 to the touch.
          style: TextButton.styleFrom(
            minimumSize: Size(_fieldWidth(context), 40),
            padding: const EdgeInsetsDirectional.only(start: 13, end: 11),
            alignment: AlignmentDirectional.centerEnd,
            backgroundColor: palette.field,
            tapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.standard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.field),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 7,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: hasLargeText(context)
                      ? const BoxConstraints()
                      : BoxConstraints(maxWidth: money),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MoneyText(
                      amount!,
                      style: _money(context)
                          .copyWith(color: _isQuiet ? palette.quiet : null),
                    ),
                  ),
                ),
              ),
              LineIcon(AppIcon.pencil, size: 16, color: palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow(this.offer);

  final Offer offer;

  static const _aroundWords = 13.0;
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final reason = switch (offer.reason) {
      // Three lines are higher than the button beside them.
      final reason? => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Balanced(child: MoneyText(reason, style: styles.rowDetail)),
      ),
      null => null,
    };
    final words = styles.smallButton.copyWith(
      fontFeatures: styles.inText.fontFeatures,
    );
    final chip = OutlinedButton(
      onPressed: offer.onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 38),
        padding: const EdgeInsets.symmetric(
          horizontal: _aroundWords,
          vertical: 4,
        ),
        foregroundColor: styles.ink,
        side: BorderSide(color: styles.link, width: 1.5),
        textStyle: words,
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      ),
      child: WholeWords(offer.action, words, child: MoneyText(offer.action)),
    );
    // Read together, so that the button is about something.
    return MergeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final button = math.max(
            48,
            widthOfText(context, offer.action, words) + 2 * _aroundWords,
          );
          final isBeside =
              reason != null &&
              !hasLargeText(context) &&
              namesFit(
                context,
                offer.reason!,
                styles.rowDetail,
                width: box.maxWidth - _gap - button,
                lines: 3,
              );
          return isBeside
              ? Row(
                  spacing: _gap,
                  children: [
                    Expanded(child: reason),
                    chip,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [?reason, chip],
                );
        },
      ),
    );
  }
}
