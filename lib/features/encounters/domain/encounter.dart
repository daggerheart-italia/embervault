import 'package:flutter/foundation.dart';
import "../../../shared/models/feat.dart";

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
    this.feats = const [],
    this.copyIndex = 1,
    this.copyCount = 1,
    this.tier = 1,
    this.difficulty = 0,
    this.thresholds = '',
    this.attackModifier = '',
    this.attackName = '',
    this.attackRange = '',
    this.damage = '',
    this.experience = '',
    this.description = '',
    this.motivesAndTactics = '',
    this.sourceRole = '',
    this.sourceBook = '',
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
  final List<Feat> feats;
  final int tier;
  final int difficulty;
  final String thresholds;
  final String attackModifier;
  final String attackName;
  final String attackRange;
  final String damage;
  final String experience;
  final String description;
  final String motivesAndTactics;

  /// English source role when present, otherwise the template's role. Unlike
  /// [role], it does not change with the active UI language. This is a source
  /// label, not a normalized rules enum; unknown homebrew roles need mapping.
  final String sourceRole;
  final String sourceBook;

  /// 1-based position of this instance among all instances sharing the same
  /// [adversaryId], in sort order, and the total number of such instances.
  /// A single instance has `copyIndex == copyCount == 1`; the UI uses
  /// `copyCount > 1` to decide whether to show a copy badge.
  final int copyIndex;
  final int copyCount;

  // The encounter roster is a shared live query. Value equality lets each
  // board card select its own instance without rebuilding for another one's
  // damage, while still observing translated mechanics and ability edits.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EncounterAdversaryView &&
          id == other.id &&
          encounterId == other.encounterId &&
          adversaryId == other.adversaryId &&
          displayName == other.displayName &&
          role == other.role &&
          hpMax == other.hpMax &&
          stressMax == other.stressMax &&
          currentHp == other.currentHp &&
          currentStress == other.currentStress &&
          isDefeated == other.isDefeated &&
          sortOrder == other.sortOrder &&
          copyIndex == other.copyIndex &&
          copyCount == other.copyCount &&
          tier == other.tier &&
          difficulty == other.difficulty &&
          thresholds == other.thresholds &&
          attackModifier == other.attackModifier &&
          attackName == other.attackName &&
          attackRange == other.attackRange &&
          damage == other.damage &&
          experience == other.experience &&
          description == other.description &&
          motivesAndTactics == other.motivesAndTactics &&
          sourceRole == other.sourceRole &&
          sourceBook == other.sourceBook &&
          _sameFeats(feats, other.feats);

  static bool _sameFeats(List<Feat> a, List<Feat> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index].name != b[index].name || a[index].text != b[index].text) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    encounterId,
    adversaryId,
    displayName,
    role,
    hpMax,
    stressMax,
    currentHp,
    currentStress,
    isDefeated,
    sortOrder,
    copyIndex,
    copyCount,
    tier,
    difficulty,
    thresholds,
    attackModifier,
    attackName,
    attackRange,
    damage,
    experience,
    description,
    motivesAndTactics,
    sourceRole,
    sourceBook,
    Object.hashAll(feats.map((feat) => Object.hash(feat.name, feat.text))),
  ]);
}

enum EncounterAdversaryStat { hp, stress }
