import 'dart:io';

import 'package:drift/native.dart';
import 'package:embervault/data/db/app_database.dart' hide Campaign;
import 'package:embervault/features/attachments/data/attachment_providers.dart';
import 'package:embervault/features/attachments/data/attachment_service.dart';
import 'package:embervault/features/campaigns/domain/campaign.dart';
import 'package:embervault/features/campaigns/presentation/campaign_card.dart';
import 'package:embervault/l10n/app_localization_delegates.dart';
import 'package:embervault/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final campaign = Campaign(
    id: 'c1',
    name: 'Ember',
    description: 'd',
    bannerImagePath: null,
    fear: 0,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );
  final row = AttachmentRow(
    id: 'a1',
    campaignId: 'c1',
    ownerType: 'campaign',
    ownerId: 'c1',
    role: 'banner',
    extension: 'png',
    byteSize: 1,
    createdAt: DateTime(2026),
  );

  Future<void> pump(WidgetTester tester, AttachmentRow? banner) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          attachmentServiceProvider.overrideWith(
            (ref) async => AttachmentService(db, Directory.systemTemp),
          ),
          attachmentProvider.overrideWith((ref, key) => Stream.value(banner)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CampaignCard(
              summary: CampaignSummary(campaign: campaign, sessionCount: 0),
              isActive: false,
              onOpen: () {},
              onEdit: () {},
              onDelete: () {},
              onExport: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('card shows the banner image when one exists', (tester) async {
    await pump(tester, row);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('card has no image without a banner', (tester) async {
    await pump(tester, null);
    expect(find.byType(Image), findsNothing);
  });
}
