import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/countdown.dart';
import '../domain/countdown_repository.dart';
import 'countdown_repository_drift.dart';

final countdownRepositoryProvider = Provider<CountdownRepository>((ref) {
  return CountdownRepositoryDrift(ref.watch(appDatabaseProvider));
});

final countdownsForCampaignProvider =
    StreamProvider.family<List<Countdown>, String>((ref, campaignId) {
      return ref
          .watch(countdownRepositoryProvider)
          .watchAllForCampaign(campaignId);
    });
