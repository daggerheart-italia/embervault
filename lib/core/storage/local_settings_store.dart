import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../logging/app_logger.dart';
import 'settings_store.dart';

/// Small JSON key-value file used for app-level settings that are not part
/// of the campaign data (window bounds, theme mode, last opened campaign).
///
/// This is deliberately not `shared_preferences`: the app already depends on
/// `path_provider`, and a flat JSON file is trivial to inspect/back up
/// alongside the rest of the app's support directory.
class LocalSettingsStore implements SettingsStore {
  LocalSettingsStore._(this._file, this._values);

  final File _file;
  final Map<String, dynamic> _values;
  Future<void> _writeQueue = Future.value();

  static Future<LocalSettingsStore> load({File? settingsFile}) async {
    final file =
        settingsFile ??
        File(
          p.join(
            (await getApplicationSupportDirectory()).path,
            'settings.json',
          ),
        );

    Map<String, dynamic> values = {};
    if (await file.exists()) {
      try {
        final raw = await file.readAsString();
        values = jsonDecode(raw) as Map<String, dynamic>;
      } catch (error, stackTrace) {
        AppLogger.instance.w(
          'Failed to parse settings.json, starting from empty settings',
          error,
          stackTrace,
        );
      }
    }
    return LocalSettingsStore._(file, values);
  }

  @override
  T? get<T>(String key) => _values[key] as T?;

  @override
  Future<void> set(String key, Object? value) async {
    _values[key] = value;
    await _persist();
  }

  Future<void> _persist() {
    final contents = jsonEncode(_values);
    final operation = _writeQueue.then((_) async {
      await _file.parent.create(recursive: true);
      final temporary = File('${_file.path}.tmp');
      await temporary.writeAsString(contents, flush: true);
      await temporary.rename(_file.path);
    });
    _writeQueue = operation.catchError((Object _) {});
    return operation;
  }
}
