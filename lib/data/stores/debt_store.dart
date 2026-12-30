import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;
import 'ledger_store.dart';

/// Somebody with what is open between them and the user.
final class PersonView {
  const PersonView({
    required this.person,
    required this.balance,
    required this.lastDay,
    required this.version,
  });

  final PersonRow person;

  /// Above zero when they owe the user. See [balanceOf].
  final int balance;

  /// When something last happened.
  final Day lastDay;

  /// Another one with everything that is added, changed or removed.
  final String version;
}

/// One line on the page of a person.
final class PersonMove {
  const PersonMove({required this.row, required this.expense});

  final DebtMoveRow row;

  /// The user's own share, when this came from a bill that was split.
  final EntryRow? expense;

  /// What it was for.
  String get note => expense?.note ?? row.note;

  DebtMove get move => DebtMove(
    kind: row.kind,
    amount: row.amount,
    day: row.day,
    recordedAt: row.createdAt,
  );
}

/// Everything that happened with one person.
final class PersonData {
  PersonData({required this.person, required this.moves});

  final PersonRow person;

  /// Newest first.
  final List<PersonMove> moves;

  late final int balance = balanceOf([for (final move in moves) move.move]);

  String? get reason => reasonFor(balance, [
    for (final move in moves) (move: move.move, note: move.note),
  ]);
}

/// Somebody else has that name already.
final class NameTakenException implements Exception {
  const NameTakenException();
}

/// Something is still open with somebody who is to be removed.
final class NotSettledException implements Exception {
  const NotSettledException();
}

/// Money lent to people and borrowed from them. A person is there as long as
/// something with them is. Whoever was removed comes back as soon as anything
/// is open with them again, so that no debt is ever out of sight.
class DebtStore {
  const DebtStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  /// Lent and paid back count up, the others down. See [DebtMove.charge].
  static const _charge =
      "CASE WHEN m.kind IN ('lent', 'paidBack') THEN m.amount "
      'ELSE -m.amount END';

  /// Everybody, who had something latest first.
  Stream<List<PersonView>> watch() =>
      reloading(_db, [_db.people, _db.debtMoves], all);

  Future<List<PersonView>> all() => _db
      .customSelect(
        'SELECT p.*, sum($_charge) AS balance, max(m.day) AS last_day, '
        "(SELECT count(*) || '-' || max(a.updated_at) FROM debt_moves a "
        'WHERE a.person_id = p.id) AS version '
        'FROM people p JOIN debt_moves m '
        'ON m.person_id = p.id AND m.deleted_at IS NULL '
        'WHERE p.deleted_at IS NULL GROUP BY p.id '
        'ORDER BY last_day DESC, max(m.created_at) DESC, p.rowid DESC',
      )
      .asyncMap(
        (row) async => PersonView(
          person: await _db.people.mapFromRow(row),
          balance: row.read<int>('balance'),
          lastDay: Day.parse(row.read<String>('last_day')),
          version: row.read<String>('version'),
        ),
      )
      .get();

  /// Null once the person is gone.
  Stream<PersonData?> watchPerson(String id) =>
      reloading(_db, [_db.people, _db.debtMoves, _db.entries], () => one(id));

  Future<PersonData?> one(String id) => _db.transaction(() async {
    final person = await (_db.select(
      _db.people,
    )..where((p) => p.id.equals(id) & p.deletedAt.isNull())).getSingleOrNull();
    if (person == null) return null;
    final rows =
        await (_db.select(_db.debtMoves).join([
                leftOuterJoin(
                  _db.entries,
                  _db.entries.id.equalsExp(_db.debtMoves.entryId) &
                      _db.entries.deletedAt.isNull(),
                ),
              ])
              ..where(
                _db.debtMoves.personId.equals(id) &
                    _db.debtMoves.deletedAt.isNull(),
              )
              ..orderBy([
                OrderingTerm.desc(_db.debtMoves.day),
                OrderingTerm.desc(_db.debtMoves.createdAt),
                OrderingTerm.desc(_db.debtMoves.rowId),
              ]))
            .get();
    return PersonData(
      person: person,
      moves: [
        for (final row in rows)
          PersonMove(
            row: row.readTable(_db.debtMoves),
            expense: row.readTableOrNull(_db.entries),
          ),
      ],
    );
  });

