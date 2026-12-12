import 'package:drift/drift.dart';

import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart' as db;
import '../../../data/db/trash.dart';
import '../../revisions/data/revision_repository.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';

class NoteRepositoryDrift implements NoteRepository {
  NoteRepositoryDrift(this._db) : _revisions = RevisionRepository(_db);

  final db.AppDatabase _db;
  final RevisionRepository _revisions;

  @override
  Stream<List<Note>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.notes)
      ..where((t) => t.campaignId.equals(campaignId) & t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Note>> watchTrashed(String campaignId) {
    final query = _db.select(_db.notes)
      ..where((t) => t.campaignId.equals(campaignId) & t.deletedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Note?> watchById(String id) {
    final query = _db.select(_db.notes)
      ..where((t) => t.id.equals(id) & t.deletedAt.isNull());
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Stream<List<Note>> watchSearch(String campaignId, String query) {
    final pattern = '%$query%';
    final q = _db.select(_db.notes)
      ..where(
        (t) =>
            t.campaignId.equals(campaignId) &
            t.deletedAt.isNull() &
            (t.title.like(pattern) | t.contentMarkdown.like(pattern)),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return q.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Note> create({
    required String campaignId,
    required String title,
    String? parentId,
  }) => _db.transaction(() async {
    final note = await _db
        .into(_db.notes)
        .insertReturning(
          db.NotesCompanion.insert(campaignId: campaignId, title: title),
        );
    if (parentId != null) await setParent(note.id, parentId);
    return _toDomain(
      await (_db.select(
        _db.notes,
      )..where((t) => t.id.equals(note.id))).getSingle(),
    );
  });

  @override
  Future<void> update(
    String id, {
    String? title,
    String? contentMarkdown,
    bool? isPinned,
    bool? isFavorite,
    bool recordRevision = true,
  }) => _db.transaction(() async {
    final before = await (_db.select(
      _db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    await (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
      db.NotesCompanion(
        title: title == null ? const Value.absent() : Value(title),
        contentMarkdown: contentMarkdown == null
            ? const Value.absent()
            : Value(contentMarkdown),
        isPinned: isPinned == null ? const Value.absent() : Value(isPinned),
        isFavorite: isFavorite == null
            ? const Value.absent()
            : Value(isFavorite),
        updatedAt: Value(DateTime.now()),
      ),
    );
    if (recordRevision &&
        before != null &&
        (title != null || contentMarkdown != null)) {
      await _revisions.recordEdit(
        campaignId: before.campaignId,
        ownerType: EntityTypes.note,
        ownerId: id,
        before: (
          title: before.title,
          content: before.contentMarkdown,
          updatedAt: before.updatedAt,
        ),
        title: title ?? before.title,
        content: contentMarkdown ?? before.contentMarkdown,
      );
    }
  });

  @override
  Future<void> delete(String id) => _db.transaction(() async {
    final note = await (_db.select(
      _db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (note == null || note.deletedAt != null) return;
    await (_db.update(_db.notes)..where((t) => t.parentId.equals(id))).write(
      db.NotesCompanion(parentId: Value(note.parentId)),
    );
    await (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
      db.NotesCompanion(
        deletedAt: Value(DateTime.now()),
        parentId: const Value(null),
      ),
    );
  });

  @override
  Future<void> restore(String id) => _db.transaction(() async {
    final note = await (_db.select(
      _db.notes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (note == null || note.deletedAt == null) return;
    await (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
      const db.NotesCompanion(deletedAt: Value(null)),
    );
  });

  @override
  Future<void> purge(String id) => Trash.purge(_db, EntityTypes.note, id);

  @override
  Future<void> setGmOnly(String id, bool value) =>
      (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
        db.NotesCompanion(gmOnly: Value(value)),
      );

  @override
  Future<void> setParent(String id, String? parentId) =>
      _db.transaction(() async {
        final note = await (_db.select(
          _db.notes,
        )..where((t) => t.id.equals(id))).getSingle();
        if (parentId != null) {
          if (parentId == id) {
            throw const InvalidNoteParentException(
              'A note cannot be its own parent.',
            );
          }
          final parent = await (_db.select(
            _db.notes,
          )..where((t) => t.id.equals(parentId))).getSingleOrNull();
          if (parent == null ||
              parent.deletedAt != null ||
              parent.campaignId != note.campaignId) {
            throw const InvalidNoteParentException('Invalid parent note.');
          }
          // Walk up from the new parent: meeting [id] means a cycle.
          var depthAbove = 1;
          String? cursor = parent.parentId;
          final seen = {parent.id};
          while (cursor != null && seen.add(cursor)) {
            if (cursor == id) {
              throw const InvalidNoteParentException(
                'That would create a cycle.',
              );
            }
            depthAbove++;
            cursor = (await (_db.select(
              _db.notes,
            )..where((t) => t.id.equals(cursor!))).getSingleOrNull())?.parentId;
          }
          if (parentId == note.id ||
              depthAbove + await _subtreeHeight(id) > Trash.maxNoteDepth) {
            throw const InvalidNoteParentException(
              'The page tree would be too deep.',
            );
          }
        }
        await (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
          db.NotesCompanion(parentId: Value(parentId)),
        );
      });

  /// Levels in the subtree rooted at [id], counting [id] itself.
  Future<int> _subtreeHeight(String id) async {
    var level = [id];
    var height = 0;
    final seen = <String>{};
    while (level.isNotEmpty) {
      height++;
      level = [
        for (final r in await (_db.select(
          _db.notes,
        )..where((t) => t.parentId.isIn(level))).get())
          if (seen.add(r.id)) r.id,
      ];
    }
    return height;
  }

  @override
  Future<Note?> findByTitle(String campaignId, String title) async {
    // Case-insensitive match done in Dart: SQL LIKE would also work, but
    // treats `%`/`_` in the title itself as wildcards.
    final rows =
        await (_db.select(_db.notes)..where(
              (t) => t.campaignId.equals(campaignId) & t.deletedAt.isNull(),
            ))
            .get();
    final normalized = title.toLowerCase();
    for (final row in rows) {
      if (row.title.toLowerCase() == normalized) return _toDomain(row);
    }
    return null;
  }

  Note _toDomain(db.Note row) => Note(
    id: row.id,
    campaignId: row.campaignId,
    title: row.title,
    contentMarkdown: row.contentMarkdown,
    isPinned: row.isPinned,
    isFavorite: row.isFavorite,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    parentId: row.parentId,
    deletedAt: row.deletedAt,
    gmOnly: row.gmOnly,
  );
}
