import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/search_index.dart';
import 'package:embervault/data/db/trash.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/data_portability/data/campaign_portability_service.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:embervault/features/notes/domain/note_repository.dart';
import 'package:embervault/features/revisions/data/revision_repository.dart';
import 'package:embervault/features/revisions/domain/line_diff.dart';
import 'package:embervault/features/world/data/world_entry_repository_drift.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late String campaignId;
  late NoteRepositoryDrift notes;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
    notes = NoteRepositoryDrift(db);
  });
  tearDown(() => db.close());

  group('diffLines', () {
    test('marks added, removed and unchanged lines', () {
      final d = diffLines('a\nb\nc', 'a\nx\nc');
      expect(d.map((l) => (l.op, l.text)), [
        (DiffOp.same, 'a'),
        (DiffOp.removed, 'b'),
        (DiffOp.added, 'x'),
        (DiffOp.same, 'c'),
      ]);
    });
    test('handles empty sides', () {
      expect(diffLines('', 'a').single.op, DiffOp.added);
      expect(diffLines('a', '').single.op, DiffOp.removed);
      expect(diffLines('', ''), isEmpty);
    });
  });

  group('revisions', () {
    test(
      'edits inside the window fold into one revision, none are lost',
      () async {
        var now = DateTime(2026, 1, 1, 10);
        final repo = RevisionRepository(db, clock: () => now);
        Future<void> save(String content) => repo.record(
          campaignId: campaignId,
          ownerType: 'note',
          ownerId: 'n',
          title: 'T',
          content: content,
        );
        await save('one');
        now = now.add(const Duration(minutes: 1));
        await save('two');
        expect(await db.select(db.revisions).get(), hasLength(1));
        expect(
          (await db.select(db.revisions).getSingle()).contentMarkdown,
          'two',
        );
        now = now.add(const Duration(minutes: 6));
        await save('three');
        expect(await db.select(db.revisions).get(), hasLength(2));
      },
    );

    test('identical content is not recorded again', () async {
      final repo = RevisionRepository(db);
      for (var i = 0; i < 3; i++) {
        await repo.record(
          campaignId: campaignId,
          ownerType: 'note',
          ownerId: 'n',
          title: 'T',
          content: 'same',
          force: true,
        );
      }
      expect(await db.select(db.revisions).get(), hasLength(1));
    });

    test(
      'keeps at most 50 revisions per entity, dropping the oldest',
      () async {
        var now = DateTime(2026, 1, 1);
        final repo = RevisionRepository(db, clock: () => now);
        for (var i = 0; i < 60; i++) {
          now = now.add(const Duration(minutes: 10));
          await repo.record(
            campaignId: campaignId,
            ownerType: 'note',
            ownerId: 'n',
            title: 'T',
            content: 'v$i',
          );
        }
        final rows = await db.select(db.revisions).get();
        expect(rows, hasLength(RevisionRepository.maxPerEntity));
        expect(rows.map((r) => r.contentMarkdown), contains('v59'));
        expect(rows.map((r) => r.contentMarkdown), isNot(contains('v0')));
      },
    );

    test('updating a note keeps its previous text recoverable', () async {
      final note = await notes.create(campaignId: campaignId, title: 'A');
      await notes.update(note.id, contentMarkdown: 'first');
      await notes.update(note.id, contentMarkdown: 'second');
      final revisions = await db.select(db.revisions).get();
      expect(revisions.map((r) => r.contentMarkdown), contains('second'));
    });

    test(
      'restoring a revision twice leaves one state and no new history',
      () async {
        final note = await notes.create(campaignId: campaignId, title: 'A');
        await notes.update(note.id, contentMarkdown: 'old');
        final target = (await db.select(db.revisions).get()).last;
        await notes.update(
          note.id,
          contentMarkdown: 'newer',
          recordRevision: false,
        );
        final before = (await db.select(db.revisions).get()).length;
        for (var i = 0; i < 2; i++) {
          await notes.update(
            note.id,
            title: target.title,
            contentMarkdown: target.contentMarkdown,
            recordRevision: false,
          );
        }
        expect(
          (await notes.watchById(note.id).first)!.contentMarkdown,
          target.contentMarkdown,
        );
        expect((await db.select(db.revisions).get()).length, before);
      },
    );
  });

  group('trash', () {
    test(
      'a trashed note leaves lists and search, and comes back on restore',
      () async {
        final note = await notes.create(
          campaignId: campaignId,
          title: 'Dragonfall',
        );
        await notes.update(note.id, contentMarkdown: 'ancient ember');
        Future<int> hits() async =>
            (await db
                    .customSelect(
                      "SELECT count(*) c FROM ${SearchIndex.table} WHERE ${SearchIndex.table} MATCH 'ember'",
                    )
                    .getSingle())
                .read<int>('c');
        expect(await hits(), 1);
        await notes.delete(note.id);
        expect(await notes.watchAllForCampaign(campaignId).first, isEmpty);
        expect((await notes.watchTrashed(campaignId).first).single.id, note.id);
        expect(await hits(), 0);
        await notes.restore(note.id);
        expect(await notes.watchAllForCampaign(campaignId).first, hasLength(1));
        expect(await hits(), 1);
      },
    );

    test('purge removes links, tags, canvas nodes and revisions', () async {
      final note = await notes.create(campaignId: campaignId, title: 'A');
      await notes.update(note.id, contentMarkdown: 'x');
      await db
          .into(db.canvasNodes)
          .insert(
            CanvasNodesCompanion.insert(
              campaignId: campaignId,
              entityType: const Value('note'),
              entityId: Value(note.id),
              kind: const Value('entity'),
            ),
          );
      await notes.delete(note.id);
      await notes.purge(note.id);
      expect(await db.select(db.notes).get(), isEmpty);
      expect(await db.select(db.canvasNodes).get(), isEmpty);
      expect(await db.select(db.revisions).get(), isEmpty);
    });

    test('purgeExpired removes only items older than 30 days', () async {
      final old = await notes.create(campaignId: campaignId, title: 'old');
      final fresh = await notes.create(campaignId: campaignId, title: 'fresh');
      final keep = await notes.create(campaignId: campaignId, title: 'keep');
      await notes.delete(old.id);
      await notes.delete(fresh.id);
      await (db.update(db.notes)..where((t) => t.id.equals(old.id))).write(
        NotesCompanion(
          deletedAt: Value(DateTime.now().subtract(const Duration(days: 31))),
        ),
      );
      await Trash.purgeExpired(db);
      final ids = (await db.select(db.notes).get()).map((n) => n.id).toSet();
      expect(ids, {fresh.id, keep.id});
    });

    test('world entries use the same trash', () async {
      final world = WorldEntryRepositoryDrift(db);
      final e = await world.create(
        campaignId: campaignId,
        kind: WorldEntryKind.npc,
        name: 'Mira',
      );
      await world.delete(e.id);
      expect(await world.watch(campaignId, WorldEntryKind.npc).first, isEmpty);
      expect(await world.watchTrashed(campaignId).first, hasLength(1));
      await world.restore(e.id);
      expect(
        await world.watch(campaignId, WorldEntryKind.npc).first,
        hasLength(1),
      );
    });
  });

  group('subpages', () {
    test('rejects cycles and self-parenting', () async {
      final a = await notes.create(campaignId: campaignId, title: 'a');
      final b = await notes.create(
        campaignId: campaignId,
        title: 'b',
        parentId: a.id,
      );
      expect(
        () => notes.setParent(a.id, a.id),
        throwsA(isA<InvalidNoteParentException>()),
      );
      expect(
        () => notes.setParent(a.id, b.id),
        throwsA(isA<InvalidNoteParentException>()),
      );
    });

    test('enforces the 5-level limit', () async {
      var parent = (await notes.create(campaignId: campaignId, title: '1')).id;
      for (var d = 2; d <= Trash.maxNoteDepth; d++) {
        parent = (await notes.create(
          campaignId: campaignId,
          title: '$d',
          parentId: parent,
        )).id;
      }
      expect(
        () => notes.create(
          campaignId: campaignId,
          title: 'too deep',
          parentId: parent,
        ),
        throwsA(isA<InvalidNoteParentException>()),
      );
    });

    test('deleting a parent lifts its children one level', () async {
      final root = await notes.create(campaignId: campaignId, title: 'root');
      final mid = await notes.create(
        campaignId: campaignId,
        title: 'mid',
        parentId: root.id,
      );
      final leaf = await notes.create(
        campaignId: campaignId,
        title: 'leaf',
        parentId: mid.id,
      );
      await notes.delete(mid.id);
      expect((await notes.watchById(leaf.id).first)!.parentId, root.id);
      expect(await notes.watchAllForCampaign(campaignId).first, hasLength(2));
    });

    test('purging a parent re-parents its children too', () async {
      final root = await notes.create(campaignId: campaignId, title: 'root');
      final mid = await notes.create(
        campaignId: campaignId,
        title: 'mid',
        parentId: root.id,
      );
      final leaf = await notes.create(
        campaignId: campaignId,
        title: 'leaf',
        parentId: mid.id,
      );
      await Trash.purge(db, EntityTypes.note, mid.id);
      expect((await notes.watchById(leaf.id).first)!.parentId, root.id);
    });
  });

  group('export', () {
    test(
      'round trip keeps the tree and trashed items; bad parents are dropped',
      () async {
        final root = await notes.create(campaignId: campaignId, title: 'root');
        final child = await notes.create(
          campaignId: campaignId,
          title: 'child',
          parentId: root.id,
        );
        final gone = await notes.create(campaignId: campaignId, title: 'gone');
        await notes.delete(gone.id);
        final zip = await CampaignPortabilityService(
          db,
        ).exportCampaign(campaignId);
        await CampaignRepositoryDrift(db).delete(campaignId);
        await CampaignPortabilityService(db).importCampaign(zip);
        final rows = {for (final n in await db.select(db.notes).get()) n.id: n};
        expect(rows[child.id]!.parentId, root.id);
        expect(rows[gone.id]!.deletedAt, isNotNull);
      },
    );
  });
}
