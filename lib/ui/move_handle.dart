import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'palette.dart';

/// Moves a row of a list: by dragging, or with a menu, because not everybody
/// can drag.
class MoveHandle extends StatelessWidget {
  const MoveHandle({
    required this.index,
    required this.count,
    required this.onMove,
    required this.name,
    this.isSaid = false,
    super.key,
  });

  final int index;
  final int count;
  final void Function(int from, int to) onMove;

  /// Of what is being moved, for screen readers.
  final String name;

  /// Says where it went, on pages that do not show it in words.
  final bool isSaid;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (count < 2) return const SizedBox.shrink();
    final ink = Palette.of(context).ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<int>(
          icon: LineIcon(AppIcon.more, color: ink),
          tooltip: texts.moveItem(name),
          onSelected: (to) {
            onMove(index, to);
            if (!isSaid) return;
            SemanticsService.sendAnnouncement(
              View.of(context),
              texts.movedTo(name, to + 1, count),
              Directionality.of(context),
            );
          },
          itemBuilder: (context) => [
            if (index > 0) ...[
              PopupMenuItem(value: 0, child: Text(texts.moveTop)),
              PopupMenuItem(value: index - 1, child: Text(texts.moveUp)),
            ],
            if (index < count - 1) ...[
              PopupMenuItem(value: index + 1, child: Text(texts.moveDown)),
              PopupMenuItem(value: count - 1, child: Text(texts.moveBottom)),
            ],
          ],
        ),
        ExcludeSemantics(
          child: ReorderableDragStartListener(
            index: index,
            child: SizedBox.square(
              dimension: 48,
              child: LineIcon(AppIcon.grip, size: 20, stroke: 2.6, color: ink),
            ),
          ),
        ),
      ],
    );
  }
}
