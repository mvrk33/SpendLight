import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/cloud/cloud_api.dart';
import '../../data/backup/cloud/cloud_backup.dart';
import '../../domain/cloud_rules.dart';
import '../../domain/lock_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/confirm.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_page.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/page_start.dart';
import '../../ui/palette.dart';
import '../../ui/pin_pad.dart';
import '../../ui/problem_text.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

String cloudProblemText(Texts texts, CloudProblem problem) => switch (problem) {
  CloudProblem.offline => texts.cloudOffline,
  CloudProblem.signInAgain => texts.cloudAsksAgain,
  CloudProblem.busy => texts.cloudBusy,
  CloudProblem.changedElsewhere => texts.cloudChangedElsewhere,
  CloudProblem.refused => texts.cloudRefused,
  CloudProblem.temporary => texts.cloudTemporary,
  CloudProblem.tooLarge => texts.cloudTooLarge,
  CloudProblem.otherAccount => texts.cloudWrongAccount,
  CloudProblem.noSignIn => texts.cloudNoSignIn,
  CloudProblem.unsurePassword => texts.cloudUnsurePassword,
  CloudProblem.unsurePin => texts.cloudUnsurePin,
  CloudProblem.foreignLock => texts.cloudForeign,
  CloudProblem.busyLock => texts.cloudBusyLock,
  CloudProblem.pinUndone => texts.cloudPinUndone,
  CloudProblem.pinFailed => texts.cloudPinFailed,
  CloudProblem.pinTaken => texts.cloudPinTaken,
};

/// Sets a new PIN or password with [set]. When the lock that is there was made
/// without the key, it asks whether this phone should take that one away.
Future<void> setOrRepair(
  BuildContext context,
  CloudNotifier cloud,
  Future<void> Function() set, {
  String? pin,
  String? password,
}) async {
  final texts = Texts.of(context);
  try {
    await set();
  } on CloudException catch (e) {
    if (e.problem != CloudProblem.foreignLock ||
        !context.mounted ||
        !await confirm(context, texts.cloudForeignGo, texts.cloudForeignBody)) {
      rethrow;
    }
    await cloud.repair(pin: pin, password: password);
  }
}

/// The start of the choice: a phone, its lock and the cloud.
class WayStart extends StatelessWidget {
  const WayStart({this.problem, super.key});

  final String? problem;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PageStart(
      picture: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 46,
        children: [
          IconPicture(AppIcon.phone, size: 46),
          IconPicture(AppIcon.lock, size: 46),
          IconPicture(AppIcon.cloud, size: 46),
        ],
      ),
      problem: problem,
      title: texts.cloudHow,
      text: texts.cloudHowBody,
    );
  }
}

/// A PIN or a password, and what each of them protects from.
class WaysToOpen extends StatelessWidget {
  const WaysToOpen({required this.chosen, required this.onChosen, super.key});

  final CloudOpens chosen;
  final ValueChanged<CloudOpens>? onChosen;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    Widget way(
      CloudOpens way,
      AppIcon icon,
      String title,
      String details,
      List<(AppIcon, String)> facts,
    ) => _WayCard(
      icon: icon,
      title: title,
      details: details,
      facts: facts,
      isChosen: chosen == way,
      onTap: onChosen == null ? null : () => onChosen!(way),
    );
    return Column(
      spacing: 14,
      children: [
        way(
          CloudOpens.pin,
          AppIcon.numbers,
          texts.digitPin(shortPin),
          texts.cloudPinEasy,
          [
            (AppIcon.allowed, texts.cloudPinOpens),
            (AppIcon.allowed, texts.cloudPinLost),
            (AppIcon.eye, texts.cloudPinSeen),
            (AppIcon.phone, texts.cloudPinPhones),
          ],
        ),
        way(
          CloudOpens.password,
          AppIcon.key,
          texts.password,
          texts.cloudPasswordStrong,
          [
            (AppIcon.lock, texts.cloudPasswordOnly),
            (AppIcon.forbidden, texts.cloudPasswordLost),
          ],
        ),
      ],
    );
  }
}

class _WayCard extends StatelessWidget {
  const _WayCard({
    required this.icon,
    required this.title,
    required this.details,
    required this.facts,
    required this.isChosen,
    required this.onTap,
  });

