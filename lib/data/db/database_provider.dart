import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Plain (non-generated) provider for the database singleton.
///
/// Convention: simple, family-free dependency-injection providers (database,
/// logger, settings store, window manager) stay hand-written; `@riverpod`
/// codegen is reserved for feature notifiers that benefit from it. See
/// ARCHITECTURE.md.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
