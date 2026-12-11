import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/database_provider.dart';
import 'attachment_service.dart';

final attachmentServiceProvider = FutureProvider<AttachmentService>((
  ref,
) async {
  final base = await getApplicationSupportDirectory();
  final service = AttachmentService(
    ref.watch(appDatabaseProvider),
    Directory(p.join(base.path, 'attachments')),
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