  Future<DebtMoveRow?> move(String id) => (_db.select(
    _db.debtMoves,
  )..where((m) => m.id.equals(id) & m.deletedAt.isNull())).getSingleOrNull();

  /// Whether there ever was one with this [id], also one that was removed.
  Future<bool> knows(String id) async =>
      await (_db.select(
        _db.debtMoves,
      )..where((m) => m.id.equals(id))).getSingleOrNull() !=
      null;

  Future<PersonRow?> person(String id) =>
      (_db.select(_db.people)..where((p) => p.id.equals(id))).getSingleOrNull();

  // One at a time

  /// Without [countsInMonth] it only says what is owed, and what is left of the
  /// month stays the same. [recordedAt] is now unless it is known to have been
  /// earlier. [personId] says who it is when that is known. By [name] alone it
  /// could be somebody else, because a file can bring in two with the same one.
  /// With an [id] it can only be there once.
  Future<String> add({
    String? id,
    required String name,
    String? personId,
    required DebtMoveKind kind,
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    String note = '',
    bool countsInMonth = true,
    int? recordedAt,
  }) => _db.transaction(() async {
    final period = calendar.containing(day);
    await LedgerStore(_db).ensureMonth(period);
    final moveId = id ?? _uuid.v4();
    final now = nowMillis();
    final who = personId ?? await _personNamed(name, at: now);
    await _revive(who, at: now);
    await _db
        .into(_db.debtMoves)
        .insert(
          DebtMovesCompanion.insert(
            id: moveId,
            personId: who,
            monthId: period.id,
            kind: kind,
            amount: amount,
            day: day,
            note: Value(note),
            countsInMonth: Value(countsInMonth),
            createdAt: Value(recordedAt ?? now),
            // How [remove] knows who came back with it.
            updatedAt: Value(now),
          ),
        );
    await _tidy({who});
    return moveId;
  });

  /// The share of a split bill is changed with its expense, never here.
  Future<void> update(
    String id, {
    required DebtMoveKind kind,
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    required String note,
    required bool countsInMonth,
  }) => _db.transaction(() async {
    final row = await move(id);
    if (row == null || row.entryId != null) throw StateError('No such move');
    final period = calendar.containing(day);
    await LedgerStore(_db).ensureMonth(period);
    await _write(
      id,
      DebtMovesCompanion(
        monthId: Value(period.id),
        kind: Value(kind),
        amount: Value(amount),
        day: Value(day),
        note: Value(note),
        countsInMonth: Value(countsInMonth),
      ),
    );
    await _tidy({row.personId});
  });

  /// Somebody who came back into the list with it leaves again, unless anything
  /// else has happened since.
  Future<void> remove(String id) => _db.transaction(() async {
    final row = await move(id);
    if (row == null) return;
    if (row.entryId != null) throw StateError('It belongs to an expense');
    await _write(id, DebtMovesCompanion(deletedAt: Value(nowMillis())));
    await _tidy({row.personId});
    await _leaveIfLast(row);
  });

  /// After [row] was removed. Nothing may have happened since it was saved.
  Future<void> _leaveIfLast(DebtMoveRow row) async {
    final data = await one(row.personId);
    if (data != null &&
        data.moves.every((move) => move.row.updatedAt < row.updatedAt)) {
      await _leaveAgain(row.personId, since: row.updatedAt);
    }
  }

  /// Takes somebody out of the list who was brought back into it at [since], if
  /// nothing is open.
  Future<void> _leaveAgain(String personId, {required int since}) async {
    final data = await one(personId);
    if (data == null ||
        data.balance != 0 ||
        data.person.updatedAt != since ||
        // Then it is somebody new.
        data.person.createdAt == since) {
      return;
    }
    await _writePerson(
      personId,
      PeopleCompanion(deletedAt: Value(nowMillis())),
    );
  }

