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
    this.amount,
    this.onChanged,
    this.onEdit,
    this.onOpen,
    this.offer,
    this.isOffer = false,
    super.key,
  });

  final String name;
  final String details;
  final AppIcon icon;
  final MoneyTint tint;
  final bool isOn;

  /// Written by a `MoneyFormat`.
  final String? amount;

  /// Null for what the month has already.
  final ValueChanged<bool>? onChanged;

  /// Without this the amount is only text.
  final VoidCallback? onEdit;

  /// Opens what cannot be switched.
  final VoidCallback? onOpen;
  final Offer? offer;

  /// Something new, which must not look switched off before it was looked at.
  final bool isOffer;

  bool get _isQuiet => !isOn && !isOffer;

  /// Small phones and large text need the room of the tile for the name.
  static bool _hasTile(BuildContext context) =>
      !hasLargeText(context) && MediaQuery.widthOf(context) >= 350;

  /// Where the names start, and with them the lines between the rows.
  static double lineStart(BuildContext context) => _hasTile(context) ? 106 : 59;

  static const lineEnd = 9.0;

  @override
  Widget build(BuildContext context) {
    final isLarge = hasLargeText(context);
    final end = _amount(context);
    final offer = this.offer;
    final start = lineStart(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _name(context)),
            if (end != null && !isLarge) ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.widthOf(context) * 0.42,
                ),
                child: end,
              ),
              SizedBox(width: onEdit == null ? 17 : lineEnd),
            ],
          ],
        ),
        if (end != null && isLarge)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: onEdit == null ? start : start - 13,
              end: lineEnd,
              bottom: onEdit == null ? 10 : 4,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: end,
            ),
          ),
        if (offer != null)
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
  }

  /// The check and the words are one thing, for a finger and a screen reader.
  Widget _name(BuildContext context) {
    final styles = TextStyles.of(context);
    final quiet = Palette.of(context).quiet;
    TextStyle seen(TextStyle style) =>
        _isQuiet ? style.copyWith(color: quiet) : style;
    final onChanged = this.onChanged;
    final canChange = onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: canChange ? isOn : null,
        button: !canChange,
        child: InkWell(
          onTap: canChange ? () => onChanged(!isOn) : onOpen,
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
                    padding: const EdgeInsetsDirectional.only(
                      top: 7,
                      bottom: 7,
                      end: 8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoneyText(name, style: seen(styles.rowTitle)),
                        if (details.isNotEmpty)
                          MoneyText(details, style: seen(styles.rowDetail)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _amount(BuildContext context) {
    final amount = this.amount;
    if (amount == null) return null;
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final style =
        (amount.length > 10 ? styles.rowMoneySmall : styles.fieldMoney)
            .copyWith(color: _isQuiet ? palette.quiet : null);
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: MoneyText(amount, style: style),
    );
    if (onEdit == null) return text;
    return MergeSemantics(
      child: Semantics(
        label: Texts.of(context).editAmountOf(name),
        child: TextButton(
          onPressed: onEdit,
          // 40 high, and 48 to the touch.
          style: TextButton.styleFrom(
            minimumSize: Size(MediaQuery.widthOf(context) < 350 ? 96 : 112, 40),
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
              Flexible(child: text),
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

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final reason = switch (offer.reason) {
      final reason? => MoneyText(reason, style: styles.rowDetail),
      null => null,
    };
    final chip = OutlinedButton(
      onPressed: offer.onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 38),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
        foregroundColor: styles.ink,
        side: BorderSide(color: styles.link, width: 1.5),
        textStyle: styles.smallButton.copyWith(
          fontFeatures: styles.inText.fontFeatures,
        ),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      ),
      child: MoneyText(offer.action),
    );
    // Read together, so that the button is about something.
    return MergeSemantics(
      child: reason == null || hasLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [?reason, chip],
            )
          : Row(
              spacing: 10,
              children: [
                Expanded(child: reason),
                chip,
              ],
            ),
    );
  }
}
