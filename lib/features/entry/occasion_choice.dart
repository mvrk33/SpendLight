import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/icons.dart';
import '../../ui/occasion_look.dart';
import '../../ui/palette.dart';
import 'entry_questions.dart';

/// Whether an expense is for a festival, a wedding or the like. Nothing at all
/// unless one is near. An expense that exists can join any that is not over yet.
class OccasionChoice extends ConsumerWidget {
  const OccasionChoice({
    required this.place,
    required this.isNew,
    required this.onChanged,
    this.padding = EdgeInsets.zero,
    this.isInRow = false,
    super.key,
  });

  final OccasionPlace place;
  final bool isNew;

  /// Null while it cannot be changed.
  final void Function(OccasionPlace place, OccasionView? view)? onChanged;

  /// Around the choice, and gone together with it.
  final EdgeInsetsGeometry padding;

  /// Whether it stands beside others, rather than on a line of its own.
  final bool isInRow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final offered = [
      for (final view
          in ref.watch(occasionsProvider).value ?? const <OccasionView>[])
        if (view.id == place.id || (isNew ? view.isNear(today) : !view.isDone))
          view,
    ];
    if (offered.isEmpty) return const SizedBox.shrink();
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final view = offered.where((o) => o.id == place.id).firstOrNull;
    final cost = view?.costs.where((c) => c.id == place.costId).firstOrNull;
    final only = offered.length == 1 ? offered.single : null;

    Future<void> ask() async {
      final chosen = await askOccasion(
        context,
        choices: offered,
        // Without one that was removed since then.
        chosen: (id: view?.id, costId: cost?.id),
      );
      if (chosen == null || !context.mounted) return;
      onChanged?.call(
        chosen,
        offered.where((o) => o.id == chosen.id).firstOrNull,
      );
    }

    return Padding(
      padding: padding,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: isInRow ? 1 : null,
        child: ChoiceChip(
          avatar: LineIcon(
            occasionIcon((view ?? only ?? offered.first).row.kind),
            size: 20,
            color: view == null ? palette.link : palette.onChosen,
          ),
          label: Text(
            view == null
                ? only == null
                      ? texts.occasionForAny
                      : texts.occasionForOne(only.name)
                : cost == null
                ? texts.occasionFor(view.name)
                : texts.occasionForCost(view.name, cost.name),
            overflow: TextOverflow.ellipsis,
          ),
          selected: view != null,
          showCheckmark: false,
          onSelected: onChanged == null
              ? null
              : (_) {
                  // One tap is enough where there is nothing to choose from.
                  if (only != null && only.costs.isEmpty) {
                    return view == null
                        ? onChanged!((id: only.id, costId: null), only)
                        : onChanged!(nowhere, null);
                  }
                  ask();
                },
        ),
      ),
    );
  }
}
