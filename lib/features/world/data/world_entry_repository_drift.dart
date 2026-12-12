import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/trash.dart';
import '../../revisions/data/revision_repository.dart';
import '../domain/world_entry.dart';
import '../domain/world_entry_repository.dart';
import '../../entity_links/data/wikilink_index.dart';

class WorldEntryRepositoryDrift implements WorldEntryRepository {
  WorldEntryRepositoryDrift(this._db) : _revisions = RevisionRepository(_db);

  final db.AppDatabase _db;
  final RevisionRepository _revisions;
  Future<void> _syncWorld(String id) async {
    final row = await (_db.select(
      _db.worldEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await syncEntityWikilinks(
      _db,
      campaignId: row.campaignId,
      sourceType: row.kind == 'place' ? 'location' : row.kind,
      sourceId: row.id,
      content: [
        row.description,
        ...decodeWorldBlocks(row.blocksJson).map((b) => b.content),
      ].join('\n'),
    );
  }

  WorldEntry _entry(db.WorldEntryRow row) => WorldEntry(
    id: row.id,
    campaignId: row.campaignId,
    kind: WorldEntryKind.values.byName(row.kind),
    name: row.name,
    description: row.description,
    deletedAt: row.deletedAt,
    gmOnly: row.gmOnly,
    properties: decodeWorldProperties(row.propertiesJson),
    blocks: decodeWorldBlocks(row.blocksJson),
  );
  @override
  Stream<WorldEntry?> watchById(String id) =>
      (_db.select(_db.worldEntries)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _entry(row));
  Future<void> _metadata(
    String id,
    void Function(List<WorldProperty>, List<WorldBlock>) edit,
  ) => _db.transaction(() async {
    final row = await (_db.select(
      _db.worldEntries,
    )..where((t) => t.id.equals(id))).getSingle();
    final properties = [...decodeWorldProperties(row.propertiesJson)];
    final blocks = [...decodeWorldBlocks(row.blocksJson)];
    edit(properties, blocks);
    await (_db.update(_db.worldEntries)..where((t) => t.id.equals(id))).write(
      db.WorldEntriesCompanion(
        propertiesJson: Value(
          jsonEncode(properties.map((p) => p.toJson()).toList()),
        ),
        blocksJson: Value(jsonEncode(blocks.map((b) => b.toJson()).toList())),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await syncEntityWikilinks(
      _db,
      campaignId: row.campaignId,
      sourceType: row.kind == 'place' ? 'location' : row.kind,
      sourceId: id,
      content: [row.description, ...blocks.map((b) => b.content)].join('\n'),
    );
  });
  @override
  Future<void> putProperty(String id, WorldProperty property) {
    if (!property.valid) throw ArgumentError('Invalid property');
    return _metadata(id, (properties, _) {
      final index = properties.indexWhere((p) => p.id == property.id);
      if (index == -1) {
        properties.add(property);
      } else {
        properties[index] = property;
      }
    });
  }

  @override
  Future<void> removeProperty(String id, String propertyId) => _metadata(
    id,
    (properties, _) => properties.removeWhere((p) => p.id == propertyId),
  );
  @override
  Future<void> putBlock(String id, WorldBlock block) {
    if (!block.valid) throw ArgumentError('Invalid block');
    return _metadata(id, (_, blocks) {
      final index = blocks.indexWhere((b) => b.id == block.id);
      if (index == -1) {
        blocks.add(block);
      } else {
        blocks[index] = block;
      }
    });
  }

  @override
  Future<void> removeBlock(String id, String blockId) =>
      _metadata(id, (_, blocks) => blocks.removeWhere((b) => b.id == blockId));
  @override
  Future<void> reorderBlocks(String id, List<String> blockIds) =>
      _metadata(id, (_, blocks) {
        final lookup = {for (final block in blocks) block.id: block};
        final ordered = [
          for (final key in blockIds.toSet())
            if (lookup.containsKey(key)) lookup[key]!,
          ...blocks.where((b) => !blockIds.contains(b.id)),
        ];
        blocks
          ..clear()
          ..addAll(ordered);
      });

  @override
  Stream<List<WorldEntry>> watch(String campaignId, WorldEntryKind kind) {
    final query = _db.select(_db.worldEntries)
      ..where(
        (t) =>
            t.campaignId.equals(campaignId) &
            t.kind.equals(kind.name) &
            t.deletedAt.isNull(),
      )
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
            properties: decodeWorldProperties(r.propertiesJson),
            blocks: decodeWorldBlocks(r.blocksJson),
          ),
      ],
    );
  }

  @override
  Future<WorldEntry> create({
    required String campaignId,
    required WorldEntryKind kind,
    required String name,
    String description = '',
  }) => _db.transaction(() async {
    final id = const Uuid().v4();
    await _db
        .into(_db.worldEntries)
        .insert(
          db.WorldEntriesCompanion.insert(
            id: Value(id),
            campaignId: campaignId,
            kind: kind.name,
            name: name.trim(),
            description: Value(description),
          ),
        );
    await _syncWorld(id);
    return WorldEntry(
      id: id,
      campaignId: campaignId,
      kind: kind,
      name: name.trim(),
      description: description,
    );
  });

  @override
  Future<void> update(
    String id, {
    String? name,
    String? description,
    bool recordRevision = true,
  }) => _db.transaction(() async {
    final before = await (_db.select(
      _db.worldEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    await (_db.update(_db.worldEntries)..where((t) => t.id.equals(id))).write(
      db.WorldEntriesCompanion(
        name: name == null ? const Value.absent() : Value(name.trim()),
        description: description == null
            ? const Value.absent()
            : Value(description),
        updatedAt: Value(DateTime.now()),
      ),
    );
    if (recordRevision &&
        before != null &&
        (name != null || description != null)) {
      await _revisions.recordEdit(
        campaignId: before.campaignId,
        ownerType: before.kind == 'place' ? 'location' : before.kind,
        ownerId: id,
        before: (
          title: before.name,
          content: before.description,
          updatedAt: before.updatedAt,
        ),
        title: name?.trim() ?? before.name,
        content: description ?? before.description,
      );
    }
    await _syncWorld(id);
  });

  @override
  Future<void> delete(String id) =>
      (_db.update(_db.worldEntries)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .write(db.WorldEntriesCompanion(deletedAt: Value(DateTime.now())));

  @override
  Future<void> setGmOnly(String id, bool value) =>
      (_db.update(_db.worldEntries)..where((t) => t.id.equals(id))).write(
        db.WorldEntriesCompanion(gmOnly: Value(value)),
      );

  @override
  Future<void> restore(String id) =>
      (_db.update(_db.worldEntries)..where((t) => t.id.equals(id))).write(
        const db.WorldEntriesCompanion(deletedAt: Value(null)),
      );

  @override
  Future<void> purge(String id) async {
    final row = await (_db.select(
      _db.worldEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await Trash.purge(_db, row.kind == 'place' ? 'location' : row.kind, id);
  }

  @override
  Stream<List<WorldEntry>> watchTrashed(String campaignId) {
    final query = _db.select(_db.worldEntries)
      ..where((t) => t.campaignId.equals(campaignId) & t.deletedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return query.watch().map((rows) => rows.map(_entry).toList());
  }
}
