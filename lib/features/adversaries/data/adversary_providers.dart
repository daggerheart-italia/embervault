import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../../settings/presentation/locale_controller.dart';
import '../domain/adversary.dart';
import '../domain/adversary_repository.dart';
import 'adversary_repository_drift.dart';

final adversaryRepositoryProvider = Provider<AdversaryRepository>((ref) {
  return AdversaryRepositoryDrift(ref.watch(appDatabaseProvider));
});

final adversaryLibraryProvider = StreamProvider.family<List<Adversary>, String>(
  (ref, campaignId) {
    final locale = ref.watch(activeLocaleCodeProvider);
    return ref
        .watch(adversaryRepositoryProvider)
        .watchLibraryForCampaign(campaignId, locale: locale);
  },
);

final adversaryByIdProvider = StreamProvider.family<Adversary?, String>((
  ref,
  id,
) {
  final locale = ref.watch(activeLocaleCodeProvider);
  return ref.watch(adversaryRepositoryProvider).watchById(id, locale: locale);
});
