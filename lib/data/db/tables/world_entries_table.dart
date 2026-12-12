import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// NPCs, places and factions share one table; [kind] is the stored name of
/// `WorldEntryKind` (never rename a value without a migration).
@DataClassName('WorldEntryRow')
class WorldEntries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get propertiesJson => text().withDefault(const Constant('[]'))();
  TextColumn get blocksJson => text().withDefault(const Constant('[]'))();

  /// Set when the entry is in the trash; null means active (ADR-015).
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// Hidden from every publishable output: Markdown/HTML exports (ADR-016).
  BoolColumn get gmOnly => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
