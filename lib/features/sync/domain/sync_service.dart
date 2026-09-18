import 'sync_status.dart';

/// The seam a future cloud sync backend (and the Player View it would
/// enable) would plug into — see ADR-007. `LocalOnlySyncService` is the
/// only implementation today: this app never talks to a network for
/// campaign data, and every screen already works fully offline against the
/// local database regardless of what this reports.
abstract class SyncService {
  Stream<SyncStatus> watchStatus();

  /// Throws `UnsupportedError` until a real backend exists.
  Future<void> connect();
}
