import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../domain/updates.dart' show releasePage;
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';
import '../../state/providers.dart';
import '../../state/updates.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/page_start.dart';
import '../../ui/text_styles.dart';
import 'app_sign.dart';
import 'update_parts.dart';

/// Whether there is a newer version, and the way to it. One that was found looks
/// like on the large card, which tells what is new in it.
class UpdatesScreen extends ConsumerStatefulWidget {
  const UpdatesScreen({super.key});

  @override
  ConsumerState<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends ConsumerState<UpdatesScreen> {
  final _scroll = ScrollController();

  UpdatesNotifier get _updates => ref.read(updatesProvider.notifier);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _checkNow() {
    // It says there how that goes.
    showStart(context, _scroll);
    _updates.checkNow();
  }

  void _tell(ScaffoldMessengerState messenger, String text) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _turn(bool isOn) async {
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    try {
      await _updates.turn(on: isOn);
    } on Object {
      _tell(messenger, texts.saveFailed);
    }
  }

  Future<void> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    // Without a browser the address can at least be typed somewhere else.
    if (!await ref.read(webPageProvider)(url)) _tell(messenger, url);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final state = ref.watch(updatesProvider);
    if (state is UpdatesOff) {
      return HeroPage(
        title: texts.updates,
        space: 28,
        hero: PageStart(
          picture: const Center(child: AppSign()),
          title: texts.aboutVersion(appVersion),
          text: texts.updatesElsewhere,
        ),
        slivers: const [],
      );
    }
    // The button may be far down with large text, and what comes of it stands at
    // the start. A look that nobody asked for moves nothing.
    ref.listen(updatesProvider, (before, next) {
      if (before.runtimeType != next.runtimeType &&
          before is! UpdatesLooking &&
          next is! UpdatesLooking) {
        showStart(context, _scroll);
      }
    });
    final wanted = ref.watch(updatesWantedProvider);
    final isBusy =
        state is! UpdatesIdle &&
        state is! UpdatesFound &&
        state is! UpdatesFailed;
    final release = state.release;

    return HeroPage(
      title: texts.updates,
      actions: [if (state is UpdatesLooking) const WorkingSign()],
      controller: _scroll,
      space: 26,
      hero: _start(state),
      slivers: [
        SliverList.list(
          children: [
            if (release == null)
              const SizedBox(height: 18)
            else ...[
              const SizedBox(height: 18),
              GroupedList(
                lineStart: GroupedList.settingLine,
                children: [
                  if (!isBusy && ref.watch(offersBackupFirstProvider))
                    const BackupFirstRow(),
                  SettingRow(
                    icon: AppIcon.info,
                    title: texts.updatesSee,
                    onTap: () => context.push('/update'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            GroupedList(
              lineStart: GroupedList.settingLine,
              children: [
                SwitchRow(
                  icon: AppIcon.calendar,
                  title: texts.updatesTurnOn,
                  details: texts.updatesTurnOnHint,
                  isOn: wanted.value ?? false,
                  onChanged: wanted.hasValue ? _turn : null,
                ),
                // The start of the page has this button when there is nothing
                // else to do.
                if (release != null)
                  SettingRow(
                    icon: AppIcon.repeat,
                    title: texts.updatesCheck,
                    details: _lastLook(),
                    // It leads to no other page.
                    trailing: const SizedBox.shrink(),
                    onTap: isBusy ? null : _checkNow,
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
              child: Balanced(
                child: Text(
                  texts.updatesPrivacy,
                  style: TextStyles.of(context).rowDetail,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Null when the app has never looked.
  String? _lastLook() {
    final at = ref.watch(updateMemoryProvider).value?.lookedAt;
    return at == null
        ? null
        : Texts.of(context)
              .updatesLooked(momentName(context, at, ref.watch(todayProvider)));
  }

  /// How it stands, and the one thing to do about it.
  Widget _start(UpdatesState state) {
    final texts = Texts.of(context);

    Widget page({
      required String title,
      String? text,
      String? problem,
      List<Widget> children = const [],
    }) => PageStart(
      // Large text needs all of the room.
      picture: hasLargeText(context) ? null : const Center(child: AppSign()),
      problem: problem,
      title: title,
      isTitleLive: true,
      text: text,
      children: children,
    );
    Widget main(
      String text,
      VoidCallback? onPressed, [
      MainButtonKind kind = MainButtonKind.primary,
    ]) => Padding(
      padding: const EdgeInsets.only(top: 18),
      child: MainButton(text, kind: kind, onPressed: onPressed),
    );
    Widget link(String text, VoidCallback onPressed) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Center(
        child: LinkButton(text, isQuiet: true, onPressed: onPressed),
      ),
    );
    if (state.release case final release? when state is! UpdatesLooking) {
      final isSkipped =
          ref.watch(updateMemoryProvider).value?.skipped == release.version;
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UpdateHead(
              sign: texts.updatesNewSign,
              version: release.version,
              text: [
                texts.updatesHave(appVersion, megabytes(release.file.size)),
                if (isSkipped)
                  texts.updatesSkipped
                else if (state is UpdatesFound)
                  texts.updatesStays,
              ].join('\n'),
              // Large text needs all of the room.
              hasPicture: !hasLargeText(context),
              isLive: true,
            ),
            const SizedBox(height: 20),
            UpdateSteps(onSkip: _updates.skip, onOpen: _open),
          ],
        ),
      );
    }
    return switch (state) {
      UpdatesOff() => const SizedBox.shrink(),
      UpdatesIdle(:final passedOver?) => page(
        title: texts.updatesNotForPhone('$passedOver'),
        text: [texts.updatesNotForPhoneBody, ?_lastLook()].join('\n'),
        children: [
          main(texts.updatesCheck, _checkNow, MainButtonKind.outline),
          link(texts.updatesOnGitHub, () => _open(releasePage(passedOver))),
        ],
      ),
      UpdatesIdle() => switch (_lastLook()) {
        null => page(
          title: texts.aboutVersion(appVersion),
          text: texts.updatesNever,
          children: [main(texts.updatesCheck, _checkNow)],
        ),
        final last => page(
          title: texts.updatesNewest,
          text: '${texts.aboutVersion(appVersion)}\n$last',
          children: [
            main(texts.updatesCheck, _checkNow, MainButtonKind.outline),
          ],
        ),
      },
      UpdatesLooking() => page(
        title: texts.updatesLooking,
        text: texts.aboutVersion(appVersion),
        children: [main(texts.updatesCheck, null)],
      ),
      UpdatesFailed(:final problem) => page(
        problem: updateProblemText(texts, problem),
        title: texts.aboutVersion(appVersion),
        text: _lastLook(),
        children: [main(texts.tryAgain, _checkNow)],
      ),
      // With a version, which is above.
      _ => const SizedBox.shrink(),
    };
  }
}
