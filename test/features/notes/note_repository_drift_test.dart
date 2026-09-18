import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late NoteRepositoryDrift notes;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    notes = NoteRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test(
    'create returns a note with the given title and empty content',
    () async {
      final note = await notes.create(
        campaignId: campaignId,
        title: 'Session 1 recap',
      );

      expect(note.title, 'Session 1 recap');
      expect(note.contentMarkdown, '');
      expect(note.campaignId, campaignId);
    },
  );

  test('update changes content without touching createdAt', () async {
    final note = await notes.create(campaignId: campaignId, title: 'Draft');

    await notes.update(note.id, contentMarkdown: 'The party met Marcus.');

    final updated = await notes.watchById(note.id).first;
    expect(updated!.contentMarkdown, 'The party met Marcus.');
    expect(updated.createdAt, note.createdAt);
    // Drift stores DateTime with second precision, so a fast update can
    // land in the same second as creation — assert it never regresses
    // instead of asserting strict "after".
    expect(updated.updatedAt.isBefore(note.createdAt), isFalse);
  });

  test('watchAllForCampaign orders pinned notes first', () async {
    await notes.create(campaignId: campaignId, title: 'Unpinned');
    final pinned = await notes.create(campaignId: campaignId, title: 'Pinned');
    await notes.update(pinned.id, isPinned: true);

    final all = await notes.watchAllForCampaign(campaignId).first;
    expect(all.first.title, 'Pinned');
  });

  test('watchSearch matches title or content, case-insensitively', () async {
    await notes.create(campaignId: campaignId, title: 'Dragon Cult');
    await notes.create(campaignId: campaignId, title: 'Unrelated');
    final second = await notes.create(
      campaignId: campaignId,
      title: 'Bridge notes',
    );
    await notes.update(
      second.id,
      contentMarkdown: 'Beware the dragon under the bridge.',
    );

    final results = await notes.watchSearch(campaignId, 'dragon').first;

    expect(
      results.map((n) => n.title),
      containsAll(['Dragon Cult', 'Bridge notes']),
    );
    expect(results.map((n) => n.title), isNot(contains('Unrelated')));
  });

  test('findByTitle matches case-insensitively', () async {
    await notes.create(campaignId: campaignId, title: 'Taverna del Corvo');

    final found = await notes.findByTitle(campaignId, 'taverna DEL corvo');

    expect(found, isNotNull);
    expect(found!.title, 'Taverna del Corvo');
  });

  test('findByTitle returns null when nothing matches', () async {
    final found = await notes.findByTitle(campaignId, 'Nonexistent');
    expect(found, isNull);
  });

  test('delete removes the note', () async {
    final note = await notes.create(campaignId: campaignId, title: 'Doomed');

    await notes.delete(note.id);

    expect(await notes.watchById(note.id).first, isNull);
  });
}
