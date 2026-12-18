import 'encounter_board.dart';

abstract class EncounterBoardRepository {
  Future<CanvasBoard> ensureStoryBoard(String campaignId);
  Future<CanvasBoard> ensureEncounterBoard(
    String campaignId,
    String encounterId,
  );
  Future<CanvasBoard?> getById(String boardId);
  Stream<CanvasBoard?> watchById(String boardId);
  Future<void> saveViewport(String boardId, BoardViewport viewport);
  Future<void> saveBudget(String boardId, Map<String, dynamic> budget);
  Future<void> rename(String boardId, String title);
  Future<void> remove(String boardId);

  Stream<List<EncounterMinionGroup>> watchMinionGroups(String encounterId);
  Future<EncounterMinionGroup> saveMinionGroup({
    String? id,
    required String encounterId,
    required String title,
    required List<String> instanceIds,
  });
  Future<void> removeMinionGroup(String id);

  Future<EncounterBudgetDraft?> getDraft(String id);
  Stream<EncounterBudgetDraft?> watchDraft(String id);
  Stream<List<EncounterBudgetDraft>> watchDrafts(String campaignId);
  Future<EncounterBudgetDraft> saveDraft({
    String? id,
    required String campaignId,
    required Map<String, dynamic> payload,
  });
  Future<void> markDraftCommitted(String id, String encounterId);
  Future<void> removeDraft(String id);
}
