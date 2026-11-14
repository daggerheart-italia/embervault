import '../../../shared/models/feat.dart';
import 'environment.dart';

abstract class EnvironmentRepository {
  Stream<List<Environment>> watchLibraryForCampaign(
    String campaignId, {
    String locale = 'en',
  });

  Stream<Environment?> watchById(String id, {String locale = 'en'});

  Future<Environment> createHomebrew({
    required String campaignId,
    required String name,
    int tier = 1,
    String type = '',
    String description = '',
    String locale = 'en',
    String sourceBook = 'homebrew',
  });

  Future<void> update(
    String id, {
    String? locale,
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

  /// Used only by the SRD importer (ADR-006, ADR-008).
  Future<void> upsertBuiltin(Environment environment, {String locale = 'en'});
}
