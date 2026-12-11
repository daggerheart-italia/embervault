import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart';
import '../../world/domain/world_entry.dart';

/// Extensions accepted at the trust boundary (picked files and imported zips).
const attachmentExtensions = {'png', 'jpg', 'jpeg', 'webp', 'gif'};
const attachmentMaxBytes = 10 * 1024 * 1024;

class InvalidAttachmentException implements Exception {
  const InvalidAttachmentException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Managed image storage: bytes in [_root] as `<id>.<ext>`, one [Attachments]
/// row per (owner, role). Setting a role again replaces the previous image.
class AttachmentService {
  AttachmentService(this._db, this._root);

  final AppDatabase _db;
  final Directory _root;

  File fileOf(AttachmentRow row) =>
      File(p.join(_root.path, '${row.id}.${row.extension}'));

  Future<Uint8List?> readBytes(AttachmentRow row) async {
    final f = fileOf(row);
    return await f.exists() ? f.readAsBytes() : null;
  }

  /// Writes [bytes] for an already-validated row (used by campaign import).
  Future<void> writeBytes(AttachmentRow row, Uint8List bytes) async {
    await _root.create(recursive: true);
    await fileOf(row).writeAsBytes(bytes, flush: true);
  }

  Future<void> deleteFiles(Iterable<AttachmentRow> rows) async {
    for (final row in rows) {
      await _deleteFile(row);
    }
  }

  Stream<AttachmentRow?> watch(String ownerType, String ownerId, String role) =>
      (_db.select(_db.attachments)..where(
            (t) =>
                t.ownerType.equals(ownerType) &
                t.ownerId.equals(ownerId) &
                t.role.equals(role),
          ))
          .watchSingleOrNull();

  Future<AttachmentRow> put({
    required String campaignId,
    required String ownerType,
    required String ownerId,
    required String role,
    required String extension,
    required Uint8List bytes,
  }) async {
    final ext = extension.toLowerCase().replaceFirst('.', '');
    if (!attachmentExtensions.contains(ext)) {
      throw const InvalidAttachmentException('Unsupported image type.');
    }
    if (bytes.isEmpty || bytes.length > attachmentMaxBytes) {
      throw const InvalidAttachmentException('Image is empty or too large.');
    }
    await _root.create(recursive: true);
    final previous = await _find(ownerType, ownerId, role);
    final row = await _db
        .into(_db.attachments)
        .insertReturning(
          AttachmentsCompanion.insert(
            campaignId: campaignId,
            ownerType: ownerType,
            ownerId: ownerId,
            role: role,
            extension: ext,
            byteSize: bytes.length,
          ),
          mode: InsertMode.insertOrReplace,
        );
    await fileOf(row).writeAsBytes(bytes, flush: true);
    if (previous != null && previous.id != row.id) await _deleteFile(previous);
    return row;
  }

  Future<void> remove(String ownerType, String ownerId, String role) async {
    final row = await _find(ownerType, ownerId, role);
    if (row == null) return;
    await (_db.delete(_db.attachments)..where((t) => t.id.equals(row.id))).go();
    await _deleteFile(row);
  }

  /// Deletes rows whose owner no longer exists (there is no foreign key to
  /// polymorphic owners) and files with no row. Campaign rows cascade.
  Future<void> sweepOrphans() async {
    final live = <String, Set<String>>{
      EntityTypes.character: {
        for (final r in await _db.select(_db.characters).get()) r.id,
      },
    };
    for (final r in await _db.select(_db.worldEntries).get()) {
      final type = WorldEntryKind.values.byName(r.kind).entityType;
      (live[type] ??= {}).add(r.id);
    }
    live[EntityTypes.canvasNode] = {
      for (final r in await _db.select(_db.canvasNodes).get()) r.id,
    };
    live[EntityTypes.map] = {
      for (final r in await _db.select(_db.campaignMaps).get()) r.id,
    };
    for (final row in await _db.select(_db.attachments).get()) {
      final ids = live[row.ownerType];
      if (ids != null && !ids.contains(row.ownerId)) {
        await (_db.delete(
          _db.attachments,
        )..where((t) => t.id.equals(row.id))).go();
      }
    }
    if (!await _root.exists()) return;
    final known = {
      for (final r in await _db.select(_db.attachments).get())
        '${r.id}.${r.extension}',
    };
    await for (final f in _root.list()) {
      if (f is File && !known.contains(p.basename(f.path))) await f.delete();
    }
  }

  Future<AttachmentRow?> _find(String type, String id, String role) =>
      (_db.select(_db.attachments)..where(
            (t) =>
                t.ownerType.equals(type) &
                t.ownerId.equals(id) &
                t.role.equals(role),
          ))
          .getSingleOrNull();

  Future<void> _deleteFile(AttachmentRow row) async {
    final f = fileOf(row);
    if (await f.exists()) await f.delete();
  }
}
