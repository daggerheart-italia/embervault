import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/srd_reference_entry.dart';
import '../domain/srd_reference_repository.dart';

class SrdReferenceRepositoryDrift implements SrdReferenceRepository {
  SrdReferenceRepositoryDrift(this._db);

  final db.AppDatabase _db;
  @override
  Stream<SrdReferenceEntry?> watchById(String id) =>
      (_db.select(_db.srdReferenceEntries)..where((t) => t.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toDomain(row));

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
      ..where((t) => t.name.like(pattern) | t.dataJson.like(pattern))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return q.watch().map((rows) {
      final needle = query.toLowerCase();
      final byKey = <String, db.SrdReferenceEntry>{};
      for (final row in rows) {
        final original = _originalName(row.dataJson);
        final matches =
            row.name.toLowerCase().contains(needle) ||
            (original?.toLowerCase().contains(needle) ?? false);
        if (!matches) continue;

        // Deduplicate translations of the same entry: the English row has no
        // `original`, while the translated row carries it, so both collapse
        // to the same key. Prefer the requested locale.
        final key = '${row.category}::${original ?? row.name}';
        final existing = byKey[key];
        if (existing == null ||
            (existing.locale != locale && row.locale == locale)) {
          byKey[key] = row;
        }
      }
      return byKey.values.map(_toDomain).toList();
    });
  }

  String? _originalName(String dataJson) {
    try {
      final data = jsonDecode(dataJson);
      if (data is Map<String, dynamic>) {
        final original = data['original'];
        if (original is String && original.isNotEmpty) return original;
      }
    } catch (_) {
      // Malformed dataJson: fall back to the translated name.
    }
    return null;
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
