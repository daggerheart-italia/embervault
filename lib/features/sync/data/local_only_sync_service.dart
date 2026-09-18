import '../domain/sync_service.dart';
import '../domain/sync_status.dart';

/// The only `SyncService` this app ships with — see ADR-007. Always
/// reports `localOnly`; `connect()` throws so the UI can distinguish "no
/// backend exists yet" from "a backend exists but this call failed."
class LocalOnlySyncService implements SyncService {
  @override
  Stream<SyncStatus> watchStatus() => Stream.value(SyncStatus.localOnly);

  @override
  Future<void> connect() {
    throw UnsupportedError('No sync backend is implemented yet — see ADR-007.');
  }
}
