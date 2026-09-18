import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart';
import 'package:embervault/features/campaigns/data/campaign_repository_drift.dart';
import 'package:embervault/features/sessions/data/session_repository_drift.dart';
import 'package:embervault/features/sessions/domain/session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SessionRepositoryDrift sessions;
  late String campaignId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    sessions = SessionRepositoryDrift(db);
    final campaign = await CampaignRepositoryDrift(
      db,
    ).create(name: 'Test Campaign');
    campaignId = campaign.id;
  });

  tearDown(() => db.close());

  test('start creates session number 1 and marks it active', () async {
    final session = await sessions.start(campaignId);

    expect(session.number, 1);
    expect(session.status, SessionStatus.active);
  });

  test(
    'start numbers sessions sequentially after the previous one ends',
    () async {
      final first = await sessions.start(campaignId);
      await sessions.end(first.id);

      final second = await sessions.start(campaignId);

      expect(second.number, 2);
    },
  );

  test('start throws if a session is already active', () async {
    await sessions.start(campaignId);

    expect(() => sessions.start(campaignId), throwsStateError);
  });

  test('watchActiveForCampaign emits null once the session ends', () async {
    final session = await sessions.start(campaignId);
    expect(await sessions.watchActiveForCampaign(campaignId).first, isNotNull);

    await sessions.end(session.id);

    expect(await sessions.watchActiveForCampaign(campaignId).first, isNull);
  });

  test('updateScratchpad persists the scratchpad content', () async {
    final session = await sessions.start(campaignId);

    await sessions.updateScratchpad(
      session.id,
      'Marcus revealed the temple entrance.',
    );

    final all = await sessions.watchAllForCampaign(campaignId).first;
    expect(
      all.single.scratchpadContent,
      'Marcus revealed the temple entrance.',
    );
  });
}
