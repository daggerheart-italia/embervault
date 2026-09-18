import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/session.dart';
import '../domain/session_repository.dart';
import 'session_repository_drift.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepositoryDrift(ref.watch(appDatabaseProvider));
});

final activeSessionProvider = StreamProvider.family<Session?, String>((
  ref,
  campaignId,
) {
  return ref
      .watch(sessionRepositoryProvider)
      .watchActiveForCampaign(campaignId);
});
