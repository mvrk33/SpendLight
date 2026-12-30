/// What the Month screen asks for before anything else, each on a card of its
/// own.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/updates.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'carry_sheet.dart';
import '../../ui/balanced_text.dart';

/// A sentence with what can be done about it.
class _Decision extends StatelessWidget {
  const _Decision({
    required this.icon,
    required this.text,
    required this.action,
    required this.onAction,
    this.tint = MoneyTint.neutral,
    this.details,
    this.other,
    this.onOther,
    this.last,
    this.onLast,
  });

  final AppIcon icon;
  final MoneyTint tint;
  final String text;
  final String? details;
  final String action;
  final VoidCallback onAction;

  /// A second answer. The buttons then stand below the words.
  final String? other;
  final VoidCallback? onOther;

  /// A third one, softer than the others.
  final String? last;
  final VoidCallback? onLast;

  static const _side = 13.0;
  static const _tileGap = 12.0;
  static const _buttonGap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _card(
      context,
      isTall:
          other != null ||
          hasLargeText(context) ||
          !_fitsBeside(context, box.maxWidth),
    ),
  );

  TextStyle _words(BuildContext context) =>
      TextStyles.of(context).body.copyWith(fontWeight: FontWeight.w600);

  /// Whether the words still read well with the button at their end.
  bool _fitsBeside(BuildContext context, double width) => namesFit(
    context,
    text,
    _words(context),
    width:
        width -
        cardMargin.horizontal -
        2 * _side -
        IconTile.usual -
        _tileGap -
        _buttonGap -
        PillButton.widthOf(context, action),
    lines: 3,
  );

  Widget _card(BuildContext context, {required bool isTall}) {
    final styles = TextStyles.of(context);
    final other = this.other;
    final button = PillButton(action, onPressed: onAction);
    final words = Row(
      crossAxisAlignment: isTall
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        IconTile(icon, tint: tint),
        const SizedBox(width: _tileGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              MoneyText(text, style: _words(context)),
              if (details case final details?)
                Balanced(child: Text(details, style: styles.rowDetail)),
            ],
          ),
        ),
        if (!isTall) ...[const SizedBox(width: _buttonGap), button],
      ],
    );
    return SurfaceCard(
      radius: Radii.list,
      // With one answer the whole card gives it.
      onTap: other == null ? onAction : null,
      padding: EdgeInsetsDirectional.fromSTEB(_side, isTall ? 13 : 8, _side, 8),
      child: !isTall
          ? words
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                words,
                Wrap(
                  spacing: 4,
                  children: [
                    button,
                    if (other != null) LinkButton(other, onPressed: onOther),
                    if (last case final last?)
                      LinkButton(last, isQuiet: true, onPressed: onLast),
                  ],
                ),
              ],
            ),
    );
  }
}

/// Backups have stopped until the user does something. Believing in a backup
/// that is not made would be worse than having none.
class BackupDecision extends ConsumerWidget {
  const BackupDecision({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    return _Decision(
      icon: AppIcon.cloud,
      text: texts.cloudNeedsYou,
      action: texts.cloudSeeWhat,
      onAction: () => openAfterConfirming(context, ref, '/files/cloud'),
    );
  }
}

/// Comes once, a week after the start, when nothing would bring the money back.
class NoBackupDecision extends ConsumerWidget {
  const NoBackupDecision({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    Future<void> end() async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(settingsStoreProvider).endBackupReminder();
      } on Object {
        messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
      }
    }

    return _Decision(
      icon: AppIcon.cloud,
      text: texts.safeNone,
      details: texts.safeBody,
      action: texts.safeGoogle,
      onAction: () {
        end().ignore();
        openAfterConfirming(context, ref, '/files/cloud');
      },
      other: texts.notNow,
      onOther: end,
    );
  }
}

/// Offered after a week without entries. It never says how many were missed.
class CheckDecision extends ConsumerWidget {
  const CheckDecision({required this.today, super.key});

  final Day today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    Future<void> decline() async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await ref.read(settingsStoreProvider).declineCheck(today);
      } on Object {
        messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
      }
    }

    return _Decision(
      icon: AppIcon.wallet,
      tint: MoneyTint.need,
      text: texts.balanceOffer,
      details: texts.balanceOfferBody,
      action: texts.checkBalance,
      onAction: () => context.push('/balance'),
      other: texts.dismiss,
      onOther: decline,
    );
  }
}

/// A quiet reminder that last month's leftover or overspend is undecided.
class CarryDecision extends StatelessWidget {
  const CarryDecision({
    required this.data,
    required this.left,
    required this.format,
    super.key,
  });

  final MonthData data;
  final int left;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) => _Decision(
    icon: AppIcon.history,
    tint: left > 0 ? MoneyTint.saving : MoneyTint.neutral,
    // "₹2,000 left" stays together at the end of a line.
    text: carrySentence(
      context,
      data,
      left,
      format,
    ).replaceFirst(RegExp(r' (?=\S+$)'), '\u00a0'),
    action: Texts.of(context).decide,
    onAction: () => context.push('/carry?month=${data.period.id}'),
  );
}

/// Offers money from a goal when more was spent than planned. This is the only
/// place that does.
class CoverDecision extends StatelessWidget {
  const CoverDecision({super.key});

  @override
  Widget build(BuildContext context) => GroupedList(
    children: [
      ListRow(
        leading: const IconTile(AppIcon.flag, tint: MoneyTint.saving),
        title: Texts.of(context).goalCover,
        trailing: const RowArrow(),
        onTap: () => context.push('/goals/take'),
      ),
    ],
  );
}

/// What there is to say about updates of the app. It only comes when nothing
/// above is waiting.
class UpdateDecision extends ConsumerWidget {
  const UpdateDecision({required this.card, required this.isNew, super.key});

  final UpdateCard card;

  /// Whether it has only just come. What is tapped then was meant for something
  /// else.
  final bool Function() isNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final updates = ref.read(updatesProvider.notifier);

    VoidCallback after(VoidCallback answer) => () {
      if (!isNew()) answer();
    };
    void tell(ScaffoldMessengerState messenger, String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    Future<void> answer({required bool isYes}) async {
      final messenger = ScaffoldMessenger.of(context);
      // Looking for an update can take a while, so this does not wait for it.
      tell(messenger, texts.updatesAnswered);
      try {
        await updates.turn(on: isYes, isCard: true);
      } on Object {
        tell(messenger, texts.saveFailed);
      }
    }

    return switch (card) {
      AskAboutUpdates() => _Decision(
        icon: AppIcon.repeat,
        text: texts.updatesAsk,
        details: texts.updatesAskBody,
        action: texts.updatesYes,
        onAction: after(() => answer(isYes: true)),
        other: texts.updatesNo,
        onOther: after(() => answer(isYes: false)),
      ),
      UpdateWaiting(:final release) => _Decision(
        icon: AppIcon.repeat,
        text: texts.updatesFound('${release.version}'),
        details: texts.updatesStays,
        action: texts.updatesSee,
        onAction: after(() => context.push('/update')),
        other: texts.notNow,
        onOther: after(updates.notNow),
        last: texts.updatesSkip,
        onLast: after(() => updates.skip(isCard: true)),
      ),
    };
  }
}
