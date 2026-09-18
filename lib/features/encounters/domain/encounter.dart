import 'package:flutter/foundation.dart';

enum EncounterStatus { prepared, active, completed }

@immutable
class Encounter {
  const Encounter({
    required this.id,
    required this.campaignId,
    required this.sessionId,
    required this.name,
    required this.description,
    required this.tier,
    required this.environmentId,
    required this.objectives,
    required this.notes,
    required this.rewards,
    required this.status,
  });

  final String id;
  final String campaignId;
  final String? sessionId;
  final String name;
  final String description;
  final int tier;
  final String? environmentId;
  final String objectives;
  final String notes;
  final String rewards;
  final EncounterStatus status;
}

/// One adversary instance within an encounter, with its template's
/// name/role/max-stats already joined in — the presentation layer never
/// needs to separately look up the [Adversary] it came from.
@immutable
class EncounterAdversaryView {
  const EncounterAdversaryView({
    required this.id,
    required this.encounterId,
    required this.adversaryId,
    required this.displayName,
    required this.role,
    required this.hpMax,
    required this.stressMax,
    required this.currentHp,
    required this.currentStress,
    required this.isDefeated,
    required this.sortOrder,
  });

  final String id;
  final String encounterId;
  final String adversaryId;
  final String displayName;
  final String role;
  final int hpMax;
  final int stressMax;
  final int currentHp;
  final int currentStress;
  final bool isDefeated;
  final int sortOrder;
}

enum EncounterAdversaryStat { hp, stress }
