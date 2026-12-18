import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/navigation/workspace_scope.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../campaigns/presentation/campaign_detail_screen.dart';
import '../../notes/presentation/notes_list_screen.dart';
import '../../notes/presentation/note_editor_screen.dart';
import '../../characters/presentation/characters_list_screen.dart';
import '../../encounters/presentation/encounters_list_screen.dart';
import '../../encounters/presentation/encounter_editor_screen.dart';
import '../../encounter_board/presentation/encounter_board_screen.dart';
import '../../encounter_board/presentation/encounter_builder_screen.dart';
import '../../encounter_board/presentation/encounter_runtime_destination.dart';
import '../../sessions/presentation/session_mode_screen.dart';
import '../../graph_view/presentation/graph_screen.dart';
import '../../story_canvas/presentation/story_canvas_screen.dart';
import '../../player_view/presentation/player_view_screen.dart';
import '../../world/domain/world_entry.dart';
import '../../world/presentation/world_entries_screen.dart';
import '../../world/presentation/world_card_screen.dart';
import '../../library/presentation/library_entry_screen.dart';
import '../domain/workspace_layout.dart';
import 'character_card_screen.dart';

/// A local route provider deliberately never reports to SystemNavigator. Pane
/// navigation has its own history while the application's workspace URL stays valid.
class _PaneRouteInformation extends RouteInformationProvider
    with ChangeNotifier {
  _PaneRouteInformation(this.input) {
    input.addListener(notifyListeners);
  }
  final RouteInformationProvider input;
  @override
  RouteInformation get value => input.value;
  @override
  void routerReportsNewRouteInformation(
    RouteInformation info, {
    RouteInformationReportingType type = RouteInformationReportingType.none,
  }) {}
  @override
  void dispose() {
    input.removeListener(notifyListeners);
    super.dispose();
  }
}

class WorkspacePane extends StatefulWidget {
  const WorkspacePane({
    super.key,
    required this.campaignId,
    required this.tab,
    required this.title,
    required this.active,
    required this.visible,
    required this.onLocation,
    required this.onFocus,
    required this.onMaximize,
    required this.onClose,
    required this.onOpenBeside,
    required this.activateExisting,
    required this.maximized,
  });
  final String campaignId, title;
  final WorkspaceTab tab;
  final bool active, visible, maximized;
  final void Function(String) onLocation;
  final void Function(String, String) onOpenBeside;
  final bool Function(String) activateExisting;
  final VoidCallback onFocus, onMaximize, onClose;
  @override
  State<WorkspacePane> createState() => _WorkspacePaneState();
}

