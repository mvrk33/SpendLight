import 'package:material_ui/material_ui.dart';

import '../../data/live/live_spending.dart';
import '../../domain/live_spending.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_card.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// About how the phone will show it: the capsule at the top of the screen, and
/// the notification when it is opened. Each phone draws them in its own way.
class LivePicture extends StatelessWidget {
  const LivePicture(this.note, {super.key});

  final LiveNote note;

  @override
  Widget build(BuildContext context) {
    final colour = Color(
      0xFF000000 | (note.isOver ? note.overColour : note.colour),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // It repeats the amount below.
        ExcludeSemantics(child: _Capsule(note.short, colour)),
        const SizedBox(height: 8),
        MoneyCard(
          colour: colour,
          radius: Radii.sheet,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: SizedBox(width: double.infinity, child: _Card(note)),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.note);

  final LiveNote note;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final words = styles.rowDetail.copyWith(color: palette.ink);
    final title = styles.section.copyWith(color: palette.ink);
    final picture = AppIcon.values.asNameMap()[note.picture];
    final hasAmount = note.sum.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 14,
          children: [
            // Large words need all of the room.
            if (picture != null && !hasLargeText(context))
              IconPicture(picture, size: 52),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WholeWords(
                    note.title,
                    hasAmount ? words : title,
                    child: Text(note.title, style: hasAmount ? words : title),
                  ),
                  if (hasAmount)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        note.sum,
                        style: title.copyWith(
                          fontSize: 28,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  Text(hasAmount ? note.measure : note.text, style: words),
                ],
              ),
            ),
          ],
        ),
        if (note.done case final done?) ...[
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: SizedBox(
                height: 6,
                width: double.infinity,
                child: ColoredBox(
                  color: palette.track,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: done / LiveState.whole,
                    child: ColoredBox(color: palette.light),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (note.rest.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(note.rest, style: words),
        ],
        for (final row in [...note.latest, ?note.next]) ...[
          const SizedBox(height: 8),
          MergeSemantics(child: _Row(row, words)),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.row, this.style);

  final LiveRow row;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final picture = AppIcon.values.asNameMap()[row.picture];
    return Row(
      spacing: 8,
      children: [
        if (picture != null) IconPicture(picture, size: 20),
        // Below each other where they do not fit.
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(row.name, style: style),
              if (row.amount.isNotEmpty) MoneyText(row.amount, style: style),
            ],
          ),
        ),
      ],
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule(this.short, this.colour);

  final String short;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFFFFFFFF);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(color: colour, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          LineIcon(
            AppIcon.receipt,
            size: iconSizeBeside(context, 15),
            color: ink,
          ),
          if (short.isNotEmpty)
            Text(
              short,
              style: TextStyles.of(context).smallButton.copyWith(color: ink),
            ),
        ],
      ),
    );
  }
}
