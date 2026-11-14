import '../../../shared/models/feat.dart';
import 'adversary.dart';

abstract class AdversaryRepository {
  /// Every global (builtin) adversary plus homebrew scoped to
  /// [campaignId] — what a GM prepping that campaign should see together.
  Stream<List<Adversary>> watchLibraryForCampaign(
    String campaignId, {
    String locale = 'en',
  });

  Stream<Adversary?> watchById(String id, {String locale = 'en'});

  Future<Adversary> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String role = '',
    String description = '',
    int hpMax = 0,
    int stressMax = 0,
    int difficulty = 0,
    String locale = 'en',
    String sourceBook = 'homebrew',
  });

  Future<void> update(
    String id, {
    String? locale,
    String? name,
    int? tier,
    String? role,
    String? description,
    String? motivesAndTactics,
    int? difficulty,
    String? thresholds,
    int? hpMax,
    int? stressMax,
    String? attackModifier,
    String? attackName,
    String? attackRange,
    String? damage,
    String? experience,
    List<Feat>? feats,
  });

  Future<void> setFavorite(String id, bool isFavorite);

  Future<void> delete(String id);

  /// Used only by the SRD importer (ADR-006, ADR-008) to upsert `builtin`
  /// entries and their translations — never touches homebrew rows.
  Future<void> upsertBuiltin(Adversary adversary, {String locale = 'en'});
}
