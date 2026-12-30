import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../../domain/quick_entry.dart';
import '../db/app_database.dart';
import 'debt_store.dart';
import 'ledger_store.dart';
import 'settings_store.dart';

/// Something that was ticked off on the home screen and is saved now.
typedef SavedTick = ({HomeTick tick, String name});

/// Saves what was ticked off on a widget, each of them once, the same way as the
/// pages of the app do.
///
/// A bill has no place for the ID of a tap, so the latest ones are remembered in
/// the settings, in the same transaction. One that comes again, because the
/// phone stopped the app before it could say that it was done, is known there.
class TickStore {
  const TickStore(this._db);

  final AppDatabase _db;

  /// More than can ever wait at once.
  static const _remembered = 100;

  SettingsStore get _settings => SettingsStore(_db);

  static List<HomeTick> _read(Object? stored) => [
    if (stored is List)
      for (final one in stored) ?HomeTick.fromJson(one),
  ];

  /// The ID of the latest one, or an empty text. It is part of the ID of every
  /// new tick, or one that was undone could never be made again.
  Stream<String> watchLast() => _settings.watchHomeTicks().map(
    (stored) => _read(stored).lastOrNull?.id ?? '',
  );

  /// Whether the one with this [id] is among the latest.
  Future<bool> knows(String id) async =>
      _read(await _settings.homeTicks()).any((one) => one.id == id);

  /// Forgets a payment that was taken back, so that the same receipt can tick the
  /// bill off again. True while it still counts.
  Future<bool> stillCounts(String id) => _db.transaction(() async {
    final all = _read(await _settings.homeTicks());
    final tick = all.where((one) => one.id == id).firstOrNull;
    if (tick == null) return false;
    final bill = await LedgerStore(_db).fixedItem(tick.about);
    if (bill?.status == FixedStatus.paid && bill!.paidAt == tick.at) {
      return true;
    }
    await _settings.setHomeTicks([
      for (final one in all)
        if (one.id != id) one.toJson(),
    ]);
    return false;
  });

  /// With [isExact] the amount is what was really paid, as on a receipt.
  ///
  /// Null when there was nothing to do: it is saved already, or was ticked off
  /// in the app meanwhile, or what it is about is gone.
  Future<SavedTick?> save(HomeTick tick, {bool isExact = false}) =>
      _db.transaction(() async {
        final before = _read(await _settings.homeTicks());
        if (before.any((one) => one.id == tick.id)) return null;
        final name = await switch (tick.kind) {
          TickKind.paid => _pay(tick, isExact ? tick.amount : null),
          TickKind.gotBack || TickKind.paidBack => _settle(tick),
        };
        final all = [...before, tick];
        await _settings.setHomeTicks([
          for (final one in all.skip(
            all.length > _remembered ? all.length - _remembered : 0,
          ))
            one.toJson(),
        ]);
        return name == null ? null : (tick: tick, name: name);
      });

  /// Where the pages of the app would ask on which side of a balance check it
  /// was, the widget opens them instead, see `WidgetTick.isInApp`.
  Future<String?> _pay(HomeTick tick, int? actual) async {
    final ledger = LedgerStore(_db);
    final bill = await ledger.fixedItem(tick.about);
    if (bill == null || bill.status != FixedStatus.open) return null;
    await ledger.markPaid(bill.id, actual: actual, paidAt: tick.at);
    return bill.name;
  }

  /// What was open when it was tapped, and never more than what still is: the
  /// rest may have been entered in the app since.
  Future<String?> _settle(HomeTick tick) async {
    final store = DebtStore(_db);
    // After a restore the settings may no longer know it.
    if (await store.knows(tick.id)) return null;
    final person = await store.one(tick.about);
    final rest = person == null ? null : settling(person.balance);
    final kind = tick.kind == TickKind.gotBack
        ? DebtMoveKind.gotBack
        : DebtMoveKind.paidBack;
    if (rest == null || rest.kind != kind) return null;
    await store.add(
      id: tick.id,
      name: person!.person.name,
      personId: tick.about,
      kind: kind,
      amount: tick.amount < rest.amount ? tick.amount : rest.amount,
      day: tick.day,
      calendar: await _settings.calendar(),
      recordedAt: tick.at,
    );
    return person.person.name;
  }

  /// Takes one back, unless something else has happened to it since. False when
  /// [id] is not that of a tick.
  Future<bool> undo(String id) => _db.transaction(() async {
    final tick = _read(await _settings.homeTicks())
        .where((one) => one.id == id)
        .firstOrNull;
    if (tick == null) return false;
    if (tick.kind == TickKind.paid) {
      final ledger = LedgerStore(_db);
      final bill = await ledger.fixedItem(tick.about);
      if (bill?.status == FixedStatus.paid && bill!.paidAt == tick.at) {
        await ledger.markOpen(bill.id);
      }
    } else {
      final store = DebtStore(_db);
      if (await store.move(id) != null) await store.remove(id);
    }
    return true;
  });
}
