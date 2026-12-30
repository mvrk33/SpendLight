import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/note_key.dart';
import '../../domain/monthly_income.dart';
import '../../domain/card_due.dart';
import '../../domain/calendar.dart';
import '../../domain/event_link.dart';
import '../../domain/festivals.dart';
import '../../domain/layout_prefs.dart';
import '../../domain/live_spending.dart';
import '../../domain/look.dart';
import '../../domain/reminder_plan.dart';
import '../../domain/suggestions.dart';
import '../../domain/updates.dart';
import '../db/app_database.dart';

/// How a month begins. [begun] is the one that started by itself and was not
/// looked at yet, and [undone] the one that must not do that again.
typedef MonthStarts = ({bool isAuto, String? begun, String? undone});

MonthStarts monthStartsFrom(Object? stored) => switch (stored) {
  final Map<Object?, Object?> all => (
    isAuto: all['auto'] != false,
    begun: all['begun'] is String ? all['begun']! as String : null,
    undone: all['undone'] is String ? all['undone']! as String : null,
  ),
  _ => (isAuto: true, begun: null, undone: null),
};

/// Preferences, kept in the encrypted database with everything else.
class SettingsStore {
  const SettingsStore(this._db);

  /// One word in earlier versions. Still read, never written.
  static const _theme = 'theme';
  static const _look = 'look';
  static const _tabs = 'tabs';
  static const _monthLayout = 'monthLayout';
  static const _quickEntry = 'quickEntry';
  static const _currency = 'currency';
  static const _monthStarts = 'monthStarts';
  static const _hideAmounts = 'hideAmounts';
  static const _setUp = 'setUp';
  static const _checkDeclined = 'checkDeclined';
  static const _entryDraft = 'entryDraft';
  static const _askedDrafts = 'askedDrafts';
  static const _typedBills = 'typedBills';
  static const _setupDraft = 'setupDraft';
  static const _reminders = 'reminders';
  static const _insightTables = 'insightTables';

  /// Left out of backups, because it is about this phone's home screen.
  static const _homeAmounts = 'homeAmounts';

  static const _homeUsual = 'homeUsual';
  static const _addWithoutPin = 'addWithoutPin';

  /// What was ticked off on the home screen lately.
  static const _homeTicks = 'homeTicks';

  /// Left out of backups, because it is about another app on this phone.
  static const _linkSharing = 'linkSharing';
  static const _eventLinks = 'eventLinks';
  static const _eventGoals = 'eventGoals';
  static const _payeeBills = 'payeeBills';
  static const _monthlyIncomes = 'monthlyIncomes';
  static const _monthsBegin = 'monthsBegin';
  static const _cardDues = 'cardDues';
  static const _oldBills = 'oldBills';
  static const _festivalGroups = 'festivalGroups';
  static const _festivalLinks = 'festivalLinks';

  /// Left out of backups, and gone after a restore: nothing is kept in view
  /// that was not started right here.
  static const _live = 'live';
  static const _suggestions = 'suggestions';
  static const _updates = 'updates';

  /// Left out of backups. The day from which the reminder of a missing backup
  /// counts, or [_answered].
  static const _backupReminder = 'backupReminder';
  static const _answered = 'answered';

  /// Left out of backups.
  static const _updateMemory = 'updateMemory';

  final AppDatabase _db;

  Stream<Look> watchLook() => _lookRows().watch().map(_lookFrom).distinct();

  Future<Look> look() async => _lookFrom(await _lookRows().get());

  SimpleSelectStatement<$SettingsTable, Setting> _lookRows() =>
      _db.select(_db.settings)..where((row) => row.key.isIn([_look, _theme]));

  static Look _lookFrom(List<Setting> rows) {
    String? value(String key) =>
        rows.where((row) => row.key == key).firstOrNull?.value;
    return switch ((value(_look), value(_theme))) {
      (final look?, _) => Look.fromStored(_decodeOrNull(look)),
      (null, final theme?) => Look.fromOldTheme(_decodeOrNull(theme)),
      _ => const Look(),
    };
  }

  /// Changes one thing and keeps the rest, also when two changes come quickly
  /// after each other.
  Future<void> changeLook(Look Function(Look look) change) => _db.transaction(
    () async => _write(_look, change(await look()).toStored()),
  );

