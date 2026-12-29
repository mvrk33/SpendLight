import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';
import '../../ui/cards.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import 'app_sign.dart';

/// What this is, who may use it, and where to read or ask more.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);

    Future<void> open(String url) async {
      final messenger = ScaffoldMessenger.of(context);
      if (await ref.read(webPageProvider)(url)) return;
      // Then at least the address can be typed somewhere else.
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(url)));
    }

    Widget link(AppIcon icon, String title, String url, {String? details}) =>
        SettingRow(
          icon: icon,
          title: title,
          details: details,
          trailing: Padding(
            padding: const EdgeInsetsDirectional.only(end: 2),
            child: LineIcon(
              AppIcon.openLink,
              size: 18,
              label: texts.opensBrowser,
              color: Palette.of(context).quiet,
            ),
          ),
          onTap: () => open(url),
        );
    Widget group(List<Widget> rows) =>
        GroupedList(lineStart: GroupedList.settingLine, children: rows);

    return HeroPage(
      title: texts.about,
      space: 28,
      hero: const _Intro(),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            group([
              link(
                AppIcon.person,
                developerName,
                developerUrl,
                details: texts.aboutDeveloper,
              ),
            ]),
            const SizedBox(height: 12),
            group([
              link(
                AppIcon.lock,
                texts.aboutPrivacy,
                privacyUrl,
                details: texts.aboutPrivacyHint,
              ),
              link(
                AppIcon.file,
                texts.aboutSource,
                sourceUrl,
                details: texts.aboutSourceHint,
              ),
              SettingRow(
                icon: AppIcon.list,
                title: texts.aboutLicences,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: texts.appName,
                  applicationVersion: appVersion,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            group([
              link(
                AppIcon.bulb,
                texts.aboutProblem,
                problemsUrl,
                details: texts.aboutProblemHint,
              ),
              link(AppIcon.wrench, texts.aboutSecurity, securityUrl),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 18, 36, 12),
              child: Balanced(
                child: Text(
                  texts.aboutAdvice,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).rowDetail,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 16,
            children: [
              const AppSign(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Never broken in two, however large text is.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(texts.appName, style: styles.lockTitle),
                    ),
                    Text(
                      texts.aboutVersion(appVersion),
                      style: styles.bodySoft,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Balanced(child: Text(texts.aboutBody, style: styles.body)),
        ],
      ),
    );
  }
}
