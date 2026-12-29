import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/event_link.dart';
import '../../l10n/app_localizations.dart';
import '../../state/event_counter.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/text_styles.dart';

/// What the user shares with Event Counter, and what that means.
class EventCounterScreen extends ConsumerWidget {
  const EventCounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final stored = ref.watch(linkSharingProvider);
    if (!stored.hasValue) {
      return HeroPage(title: texts.eventCounter, slivers: const []);
    }
    final sharing = stored.requireValue;
    final isHidden = ref.watch(hideAmountsProvider).value ?? false;
    final store = ref.read(settingsStoreProvider);

    return HeroPage(
      title: texts.eventCounter,
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            GroupedList(
              children: [
                SwitchRow(
                  icon: AppIcon.calendar,
                  title: texts.eventCounterDates,
                  details: texts.eventCounterDatesHint,
                  isOn: sharing.dates,
                  // The amounts are asked about anew each time.
                  onChanged: (isOn) =>
                      store.setLinkSharing(LinkSharing(dates: isOn)),
                ),
                if (sharing.dates)
                  SwitchRow(
                    icon: AppIcon.eye,
                    title: texts.eventCounterAmounts,
                    details: texts.eventCounterAmountsHint,
                    isOn: sharing.amounts,
                    onChanged: (isOn) => store.setLinkSharing(
                      LinkSharing(dates: true, amounts: isOn),
                    ),
                  ),
              ],
            ),
            // Said in any case, so that nobody finds out afterwards.
            for (final text in [
              if (sharing.amounts && isHidden) texts.eventCounterAppHides,
              texts.eventCounterSees,
              texts.eventCounterWarning,
              texts.eventCounterForms,
            ])
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: Balanced(
                  child: Text(text, style: TextStyles.of(context).rowDetail),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
