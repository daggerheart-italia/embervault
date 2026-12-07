import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../campaigns/data/campaign_providers.dart';
import '../../campaigns/presentation/fear_tracker_card.dart';
import '../../characters/data/character_providers.dart';
import '../../characters/presentation/character_tracker_card.dart';
import '../../countdowns/data/countdown_providers.dart';
import '../../countdowns/presentation/countdown_card.dart';
import '../../countdowns/presentation/countdown_form_dialog.dart';
import '../../notes/data/note_providers.dart';
import '../data/session_providers.dart';
import '../domain/session.dart';

class SessionModeScreen extends ConsumerStatefulWidget {
  const SessionModeScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<SessionModeScreen> createState() => _SessionModeScreenState();
}

class _SessionModeScreenState extends ConsumerState<SessionModeScreen> {
  final _scratchpadController = TextEditingController();
  Timer? _debounce;
  String? _loadedForSessionId;

  @override
  void dispose() {
    _debounce?.cancel();
    _scratchpadController.dispose();
    super.dispose();
  }

  void _scheduleScratchpadSave(String sessionId) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      ref
          .read(sessionRepositoryProvider)
          .updateScratchpad(sessionId, _scratchpadController.text);
    });
  }

  Future<void> _endSession(Session session) async {
    final l10n = AppLocalizations.of(context)!;
    _debounce?.cancel();
    await ref
        .read(sessionRepositoryProvider)
        .updateScratchpad(session.id, _scratchpadController.text);
    if (!mounted) return;

    final saveAsNote = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.endSessionTitle),
        content: Text(l10n.endSessionContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.endSessionWithoutSaving),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.endSessionSaveAsNote),
          ),
        ],
      ),
    );
    if (saveAsNote == null) return;

    if (saveAsNote && _scratchpadController.text.trim().isNotEmpty) {
      final note = await ref
          .read(noteRepositoryProvider)
          .create(
            campaignId: widget.campaignId,
            title: l10n.sessionRecapNoteTitle(session.number),
          );
      await ref
          .read(noteRepositoryProvider)
          .update(note.id, contentMarkdown: _scratchpadController.text);
    }

    await ref.read(sessionRepositoryProvider).end(session.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sessionAsync = ref.watch(activeSessionProvider(widget.campaignId));
    final campaignAsync = ref.watch(campaignByIdProvider(widget.campaignId));

    return AppScaffold(
      body: sessionAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) => Center(child: Text(error.toString())),
        data: (session) {
          if (session == null) {
            return Center(child: Text(l10n.noActiveSession));
          }
          if (_loadedForSessionId != session.id) {
            _scratchpadController.text = session.scratchpadContent;
            _loadedForSessionId = session.id;
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(l10n.sessionAppBarTitle(session.number)),
                pinned: true,
                actions: [
                  TextButton(
                    onPressed: () => _endSession(session),
                    child: Text(l10n.endSessionAction),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList.list(
                  children: [
                    campaignAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (error, stackTrace) => const SizedBox.shrink(),
                      data: (campaign) => campaign == null
                          ? const SizedBox.shrink()
                          : FearTrackerCard(
                              campaignId: widget.campaignId,
                              fear: campaign.fear,
                            ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.charactersTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    _CharacterTrackers(campaignId: widget.campaignId),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.countdownsTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add),
                          tooltip: l10n.newCountdownTooltip,
                          onPressed: () => showCountdownFormDialog(
                            context,
                            campaignId: widget.campaignId,
                            sessionId: session.id,
                          ),
                        ),
                      ],
                    ),
                    _CountdownList(campaignId: widget.campaignId),
                    const SizedBox(height: 16),
                    Text(
                      l10n.sessionScratchpadTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('sessionScratchpadField'),
                      controller: _scratchpadController,
                      maxLines: 8,
                      minLines: 4,
                      decoration: InputDecoration(
                        hintText: l10n.sessionScratchpadHint,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => _scheduleScratchpadSave(session.id),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CharacterTrackers extends ConsumerWidget {
  const _CharacterTrackers({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final charactersAsync = ref.watch(
      charactersForCampaignProvider(campaignId),
    );
    return charactersAsync.when(
      loading: () => AppLoadingState(label: l10n.loadingEllipsis),
      error: (error, stackTrace) => Text(error.toString()),
      data: (characters) {
        if (characters.isEmpty) {
          return Text(
            l10n.noCharactersYet,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: [
            for (final character in characters)
              CharacterTrackerCard(character: character),
          ],
        );
      },
    );
  }
}

class _CountdownList extends ConsumerWidget {
  const _CountdownList({required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final countdownsAsync = ref.watch(
      countdownsForCampaignProvider(campaignId),
    );
    return countdownsAsync.when(
      loading: () => AppLoadingState(label: l10n.loadingEllipsis),
      error: (error, stackTrace) => Text(error.toString()),
      data: (countdowns) {
        if (countdowns.isEmpty) {
          return Text(
            l10n.noCountdownsYet,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        return Column(
          children: [
            for (final countdown in countdowns)
              CountdownCard(countdown: countdown),
          ],
        );
      },
    );
  }
}
