import 'package:flutter/foundation.dart';

@immutable
class Character {
  const Character({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.className,
    required this.level,
    required this.hp,
    required this.hpMax,
    required this.stress,
    required this.stressMax,
    required this.armor,
    required this.armorMax,
    required this.hope,
    required this.portraitPath,
    required this.notes,
  });

  final String id;
  final String campaignId;
  final String name;
  final String className;
  final int level;
  final int hp;
  final int hpMax;
  final int stress;
  final int stressMax;
  final int armor;
  final int armorMax;
  final int hope;
  final String? portraitPath;
  final String notes;
}
