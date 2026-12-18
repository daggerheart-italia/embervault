import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'encounters_table.dart';
import 'encounter_adversaries_table.dart';

/// A campaign Story Canvas or an encounter-owned working area (ADR-018).
@DataClassName('CanvasBoardRow')
class CanvasBoards extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get encounterId => text().nullable().unique().references(
    Encounters,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get viewportJson => text().withDefault(const Constant('{}'))();
  TextColumn get budgetJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {id};
}

/// Members keep their ordinary encounter-instance HP/Stress and conditions.
@DataClassName('EncounterMinionGroupRow')
class EncounterMinionGroups extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get encounterId =>
      text().references(Encounters, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EncounterMinionMemberRow')
class EncounterMinionMembers extends Table {
  TextColumn get groupId => text().references(
    EncounterMinionGroups,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get instanceId => text().references(
    EncounterAdversaries,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {instanceId};
}

/// A committed draft remains consumed even if its encounter is later deleted.
@DataClassName('EncounterBudgetDraftRow')
class EncounterBudgetDrafts extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get payloadJson => text().withDefault(const Constant('{}'))();
  TextColumn get committedEncounterId => text().nullable().references(
    Encounters,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get committedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {id};
}
