import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/cloud/cloud_backup.dart';
import '../../domain/about.dart';
import '../../domain/calendar.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/look.dart';
import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/event_counter.dart';
import '../../state/home_widget.dart';
import '../../state/layout.dart';
import '../../state/lock.dart';
import '../../state/family.dart';
import '../../state/month_starter.dart';
import '../../state/providers.dart';
import '../../state/quick_add.dart';
import '../../state/reminders.dart';
import '../../state/shortcuts.dart';
import '../../state/suggestions.dart';
import '../../state/updates.dart';
import '../../ui/cards.dart';
import '../../ui/colour_names.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/languages.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/palette_for.dart';
import '../../ui/section_header.dart';
import '../../ui/surfaces.dart';
import '../../ui/tab_look.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import '../../ui/money_card.dart';

String startDayName(Texts texts, StartDay day) =>
    day.isLast ? texts.monthStartLast : texts.monthStartDay(day.day);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final tabs = ref.watch(tabLayoutProvider).value ?? const TabLayout();
    final month = ref.watch(monthLayoutProvider).value ?? const MonthLayout();
    final entry = ref.watch(quickEntryProvider).value ?? const QuickEntry();
    final look = ref.watch(lookProvider).value ?? const Look();
    final categories = ref.watch(categoriesProvider).value;
    final choices =
        ref.watch(choicesProvider).value ?? const SuggestionChoices();
    final hasReminders =
        ref.watch(reminderSettingsProvider).value?.isOn ?? false;
    final isAllowed = ref.watch(reminderStatusProvider).value?.allowed ?? true;
    final isBlocked = hasReminders && !isAllowed;
    final updates = ref.watch(updatesProvider);

    // The order and the words of the last two groups are those of Event Counter,
    // so that somebody with both apps finds the same in the same place.
    Widget group(List<Widget> rows) =>
        GroupedList(lineStart: GroupedList.settingLine, children: rows);

    return HeroPage(
      title: texts.settings,
      hasOwnCard: true,
      hero: const _BackupCard(),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 14),
            _Pages(tabs.others),
            GroupTitle(texts.settingsMonths),
            group([
              SettingRow(
                icon: AppIcon.calendar,
                title: texts.monthStart,
                value: startDayName(
                  texts,
                  ref.watch(calendarProvider).value?.current ??
                      const StartDay(1),
                ),
                onTap: () => context.push('/settings/month-start'),
              ),
              SwitchRow(
                icon: AppIcon.repeat,
                title: texts.autoMonths,
                details: texts.autoMonthsHint,
                isOn: ref.watch(monthStartsProvider).value?.isAuto ?? true,
                onChanged: (isOn) => ref
                    .read(settingsStoreProvider)
                    .changeMonthStarts(
                      (now) =>
                          (isAuto: isOn, begun: now.begun, undone: now.undone),
                    ),
              ),
              SettingRow(
                icon: AppIcon.people,
                title: texts.family,
                details: texts.familyHint,
                value: switch (ref.watch(membersProvider).value) {
                  final family? when family.isNotEmpty => '${family.length}',
                  _ => null,
                },
                onTap: () => context.push('/family'),
              ),
              SettingRow(
                icon: AppIcon.grid,
                title: texts.categories,
                value: categories == null ? null : '${categories.length}',
                onTap: () => context.push('/categories'),
              ),
            ]),
            GroupTitle(texts.notifications),
            group([
              SettingRow(
                icon: AppIcon.bell,
                title: texts.notifications,
                details: isAllowed
                    ? texts.notificationsAllowed
                    : texts.notificationsBlocked,
                onTap: () => _allow(ref, isAllowed: isAllowed),
              ),
              SettingRow(
                icon: AppIcon.calendar,
                title: texts.reminders,
                details: isBlocked ? texts.remindersOnBlocked : null,
                value: isBlocked
                    ? null
                    : hasReminders
                    ? texts.lockOn
                    : texts.lockOff,
                onTap: () => context.push('/settings/reminders'),
              ),
              if (ref.watch(quickAddProvider) != null)
                SettingRow(
                  icon: AppIcon.receipt,
                  title: texts.receiptsSetting,
                  details: texts.receiptsSettingHint,
                  onTap: () => _allow(ref, isAllowed: isAllowed),
                ),
            ]),
            const SizedBox(height: 12),
            group([
              SettingRow(
                icon: AppIcon.bulb,
                title: texts.suggestions,
                details: texts.suggestionsOnPhone,
                value: switch (SuggestionKind.values.length -
                    choices.off.length) {
                  0 => texts.suggestionsAllOff,
                  final on when on < SuggestionKind.values.length =>
                    texts.suggestionsSomeOn(on),
                  _ => texts.suggestionsAllOn,
                },
                onTap: () => context.push('/settings/suggestions'),
              ),
            ]),
            GroupTitle(texts.settingsLook),
            group([
              SettingRow(
                icon: AppIcon.globe,
                title: texts.language,
                value: languageNames[texts.localeName],
                onTap: () => context.push('/settings/language'),
              ),
              SettingRow(
                icon: AppIcon.contrast,
                title: texts.look,
                value: [
                  switch (look.mode) {
                    LookMode.system => texts.themeSystem,
                    LookMode.light => texts.themeLight,
                    LookMode.dark => texts.themeDark,
                  },
                  if (look.accent != null)
                    chosenColourName(
                      texts,
                      look.accent,
                      readyAccents,
                      isDark: Palette.of(context).isDark,
                    ),
                ].join(', '),
                onTap: () => context.push('/settings/look'),
              ),
              SettingRow(
                icon: AppIcon.wallet,
                title: texts.monthLayout,
                value: month == const MonthLayout()
                    ? texts.layoutIsUsual
                    : texts.layoutIsOwn,
                onTap: () => context.push('/settings/month'),
              ),
              SettingRow(
                icon: AppIcon.pencil,
                title: texts.quickEntry,
                value: entry.hasSaveButton
                    ? texts.quickEntryButton
                    : texts.quickEntryTap,
                onTap: () => context.push('/settings/adding'),
              ),
              if (ref.watch(homeWidgetProvider) != null)
                SettingRow(
                  icon: AppIcon.home,
                  title: texts.homeWidget,
                  value: switch ((
                    ref.watch(homeWidgetStatusProvider).value?.isUsed,
                    ref.watch(homeAmountsProvider).value,
                    ref.watch(hideAmountsProvider).value,
                  )) {
                    (true, true, false) => texts.homeWidgetAmountsOn,
                    (true, false, _) ||
                    (true, _, true) => texts.homeWidgetAmountsOff,
                    _ => null,
                  },
                  onTap: () => context.push('/settings/widget'),
                ),
              SettingRow(
                icon: AppIcon.sliders,
                title: texts.tabs,
                // Below, because three names need the whole row.
                details: [
                  texts.tabHome,
                  for (final tab in tabs.tabs) tabName(texts, tab),
                ].join(', '),
                onTap: () => context.push('/settings/tabs'),
              ),
            ]),
            GroupTitle(texts.settingsPrivacy),
            group([
              SettingRow(
                icon: AppIcon.lock,
                title: texts.appLock,
                value: (ref.watch(lockProvider).value?.hasLock ?? false)
                    ? texts.lockOn
                    : texts.lockOff,
                onTap: () =>
                    openAfterConfirming(context, ref, '/settings/lock'),
              ),
              SwitchRow(
                icon: AppIcon.eyeOff,
                title: texts.hideAmounts,
                details: texts.hideAmountsHint,
                isOn: ref.watch(hideAmountsProvider).value ?? false,
                onChanged: ref.read(settingsStoreProvider).setHideAmounts,
              ),
              if (ref.watch(hasEventCounterProvider).value ?? false)
                SettingRow(
                  icon: AppIcon.calendar,
                  title: texts.eventCounter,
                  value: (ref.watch(linkSharingProvider).value?.dates ?? false)
                      ? texts.eventCounterOn
                      : texts.eventCounterOff,
                  onTap: () => context.push('/settings/event-counter'),
                ),
              _backup(context, ref),
              SettingRow(
                icon: AppIcon.trash,
                title: texts.erase,
                details: texts.eraseHint,
                isDanger: true,
                onTap: () => openAfterConfirming(context, ref, '/erase'),
              ),
            ]),
            const SizedBox(height: 22),
            group([
              // Not where something else brings the updates.
              if (updates is! UpdatesOff)
                SettingRow(
                  icon: AppIcon.repeat,
                  title: texts.updates,
                  value: updates.release == null
                      ? texts.aboutVersion(appVersion)
                      : texts.updatesNew,
                  onTap: () => context.push('/settings/updates'),
                ),
              SettingRow(
                icon: AppIcon.info,
                title: texts.settingsAbout,
                value: updates is UpdatesOff
                    ? texts.aboutVersion(appVersion)
                    : null,
                onTap: () => context.push('/settings/about'),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(36, 18, 36, 12),
              child: Balanced(
                child: Text(
                  texts.privacyNote,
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

  /// Asks for the permission where the phone still does that, and otherwise opens
  /// its page for the notifications of this app.
  Future<void> _allow(WidgetRef ref, {required bool isAllowed}) async {
    final scheduler = ref.read(reminderSchedulerProvider);
    // The page may be gone before the phone has been answered.
    final container = ProviderScope.containerOf(ref.context, listen: false);
    if (!isAllowed) {
      await scheduler.ask();
      container.invalidate(reminderStatusProvider);
      if ((await scheduler.status()).allowed) return;
    }
    await scheduler.openSettings();
  }

  Widget _backup(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final (:details, :value) = switch (ref.watch(cloudProvider).value) {
      CloudView(needsUser: true) => (details: texts.cloudNeedsYou, value: null),
      CloudView(isOn: true, state: CloudState(:final lastAt?)) => (
        details: null,
        value: Day.of(lastAt) == ref.watch(todayProvider)
            ? texts.cloudLastToday
            : texts.cloudLast(shortDate(context, Day.of(lastAt))),
      ),
      _ => (details: texts.filesHint, value: null),
    };
    return SettingRow(
      icon: AppIcon.download,
      title: texts.files,
      details: details,
      value: value,
      onTap: () => openAfterConfirming(context, ref, '/files'),
    );
  }
}

/// The pages that have no place in the bar, and what else there is to open.
class _Pages extends ConsumerWidget {
  const _Pages(this.pages);

  final List<AppTab> pages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final loans = ref.watch(loansPathProvider);
    final events = ref.watch(eventsPathProvider);
    final tiles = [
      for (final page in pages)
        _PageTile(tabIcon(page), tabName(texts, page), tabPath(page)),
      _PageTile(
        AppIcon.split,
        texts.shortcutSplit,
        '/people',
        label: texts.lineLent,
      ),
      _PageTile(AppIcon.bank, texts.loansTitle, loans),
      _PageTile(
        AppIcon.fireworks,
        texts.shortcutEvents,
        events,
        label: texts.occasionsTitle,
      ),
      _PageTile(AppIcon.flag, texts.sectionLimits, '/budget'),
    ];
    return Padding(
      padding: cardMargin,
      child: LayoutBuilder(
        builder: (context, size) {
          final inRow = hasLargeText(context) ? 2 : 3;
          final width = (size.maxWidth - 10 * (inRow - 1)) / inRow;
          return Column(
            spacing: 10,
            children: [
              for (var i = 0; i < tiles.length; i += inRow)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      for (var k = i; k < i + inRow; k++)
                        Expanded(
                          child: k < tiles.length
                              ? tiles[k].within(width)
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Whether everything would be safe if the phone was lost. The first thing on the
/// page, because nobody looks for it before it is too late.
class _BackupCard extends ConsumerWidget {
  const _BackupCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final hasCloud = ref.watch(cloudConfigProvider) != null;
    final cloud = ref.watch(cloudProvider).value ?? const CloudView();
    final isSafe = hasCloud && cloud.isOn && !cloud.needsUser;
    final lastAt = cloud.state?.lastAt;
    return Padding(
      padding: cardMargin,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: MoneyCard(
            colour: isSafe ? CardColours.goals : null,
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            onTap: () => openAfterConfirming(
              context,
              ref,
              hasCloud ? '/files/cloud' : '/files',
            ),
            child: Builder(
              builder: (context) {
                final styles = TextStyles.of(context);
                return Row(
                  spacing: 12,
                  children: [
                    const IconPicture(AppIcon.cloud, size: 44),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasCloud ? texts.cloud : texts.files,
                            style: styles.section,
                          ),
                          Text(
                            !hasCloud
                                ? texts.cloudNotHere
                                : cloud.needsUser
                                ? texts.cloudNeedsYou
                                : !cloud.isOn
                                ? texts.safeBody
                                : lastAt == null
                                ? texts.cloudNever
                                : texts.cloudLastWhen(
                                    momentName(
                                      context,
                                      lastAt,
                                      ref.watch(todayProvider),
                                    ),
                                  ),
                            style: styles.rowDetail,
                          ),
                        ],
                      ),
                    ),
                    LineIcon(
                      isSafe ? AppIcon.check : AppIcon.next,
                      size: 20,
                      color: styles.ink,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile(this.icon, this.name, this.path, {this.label, this.width});

  final AppIcon icon;
  final String name;
  final String path;

  /// For a screen reader, where one short word says too little.
  final String? label;

  /// Known from outside, as tiles in a row are as high as the highest.
  final double? width;

  _PageTile within(double width) =>
      _PageTile(icon, name, path, label: label, width: width);

  @override
  Widget build(BuildContext context) => SurfaceCard(
    radius: Radii.tile,
    margin: EdgeInsets.zero,
    padding: const EdgeInsets.fromLTRB(6, 14, 6, 11),
    onTap: () => context.push(path),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 7,
      children: [
        IconPicture(icon, size: 42),
        Text(
          name,
          semanticsLabel: label,
          textAlign: TextAlign.center,
          style: TextStyles.of(context).categoryName,
          textScaler: switch (width) {
            final width? => scalerForWholeWords(
              context,
              name,
              TextStyles.of(context).categoryName,
              width: width - 13,
            ),
            null => null,
          },
        ),
      ],
    ),
  );
}
