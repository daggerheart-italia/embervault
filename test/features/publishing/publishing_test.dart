import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Note;
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/notes/data/note_repository_drift.dart';
import 'package:embervault/features/notes/domain/note.dart';
import 'package:embervault/features/publishing/data/publishing_service.dart';
import 'package:embervault/features/publishing/domain/markdown_html.dart';
import 'package:embervault/features/world/data/world_entry_repository_drift.dart';
import 'package:embervault/features/world/domain/world_entry.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = (
  lang: 'en',
  notes: 'Notes',
  npcs: 'NPCs',
  places: 'Places',
  factions: 'Factions',
  all: 'All',
  search: 'Search',
);

Map<String, String> _files(List<int> zip) => {
  for (final f in ZipDecoder().decodeBytes(zip).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  late AppDatabase db;
  late String campaignId;
  late NoteRepositoryDrift notes;
  late WorldEntryRepositoryDrift world;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    campaignId = (await CampaignRepositoryDrift(db).create(name: 'C')).id;
    notes = NoteRepositoryDrift(db);
    world = WorldEntryRepositoryDrift(db);
  });
  tearDown(() => db.close());

  Future<Note> note(String title, String body) async {
    final n = await notes.create(campaignId: campaignId, title: title);
    await notes.update(n.id, contentMarkdown: body);
    return n;
  }

  Future<void> seed() async {
    await note(
      'Public lore',
      'Visible. See [[Secret plot]] and [[Open town]]. <script>x()</script>',
    );
    final secret = await note(
      'Secret plot',
      'The duke is the traitor SECRETBODY',
    );
    await notes.setGmOnly(secret.id, true);
    final trashed = await note('Trashed idea', 'TRASHEDBODY');
    await notes.delete(trashed.id);
    await world.create(
      campaignId: campaignId,
      kind: WorldEntryKind.place,
      name: 'Open town',
      description: 'A market town.',
    );
    final hidden = await world.create(
      campaignId: campaignId,
      kind: WorldEntryKind.npc,
      name: 'Hidden spy',
      description: 'SPYBODY',
    );
    await world.setGmOnly(hidden.id, true);
  }

  for (final wiki in [false, true]) {
    test(
      '${wiki ? 'wiki' : 'markdown'} export has no GM-only or trashed text',
      () async {
        await seed();
        final service = PublishingService(db);
        final zip = wiki
            ? await service.exportHtmlWiki(campaignId, _labels)
            : await service.exportMarkdown(campaignId, _labels);
        final files = _files(zip);
        final all = files.entries.map((e) => '${e.key}\n${e.value}').join('\n');
        for (final leak in [
          'SECRETBODY',
          'Secret plot',
          'secret-plot',
          'TRASHEDBODY',
          'Trashed idea',
          'SPYBODY',
          'Hidden spy',
          'hidden-spy',
        ]) {
          expect(all.contains(leak), isFalse, reason: 'leaked "$leak"');
        }
        expect(all, contains('Public lore'));
        expect(all, contains('Open town'));
      },
    );
  }

  test('wiki escapes raw HTML typed in a note', () async {
    await seed();
    final files = _files(
      await PublishingService(db).exportHtmlWiki(campaignId, _labels),
    );
    final all = files.values.join('\n');
    expect(all.contains('<script>x()</script>'), isFalse);
    expect(all, contains('&lt;script&gt;'));
  });

  test('a link to a hidden page is replaced, not left dangling', () async {
    await seed();
    final files = _files(
      await PublishingService(db).exportMarkdown(campaignId, _labels),
    );
    final page = files.entries.firstWhere((e) => e.value.contains('Visible.'));
    expect(page.value, contains('[…]'));
  });

  group('markdownToHtml', () {
    test('escapes before formatting and renders the supported subset', () {
      final html = markdownToHtml(
        '# T\n- a **b** *c* `d`\n<img src=x onerror=1>',
        (title) => '<span>${escapeHtml(title)}</span>',
      );
      expect(html, contains('<h2>T</h2>')); // page title is the h1
      expect(html, contains('<strong>b</strong>'));
      expect(html, contains('<em>c</em>'));
      expect(html, contains('<code>d</code>'));
      expect(html.contains('<img'), isFalse);
    });

    test('wikilink titles are escaped by the callback contract', () {
      final html = markdownToHtml('[[a<b]]', (title) => escapeHtml(title));
      expect(html, contains('a&lt;b'));
    });
  });
}
