import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/data/db/tables/sessions_table.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('creates all tables on a fresh database', () async {
    final campaign = await db
        .into(db.campaigns)
        .insertReturning(CampaignsCompanion.insert(name: 'Test Campaign'));

    expect(campaign.id, isNotEmpty);
    expect(campaign.name, 'Test Campaign');
  });

  test('cascades campaign deletion to its notes', () async {
    final campaign = await db
        .into(db.campaigns)
        .insertReturning(CampaignsCompanion.insert(name: 'Cascade Campaign'));
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            campaignId: campaign.id,
            title: 'Session recap',
          ),
        );

    await db.delete(db.campaigns).delete(campaign);

    final remainingNotes = await db.select(db.notes).get();
    expect(remainingNotes, isEmpty);
  });

  test('round-trips the SessionStatus enum through textEnum', () async {
    final campaign = await db
        .into(db.campaigns)
        .insertReturning(CampaignsCompanion.insert(name: 'Enum Campaign'));
    await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            campaignId: campaign.id,
            number: 1,
            date: DateTime(2026, 1, 1),
            status: const Value(SessionStatus.active),
          ),
        );

    final session = await db.select(db.sessions).getSingle();
    expect(session.status, SessionStatus.active);
  });

  test(
    'enforces the unique (sourceType, sourceId, targetType, targetId) key',
    () async {
      final campaign = await db
          .into(db.campaigns)
          .insertReturning(CampaignsCompanion.insert(name: 'Link Campaign'));
      final link = EntityLinksCompanion.insert(
        campaignId: campaign.id,
        sourceType: 'npc',
        sourceId: 'npc-1',
        targetType: 'faction',
        targetId: 'faction-1',
      );

      await db.into(db.entityLinks).insert(link);

      expect(
        () => db.into(db.entityLinks).insert(link),
        throwsA(isA<Exception>()),
      );
    },
  );
}
