import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'balanced_text.dart';
import 'icons.dart';
import 'nav_bar.dart';
import 'text_styles.dart';

/// In place of what could not be read.
class ReadFailed extends StatelessWidget {
  const ReadFailed({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return EmptyState(
      icon: AppIcon.info,
      title: texts.readFailedTitle,
      body: texts.readFailedBody,
      action: FilledButton(onPressed: onRetry, child: Text(texts.tryAgain)),
    );
  }
}

/// What a page or list says while there is nothing on it yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.body,
    this.icon,
    this.action,
    super.key,
  });

  final String title;
  final String body;
  final AppIcon? icon;

  /// A button that starts it.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(28, 28, 28, roomBelow(context)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            children: [
              if (icon case final icon?) ...[
                IconTile.category(icon),
                const SizedBox(height: 14),
              ],
              Semantics(
                header: true,
                // Read out when a page becomes empty, as after going to
                // another month.
                liveRegion: true,
                child: Text(
                  title,
                  style: styles.section,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 6),
              Balanced(
                child: Text(
                  body,
                  style: styles.bodySoft,
                  textAlign: TextAlign.center,
                ),
              ),
              if (action case final action?) ...[
                const SizedBox(height: 16),
                action,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
