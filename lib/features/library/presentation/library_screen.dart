import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/command_palette/command_palette.dart';
import '../../adversaries/presentation/adversary_tab.dart';
import '../../campaigns/presentation/active_campaign_controller.dart';
import '../../environments/presentation/environment_tab.dart';
import '../../srd_reference/domain/srd_reference_entry.dart';
import '../../srd_reference/presentation/srd_category_label.dart';
import '../../srd_reference/presentation/srd_category_tab.dart';
import 'library_about_tab.dart';
import '../../../shared/hotkeys/app_shortcut_id.dart';

/// Global library: SRD (builtin) content plus homebrew for whichever
/// campaign is currently active — not scoped to a specific campaign route,
/// since a GM browsing the rulebook isn't necessarily "inside" a campaign.
/// See ADR-006 and ARCHITECTURE.md.
///
/// One flat, scrollable tab bar — Adversaries, Environments, every SRD
/// reference category, then About — rather than nesting a category picker
/// inside a "Reference" tab: a GM reaching for "Weapons" or "Domains"
/// shouldn't have to go through a sub-menu first.
///
/// Tab bodies build lazily (see `_LazyTab`): `TabBarView` normally builds
/// *every* child upfront, which here meant ~14 tabs each opening their own
/// live Drift query simultaneously on first frame — that combination was
/// catastrophically slow in practice (a test that ran in ~1s before this
/// screen existed took minutes after). Only the selected tab (plus any
/// previously-visited ones, kept alive) is ever actually built.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  // Adversaries, Environments, every SRD reference category, About — fixed
  // regardless of which campaign is active, so it's safe to size this once.
  late final TabController _controller = TabController(
    length: 2 + srdReferenceCategories.length + 1,
    vsync: this,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Homebrew merges in for whichever campaign is active; with none active
    // yet, an empty campaignId still safely yields "global entries only"
    // (see AdversaryRepository/EnvironmentRepository — no campaign has an
    // empty id, so the homebrew half of the query simply matches nothing).
    final activeCampaignId = ref.watch(activeCampaignControllerProvider) ?? '';

    final tabs = <(String label, WidgetBuilder builder)>[
      (
        l10n.adversariesTabLabel,
        (_) => AdversaryTab(campaignId: activeCampaignId),
      ),
      (
        l10n.environmentsTabLabel,
        (_) => EnvironmentTab(campaignId: activeCampaignId),
      ),
      for (final category in srdReferenceCategories)
        (
          srdCategoryLabel(l10n, category),
          (_) => SrdCategoryTab(category: category),
        ),
      (l10n.aboutTabLabel, (_) => const LibraryAboutTab()),
    ];

    return AppScaffold(
      appBar: AppBar(
        title: Text(l10n.libraryTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: withShortcutHint(
              l10n.commandPaletteTooltip,
              AppShortcutId.commandPalette,
            ),
            onPressed: () => showCommandPalette(context),
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [for (final tab in tabs) Tab(text: tab.$1)],
        ),
      ),
      body: TabBarView(
        controller: _controller,
        children: [
          for (var i = 0; i < tabs.length; i++)
            _LazyTab(index: i, controller: _controller, builder: tabs[i].$2),
        ],
      ),
    );
  }
}

/// Defers building [builder] until tab [index] is selected for the first
/// time, then keeps it alive (so switching away and back doesn't lose
/// scroll position/search text) — see `LibraryScreen` for why this matters.
class _LazyTab extends StatefulWidget {
  const _LazyTab({
    required this.index,
    required this.controller,
    required this.builder,
  });

  final int index;
  final TabController controller;
  final WidgetBuilder builder;

  @override
  State<_LazyTab> createState() => _LazyTabState();
}

class _LazyTabState extends State<_LazyTab> with AutomaticKeepAliveClientMixin {
  late bool _built = widget.controller.index == widget.index;

  @override
  bool get wantKeepAlive => _built;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() {
    if (!_built && widget.controller.index == widget.index) {
      setState(() => _built = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required by AutomaticKeepAliveClientMixin
    return _built ? widget.builder(context) : const SizedBox.shrink();
  }
}
