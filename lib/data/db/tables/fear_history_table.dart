import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'sessions_table.dart';

/// Optional audit trail for Fear changes (brief: "storico modifiche
/// opzionale"). The current value lives on [Campaigns.fear]; this table is
/// write-only from the app's perspective today — nothing reads it back yet,
/// but it's cheap to record now and awkward to reconstruct later.
@DataClassName('FearHistoryEntry')
class FearHistory extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionId => text().nullable().references(
    Sessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get delta => integer()();
  IntColumn get newValue => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
