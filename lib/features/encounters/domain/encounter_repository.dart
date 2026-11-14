import 'encounter.dart';

abstract class EncounterRepository {
  Stream<List<Encounter>> watchAllForCampaign(String campaignId);

  Stream<Encounter?> watchById(String id);

  Future<Encounter> create({required String campaignId, required String name});

  Future<void> update(
    String id, {
    String? name,
    String? description,
    int? tier,
    String? objectives,
    String? notes,
    String? rewards,
  });

  /// Separate from [update] since `null` here means "clear the environment"
  /// rather than "leave it unchanged".
  Future<void> setEnvironment(String id, String? environmentId);

  Future<void> setStatus(String id, EncounterStatus status);

  Future<void> delete(String id);

  Stream<List<EncounterAdversaryView>> watchAdversaries(
    String encounterId, {
    String locale = 'en',
  });

  Future<void> addAdversary(String encounterId, String adversaryId);

  /// Clones an existing instance (e.g. "Raider" → "Raider #2"), fresh at
  /// its template's max HP/Stress. [locale] selects the language used to
  /// resolve the template's display name for the clone's custom name.
  Future<void> duplicateAdversary(
    String encounterAdversaryId, {
    String locale = 'en',
  });

  Future<void> removeAdversary(String encounterAdversaryId);

  /// Clamped to `0..max` for the given stat, same convention as
  /// `CharacterRepository.adjustStat`.
  Future<void> adjustStat(
    String encounterAdversaryId,
    EncounterAdversaryStat stat,
    int delta,
  );

  Future<void> setDefeated(String encounterAdversaryId, bool isDefeated);

  /// Rewrites `sortOrder` for every instance in [encounterAdversaryIds]
  /// order — backs the drag-to-reorder turn order in the Active Encounter
  /// dashboard.
  Future<void> reorderAdversaries(
    String encounterId,
    List<String> encounterAdversaryIds,
  );
}
