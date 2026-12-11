import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/database_provider.dart';

/// Tracks and events of a campaign timeline. Event ranges are normalized on
/// write (end before start becomes a single-day event), the only write path.
class TimelineRepository {
  TimelineRepository(this._db);
  final AppDatabase _db;

  Stream<List<TimelineTrackRow>> watchTracks(String campaignId) =>
      (_db.select(_db.timelineTracks)
            ..where((t) => t.campaignId.equals(campaignId))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .watch();

  Stream<List<TimelineEventRow>> watchEvents(String campaignId) {
    final q = _db.select(_db.timelineEvents).join([
      innerJoin(
        _db.timelineTracks,
        _db.timelineTracks.id.equalsExp(_db.timelineEvents.trackId),
      ),
    ])..where(_db.timelineTracks.campaignId.equals(campaignId));
    return q.watch().map(
      (rows) => [for (final r in rows) r.readTable(_db.timelineEvents)],
    );
  }

  Future<TimelineTrackRow> addTrack(
    String campaignId,
    String name, {
    int color = 0,
  }) async {
    final count = await (_db.select(
      _db.timelineTracks,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    return _db
        .into(_db.timelineTracks)
        .insertReturning(
          TimelineTracksCompanion.insert(
            campaignId: campaignId,
            name: name,
            color: Value(color),
            position: Value(count.length),
          ),
        );
  }

  Future<void> updateTrack(String id, {String? name, int? color}) =>
      (_db.update(_db.timelineTracks)..where((t) => t.id.equals(id))).write(
        TimelineTracksCompanion(
          name: name == null ? const Value.absent() : Value(name),
          color: color == null ? const Value.absent() : Value(color),
        ),
      );

  Future<void> deleteTrack(String id) =>
      (_db.delete(_db.timelineTracks)..where((t) => t.id.equals(id))).go();

  Future<TimelineEventRow> addEvent(
    String trackId, {
    required String title,
    required int startDay,
    int? endDay,
    String? targetType,
    String? targetId,
  }) => _db
      .into(_db.timelineEvents)
      .insertReturning(
        TimelineEventsCompanion.insert(
          trackId: trackId,
          title: title,
          startDay: startDay,
          endDay: Value(_end(startDay, endDay)),
          targetType: Value(targetType),
          targetId: Value(targetId),
        ),
      );

  Future<void> updateEvent(
    String id, {
    required String title,
    required int startDay,
    int? endDay,
    String? trackId,
    String? targetType,
    String? targetId,
  }) => (_db.update(_db.timelineEvents)..where((t) => t.id.equals(id))).write(
    TimelineEventsCompanion(
      title: Value(title),
      startDay: Value(startDay),
      endDay: Value(_end(startDay, endDay)),
      trackId: trackId == null ? const Value.absent() : Value(trackId),
      targetType: Value(targetType),
      targetId: Value(targetId),
    ),
  );

  Future<void> deleteEvent(String id) =>
      (_db.delete(_db.timelineEvents)..where((t) => t.id.equals(id))).go();

  int? _end(int start, int? end) => (end == null || end <= start) ? null : end;
}

final timelineRepositoryProvider = Provider(
  (ref) => TimelineRepository(ref.watch(appDatabaseProvider)),
);

final timelineTracksProvider = StreamProvider.autoDispose
    .family<List<TimelineTrackRow>, String>(
      (ref, id) => ref.watch(timelineRepositoryProvider).watchTracks(id),
    );

final timelineEventsProvider = StreamProvider.autoDispose
    .family<List<TimelineEventRow>, String>(
      (ref, id) => ref.watch(timelineRepositoryProvider).watchEvents(id),
    );
