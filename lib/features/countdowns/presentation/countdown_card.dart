import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/design_system.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/countdown_providers.dart';
import '../domain/countdown.dart';

class CountdownCard extends ConsumerWidget {
  const CountdownCard({super.key, required this.countdown});

  final Countdown countdown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repository = ref.read(countdownRepositoryProvider);
    final theme = Theme.of(context);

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
                    countdown.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      decoration: countdown.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    countdown.isPinned
                        ? Icons.push_pin
                        : Icons.push_pin_outlined,
                    size: 18,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: countdown.isPinned
                      ? l10n.unpinTooltip
                      : l10n.pinTooltip,
                  onPressed: () =>
                      repository.setPinned(countdown.id, !countdown.isPinned),
                ),
                PopupMenuButton<_Action>(
                  onSelected: (action) => switch (action) {
                    _Action.reset => repository.reset(countdown.id),
                    _Action.complete => repository.setCompleted(
                      countdown.id,
                      !countdown.isCompleted,
                    ),
                    _Action.delete => repository.delete(countdown.id),
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _Action.reset,
                      child: Text(l10n.resetAction),
                    ),
                    PopupMenuItem(
                      value: _Action.complete,
                      child: Text(
                        countdown.isCompleted
                            ? l10n.reopenAction
                            : l10n.completeAction,
                      ),
                    ),
                    PopupMenuItem(
                      value: _Action.delete,
                      child: Text(l10n.delete),
                    ),
                  ],
                ),
              ],
            ),
            if (countdown.type == CountdownType.segmented)
              Wrap(
                spacing: 4,
                children: [
                  for (var i = 0; i < countdown.maxValue; i++)
                    Icon(
                      i < countdown.currentValue
                          ? Icons.circle
                          : Icons.circle_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                ],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => repository.adjust(countdown.id, -1),
                ),
                Text(
                  '${countdown.currentValue}/${countdown.maxValue}',
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => repository.adjust(countdown.id, 1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _Action { reset, complete, delete }
