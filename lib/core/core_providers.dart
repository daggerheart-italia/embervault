import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/settings_store.dart';
import 'window/app_window_manager.dart';

/// Instances created during app bootstrap (main.dart) and injected here via
/// `ProviderScope(overrides: [...])`, since both require async
/// initialization before the widget tree exists.
final localSettingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('Overridden in main.dart bootstrap'),
);

final appWindowManagerProvider = Provider<AppWindowManager>(
  (ref) => throw UnimplementedError('Overridden in main.dart bootstrap'),
);
