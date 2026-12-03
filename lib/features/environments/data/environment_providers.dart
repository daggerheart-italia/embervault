import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../../settings/presentation/locale_controller.dart';
import '../domain/environment.dart';
import '../domain/environment_repository.dart';
import 'environment_repository_drift.dart';

final environmentRepositoryProvider = Provider<EnvironmentRepository>((ref) {
  return EnvironmentRepositoryDrift(ref.watch(appDatabaseProvider));
});

final environmentLibraryProvider =
    StreamProvider.family<List<Environment>, String>((ref, campaignId) {
      final locale = ref.watch(activeLocaleCodeProvider);
      return ref
          .watch(environmentRepositoryProvider)
          .watchLibraryForCampaign(campaignId, locale: locale);
    });

final environmentByIdProvider = StreamProvider.family<Environment?, String>((
  ref,
  id,
) {
  final locale = ref.watch(activeLocaleCodeProvider);
  return ref
      .watch(environmentRepositoryProvider)
      .watchById(id, locale: locale);
});
