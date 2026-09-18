import 'note.dart';

abstract class NoteRepository {
  Stream<List<Note>> watchAllForCampaign(String campaignId);

  Stream<Note?> watchById(String id);

  /// Title-or-content search, scoped to one campaign.
  Stream<List<Note>> watchSearch(String campaignId, String query);

  Future<Note> create({required String campaignId, required String title});

  Future<void> update(
    String id, {
    String? title,
    String? contentMarkdown,
    bool? isPinned,
    bool? isFavorite,
  });

  Future<void> delete(String id);

  Future<Note?> findByTitle(String campaignId, String title);
}
