import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// A horizontal lane of the campaign timeline.
@DataClassName('TimelineTrackRow')
class TimelineTracks extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();

  /// Index into the palette roles of `mapPinColors` (shared with map pins).
  IntColumn get color => integer().withDefault(const Constant(0))();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// An event on a track. Time is a unit-less day number (ADR-014): there is no
/// calendar. [endDay] null means a single-day event.
@DataClassName('TimelineEventRow')
class TimelineEvents extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get trackId =>
      text().references(TimelineTracks, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get startDay => integer()();
  IntColumn get endDay => integer().nullable()();
  TextColumn get targetType => text().nullable()();
  TextColumn get targetId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
