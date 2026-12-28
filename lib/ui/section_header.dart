import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'buttons.dart';
import 'large_text.dart';
import 'icons.dart';
import 'money_text.dart';
import 'text_styles.dart';

/// The title above a card, with a short note beside it and a link to more. Use
/// [Section] where the card is not a long list.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.note,
    this.action,
    this.link,
    this.linkLabel,
    this.linkIcon,
    this.opensPage = true,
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

  /// In front of the link, such as a plus.
  final AppIcon? linkIcon;

  /// Then a link without an icon ends in an arrow.
  final bool opensPage;
  final VoidCallback? onLink;

  /// Then it is higher than a plain title.
  bool get hasButton => action != null || link != null;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final note = this.note;
    final link = this.link;
    final space = hasLargeText(context) ? 8.0 : 0.0;
    return ConstrainedBox(
      // As high as the link has to be for a finger.
      constraints: BoxConstraints(
        minHeight: hasButton ? 48 : 41,
        minWidth: double.infinity,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(14, space, 12, space),
        // Large text moves the link to its own line.
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [
            Padding(
              // So that a link below the title stands right under it, and a note
              // on a second line does not touch the card.
              padding: EdgeInsetsDirectional.fromSTEB(
                8,
                hasLargeText(context) ? 0 : 5,
                0,
                hasLargeText(context) ? 0 : 5,
              ),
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
                      child: MoneyText(
                        note,
                        style: styles.sectionNote
                            .stretched(102)
                            .copyWith(fontFeatures: styles.inText.fontFeatures),
                      ),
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
                        // Close to the button before it.
                        start: action == null ? 8 : 1,
                        hasArrow: opensPage && linkIcon == null,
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

/// A [SectionHeader] with its card. The card begins right below the words, where
/// a button in the header still reacts to a touch.
class Section extends StatelessWidget {
  const Section({required this.header, required this.child, super.key});

  final SectionHeader header;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    // From the bottom, so that the header lies on top.
    verticalDirection: VerticalDirection.up,
    children: [
      child,
      // Large words need all of that room themselves.
      header.hasButton && !hasLargeText(context)
          ? _Tucked(child: header)
          : header,
    ],
  );
}

/// Takes less room than its child and still gets all touches on it.
class _Tucked extends SingleChildRenderObjectWidget {
  const _Tucked({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTucked();
}

class _RenderTucked extends RenderProxyBox {
  /// The same as its child when the words need more than one line.
  static double _heightFor(double child) => child > 48 ? child : child - 7;

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(
      Size(child!.size.width, _heightFor(child!.size.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final whole = child!.getDryLayout(constraints);
    return constraints.constrain(Size(whole.width, _heightFor(whole.height)));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(child!.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightFor(child!.getMaxIntrinsicHeight(width));

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      child!.hitTest(result, position: position);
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
