import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'environments_table.dart';
import 'sessions_table.dart';

enum EncounterStatus { prepared, active, completed }

/// Unlike Adversaries/Environments, Encounters are always campaign-specific
/// — there's no "global library" of encounters to reuse across campaigns.
@DataClassName('Encounter')
class Encounters extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionId => text().nullable().references(
    Sessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get tier => integer().withDefault(const Constant(1))();
  TextColumn get environmentId => text().nullable().references(
    Environments,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get objectives => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get rewards => text().withDefault(const Constant(''))();
  TextColumn get status => textEnum<EncounterStatus>().withDefault(
    Constant(EncounterStatus.prepared.name),
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