  final AppIcon icon;
  final String title;
  final String details;
  final List<(AppIcon, String)> facts;
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    return Padding(
      padding: cardMargin,
      child: MergeSemantics(
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: isChosen,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.card),
                side: isChosen
                    ? BorderSide(color: palette.link, width: 2)
                    : BorderSide.none,
              ),
            ),
            child: SurfaceCard(
              margin: EdgeInsets.zero,
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 9,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      IconPicture(icon, size: 38),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WholeWords(
                              title,
                              styles.rowTitle,
                              child: Text(title, style: styles.rowTitle),
                            ),
                            WholeWords(
                              details,
                              styles.bodySoft,
                              child: Text(details, style: styles.bodySoft),
                            ),
                          ],
                        ),
                      ),
                      _Mark(isChosen: isChosen),
                    ],
                  ),
                  for (final (icon, text) in facts)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 11,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            top: 1,
                          ),
                          child: IconPicture(icon, size: 20),
                        ),
                        Expanded(
                          child: WholeWords(
                            text,
                            styles.body,
                            child: Balanced(
                              child: Text(text, style: styles.body),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The round sign at the end of what can be chosen.
class _Mark extends StatelessWidget {
  const _Mark({required this.isChosen});

  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isChosen ? palette.check : null,
        border: isChosen ? null : Border.all(color: palette.muted, width: 2),
      ),
      child: isChosen
          ? LineIcon(AppIcon.check, size: 16, color: palette.onCheck)
          : null,
    );
  }
}

/// Changes between a PIN and a password. Closes with the one that was chosen.
class ChangeWayPage extends StatefulWidget {
  const ChangeWayPage({required this.now, super.key});

  final CloudOpens now;

  @override
  State<ChangeWayPage> createState() => _ChangeWayPageState();
}

class _ChangeWayPageState extends State<ChangeWayPage> {
  late var _chosen = widget.now;

  @override
  Widget build(BuildContext context) => HeroPage(
    title: Texts.of(context).cloud,
    space: 24,
    hero: const WayStart(),
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          children: [
            const SizedBox(height: 18),
            WaysToOpen(
              chosen: _chosen,
              onChosen: (way) => setState(() => _chosen = way),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
              child: MainButton(
                Texts.of(context).cloudUnlock,
                onPressed: () => Navigator.pop(context, _chosen),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Chooses a new PIN for the backup. Closes with it.
class ChooseBackupPin extends StatelessWidget {
  const ChooseBackupPin({super.key});

  static Future<String?> ask(BuildContext context) => Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ChooseBackupPin()),
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return LampPage(
      bar: LampBar(
        onBack: () => Navigator.maybePop(context),
        backLabel: texts.back,
      ),
      picture: AppIcon.cloud,
      title: texts.cloudNewPin,
      content: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: ChoosePin(
          isEasy: isEasyBackupPin,
          onChosen: (pin) async => Navigator.pop(context, pin),
        ),
      ),
    );
  }
}

/// Asks a new phone for the PIN of the backup.
class BackupPinPage extends StatefulWidget {
  const BackupPinPage({
    required this.digits,
    required this.email,
    required this.onEntered,
    required this.onForgot,
    required this.onAnother,
    required this.hasAsked,
    this.onSignIn,
    this.problem,
    this.isBusy = false,
    super.key,
  });

  final int digits;
  final String email;

  /// Null when something else went wrong, which is then in [problem].
  final Future<PinAnswer?> Function(String pin) onEntered;
  final VoidCallback onForgot;
  final VoidCallback onAnother;

  /// Whether this phone has asked for a new PIN.
  final bool hasAsked;

  /// Where Google asks for it.
  final VoidCallback? onSignIn;
  final String? problem;
  final bool isBusy;

  @override
  State<BackupPinPage> createState() => _BackupPinPageState();
}

class _BackupPinPageState extends State<BackupPinPage> {
  PinAnswer? _answer;
  Timer? _ticker;
  final _waited = Stopwatch();

  /// How often another phone had the lock open. Asking for the PIN again and again
  /// would be of no use.
  var _busyTimes = 0;

  static const _mostBusyTimes = 3;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _entered(String pin) async {
    final answer = await widget.onEntered(pin);
    if (!mounted) return;
    _ticker?.cancel();
    setState(() => _answer = answer);
    if (answer is! BusyPin) return;
    _busyTimes++;
    _waited
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_waited.elapsed >= answer.wait) {
        timer.cancel();
        if (_busyTimes < _mostBusyTimes) _answer = null;
      }
      setState(() {});
    });
  }

  String _left(Duration wait) {
    final left = (wait - _waited.elapsed).inSeconds + 1;
    return '${left ~/ 60}:${(left % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final isOver = _busyTimes >= _mostBusyTimes;
    final answer = _answer;
    final (String? message, String? spoken) = switch (answer) {
      _ when isOver => (texts.cloudPinBusyOften, null),
      WrongPin(:final left) => (
        texts.twoSentences(texts.pinWrong, texts.pinTriesLeft(left)),
        null,
      ),
      // A little too long rather than too short.
      ShutPin(:final wait) => (
        texts.cloudPinShut((wait.inMinutes / 60).ceil().clamp(1, 24)),
        null,
      ),
      UsedUpPin() => (texts.cloudPinUsedUp, null),
      BusyPin(:final wait) => (
        texts.cloudPinBusy(_left(wait)),
        texts.cloudPinBusy(
          '${wait.inMinutes}:${'${wait.inSeconds % 60}'.padLeft(2, '0')}',
        ),
      ),
      RightPin() || null => (widget.problem, null),
    };
    return LampPage(
      bar: LampBar(
        onBack: () => Navigator.maybePop(context),
        backLabel: texts.back,
        action: widget.isBusy ? const WorkingSign() : null,
      ),
      more: 40,
      picture: AppIcon.cloud,
      title: texts.cloudPin,
      text: texts.cloudPinBody(widget.digits),
      content: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: PinPad(
          digits: widget.digits,
          onEntered: _entered,
          message: message,
          spokenMessage: spoken,
          isEnabled: !widget.isBusy && !isOver && answer is! BusyPin,
        ),
      ),
      link: Column(
        children: [
          if (widget.onSignIn case final onSignIn?)
            LinkButton(
              texts.cloudSignInAgain,
              onPressed: widget.isBusy ? null : onSignIn,
            ),
          LinkButton(
            widget.hasAsked ? texts.cloudAsked : texts.forgotPin,
            onPressed: widget.isBusy ? null : widget.onForgot,
          ),
        ],
      ),
      footer: Column(
        children: [
          // Smaller rather than broken in the middle.
          FittedBox(fit: BoxFit.scaleDown, child: LampWords(widget.email)),
          LinkButton(
            texts.cloudOtherAccount,
            isQuiet: true,
            onPressed: widget.isBusy ? null : widget.onAnother,
          ),
        ],
      ),
    );
  }
}

