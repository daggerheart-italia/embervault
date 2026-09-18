// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's display language. `null` means the user hasn't chosen one yet
/// — that's the signal the root widget uses to show the first-launch
/// language picker instead of the app itself (see `EmbervaultApp`).

@ProviderFor(LocaleController)
final localeControllerProvider = LocaleControllerProvider._();

/// The app's display language. `null` means the user hasn't chosen one yet
/// — that's the signal the root widget uses to show the first-launch
/// language picker instead of the app itself (see `EmbervaultApp`).
final class LocaleControllerProvider
    extends $NotifierProvider<LocaleController, Locale?> {
  /// The app's display language. `null` means the user hasn't chosen one yet
  /// — that's the signal the root widget uses to show the first-launch
  /// language picker instead of the app itself (see `EmbervaultApp`).
  LocaleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeControllerHash();

  @$internal
  @override
  LocaleController create() => LocaleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale?>(value),
    );
  }
}

String _$localeControllerHash() => r'f89631b611afd867b0533982bc4653618983ca0e';

/// The app's display language. `null` means the user hasn't chosen one yet
/// — that's the signal the root widget uses to show the first-launch
/// language picker instead of the app itself (see `EmbervaultApp`).

abstract class _$LocaleController extends $Notifier<Locale?> {
  Locale? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale?, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale?, Locale?>,
              Locale?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
