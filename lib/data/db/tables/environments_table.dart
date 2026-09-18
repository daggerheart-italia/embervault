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
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
