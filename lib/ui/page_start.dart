import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'palette.dart';
import 'text_styles.dart';
import 'balanced_text.dart';
import 'large_text.dart';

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

/// Moves a page back to its start, where it says what went wrong. Without that,
/// a button further down would seem to do nothing.
void showStart(BuildContext context, ScrollController scroll) {
  if (!scroll.hasClients || scroll.offset <= 0) return;
  if (MediaQuery.disableAnimationsOf(context)) {
    scroll.jumpTo(0);
  } else {
    scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }
}

/// The start of a page, in its header: a picture, what it is about, and what
/// can be done.
class PageStart extends StatelessWidget {
  const PageStart({
    this.picture,
    this.problem,
    this.title,
    this.isTitleLive = false,
    this.text,
    this.children = const [],
    super.key,
  });

  final Widget? picture;

  /// What went wrong. Before the words, so that it is in sight with large text
  /// as well.
  final String? problem;
  final String? title;

  /// Reads the title out when it changes, for a page that goes on by itself.
  final bool isTitleLive;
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
          if (problem case final problem?) ...[
            CentredProblem(problem),
            if (title != null || text != null) const SizedBox(height: 14),
          ],
          if (title case final title?)
            Semantics(
              header: true,
              liveRegion: isTitleLive,
              child: WholeWords(
                title,
                styles.pageTitle,
                child: Balanced(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: styles.pageTitle,
                  ),
                ),
              ),
            ),
          if (title != null && text != null) const SizedBox(height: 5),
          if (text case final text?)
            Balanced(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: styles.body.copyWith(
                  color: title == null ? null : styles.muted,
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// What went wrong, in the middle of the start of a page.
class CentredProblem extends StatelessWidget {
  const CentredProblem(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Balanced(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyles.of(context).body
            .copyWith(color: Palette.of(context).over),
      ),
    ),
  );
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
              if (text case final text?)
                Balanced(child: Text(text, style: styles.bodySoft)),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
