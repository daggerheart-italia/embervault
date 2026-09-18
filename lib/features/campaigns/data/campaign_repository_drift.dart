import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../domain/campaign.dart';
import '../domain/campaign_repository.dart';

class CampaignRepositoryDrift implements CampaignRepository {
  CampaignRepositoryDrift(this._db);

  final db.AppDatabase _db;

  @override
  Stream<List<CampaignSummary>> watchAllSummaries() {
    final campaignsQuery = _db.select(_db.campaigns)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);

    return campaignsQuery.watch().asyncMap((rows) async {
      return Future.wait(
        rows.map((row) async {
          final sessionCount = await _sessionCount(row.id);
          return CampaignSummary(
            campaign: _toDomain(row),
            sessionCount: sessionCount,
          );
        }),
      );
    });
  }

  @override
  Stream<Campaign?> watchById(String id) {
    final query = _db.select(_db.campaigns)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toDomain(row),
    );
  }

  @override
  Future<Campaign> create({required String name, String description = ''}) {
    return _db
        .into(_db.campaigns)
        .insertReturning(
          db.CampaignsCompanion.insert(
            name: name,
            description: Value(description),
          ),
        )
        .then(_toDomain);
  }

  @override
  Future<void> update(
    String id, {
    String? name,
    String? description,
    String? bannerImagePath,
  }) {
    return (_db.update(_db.campaigns)..where((t) => t.id.equals(id))).write(
      db.CampaignsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        description: description == null
            ? const Value.absent()
            : Value(description),
        bannerImagePath: bannerImagePath == null
            ? const Value.absent()
            : Value(bannerImagePath),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> delete(String id) {
    return (_db.delete(_db.campaigns)..where((t) => t.id.equals(id))).go();
  }

  @override
  Future<void> adjustFear(String campaignId, int delta, {String? sessionId}) {
    return _db.transaction(() async {
      final campaign = await (_db.select(
        _db.campaigns,
      )..where((t) => t.id.equals(campaignId))).getSingle();
      final newValue = (campaign.fear + delta).clamp(0, 999);

      await (_db.update(_db.campaigns)..where((t) => t.id.equals(campaignId)))
          .write(db.CampaignsCompanion(fear: Value(newValue)));

      await _db
          .into(_db.fearHistory)
          .insert(
            db.FearHistoryCompanion.insert(
              campaignId: campaignId,
              sessionId: Value(sessionId),
              delta: delta,
              newValue: newValue,
            ),
          );
    });
  }

  @override
  Future<void> resetFear(String campaignId, {String? sessionId}) async {
    final campaign = await (_db.select(
      _db.campaigns,
    )..where((t) => t.id.equals(campaignId))).getSingle();
    await adjustFear(campaignId, -campaign.fear, sessionId: sessionId);
  }

  Future<int> _sessionCount(String campaignId) {
    final query = _db.selectOnly(_db.sessions)
      ..addColumns([_db.sessions.id.count()])
      ..where(_db.sessions.campaignId.equals(campaignId));
    return query
        .map((row) => row.read(_db.sessions.id.count()) ?? 0)
        .getSingle();
  }

  Campaign _toDomain(db.Campaign row) => Campaign(
    id: row.id,
    name: row.name,
    description: row.description,
    bannerImagePath: row.bannerImagePath,
    fear: row.fear,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
