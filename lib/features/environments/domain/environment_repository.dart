import '../../../shared/models/feat.dart';
import 'environment.dart';

abstract class EnvironmentRepository {
  Stream<List<Environment>> watchLibraryForCampaign(String campaignId);

  Stream<Environment?> watchById(String id);

  Future<Environment> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String type = '',
    String description = '',
  });

  Future<void> update(
    String id, {
    String? name,
    int? tier,
    String? type,
    String? description,
    String? impulses,
    String? difficulty,
    String? potentialAdversaries,
    List<Feat>? feats,
  });

  Future<void> setFavorite(String id, bool isFavorite);

  Future<void> delete(String id);

  /// Used only by the SRD importer (ADR-006).
  Future<void> upsertBuiltin(Environment environment);
}
