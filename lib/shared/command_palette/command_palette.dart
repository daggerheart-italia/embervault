import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core_providers.dart';
import '../../features/campaigns/presentation/active_campaign_controller.dart';
import '../../features/global_search/data/global_search_providers.dart';
import '../../features/global_search/domain/search_result.dart';
import '../../l10n/generated/app_localizations.dart';

/// Ctrl+K (Cmd+K on macOS) overlay: empty query shows a short list of
/// global commands, typing searches Campaigns/Notes/Characters/Encounters
/// across every campaign and jumps straight to the match — the "command
/// palette" and "global search" bullets of the Productivity milestone are
/// deliberately the same screen (same pattern as VS Code's palette),
/// rather than two separate UIs for what's fundamentally one "find and go"
/// action.
Future<void> showCommandPalette(BuildContext context) {
  return showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (context) => const _CommandPaletteDialog(),
  );
}

class _StaticCommand {
  const _StaticCommand({
    required this.label,
    required this.icon,
    required this.run,
  });

  final String label;
  final IconData icon;
  final void Function(BuildContext context, WidgetRef ref) run;
}

class _CommandPaletteDialog extends ConsumerStatefulWidget {
  const _CommandPaletteDialog();

  @override
  ConsumerState<_CommandPaletteDialog> createState() =>
      _CommandPaletteDialogState();
}

class _CommandPaletteDialogState extends ConsumerState<_CommandPaletteDialog> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  List<SearchResult> _results = const [];
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _query = value.trim());
    _debounce?.cancel();
    if (_query.isEmpty) {
      setState(() => _results = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      setState(() => _isSearching = true);
      final results = await ref
          .read(globalSearchRepositoryProvider)
          .search(_query);
      if (mounted) {
        setState(() {
          _results = results;
          _isSearching = false;
        });
      }
    });
  }

  List<_StaticCommand> _staticCommands(AppLocalizations l10n) => [
    _StaticCommand(
      label: l10n.commandGoToCampaigns,
      icon: Icons.auto_stories_outlined,
      run: (context, ref) => GoRouter.of(context).go('/campaigns'),
    ),
    _StaticCommand(
      label: l10n.commandGoToLibrary,
      icon: Icons.menu_book_outlined,
      run: (context, ref) => GoRouter.of(context).go('/library'),
    ),
    _StaticCommand(
      label: l10n.commandGoToSettings,
      icon: Icons.settings_outlined,
      run: (context, ref) => GoRouter.of(context).go('/settings'),
    ),
    _StaticCommand(
      label: l10n.commandToggleFullscreen,
      icon: Icons.fullscreen,
      run: (context, ref) =>
          ref.read(appWindowManagerProvider).toggleFullscreen(),
    ),
  ];

  void _runStatic(_StaticCommand command) {
    Navigator.of(context).pop();
    command.run(context, ref);
  }

  void _openResult(SearchResult result) {
    final router = GoRouter.of(context);
    ref
        .read(activeCampaignControllerProvider.notifier)
        .setActive(result.campaignId);
    Navigator.of(context).pop();
    switch (result.type) {
      case SearchResultType.campaign:
        router.go('/campaigns/${result.id}');
      case SearchResultType.note:
        router.go('/campaigns/${result.campaignId}/notes/${result.id}');
      case SearchResultType.character:
        router.go('/campaigns/${result.campaignId}/characters');
      case SearchResultType.encounter:
        router.go('/campaigns/${result.campaignId}/encounters/${result.id}');
      case SearchResultType.adversary:
      case SearchResultType.environment:
        // Not reachable today: the command palette's cross-campaign search
        // (campaignId: null) deliberately doesn't query the Library — see
        // GlobalSearchRepositoryDrift. Kept for exhaustiveness since
        // SearchResultType is shared with the campaign-scoped "Link to..."
        // picker, which does return these.
        router.go('/library');
    }
  }

  IconData _iconFor(SearchResultType type) => switch (type) {
    SearchResultType.campaign => Icons.auto_stories_outlined,
    SearchResultType.note => Icons.description_outlined,
    SearchResultType.character => Icons.person_outline,
    SearchResultType.encounter => Icons.local_fire_department_outlined,
    SearchResultType.adversary => Icons.shield_outlined,
    SearchResultType.environment => Icons.terrain_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showingCommands = _query.isEmpty;
    final commands = showingCommands
        ? _staticCommands(l10n)
        : _staticCommands(l10n)
              .where(
                (c) => c.label.toLowerCase().contains(_query.toLowerCase()),
              )
              .toList();

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      contentPadding: EdgeInsets.zero,
      content: SizedBox(
        width: 520,
        height: 420,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l10n.commandPaletteHint,
                  isDense: true,
                ),
                onChanged: _onChanged,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                children: [
                  for (final command in commands)
                    ListTile(
                      leading: Icon(command.icon),
                      title: Text(command.label),
                      onTap: () => _runStatic(command),
                    ),
                  if (!showingCommands) ...[
                    if (commands.isNotEmpty) const Divider(height: 1),
                    for (final result in _results)
                      ListTile(
                        leading: Icon(_iconFor(result.type)),
                        title: Text(result.title),
                        subtitle: result.subtitle.isEmpty
                            ? null
                            : Text(result.subtitle),
                        onTap: () => _openResult(result),
                      ),
                    if (!_isSearching && _results.isEmpty && commands.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          l10n.noCommandResults,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