class _WorkspacePaneState extends State<WorkspacePane> {
  GoRouter? _router;
  _PaneRouteInformation? _information;
  ChildBackButtonDispatcher? _back;
  ThemeData? _retainedTheme;
  MediaQueryData? _retainedMedia;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_router != null) return;
    final id = widget.campaignId;
    _back = Router.of(
      context,
    ).backButtonDispatcher?.createChildBackButtonDispatcher();
    _router = GoRouter(
      initialLocation: widget.tab.location,
      overridePlatformDefaultLocation: true,
      requestFocus: false,
      onEnter: (_, current, next, router) {
        if (mounted &&
            current.uri != next.uri &&
            widget.activateExisting(next.uri.toString())) {
          return const Block.stop();
        }
        return const Allow();
      },
      routes: [
        for (final entry in [
          ('adversaries', 'adversary'),
          ('environments', 'environment'),
          ('reference', 'srdReference'),
        ])
          GoRoute(
            path: '/library/${entry.$1}/:entryId',
            builder: (_, state) => LibraryEntryScreen(
              type: entry.$2,
              entryId: state.pathParameters['entryId']!,
            ),
          ),
        GoRoute(
          path: '/campaigns/:id',
          builder: (_, s) =>
              CampaignDetailScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/notes',
          builder: (_, s) =>
              NotesListScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/notes/:noteId',
          builder: (_, s) => NoteEditorScreen(
            campaignId: s.pathParameters['id']!,
            noteId: s.pathParameters['noteId']!,
          ),
        ),
        GoRoute(
          path: '/campaigns/:id/characters',
          builder: (_, s) =>
              CharactersListScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/characters/:characterId',
          builder: (_, s) => CharacterCardScreen(
            campaignId: s.pathParameters['id']!,
            characterId: s.pathParameters['characterId']!,
          ),
        ),
        GoRoute(
          path: '/campaigns/:id/encounters',
          builder: (_, s) =>
              EncountersListScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/encounters/build',
          builder: (_, s) => EncounterBuilderScreen(
            key: ValueKey((
              'encounter-builder',
              s.pathParameters['id'],
              s.uri.queryParameters['draft'],
            )),
            campaignId: s.pathParameters['id']!,
            draftId: s.uri.queryParameters['draft'],
          ),
        ),
        GoRoute(
          path: '/campaigns/:id/encounters/:encounterId/board',
          builder: (_, s) => EncounterBoardScreen(
            campaignId: s.pathParameters['id']!,
            encounterId: s.pathParameters['encounterId']!,
            focusEntityId: s.uri.queryParameters['focusId'],
          ),
        ),
        for (final runtime in [('instances', false), ('minion-groups', true)])
          GoRoute(
            path: '/campaigns/:id/${runtime.$1}/:targetId',
            builder: (_, s) => EncounterRuntimeDestination(
              campaignId: s.pathParameters['id']!,
              targetId: s.pathParameters['targetId']!,
              group: runtime.$2,
            ),
          ),
        GoRoute(
          path: '/campaigns/:id/encounters/:encounterId',
          builder: (_, s) => EncounterEditorScreen(
            campaignId: s.pathParameters['id']!,
            encounterId: s.pathParameters['encounterId']!,
          ),
        ),
        for (final kind in WorldEntryKind.values) ...[
          GoRoute(
            path: '/campaigns/:id/world/${kind.name}',
            builder: (_, s) => WorldEntriesScreen(
              campaignId: s.pathParameters['id']!,
              kind: kind,
            ),
          ),
          GoRoute(
            path: '/campaigns/:id/world/${kind.name}/:entryId',
            builder: (_, s) => WorldCardScreen(
              campaignId: s.pathParameters['id']!,
              kind: kind,
              entryId: s.pathParameters['entryId']!,
            ),
          ),
        ],
        GoRoute(
          path: '/campaigns/:id/session',
          builder: (_, s) =>
              SessionModeScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/graph',
          builder: (_, s) => GraphScreen(
            campaignId: s.pathParameters['id']!,
            focusType: s.uri.queryParameters['focusType'],
            focusId: s.uri.queryParameters['focusId'],
          ),
        ),
        GoRoute(
          path: '/campaigns/:id/canvas',
          builder: (_, s) =>
              StoryCanvasScreen(campaignId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/campaigns/:id/player-view',
          builder: (_, s) =>
              PlayerViewScreen(campaignId: s.pathParameters['id']!),
        ),
      ],
      redirect: (_, state) {
        if (state.pathParameters['id'] != null &&
            state.pathParameters['id'] != id) {
          return '/campaigns/$id';
        }
        return null;
      },
      errorBuilder: (context, _) => AppScaffold(
        body: AppEmptyState(
          icon: Icons.find_in_page_outlined,
          title: AppLocalizations.of(context)!.workspaceNotFound,
        ),
      ),
    );
    _information = _PaneRouteInformation(_router!.routeInformationProvider);
    _router!.routerDelegate.addListener(_changed);
    if (widget.active) _back?.takePriority();
  }

  void _changed() {
    scheduleMicrotask(() {
      if (!mounted || _router!.routerDelegate.currentConfiguration.isEmpty) {
        return;
      }
      setState(() {});
      widget.onLocation(_router!.state.uri.toString());
    });
  }

  @override
  void didUpdateWidget(WorkspacePane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _back?.takePriority();
    if (widget.tab.location != oldWidget.tab.location &&
        _router!.routerDelegate.currentConfiguration.isNotEmpty &&
        _router!.state.uri.toString() != widget.tab.location) {
      _router!.go(widget.tab.location);
    }
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_changed);
    _information?.dispose();
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (widget.visible || _retainedTheme == null) _retainedTheme = theme;
    if (widget.visible || _retainedMedia == null) {
      _retainedMedia = MediaQuery.of(context);
    }
    final l10n = AppLocalizations.of(context)!;
    return Theme(
      data: _retainedTheme!,
      child: ExcludeFocus(
        excluding: !widget.visible,
        child: Listener(
          onPointerDown: (_) => widget.onFocus(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: widget.active
                    ? theme.colorScheme.primary
                    : theme.dividerColor,
                width: widget.active ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.control),
              child: Column(
                children: [
                  Material(
                    color: theme.colorScheme.surfaceContainerHigh,
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          onPressed: _router!.canPop()
                              ? () => _router!.pop()
                              : null,
                          icon: const Icon(Icons.arrow_back, size: 18),
                        ),
                        Expanded(
                          child: Tooltip(
                            message: widget.title,
                            child: Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: widget.maximized
                              ? l10n.workspaceRestore
                              : l10n.workspaceMaximize,
                          onPressed: widget.onMaximize,
                          icon: Icon(
                            widget.maximized
                                ? Icons.fullscreen_exit
                                : Icons.fullscreen,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.workspaceCloseTab,
                          onPressed: widget.onClose,
                          icon: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => MediaQuery(
                        data: _retainedMedia!.copyWith(
                          size: Size(
                            constraints.maxWidth,
                            constraints.maxHeight,
                          ),
                        ),
                        child: WorkspacePaneScope(
                          openBeside: widget.onOpenBeside,
                          child: Router(
                            routeInformationProvider: _information,
                            routeInformationParser:
                                _router!.routeInformationParser,
                            routerDelegate: _router!.routerDelegate,
                            backButtonDispatcher:
                                widget.active && widget.visible ? _back : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
