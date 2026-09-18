import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/core_providers.dart';

part 'active_campaign_controller.g.dart';

const _activeCampaignIdKey = 'campaign.activeId';

/// The campaign the GM last opened. Persisted so relaunching the app returns
/// to the same campaign — this is "campaign switching" for Milestone 1;
/// later milestones (Session Mode, etc.) read this to know which campaign
/// they're operating on.
@riverpod
class ActiveCampaignController extends _$ActiveCampaignController {
  @override
  String? build() {
    return ref
        .watch(localSettingsStoreProvider)
        .get<String>(_activeCampaignIdKey);
  }

  Future<void> setActive(String campaignId) async {
    await ref
        .read(localSettingsStoreProvider)
        .set(_activeCampaignIdKey, campaignId);
    state = campaignId;
  }
}