  Stream<TabLayout> watchTabs() =>
      _watchKindly(_tabs).map(TabLayout.fromStored).distinct();

  Future<void> changeTabs(TabLayout Function(TabLayout tabs) change) =>
      _change(_tabs, (now) => change(TabLayout.fromStored(now)).toStored());

  Stream<MonthLayout> watchMonthLayout() =>
      _watchKindly(_monthLayout).map(MonthLayout.fromStored).distinct();

  Future<void> changeMonthLayout(MonthLayout Function(MonthLayout) change) =>
      _change(
        _monthLayout,
        (now) => change(MonthLayout.fromStored(now)).toStored(),
      );

  Stream<QuickEntry> watchQuickEntry() =>
      _watchKindly(_quickEntry).map(QuickEntry.fromStored).distinct();

  Future<void> changeQuickEntry(QuickEntry Function(QuickEntry) change) =>
      _change(
        _quickEntry,
        (now) => change(QuickEntry.fromStored(now)).toStored(),
      );

  Stream<SuggestionChoices> watchSuggestions() =>
      _watchKindly(_suggestions).map(SuggestionChoices.fromStored);

  /// Asked for directly, for what happens as a page closes.
  Future<SuggestionChoices> suggestions() async =>
      SuggestionChoices.fromStored(await _readKindly(_suggestions));

  Future<void> changeSuggestions(
    Day today,
    SuggestionChoices Function(SuggestionChoices choices) change,
  ) => _change(
    _suggestions,
    (now) => change(SuggestionChoices.fromStored(now)).toStored(today),
  );

  Future<void> _change(String key, Object? Function(Object? now) change) =>
      _db.transaction(() async => _write(key, change(await _readKindly(key))));

