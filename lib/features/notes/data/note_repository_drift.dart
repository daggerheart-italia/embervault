import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/note.dart';
import '../domain/note_repository.dart';

class NoteRepositoryDrift implements NoteRepository {
  NoteRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Note>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.notes)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.desc(t.updatedAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Note?> watchById(String id) {
    final query = _db.select(_db.notes)..where((t) => t.id.equals(id));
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
            (t.title.like(pattern) | t.contentMarkdown.like(pattern)),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return q.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Note> create({required String campaignId, required String title}) {
    return _db
        .into(_db.notes)
        .insertReturning(
          db.NotesCompanion.insert(campaignId: campaignId, title: title),
        )
        .then(_toDomain);
  }

  @override
  Future<void> update(
    String id, {
    String? title,
    String? contentMarkdown,
    bool? isPinned,
    bool? isFavorite,
  }) {
    return (_db.update(_db.notes)..where((t) => t.id.equals(id))).write(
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
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.notes)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<Note?> findByTitle(String campaignId, String title) async {
    // Case-insensitive match done in Dart: SQL LIKE would also work, but
    // treats `%`/`_` in the title itself as wildcards.
    final rows = await (_db.select(
      _db.notes,
    )..where((t) => t.campaignId.equals(campaignId))).get();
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
  );
}
