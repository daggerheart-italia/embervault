import 'package:flutter/foundation.dart';

import '../../../shared/models/feat.dart';

enum AdversarySource { builtin, homebrew }

@immutable
class Adversary {
  const Adversary({
    required this.id,
    required this.campaignId,
    required this.name,
    this.originalName = '',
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
    this.sourceBook = 'core',
    this.defaultLocale = 'en',
    this.activeLocale = 'en',
    required this.isFavorite,
    this.isArchived = false,
  });

  final String id;

  /// Null = global library entry; non-null = homebrew scoped to that
  /// campaign.
  final String? campaignId;
  final String name;

  /// The original English name from the SRD, for bilingual search and attribution.
  final String originalName;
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
  final String sourceBook;
  final String defaultLocale;
  final String activeLocale;
  final bool isFavorite;

  /// True when this builtin row was retired from the SRD dataset but is
  /// still referenced by saved content (ADR-008 §4). Hidden from the
  /// library; preserved so existing encounters keep resolving.
  final bool isArchived;
}
