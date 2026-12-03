import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'adversaries_table.dart';
import 'campaigns_table.dart';

@DataClassName('Environment')
class Environments extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();

  /// Null = global library entry; non-null = homebrew for that campaign —
  /// same convention as [Adversaries.campaignId].
  TextColumn get campaignId => text().nullable().references(
    Campaigns,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  IntColumn get tier => integer().withDefault(const Constant(1))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get impulses => text().withDefault(const Constant(''))();

  /// Free text: the SRD uses things like "Special (see 'Relative
  /// Strength')" alongside plain numbers, so this isn't a plain int.
  TextColumn get difficulty => text().withDefault(const Constant(''))();
  TextColumn get potentialAdversaries =>
      text().withDefault(const Constant(''))();
  TextColumn get featsJson => text().withDefault(const Constant('[]'))();
  TextColumn get source => textEnum<AdversarySource>().withDefault(
    Constant(AdversarySource.homebrew.name),
  )();
  TextColumn get sourceBook => text().withDefault(const Constant('core'))();
  TextColumn get defaultLocale => text().withDefault(const Constant('en'))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Soft-retirement flag (ADR-008 §4) — see Adversaries.isArchived.
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EnvironmentTranslation')
class EnvironmentTranslations extends Table {
  TextColumn get environmentId => text().references(
    Environments,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get locale => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get originalName => text().withDefault(const Constant(''))();
  TextColumn get type => text().withDefault(const Constant(''))();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get impulses => text().withDefault(const Constant(''))();
  TextColumn get potentialAdversaries =>
      text().withDefault(const Constant(''))();
  TextColumn get featsJson => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {environmentId, locale};
}
