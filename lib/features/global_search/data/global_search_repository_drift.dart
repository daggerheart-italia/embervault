import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../domain/global_search_repository.dart';
import '../domain/search_result.dart';

class GlobalSearchRepositoryDrift implements GlobalSearchRepository {
  GlobalSearchRepositoryDrift(this._db);

  final AppDatabase _db;

  @override
  Future<List<SearchResult>> search(
    String query, {
    int limitPerType = 5,
    String? campaignId,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final pattern = '%$trimmed%';

    final campaigns =
        await (_db.select(_db.campaigns)
              ..where(
                (t) =>
                    t.name.like(pattern) &
                    (campaignId == null
                        ? const Constant(true)
                        : t.id.equals(campaignId)),
              )
              ..limit(limitPerType))
            .get();

    final notes =
        await (_db.select(_db.notes).join([
                innerJoin(
                  _db.campaigns,
                  _db.campaigns.id.equalsExp(_db.notes.campaignId),
                ),
              ])
              ..where(
                _db.notes.title.like(pattern) &
                    (campaignId == null
                        ? const Constant(true)
                        : _db.notes.campaignId.equals(campaignId)),
              )
              ..limit(limitPerType))
            .get();

    final characters =
        await (_db.select(_db.characters).join([
                innerJoin(
                  _db.campaigns,
                  _db.campaigns.id.equalsExp(_db.characters.campaignId),
                ),
              ])
              ..where(
                _db.characters.name.like(pattern) &
                    (campaignId == null
                        ? const Constant(true)
                        : _db.characters.campaignId.equals(campaignId)),
              )
              ..limit(limitPerType))
            .get();

    final encounters =
        await (_db.select(_db.encounters).join([
                innerJoin(
                  _db.campaigns,
                  _db.campaigns.id.equalsExp(_db.encounters.campaignId),
                ),
              ])
              ..where(
                _db.encounters.name.like(pattern) &
                    (campaignId == null
                        ? const Constant(true)
                        : _db.encounters.campaignId.equals(campaignId)),
              )
              ..limit(limitPerType))
            .get();

    // The Library (Adversaries/Environments) already has its own per-tab
    // search — cross-campaign searches (command palette, campaignId null)
    // deliberately don't duplicate it here. Only the campaign-scoped "Link
    // to..." picker needs these, so they're only queried when campaignId is
    // given.
    final adversaries = campaignId == null
        ? const <Adversary>[]
        : await (_db.select(_db.adversaries)
                ..where(
                  (t) =>
                      (t.name.like(pattern) |
                          t.id.isInQuery(
                            _db.selectOnly(_db.adversaryTranslations)
                              ..addColumns([
                                _db.adversaryTranslations.adversaryId,
                              ])
                              ..where(
                                _db.adversaryTranslations.name.like(pattern) |
                                    _db.adversaryTranslations.originalName.like(
                                      pattern,
                                    ),
                              ),
                          )) &
                      (t.campaignId.isNull() |
                          t.campaignId.equals(campaignId)) &
                      t.isArchived.equals(false),
                )
                ..limit(limitPerType))
              .get();

    final environments = campaignId == null
        ? const <Environment>[]
        : await (_db.select(_db.environments)
                ..where(
                  (t) =>
                      (t.name.like(pattern) |
                          t.id.isInQuery(
                            _db.selectOnly(_db.environmentTranslations)
                              ..addColumns([
                                _db.environmentTranslations.environmentId,
                              ])
                              ..where(
                                _db.environmentTranslations.name.like(pattern) |
                                    _db.environmentTranslations.originalName
                                        .like(pattern),
                              ),
                          )) &
                      (t.campaignId.isNull() |
                          t.campaignId.equals(campaignId)) &
                      t.isArchived.equals(false),
                )
                ..limit(limitPerType))
              .get();

    return [
      for (final c in campaigns)
        SearchResult(
          type: SearchResultType.campaign,
          id: c.id,
          campaignId: c.id,
          title: c.name,
          subtitle: '',
        ),
      for (final row in notes)
        SearchResult(
          type: SearchResultType.note,
          id: row.readTable(_db.notes).id,
          campaignId: row.readTable(_db.notes).campaignId,
          title: row.readTable(_db.notes).title,
          subtitle: row.readTable(_db.campaigns).name,
        ),
      for (final row in characters)
        SearchResult(
          type: SearchResultType.character,
          id: row.readTable(_db.characters).id,
          campaignId: row.readTable(_db.characters).campaignId,
          title: row.readTable(_db.characters).name,
          subtitle: row.readTable(_db.campaigns).name,
        ),
      for (final row in encounters)
        SearchResult(
          type: SearchResultType.encounter,
          id: row.readTable(_db.encounters).id,
          campaignId: row.readTable(_db.encounters).campaignId,
          title: row.readTable(_db.encounters).name,
          subtitle: row.readTable(_db.campaigns).name,
        ),
      for (final a in adversaries)
        SearchResult(
          type: SearchResultType.adversary,
          id: a.id,
          campaignId: a.campaignId ?? campaignId!,
          title: a.name,
          subtitle: a.role,
        ),
      for (final e in environments)
        SearchResult(
          type: SearchResultType.environment,
          id: e.id,
          campaignId: e.campaignId ?? campaignId!,
          title: e.name,
          subtitle: e.type,
        ),
    ];
  }
}
