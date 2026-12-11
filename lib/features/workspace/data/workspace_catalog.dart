import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../../../data/db/database_provider.dart';
import '../domain/workspace_layout.dart';

final workspaceCatalogProvider = StreamProvider.autoDispose
    .family<List<WorkspaceItem>, String>((ref, campaignId) {
      final db = ref.watch(appDatabaseProvider);
      return db
          .customSelect(
            '''
    SELECT id, 'campaign' AS type, name AS title, description, updated_at FROM campaigns WHERE id = ?
    UNION ALL SELECT id, 'note', title, substr(content_markdown, 1, 160), updated_at FROM notes WHERE campaign_id = ? AND deleted_at IS NULL
    UNION ALL SELECT id, 'character', name, class_name, updated_at FROM characters WHERE campaign_id = ?
    UNION ALL SELECT id, 'encounter', name, substr(description, 1, 160), created_at FROM encounters WHERE campaign_id = ?
    UNION ALL SELECT id, CASE kind WHEN 'place' THEN 'location' ELSE kind END, name, substr(description, 1, 160), updated_at FROM world_entries WHERE campaign_id = ? AND deleted_at IS NULL
    ORDER BY title COLLATE NOCASE
  ''',
            variables: [
              for (var i = 0; i < 5; i++) Variable.withString(campaignId),
            ],
            readsFrom: {
              db.campaigns,
              db.notes,
              db.characters,
              db.encounters,
              db.worldEntries,
            },
          )
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                WorkspaceItem(
                  id: row.read<String>('id'),
                  type: row.read<String>('type'),
                  title: row.read<String>('title'),
                  description: row.read<String>('description'),
                  updatedAt: row.read<int>('updated_at'),
                  location: workspaceLocation(
                    campaignId,
                    row.read<String>('type'),
                    row.read<String>('id'),
                  ),
                ),
              WorkspaceItem(
                id: campaignId,
                type: 'graph',
                title: '',
                location: '/campaigns/$campaignId/graph',
              ),
              WorkspaceItem(
                id: campaignId,
                type: 'canvas',
                title: '',
                location: '/campaigns/$campaignId/canvas',
              ),
              WorkspaceItem(
                id: campaignId,
                type: 'session',
                title: '',
                location: '/campaigns/$campaignId/session',
              ),
            ],
          );
    });

String workspaceLocation(String campaignId, String type, String id) {
  final base = '/campaigns/${Uri.encodeComponent(campaignId)}';
  final entity = Uri.encodeComponent(id);
  return switch (type) {
    'campaign' => base,
    'note' => '$base/notes/$entity',
    'character' => '$base/characters/$entity',
    'encounter' => '$base/encounters/$entity',
    'npc' => '$base/world/npc/$entity',
    'location' => '$base/world/place/$entity',
    'faction' => '$base/world/faction/$entity',
    _ => base,
  };
}
