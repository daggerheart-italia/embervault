import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';

/// Saves earlier states of notes and world entries (ADR-015).
///
/// Edits made within [window] of the newest revision are folded into it, so
/// typing produces one revision per window rather than one per autosave. At
/// most [maxPerEntity] revisions are kept; the oldest are dropped.
class RevisionRepository {
  RevisionRepository(this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const window = Duration(minutes: 5);
  static const maxPerEntity = 50;

  final AppDatabase _db;
  final DateTime Function() _now;

  Stream<List<RevisionRow>> watch(String ownerType, String ownerId) =>
      (_db.select(_db.revisions)
            ..where(
              (t) => t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<RevisionRow?> _latest(String ownerType, String ownerId) =>
      (_db.select(_db.revisions)
            ..where(
              (t) => t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  /// Records the state saved by an edit. [before] is the state the edit
  /// replaced: when the entity has no history yet it becomes the baseline, so
  /// the very first edit is reversible too.
  Future<void> recordEdit({
    required String campaignId,
    required String ownerType,
    required String ownerId,
    required ({String title, String content, DateTime updatedAt}) before,
    required String title,
    required String content,
  }) => _db.transaction(() async {
    if (before.title == title && before.content == content) return;
    if (await _latest(ownerType, ownerId) == null) {
      // Dated at least one window back so the edit below never folds into it.
      final old = _now().subtract(window + const Duration(seconds: 1));
      await _insert(
        campaignId,
        ownerType,
        ownerId,
        before.title,
        before.content,
        before.updatedAt.isBefore(old) ? before.updatedAt : old,
      );
    }
    await record(
      campaignId: campaignId,
      ownerType: ownerType,
      ownerId: ownerId,
      title: title,
      content: content,
    );
  });

  /// Stores the given state, folding it into the newest revision when that is
  /// younger than [window] (unless [force]). Identical states are ignored.
  Future<void> record({
    required String campaignId,
    required String ownerType,
    required String ownerId,
    required String title,
    required String content,
    bool force = false,
  }) async {
    final latest = await _latest(ownerType, ownerId);
    if (latest != null &&
        latest.title == title &&
        latest.contentMarkdown == content) {
      return;
    }
    if (!force &&
        latest != null &&
        _now().difference(latest.createdAt) < window) {
      await (_db.update(
        _db.revisions,
      )..where((t) => t.id.equals(latest.id))).write(
        RevisionsCompanion(
          title: Value(title),
          contentMarkdown: Value(content),
        ),
      );
      return;
    }
    await _insert(campaignId, ownerType, ownerId, title, content, _now());
  }

  Future<void> _insert(
    String campaignId,
    String ownerType,
    String ownerId,
    String title,
    String content,
    DateTime at,
  ) async {
    await _db
        .into(_db.revisions)
        .insert(
          RevisionsCompanion.insert(
            campaignId: campaignId,
            ownerType: ownerType,
            ownerId: ownerId,
            title: title,
            contentMarkdown: Value(content),
            createdAt: Value(at),
          ),
        );
    final all =
        await (_db.select(_db.revisions)
              ..where(
                (t) =>
                    t.ownerType.equals(ownerType) & t.ownerId.equals(ownerId),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    for (final extra in all.skip(maxPerEntity)) {
      await (_db.delete(
        _db.revisions,
      )..where((t) => t.id.equals(extra.id))).go();
    }
  }
}
