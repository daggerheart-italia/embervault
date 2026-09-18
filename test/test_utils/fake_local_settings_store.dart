import 'package:embervault/core/storage/settings_store.dart';

/// In-memory [SettingsStore] for widget/unit tests, avoiding real file I/O.
///
/// Defaults to English already chosen, so tests exercise the app itself
/// rather than the first-launch language picker; pass an empty map to test
/// the picker specifically.
class FakeLocalSettingsStore implements SettingsStore {
  FakeLocalSettingsStore({Map<String, dynamic>? initialValues})
    : _values = initialValues ?? {'app.languageCode': 'en'};

  final Map<String, dynamic> _values;

  @override
  T? get<T>(String key) => _values[key] as T?;

  @override
  Future<void> set(String key, Object? value) async {
    _values[key] = value;
  }
}
