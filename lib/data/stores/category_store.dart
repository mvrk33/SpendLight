import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;

class CategoryStore {
  const CategoryStore(this._db);

  final AppDatabase _db;

  /// In the chosen order, including archived ones.
  Stream<List<CategoryRow>> watchAll() => _all().watch();

  SimpleSelectStatement<$CategoriesTable, CategoryRow> _all() =>
      _db.select(_db.categories)
        ..where((c) => c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]);

  /// The ones on offer, in the chosen order.
  Future<List<CategoryRow>> offered() =>
      (_db.select(_db.categories)
            ..where((c) => c.deletedAt.isNull() & c.archivedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .get();

  /// In the chosen order, including archived ones.
  Future<List<CategoryRow>> all() => _all().get();

  Future<String> add({
    required String name,
    required Bucket bucket,
    required String icon,
  }) => _db.transaction(() async {
    final last = _db.categories.sortOrder.max();
    final row = await (_db.selectOnly(
      _db.categories,
    )..addColumns([last])).getSingle();
    final id = const Uuid().v4();
    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            name: Value(name),
            icon: Value(icon),
            bucket: bucket,
            sortOrder: (row.read(last) ?? 0) + 1,
          ),
        );
    return id;
  });

  /// A null [name] keeps the translated name of a built-in category.
  Future<void> update(
    String id, {
    required String? name,
    required Bucket bucket,
    required String? icon,
  }) => _write(
    id,
    CategoriesCompanion(
      name: Value(name),
      bucket: Value(bucket),
      icon: Value(icon),
    ),
  );

  /// Archived categories are no longer offered, but keep their past entries.
  Future<void> setArchived(String id, {required bool isArchived}) => _write(
    id,
    CategoriesCompanion(archivedAt: Value(isArchived ? nowMillis() : null)),
  );

  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    for (final (index, id) in ids.indexed) {
      await _write(id, CategoriesCompanion(sortOrder: Value(index)));
    }
  });

  /// How many expenses, fixed, planned for an occasion or neither, use it. A bill
  /// that comes again later is one more.
  Future<int> uses(String id) async {
    final row = await _db
        .customSelect(
          'SELECT (SELECT count(*) FROM entries '
          'WHERE category_id = ?1 AND deleted_at IS NULL) + '
          '(SELECT count(*) FROM fixed_items '
          'WHERE category_id = ?1 AND occurrence > 0 '
          'AND deleted_at IS NULL) + '
          '(SELECT count(DISTINCT series_id) FROM fixed_items '
          'WHERE category_id = ?1 AND occurrence = 0 '
          'AND deleted_at IS NULL) + '
          '(SELECT count(*) FROM occasion_items i '
          'JOIN occasions o ON o.id = i.occasion_id WHERE i.category_id = ?1 '
          'AND i.deleted_at IS NULL AND o.deleted_at IS NULL) AS uses',
          variables: [Variable(id)],
        )
        .getSingle();
    return row.read<int>('uses');
  }

  /// Everything that used it moves to [moveTo], so nothing loses its category.
  Future<void> delete(String id, {required String moveTo}) =>
      _db.transaction(() async {
        final now = Value(nowMillis());
        // Removed rows move too, because Undo can bring them back.
        await (_db.update(_db.entries)..where((e) => e.categoryId.equals(id)))
            .write(EntriesCompanion(categoryId: Value(moveTo), updatedAt: now));
        await (_db.update(
          _db.fixedItems,
        )..where((i) => i.categoryId.equals(id))).write(
          FixedItemsCompanion(categoryId: Value(moveTo), updatedAt: now),
        );
        await (_db.update(
          _db.occasionItems,
        )..where((i) => i.categoryId.equals(id))).write(
          OccasionItemsCompanion(categoryId: Value(moveTo), updatedAt: now),
        );
        await _write(id, CategoriesCompanion(deletedAt: now));
      });

  Future<void> _write(String id, CategoriesCompanion change) =>
      (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );
}
