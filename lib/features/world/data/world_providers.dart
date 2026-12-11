import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/world_entry.dart';
import '../domain/world_entry_repository.dart';
import 'world_entry_repository_drift.dart';

final worldEntryRepositoryProvider = Provider<WorldEntryRepository>(
  (ref) => WorldEntryRepositoryDrift(ref.watch(appDatabaseProvider)),
);

typedef WorldEntriesArgs = ({String campaignId, WorldEntryKind kind});
final worldEntryProvider = StreamProvider.autoDispose
    .family<WorldEntry?, String>(
      (ref, id) => ref.watch(worldEntryRepositoryProvider).watchById(id),
    );

final worldEntriesProvider =
    StreamProvider.family<List<WorldEntry>, WorldEntriesArgs>(
      (ref, args) => ref
          .watch(worldEntryRepositoryProvider)
          .watch(args.campaignId, args.kind),
    );

final trashedWorldEntriesProvider = StreamProvider.autoDispose
    .family<List<WorldEntry>, String>(
      (ref, campaignId) =>
          ref.watch(worldEntryRepositoryProvider).watchTrashed(campaignId),
    );
