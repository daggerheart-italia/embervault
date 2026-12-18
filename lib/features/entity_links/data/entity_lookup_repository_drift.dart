import 'package:drift/drift.dart';
import '../../../data/db/app_database.dart' as db;
import '../domain/entity_lookup.dart';
import '../domain/entity_link.dart';

class EntityLookupRepositoryDrift {
  EntityLookupRepositoryDrift(this._db, {this.locale = 'en'});
  final db.AppDatabase _db;
  final String locale;
  _LookupSource? _source(String type) => switch (type) {
    'campaign' => _LookupSource(
      'SELECT r.name, r.id AS campaign_id, r.description, r.banner_image_path AS thumbnail FROM campaigns r WHERE r.id = ?',
      {_db.campaigns},
    ),
    'note' => _LookupSource(
      'SELECT r.title AS name, r.campaign_id, r.content_markdown AS description, NULL AS thumbnail FROM notes r WHERE r.id = ? AND r.deleted_at IS NULL',
      {_db.notes},
    ),
    'character' => _LookupSource(
      'SELECT r.name, r.campaign_id, r.notes AS description, r.portrait_path AS thumbnail FROM characters r WHERE r.id = ?',
      {_db.characters},
    ),
    'encounter' => _LookupSource(
      'SELECT r.name, r.campaign_id, r.description, NULL AS thumbnail FROM encounters r WHERE r.id = ?',
      {_db.encounters},
    ),
    'encounterAdversary' => _LookupSource(
      '''SELECT coalesce(nullif(a.custom_name, ''), t.name, r.name) AS name,
      e.campaign_id, coalesce(t.description, r.description) AS description,
      NULL AS thumbnail FROM encounter_adversaries a
      JOIN encounters e ON e.id = a.encounter_id
      JOIN adversaries r ON r.id = a.adversary_id
      LEFT JOIN adversary_translations t ON t.adversary_id = r.id AND t.locale = ?
      WHERE a.id = ?''',
      {
        _db.encounterAdversaries,
        _db.encounters,
        _db.adversaries,
        _db.adversaryTranslations,
      },
      localized: true,
    ),
    'encounterMinionGroup' => _LookupSource(
      '''SELECT g.title AS name, e.campaign_id, '' AS description,
      NULL AS thumbnail FROM encounter_minion_groups g
      JOIN encounters e ON e.id = g.encounter_id WHERE g.id = ?''',
      {_db.encounterMinionGroups, _db.encounters},
    ),
    'npc' || 'location' || 'faction' => _LookupSource(
      "SELECT r.name, r.campaign_id, r.description, NULL AS thumbnail FROM world_entries r WHERE r.id = ? AND r.deleted_at IS NULL AND r.kind = '${type == 'location' ? 'place' : type}'",
      {_db.worldEntries},
    ),
    'srdReference' => _LookupSource(
      "SELECT r.name, NULL AS campaign_id, coalesce(json_extract(r.data_json, '\$.description'), json_extract(r.data_json, '\$.text'), '') AS description, NULL AS thumbnail, r.category FROM srd_reference_entries r WHERE r.id = ?",
      {_db.srdReferenceEntries},
    ),
    'adversary' => _LookupSource(
      '''SELECT coalesce(t.name, r.name) AS name, r.campaign_id,
      coalesce(t.description, r.description) AS description, NULL AS thumbnail FROM adversaries r
      LEFT JOIN adversary_translations t ON t.adversary_id = r.id AND t.locale = ? WHERE r.id = ?''',
      {_db.adversaries, _db.adversaryTranslations},
      localized: true,
    ),
    'environment' => _LookupSource(
      '''SELECT coalesce(t.name, r.name) AS name, r.campaign_id,
      coalesce(t.description, r.description) AS description, NULL AS thumbnail FROM environments r
      LEFT JOIN environment_translations t ON t.environment_id = r.id AND t.locale = ? WHERE r.id = ?''',
      {_db.environments, _db.environmentTranslations},
      localized: true,
    ),
    _ => null,
  };
  EntityLookup? _map(List<QueryRow> rows, String type) {
    if (rows.isEmpty) return null;
    final row = rows.first;
    return EntityLookup(
      name: row.read<String>('name'),
      campaignId: row.readNullable<String>('campaign_id'),
      description: row.read<String>('description'),
      thumbnailPath: row.readNullable<String>('thumbnail'),
      category: type == 'srdReference' ? row.read<String>('category') : null,
    );
  }

  Future<EntityLookup?> lookup(String type, String id) async {
    final source = _source(type);
    if (source == null) return null;
    return _map(
      await _db
          .customSelect(
            source.sql,
            variables: [
              if (source.localized) Variable.withString(locale),
              Variable.withString(id),
            ],
          )
          .get(),
      type,
    );
  }

  Stream<EntityLookup?> watch(String type, String id) {
    final source = _source(type);
    if (source == null) return Stream.value(null);
    return _db
        .customSelect(
          source.sql,
          variables: [
            if (source.localized) Variable.withString(locale),
            Variable.withString(id),
          ],
          readsFrom: source.tables,
        )
        .watch()
        .map((rows) => _map(rows, type));
  }

  /// Note titles retain priority; existing world and campaign entities can
  /// also be targets of an ordinary [[Title]] link.
  Future<EntityRef?> findByTitle(String campaignId, String title) async {
    final rows = await _db
        .customSelect(
          '''
      SELECT id, 'note' AS type, 0 AS priority FROM notes WHERE campaign_id = ? AND deleted_at IS NULL AND title = ? COLLATE NOCASE
      UNION ALL SELECT id, CASE kind WHEN 'place' THEN 'location' ELSE kind END, 1 FROM world_entries WHERE campaign_id = ? AND deleted_at IS NULL AND name = ? COLLATE NOCASE
      UNION ALL SELECT id, 'character', 2 FROM characters WHERE campaign_id = ? AND name = ? COLLATE NOCASE
      UNION ALL SELECT id, 'encounter', 3 FROM encounters WHERE campaign_id = ? AND name = ? COLLATE NOCASE
      ORDER BY priority, id LIMIT 1
    ''',
          variables: [
            for (var i = 0; i < 4; i++) ...[
              Variable.withString(campaignId),
              Variable.withString(title.trim()),
            ],
          ],
        )
        .get();
    return rows.isEmpty
        ? null
        : EntityRef(
            rows.first.read<String>('type'),
            rows.first.read<String>('id'),
          );
  }
}

class _LookupSource {
  const _LookupSource(this.sql, this.tables, {this.localized = false});
  final String sql;
  final Set<TableInfo> tables;
  final bool localized;
}
