import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'balanced_text.dart';
import 'cards.dart';
import 'icons.dart';
import 'large_text.dart';
import 'money_text.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A row of a [GroupedList]: a tile, a name with a line below it, and an amount
/// or something to press. Large text moves the amount below the name.
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.details,
    this.leading,
    this.amount,
    this.note,
    this.noteColour,
    this.trailing,
    this.trailingWidth,
    this.onTap,
    this.isQuiet = false,
    this.minHeight = 57,
    this.padding = const EdgeInsetsDirectional.only(start: 13, end: 17),
    super.key,
  });

  final String title;

  /// Below the title, such as the day and the category.
  final String? details;

  /// Usually an [IconTile]. Something to press there keeps its own label.
  final Widget? leading;

  /// Written by a `MoneyFormat`, with a sign in front of it if it needs one.
  final String? amount;

  /// Below the amount, or in its place: what it is, or what a tap does.
  final String? note;

  /// Quiet unless given.
  final Color? noteColour;

  /// At the end, also with large text.
  final Widget? trailing;

  /// How wide a [trailing] with words of its own is. Where it leaves too little
  /// for the others, it goes below them.
  final double? trailingWidth;
  final VoidCallback? onTap;

  /// For what is switched off or does not count.
  final bool isQuiet;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final quiet = Palette.of(context).quiet;
    TextStyle seen(TextStyle style) =>
        isQuiet ? style.copyWith(color: quiet) : style;
    final amount = this.amount;
    final note = this.note;
    // Long ones would push the name away.
    final money = (amount?.length ?? 0) > 11
        ? styles.rowMoneySmall
        : styles.rowMoney;
    final below = styles.rowDetail.copyWith(
      color: isQuiet ? quiet : noteColour,
      fontWeight: FontWeight.w600,
    );
    double end() => math.max(
      amount == null ? 0 : widthOfText(context, amount, money),
      note == null ? 0 : widthOfText(context, note, below),
    );
    final hasEnd = amount != null || note != null;
    final trailingWidth = this.trailingWidth;
    return _Row(
      fitsTrailing: trailingWidth == null
          ? null
          : (width) =>
                widthOfLongestWord(context, title, styles.rowTitle) <= width &&
                namesFit(
                  context,
                  details ?? '',
                  styles.rowDetail,
                  width: width,
                  lines: 3,
                ),
      trailingWidth: trailingWidth ?? _Row.ofSwitch,
      leadingWidth: IconTile.usual,
      belowGap: 10,
      hasRoom: !hasEnd
          ? null
          : (width) =>
                namesFit(context, title, styles.rowTitle, width: width - end()),
      detailsFit: !hasEnd || details == null
          ? null
          : (width) =>
                widthOfLongestWord(context, details!, styles.rowDetail) <=
                width - end(),
      leading: leading,
      title: WholeWords(
        title,
        styles.rowTitle,
        child: Text(
          title,
          style: seen(styles.rowTitle),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      details: switch (details) {
        final details? when trailingWidth != null => WholeWords(
          details,
          styles.rowDetail,
          child: MoneyText(details, style: seen(styles.rowDetail)),
        ),
        final details? => MoneyText(details, style: seen(styles.rowDetail)),
        null => null,
      },
      end: switch ([
        // Smaller rather than on two lines, where it reads as two amounts.
        if (amount != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: MoneyText(amount, style: seen(money)),
          ),
        if (note != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: MoneyText(note, style: below),
          ),
      ]) {
        [] => null,
        [final only] => only,
        final both => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: hasLargeText(context)
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: both,
        ),
      },
      trailing: trailing,
      onTap: onTap,
      minHeight: minHeight,
      padding: padding,
    );
  }
}

/// A row that opens a setting and says what it is now.
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.details,
    this.value,
    this.trailing = const RowArrow(),
    this.isDanger = false,
    super.key,
  });

  final AppIcon icon;
  final String title;
  final String? details;
  final String? value;

  /// An arrow, unless the row leads somewhere else than to another page.
  final Widget trailing;

  /// For what cannot be taken back.
  final bool isDanger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final color = isDanger ? Palette.of(context).over : null;
    final value = this.value;
    return _Row(
      hasRoom: value == null
          ? null
          : (width) =>
                widthOfText(context, title, styles.settingTitle) +
                    widthOfText(context, value, styles.bodySoft) <=
                width,
      isEndBelow: true,
      leading: _SettingIcon(icon, color: color),
      title: Text(title, style: styles.settingTitle.copyWith(color: color)),
      details: switch (details) {
        final details? => Balanced(
          child: Text(details, style: styles.rowDetail),
        ),
        null => null,
      },
      end: value == null ? null : MoneyText(value, style: styles.bodySoft),
      trailing: trailing,
      trailingGap: 4,
      onTap: onTap,
      minHeight: details == null ? 50 : 58,
      padding: _settingPadding,
    );
  }
}

/// A setting that is on or off.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.title,
    required this.isOn,
    required this.onChanged,
    this.icon,
    this.details,
    super.key,
  });

  final AppIcon? icon;
  final String title;
  final String? details;
  final bool isOn;

  /// Null while it cannot be changed.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final onChanged = this.onChanged;
    // One thing for a screen reader: the name and whether it is on.
    return MergeSemantics(
      child: _Row(
        fitsTrailing: (width) =>
            widthOfLongestWord(context, title, styles.settingTitle) <= width &&
            widthOfLongestWord(context, details ?? '', styles.rowDetail) <=
                width,
        leading: icon == null ? null : _SettingIcon(icon!),
        title: WholeWords(
          title,
          styles.settingTitle,
          child: Text(title, style: styles.settingTitle),
        ),
        details: switch (details) {
          final details? => WholeWords(
            details,
            styles.rowDetail,
            child: Balanced(child: Text(details, style: styles.rowDetail)),
          ),
          null => null,
        },
        trailing: ExcludeFocus(
          child: Switch(value: isOn, onChanged: onChanged),
        ),
        onTap: onChanged == null ? null : () => onChanged(!isOn),
        isButton: false,
        minHeight: details == null ? 50 : 58,
        padding: _settingPadding,
      ),
    );
  }
}