  Future<void> restore(String id) => _db.transaction(() async {
    await _write(id, const DebtMovesCompanion(deletedAt: Value(null)));
    final row = await move(id);
    await _revive(row!.personId);
  });

  /// Gets or pays back everything that is open. Null when nothing is.
  Future<String?> settle(
    String personId, {
    required Day day,
    required MonthCalendar calendar,
    int? recordedAt,
  }) => _db.transaction(() async {
    // Worked out here, because the page may be a moment old.
    final data = await one(personId);
    final rest = data == null ? null : settling(data.balance);
    if (rest == null) return null;
    return add(
      name: data!.person.name,
      personId: personId,
      kind: rest.kind,
      amount: rest.amount,
      day: day,
      calendar: calendar,
      recordedAt: recordedAt,
    );
  });

  // People

  /// Also refuses the name of somebody who was taken out of the list but still
  /// has a past, and could come back with it.
  Future<void> rename(String id, String name) => _db.transaction(() async {
    for (final other in await _named(name)) {
      if (other.id == id) continue;
      if (other.deletedAt == null || await _hasMoves(other.id)) {
        throw const NameTakenException();
      }
    }
    await _writePerson(id, PeopleCompanion(name: Value(tidyName(name))));
  });

  Future<bool> _hasMoves(String personId) async =>
      await (_db.select(_db.debtMoves)
            ..where((m) => m.personId.equals(personId) & m.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// Takes somebody out of the list. What happened stays, because it is a part
  /// of its months.
  Future<void> removePerson(String id) => _db.transaction(() async {
    if ((await one(id))?.balance != 0) throw const NotSettledException();
    await _writePerson(id, PeopleCompanion(deletedAt: Value(nowMillis())));
  });

  Future<void> restorePerson(String id) => _revive(id);

  /// Everybody with that name, those who were removed last.
  Future<List<PersonRow>> _named(String name) async {
    final key = nameKey(name);
    // In Dart, because SQLite ignores upper and lower case for A to Z only.
    final found = [
      for (final person in await (_db.select(
        _db.people,
      )..orderBy([(p) => OrderingTerm.asc(p.rowId)])).get())
        if (nameKey(person.name) == key) person,
    ];
    return [
      ...found.where((p) => p.deletedAt == null),
      ...found.where((p) => p.deletedAt != null),
    ];
  }

  /// The person with that name, who is made or brought back when needed.
  Future<String> _personNamed(String name, {int? at}) async {
    if (await _named(name) case [final person, ...]) {
      await _revive(person.id, at: at);
      return person.id;
    }
    final id = _uuid.v4();
    await _db
        .into(_db.people)
        .insert(PeopleCompanion.insert(id: id, name: tidyName(name)));
    return id;
  }

  Future<void> _revive(String id, {int? at}) async {
    final row = await person(id);
    if (row?.deletedAt != null) {
      await _writePerson(
        id,
        const PeopleCompanion(deletedAt: Value(null)),
        at: at,
      );
    }
  }

  /// The same as after every change, for everybody.
  Future<void> tidyAll() => _db.transaction(() async {
    await _tidy({
      for (final person in await _db.select(_db.people).get()) person.id,
    });
  });

  /// Forgets who has nothing in the list any more, and brings back who has
  /// something open again.
  Future<void> _tidy(Set<String> personIds, {int? at}) async {
    for (final id in personIds) {
      final row = await _db
          .customSelect(
            'SELECT count(*) AS n, coalesce(sum($_charge), 0) AS balance '
            'FROM debt_moves m WHERE m.person_id = ?1 '
            'AND m.deleted_at IS NULL',
            variables: [Variable(id)],
          )
          .getSingle();
      if (row.read<int>('n') == 0) {
        final now = Value(nowMillis());
        await (_db.update(_db.people)
              ..where((p) => p.id.equals(id) & p.deletedAt.isNull()))
            .write(PeopleCompanion(deletedAt: now, updatedAt: now));
      } else if (row.read<int>('balance') != 0) {
        await _revive(id, at: at);
      }
    }
  }

  // The shares of a split bill. [LedgerStore] calls these in the transaction
  // that changes the expense they belong to.

  Future<List<DebtMoveRow>> _sharesOf(String entryId) =>
      (_db.select(_db.debtMoves)
            ..where((m) => m.entryId.equals(entryId) & m.deletedAt.isNull())
            ..orderBy([(m) => OrderingTerm.asc(m.rowId)]))
          .get();

  Future<bool> isSplit(String entryId) async =>
      (await _sharesOf(entryId)).isNotEmpty;

  /// What others owe, or are owed, for an expense. Empty when it is not split.
  Future<List<OwedPart>> sharesOf(String entryId) => _db.transaction(
    () async => [
      for (final row in await _sharesOf(entryId))
        (
          name: (await person(row.personId))!.name,
          kind: row.kind,
          amount: row.amount,
        ),
    ],
  );

  /// Makes the shares of [expense] what [owed] says. Null keeps them, and only
  /// moves them to the day of the expense.
  ///
  /// They are recorded at the moment of the expense, so that all of the bill is
  /// on the same side of a balance check.
  Future<void> saveShares(EntryRow expense, List<OwedPart>? owed) async {
    final before = await _sharesOf(expense.id);
    final where = DebtMovesCompanion(
      monthId: Value(expense.monthId),
      day: Value(expense.day),
    );
    if (owed == null) {
      for (final row in before) {
        await _write(row.id, where);
      }
      return;
    }
    final rest = [
      for (final row in before)
        (row: row, key: nameKey((await person(row.personId))!.name)),
    ];
    final touched = {for (final row in before) row.personId};
    // How [removeShares] knows who came back with it.
    final now = nowMillis();
    for (final part in owed) {
      final same = rest.indexWhere((r) => r.key == nameKey(part.name));
      if (same >= 0) {
        final row = rest.removeAt(same).row;
        await _write(
          row.id,
          where.copyWith(kind: Value(part.kind), amount: Value(part.amount)),
        );
        continue;
      }
      final personId = await _personNamed(part.name, at: now);
      touched.add(personId);
      await _db
          .into(_db.debtMoves)
          .insert(
            DebtMovesCompanion.insert(
              id: _uuid.v4(),
              personId: personId,
              monthId: expense.monthId,
              kind: part.kind,
              amount: part.amount,
              day: expense.day,
              entryId: Value(expense.id),
              batchId: Value(expense.id),
              createdAt: Value(expense.createdAt),
              updatedAt: Value(now),
            ),
          );
    }
    for (final (:row, key: _) in rest) {
      await _write(row.id, DebtMovesCompanion(deletedAt: Value(nowMillis())));
    }
    await _tidy(touched);
  }

  /// [at] is when the expense was removed too, which is how [restoreShares]
  /// finds them again. Somebody who came back into the list with it leaves again,
  /// as in [remove].
  Future<void> removeShares(String entryId, {required int at}) async {
    final rows = await _sharesOf(entryId);
    for (final row in rows) {
      await _write(row.id, DebtMovesCompanion(deletedAt: Value(at)));
    }
    await _tidy({for (final row in rows) row.personId}, at: at);
    for (final row in rows) {
      await _leaveIfLast(row);
    }
  }

  /// Somebody who was only brought back because the expense went, at [removedAt],
  /// is out of the list again once nothing is open.
  Future<void> restoreShares(String entryId, {required int removedAt}) async {
    final rows =
        await (_db.select(_db.debtMoves)..where(
              (m) => m.entryId.equals(entryId) & m.deletedAt.equals(removedAt),
            ))
            .get();
    for (final row in rows) {
      await _write(row.id, const DebtMovesCompanion(deletedAt: Value(null)));
      await _revive(row.personId);
      await _leaveAgain(row.personId, since: removedAt);
    }
  }

  Future<void> _write(String id, DebtMovesCompanion change) =>
      (_db.update(_db.debtMoves)..where((m) => m.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );

  Future<void> _writePerson(String id, PeopleCompanion change, {int? at}) =>
      (_db.update(_db.people)..where((p) => p.id.equals(id))).write(
        change.copyWith(updatedAt: Value(at ?? nowMillis())),
      );
}
