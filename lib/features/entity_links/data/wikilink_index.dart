import '../../../data/db/app_database.dart';
import '../../notes/domain/wikilink.dart';
import '../domain/entity_link.dart';
import 'entity_lookup_repository_drift.dart';
import 'entity_link_repository_drift.dart';

Future<void> syncEntityWikilinks(
  AppDatabase db, {
  required String campaignId,
  required String sourceType,
  required String sourceId,
  required String content,
}) async {
  final lookup = EntityLookupRepositoryDrift(db);
  final targets = <EntityRef>[];
  for (final title in extractWikilinkTitles(content)) {
    final target = await lookup.findByTitle(campaignId, title);
    if (target != null &&
        !(target.type == sourceType && target.id == sourceId) &&
        !targets.any((t) => t.type == target.type && t.id == target.id)) {
      targets.add(target);
    }
  }
  await EntityLinkRepositoryDrift(db).replaceLinksFrom(
    campaignId: campaignId,
    sourceType: sourceType,
    sourceId: sourceId,
    targets: targets,
    relationLabel: 'wikilink',
  );
}
