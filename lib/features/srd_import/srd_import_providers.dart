import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../adversaries/data/adversary_providers.dart';
import '../environments/data/environment_providers.dart';
import '../srd_reference/data/srd_reference_providers.dart';
import 'srd_import_service.dart';

/// Single source of truth for constructing [SrdImportService], so
/// `main.dart`'s startup seeding and Settings > Data's manual "Refresh SRD
/// content" button build it the exact same way.
final srdImportServiceProvider = Provider<SrdImportService>((ref) {
  return SrdImportService(
    database: ref.watch(appDatabaseProvider),
    adversaryRepository: ref.watch(adversaryRepositoryProvider),
    environmentRepository: ref.watch(environmentRepositoryProvider),
    srdReferenceRepository: ref.watch(srdReferenceRepositoryProvider),
  );
});

/// Legacy v1 SRD rows (random UUIDs) that duplicate a canonical-id row.
/// Non-empty only on installs upgrading from an old bundled-data version;
/// the Settings > Data cleanup card shows these and reconciles on confirm.
final legacyDuplicatesProvider = FutureProvider<List<SrdDuplicate>>((ref) {
  return ref.watch(srdImportServiceProvider).findLegacyDuplicates();
});