  /// For how things look, where damaged text is no reason to stop. What money
  /// is counted by must fail instead, so that a broken backup is refused.
  static Object? _decodeOrNull(String? text) {
    if (text == null) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  Future<Object?> _readKindly(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return _decodeOrNull(row?.value);
  }

  Stream<Object?> _watchKindly(String key) =>
      (_db.select(_db.settings)..where((row) => row.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value)
          // Every change to any setting comes by here.
          .distinct()
          .map(_decodeOrNull);

  /// Null until the user has chosen one.
  Stream<String?> watchCurrency() =>
      _watch(_currency).map((value) => value as String?);

  Future<String?> currency() async => await _read(_currency) as String?;

  Future<void> setCurrency(String code) => _write(_currency, code);

  Stream<MonthCalendar> watchCalendar() =>
      _watch(_monthStarts).map(MonthCalendar.fromStored);

  /// Asked for directly. A provider only loads while a visible page uses it.
  Future<MonthCalendar> calendar() async =>
      MonthCalendar.fromStored(await _read(_monthStarts));

  Future<void> setCalendar(MonthCalendar calendar) =>
      _write(_monthStarts, calendar.toStored());

  Stream<bool> watchHideAmounts() =>
      _watch(_hideAmounts).map((value) => value == true);

  Future<void> setHideAmounts(bool hide) => _write(_hideAmounts, hide);

  /// Null until the user has decided about reminders.
  Stream<ReminderSettings?> watchReminders() => _watch(
    _reminders,
  ).map((value) => value == null ? null : ReminderSettings.fromStored(value));

  Future<void> setReminders(ReminderSettings settings) =>
      _write(_reminders, settings.toStored());

  /// Whether the widget on the home screen may show amounts, which anybody can
  /// see there. Not unless the user said so on this phone.
  Stream<bool> watchHomeAmounts() =>
      _watchKindly(_homeAmounts).map((value) => value == true);

  Future<void> setHomeAmounts(bool show) => _write(_homeAmounts, show);

  /// Whether it may also offer what the user buys often, with its name.
  Stream<bool> watchHomeUsual() =>
      _watchKindly(_homeUsual).map((value) => value == true);

  Future<void> setHomeUsual(bool show) => _write(_homeUsual, show);

  /// Whether expenses can be added there without the PIN of the app lock. Never
  /// unless the user said so on this phone, for the lock that is there now.
  Stream<bool> watchAddWithoutPin() =>
      _watchKindly(_addWithoutPin).map((value) => value == true);

  Future<void> setAddWithoutPin(bool isAllowed) =>
      _write(_addWithoutPin, isAllowed);

  /// What was ticked off on the home screen and is saved by now, the latest
  /// last. See `TickStore`.
  Stream<Object?> watchHomeTicks() => _watchKindly(_homeTicks);

  Future<Object?> homeTicks() => _readKindly(_homeTicks);

  Future<void> setHomeTicks(List<Object?> ticks) => _write(_homeTicks, ticks);

  /// What the live notification is about, or null.
  Stream<LiveChoice?> watchLive() =>
      _watchKindly(_live).map(LiveChoice.fromStored);

  /// Asked for directly, when its page is about to be opened.
  Future<LiveChoice?> live() async =>
      LiveChoice.fromStored(await _readKindly(_live));

  Future<void> setLive(LiveChoice? choice) => _write(_live, choice?.toStored());

  /// Ends the one with this [id], unless another one has begun meanwhile.
  Future<void> endLive(int id) => _db.transaction(() async {
    if ((await live())?.id == id) await setLive(null);
  });

  /// Whether others can read it on the locked phone, and whether it names the
  /// last expenses. What is not given stays.
  Future<void> changeLive({bool? isOnLockScreen, bool? hasDetails}) =>
      _db.transaction(() async {
        final now = await live();
        if (now == null) return;
        await setLive(
          now.changed(isOnLockScreen: isOnLockScreen, hasDetails: hasDetails),
        );
      });

  /// What Event Counter may see, which is another app and needs no PIN. Nothing
  /// unless the user said so on this phone.
  Stream<LinkSharing> watchLinkSharing() =>
      _watchKindly(_linkSharing).map(LinkSharing.fromStored).distinct();

  Future<void> setLinkSharing(LinkSharing sharing) =>
      _write(_linkSharing, sharing.toStored());

  /// Whether the user has ever said what Event Counter may see.
  Future<bool> hasLinkAnswer() async =>
      LinkSharing.isAnswer(await _readKindly(_linkSharing));

  /// Shares nothing, and asks again when it is back.
  Future<void> forgetLinkSharing() => _write(_linkSharing, null);

  /// The occasion that was planned for each event of Event Counter. One that was
  /// deleted stays in here, because it can be restored.
  Stream<Map<String, String>> watchEventLinks() =>
      _watchKindly(_eventLinks).map(eventLinksFrom);

  /// Asked for directly, when one is about to be opened.
  Future<Map<String, String>> eventLinks() async =>
      eventLinksFrom(await _readKindly(_eventLinks));

  /// Makes an occasion with [add] and connects it with the event, both or
  /// neither.
  Future<String> linkEvent(String eventId, Future<String> Function() add) =>
      _db.transaction(() async {
        final id = await add();
        await _write(_eventLinks, {...await eventLinks(), eventId: id});
        return id;
      });

  /// The same for the goal that saves for each event, such as a gift.
  Stream<Map<String, String>> watchEventGoals() =>
      _watchKindly(_eventGoals).map(eventLinksFrom);

  Future<Map<String, String>> eventGoals() async =>
      eventLinksFrom(await _readKindly(_eventGoals));

  Future<String> linkEventGoal(String eventId, Future<String> Function() add) =>
      _db.transaction(() async {
        final id = await add();
        await _write(_eventGoals, {...await eventGoals(), eventId: id});
        return id;
      });

  /// The bill, by its series, that a payment to somebody is for. The key is that
  /// of the name, see `noteKey`.
  Future<Map<String, String>> payeeBills() async =>
      eventLinksFrom(await _readKindly(_payeeBills));

  /// With null it is forgotten again.
  Future<void> linkPayee(String key, String? seriesId) =>
      _db.transaction(() async {
        final all = {...await payeeBills()}..remove(key);
        await _write(_payeeBills, {...all, key: ?seriesId});
      });

  /// Money besides the salary that is added whenever a month starts.
  Stream<List<MonthlyIncome>> watchMonthlyIncomes() =>
      _watchKindly(_monthlyIncomes).map(MonthlyIncome.listFrom);

  Future<List<MonthlyIncome>> monthlyIncomes() async =>
      MonthlyIncome.listFrom(await _readKindly(_monthlyIncomes));

  /// In place of the one with the same name, and of the one that was called
  /// [before]. With null that one only goes.
  Future<void> setMonthlyIncome(MonthlyIncome? income, {String? before}) =>
      _db.transaction(() async {
        final gone = {
          if (before != null) noteKey(before),
          if (income != null) income.key,
        };
        await _write(_monthlyIncomes, [
          for (final one in await monthlyIncomes())
            if (!gone.contains(one.key)) one.toStored(),
          ?income?.toStored(),
        ]);
      });

  Stream<MonthStarts> watchMonthStarts() =>
      _watchKindly(_monthsBegin).map(monthStartsFrom);

  Future<MonthStarts> monthStarts() async =>
      monthStartsFrom(await _readKindly(_monthsBegin));

  Future<void> changeMonthStarts(MonthStarts Function(MonthStarts) change) =>
      _change(_monthsBegin, (now) {
        final next = change(monthStartsFrom(now));
        return {
          'auto': next.isAuto,
          'begun': next.begun,
          'undone': next.undone,
        };
      });

  /// What was entered for the cards, by the ID of the bill.
  Stream<Map<String, CardDue>> watchCardDues() =>
      _watchKindly(_cardDues).map(CardDue.allFrom);

  Future<Map<String, CardDue>> cardDues() async =>
      CardDue.allFrom(await _readKindly(_cardDues));

  Future<void> setCardDue(String billId, CardDue due) =>
      _change(_cardDues, (now) {
        final all = {...CardDue.allFrom(now)}..remove(billId);
        // The last two years of a few cards are more than anybody looks at.
        final kept = all.entries.skip(all.length > 99 ? all.length - 99 : 0);
        return {
          for (final MapEntry(:key, :value) in kept) key: value.toStored(),
          billId: due.toStored(),
        };
      });

  /// The month whose open bills were dealt with, or left as they are.
  Stream<String?> watchOldBillsSeen() =>
      _watchKindly(_oldBills).map((value) => value is String ? value : null);

  Future<void> setOldBillsSeen(String? monthId) => _write(_oldBills, monthId);

  /// Whose festivals are listed. Null until the user has chosen.
  Stream<Set<FestivalGroup>?> watchFestivalGroups() =>
      _watchKindly(_festivalGroups).map(festivalGroupsFrom);

  Future<void> setFestivalGroups(Set<FestivalGroup> groups) =>
      _write(_festivalGroups, [
        for (final group in FestivalGroup.values)
          if (groups.contains(group)) group.name,
      ]);

  /// Which festival an occasion was planned as, by the ID of the occasion. It
  /// counts also when the occasion gets another name.
  Stream<Map<String, String>> watchFestivalLinks() =>
      _watchKindly(_festivalLinks).map(eventLinksFrom);

  /// Asked for directly, when the next one is about to be planned.
  Future<Map<String, String>> festivalLinks() async =>
      eventLinksFrom(await _readKindly(_festivalLinks));

  /// Remembers that the occasion [add] makes is this festival, both or neither.
  Future<String> linkFestival(String festival, Future<String> Function() add) =>
      _db.transaction(() async {
        final id = await add();
        await _change(
          _festivalLinks,
          (now) => {...eventLinksFrom(now), id: festival},
        );
        return id;
      });

  /// Whether Insights shows tables instead of charts.
  Stream<bool> watchInsightTables() =>
      _watch(_insightTables).map((value) => value == true);

  Future<void> setInsightTables(bool tables) => _write(_insightTables, tables);

  /// Whether the app may look for updates. Null until the user has answered, and
  /// nothing may be asked of the internet before that was a yes.
  Stream<bool?> watchUpdates() => _watchKindly(_updates).map(_yesOrNo);

  /// Asked for directly, right before a look.
  Future<bool?> updates() async => _yesOrNo(await _readKindly(_updates));

  Future<void> setUpdates(bool isOn) => _write(_updates, isOn);

  static bool? _yesOrNo(Object? value) => value is bool ? value : null;

  Stream<UpdateMemory> watchUpdateMemory() =>
      _watchKindly(_updateMemory).map(UpdateMemory.fromStored);

  Future<UpdateMemory> updateMemory() async =>
      UpdateMemory.fromStored(await _readKindly(_updateMemory));

  Future<void> changeUpdateMemory(
    UpdateMemory Function(UpdateMemory memory) change,
  ) => _change(
    _updateMemory,
    (now) => change(UpdateMemory.fromStored(now)).toStored(),
  );

  Future<bool> isSetUp() async => await _read(_setUp) == true;

  Future<void> markSetUp() => _db.transaction(() async {
    await _write(_setUp, true);
    await _forgetSetupDraft();
  });

  /// What was typed for the first questions when the app went away. Null clears
  /// it. Once they are done, or a backup was restored, nothing is kept any more.
  Future<void> setSetupDraft(Map<String, Object?>? draft) =>
      _db.transaction(() async {
        if (draft == null) {
          await _forgetSetupDraft();
        } else if (!await isSetUp()) {
          await _write(_setupDraft, draft);
        }
      });

  /// Not forgotten by reading it, because it is written anew or cleared each
  /// time the app goes away.
  Future<Object?> setupDraft() => _readKindly(_setupDraft);

  Future<void> _forgetSetupDraft() => (_db.delete(
    _db.settings,
  )..where((row) => row.key.equals(_setupDraft))).go();

  /// An expense that was being typed when the app went away. Null clears it.
  Future<void> setEntryDraft(Map<String, Object?>? draft) =>
      _write(_entryDraft, draft);

  /// Reads the draft and forgets it, so it is offered only once.
  Future<Map<String, Object?>?> takeEntryDraft() async {
    final draft = await _read(_entryDraft);
    if (draft == null) return null;
    await setEntryDraft(null);
    return draft as Map<String, Object?>;
  }

  /// The same for an expense that Event Counter asked for as [name], apart from
  /// the ordinary one, which can wait below it.
  Future<void> setAskedDraft(String name, Map<String, Object?>? draft) =>
      _change(
        _askedDrafts,
        (now) => {..._drafts(now)..remove(name), name: ?draft},
      );

  /// Reads that draft and forgets it. Null when there is none of this [name].
  Future<Map<String, Object?>?> takeAskedDraft(String name) =>
      _db.transaction(() async {
        final draft = _drafts(await _readKindly(_askedDrafts))[name];
        if (draft is! Map<String, Object?>) return null;
        await setAskedDraft(name, null);
        return draft;
      });

  static Map<String, Object?> _drafts(Object? stored) =>
      stored is Map<String, Object?> ? {...stored} : {};

  /// Bills that were typed for a month being set up when the app went away. Null
  /// clears them.
  Future<void> setTypedBills(Map<String, Object?>? draft) =>
      _write(_typedBills, draft);

  /// Reads them and forgets them, if they are for [month].
  Future<List<Map<String, Object?>>> takeTypedBills(String month) async {
    final draft = await _read(_typedBills);
    if (draft is! Map<String, Object?> || draft['month'] != month) {
      return const [];
    }
    await setTypedBills(null);
    return (draft['bills']! as List).cast<Map<String, Object?>>();
  }

  /// The day the offer to check the balance was last turned down.
  Stream<Day?> watchCheckDeclined() =>
      _watch(_checkDeclined)
          .map((value) => value is String ? Day.tryParse(value) : null);

  Future<void> declineCheck(Day day) => _write(_checkDeclined, '$day');

  /// The day from which the one reminder of a missing backup counts. Null before
  /// that, and for good once it was answered.
  Stream<Day?> watchBackupReminder() =>
      _watch(_backupReminder)
          .map((value) => value is String ? Day.tryParse(value) : null);

  /// Does nothing when it counts already, or was answered.
  Future<void> beginBackupReminder(Day day) => _db.transaction(() async {
    if (await _read(_backupReminder) == null) {
      await _write(_backupReminder, '$day');
    }
  });

  Future<void> endBackupReminder() => _write(_backupReminder, _answered);

  Future<Object?> _read(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((row) => row.key.equals(key))).getSingleOrNull();
    return row == null ? null : jsonDecode(row.value);
  }

  Stream<Object?> _watch(String key) =>
      (_db.select(_db.settings)..where((row) => row.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.value)
          .distinct()
          .map((value) => value == null ? null : jsonDecode(value));

  Future<void> _write(String key, Object? value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: jsonEncode(value)),
      );
}
