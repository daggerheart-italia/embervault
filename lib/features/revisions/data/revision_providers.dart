import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/entity_types.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/database_provider.dart';
import '../../entity_links/data/entity_link_providers.dart';
import '../../notes/data/note_link_sync.dart';
import '../../notes/data/note_providers.dart';
import '../../world/data/world_providers.dart';
import 'revision_repository.dart';

final revisionRepositoryProvider = Provider(
  (ref) => RevisionRepository(ref.watch(appDatabaseProvider)),
);

final revisionsProvider = StreamProvider.autoDispose
    .family<List<RevisionRow>, ({String type, String id})>(
      (ref, k) => ref.watch(revisionRepositoryProvider).watch(k.type, k.id),
    );

/// Applies a revision to its note or world entry.
///
/// The restored state is stored as a new revision (forced, so the state it
/// replaced stays in the history); restoring the same revision again finds it
/// already newest and changes nothing, which makes the operation idempotent.
Future<void> restoreRevision(WidgetRef ref, RevisionRow revision) async {
  if (revision.ownerType == EntityTypes.note) {
    final notes = ref.read(noteRepositoryProvider);
    await notes.update(
      revision.ownerId,
      title: revision.title,
      contentMarkdown: revision.contentMarkdown,
      recordRevision: false,
    );
    final lookup = ref.read(entityLookupRepositoryProvider);
    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: ref.read(entityLinkRepositoryProvider),
      campaignId: revision.campaignId,
      noteId: revision.ownerId,
      content: revision.contentMarkdown,
      resolveTitle: (value) => lookup.findByTitle(revision.campaignId, value),
    );
  } else {
    await ref
        .read(worldEntryRepositoryProvider)
        .update(
          revision.ownerId,
          name: revision.title,
          description: revision.contentMarkdown,
          recordRevision: false,
        );
  }
  await ref
      .read(revisionRepositoryProvider)
      .record(
        campaignId: revision.campaignId,
        ownerType: revision.ownerType,
        ownerId: revision.ownerId,
        title: revision.title,
        content: revision.contentMarkdown,
        force: true,
      );
}
