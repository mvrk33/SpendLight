import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';

/// What this is, who may use it, and where to read or ask more.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;

    Future<void> open(String url) async {
      final messenger = ScaffoldMessenger.of(context);
      if (await ref.read(webPageProvider)(url)) return;
      // Then at least the address can be typed somewhere else.
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(url)));
    }

    Widget link(String title, String url, {String? hint}) => ListTile(
      onTap: () => open(url),
      title: Text(title, style: styles.bodyLarge),
      subtitle: hint == null ? null : Text(hint, style: styles.labelMedium),
      trailing: Icon(
        Icons.open_in_new,
        semanticLabel: texts.opensBrowser,
        size: 20,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(texts.about)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.appName, style: styles.headlineSmall),
                Text(texts.aboutVersion(appVersion), style: styles.bodyMedium),
                const SizedBox(height: 12),
                Text(texts.aboutBody, style: styles.bodyLarge),
                const SizedBox(height: 12),
                Text(texts.aboutAdvice, style: styles.bodyMedium),
              ],
            ),
          ),
          const Divider(),
          link(texts.aboutPrivacy, privacyUrl, hint: texts.aboutPrivacyHint),
          link(texts.aboutSource, sourceUrl, hint: texts.aboutSourceHint),
          link(texts.aboutProblem, problemsUrl, hint: texts.aboutProblemHint),
          link(texts.aboutSecurity, securityUrl),
          ListTile(
            onTap: () => showLicensePage(
              context: context,
              applicationName: texts.appName,
              applicationVersion: appVersion,
            ),
            title: Text(texts.aboutLicences, style: styles.bodyLarge),
            trailing: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
