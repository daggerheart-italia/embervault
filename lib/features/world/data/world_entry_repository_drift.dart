import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/world_entry.dart';
import '../domain/world_entry_repository.dart';

class WorldEntryRepositoryDrift implements WorldEntryRepository {
  WorldEntryRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<WorldEntry>> watch(String campaignId, WorldEntryKind kind) {
    final query = _db.select(_db.worldEntries)
      ..where((t) => t.campaignId.equals(campaignId) & t.kind.equals(kind.name))
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return query.watch().map(
      (rows) => [
        for (final r in rows)
          WorldEntry(
            id: r.id,
            campaignId: r.campaignId,
            kind: kind,
            name: r.name,
            description: r.description,
          ),
      ],
    );
  }

  @override
  Future<void> create({
    required String campaignId,
    required WorldEntryKind kind,
    required String name,
    String description = '',
  }) async {
    await _db
        .into(_db.worldEntries)
        .insert(
          db.WorldEntriesCompanion.insert(
            campaignId: campaignId,
            kind: kind.name,
            name: name.trim(),
            description: Value(description),
          ),
        );
  }

  @override
  Future<void> update(String id, {String? name, String? description}) =>
      (_db.update(_db.worldEntries)..where((t) => t.id.equals(id))).write(
        db.WorldEntriesCompanion(
          name: name == null ? const Value.absent() : Value(name.trim()),
          description: description == null
              ? const Value.absent()
              : Value(description),
          updatedAt: Value(DateTime.now()),
        ),
      );

  @override
  Future<void> delete(String id) =>
      (_db.delete(_db.worldEntries)..where((t) => t.id.equals(id))).go();
}
