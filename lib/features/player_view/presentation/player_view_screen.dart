import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../characters/data/character_providers.dart';
import '../../characters/domain/character.dart';

/// A read-only projection of a campaign's characters — no edit controls,
/// no GM-only information (no notes field, nothing an adversary/encounter
/// screen would expose). Meant to be put on a second monitor or shared
/// screen for players to glance at during a session.
///
/// This is deliberately still a same-window route rather than a separate
/// OS window: real multi-window support needs a dedicated package and is
/// out of scope for what's "groundwork" here — see ADR-007. A GM opens
/// this screen and moves the app window to a second display themselves.
class PlayerViewScreen extends ConsumerWidget {
  const PlayerViewScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final charactersAsync = ref.watch(
      charactersForCampaignProvider(campaignId),
    );

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.playerViewTitle)),
      body: charactersAsync.when(
        loading: () => AppLoadingState(label: l10n.loadingEllipsis),
        error: (error, stackTrace) => Center(child: Text('$error')),
        data: (characters) {
          if (characters.isEmpty) {
            return Center(child: Text(l10n.noCharactersYet));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 240,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: characters.length,
            itemBuilder: (context, index) =>
                _PlayerCharacterCard(character: characters[index]),
          );
        },
      ),
    );
  }
}

class _PlayerCharacterCard extends StatelessWidget {
  const _PlayerCharacterCard({required this.character});

  final Character character;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(character.name, style: theme.textTheme.titleMedium),
            Text(
              character.className.isEmpty
                  ? l10n.levelLine(character.level)
                  : l10n.classAndLevelLine(
                      character.className,
                      character.level,
                    ),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            _StatBar(
              label: l10n.hpLabel,
              value: character.hp,
              max: character.hpMax,
              color: theme.colorScheme.error,
            ),
            _StatBar(
              label: l10n.stressLabel,
              value: character.stress,
              max: character.stressMax,
              color: theme.colorScheme.tertiary,
            ),
            _StatBar(
              label: l10n.armorLabel,
              value: character.armor,
              max: character.armorMax,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.favorite_border,
                  size: 16,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 4),
                Text('${l10n.hopeLabel}: ${character.hope}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  const _StatBar({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: max == 0 ? 0 : value / max,
                minHeight: 8,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$value/$max', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
