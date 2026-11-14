import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/srd_reference_entry.dart';
import '../domain/srd_reference_repository.dart';

class SrdReferenceRepositoryDrift implements SrdReferenceRepository {
  SrdReferenceRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<SrdReferenceEntry>> watchByCategory(
    String category,
    String locale,
  ) {
    final query = _db.select(_db.srdReferenceEntries)
      ..where((t) => t.category.equals(category))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map((rows) {
      final matching = rows.where((r) => r.locale == locale).toList();
      final chosen = matching.isNotEmpty
          ? matching
          : rows.where((r) => r.locale == 'en').toList();
      return chosen.map(_toDomain).toList();
    });
  }

  @override
  Stream<List<SrdReferenceEntry>> watchSearch(String query, String locale) {
    final pattern = '%$query%';
    final q = _db.select(_db.srdReferenceEntries)
      ..where((t) => t.name.like(pattern))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return q.watch().map((rows) {
      final byKey = <String, db.SrdReferenceEntry>{};
      for (final row in rows) {
        final key = '${row.category}::${row.name}';
        final existing = byKey[key];
        if (existing == null ||
            (existing.locale != locale && row.locale == locale)) {
          byKey[key] = row;
        }
      }
      return byKey.values.map(_toDomain).toList();
    });
  }

  @override
  Future<void> upsert(SrdReferenceEntry entry) async {
    final existing =
        await (_db.select(_db.srdReferenceEntries)..where(
              (t) =>
                  t.category.equals(entry.category) &
                  t.locale.equals(entry.locale) &
                  t.name.equals(entry.name),
            ))
            .getSingleOrNull();

    final companion = db.SrdReferenceEntriesCompanion(
      category: Value(entry.category),
      locale: Value(entry.locale),
      name: Value(entry.name),
      tier: Value(entry.tier),
      dataJson: Value(jsonEncode(entry.data)),
    );

    if (existing == null) {
      await _db.into(_db.srdReferenceEntries).insert(companion);
    } else {
      await (_db.update(
        _db.srdReferenceEntries,
      )..where((t) => t.id.equals(existing.id))).write(companion);
    }
  }

  @override
  Future<void> deleteMissing(
    String category,
    String locale,
    List<String> names,
  ) async {
    final query = _db.delete(_db.srdReferenceEntries)
      ..where(
        (t) => names.isEmpty
            ? t.category.equals(category) & t.locale.equals(locale)
            : t.category.equals(category) &
                t.locale.equals(locale) &
                t.name.isNotIn(names),
      );
    await query.go();
  }

  SrdReferenceEntry _toDomain(db.SrdReferenceEntry row) => SrdReferenceEntry(
    id: row.id,
    category: row.category,
    locale: row.locale,
    name: row.name,
    tier: row.tier,
    data: jsonDecode(row.dataJson) as Map<String, dynamic>,
  );
}
