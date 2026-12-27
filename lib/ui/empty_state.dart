import 'package:material_ui/material_ui.dart';

import 'cards.dart';
import 'nav_bar.dart';
import 'text_styles.dart';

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
  final Widget? icon;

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
                IconTile(icon: icon, size: 46),
                const SizedBox(height: 14),
              ],
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: styles.section,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 6),
              Text(body, style: styles.bodySoft, textAlign: TextAlign.center),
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
