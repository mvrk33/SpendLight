import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/about.dart';
import '../../domain/release_notes.dart';
import '../../domain/updates.dart';
import '../../l10n/app_localizations.dart';
import '../../state/device.dart';
import '../../state/lock.dart';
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
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'app_sign.dart';

String updateProblemText(Texts texts, UpdateProblem problem) =>
    switch (problem) {
      UpdateProblem.offline => texts.updatesOffline,
      UpdateProblem.tooOften => texts.updatesTooOften,
      UpdateProblem.unexpected => texts.updatesUnexpected,
      UpdateProblem.wrongFile => texts.updatesWrongFile,
      UpdateProblem.noRoom => texts.updatesNoRoom,
      UpdateProblem.blocked => texts.updatesBlocked,
      UpdateProblem.conflict => texts.updatesConflict,
      UpdateProblem.incompatible => texts.updatesIncompatible,
      UpdateProblem.stillInstalling => texts.updatesBusy,
    };

/// The way phones and GitHub count them.
int _megabytes(int bytes) => (bytes / 1e6).round();

/// Whether there is a newer version, what is new in it, and the way to it.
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

  bool _isOnPage() => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  void _update() => _updates.update(isOnPage: _isOnPage);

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
      actions: [
        if (state is UpdatesLooking ||
            state is UpdatesChecking ||
            state is UpdatesInstalling)
          const WorkingSign(),
      ],
      controller: _scroll,
      space: 26,
      hero: _start(state),
      slivers: [
        SliverList.list(
          children: [
            if (release == null)
              const SizedBox(height: 18)
            else ...[
              if (!isBusy && ref.watch(offersBackupFirstProvider)) ...[
                const SizedBox(height: 18),
                GroupedList(
                  children: [
                    SettingRow(
                      icon: AppIcon.cloud,
                      title: texts.updatesBackup,
                      details: texts.updatesBackupHint,
                      onTap: () =>
                          openAfterConfirming(context, ref, '/files/cloud'),
                    ),
                  ],
                ),
              ],
              GroupTitle(texts.updatesNews('${release.version}')),
              _Notes(release: release, onOpen: _open),
              const SizedBox(height: 12),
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
    Widget found(
      UpdateRelease release, {
      String? problem,
      MainButtonKind kind = MainButtonKind.primary,
    }) {
      final isSkipped =
          ref.watch(updateMemoryProvider).value?.skipped == release.version;
      return page(
        problem: problem,
        title: texts.updatesFound('${release.version}'),
        text: [
          if (state.isDownloaded)
            texts.updatesReady
          else
            texts.updatesSize(appVersion, _megabytes(release.file.size)),
          if (isSkipped) texts.updatesSkipped else texts.updatesStays,
        ].join('\n'),
        children: [
          main(
            state.isDownloaded ? texts.updatesInstall : texts.updatesGet,
            _update,
            kind,
          ),
          if (!isSkipped) link(texts.updatesSkip, _updates.skip),
        ],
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
      UpdatesFound(:final release) => found(release),
      UpdatesDownloading(:final release) => page(
        title: texts.updatesDownloading('${release.version}'),
        text: texts.updatesMeanwhile,
        children: [
          const SizedBox(height: 18),
          _Progress(state),
          main(texts.cancel, _updates.cancel, MainButtonKind.outline),
        ],
      ),
      UpdatesChecking() => page(
        title: texts.updatesChecking,
        text: texts.updatesCheckingBody,
      ),
      UpdatesNeedPermission() => page(
        title: texts.updatesAllow,
        text: texts.updatesAllowBody,
        children: [
          main(
            texts.openPhoneSettings,
            () => _updates.allow(isOnPage: _isOnPage),
          ),
          link(texts.notNow, _updates.leavePermission),
        ],
      ),
      UpdatesInstalling(:final release) => page(
        title: texts.updatesInstalling('${release!.version}'),
        text: texts.updatesInstallingBody,
      ),
      UpdatesFailed(:final problem, :final release?) => found(
        release,
        problem: updateProblemText(texts, problem),
        kind: switch (problem) {
          // Once more is possible, but will hardly help.
          UpdateProblem.conflict ||
          UpdateProblem.incompatible => MainButtonKind.outline,
          _ => MainButtonKind.primary,
        },
      ),
      UpdatesFailed(:final problem) => page(
        problem: updateProblemText(texts, problem),
        title: texts.aboutVersion(appVersion),
        text: _lastLook(),
        children: [main(texts.tryAgain, _checkNow)],
      ),
    };
  }
}

/// How much of the file is there. A screen reader hears of each quarter, because
/// every percent would leave it no time for anything else.
class _Progress extends StatelessWidget {
  const _Progress(this.state);

  final UpdatesDownloading state;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final size = _megabytes(state.release.file.size);
    final part = state.part.clamp(0.0, 1.0);
    return Semantics(
      container: true,
      liveRegion: true,
      label: texts.updatesPercent((part * 4).floor() * 25),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          LinearProgressIndicator(
            value: part,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: palette.link,
            backgroundColor: palette.line,
          ),
          Text(
            texts.updatesReceived(
              math.min(_megabytes(state.received), size),
              size,
            ),
            textAlign: TextAlign.center,
            style: TextStyles.of(context).bodySoft,
          ),
        ],
      ),
    );
  }
}

/// What is new, in plain words, and the way to the rest of it.
class _Notes extends StatelessWidget {
  const _Notes({required this.release, required this.onOpen});

  final UpdateRelease release;
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final notes = ReleaseNotes.of(release.notes);
    return SurfaceCard(
      radius: Radii.list,
      padding: const EdgeInsets.fromLTRB(17, 14, 17, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notes.lines.isEmpty)
            Text(texts.updatesNoNotes, style: styles.body),
          for (final (index, (:kind, :text)) in notes.lines.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: index == 0
                    ? 0
                    : kind == NoteKind.heading
                    ? 14
                    : 8,
              ),
              child: switch (kind) {
                NoteKind.heading => Semantics(
                  header: true,
                  child: Text(text, style: styles.rowTitle),
                ),
                NoteKind.text => Balanced(
                  child: Text(text, style: styles.body),
                ),
                NoteKind.point => Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 9,
                  children: [
                    ExcludeSemantics(child: Text('•', style: styles.body)),
                    Expanded(
                      child: Balanced(child: Text(text, style: styles.body)),
                    ),
                  ],
                ),
              },
            ),
          if (notes.isCut)
            ExcludeSemantics(child: Text('…', style: styles.body)),
          LinkButton(
            texts.updatesOnGitHub,
            icon: AppIcon.openLink,
            start: 0,
            onPressed: () => onOpen(release.pageUrl),
          ),
        ],
      ),
    );
  }
}
