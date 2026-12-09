import 'package:drift/drift.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/search_index.dart';
import '../domain/global_search_repository.dart';
import '../domain/search_result.dart';

class GlobalSearchRepositoryDrift implements GlobalSearchRepository {
  GlobalSearchRepositoryDrift(this._db, {this.locale = 'en'});
  final AppDatabase _db;
  final String locale;
  @override
  Future<List<SearchResult>> search(String query, {int limitPerType = 5, String? campaignId}) async {
    final expression = SearchIndex.expression(query);
    if (expression == null || limitPerType <= 0) return [];
    final types = SearchResultType.values.map((type) => "'${type.name}'").join(',');
    final rows = await _db.customSelect('''
      WITH matches AS MATERIALIZED (
        SELECT search_documents.entity_type, search_documents.entity_id,
          search_documents.campaign_id, search_documents.locale, search_documents.title, search_documents.canonical_key,
          CASE WHEN search_documents.entity_type = 'campaign' THEN ''
            ELSE coalesce(c.name, search_documents.subtitle) END AS display_subtitle,
          bm25(search_documents, 0, 0, 0, 0, 8.0, 1.0, 0, 0) AS score
        FROM search_documents LEFT JOIN campaigns c ON c.id = search_documents.campaign_id
        WHERE search_documents MATCH ? AND search_documents.entity_type IN ($types)
          AND (? IS NULL OR search_documents.campaign_id = ? OR search_documents.campaign_id = '')
          AND (search_documents.entity_type <> 'adversary' OR EXISTS
            (SELECT 1 FROM adversaries a WHERE a.id = search_documents.entity_id AND a.is_archived = 0))
          AND (search_documents.entity_type <> 'environment' OR EXISTS
            (SELECT 1 FROM environments e WHERE e.id = search_documents.entity_id AND e.is_archived = 0))
      ), preferred AS (
        SELECT *, min(score) OVER (PARTITION BY entity_type, canonical_key) AS best_score,
          row_number() OVER (PARTITION BY entity_type, canonical_key
          ORDER BY CASE WHEN locale = ? THEN 0 WHEN locale = '' THEN 1 ELSE 2 END, score) AS translation_rank
        FROM matches
      ), limited AS (
        SELECT *, row_number() OVER (PARTITION BY entity_type ORDER BY best_score, title, entity_id) AS type_rank
        FROM preferred WHERE translation_rank = 1
      ) SELECT limited.*, coalesce(atr.name, etr.name, a.name, e.name, limited.title) AS result_title,
          CASE WHEN limited.campaign_id = '' THEN coalesce(atr.role, etr.type, a.role, e.type, limited.display_subtitle)
            ELSE limited.display_subtitle END AS result_subtitle
        FROM limited
        LEFT JOIN adversaries a ON limited.entity_type = 'adversary' AND a.id = limited.entity_id
        LEFT JOIN adversary_translations atr ON atr.adversary_id = a.id AND atr.locale = ?
        LEFT JOIN environments e ON limited.entity_type = 'environment' AND e.id = limited.entity_id
        LEFT JOIN environment_translations etr ON etr.environment_id = e.id AND etr.locale = ?
        WHERE type_rank <= ? ORDER BY best_score, result_title, limited.entity_id
    ''', variables: [Variable.withString(expression), Variable<String>(campaignId), Variable<String>(campaignId),
      Variable.withString(locale), Variable.withString(locale), Variable.withString(locale), Variable.withInt(limitPerType)]).get();
    return [for (final row in rows) SearchResult(type: SearchResultType.values.byName(row.read<String>('entity_type')),
      id: row.read<String>('entity_id'), campaignId: row.read<String>('campaign_id'),
      title: row.read<String>('result_title'), subtitle: row.read<String>('result_subtitle'))];
  }
}
