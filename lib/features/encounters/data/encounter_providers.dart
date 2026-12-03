import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../../settings/presentation/locale_controller.dart';
import '../domain/encounter.dart';
import '../domain/encounter_repository.dart';
import 'encounter_repository_drift.dart';

final encounterRepositoryProvider = Provider<EncounterRepository>((ref) {
  return EncounterRepositoryDrift(ref.watch(appDatabaseProvider));
});

final encountersForCampaignProvider =
    StreamProvider.family<List<Encounter>, String>((ref, campaignId) {
      return ref
          .watch(encounterRepositoryProvider)
          .watchAllForCampaign(campaignId);
    });

final encounterByIdProvider = StreamProvider.family<Encounter?, String>((
  ref,
  id,
) {
  return ref.watch(encounterRepositoryProvider).watchById(id);
});

final encounterAdversariesProvider =
    StreamProvider.family<List<EncounterAdversaryView>, String>((
      ref,
      encounterId,
    ) {
      final locale = ref.watch(activeLocaleCodeProvider);
      return ref
          .watch(encounterRepositoryProvider)
          .watchAdversaries(encounterId, locale: locale);
    });
