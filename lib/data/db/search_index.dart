import 'package:drift/drift.dart';

/// A transactional FTS5 index kept current by SQLite triggers, including writes
/// from imports and the SRD seeder. Stable rowid ranges make updates O(log N)
/// instead of scanning an unindexed metadata column for every document.
abstract final class SearchIndex {
  static const table = 'search_documents';
  static Future<void> install(GeneratedDatabase db) async {
    for (final (source, column) in [('notes', 'title'), ('world_entries', 'name'), ('characters', 'name'), ('encounters', 'name')]) {
      await db.customStatement('CREATE INDEX IF NOT EXISTS search_${source}_name ON $source(campaign_id, $column COLLATE NOCASE)');
    }
    await db.customStatement('''CREATE VIRTUAL TABLE $table USING fts5(
      entity_type UNINDEXED, entity_id UNINDEXED, campaign_id UNINDEXED,
      locale UNINDEXED, title, body, subtitle UNINDEXED, canonical_key UNINDEXED,
      tokenize = 'unicode61 remove_diacritics 2', prefix = '2 3 4')''');
    for (var index = 0; index < _sources.length; index++) {
      final source = _sources[index];
      final offset = (index + 1) * 281474976710656;
      final columns = 'rowid, entity_type, entity_id, campaign_id, locale, title, body, subtitle, canonical_key';
      final select = '''SELECT $offset + r.rowid, ${source.type}, ${source.id},
        ${source.campaign}, ${source.locale}, ${source.title}, ${source.body}, ${source.subtitle}, ${source.canonical ?? source.id}
        FROM ${source.table} r''';
      await db.customStatement('INSERT INTO $table ($columns) $select');
      await db.customStatement('''CREATE TRIGGER search_${source.table}_insert AFTER INSERT ON ${source.table}
        BEGIN INSERT INTO $table ($columns) $select WHERE r.rowid = NEW.rowid; END''');
      await db.customStatement('''CREATE TRIGGER search_${source.table}_update AFTER UPDATE ON ${source.table}
        BEGIN DELETE FROM $table WHERE rowid = $offset + OLD.rowid;
          INSERT INTO $table ($columns) $select WHERE r.rowid = NEW.rowid; END''');
      await db.customStatement('''CREATE TRIGGER search_${source.table}_delete AFTER DELETE ON ${source.table}
        BEGIN DELETE FROM $table WHERE rowid = $offset + OLD.rowid; END''');
    }
  }
  static final _sources = [
    const _Source('campaigns', "'campaign'", 'r.id', 'r.id', "''", 'r.name', 'r.description'),
    const _Source('notes', "'note'", 'r.id', 'r.campaign_id', "''", 'r.title', 'r.content_markdown'),
    const _Source('characters', "'character'", 'r.id', 'r.campaign_id', "''", 'r.name', "r.class_name || ' ' || r.notes"),
    const _Source('encounters', "'encounter'", 'r.id', 'r.campaign_id', "''", 'r.name', "r.description || ' ' || r.objectives || ' ' || r.notes || ' ' || r.rewards"),
    const _Source('world_entries', "CASE r.kind WHEN 'place' THEN 'location' ELSE r.kind END", 'r.id', 'r.campaign_id', "''", 'r.name',
      "r.description || ' ' || r.properties_json || ' ' || r.blocks_json", subtitle: 'r.kind'),
    const _Source('srd_reference_entries', "'srdReference'", 'r.id', "''", 'r.locale', 'r.name', 'r.data_json', subtitle: 'r.category',
      canonical: "r.category || '::' || coalesce(nullif(json_extract(r.data_json, '\$.original'), ''), r.name)"),
    const _Source('adversaries', "'adversary'", 'r.id', "coalesce(r.campaign_id, '')", "''", 'r.name',
      "r.description || ' ' || r.role || ' ' || r.feats_json || ' ' || r.attack_name || ' ' || r.damage" , subtitle: 'r.role'),
    const _Source('adversary_translations', "'adversary'", 'r.adversary_id', "coalesce((SELECT campaign_id FROM adversaries WHERE id = r.adversary_id), '')",
      'r.locale', 'r.name', "r.original_name || ' ' || r.description || ' ' || r.role || ' ' || r.motives_and_tactics || ' ' || r.feats_json", subtitle: 'r.role'),
    const _Source('environments', "'environment'", 'r.id', "coalesce(r.campaign_id, '')", "''", 'r.name',
      "r.description || ' ' || r.type || ' ' || r.feats_json", subtitle: 'r.type'),
    const _Source('environment_translations', "'environment'", 'r.environment_id', "coalesce((SELECT campaign_id FROM environments WHERE id = r.environment_id), '')",
      'r.locale', 'r.name', "r.original_name || ' ' || r.description || ' ' || r.type || ' ' || r.impulses || ' ' || r.feats_json", subtitle: 'r.type'),
  ];
  static String? expression(String query) {
    final terms = RegExp(r'[\p{L}\p{N}]+', unicode: true).allMatches(query).map((m) => '"${m.group(0)!}"*').toList();
    return terms.isEmpty ? null : terms.join(' AND ');
  }
}
class _Source {
  const _Source(this.table, this.type, this.id, this.campaign, this.locale, this.title, this.body, {this.subtitle = "''", this.canonical});
  final String table, type, id, campaign, locale, title, body, subtitle;
  final String? canonical;
}
