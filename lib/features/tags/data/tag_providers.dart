import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/tag.dart';
import '../domain/tag_repository.dart';
import 'tag_repository_drift.dart';

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  return TagRepositoryDrift(ref.watch(appDatabaseProvider));
});

final campaignTagsProvider = StreamProvider.family<List<Tag>, String>((
  ref,
  campaignId,
) {
  return ref.watch(tagRepositoryProvider).watchAllForCampaign(campaignId);
});

/// Keyed by (entityType, entityId).
final entityTagsProvider = StreamProvider.family<List<Tag>, (String, String)>((
  ref,
  entity,
) {
  return ref
      .watch(tagRepositoryProvider)
      .watchTagsForEntity(entity.$1, entity.$2);
});
