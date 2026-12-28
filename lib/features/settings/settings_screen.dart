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
import '../../state/home_widget.dart';
import '../../state/layout.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/reminders.dart';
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
import '../../ui/money_tint.dart';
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
    final isBlocked =
        hasReminders &&
        !(ref.watch(reminderStatusProvider).value?.allowed ?? true);
    final updates = ref.watch(updatesProvider);

    Widget group(List<Widget> rows) =>
        GroupedList(lineStart: GroupedList.settingLine, children: rows);

    return HeroPage(
      title: texts.settings,
      hasOwnCard: true,
      hero: const _BackupCard(),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 16),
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
              SettingRow(
                icon: AppIcon.grid,
                title: texts.categories,
                value: categories == null ? null : '${categories.length}',
                onTap: () => context.push('/categories'),
              ),
              SettingRow(
                icon: AppIcon.people,
                title: texts.lineLent,
                onTap: () => context.push('/people'),
              ),
              SettingRow(
                icon: AppIcon.bell,
                title: texts.reminders,
                details: isBlocked ? texts.remindersOnBlocked : null,
                value: isBlocked
                    ? null
                    : hasReminders
                    ? texts.lockOn
                    : texts.lockOff,
                onTap: () => context.push('/settings/reminders'),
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
              _backup(context, ref),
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
                icon: AppIcon.gauge,
                title: texts.monthLayout,
                value: month == const MonthLayout()
                    ? texts.layoutIsUsual
                    : texts.layoutIsOwn,
                onTap: () => context.push('/settings/month'),
              ),
              SettingRow(
                icon: AppIcon.plus,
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
                  texts.tabMonth,
                  for (final tab in tabs.tabs) tabName(texts, tab),
                ].join(', '),
                onTap: () => context.push('/settings/tabs'),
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
                title: texts.about,
                value: updates is UpdatesOff
                    ? texts.aboutVersion(appVersion)
                    : null,
                onTap: () => context.push('/settings/about'),
              ),
              SettingRow(
                icon: AppIcon.trash,
                title: texts.erase,
                details: texts.eraseHint,
                isDanger: true,
                onTap: () => openAfterConfirming(context, ref, '/erase'),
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

/// The pages that have no place in the bar, as tiles in pairs.
class _Pages extends StatelessWidget {
  const _Pages(this.pages);

  final List<AppTab> pages;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: LayoutBuilder(
      builder: (context, size) {
        final isNarrow = hasLargeText(context) || size.maxWidth < 300;
        final inRow = isNarrow ? 1 : 2;
        return Column(
          spacing: 10,
          children: [
            for (var i = 0; i < pages.length; i += inRow)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    for (final page in pages.skip(i).take(inRow))
                      Expanded(child: _PageTile(page)),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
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

class _PageTile extends ConsumerWidget {
  const _PageTile(this.page);

  final AppTab page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final (icon, details) = switch (page) {
      AppTab.plan => (AppIcon.flag, texts.settingsPlan),
      AppTab.insights => (AppIcon.bars, texts.settingsInsights),
      AppTab.activity => (AppIcon.search, texts.settingsActivity),
      AppTab.bills => (AppIcon.list, _bills(context, texts, ref)),
    };
    return SurfaceCard(
      radius: Radii.tile,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () => context.push(tabPath(page)),
      child: Row(
        spacing: 11,
        children: [
          IconTile(icon, tint: MoneyTint.need),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tabName(texts, page), style: styles.rowTitle),
                Text(details, style: styles.rowDetail),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// How many there are this month, once that is known.
  String _bills(BuildContext context, Texts texts, WidgetRef ref) {
    final calendar = ref.watch(calendarProvider).value;
    if (calendar == null) return '';
    final now = calendar.containing(ref.watch(todayProvider));
    final month = ref.watch(monthDataProvider(now)).value;
    if (month == null) return '';
    // Those that come later are bills as well.
    return month.bills.isEmpty && month.rhythms.isNotEmpty
        ? texts.billsNone(shortMonthName(context, now))
        : texts.settingsBills(month.bills.length);
  }
}
