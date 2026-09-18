import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/sync_service.dart';
import '../domain/sync_status.dart';
import 'local_only_sync_service.dart';

final syncServiceProvider = Provider<SyncService>(
  (ref) => LocalOnlySyncService(),
);

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(syncServiceProvider).watchStatus();
});
