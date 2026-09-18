import 'package:drift/native.dart';
import 'package:embervault/core/constants/entity_types.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/entity_links/data/entity_link_repository_drift.dart';
import 'package:embervault/features/notes/data/note_link_sync.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late NoteRepositoryDrift notes;
  late EntityLinkRepositoryDrift links;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    notes = NoteRepositoryDrift(db);
    links = EntityLinkRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('links a note that resolves to an existing note by title', () async {
    final source = await notes.create(
      campaignId: campaignId,
      title: 'Session 1',
    );
    final target = await notes.create(campaignId: campaignId, title: 'Marcus');

    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: links,
      campaignId: campaignId,
      noteId: source.id,
      content: 'The party met [[Marcus]] at the tavern.',
    );

    final backlinks = await links
        .watchBacklinks(EntityTypes.note, target.id)
        .first;
    expect(backlinks, hasLength(1));
    expect(backlinks.single.sourceId, source.id);
  });

  test('does not link an unresolved title', () async {
    final source = await notes.create(
      campaignId: campaignId,
      title: 'Session 1',
    );

    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: links,
      campaignId: campaignId,
      noteId: source.id,
      content: 'The party met [[Nobody Yet]].',
    );

    final allLinksToNothing = await links
        .watchBacklinks(EntityTypes.note, 'does-not-exist')
        .first;
    expect(allLinksToNothing, isEmpty);
  });

  test('does not link a note to itself', () async {
    final note = await notes.create(
      campaignId: campaignId,
      title: 'Self Reference',
    );

    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: links,
      campaignId: campaignId,
      noteId: note.id,
      content: 'See also [[Self Reference]].',
    );

    final backlinks = await links
        .watchBacklinks(EntityTypes.note, note.id)
        .first;
    expect(backlinks, isEmpty);
  });

  test('re-syncing drops links for titles removed from the content', () async {
    final source = await notes.create(
      campaignId: campaignId,
      title: 'Session 1',
    );
    final target = await notes.create(campaignId: campaignId, title: 'Marcus');

    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: links,
      campaignId: campaignId,
      noteId: source.id,
      content: 'Met [[Marcus]].',
    );
    await syncNoteWikilinks(
      noteRepository: notes,
      entityLinkRepository: links,
      campaignId: campaignId,
      noteId: source.id,
      content: 'No longer mentions anyone.',
    );

    final backlinks = await links
        .watchBacklinks(EntityTypes.note, target.id)
        .first;
    expect(backlinks, isEmpty);
  });
}
