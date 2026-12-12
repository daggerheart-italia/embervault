import 'package:embervault/core/storage/settings_store.dart';

/// In-memory [SettingsStore] for widget/unit tests, avoiding real file I/O.
///
/// Defaults to English already chosen and the first-run tour already seen, so
/// tests exercise the app itself rather than first-launch dialogs; pass an
/// empty map to test those specifically.
class FakeLocalSettingsStore implements SettingsStore {
  FakeLocalSettingsStore({Map<String, dynamic>? initialValues})
    : _values =
          initialValues ?? {'app.languageCode': 'en', 'onboarding.seen': true};

  final Map<String, dynamic> _values;

  @override
  T? get<T>(String key) => _values[key] as T?;

  @override
  Future<void> set(String key, Object? value) async {
    _values[key] = value;
  }
}
