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
  Future<List<SearchResult>> search(
    String query, {
    int limitPerType = 5,
    String? campaignId,
  }) async {
    final expression = SearchIndex.expression(query);
    if (expression == null || limitPerType <= 0) return [];
    // Bound candidates per type before joining display metadata.
    // There are at most a base document + the supported EN/IT translations.
    final hits = await _searchTypes(expression, campaignId, limitPerType);
    hits.sort((a, b) {
      final score = a.score.compareTo(b.score);
      return score != 0 ? score : a.result.title.compareTo(b.result.title);
    });
    return hits.map((hit) => hit.result).toList();
  }

  Future<List<_Hit>> _searchTypes(
    String expression,
    String? campaignId,
    int limit,
  ) async {
    // Intersect the indexed type token before ranking. Filtering an UNINDEXED
    // type after MATCH would scan every matching document once per category.
    // One statement amortizes preparation/FFI overhead across all categories.
    final variables = <Variable>[];
    final ctes = <String>[];
    for (final type in SearchResultType.values) {
      final archived = switch (type) {
        SearchResultType.adversary =>
          'AND EXISTS (SELECT 1 FROM adversaries a WHERE a.id = entity_id AND a.is_archived = 0)',
        SearchResultType.environment =>
          'AND EXISTS (SELECT 1 FROM environments e WHERE e.id = entity_id AND e.is_archived = 0)',
        _ => '',
      };
      ctes.add('''${type.name}_hits AS MATERIALIZED (
        SELECT entity_type, entity_id, campaign_id, locale, title, subtitle, canonical_key, rank AS score
        FROM search_documents WHERE search_documents MATCH ?
          AND rank MATCH 'bm25(0,0,0,0,8.0,1.0,0,0)'
          AND (? IS NULL OR campaign_id = ? OR campaign_id = '')
          $archived ORDER BY rank LIMIT ? )''');
      variables.addAll([
        Variable.withString(
          'entity_type : "${type.name}" AND {title body} : ($expression)',
        ),
        Variable<String>(campaignId),
        Variable<String>(campaignId),
        Variable.withInt(limit * 6),
      ]);
    }
    variables.addAll([
      Variable.withString(locale),
      Variable.withString(locale),
    ]);
    final rows = await _db.customSelect('''
      WITH ${ctes.join(',')}, candidates AS (
        ${SearchResultType.values.map((type) => 'SELECT * FROM ${type.name}_hits').join(' UNION ALL ')}
      ) SELECT candidates.*, coalesce(atr.name, etr.name, a.name, e.name, candidates.title) AS result_title,
          CASE WHEN candidates.entity_type = 'campaign' THEN ''
            ELSE coalesce(c.name, atr.role, etr.type, a.role, e.type, candidates.subtitle) END AS result_subtitle
        FROM candidates LEFT JOIN campaigns c ON c.id = candidates.campaign_id
        LEFT JOIN adversaries a ON candidates.entity_type = 'adversary' AND a.id = candidates.entity_id
        LEFT JOIN adversary_translations atr ON atr.adversary_id = a.id AND atr.locale = ?
        LEFT JOIN environments e ON candidates.entity_type = 'environment' AND e.id = candidates.entity_id
        LEFT JOIN environment_translations etr ON etr.environment_id = e.id AND etr.locale = ?
        ORDER BY score, candidates.entity_id
    ''', variables: variables).get();
    final seen = <String>{};
    final counts = <SearchResultType, int>{};
    final hits = <_Hit>[];
    for (final row in rows) {
      final type = SearchResultType.values.byName(
        row.read<String>('entity_type'),
      );
      final key = row.read<String>('canonical_key');
      if ((counts[type] ?? 0) >= limit || !seen.add('${type.name}:$key')) {
        continue;
      }
      counts[type] = (counts[type] ?? 0) + 1;
      var id = row.read<String>('entity_id');
      var title = row.read<String>('result_title');
      final subtitle = row.read<String>('result_subtitle');
      if (type == SearchResultType.srdReference &&
          row.read<String>('locale') != locale) {
        final category = row.read<String>('subtitle');
        final original = key.substring(category.length + 2);
        final preferred = await _db
            .customSelect(
              '''SELECT id, name FROM srd_reference_entries
          WHERE locale = ? AND category = ? AND (${SearchIndex.srdNameExpression}) = ? LIMIT 1''',
              variables: [
                Variable.withString(locale),
                Variable.withString(category),
                Variable.withString(original),
              ],
            )
            .get();
        if (preferred.isNotEmpty) {
          id = preferred.first.read<String>('id');
          title = preferred.first.read<String>('name');
        }
      }
      hits.add(
        _Hit(
          SearchResult(
            type: type,
            id: id,
            campaignId: row.read<String>('campaign_id'),
            title: title,
            subtitle: subtitle,
          ),
          row.read<double>('score'),
        ),
      );
    }
    return hits;
  }
}

class _Hit {
  const _Hit(this.result, this.score);
  final SearchResult result;
  final double score;
}
