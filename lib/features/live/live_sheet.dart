import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/live/live_spending.dart';
import '../../data/stores/occasion_store.dart';
import '../../domain/live_spending.dart';
import '../../l10n/app_localizations.dart';
import '../../state/live_spending.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'live_picture.dart';

/// Thrown when the phone does not show notifications of this app.
class _Blocked implements Exception {}

/// Starts keeping an occasion or a limit for shopping in view, with a picture of
/// what others may see. Once it is in view, it ends it.
class LiveSheet extends ConsumerStatefulWidget {
  const LiveSheet({this.occasionId, super.key});

  /// Null for shopping.
  final String? occasionId;

  @override
  ConsumerState<LiveSheet> createState() => _LiveSheetState();
}

class _LiveSheetState extends ConsumerState<LiveSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _limit = TextEditingController();
  final _id = LiveActions.newId();
  var _isOnLockScreen = false;
  var _hasDetails = false;
  var _isBlocked = false;

  /// What was in view when that was last known.
  LiveState? _shown;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  /// What would be started now. The limit can still be missing.
  LiveChoice get _choice => switch (widget.occasionId) {
    final id? => LiveOccasion(
      id: _id,
      occasionId: id,
      isOnLockScreen: _isOnLockScreen,
      hasDetails: _hasDetails,
    ),
    null => LiveShopping(
      id: _id,
      limit: ref.read(moneyFormatProvider).parse(_limit.text) ?? 0,
      day: ref.read(todayProvider),
      isOnLockScreen: _isOnLockScreen,
      hasDetails: _hasDetails,
    ),
  };

  /// Whether [choice] is what this sheet is about.
  bool _isAbout(LiveChoice? choice) => switch (choice) {
    LiveOccasion(:final occasionId) => occasionId == widget.occasionId,
    LiveShopping() => widget.occasionId == null,
    null => false,
  };

  /// Null when it cannot be kept in view, or not yet known.
  LiveState? _stateOf(LiveChoice choice) {
    final today = ref.watch(todayProvider);
    switch (choice) {
      case LiveShopping():
        return LiveState.shopping(choice, spent: 0, today: today);
      case LiveOccasion(:final occasionId):
        final view = (ref.watch(occasionsProvider).value ?? const [])
            .where((o) => o.id == occasionId)
            .firstOrNull;
        final expenses = choice.hasDetails
            ? ref.watch(occasionExpensesProvider(occasionId)).value
            : null;
        return view == null
            ? null
            : LiveState.occasion(
                choice,
                name: view.name,
                kind: view.row.kind,
                start: view.row.startDay,
                end: view.row.endDay,
                isDone: view.isDone,
                spent: view.sum.spent,
                budget: view.sum.budget,
                today: today,
                details: liveDetails(
                  expenses ?? const <OccasionExpense>[],
                  occasion: view,
                ),
              );
    }
  }

  Future<void> _start() async {
    final choice = _choice;
    final state = _stateOf(choice);
    if (state == null) return;
    final format = ref.read(moneyFormatProvider);
    final note = liveNote(Texts.of(context), state, format);
    setState(() => _isBlocked = false);
    final actions = ref.read(liveActionsProvider);
    if (choice is LiveShopping) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
    }
    if (await actions.start(choice, note)) return;
    if (mounted) setState(() => _isBlocked = true);
    throw _Blocked();
  }

  @override
  String? describeError(Object error) =>
      error is _Blocked ? Texts.of(context).liveBlocked : null;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final read = ref.watch(liveChoiceProvider);
    if (!read.hasValue) return const SizedBox(height: 200);
    final now = read.value;
    final isRunning = _isAbout(now) && !isSaving;
    // While it is in view, exactly what the phone was told.
    final plan = ref.watch(livePlanProvider);
    // Not known for a moment, such as while the last expenses are read, is not over.
    if (isRunning && plan != null) {
      _shown = plan is LiveNow ? plan.state : null;
    }
    final state = isRunning ? _shown : _stateOf(_choice);
    final isShopping = widget.occasionId == null;
    final isKnown = isRunning
        ? plan != null
        : isShopping || ref.watch(occasionsProvider).hasValue;
    if (state == null && !isKnown) return const SizedBox(height: 200);
    final title = isShopping ? texts.liveShopping : texts.liveKeep;
    if (state == null) {
      // Over or gone meanwhile.
      return SheetBody(
        title: title,
        children: [
          Text(
            texts.liveOver,
            textAlign: TextAlign.center,
            style: styles.bodySoft,
          ),
          const SizedBox(height: 8),
        ],
      );
    }
    final LiveNote note = liveNote(texts, state, format);

    return Form(
      key: _form,
      child: SheetBody(
        title: title,
        problem: switch (saveError) {
          final error? when _isBlocked => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              error,
              LinkButton(
                texts.openPhoneSettings,
                hasArrow: true,
                onPressed: () =>
                    ref.read(reminderSchedulerProvider).openSettings().ignore(),
              ),
            ],
          ),
          final error => error,
        },
        button: isRunning
            ? MainButton(
                texts.liveEnd,
                onPressed: () => saveOnce(ref.read(liveActionsProvider).end),
              )
            : MainButton(
                texts.liveKeep,
                onPressed: isSaving
                    ? null
                    : () {
                        if (!isShopping || isComplete(_form)) saveOnce(_start);
                      },
              ),
        children: [
          LivePicture(note),
          if (isShopping && !isRunning) ...[
            AmountField(
              controller: _limit,
              format: format,
              label: texts.liveLimit,
              allowZero: false,
              isMain: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (isShopping)
            Balanced(
              child: Text(texts.liveShoppingBody, style: styles.bodySoft),
            ),
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              SwitchRow(
                icon: AppIcon.receipt,
                title: texts.liveDetails,
                details: isShopping
                    ? texts.liveDetailsHint
                    : texts.liveDetailsNextHint,
                isOn: isRunning ? now!.hasDetails : _hasDetails,
                onChanged: isSaving
                    ? null
                    : (isOn) => isRunning
                          ? ref
                                .read(settingsStoreProvider)
                                .changeLive(hasDetails: isOn)
                          : setState(() => _hasDetails = isOn),
              ),
              SwitchRow(
                icon: AppIcon.lock,
                title: texts.liveLock,
                details: texts.liveLockHint,
                isOn: isRunning ? state.isOnLockScreen : _isOnLockScreen,
                onChanged: isSaving
                    ? null
                    : (isOn) => isRunning
                          ? ref
                                .read(settingsStoreProvider)
                                .changeLive(isOnLockScreen: isOn)
                          : setState(() => _isOnLockScreen = isOn),
              ),
            ],
          ),
          // Said before it starts, so that nobody finds out afterwards.
          for (final text in [
            if (format.isHidden) texts.liveAppHides,
            texts.liveShows,
            isShopping
                ? texts.liveEndsTonight
                : texts.liveEndsAfter(shortDate(context, state.until)),
            if (!isRunning && now != null) texts.liveReplaces,
          ])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Balanced(child: Text(text, style: styles.rowDetail)),
            ),
        ],
      ),
    );
  }
}
