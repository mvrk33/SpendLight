import 'package:flutter/widgets.dart';

import '../../domain/calendar.dart';
import '../../domain/quick_entry.dart';
import '../../domain/widget_cards.dart';
import '../../l10n/app_localizations.dart';
import '../../state/widget_cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/icons.dart';
import '../../ui/money_format.dart';
import '../../ui/widget_picture.dart';

/// What each widget looks like, with made-up amounts in the language and the
/// currency of the app. Also what the phone shows in its own list of widgets,
/// which `tool/widget_previews_test.dart` draws from this.
class WidgetSample extends StatelessWidget {
  const WidgetSample(this.kind, {required this.format, super.key});

  final WidgetKind kind;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return WidgetPicture(
      kind,
      _card(context, texts),
      other: texts.categoryOther,
      tiles: [
        for (final key in firstTiles)
          (
            key: key,
            label: categoryName(texts, builtIn: key),
            icon: categoryIcon(builtIn: key).name,
          ),
      ],
    );
  }

  WidgetCard _card(BuildContext context, Texts texts) {
    String money(int whole) => format(whole * format.wholeUnit);
    String date(int month, int day) =>
        dateWithWeekday(context, Day(2027, month, day));
    final name = widgetNames(texts, kind).name;
    return switch (kind) {
      WidgetKind.today => WidgetCard(
        title: name,
        icon: AppIcon.wallet.name,
        big: money(816),
        line: texts.widgetLeftOf(money(1236)),
        bar: 660,
        foot: texts.occasionSpentOnly(money(420)),
      ),
      WidgetKind.bill => WidgetCard(
        title: name,
        icon: AppIcon.wifi.name,
        big: texts.billInternet,
        line: '${money(1000)}, ${date(4, 15)}',
        tap: _tick(texts.paid),
      ),
      WidgetKind.quickAdd => WidgetCard(title: name),
      WidgetKind.goals => WidgetCard(
        title: name,
        foot: texts.goalsWaiting(money(4000)),
        rows: [
          for (final (name, icon, saved, target) in [
            (texts.occasionTrip, AppIcon.plane, 18000, 25000),
            (texts.occasionBirthday, AppIcon.gift, 8700, 30000),
          ])
            WidgetRow(
              name: name,
              icon: icon.name,
              end: texts.ofAmount(money(saved), money(target)),
              bar: goalPart(saved, target),
            ),
        ],
      ),
      WidgetKind.occasion => WidgetCard(
        title: texts.occasionDiwali,
        icon: AppIcon.fireworks.name,
        big: texts.daysShort(35),
        hasUnit: true,
        line: texts.occasionSpentOnly(money(10490)),
        bar: 420,
        foot: texts.goalOf(money(25000)),
      ),
      WidgetKind.week => WidgetCard(
        title: name,
        icon: AppIcon.bars.name,
        big: money(3180),
        week: [
          for (final (i, height) in const [
            460, 760, 300, 1000, 630, 0, 0, //
          ].indexed)
            (
              name: weekdayLetter(context, Day(2027, 4, 12).addDays(i)),
              height: height,
              isToday: i == 4,
            ),
        ],
      ),
      WidgetKind.festivals => WidgetCard(
        title: name,
        rows: [
          WidgetRow(
            name: texts.occasionEid,
            icon: AppIcon.fireworks.name,
            detail: date(3, 10),
            end: money(1500),
          ),
          WidgetRow(
            name: texts.occasionTrip,
            icon: AppIcon.plane.name,
            detail: date(3, 26),
            end: texts.widgetPlan,
            isWish: true,
          ),
        ],
      ),
      WidgetKind.whereItWent => WidgetCard(
        title: name,
        rows: [
          for (final (key, amount) in const [
            ('eatingOut', 6240),
            ('groceries', 4480),
            ('transport', 2700),
            ('shopping', 1900),
          ])
            WidgetRow(
              name: categoryName(texts, builtIn: key),
              icon: categoryIcon(builtIn: key).name,
              end: money(amount),
              bar: goalPart(amount, 6240),
            ),
        ],
      ),
      WidgetKind.split => WidgetCard(
        title: 'Ravi',
        icon: AppIcon.split.name,
        big: money(500),
        line: texts.debtToGetBack,
        tap: _tick(texts.widgetGotIt),
      ),
      WidgetKind.loan => WidgetCard(
        title: name,
        icon: AppIcon.bank.name,
        big: money(840000),
        line: texts.loanEmisLeft(62),
        bar: 480,
        foot: texts.widgetLoanNext(shortDate(context, Day(2027, 5, 5))),
      ),
      WidgetKind.slim => WidgetCard(
        title: texts.leftToSpend,
        icon: AppIcon.wallet.name,
        big: money(23410),
      ),
    };
  }

  static WidgetTick _tick(String label) => WidgetTick(
    id: '',
    kind: TickKind.paid,
    about: '',
    amount: 0,
    label: label,
    asks: '',
  );
}
