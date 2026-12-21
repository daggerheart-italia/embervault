import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/attachments_directory.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/database_provider.dart';
import 'attachment_service.dart';

final attachmentServiceProvider = FutureProvider<AttachmentService>((
  ref,
) async {
  final service = AttachmentService(
    ref.watch(appDatabaseProvider),
    await defaultAttachmentsDirectory(),
  );
  await service.sweepOrphans(); // once per launch
  return service;
});

typedef AttachmentKey = ({String ownerType, String ownerId, String role});

final attachmentProvider = StreamProvider.autoDispose
    .family<AttachmentRow?, AttachmentKey>((ref, k) async* {
      final service = await ref.watch(attachmentServiceProvider.future);
      yield* service.watch(k.ownerType, k.ownerId, k.role);
    });
