import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sync/data/sync_providers.dart';
import '../../sync/domain/sync_status.dart';

/// Surfaces the (currently nonexistent) sync backend's status — see
/// ADR-007. Every screen in the app already works fully offline against
/// the local database regardless of what this shows; this card exists so
/// "is my data going anywhere else?" has an honest, visible answer rather
/// than being unanswerable.
class SyncSettingsCard extends ConsumerWidget {
  const SyncSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final status = ref.watch(syncStatusProvider).value ?? SyncStatus.localOnly;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  status == SyncStatus.localOnly
                      ? Icons.cloud_off_outlined
                      : Icons.cloud_done_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(_statusLabel(l10n, status))),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.syncLocalOnlyExplanation,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, SyncStatus status) =>
      switch (status) {
        SyncStatus.localOnly => l10n.syncStatusLocalOnly,
        SyncStatus.connected => l10n.syncStatusConnected,
        SyncStatus.syncing => l10n.syncStatusSyncing,
        SyncStatus.error => l10n.syncStatusError,
      };
}
