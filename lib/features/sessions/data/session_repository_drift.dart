import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/sessions_table.dart' as db;
import '../domain/session.dart';
import '../domain/session_repository.dart';

class SessionRepositoryDrift implements SessionRepository {
  SessionRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<Session>> watchAllForCampaign(String campaignId) {
    final query = _db.select(_db.sessions)
      ..where((t) => t.campaignId.equals(campaignId))
      ..orderBy([(t) => OrderingTerm.desc(t.number)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<Session?> watchActiveForCampaign(String campaignId) {
    final query = _db.select(_db.sessions)
      ..where(
        (t) =>
            t.campaignId.equals(campaignId) &
            t.status.equalsValue(db.SessionStatus.active),
      )
      ..limit(1);
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Session> start(String campaignId) async {
    // A one-shot query, not `watchActiveForCampaign(...).first`: the latter
    // goes through Drift's reactive query stream, which can share/multiplex
    // with an already-active `ref.watch` subscription on the exact same
    // query (e.g. the campaign screen watching this same "active session"
    // query) — that starved this `.first` of a value in practice.
    final existingActive =
        await (_db.select(_db.sessions)
              ..where(
                (t) =>
                    t.campaignId.equals(campaignId) &
                    t.status.equalsValue(db.SessionStatus.active),
              )
              ..limit(1))
            .getSingleOrNull();
    if (existingActive != null) {
      throw StateError('Campaign $campaignId already has an active session');
    }

    final countQuery = _db.selectOnly(_db.sessions)
      ..addColumns([_db.sessions.id.count()])
      ..where(_db.sessions.campaignId.equals(campaignId));
    final sessionCount = await countQuery
        .map((row) => row.read(_db.sessions.id.count()) ?? 0)
        .getSingle();

    return _db
        .into(_db.sessions)
        .insertReturning(
          db.SessionsCompanion.insert(
            campaignId: campaignId,
            number: sessionCount + 1,
            date: DateTime.now(),
            status: Value(db.SessionStatus.active),
          ),
        )
        .then(_toDomain);
  }

  @override
  Future<void> updateScratchpad(String id, String content) {
    return (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(
      db.SessionsCompanion(scratchpadContent: Value(content)),
    );
  }

  @override
  Future<void> end(String id) {
    return (_db.update(_db.sessions)..where((t) => t.id.equals(id))).write(
      const db.SessionsCompanion(status: Value(db.SessionStatus.completed)),
    );
  }

  Session _toDomain(db.Session row) => Session(
    id: row.id,
    campaignId: row.campaignId,
    number: row.number,
    title: row.title,
    date: row.date,
    status: switch (row.status) {
      db.SessionStatus.planned => SessionStatus.planned,
      db.SessionStatus.active => SessionStatus.active,
      db.SessionStatus.completed => SessionStatus.completed,
    },
    scratchpadContent: row.scratchpadContent,
  );
}
