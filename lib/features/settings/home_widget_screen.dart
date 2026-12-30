import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_widget/home_widget.dart';
import '../../domain/home_widget_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/home_widget.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../state/quick_add.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/fact_row.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'widget_list.dart';

/// The widget as it will look, what it may show, and the other ways to add an
/// expense from outside the app.
class HomeWidgetScreen extends ConsumerWidget {
  const HomeWidgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final wanted = ref.watch(homeAmountsProvider);
    if (!wanted.hasValue) {
      return HeroPage(title: texts.homeWidget, slivers: const []);
    }
    final isWanted = wanted.value!;
    final isHidden = ref.watch(hideAmountsProvider).value ?? false;
    final status = ref.watch(homeWidgetStatusProvider).value;
    final days = ref.watch(homeWidgetDaysProvider);
    final hasLock = ref.watch(lockProvider).value?.hasLock ?? false;
    final format = ref.watch(moneyFormatProvider);
    final note = !isWanted || isHidden || days == null || days.isEmpty
        ? null
        : homeWidgetNote(texts, days.first, format);

    return HeroPage(
      title: texts.homeWidget,
      space: 26,
      hero: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Picture(
              note: note,
              usual: [
                if (note != null)
                  for (final one
                      in ref.watch(homeUsualsProvider) ?? const <HomeUsual>[])
                    homeWidgetUsual(texts, one, format),
              ],
              // The month has to be set up first.
              isLater: isWanted && !isHidden && (days?.isEmpty ?? false),
            ),
            const SizedBox(height: 16),
            if (status != null) _Place(status),
          ],
        ),
      ),
      slivers: [
        SliverList.list(
          children: [
            const SizedBox(height: 18),
            if (status != null) ...[
              WidgetList(status),
              const SizedBox(height: 14),
            ],
            GroupedList(
              children: [
                SwitchRow(
                  icon: AppIcon.eye,
                  title: texts.homeWidgetShow,
                  details: texts.homeWidgetShowHint,
                  isOn: isWanted,
                  onChanged: ref.read(settingsStoreProvider).setHomeAmounts,
                ),
                // They have names and prices, so they need amounts.
                if (isWanted)
                  SwitchRow(
                    icon: AppIcon.repeat,
                    title: texts.homeUsual,
                    details: texts.homeUsualHint,
                    isOn: ref.watch(homeUsualProvider).value ?? false,
                    onChanged: ref.read(settingsStoreProvider).setHomeUsual,
                  ),
                if (hasLock)
                  SwitchRow(
                    icon: AppIcon.lock,
                    title: texts.homeWithoutPin,
                    details: texts.homeWithoutPinHint,
                    isOn: ref.watch(addWithoutPinProvider).value ?? false,
                    onChanged: (isOn) => _allow(context, ref, isOn),
                  ),
              ],
            ),
            // Said in both cases, so that nobody finds out afterwards.
            for (final text in [
              if (isWanted && isHidden)
                texts.homeWidgetAppHides
              else if (!isWanted)
                texts.homeWidgetHiddenNote,
              texts.homeWidgetWarning,
            ])
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                child: Balanced(
                  child: Text(text, style: TextStyles.of(context).rowDetail),
                ),
              ),
            const SizedBox(height: 8),
            GroupTitle(texts.quickAddMore),
            GroupedList(
              children: [
                FactRow(
                  AppIcon.phone,
                  title: texts.quickAddIcon,
                  texts.quickAddIconHint,
                ),
                FactRow(
                  AppIcon.sliders,
                  title: texts.quickAddTile,
                  texts.quickAddTileHint,
                ),
                FactRow(
                  AppIcon.lock,
                  title: texts.quickAddLock,
                  texts.quickAddLockHint,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// Only the owner can take the PIN away from something.
Future<void> _allow(BuildContext context, WidgetRef ref, bool isOn) async {
  final store = ref.read(settingsStoreProvider);
  if (isOn && !(await context.push<bool>('/confirm') ?? false)) return;
  await store.setAddWithoutPin(isOn);
}

/// Whether the widget is there already, and the way to put it there.
class _Place extends ConsumerWidget {
  const _Place(this.status);

  final HomeWidgetStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    if (!status.isUsed && status.canAdd) {
      return Center(
        child: PillButton(
          texts.homeWidgetAdd,
          onPressed: () => ref.read(homeWidgetProvider)?.add().ignore(),
        ),
      );
    }
    return Balanced(
      child: Text(
        status.isUsed ? texts.homeWidgetIsThere : texts.homeWidgetByHand,
        textAlign: TextAlign.center,
        style: TextStyles.of(context).bodySoft,
      ),
    );
  }
}

/// The widget about as the phone draws it, see `widget_usual.xml` and
/// `widget_wide.xml` on Android. Its colours stay the same whatever the user has
/// chosen for the app.
class _Picture extends StatelessWidget {
  const _Picture({
    required this.note,
    required this.usual,
    required this.isLater,
  });

  /// Null when it shows no amounts.
  final HomeWidgetNote? note;
  final List<HomeWidgetUsual> usual;

  /// Nothing can be said about today, so it only offers to open the app.
  final bool isLater;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.header;
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final quiet = styles.rowDetail.copyWith(color: palette.muted);
    final title = styles.section.copyWith(color: palette.ink);
    final name = isLater ? texts.homeWidgetLater : texts.appName;
    final note = this.note;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(Radii.sheet),
        border: Border.all(color: palette.edge),
      ),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note == null) ...[
                      WholeWords(name, title, child: Text(name, style: title)),
                      if (!isLater)
                        WholeWords(
                          texts.homeWidgetHidden,
                          quiet,
                          child: Text(texts.homeWidgetHidden, style: quiet),
                        ),
                    ] else ...[
                      Text(note.label, style: quiet),
                      // Smaller rather than cut off, as on the phone.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: MoneyText(
                          note.amount,
                          style: styles.section.copyWith(
                            fontSize: 26,
                            color: note.isOver ? palette.over : palette.ink,
                          ),
                        ),
                      ),
                      if (note.lit > 0) ...[
                        const SizedBox(height: 6),
                        _LightBar(note.lit),
                      ],
                      if (note.line.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        MoneyText(note.line, style: quiet),
                      ],
                    ],
                  ],
                ),
              ),
              ExcludeSemantics(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(Radii.key),
                  ),
                  child: Center(
                    child: LineIcon(
                      AppIcon.plus,
                      size: 22,
                      color: palette.onAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (usual.length == 1)
            _UsualRow(usual.single)
          else if (usual.isNotEmpty)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  for (final one in usual) Expanded(child: _UsualTile(one)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// White by day and by night, like the widget.
class _UsualTile extends StatelessWidget {
  const _UsualTile(this.usual);

  final HomeWidgetUsual usual;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.of(context).categoryName;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 7, 4, 6),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Column(
          children: [
            if (AppIcon.values.asNameMap()[usual.icon] case final icon?)
              IconPicture(icon, size: 26),
            for (final (text, color) in [
              (usual.label, Palette.day.ink),
              (usual.text, Palette.day.muted),
            ])
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(text, style: style.copyWith(color: color)),
              ),
          ],
        ),
      ),
    );
  }
}

/// One alone is a row, as it would be a mostly empty tile.
class _UsualRow extends StatelessWidget {
  const _UsualRow(this.usual);

  final HomeWidgetUsual usual;

  @override
  Widget build(BuildContext context) {
    final style = TextStyles.of(context).categoryName;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(Radii.button),
        ),
        child: Row(
          spacing: 12,
          children: [
            if (AppIcon.values.asNameMap()[usual.icon] case final icon?)
              IconPicture(icon, size: 30),
            Expanded(
              child: Text(
                usual.label,
                style: style.copyWith(color: Palette.day.ink),
              ),
            ),
            Text(usual.text, style: style.copyWith(color: Palette.day.muted)),
          ],
        ),
      ),
    );
  }
}

/// What is left, at the end of the bar.
class _LightBar extends StatelessWidget {
  const _LightBar(this.lit);

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(3)),
  );

  final int lit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 6,
      alignment: AlignmentDirectional.centerEnd,
      decoration: ShapeDecoration(color: Palette.header.track, shape: _shape),
      child: FractionallySizedBox(
        widthFactor: lit / HomeWidgetDay.whole,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: ShapeDecoration(color: LampColours.left, shape: _shape),
        ),
      ),
    ),
  );
}
