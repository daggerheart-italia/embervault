import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/entity_link.dart';
import '../domain/entity_link_repository.dart';
import '../domain/entity_lookup.dart';
import 'entity_link_repository_drift.dart';
import 'entity_lookup_repository_drift.dart';
import '../../settings/presentation/locale_controller.dart';

final entityLinkRepositoryProvider = Provider<EntityLinkRepository>((ref) {
  return EntityLinkRepositoryDrift(ref.watch(appDatabaseProvider));
});

final entityLookupRepositoryProvider = Provider<EntityLookupRepositoryDrift>((
  ref,
) {
  return EntityLookupRepositoryDrift(
    ref.watch(appDatabaseProvider),
    locale: ref.watch(activeLocaleCodeProvider),
  );
});

/// Keyed by (targetType, targetId).
final backlinksProvider =
    StreamProvider.family<List<EntityLink>, (String, String)>((ref, target) {
      return ref
          .watch(entityLinkRepositoryProvider)
          .watchBacklinks(target.$1, target.$2);
    });

/// Keyed by (sourceType, sourceId).
final outgoingLinksProvider =
    StreamProvider.family<List<EntityLink>, (String, String)>((ref, source) {
      return ref
          .watch(entityLinkRepositoryProvider)
          .watchOutgoingLinks(source.$1, source.$2);
    });

final allLinksForCampaignProvider =
    StreamProvider.family<List<EntityLink>, String>((ref, campaignId) {
      return ref
          .watch(entityLinkRepositoryProvider)
          .watchAllForCampaign(campaignId);
    });

/// Keyed by (entityType, entityId). Live titles and previews while mounted;
/// the subscription is released when its last consumer disappears.
final entityLookupProvider = StreamProvider.autoDispose
    .family<EntityLookup?, (String, String)>((ref, entity) {
      return ref
          .watch(entityLookupRepositoryProvider)
          .watch(entity.$1, entity.$2);
    });
