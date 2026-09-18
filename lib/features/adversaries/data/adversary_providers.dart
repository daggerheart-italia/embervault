import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/adversary.dart';
import '../domain/adversary_repository.dart';
import 'adversary_repository_drift.dart';

final adversaryRepositoryProvider = Provider<AdversaryRepository>((ref) {
  return AdversaryRepositoryDrift(ref.watch(appDatabaseProvider));
});

final adversaryLibraryProvider = StreamProvider.family<List<Adversary>, String>(
  (ref, campaignId) {
    return ref
        .watch(adversaryRepositoryProvider)
        .watchLibraryForCampaign(campaignId);
  },
);

final adversaryByIdProvider = StreamProvider.family<Adversary?, String>((
  ref,
  id,
) {
  return ref.watch(adversaryRepositoryProvider).watchById(id);
});
