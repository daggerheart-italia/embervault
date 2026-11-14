import 'package:flutter/foundation.dart';

import '../../../shared/models/feat.dart';

enum EnvironmentSource { builtin, homebrew }

@immutable
class Environment {
  const Environment({
    required this.id,
    required this.campaignId,
    required this.name,
    this.originalName = '',
    required this.tier,
    required this.type,
    required this.description,
    required this.impulses,
    required this.difficulty,
    required this.potentialAdversaries,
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
  final String type;
  final String description;
  final String impulses;

  /// Free text — the SRD mixes plain numbers with things like "Special
  /// (see 'Relative Strength')".
  final String difficulty;
  final String potentialAdversaries;
  final List<Feat> feats;
  final EnvironmentSource source;
  final String sourceBook;
  final String defaultLocale;
  final String activeLocale;
  final bool isFavorite;

  /// True when this builtin row was retired from the SRD dataset but is
  /// still referenced by saved content (ADR-008 §4). Hidden from the
  /// library; preserved so existing encounters keep resolving.
  final bool isArchived;
}
