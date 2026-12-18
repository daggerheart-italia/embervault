import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/navigation/root_navigator_key.dart';
import '../../features/campaigns/presentation/campaign_detail_screen.dart';
import '../../features/campaigns/presentation/campaigns_list_screen.dart';
import '../../features/characters/presentation/characters_list_screen.dart';
import '../../features/maps/presentation/map_view_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';
import '../../features/maps/presentation/maps_list_screen.dart';
import '../../features/world/domain/world_entry.dart';
import '../../features/world/presentation/world_entries_screen.dart';
import '../../features/encounters/presentation/encounter_editor_screen.dart';
import '../../features/encounter_board/presentation/encounter_board_screen.dart';
import '../../features/encounter_board/presentation/encounter_builder_screen.dart';
import '../../features/encounter_board/presentation/encounter_runtime_destination.dart';
import '../../features/encounters/presentation/encounters_list_screen.dart';
import '../../features/graph_view/presentation/graph_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/library/presentation/library_entry_screen.dart';
import '../../features/notes/presentation/note_editor_screen.dart';
import '../../features/revisions/presentation/history_screen.dart';
import '../../features/trash/presentation/trash_screen.dart';
import '../../features/notes/presentation/notes_list_screen.dart';
import '../../features/player_view/presentation/player_view_screen.dart';
import '../../features/sessions/presentation/session_mode_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/story_canvas/presentation/story_canvas_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/adaptive_shell.dart';
import '../../features/workspace/presentation/workspace_screen.dart';
import '../../features/workspace/presentation/character_card_screen.dart';
import '../../features/world/presentation/world_card_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/campaigns',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final l10n = AppLocalizations.of(context)!;
          return AdaptiveShell(
            compactNavigation: state.uri.path.endsWith('/workspace'),
            destinations: [
              AdaptiveDestination(
                icon: Icons.auto_stories_outlined,
                selectedIcon: Icons.auto_stories,
                label: l10n.campaignsNavLabel,
              ),
              AdaptiveDestination(
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book,
                label: l10n.libraryNavLabel,
              ),
              AdaptiveDestination(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings,
                label: l10n.settingsNavLabel,
              ),
            ],
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: navigationShell.goBranch,
            body: navigationShell,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/campaigns',
                builder: (context, state) => const CampaignsListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => CampaignDetailScreen(
                      campaignId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'workspace',
                        builder: (_, state) => WorkspaceScreen(
                          key: ValueKey(
                            'workspace-${state.pathParameters['id']}',
                          ),
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'trash',
                        builder: (context, state) => TrashScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'history/:ownerType/:ownerId',
                        builder: (context, state) => HistoryScreen(
                          ownerType: state.pathParameters['ownerType']!,
                          ownerId: state.pathParameters['ownerId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'notes',
                        builder: (context, state) => NotesListScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: ':noteId',
                            builder: (context, state) => NoteEditorScreen(
                              campaignId: state.pathParameters['id']!,
                              noteId: state.pathParameters['noteId']!,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'timeline',
                        builder: (context, state) => TimelineScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'maps',
                        builder: (context, state) => MapsListScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: ':mapId',
                            builder: (_, state) => MapViewScreen(
                              campaignId: state.pathParameters['id']!,
                              mapId: state.pathParameters['mapId']!,
                            ),
                          ),
                        ],
                      ),
                      for (final kind in WorldEntryKind.values)
                        GoRoute(
                          path: 'world/${kind.name}',
                          builder: (context, state) => WorldEntriesScreen(
                            campaignId: state.pathParameters['id']!,
                            kind: kind,
                          ),
                          routes: [
                            GoRoute(
                              path: ':entryId',
                              builder: (_, state) => WorldCardScreen(
                                campaignId: state.pathParameters['id']!,
                                kind: kind,
                                entryId: state.pathParameters['entryId']!,
                              ),
                            ),
                          ],
                        ),
                      GoRoute(
                        path: 'characters',
                        builder: (context, state) => CharactersListScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: ':characterId',
                            builder: (_, state) => CharacterCardScreen(
                              campaignId: state.pathParameters['id']!,
                              characterId: state.pathParameters['characterId']!,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'session',
                        builder: (context, state) => SessionModeScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'graph',
                        builder: (context, state) => GraphScreen(
                          campaignId: state.pathParameters['id']!,
                          focusType: state.uri.queryParameters['focusType'],
                          focusId: state.uri.queryParameters['focusId'],
                        ),
                      ),
                      GoRoute(
                        path: 'player-view',
                        builder: (context, state) => PlayerViewScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'canvas',
                        builder: (context, state) => StoryCanvasScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                      ),
                      for (final runtime in [
                        ('instances', false),
                        ('minion-groups', true),
                      ])
                        GoRoute(
                          path: '${runtime.$1}/:targetId',
                          builder: (_, state) => EncounterRuntimeDestination(
                            campaignId: state.pathParameters['id']!,
                            targetId: state.pathParameters['targetId']!,
                            group: runtime.$2,
                          ),
                        ),
                      GoRoute(
                        path: 'encounters',
                        builder: (context, state) => EncountersListScreen(
                          campaignId: state.pathParameters['id']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'build',
                            builder: (_, state) => EncounterBuilderScreen(
                              key: ValueKey((
                                'encounter-builder',
                                state.pathParameters['id'],
                                state.uri.queryParameters['draft'],
                              )),
                              campaignId: state.pathParameters['id']!,
                              draftId: state.uri.queryParameters['draft'],
                            ),
                          ),
                          GoRoute(
                            path: ':encounterId/board',
                            builder: (_, state) => EncounterBoardScreen(
                              campaignId: state.pathParameters['id']!,
                              encounterId: state.pathParameters['encounterId']!,
                              focusEntityId:
                                  state.uri.queryParameters['focusId'],
                            ),
                          ),
                          GoRoute(
                            path: ':encounterId',
                            builder: (context, state) => EncounterEditorScreen(
                              campaignId: state.pathParameters['id']!,
                              encounterId: state.pathParameters['encounterId']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  for (final entry in [
                    ('adversaries', 'adversary'),
                    ('environments', 'environment'),
                    ('reference', 'srdReference'),
                  ])
                    GoRoute(
                      path: '${entry.$1}/:entryId',
                      builder: (_, state) => LibraryEntryScreen(
                        type: entry.$2,
                        entryId: state.pathParameters['entryId']!,
                      ),
                    ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
