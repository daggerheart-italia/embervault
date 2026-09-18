import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// A position on a campaign's Story Canvas. Either an entity-backed card
/// (`entityType`/`entityId` set — connections between two such nodes are
/// drawn from the existing `EntityLinks` graph, not duplicated here) or a
/// freeform sticky note (`entityType`/`entityId` null, `text` set) for
/// GM annotations that aren't tied to any real entity.
@DataClassName('CanvasNode')
class CanvasNodes extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get entityType => text().nullable()();
  TextColumn get entityId => text().nullable()();
  TextColumn get stickyText => text().withDefault(const Constant(''))();
  RealColumn get x => real().withDefault(const Constant(0))();
  RealColumn get y => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
