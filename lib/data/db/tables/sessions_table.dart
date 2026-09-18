import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'notes_table.dart';

enum SessionStatus { planned, active, completed }

@DataClassName('Session')
class Sessions extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  TextColumn get title => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  TextColumn get status => textEnum<SessionStatus>().withDefault(
    Constant(SessionStatus.planned.name),
  )();
  TextColumn get recapNoteId =>
      text().nullable().references(Notes, #id, onDelete: KeyAction.setNull)();
  TextColumn get scratchpadContent => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
