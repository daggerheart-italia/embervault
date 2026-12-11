import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/attachment_providers.dart';
import '../data/attachment_service.dart';

/// Shows the current image for an owner/role at a fixed [aspectRatio], with
/// choose (crop to that ratio) and remove actions.
class AttachmentPicker extends ConsumerWidget {
  const AttachmentPicker({
    super.key,
    required this.campaignId,
    required this.ownerType,
    required this.ownerId,
    required this.role,
    required this.aspectRatio,
    this.width = 240,
  });

  final String campaignId, ownerType, ownerId, role;
  final double aspectRatio, width;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final service = await ref.read(attachmentServiceProvider.future);
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: attachmentExtensions.toList(),
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null) return;
    final bytes = await File(path).readAsBytes();
    if (!context.mounted) return;
    try {
      final cropped = await showDialog<Uint8List>(
        context: context,
        builder: (_) =>
            AttachmentCropDialog(bytes: bytes, aspectRatio: aspectRatio),
      );
      if (cropped == null) return;
      await service.put(
        campaignId: campaignId,
        ownerType: ownerType,
        ownerId: ownerId,
        role: role,
        // The crop is re-encoded as PNG; GIF/WebP lose animation by design.
        extension: 'png',
        bytes: cropped,
      );
    } on InvalidAttachmentException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.attachmentInvalid)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final key = (ownerType: ownerType, ownerId: ownerId, role: role);
    final row = ref.watch(attachmentProvider(key)).value;
    final service = ref.watch(attachmentServiceProvider).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: width,
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: row == null || service == null
                  ? ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.image_outlined),
                    )
                  : Image.file(
                      service.fileOf(row),
                      key: ValueKey(row.id),
                      fit: BoxFit.cover,
                      cacheWidth: (width * 2).round(),
                    ),
            ),
          ),
        ),
        Row(
          children: [
            TextButton.icon(
              onPressed: () => _choose(context, ref),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(l10n.attachmentChoose),
            ),
            if (row != null)
              IconButton(
                tooltip: l10n.attachmentRemove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async => (await ref.read(
                  attachmentServiceProvider.future,
                )).remove(ownerType, ownerId, role),
              ),
          ],
        ),
      ],
    );
  }
}

/// Pan/zoom the image under a fixed-ratio frame; the framed area is captured
/// with a [RepaintBoundary] so no cropping dependency is needed.
@visibleForTesting
class AttachmentCropDialog extends StatefulWidget {
  const AttachmentCropDialog({required this.bytes, required this.aspectRatio});
  final Uint8List bytes;
  final double aspectRatio;

  @override
  State<AttachmentCropDialog> createState() => _AttachmentCropDialogState();
}

class _AttachmentCropDialogState extends State<AttachmentCropDialog> {
  final _boundary = GlobalKey();

  Future<void> _confirm() async {
    final box =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (mounted) Navigator.pop(context, data!.buffer.asUint8List());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.attachmentCropTitle),
      content: SizedBox(
        width: 420,
        child: AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: RepaintBoundary(
            key: _boundary,
            child: ClipRect(
              child: InteractiveViewer(
                maxScale: 6,
                child: Image.memory(widget.bytes, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _confirm, child: Text(l10n.save)),
      ],
    );
  }
}
