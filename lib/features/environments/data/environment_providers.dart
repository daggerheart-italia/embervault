import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/environment.dart';
import '../domain/environment_repository.dart';
import 'environment_repository_drift.dart';

final environmentRepositoryProvider = Provider<EnvironmentRepository>((ref) {
  return EnvironmentRepositoryDrift(ref.watch(appDatabaseProvider));
});

final environmentLibraryProvider =
    StreamProvider.family<List<Environment>, String>((ref, campaignId) {
      return ref
          .watch(environmentRepositoryProvider)
          .watchLibraryForCampaign(campaignId);
    });

final environmentByIdProvider = StreamProvider.family<Environment?, String>((
  ref,
  id,
) {
  return ref.watch(environmentRepositoryProvider).watchById(id);
});
