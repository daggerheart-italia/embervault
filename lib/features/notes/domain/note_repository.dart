import 'note.dart';

/// Thrown by [NoteRepository.setParent] when the move would break the tree.
class InvalidNoteParentException implements Exception {
  const InvalidNoteParentException(this.message);
  final String message;
  @override
  String toString() => 'InvalidNoteParentException: $message';
}

abstract class NoteRepository {
  /// Active notes only; trashed notes are listed by [watchTrashed].
  Stream<List<Note>> watchAllForCampaign(String campaignId);

  /// Null when the note does not exist or is in the trash.
  Stream<Note?> watchById(String id);

  /// Title-or-content search, scoped to one campaign.
  Stream<List<Note>> watchSearch(String campaignId, String query);

  Stream<List<Note>> watchTrashed(String campaignId);

  Future<Note> create({
    required String campaignId,
    required String title,
    String? parentId,
  });

  /// A title/content change is recorded as a revision unless [recordRevision]
  /// is false (used when restoring one).
  Future<void> update(
    String id, {
    String? title,
    String? contentMarkdown,
    bool? isPinned,
    bool? isFavorite,
    bool recordRevision = true,
  });

  /// Moves the note to the trash. Its subpages move up one level.
  Future<void> delete(String id);

  /// Takes a note out of the trash. Its parent is dropped if that page is gone.
  Future<void> restore(String id);

  /// Marks a note as GM-only (kept out of exports). Not a content edit, so no
  /// revision is recorded and `updatedAt` is unchanged.
  Future<void> setGmOnly(String id, bool value);

  /// Deletes a note permanently.
  Future<void> purge(String id);

  /// Nests the note under [parentId] (null = top level). Throws
  /// [InvalidNoteParentException] for a cycle, a different campaign, a trashed
  /// parent or a tree deeper than the supported maximum.
  Future<void> setParent(String id, String? parentId);

  Future<Note?> findByTitle(String campaignId, String title);
}
