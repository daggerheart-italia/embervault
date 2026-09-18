import 'package:flutter/foundation.dart';

import '../../../shared/models/feat.dart';

enum AdversarySource { builtin, homebrew }

@immutable
class Adversary {
  const Adversary({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.tier,
    required this.role,
    required this.description,
    required this.motivesAndTactics,
    required this.difficulty,
    required this.thresholds,
    required this.hpMax,
    required this.stressMax,
    required this.attackModifier,
    required this.attackName,
    required this.attackRange,
    required this.damage,
    required this.experience,
    required this.feats,
    required this.source,
    required this.isFavorite,
  });

  final String id;

  /// Null = global library entry; non-null = homebrew scoped to that
  /// campaign.
  final String? campaignId;
  final String name;
  final int tier;
  final String role;
  final String description;
  final String motivesAndTactics;
  final int difficulty;
  final String thresholds;
  final int hpMax;
  final int stressMax;
  final String attackModifier;
  final String attackName;
  final String attackRange;
  final String damage;
  final String experience;
  final List<Feat> feats;
  final AdversarySource source;
  final bool isFavorite;
}
