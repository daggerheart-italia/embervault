import 'character.dart';

enum CharacterStat { hp, stress, armor, hope }

abstract class CharacterRepository {
  Stream<List<Character>> watchAllForCampaign(String campaignId);

  Stream<Character?> watchById(String id);

  Future<Character> create({
    required String campaignId,
    required String name,
    String className = '',
    int level = 1,
    int hpMax = 0,
    int stressMax = 0,
    int armorMax = 0,
    int hope = 0,
  });

  /// Edits the character sheet (name/class/level/max values). Does not
  /// touch current hp/stress/armor/hope — use [adjustStat] for those, so
  /// Session Mode taps never race with sheet edits.
  Future<void> update(
    String id, {
    String? name,
    String? className,
    int? level,
    int? hpMax,
    int? stressMax,
    int? armorMax,
    String? notes,
  });

  /// Adjusts a live stat by [delta], clamped to `0..max` for hp/stress/armor
  /// (armor has no max column check beyond its own `armorMax`) and `0..99`
  /// for hope (Daggerheart doesn't cap Hope; Embervault picks a generous,
  /// rules-agnostic ceiling just to keep the UI sane).
  Future<void> adjustStat(String id, CharacterStat stat, int delta);

  Future<void> delete(String id);
}
