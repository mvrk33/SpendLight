import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'money_text.dart';
import 'text_styles.dart';

/// The title above a card, with a short note beside it and a link to more.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.note,
    this.action,
    this.link,
    this.linkLabel,
    this.linkIcon,
    this.onLink,
    super.key,
  });

  final String title;

  /// Such as what is still to pay.
  final String? note;

  /// Before the link, such as a button with a magnifying glass.
  final Widget? action;
  final String? link;

  /// The link for a screen reader. "See all" alone does not say what.
  final String? linkLabel;

  /// In front of the link, such as a plus. Without one it ends in an arrow.
  final Widget? linkIcon;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final note = this.note;
    final link = this.link;
    final hasButton = action != null || link != null;
    return ConstrainedBox(
      // As high as the link has to be for a finger.
      constraints: BoxConstraints(
        minHeight: hasButton ? 48 : 41,
        minWidth: double.infinity,
      ),
      child: Padding(
        // Words end level with the cards, and an arrow a little further out.
        padding: EdgeInsetsDirectional.only(
          start: 14,
          end: linkIcon == null ? 7 : 12,
        ),
        // Large text moves the link to its own line.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [
            Padding(
              // So that a link below the title stands right under it.
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: Wrap(
                spacing: 9,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: styles.section),
                  ),
                  if (note != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: MoneyText(note, style: styles.sectionNote),
                    ),
                ],
              ),
            ),
            if (hasButton)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (action case final action?)
                    IconTheme.merge(
                      data: IconThemeData(color: styles.link),
                      child: action,
                    ),
                  if (link != null)
                    Flexible(
                      child: LinkButton(
                        link,
                        label: linkLabel,
                        icon: linkIcon,
                        hasArrow: linkIcon == null && onLink != null,
                        onPressed: onLink,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// The small title above a group of settings.
class GroupTitle extends StatelessWidget {
  const GroupTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 13, 24, 6),
    child: Semantics(
      header: true,
      child: Text(title, style: TextStyles.of(context).group),
    ),
  );
}
