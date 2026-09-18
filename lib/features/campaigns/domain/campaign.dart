import 'package:flutter/foundation.dart';

/// Domain-level campaign entity. Deliberately independent from Drift's
/// generated row class (see ADR-001) so the persistence engine can change
/// without touching anything above the repository.
@immutable
class Campaign {
  const Campaign({
    required this.id,
    required this.name,
    required this.description,
    required this.bannerImagePath,
    required this.fear,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String? bannerImagePath;

  /// The GM's banked Fear. Persists across sessions (Daggerheart's Fear is
  /// a campaign-wide resource, not a per-session one) — see
  /// `CampaignRepository.adjustFear`.
  final int fear;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Campaign &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          bannerImagePath == other.bannerImagePath &&
          fear == other.fear &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    bannerImagePath,
    fear,
    createdAt,
    updatedAt,
  );
}

/// A [Campaign] plus the dashboard stats that require joining other tables.
/// Kept separate from [Campaign] so the plain entity stays cheap to build
/// wherever a full summary isn't needed (e.g. the edit form).
@immutable
class CampaignSummary {
  const CampaignSummary({required this.campaign, required this.sessionCount});

  final Campaign campaign;
  final int sessionCount;
}