/// What the page about a forgotten PIN closes with.
enum ForgottenEnd {
  /// The backup is open, with a new PIN.
  open,

  /// The user wants to delete it.
  delete,
}

/// The two ways to a new PIN without the old one: on a phone that has the backup,
/// or after three days.
class ForgottenPinPage extends ConsumerStatefulWidget {
  const ForgottenPinPage({required this.reset, super.key});

  final PinReset reset;

  @override
  ConsumerState<ForgottenPinPage> createState() => _ForgottenPinPageState();
}

class _ForgottenPinPageState extends ConsumerState<ForgottenPinPage> {
  final _scroll = ScrollController();
  late var _reset = widget.reset;
  var _isBusy = false;
  String? _problem;

  CloudNotifier get _cloud => ref.read(cloudProvider.notifier);

  @override
  void initState() {
    super.initState();
    if (const {
      PinResetState.stopped,
      PinResetState.replaced,
      PinResetState.over,
    }.contains(_reset.state)) {
      // It is said here, once.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _cloud.forgetReset().ignore();
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      await action();
    } on CloudException catch (e) {
      _problem = cloudProblemText(texts, e.problem);
      if (e.problem == CloudProblem.changedElsewhere) await _lookAgain();
    } on Object {
      _problem = texts.cloudFailed;
    }
    if (!mounted) return;
    setState(() => _isBusy = false);
  }

  Future<void> _lookAgain() async {
    try {
      final way = await _cloud.way();
      if (way.opens == CloudOpens.pin) _reset = way.reset;
    } on Object {
      // The words above say that it did not work.
    }
  }

  Future<void> _ask() async {
    final texts = Texts.of(context);
    final other = _reset.askedAt;
    final replaces =
        _reset.state == PinResetState.other ||
        _reset.state == PinResetState.replaced;
    if (replaces &&
        !await confirm(
          context,
          texts.cloudAskPin,
          other == null
              ? texts.cloudAskedReplaced
              : texts.cloudAskedOther(_moment(other)),
        )) {
      return;
    }
    await _run(
      () async => _reset = await _cloud.askForReset(replaces: replaces),
    );
  }

