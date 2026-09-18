import 'package:flutter/foundation.dart';

import '../../../shared/models/feat.dart';

enum EnvironmentSource { builtin, homebrew }

@immutable
class Environment {
  const Environment({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.tier,
    required this.type,
    required this.description,
    required this.impulses,
    required this.difficulty,
    required this.potentialAdversaries,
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
  final String type;
  final String description;
  final String impulses;

  /// Free text — the SRD mixes plain numbers with things like "Special
  /// (see 'Relative Strength')".
  final String difficulty;
  final String potentialAdversaries;
  final List<Feat> feats;
  final EnvironmentSource source;
  final bool isFavorite;
}
