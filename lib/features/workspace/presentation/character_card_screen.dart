import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../../characters/data/character_providers.dart';
import '../../characters/presentation/character_tracker_card.dart';
import '../../characters/presentation/character_form_dialog.dart';
import '../../entity_links/presentation/entity_links_section.dart';

class CharacterCardScreen extends ConsumerWidget {
  const CharacterCardScreen({
    super.key,
    required this.campaignId,
    required this.characterId,
  });
  final String campaignId, characterId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(characterByIdProvider(characterId))
        .when(
          loading: () =>
              AppScaffold(body: AppLoadingState(label: l10n.loadingEllipsis)),
          error: (e, _) => AppScaffold(body: Text('$e')),
          data: (character) => AppScaffold(
            appBar: AppBar(
              title: Text(character?.name ?? l10n.charactersTitle),
              actions: [
                if (character != null && character.campaignId == campaignId)
                  IconButton(
                    tooltip: l10n.edit,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () =>
                        showCharacterFormDialog(context, character: character),
                  ),
              ],
            ),
            body: character == null || character.campaignId != campaignId
                ? AppEmptyState(
                    icon: Icons.person_outline,
                    title: l10n.noCharactersYet,
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      CharacterTrackerCard(character: character),
                      EntityLinksSection(
                        campaignId: campaignId,
                        entityType: 'character',
                        entityId: characterId,
                      ),
                    ],
                  ),
          ),
        );
  }
}
