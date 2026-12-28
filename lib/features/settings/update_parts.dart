/// What the large card and the page about updates share, so that both tell the
/// same in the same way. Everything here stands in dark colours.
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/release_notes.dart';
import '../../domain/updates.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../state/updates.dart';
import '../../ui/app_page.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/page_start.dart';
import '../../ui/palette.dart';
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
int megabytes(int bytes) => (bytes / 1e6).round();

/// Whether the card or the page about updates is what the user sees. Asked when
/// a download ends, which may be long after the one that started it has closed.
bool Function() updatesInSight(BuildContext context) {
  final router = GoRouter.of(context).routerDelegate;
  return () {
    final pages = router.currentConfiguration;
    return pages.isNotEmpty &&
        const {
          '/update',
          '/settings/updates',
        }.contains(pages.last.matchedLocation);
  };
}

/// The sign of the app in its light, what this is about, and the version.
class UpdateHead extends StatelessWidget {
  const UpdateHead({
    required this.sign,
    required this.version,
    required this.text,
    this.hasPicture = true,
    this.isLive = false,
    super.key,
  });

  /// In capitals, where a script has them.
  final String sign;
  final AppVersion version;
  final String text;
  final bool hasPicture;

  /// Reads the version out when it appears, on a page that is open already.
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final name = Texts.of(context).appName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The light reaches further than the sign, but takes no room.
        if (hasPicture)
          const Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: Center(
              child: CustomPaint(
                painter: _SignLight(),
                child: AppSign(size: 76),
              ),
            ),
          ),
        Text(sign, textAlign: TextAlign.center, style: styles.signLine),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          liveRegion: isLive,
          // One line, or with large text two, and never a broken word.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$name${isLarge ? '\n' : ' '}$version',
              textAlign: TextAlign.center,
              style: styles.versionName,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Balanced(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: styles.bodySoft,
          ),
        ),
      ],
    );
  }
}

/// Blue, because gold only ever means money.
class _SignLight extends CustomPainter {
  const _SignLight();

  @override
  void paint(Canvas canvas, Size size) {
    final place = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width * 1.35,
    );
    canvas.drawOval(
      place,
      Paint()
        ..shader = const RadialGradient(
          colors: LampColours.signLight,
          stops: LampColours.signLightStops,
        ).createShader(place),
    );
  }

  @override
  bool shouldRepaint(_SignLight old) => false;
}

/// What is new, in plain words, and the way to the rest of it.
class UpdateNotes extends StatelessWidget {
  const UpdateNotes({required this.markdown, required this.onMore, super.key});

  final String markdown;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final notes = ReleaseNotes.of(markdown);
    final soft = styles.body.copyWith(color: palette.muted);
    final dots = [palette.need, palette.want, palette.saving];
    var points = 0;

    Widget words(NoteLine line) => Balanced(
      child: Text.rich(
        TextSpan(
          children: [
            if (line.lead > 0)
              TextSpan(
                text: line.text.substring(0, line.lead),
                style: TextStyle(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            TextSpan(text: line.text.substring(line.lead)),
          ],
        ),
        style: soft,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (notes.lines.isEmpty) Text(texts.updatesNoNotes, style: soft),
        for (final (index, line) in notes.lines.indexed)
          Padding(
            padding: EdgeInsets.only(
              top: index == 0
                  ? 0
                  : line.kind == NoteKind.heading
                  ? 18
                  : 11,
            ),
            child: switch (line.kind) {
              NoteKind.heading => Semantics(
                header: true,
                child: Text(line.text, style: styles.rowTitle),
              ),
              NoteKind.text => words(line),
              NoteKind.point => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  _Dot(dots[points++ % dots.length], beside: soft),
                  Expanded(child: words(line)),
                ],
              ),
            },
          ),
        if (notes.isCut) ExcludeSemantics(child: Text('…', style: soft)),
        const SizedBox(height: 4),
        LinkButton(
          texts.updatesOnGitHub,
          icon: AppIcon.openLink,
          start: 0,
          onPressed: onMore,
        ),
      ],
    );
  }
}

