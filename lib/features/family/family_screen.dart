import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/family.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/empty_state.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/member_face.dart';

/// Whom the money is spent for.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final family = ref.watch(facesProvider);
    return HeroPage(
      title: texts.family,
      footer: MainButton(
        texts.familyAdd,
        height: 56,
        onPressed: () => context.push('/family/new'),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: family.isEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: AppIcon.people,
                    title: texts.familyEmpty,
                    body: texts.familyEmptyBody,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: GroupedList(
                    children: [
                      for (final one in family)
                        ListRow(
                          key: ValueKey(one.id),
                          leading: MemberFace(one, size: 38),
                          title: one.name,
                          trailing: const RowArrow(),
                          onTap: () => context.push('/family/${one.id}'),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
