import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/character.dart';
import '../domain/character_repository.dart';
import 'character_repository_drift.dart';

final characterRepositoryProvider = Provider<CharacterRepository>((ref) {
  return CharacterRepositoryDrift(ref.watch(appDatabaseProvider));
});

final charactersForCampaignProvider =
    StreamProvider.family<List<Character>, String>((ref, campaignId) {
      return ref
          .watch(characterRepositoryProvider)
          .watchAllForCampaign(campaignId);
    });

final characterByIdProvider = StreamProvider.family<Character?, String>((
  ref,
  id,
) {
  return ref.watch(characterRepositoryProvider).watchById(id);
});
