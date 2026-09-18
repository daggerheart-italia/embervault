/// Key-value store for app-level settings (window bounds, theme mode, ...).
///
/// Abstracted so tests can supply an in-memory fake instead of touching the
/// real file system via [LocalSettingsStore].
abstract class SettingsStore {
  T? get<T>(String key);
  Future<void> set(String key, Object? value);
}
