import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'sessions_table.dart';

/// `timer` is reserved in the schema for a future wall-clock countdown; the
/// UI only offers `numeric`/`segmented` for now (see ARCHITECTURE.md) —
/// adding real-time timers is additive, not a migration.
enum CountdownType { numeric, segmented, timer }

@DataClassName('Countdown')
class Countdowns extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get sessionId => text().nullable().references(
    Sessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get type => textEnum<CountdownType>().withDefault(
    Constant(CountdownType.numeric.name),
  )();
  IntColumn get currentValue => integer().withDefault(const Constant(0))();
  IntColumn get maxValue => integer().withDefault(const Constant(1))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
