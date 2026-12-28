import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/home_widget/home_widget.dart';
import '../../domain/home_widget_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../state/home_widget.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/fact_row.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/section_header.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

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
    final note = !isWanted || isHidden || days == null || days.isEmpty
        ? null
        : homeWidgetNote(texts, days.first, ref.watch(moneyFormatProvider));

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
              // The widget says the same when the month has to be set up first.
              line: isWanted && !isHidden && (days?.isEmpty ?? false)
                  ? texts.homeWidgetLater
                  : texts.homeWidgetHidden,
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
            GroupedList(
              children: [
                SwitchRow(
                  icon: AppIcon.eye,
                  title: texts.homeWidgetShow,
                  details: texts.homeWidgetShowHint,
                  isOn: isWanted,
                  onChanged: ref.read(settingsStoreProvider).setHomeAmounts,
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

/// The widget in its wide form, drawn like `widget_wide.xml` on Android. Its
/// colours stay the same whatever the user has chosen for the app.
class _Picture extends StatelessWidget {
  const _Picture({required this.note, required this.line});

  /// Null when it shows no amounts.
  final HomeWidgetNote? note;

  /// What stands below the name then.
  final String line;

  @override
  Widget build(BuildContext context) {
    const palette = Palette.night;
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final quiet = styles.rowDetail.copyWith(color: palette.muted);
    final note = this.note;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [palette.page.first, palette.page[3]],
        ),
        borderRadius: BorderRadius.circular(Radii.tile),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note == null) ...[
                  Text(
                    texts.appName,
                    style: styles.section.copyWith(color: palette.ink),
                  ),
                  Text(line, style: quiet),
                ] else ...[
                  Text(note.label, style: quiet),
                  // Smaller rather than cut off, as on the phone.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MoneyText(
                      note.amount,
                      style: styles.section.copyWith(
                        fontSize: 26,
                        color: note.isOver ? palette.over : LampColours.number,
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
                shape: BoxShape.circle,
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
    );
  }
}

/// What is left glows at the end of the bar, as in the app.
class _LightBar extends StatelessWidget {
  const _LightBar(this.lit);

  final int lit;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 6,
      alignment: AlignmentDirectional.centerEnd,
      decoration: ShapeDecoration(
        color: Palette.night.track,
        shape: const StadiumBorder(),
      ),
      child: FractionallySizedBox(
        widthFactor: lit / HomeWidgetDay.whole,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: ShapeDecoration(
            gradient: LinearGradient(colors: LampColours.goldBeam),
            shape: StadiumBorder(),
          ),
        ),
      ),
    ),
  );
}