/// In the middle of the first line, at any size of text.
class _Dot extends StatelessWidget {
  const _Dot(this.color, {required this.beside});

  final Color color;
  final TextStyle beside;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 7,
    height:
        MediaQuery.textScalerOf(context).scale(beside.fontSize!) *
        beside.height!,
    child: Center(
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}

/// A backup before the update, where the last one is old. Nothing otherwise.
class BackupFirstRow extends ConsumerWidget {
  const BackupFirstRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    return SettingRow(
      icon: AppIcon.cloud,
      title: texts.updatesBackup,
      details: texts.updatesBackupHint,
      onTap: () => openAfterConfirming(context, ref, '/files/cloud'),
    );
  }
}

/// How far the update is, and what can be done about it: from the offer through
/// the download to the install. Only for a version that was found.
class UpdateSteps extends ConsumerWidget {
  const UpdateSteps({
    required this.onSkip,
    required this.onOpen,
    this.onLater,
    super.key,
  });

  /// Null where there is nothing to close.
  final VoidCallback? onLater;
  final VoidCallback onSkip;

  /// Opens a page on the web.
  final void Function(String url) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(updatesProvider);
    final isSkipped =
        state.release != null &&
        ref.watch(updateMemoryProvider).value?.skipped ==
            state.release!.version;
    final steps = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      // The old one goes first, or the words of both would be hard to read.
      switchInCurve: const Interval(0.4, 1, curve: Curves.easeOut),
      switchOutCurve: const Interval(0.6, 1, curve: Curves.easeIn),
      layoutBuilder: (now, before) => Stack(
        alignment: Alignment.topCenter,
        children: [
          // Takes no room, so that the card is as high as what is there now.
          for (final old in before)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: IgnorePointer(child: ExcludeSemantics(child: old)),
            ),
          ?now,
        ],
      ),
      child: KeyedSubtree(
        key: ValueKey(switch (state) {
          UpdatesFound(:final isDownloaded) => 'found $isDownloaded',
          // Nothing moves for a look that nobody has asked for.
          UpdatesLooking() => 'found false',
          UpdatesFailed(:final problem) => problem,
          _ => state.runtimeType,
        }),
        child: _step(context, ref, state, isSkipped: isSkipped),
      ),
    );
    return MediaQuery.disableAnimationsOf(context)
        ? steps
        : AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            child: steps,
          );
  }

  Widget _step(
    BuildContext context,
    WidgetRef ref,
    UpdatesState state, {
    required bool isSkipped,
  }) {
    final texts = Texts.of(context);
    final updates = ref.read(updatesProvider.notifier);
    void update() => updates.update(isOnPage: updatesInSight(context));

    Widget quiet(String text, VoidCallback onPressed, {AppIcon? icon}) =>
        LinkButton(text, isQuiet: true, icon: icon, onPressed: onPressed);
    final later = switch (onLater) {
      final onLater? => quiet(texts.notNow, onLater),
      null => null,
    };
    final skip = isSkipped ? null : quiet(texts.updatesSkip, onSkip);

    return switch (state) {
      UpdatesFound(isDownloaded: true) => _Step(
        lead: _Said(texts.updatesDone, icon: AppIcon.check),
        main: MainButton(texts.updatesInstall, onPressed: update),
        others: [?later, ?skip],
      ),
      UpdatesFound() || UpdatesLooking() => _Step(
        main: MainButton(
          texts.updatesNow,
          onPressed: state is UpdatesFound ? update : null,
        ),
        others: [?later, ?skip],
      ),
      UpdatesDownloading() => _Step(
        lead: _Progress(state),
        main: MainButton(
          texts.cancel,
          kind: MainButtonKind.outline,
          onPressed: updates.cancel,
        ),
      ),
      UpdatesChecking() => _Step(
        lead: _Said(
          texts.updatesChecking,
          text: texts.updatesCheckingBody,
          isWorking: true,
        ),
      ),
      UpdatesInstalling(:final release) => _Step(
        lead: _Said(
          texts.updatesInstalling('${release!.version}'),
          text: texts.updatesInstallingBody,
          isWorking: true,
        ),
      ),
      UpdatesNeedPermission() => _Step(
        lead: _Said(texts.updatesAllow, text: texts.updatesAllowBody),
        main: MainButton(
          texts.openPhoneSettings,
          onPressed: () => updates.allow(isOnPage: updatesInSight(context)),
        ),
        others: [quiet(texts.notNow, updates.leavePermission)],
      ),
      UpdatesFailed(:final problem, :final release?) => _Step(
        lead: CentredProblem(updateProblemText(texts, problem)),
        main: MainButton(
          texts.tryAgain,
          kind: switch (problem) {
            // Once more is possible, but will hardly help.
            UpdateProblem.conflict ||
            UpdateProblem.incompatible => MainButtonKind.outline,
            _ => MainButtonKind.primary,
          },
          onPressed: update,
        ),
        others: [
          ?later,
          quiet(
            texts.updatesOnGitHub,
            () => onOpen(release.pageUrl),
            icon: AppIcon.openLink,
          ),
        ],
      ),
      UpdatesFailed() ||
      UpdatesIdle() ||
      UpdatesOff() => const SizedBox.shrink(),
    };
  }
}

