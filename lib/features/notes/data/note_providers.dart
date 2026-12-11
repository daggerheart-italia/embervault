import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';
import 'note_repository_drift.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryDrift(ref.watch(appDatabaseProvider));
});

final notesForCampaignProvider = StreamProvider.family<List<Note>, String>((
  ref,
  campaignId,
) {
  return ref.watch(noteRepositoryProvider).watchAllForCampaign(campaignId);
});

final noteByIdProvider = StreamProvider.family<Note?, String>((ref, id) {
  return ref.watch(noteRepositoryProvider).watchById(id);
});

/// Keyed by (campaignId, query). An empty query returns no results — the
/// caller falls back to [notesForCampaignProvider] in that case.
final noteSearchProvider = StreamProvider.family<List<Note>, (String, String)>((
  ref,
  args,
) {
  final (campaignId, query) = args;
  return ref.watch(noteRepositoryProvider).watchSearch(campaignId, query);
});

final trashedNotesProvider = StreamProvider.autoDispose
    .family<List<Note>, String>(
      (ref, campaignId) =>
          ref.watch(noteRepositoryProvider).watchTrashed(campaignId),
    );
