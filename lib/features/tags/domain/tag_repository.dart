import 'tag.dart';

abstract class TagRepository {
  /// Every tag defined in the campaign, for autocomplete when tagging.
  Stream<List<Tag>> watchAllForCampaign(String campaignId);

  Stream<List<Tag>> watchTagsForEntity(String entityType, String entityId);

  /// Replaces every tag on (entityType, entityId) with [tagNames],
  /// creating any campaign tags that don't exist yet.
  Future<void> setTagsForEntity({
    required String campaignId,
    required String entityType,
    required String entityId,
    required List<String> tagNames,
  });
}
