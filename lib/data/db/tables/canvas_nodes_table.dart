import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';
import 'canvas_boards_table.dart';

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

  /// Nullable for legacy raw inserts; repository writes resolve the Story Canvas.
  TextColumn get boardId => text().nullable().references(
    CanvasBoards,
    #id,
    onDelete: KeyAction.cascade,
  )();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();
  BoolColumn get collapsed => boolean().withDefault(const Constant(false))();
  TextColumn get entityType => text().nullable()();
  TextColumn get entityId => text().nullable()();
  TextColumn get stickyText => text().withDefault(const Constant(''))();

  /// `entity`, `sticky`, `image` or `group` (ADR-014). Derived for rows created
  /// before v12: entity when [entityType] is set, otherwise sticky.
  TextColumn get kind => text().withDefault(const Constant('sticky'))();
  TextColumn get title => text().withDefault(const Constant(''))();

  /// Width/height in canvas units; height 0 means "fit content".
  RealColumn get width => real().withDefault(const Constant(160))();
  RealColumn get height => real().withDefault(const Constant(0))();
  RealColumn get x => real().withDefault(const Constant(0))();
  RealColumn get y => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