const _settingPadding = EdgeInsetsDirectional.only(start: 15, end: 9);

/// Says that a row opens something.
class RowArrow extends StatelessWidget {
  const RowArrow({super.key});

  @override
  Widget build(BuildContext context) =>
      LineIcon(AppIcon.next, size: 20, color: Palette.of(context).quiet);
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.icon, {this.color});

  final AppIcon icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: hasPicture(icon)
        ? IconPicture(icon, size: 26)
        : SizedBox.square(
            dimension: 26,
            child: Center(
              child: LineIcon(
                icon,
                size: 24,
                color: color ?? Palette.of(context).link,
              ),
            ),
          ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.minHeight,
    required this.padding,
    this.leading,
    this.details,
    this.end,
    this.hasRoom,
    this.detailsFit,
    this.isEndBelow = false,
    this.trailing,
    this.fitsTrailing,
    this.trailingGap = 12,
    this.trailingWidth = ofSwitch,
    this.leadingWidth = 26,
    this.belowGap = 0,
    this.onTap,
    this.isButton = true,
  });

  final Widget title;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final Widget? leading;
  final Widget? details;

  /// The amount or value, which goes below the title when the text is large.
  final Widget? end;

  /// Whether the title has room beside [end] in this width. Without this it
  /// always has.
  final bool Function(double width)? hasRoom;

  /// Whether the longest word of [details] has room beside [end]. Where it has
  /// not, [end] has a line of its own.
  final bool Function(double width)? detailsFit;

  /// Where there is no room beside the title, [end] begins below it.
  final bool isEndBelow;
  final Widget? trailing;

  /// Whether the words read well in this width beside [trailing]. Without this
  /// they always do. It goes below them otherwise.
  final bool Function(double width)? fitsTrailing;
  final double trailingGap;

  /// Only for [fitsTrailing].
  final double trailingWidth;
  final double leadingWidth;

  /// Under [trailing] where it stands below the words.
  final double belowGap;
  final VoidCallback? onTap;
  final bool isButton;

  @override
  Widget build(BuildContext context) {
    final hasRoom = this.hasRoom;
    final words = hasRoom == null || hasLargeText(context)
        ? _words(context)
        : LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth - _endGap;
              final isAlone = !(detailsFit?.call(width) ?? true);
              return _words(
                context,
                isTight: isAlone || !hasRoom(width),
                isEndAlone: isAlone,
              );
            },
          );

    final fitsTrailing = this.fitsTrailing;
    return fitsTrailing == null
        ? _row(context, words)
        : LayoutBuilder(
            builder: (context, box) => _row(
              context,
              words,
              isTrailingBelow: !fitsTrailing(
                box.maxWidth -
                    padding.horizontal -
                    (leading == null ? 0 : leadingWidth + 12) -
                    trailingGap -
                    trailingWidth,
              ),
            ),
          );
  }

  /// How wide a switch is.
  static const ofSwitch = 60.0;

  Widget _row(
    BuildContext context,
    Widget words, {
    bool isTrailingBelow = false,
  }) {
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      // The words say it, so that what can be pressed beside them stays apart.
      excludeFromSemantics: true,
      borderRadius: GroupedList.cornersOf(context),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: padding,
          child: _around(
            below: isTrailingBelow
                ? Padding(
                    padding: EdgeInsets.only(bottom: belowGap),
                    child: trailing,
                  )
                : null,
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: onTap != null && isButton
                    ? MergeSemantics(
                        child: Semantics(
                          button: true,
                          onTap: onTap,
                          child: words,
                        ),
                      )
                    : MergeSemantics(child: words),
              ),
              if (trailing != null && !isTrailingBelow) ...[
                SizedBox(width: trailingGap),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }

  static Widget _around({
    required List<Widget> children,
    required Widget? below,
  }) {
    final row = Row(children: children);
    return below == null
        ? row
        : Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [row, below],
          );
  }

  static const _endGap = 12.0;

  /// [isTight] gives the title the whole width, with the amount at the end of
  /// the line below.
  Widget _words(
    BuildContext context, {
    bool isTight = false,
    bool isEndAlone = false,
  }) {
    final isLarge = hasLargeText(context);
    final gap = isLarge ? 2.0 : 0.0;
    // High enough for a finger, also where a screen reader outlines it.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: isLarge ? 10 : 7),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  if (isEndAlone) ?details,
                  if (end case final end? when isTight && !isEndBelow)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: isEndAlone
                              ? const SizedBox.shrink()
                              : details ?? const SizedBox.shrink(),
                        ),
                        const SizedBox(width: _endGap),
                        // A long note gets smaller rather than cut off.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.widthOf(context) * 0.55,
                          ),
                          child: end,
                        ),
                      ],
                    )
                  else if (details case final details?) ...[
                    SizedBox(height: gap),
                    details,
                  ],
                  if (end case final end?
                      when isLarge || isTight && isEndBelow) ...[
                    SizedBox(height: gap),
                    end,
                  ],
                ],
              ),
            ),
          ),
          if (end case final end? when !isLarge && !isTight) ...[
            const SizedBox(width: _endGap),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.widthOf(context) * 0.42,
              ),
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.end,
                child: end,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
