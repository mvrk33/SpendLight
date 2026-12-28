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

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final other = this.other;
    final isTall = other != null || hasLargeText(context);
    final button = PillButton(action, onPressed: onAction);
    final words = Row(
      crossAxisAlignment: isTall
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        IconTile(icon, tint: tint),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              MoneyText(
                text,
                style: styles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              if (details case final details?)
                Balanced(child: Text(details, style: styles.rowDetail)),
            ],
          ),
        ),
        if (!isTall) ...[const SizedBox(width: 10), button],
      ],
    );
    return SurfaceCard(
      radius: Radii.list,
      // With one answer the whole card gives it.
      onTap: other == null ? onAction : null,
      padding: EdgeInsetsDirectional.fromSTEB(13, isTall ? 13 : 8, 13, 8),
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
    onAction: () => context.push('/carry'),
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
