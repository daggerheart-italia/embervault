import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// A player character. HP/Stress/Armor are tracked as (current, max) pairs
/// so Session Mode can adjust `current` with a single tap without touching
/// the character's sheet values.
@DataClassName('Character')
class Characters extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get className => text().withDefault(const Constant(''))();
  IntColumn get level => integer().withDefault(const Constant(1))();
  IntColumn get hp => integer().withDefault(const Constant(0))();
  IntColumn get hpMax => integer().withDefault(const Constant(0))();
  IntColumn get stress => integer().withDefault(const Constant(0))();
  IntColumn get stressMax => integer().withDefault(const Constant(0))();
  IntColumn get armor => integer().withDefault(const Constant(0))();
  IntColumn get armorMax => integer().withDefault(const Constant(0))();
  IntColumn get hope => integer().withDefault(const Constant(0))();
  TextColumn get portraitPath => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
