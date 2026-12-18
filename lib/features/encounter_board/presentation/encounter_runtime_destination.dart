import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/design_system.dart';
import '../data/encounter_board_service.dart';

final _destinationProvider = FutureProvider.autoDispose
    .family<String?, (String, String, bool)>((ref, key) {
      final service = ref.watch(encounterBoardServiceProvider);
      return key.$3
          ? service.groupDestination(key.$1, key.$2)
          : service.instanceDestination(key.$1, key.$2);
    });

/// Runtime links resolve ownership before navigating, including deleted targets.
class EncounterRuntimeDestination extends ConsumerWidget {
  const EncounterRuntimeDestination({
    super.key,
    required this.campaignId,
    required this.targetId,
    this.group = false,
  });
  final String campaignId, targetId;
  final bool group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return AppScaffold(
      body: ref
          .watch(_destinationProvider((campaignId, targetId, group)))
          .when(
            loading: () => AppLoadingState(label: l.loadingEllipsis),
            error: (_, _) => AppEmptyState(
              icon: Icons.error_outline,
              title: l.encounterBoardActionFailed,
            ),
            data: (destination) {
              if (destination == null) {
                return AppEmptyState(
                  icon: Icons.find_in_page_outlined,
                  title: l.workspaceNotFound,
                );
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) context.replace(destination);
              });
              return AppLoadingState(label: l.loadingEllipsis);
            },
          ),
    );
  }
}