/// Words, the main button, and quiet ones beside each other where they fit.
class _Step extends StatelessWidget {
  const _Step({this.lead, this.main, this.others = const []});

  final Widget? lead;
  final Widget? main;
  final List<Widget> others;

  @override
  Widget build(BuildContext context) => switch ((main, lead)) {
    // As high as the offer, so that hardly anything moves for a few seconds.
    (null, final lead?) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 104),
      child: Center(heightFactor: 1, child: lead),
    ),
    _ => _whole(),
  };

  Widget _whole() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (lead case final lead?) ...[lead, const SizedBox(height: 16)],
      ?main,
      if (others.isEmpty)
        const SizedBox(height: 8)
      else ...[
        const SizedBox(height: 4),
        Wrap(alignment: WrapAlignment.spaceEvenly, children: others),
      ],
    ],
  );
}

/// How it stands, in a few words that a screen reader reads out by itself.
class _Said extends StatelessWidget {
  const _Said(this.title, {this.text, this.icon, this.isWorking = false});

  final String title;
  final String? text;
  final AppIcon? icon;
  final bool isWorking;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final size = iconSizeBeside(context, 18);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 9,
          children: [
            if (icon case final icon?)
              LineIcon(icon, size: size, stroke: 2.4, color: palette.savingInk),
            if (isWorking)
              SizedBox.square(
                dimension: size,
                child: ExcludeSemantics(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    strokeCap: StrokeCap.round,
                    color: palette.link,
                  ),
                ),
              ),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: styles.rowTitle,
                ),
              ),
            ),
          ],
        ),
        if (text case final text?) ...[
          const SizedBox(height: 5),
          Balanced(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: styles.bodySoft,
            ),
          ),
        ],
      ],
    );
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
    final styles = TextStyles.of(context);
    final size = megabytes(state.release.file.size);
    final part = state.part.clamp(0.0, 1.0);
    final percent = NumberFormat.percentPattern(texts.localeName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          label: texts.updatesPercent((part * 4).floor() * 25),
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 9,
            children: [
              TweenAnimationBuilder(
                tween: Tween<double>(end: part),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : calmFade,
                builder: (context, part, _) => LinearProgressIndicator(
                  value: part,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  color: palette.need,
                  backgroundColor: palette.track,
                ),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    texts.updatesReceived(
                      math.min(megabytes(state.received), size),
                      size,
                    ),
                    style: styles.bodySoft,
                  ),
                  Text(
                    // Whole only when it is.
                    percent.format((part * 100).floor() / 100),
                    style: styles.bodySoft.merge(styles.inText),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Balanced(
          child: Text(
            texts.updatesMeanwhile,
            textAlign: TextAlign.center,
            style: styles.rowDetail,
          ),
        ),
      ],
    );
  }
}
