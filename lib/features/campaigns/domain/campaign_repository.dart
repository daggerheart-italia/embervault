import 'campaign.dart';

abstract class CampaignRepository {
  Stream<List<CampaignSummary>> watchAllSummaries();

  Stream<Campaign?> watchById(String id);

  Future<Campaign> create({required String name, String description = ''});

  Future<void> update(
    String id, {
    String? name,
    String? description,
    String? bannerImagePath,
  });

  Future<void> delete(String id);

  /// Adds [delta] to the campaign's Fear (clamped to `0..999` — Embervault
  /// doesn't encode any rules-specific cap, see ADR-003 on staying
  /// rules-data-agnostic). Records a [FearHistory] row for [sessionId] if
  /// given.
  Future<void> adjustFear(String campaignId, int delta, {String? sessionId});

  Future<void> resetFear(String campaignId, {String? sessionId});
}
