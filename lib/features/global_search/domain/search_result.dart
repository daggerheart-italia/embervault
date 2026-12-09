/// One match from [GlobalSearchRepository.search] — enough to render a row
/// in the command palette and to navigate straight to the source screen.
enum SearchResultType {
  campaign,
  note,
  character,
  encounter,
  adversary,
  environment,
  npc,
  location,
  faction,
  srdReference,
}

class SearchResult {
  const SearchResult({
    required this.type,
    required this.id,
    required this.campaignId,
    required this.title,
    required this.subtitle,
  });

  final SearchResultType type;
  final String id;

  /// Owning campaign id — equal to [id] itself for [SearchResultType.campaign].
  final String campaignId;
  final String title;
  final String subtitle;
}
