import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/campaign.dart';
import '../domain/campaign_repository.dart';
import 'campaign_repository_drift.dart';

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  return CampaignRepositoryDrift(ref.watch(appDatabaseProvider));
});

final campaignSummariesProvider = StreamProvider<List<CampaignSummary>>((ref) {
  return ref.watch(campaignRepositoryProvider).watchAllSummaries();
});

final campaignByIdProvider = StreamProvider.family<Campaign?, String>((
  ref,
  id,
) {
  return ref.watch(campaignRepositoryProvider).watchById(id);
});
