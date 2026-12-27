import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/text_styles.dart';

/// Turns while something is going on. It stands in the title row, which never
/// scrolls away, and leaves the rest of the page where it is.
class WorkingSign extends StatelessWidget {
  const WorkingSign({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: Center(
      child: Semantics(
        liveRegion: true,
        label: Texts.of(context).working,
        child: const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.6,
            strokeCap: StrokeCap.round,
          ),
        ),
      ),
    ),
  );
}

/// The start of a page, in its ink room: a picture, what it is about, and what
/// can be done.
class PageStart extends StatelessWidget {
  const PageStart({
    this.picture,
    this.title,
    this.text,
    this.children = const [],
    super.key,
  });

  final Widget? picture;
  final String? title;
  final String? text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (picture case final picture?) ...[
            picture,
            const SizedBox(height: 16),
          ],
          if (title case final title?)
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: styles.pageTitle,
              ),
            ),
          if (title != null && text != null) const SizedBox(height: 5),
          if (text case final text?)
            Text(
              text,
              textAlign: TextAlign.center,
              style: styles.body.copyWith(
                color: title == null ? null : styles.muted,
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// A title, what it is for, and the card it is about.
class ExplainedSection extends StatelessWidget {
  const ExplainedSection({
    required this.title,
    required this.child,
    this.text,
    super.key,
  });

  final String title;
  final String? text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: styles.section),
              ),
              if (text case final text?) Text(text, style: styles.bodySoft),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
