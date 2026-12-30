import 'package:material_ui/material_ui.dart';

import '../../domain/event_link.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/text_styles.dart';

/// Asks what Event Counter may see. Null when it was tapped away.
Future<LinkSharing?> askLinkSharing(BuildContext context) =>
    showModalBottomSheet<LinkSharing>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _LinkQuestion(),
    );

class _LinkQuestion extends StatelessWidget {
  const _LinkQuestion();

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    void answer(LinkSharing sharing) => Navigator.pop(context, sharing);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        24,
        20,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 18,
            children: [
              IconPicture(AppIcon.calendar, size: 52),
              IconPicture(AppIcon.repeat, size: 26),
              IconPicture(AppIcon.wallet, size: 52),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              texts.linkAsk,
              textAlign: TextAlign.center,
              style: styles.pageTitle,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            texts.linkAskBody,
            textAlign: TextAlign.center,
            style: styles.body,
          ),
          const SizedBox(height: 20),
          MainButton(
            texts.linkAskAll,
            onPressed: () =>
                answer(const LinkSharing(dates: true, amounts: true)),
          ),
          const SizedBox(height: 10),
          MainButton(
            texts.linkAskDates,
            kind: MainButtonKind.outline,
            onPressed: () => answer(const LinkSharing(dates: true)),
          ),
          LinkButton(
            texts.linkAskNo,
            isQuiet: true,
            onPressed: () => answer(const LinkSharing()),
          ),
        ],
      ),
    );
  }
}
