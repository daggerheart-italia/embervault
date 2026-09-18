import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// Generic polymorphic relationship between two entities identified by
/// (`type`, `id`) pairs — see `EntityTypes` for the allowed type strings.
///
/// This is the backbone for backlinks and the future Graph View. It
/// intentionally has no foreign keys into the concrete entity tables:
/// entities can be of any current or future type, at the cost of relying on
/// application-level validation instead of DB constraints.
@DataClassName('EntityLink')
class EntityLinks extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get sourceType => text()();
  TextColumn get sourceId => text()();
  TextColumn get targetType => text()();
  TextColumn get targetId => text()();
  TextColumn get relationLabel => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {sourceType, sourceId, targetType, targetId},
  ];
}
