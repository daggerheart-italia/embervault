import 'package:drift/drift.dart';

import '../../core/constants/entity_types.dart';
import 'app_database.dart';

/// Permanent removal and retention for the trash (ADR-015). Soft delete is just
/// setting `deleted_at`; everything that must disappear for good lives here so
/// the repositories and the startup sweep share one implementation.
abstract final class Trash {
  static const retention = Duration(days: 30);

  /// Maximum subpage nesting (a root note is depth 1).
  static const maxNoteDepth = 5;

  static String worldType(String kind) =>
      kind == 'place' ? EntityTypes.location : kind;

  /// Hard-deletes one note or world entry together with everything that points
  /// at it: links, tags, canvas nodes, attachments' rows and revisions.
  /// Children of a purged note are re-parented first so no page is orphaned.
  static Future<void> purge(AppDatabase db, String type, String id) =>
      db.transaction(() async {
        if (type == EntityTypes.note) {
          final note = await (db.select(
            db.notes,
          )..where((t) => t.id.equals(id))).getSingleOrNull();
          await (db.update(db.notes)..where((t) => t.parentId.equals(id)))
              .write(NotesCompanion(parentId: Value(note?.parentId)));
        }
        await (db.delete(db.entityLinks)..where(
              (t) =>
                  (t.sourceType.equals(type) & t.sourceId.equals(id)) |
                  (t.targetType.equals(type) & t.targetId.equals(id)),
            ))
            .go();
        await (db.delete(db.entityTags)
              ..where((t) => t.entityType.equals(type) & t.entityId.equals(id)))
            .go();
        await (db.delete(db.canvasNodes)
              ..where((t) => t.entityType.equals(type) & t.entityId.equals(id)))
            .go();
        await (db.delete(
          db.revisions,
        )..where((t) => t.ownerType.equals(type) & t.ownerId.equals(id))).go();
        if (type == EntityTypes.note) {
          await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
        } else {
          await (db.delete(
            db.worldEntries,
          )..where((t) => t.id.equals(id))).go();
        }
      });

  /// Purges everything trashed before `now - retention`. Run on every open.
  static Future<void> purgeExpired(AppDatabase db, {DateTime? now}) async {
    final cutoff = (now ?? DateTime.now()).subtract(retention);
    final notes = await (db.select(
      db.notes,
    )..where((t) => t.deletedAt.isSmallerThanValue(cutoff))).get();
    final world = await (db.select(
      db.worldEntries,
    )..where((t) => t.deletedAt.isSmallerThanValue(cutoff))).get();
    for (final n in notes) {
      await purge(db, EntityTypes.note, n.id);
    }
    for (final w in world) {
      await purge(db, worldType(w.kind), w.id);
    }
  }
}