  Future<void> _choose() => _run(() async {
    final texts = Texts.of(context);
    final navigator = Navigator.of(context);
    final copies = await _cloud.openReset();
    if (!mounted) return;
    if (copies.isEmpty) {
      _problem = texts.cloudOpensNothing;
      return;
    }
    final isMine = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => _IsYoursPage(copies)),
    );
    final pin = (isMine ?? false) && mounted
        ? await ChooseBackupPin.ask(context)
        : null;
    if (pin == null || !mounted) return _cloud.refuseFound();
    await setOrRepair(context, _cloud, () => _cloud.finishReset(pin), pin: pin);
    if (navigator.mounted) navigator.pop(ForgottenEnd.open);
  });

  String _moment(DateTime at) =>
      momentName(context, at.toLocal(), ref.read(todayProvider));

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final isWaiting = _reset.state == PinResetState.waiting;
    final (String title, List<String> body) = switch (_reset.state) {
      PinResetState.waiting => (
        texts.cloudAsked,
        [
          _reset.isDue
              ? texts.cloudAskedReady
              : texts.cloudAskedFrom(_moment(_reset.dueAt!)),
          if (!_reset.isDue) texts.cloudNoPhoneTold,
        ],
      ),
      _ => (
        texts.cloudNoPhone,
        [
          ?switch (_reset.state) {
            PinResetState.stopped => texts.cloudAskedStopped,
            PinResetState.replaced => texts.cloudAskedReplaced,
            PinResetState.over => texts.cloudAskedOver,
            _ => null,
          },
          texts.cloudNoPhoneBody,
          texts.cloudNoPhoneTold,
        ],
      ),
    };
    return PopScope(
      canPop: !_isBusy,
      child: HeroPage(
        title: texts.cloudPinForgot,
        controller: _scroll,
        actions: [if (_isBusy) const WorkingSign()],
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                NoticeCard(
                  icon: AppIcon.phone,
                  title: texts.cloudHasPhone,
                  body: [
                    texts.cloudHasPhoneBody(
                      '${texts.settings}, ${texts.cloud}, ${texts.changePin}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                NoticeCard(
                  icon: AppIcon.lock,
                  title: title,
                  body: body,
                  problem: _problem,
                  children: [
                    if (!isWaiting)
                      MainButton(
                        texts.cloudAskPin,
                        onPressed: _isBusy ? null : _ask,
                      )
                    else if (_reset.isDue)
                      MainButton(
                        texts.cloudChoosePin,
                        onPressed: _isBusy ? null : _choose,
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
                  child: WholeWords(
                    texts.cloudShutNote,
                    TextStyles.of(context).bodySoft,
                    child: Balanced(
                      child: Text(
                        texts.cloudShutNote,
                        style: TextStyles.of(context).bodySoft,
                      ),
                    ),
                  ),
                ),
                Center(
                  child: LinkButton(
                    texts.cloudDelete,
                    color: _isBusy ? null : Palette.of(context).over,
                    onPressed: _isBusy
                        ? null
                        : () => Navigator.pop(context, ForgottenEnd.delete),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows what a phone found after the wait. Only the user can tell whether it is
/// theirs.
class _IsYoursPage extends ConsumerWidget {
  const _IsYoursPage(this.copies);

  final List<CloudCopy> copies;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    return HeroPage(
      title: texts.cloud,
      space: 24,
      hero: PageStart(
        picture: const Center(child: IconPicture(AppIcon.cloud, size: 54)),
        title: texts.cloudIsYours,
        text: texts.cloudIsYoursBody,
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              GroupedList(
                children: [
                  for (final copy in copies)
                    ListRow(
                      leading: const IconTile(
                        AppIcon.history,
                        tint: MoneyTint.need,
                      ),
                      title: momentName(
                        context,
                        copy.madeAt,
                        ref.watch(todayProvider),
                      ),
                      details: texts.restoreHereSummary(
                        copy.months,
                        copy.entries,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                child: MainButton(
                  texts.cloudIsMine,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: MainButton(
                  texts.cloudNotMine,
                  kind: MainButtonKind.outline,
                  onPressed: () => Navigator.pop(context, false),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Something to know about how the backup opens, and what to do about it.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.icon,
    required this.body,
    this.title,
    this.problem,
    this.children = const [],
    super.key,
  });

  final AppIcon icon;
  final String? title;
  final List<String> body;
  final String? problem;

  /// Buttons, one below the other.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 13,
              children: [
                IconPicture(icon, size: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      if (title case final title?)
                        WholeWords(
                          title,
                          styles.rowTitle,
                          child: Balanced(
                            child: Text(title, style: styles.rowTitle),
                          ),
                        ),
                      for (final text in body)
                        WholeWords(
                          text,
                          styles.body,
                          child: Balanced(
                            child: Text(text, style: styles.body),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (problem != null || children.isNotEmpty)
            const SizedBox(height: 14),
          if (problem case final problem?) ProblemText(problem),
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const SizedBox(height: 10),
            child,
          ],
        ],
      ),
    );
  }
}
