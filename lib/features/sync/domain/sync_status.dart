/// Where this install stands relative to a (currently nonexistent) sync
/// backend. Only `localOnly` is reachable today — see ADR-007 and
/// `LocalOnlySyncService`. The other values exist so the UI/state shape
/// doesn't need to change again once a real backend lands.
enum SyncStatus { localOnly, connected, syncing, error }
