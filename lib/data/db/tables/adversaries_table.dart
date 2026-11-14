import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// `builtin` rows come from the bundled SRD import (ADR-006) and are
/// re-seeded/updated on sync; `homebrew` rows are user-created and never
/// touched by the importer.
enum AdversarySource { builtin, homebrew }

@DataClassName('Adversary')
class Adversaries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();

  /// Null = global library entry, visible from every campaign. Non-null =
  /// homebrew created for that specific campaign.
  TextColumn get campaignId => text().nullable().references(
    Campaigns,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  IntColumn get tier => integer().withDefault(const Constant(1))();

  /// SRD "type" (Solo, Bruiser, Skulk, ...) — free text, not an enum: the
  /// SRD's own role list isn't something Embervault should hardcode.
  TextColumn get role => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get motivesAndTactics => text().withDefault(const Constant(''))();
  IntColumn get difficulty => integer().withDefault(const Constant(0))();
  TextColumn get thresholds => text().withDefault(const Constant(''))();
  IntColumn get hpMax => integer().withDefault(const Constant(0))();
  IntColumn get stressMax => integer().withDefault(const Constant(0))();
  TextColumn get attackModifier => text().withDefault(const Constant(''))();
  TextColumn get attackName => text().withDefault(const Constant(''))();
  TextColumn get attackRange => text().withDefault(const Constant(''))();
  TextColumn get damage => text().withDefault(const Constant(''))();
  TextColumn get experience => text().withDefault(const Constant(''))();

  /// Raw `[{name, text}]` feats array, stored as-is for display — see
  /// ARCHITECTURE.md on generic reference content.
  TextColumn get featsJson => text().withDefault(const Constant('[]'))();
  TextColumn get source => textEnum<AdversarySource>().withDefault(
    Constant(AdversarySource.homebrew.name),
  )();
  TextColumn get sourceBook => text().withDefault(const Constant('core'))();
  TextColumn get defaultLocale => text().withDefault(const Constant('en'))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Soft-retirement flag (ADR-008 §4): a builtin row that is no longer part
  /// of the bundled SRD but is still referenced by a saved encounter or other
  /// entity. It is hidden from the library but preserved so existing
  /// encounters keep resolving.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AdversaryTranslation')
class AdversaryTranslations extends Table {
  TextColumn get adversaryId => text().references(
    Adversaries,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get locale => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get originalName => text().withDefault(const Constant(''))();
  TextColumn get role => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get motivesAndTactics => text().withDefault(const Constant(''))();
  TextColumn get attackName => text().withDefault(const Constant(''))();
  TextColumn get attackRange => text().withDefault(const Constant(''))();
  TextColumn get experience => text().withDefault(const Constant(''))();
  TextColumn get featsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {adversaryId, locale};
}
