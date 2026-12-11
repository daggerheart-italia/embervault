import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/numeric_stepper.dart';
import '../../notes/presentation/entity_tags_editor.dart';
import '../data/character_providers.dart';
import '../domain/character.dart';
import '../domain/character_repository.dart';

/// Live HP/Stress/Armor/Hope tracker for one character, meant for Session
/// Mode: every stat is a single tap away from being adjusted. Conditions
/// reuse the generic tag system (`EntityTagsEditor`) rather than a bespoke
/// conditions model — see ARCHITECTURE.md.
class CharacterTrackerCard extends ConsumerWidget {
  const CharacterTrackerCard({super.key, required this.character});

  final Character character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(characterRepositoryProvider);

    void adjust(CharacterStat stat, int delta) =>
        repository.adjustStat(character.id, stat, delta);

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    character.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    character.className.isEmpty
                        ? l10n.levelLine(character.level)
                        : l10n.classAndLevelLine(
                            character.className,
                            character.level,
                          ),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            NumericStepper(
              label: l10n.hpLabel,
              value: character.hp,
              max: character.hpMax,
              onDecrement: () => adjust(CharacterStat.hp, -1),
              onIncrement: () => adjust(CharacterStat.hp, 1),
            ),
            NumericStepper(
              label: l10n.stressLabel,
              value: character.stress,
              max: character.stressMax,
              onDecrement: () => adjust(CharacterStat.stress, -1),
              onIncrement: () => adjust(CharacterStat.stress, 1),
            ),
            NumericStepper(
              label: l10n.armorLabel,
              value: character.armor,
              max: character.armorMax,
              onDecrement: () => adjust(CharacterStat.armor, -1),
              onIncrement: () => adjust(CharacterStat.armor, 1),
            ),
            NumericStepper(
              label: l10n.hopeLabel,
              value: character.hope,
              onDecrement: () => adjust(CharacterStat.hope, -1),
              onIncrement: () => adjust(CharacterStat.hope, 1),
            ),
            const SizedBox(height: 4),
            EntityTagsEditor(
              campaignId: character.campaignId,
              entityType: EntityTypes.character,
              entityId: character.id,
            ),
          ],
        ),
      ),
    );
  }
}
