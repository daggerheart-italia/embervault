import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/global_search_repository.dart';
import 'global_search_repository_drift.dart';
import '../../settings/presentation/locale_controller.dart';

final globalSearchRepositoryProvider = Provider<GlobalSearchRepository>((ref) {
  return GlobalSearchRepositoryDrift(
    ref.watch(appDatabaseProvider),
    locale: ref.watch(activeLocaleCodeProvider),
  );
});
