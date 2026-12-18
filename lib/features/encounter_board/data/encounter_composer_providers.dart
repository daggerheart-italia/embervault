import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import 'encounter_composer.dart';

final encounterComposerProvider = Provider<EncounterComposerService>(
  (ref) => EncounterComposerService(ref.watch(appDatabaseProvider)),
);
