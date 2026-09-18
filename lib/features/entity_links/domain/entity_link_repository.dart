import 'entity_link.dart';

abstract class EntityLinkRepository {
  /// All links pointing *at* (targetType, targetId) — i.e. its backlinks.
  Stream<List<EntityLink>> watchBacklinks(String targetType, String targetId);

  /// All links originating *from* (sourceType, sourceId).
  Stream<List<EntityLink>> watchOutgoingLinks(
    String sourceType,
    String sourceId,
  );

  /// Every link in the campaign — backs the Graph View (global mode) and
  /// the Story Canvas, both of which need the whole graph at once rather
  /// than one entity's neighborhood.
  Stream<List<EntityLink>> watchAllForCampaign(String campaignId);

  /// Replaces every outgoing link from (sourceType, sourceId) *that carries
  /// [relationLabel]* with exactly [targets]. Scoped by label (rather than
  /// replacing all outgoing links unconditionally) so automatically-derived
  /// links (e.g. `[[wikilinks]]`, labeled `'wikilink'`) can be
  /// re-synced on every save without wiping manually-added links, which
  /// carry a different label and are left untouched.
  Future<void> replaceLinksFrom({
    required String campaignId,
    required String sourceType,
    required String sourceId,
    required List<EntityRef> targets,
    String? relationLabel,
  });

  /// Adds one manually-created link (relationLabel `'manual'`) — the
  /// "Link to..." picker's action. A no-op if the link already exists
  /// (the table's unique key on source+target would otherwise throw).
  Future<void> addLink({
    required String campaignId,
    required String sourceType,
    required String sourceId,
    required String targetType,
    required String targetId,
  });

  Future<void> removeLink(String linkId);
}
