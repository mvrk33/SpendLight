import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/family.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;

/// The people in the family, whom money is spent for.
class MemberStore {
  const MemberStore(this._db);

  final AppDatabase _db;

  /// So many have a colour of their own.
  static const colours = 8;

  SimpleSelectStatement<$MembersTable, MemberRow> _all() =>
      _db.select(_db.members)
        ..where((m) => m.deletedAt.isNull())
        ..orderBy([(m) => OrderingTerm.asc(m.sortOrder)]);

  Stream<List<MemberRow>> watchAll() => _all().watch();

  Future<List<MemberRow>> all() => _all().get();

  Future<String> add(String name) => _db.transaction(() async {
    final all = await _db.select(_db.members).get();
    final used = {
      for (final one in all)
        if (one.deletedAt == null) one.colour,
    };
    final id = const Uuid().v4();
    await _db
        .into(_db.members)
        .insert(
          MembersCompanion.insert(
            id: id,
            name: name.trim(),
            // The first colour that nobody has.
            colour: [
              for (var i = 0; i < colours; i++)
                if (!used.contains(i)) i,
              all.length % colours,
            ].first,
            sortOrder:
                all.fold(
                  0,
                  (last, m) => m.sortOrder > last ? m.sortOrder : last,
                ) +
                1,
          ),
        );
    await _nameBills(id);
    return id;
  });

  /// Bills there were before, such as "Papa insurance", are for Papa. The app is
  /// set up with its bills first.
  Future<void> _nameBills(String id) async {
    final family = [
      for (final one in await all()) (id: one.id, name: one.name),
    ];
    final bills =
        await (_db.select(_db.fixedItems).join([
              innerJoin(
                _db.fixedSeries,
                _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
              ),
            ])..where(
              _db.fixedItems.deletedAt.isNull() &
                  _db.fixedSeries.memberId.isNull(),
            ))
            .map((row) => row.readTable(_db.fixedItems))
            .get();
    final theirs = {
      for (final bill in bills)
        if (memberNamed(bill.name, family) == id) bill.seriesId,
    };
    await (_db.update(_db.fixedSeries)..where((s) => s.id.isIn(theirs))).write(
      FixedSeriesCompanion(memberId: Value(id), updatedAt: Value(nowMillis())),
    );
  }

  Future<void> rename(String id, String name) =>
      _write(id, MembersCompanion(name: Value(name.trim())));

  /// What was for them is then for everyone. It is still known, so that they can
  /// be brought back.
  Future<void> remove(String id) =>
      _write(id, MembersCompanion(deletedAt: Value(nowMillis())));

  Future<void> restore(String id) =>
      _write(id, const MembersCompanion(deletedAt: Value(null)));

  Future<void> _write(String id, MembersCompanion change) =>
      (_db.update(_db.members)..where((m) => m.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );
}
