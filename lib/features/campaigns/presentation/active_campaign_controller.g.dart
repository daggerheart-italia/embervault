// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_campaign_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The campaign the GM last opened. Persisted so relaunching the app returns
/// to the same campaign — this is "campaign switching" for Milestone 1;
/// later milestones (Session Mode, etc.) read this to know which campaign
/// they're operating on.

@ProviderFor(ActiveCampaignController)
final activeCampaignControllerProvider = ActiveCampaignControllerProvider._();

/// The campaign the GM last opened. Persisted so relaunching the app returns
/// to the same campaign — this is "campaign switching" for Milestone 1;
/// later milestones (Session Mode, etc.) read this to know which campaign
/// they're operating on.
final class ActiveCampaignControllerProvider
    extends $NotifierProvider<ActiveCampaignController, String?> {
  /// The campaign the GM last opened. Persisted so relaunching the app returns
  /// to the same campaign — this is "campaign switching" for Milestone 1;
  /// later milestones (Session Mode, etc.) read this to know which campaign
  /// they're operating on.
  ActiveCampaignControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeCampaignControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeCampaignControllerHash();

  @$internal
  @override
  ActiveCampaignController create() => ActiveCampaignController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activeCampaignControllerHash() =>
    r'bee6ce158d9d7542e6edb458cf800701d30e32be';

/// The campaign the GM last opened. Persisted so relaunching the app returns
/// to the same campaign — this is "campaign switching" for Milestone 1;
/// later milestones (Session Mode, etc.) read this to know which campaign
/// they're operating on.

abstract class _$ActiveCampaignController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
