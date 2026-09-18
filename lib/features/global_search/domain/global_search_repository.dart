import 'search_result.dart';

/// Cross-campaign, cross-entity search backing the command palette. Scoped
/// deliberately to the entities a GM jumps to mid-session — Campaigns,
/// Notes, Characters, Encounters — not the Library (Adversaries,
/// Environments, SRD reference), which already has its own per-tab search;
/// duplicating that here wasn't worth the added scope. See ARCHITECTURE.md.
abstract class GlobalSearchRepository {
  /// Cross-campaign by default. Pass [campaignId] to scope results to one
  /// campaign (plus global Adversary/Environment library entries) — used by
  /// the "Link to..." entity picker, where linking to something in an
  /// unrelated campaign wouldn't make sense.
  Future<List<SearchResult>> search(
    String query, {
    int limitPerType = 5,
    String? campaignId,
  });
}
