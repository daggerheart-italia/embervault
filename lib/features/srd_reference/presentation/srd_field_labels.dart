import '../../../l10n/generated/app_localizations.dart';

/// Translated labels for the raw SRD JSON field names (English,
/// snake_case) shown by [SrdReferenceDetail]. The actual game content
/// (names, descriptions, feat text) is translated separately per-locale
/// via the bundled `-it` asset files; this map only covers the *field
/// labels* around that content, so an app running in Italian doesn't show
/// English chrome like "Domain 1:" around already-Italian text.
///
/// Falls back to a humanized version of the raw key for anything not
/// listed here (rare/deeply-nested fields), so an unmapped key never
/// breaks rendering — it's just not translated yet.
String srdFieldLabel(AppLocalizations l10n, String key) => switch (key) {
  'character_description' => l10n.fieldCharacterDescription,
  'clothes' => l10n.fieldClothes,
  'eyes' => l10n.fieldEyes,
  'body' => l10n.fieldBody,
  'skin' => l10n.fieldSkin,
  'attitude' => l10n.fieldAttitude,
  'domain_1' => l10n.fieldDomain1,
  'domain_2' => l10n.fieldDomain2,
  'evasion' => l10n.fieldEvasion,
  'hp' => l10n.hpLabel,
  'items' => l10n.fieldStartingItems,
  'subclass_1' => l10n.fieldSubclass1,
  'subclass_2' => l10n.fieldSubclass2,
  'suggested_traits' => l10n.fieldSuggestedTraits,
  'suggested_primary' => l10n.fieldSuggestedPrimary,
  'suggested_secondary' => l10n.fieldSuggestedSecondary,
  'suggested_armor' => l10n.fieldSuggestedArmor,
  'class_feats' => l10n.fieldClassFeats,
  'backgrounds' => l10n.fieldBackgrounds,
  'feats' => l10n.fieldFeats,
  'foundations' => l10n.fieldFoundations,
  'specializations' => l10n.fieldSpecializations,
  'spellcast_trait' => l10n.fieldSpellcastTrait,
  'level' => l10n.levelLabel,
  'domain' => l10n.categoryDomain,
  'type' => l10n.typeLabel,
  'recall' => l10n.fieldRecall,
  'primary_or_secondary' => l10n.fieldPrimaryOrSecondary,
  'physical_or_magical' => l10n.fieldPhysicalOrMagical,
  'trait' => l10n.fieldTrait,
  'range' => l10n.fieldRange,
  'damage' => l10n.fieldDamage,
  'burden' => l10n.fieldBurden,
  'base_thresholds' => l10n.fieldBaseThresholds,
  'base_score' => l10n.fieldBaseScore,
  'roll' => l10n.fieldRoll,
  'source' => l10n.fieldSource,
  'credits' => l10n.fieldCredits,
  'effect' => l10n.fieldEffect,
  'materials' => l10n.fieldMaterials,
  'actions' => l10n.fieldActions,
  'motives_and_tactics' => l10n.motivesAndTacticsLabel,
  'tier' => l10n.tierLabel,
  _ => _humanize(key),
};

String _humanize(String key) {
  final withSpaces = key.replaceAll('_', ' ');
  return withSpaces[0].toUpperCase() + withSpaces.substring(1);
}
