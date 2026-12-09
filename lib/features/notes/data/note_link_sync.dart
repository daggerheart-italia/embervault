import '../../../core/constants/entity_types.dart';
import '../../entity_links/domain/entity_link.dart';
import '../../entity_links/domain/entity_link_repository.dart';
import '../domain/note_repository.dart';
import '../domain/wikilink.dart';

/// Resolves every `[[Title]]` in [content] against existing notes and
/// rewrites this note's outgoing links to match exactly. Titles that don't
/// resolve to a note are simply not linked — the editor's preview offers
/// "create note" for those instead of silently creating one here.
Future<void> syncNoteWikilinks({
  required NoteRepository noteRepository,
  required EntityLinkRepository entityLinkRepository,
  required String campaignId,
  required String noteId,
  required String content,
  Future<EntityRef?> Function(String)? resolveTitle,
}) async {
  final targets = <EntityRef>[];
  for (final title in extractWikilinkTitles(content)) {
    if (resolveTitle != null) {
      final target = await resolveTitle(title);
      if (target != null &&
          !(target.type == EntityTypes.note && target.id == noteId)) {
        targets.add(target);
      }
      continue;
    }
    final match = await noteRepository.findByTitle(campaignId, title);
    if (match != null && match.id != noteId) {
      targets.add(EntityRef(EntityTypes.note, match.id));
    }
  }

  await entityLinkRepository.replaceLinksFrom(
    campaignId: campaignId,
    sourceType: EntityTypes.note,
    sourceId: noteId,
    targets: targets,
    relationLabel: 'wikilink',
  );
}
