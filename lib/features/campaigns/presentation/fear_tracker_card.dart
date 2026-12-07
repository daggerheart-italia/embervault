import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/numeric_stepper.dart';
import '../data/campaign_providers.dart';

/// Fear is a campaign-wide resource (persists across sessions), shown
/// prominently in Session Mode.
class FearTrackerCard extends ConsumerWidget {
  const FearTrackerCard({
    super.key,
    required this.campaignId,
    required this.fear,
  });

  final String campaignId;
  final int fear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(campaignRepositoryProvider);

    return AppCard(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.fearTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            NumericStepper(
              label: '',
              value: fear,
              onDecrement: () => repository.adjustFear(campaignId, -1),
              onIncrement: () => repository.adjustFear(campaignId, 1),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => repository.resetFear(campaignId),
                child: Text(l10n.resetAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
