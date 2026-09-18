import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/countdowns_table.dart' as db;
import '../domain/countdown.dart';
import '../domain/countdown_repository.dart';

class CountdownRepositoryDrift implements CountdownRepository {
  CountdownRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Countdown>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.countdowns)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.isPinned),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Countdown> create({
    required String campaignId,
    String? sessionId,
    required String name,
    required CountdownType type,
    required int maxValue,
  }) {
    return _db
        .into(_db.countdowns)
        .insertReturning(
          db.CountdownsCompanion.insert(
            campaignId: campaignId,
            sessionId: Value(sessionId),
            name: name,
            type: Value(_toDb(type)),
            maxValue: Value(maxValue),
          ),
        )
        .then(_toDomain);
  }

  @override
  Future<void> adjust(String id, int delta) async {
    final countdown = await (_db.select(
      _db.countdowns,
    )..where((t) => t.id.equals(id))).getSingle();
    final newValue = (countdown.currentValue + delta).clamp(
      0,
      countdown.maxValue,
    );
    await (_db.update(_db.countdowns)..where((t) => t.id.equals(id))).write(
      db.CountdownsCompanion(currentValue: Value(newValue)),
    );
  }

  @override
  Future<void> reset(String id) {
    return (_db.update(_db.countdowns)..where((t) => t.id.equals(id))).write(
      const db.CountdownsCompanion(
        currentValue: Value(0),
        isCompleted: Value(false),
      ),
    );
  }

  @override
  Future<void> setCompleted(String id, bool isCompleted) {
    return (_db.update(_db.countdowns)..where((t) => t.id.equals(id))).write(
      db.CountdownsCompanion(isCompleted: Value(isCompleted)),
    );
  }

  @override
  Future<void> setPinned(String id, bool isPinned) {
    return (_db.update(_db.countdowns)..where((t) => t.id.equals(id))).write(
      db.CountdownsCompanion(isPinned: Value(isPinned)),
    );
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.countdowns)..where((t) => t.id.equals(id))).go();
  }

  db.CountdownType _toDb(CountdownType type) => switch (type) {
    CountdownType.numeric => db.CountdownType.numeric,
    CountdownType.segmented => db.CountdownType.segmented,
    CountdownType.timer => db.CountdownType.timer,
  };

  Countdown _toDomain(db.Countdown row) => Countdown(
    id: row.id,
    campaignId: row.campaignId,
    sessionId: row.sessionId,
    name: row.name,
    type: switch (row.type) {
      db.CountdownType.numeric => CountdownType.numeric,
      db.CountdownType.segmented => CountdownType.segmented,
      db.CountdownType.timer => CountdownType.timer,
    },
    currentValue: row.currentValue,
    maxValue: row.maxValue,
    isPinned: row.isPinned,
    isCompleted: row.isCompleted,
  );
}
