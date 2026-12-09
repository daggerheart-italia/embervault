import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/srd_reference_entry.dart';
import '../domain/srd_reference_repository.dart';
import 'srd_reference_repository_drift.dart';

final srdReferenceRepositoryProvider = Provider<SrdReferenceRepository>((ref) {
  return SrdReferenceRepositoryDrift(ref.watch(appDatabaseProvider));
});
final srdReferenceByIdProvider = StreamProvider.autoDispose
    .family<SrdReferenceEntry?, String>(
      (ref, id) => ref.watch(srdReferenceRepositoryProvider).watchById(id),
    );

/// Keyed by (category, locale).
final srdReferenceByCategoryProvider =
    StreamProvider.family<List<SrdReferenceEntry>, (String, String)>((
      ref,
      args,
    ) {
      return ref
          .watch(srdReferenceRepositoryProvider)
          .watchByCategory(args.$1, args.$2);
    });
