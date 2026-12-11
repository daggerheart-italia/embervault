import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'campaigns_table.dart';

/// A campaign map. The base image is an attachment (ownerType `map`, role
/// `base`). Nested maps are deferred (ADR-013).
@DataClassName('MapRow')
class CampaignMaps extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get campaignId =>
      text().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// A pin on a map. [x]/[y] are normalized 0..1 so they survive any image size.
/// [targetType]/[targetId] optionally link to a card.
@DataClassName('MapPinRow')
class MapPins extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get mapId =>
      text().references(CampaignMaps, #id, onDelete: KeyAction.cascade)();
  RealColumn get x => real()();
  RealColumn get y => real()();
  TextColumn get label => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('place'))();

  /// Index into the palette roles of `mapPinColors` (theme-aware, not ARGB).
  IntColumn get color => integer().withDefault(const Constant(0))();
  TextColumn get targetType => text().nullable()();
  TextColumn get targetId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
