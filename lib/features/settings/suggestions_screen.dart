import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/section_header.dart';
import '../../ui/text_styles.dart';

/// Which suggestions the app may make, with a switch for each kind.
class SuggestionsScreen extends ConsumerWidget {
  const SuggestionsScreen({super.key});

  static const _adding = [
    SuggestionKind.usual,
    SuggestionKind.notes,
    SuggestionKind.leaves,
    SuggestionKind.twice,
    SuggestionKind.bills,
  ];
  static const _ahead = [
    SuggestionKind.range,
    SuggestionKind.monthly,
    SuggestionKind.amounts,
    SuggestionKind.yearly,
    SuggestionKind.festivals,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final stored = ref.watch(choicesProvider);
    final choices = stored.value ?? const SuggestionChoices();
    final actions = ref.read(suggestionActionsProvider);

    Widget group(List<SuggestionKind> kinds) => GroupedList(
      lineStart: GroupedList.settingLine,
      children: [
        for (final kind in kinds)
          SwitchRow(
            icon: _icon(kind),
            title: kindName(texts, kind),
            details: _hint(texts, kind),
            isOn: choices.wants(kind),
            onChanged: stored.hasValue
                ? (on) => actions.turn(kind, on: on)
                : null,
          ),
      ],
    );

    Future<void> askAgain() async {
      final messenger = ScaffoldMessenger.of(context);
      await actions.askAgain();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texts.suggestionsAsksAgain)));
    }

    return HeroPage(
      title: texts.suggestions,
      space: 26,
      hero: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
        child: Row(
          spacing: 14,
          children: [
            // Large text needs all of the room.
            if (!hasLargeText(context))
              const IconTile.category(AppIcon.bulb, tint: MoneyTint.need),
            Expanded(
              child: Builder(
                builder: (context) => Text(
                  texts.suggestionsIntro,
                  style: TextStyles.of(context).body,
                ),
              ),
            ),
          ],
        ),
      ),
      slivers: [
        SliverList.list(
          children: [
            GroupTitle(texts.suggestionsAdding),
            group(_adding),
            GroupTitle(texts.suggestionsAhead),
            group(_ahead),
            // Only once there was a No.
            if (choices.no.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: LinkButton(
                    texts.suggestionsAskAgain,
                    icon: AppIcon.undo,
                    onPressed: askAgain,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

AppIcon _icon(SuggestionKind kind) => switch (kind) {
  SuggestionKind.usual => AppIcon.bolt,
  SuggestionKind.notes => AppIcon.pencil,
  SuggestionKind.bills => AppIcon.receipt,
  SuggestionKind.twice => AppIcon.repeat,
  SuggestionKind.leaves => AppIcon.wallet,
  SuggestionKind.range => AppIcon.gauge,
  SuggestionKind.monthly => AppIcon.calendar,
  SuggestionKind.amounts => AppIcon.list,
  SuggestionKind.yearly => AppIcon.umbrella,
  SuggestionKind.festivals => AppIcon.fireworks,
};

String _hint(Texts texts, SuggestionKind kind) => switch (kind) {
  SuggestionKind.usual => texts.suggestUsualHint,
  SuggestionKind.notes => texts.suggestNotesHint,
  SuggestionKind.bills => texts.suggestBillsHint,
  SuggestionKind.twice => texts.suggestTwiceHint,
  SuggestionKind.leaves => texts.suggestLeavesHint,
  SuggestionKind.range => texts.suggestRangeHint,
  SuggestionKind.monthly => texts.suggestMonthlyHint,
  SuggestionKind.amounts => texts.suggestAmountsHint,
  SuggestionKind.yearly => texts.suggestYearlyHint,
  SuggestionKind.festivals => texts.suggestFestivalsHint,
};
