import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';
import '../../state/language.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/languages.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import 'choice.dart';

/// Which language the app speaks. Each one is written in its own letters, so
/// that the way back can be found from any of them.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final chosen = ref.watch(chosenLanguageProvider).value;

    Future<void> choose(String? language) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(chosenLanguageProvider.notifier).choose(language);
      } on Object {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(texts.saveFailed)));
      }
    }

    Future<void> report() async {
      final messenger = ScaffoldMessenger.of(context);
      if (await ref.read(webPageProvider)(problemsUrl)) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(problemsUrl)));
    }

    return HeroPage(
      title: texts.language,
      space: 26,
      hero: Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
        child: Row(
          spacing: 14,
          children: [
            // Large text needs all of the room.
            if (!hasLargeText(context))
              const IconTile.category(AppIcon.globe, tint: MoneyTint.need),
            Expanded(
              child: Builder(
                builder: (context) => Balanced(
                  child: Text(
                    texts.languageIntro,
                    style: TextStyles.of(context).body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            GroupedList(
              lineStart: GroupedList.settingLine,
              children: [
                ChoiceRow(
                  name: texts.languageOfPhone,
                  details:
                      languageNames[appLocale(
                        chosen: null,
                        phone: withoutChosen(
                          chosen,
                          ref.watch(phoneLocalesProvider),
                        ),
                        country: null,
                      ).languageCode],
                  isChosen: chosen == null,
                  onTap: () => choose(null),
                ),
                for (final language in spokenLanguages)
                  ChoiceRow(
                    name: languageNames[language]!,
                    language: language,
                    isChosen: chosen == language,
                    onTap: () => choose(language),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Balanced(
                child: Text(texts.languageIsNew, style: styles.bodySoft),
              ),
            ),
            GroupedList(
              lineStart: GroupedList.settingLine,
              children: [
                SettingRow(
                  icon: AppIcon.pencil,
                  title: texts.languageReport,
                  details: texts.aboutProblemHint,
                  trailing: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 2),
                    child: LineIcon(
                      AppIcon.openLink,
                      size: 18,
                      label: texts.opensBrowser,
                      color: Palette.of(context).quiet,
                    ),
                  ),
                  onTap: report,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
