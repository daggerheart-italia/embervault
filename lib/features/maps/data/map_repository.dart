import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../../attachments/data/attachment_service.dart';

/// Maps and pins. Pin coordinates are clamped to 0..1 here, the single write
/// path, so every caller (UI, import) gets valid positions.
class MapRepository {
  MapRepository(this._db);
  final AppDatabase _db;

  Stream<List<MapRow>> watchMaps(String campaignId) =>
      (_db.select(_db.campaignMaps)
            ..where((t) => t.campaignId.equals(campaignId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Stream<MapRow?> watchMap(String id) => (_db.select(
    _db.campaignMaps,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<MapPinRow>> watchPins(String mapId) =>
      (_db.select(_db.mapPins)..where((t) => t.mapId.equals(mapId))).watch();

  Future<MapRow> createMap(String campaignId, String name) => _db
      .into(_db.campaignMaps)
      .insertReturning(
        CampaignMapsCompanion.insert(campaignId: campaignId, name: name),
      );

  Future<void> renameMap(String id, String name) =>
      (_db.update(_db.campaignMaps)..where((t) => t.id.equals(id))).write(
        CampaignMapsCompanion(name: Value(name)),
      );

  Future<void> deleteMap(String id, AttachmentService attachments) async {
    await attachments.remove('map', id, 'base');
    await (_db.delete(_db.campaignMaps)..where((t) => t.id.equals(id))).go();
  }

  Future<MapPinRow> addPin(
    String mapId, {
    required double x,
    required double y,
    String label = '',
    String icon = 'place',
    int? color,
    String? targetType,
    String? targetId,
  }) => _db
      .into(_db.mapPins)
      .insertReturning(
        MapPinsCompanion.insert(
          mapId: mapId,
          x: x.clamp(0.0, 1.0),
          y: y.clamp(0.0, 1.0),
          label: Value(label),
          icon: Value(icon),
          color: color == null ? const Value.absent() : Value(color),
          targetType: Value(targetType),
          targetId: Value(targetId),
        ),
      );

  Future<void> updatePin(
    String id, {
    double? x,
    double? y,
    String? label,
    String? icon,
    int? color,
    Value<String?> targetType = const Value.absent(),
    Value<String?> targetId = const Value.absent(),
  }) => (_db.update(_db.mapPins)..where((t) => t.id.equals(id))).write(
    MapPinsCompanion(
      x: x == null ? const Value.absent() : Value(x.clamp(0.0, 1.0)),
      y: y == null ? const Value.absent() : Value(y.clamp(0.0, 1.0)),
      label: label == null ? const Value.absent() : Value(label),
      icon: icon == null ? const Value.absent() : Value(icon),
      color: color == null ? const Value.absent() : Value(color),
      targetType: targetType,
      targetId: targetId,
    ),
  );

  Future<void> deletePin(String id) =>
      (_db.delete(_db.mapPins)..where((t) => t.id.equals(id))).go();
}
