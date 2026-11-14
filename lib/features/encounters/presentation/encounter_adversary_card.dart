import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/entity_types.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/numeric_stepper.dart';
import '../../notes/presentation/entity_tags_editor.dart';
import '../../settings/presentation/locale_controller.dart';
import '../data/encounter_providers.dart';
import '../domain/encounter.dart';

/// Live tracker for one adversary instance in an Active Encounter — every
/// stat is one tap away, matching the brief's "Damage/Heal/Stress/Defeated"
/// mockup. Conditions reuse the generic tag system (`EntityTagsEditor`
/// against `EntityTypes.encounterAdversary`), same as Character conditions.
class EncounterAdversaryCard extends ConsumerWidget {
  const EncounterAdversaryCard({
    super.key,
    required this.campaignId,
    required this.adversary,
  });

  final String campaignId;
  final EncounterAdversaryView adversary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(encounterRepositoryProvider);
    final locale = ref.watch(activeLocaleCodeProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    adversary.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      decoration: adversary.isDefeated
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_outlined),
                  tooltip: l10n.duplicateAction,
                  onPressed: () =>
                      repository.duplicateAdversary(adversary.id, locale: locale),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.removeAction,
                  onPressed: () => repository.removeAdversary(adversary.id),
                ),
              ],
            ),
            NumericStepper(
              label: l10n.hpLabel,
              value: adversary.currentHp,
              max: adversary.hpMax,
              onDecrement: () => repository.adjustStat(
                adversary.id,
                EncounterAdversaryStat.hp,
                -1,
              ),
              onIncrement: () => repository.adjustStat(
                adversary.id,
                EncounterAdversaryStat.hp,
                1,
              ),
            ),
            NumericStepper(
              label: l10n.stressLabel,
              value: adversary.currentStress,
              max: adversary.stressMax,
              onDecrement: () => repository.adjustStat(
                adversary.id,
                EncounterAdversaryStat.stress,
                -1,
              ),
              onIncrement: () => repository.adjustStat(
                adversary.id,
                EncounterAdversaryStat.stress,
                1,
              ),
            ),
            const SizedBox(height: 4),
            EntityTagsEditor(
              campaignId: campaignId,
              entityType: EntityTypes.encounterAdversary,
              entityId: adversary.id,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: FilterChip(
                label: Text(l10n.defeatedLabel),
                selected: adversary.isDefeated,
                showCheckmark: false,
                onSelected: (value) =>
                    repository.setDefeated(adversary.id, value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
