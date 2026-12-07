import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/core_providers.dart';

@immutable
class AppearancePreferences {
  const AppearancePreferences({
    this.mode = ThemeMode.system,
    this.reduceTransparency = false,
  });
  final ThemeMode mode;
  final bool reduceTransparency;
}

final appearanceControllerProvider =
    NotifierProvider<AppearanceController, AppearancePreferences>(
      AppearanceController.new,
    );

class AppearanceController extends Notifier<AppearancePreferences> {
  static const modeKey = 'app.themeMode';
  static const transparencyKey = 'app.reduceTransparency';
  @override
  AppearancePreferences build() {
    final store = ref.watch(localSettingsStoreProvider);
    final raw = store.get<String>(modeKey);
    return AppearancePreferences(
      mode: ThemeMode.values.firstWhere(
        (mode) => mode.name == raw,
        orElse: () => ThemeMode.system,
      ),
      reduceTransparency: store.get<bool>(transparencyKey) ?? false,
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(localSettingsStoreProvider).set(modeKey, mode.name);
    state = AppearancePreferences(
      mode: mode,
      reduceTransparency: state.reduceTransparency,
    );
  }

  Future<void> setReduceTransparency(bool value) async {
    await ref.read(localSettingsStoreProvider).set(transparencyKey, value);
    state = AppearancePreferences(mode: state.mode, reduceTransparency: value);
  }
}
