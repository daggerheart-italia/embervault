import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart';
import '../../world/domain/world_entry.dart';

/// Extensions accepted at the trust boundary (picked files and imported zips).
const attachmentExtensions = {'png', 'jpg', 'jpeg', 'webp', 'gif'};
const attachmentMaxBytes = 10 * 1024 * 1024;

/// Attachment IDs are filenames, not paths. UUIDs and legacy simple IDs work
/// on every supported platform; separators, drive names and device names do not.
bool isValidAttachmentId(String id) =>
    RegExp(r'^[A-Za-z0-9_-]{1,200}$').hasMatch(id) &&
    !RegExp(
      r'^(con|prn|aux|nul|com[1-9]|lpt[1-9])$',
      caseSensitive: false,
    ).hasMatch(id);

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

  File fileOf(AttachmentRow row) {
    if (!isValidAttachmentId(row.id) ||
        !attachmentExtensions.contains(row.extension)) {
      throw const InvalidAttachmentException(
        'Invalid managed attachment name.',
      );
    }
    final root = p.normalize(p.absolute(_root.path));
    final target = p.normalize(p.join(root, '${row.id}.${row.extension}'));
    if (!p.isWithin(root, target)) {
      throw const InvalidAttachmentException('Attachment is outside storage.');
    }
    return File(target);
  }

  Future<Uint8List?> readBytes(AttachmentRow row) async {
    final f = fileOf(row);
    return await f.exists() ? f.readAsBytes() : null;
  }

  /// Writes [bytes] for an already-validated row (used by campaign import).
  Future<void> writeBytes(
    AttachmentRow row,
    Uint8List bytes, {
    bool replaceExisting = true,
  }) async {
    final file = fileOf(row);
    await _root.create(recursive: true);
    if (replaceExisting) {
      await file.writeAsBytes(bytes, flush: true);
      return;
    }
    // create(exclusive: true) also closes the race between import preflight
    // and writing. A failed import must never overwrite an existing image.
    await file.create(exclusive: true);
    try {
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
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
