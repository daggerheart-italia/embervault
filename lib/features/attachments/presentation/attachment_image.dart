import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/attachment_providers.dart';

/// The attachment for an owner/role covering its parent, with a surface-colored
/// scrim so overlaid text stays legible. Empty when there is no image (or the
/// store is unavailable), so callers can always include it.
class AttachmentImage extends ConsumerWidget {
  const AttachmentImage({
    super.key,
    required this.ownerType,
    required this.ownerId,
    required this.role,
    this.cacheWidth = 800,
  });

  final String ownerType, ownerId, role;
  final int cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ref
        .watch(
          attachmentProvider((
            ownerType: ownerType,
            ownerId: ownerId,
            role: role,
          )),
        )
        .value;
    final service = ref.watch(attachmentServiceProvider).value;
    if (row == null || service == null) return const SizedBox.shrink();
    final surface = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          service.fileOf(row),
          key: ValueKey(row.id),
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                surface.withValues(alpha: 0.8),
                surface.withValues(alpha: 0.92),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
