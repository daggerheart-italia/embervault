import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../adversaries/data/adversary_providers.dart';
import '../environments/data/environment_providers.dart';
import '../srd_reference/data/srd_reference_providers.dart';
import 'srd_import_service.dart';

/// Single source of truth for constructing [SrdImportService], so
/// `main.dart`'s startup seeding and Settings > Data's manual "Refresh SRD
/// content" button build it the exact same way.
final srdImportServiceProvider = Provider<SrdImportService>((ref) {
  return SrdImportService(
    adversaryRepository: ref.watch(adversaryRepositoryProvider),
    environmentRepository: ref.watch(environmentRepositoryProvider),
    srdReferenceRepository: ref.watch(srdReferenceRepositoryProvider),
  );
});
