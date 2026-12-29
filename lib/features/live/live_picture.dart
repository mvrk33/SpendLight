import 'package:material_ui/material_ui.dart';

import '../../data/live/live_spending.dart';
import '../../domain/live_spending.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// About how the phone will show it: the capsule at the top of the screen, and
/// the notification. Each phone draws them in its own way.
class LivePicture extends StatelessWidget {
  const LivePicture(this.note, {super.key});

  final LiveNote note;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.header;
    final styles = TextStyles.of(context);
    final quiet = styles.rowDetail.copyWith(color: palette.muted);
    final title = styles.section.copyWith(color: palette.ink);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(Radii.sheet),
        border: Border.all(color: palette.edge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // It repeats the amount below.
          ExcludeSemantics(child: _Capsule(note.short)),
          const SizedBox(height: 10),
          WholeWords(note.title, title, child: Text(note.title, style: title)),
          const SizedBox(height: 2),
          MoneyText(note.text, style: quiet),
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
                      child: ColoredBox(color: palette.accent),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule(this.short);

  final String short;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.header;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: palette.accent,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          LineIcon(
            AppIcon.receipt,
            size: iconSizeBeside(context, 15),
            color: palette.onAccent,
          ),
          if (short.isNotEmpty)
            Text(
              short,
              style: TextStyles.of(context).smallButton
                  .copyWith(color: palette.onAccent),
            ),
        ],
      ),
    );
  }
}
