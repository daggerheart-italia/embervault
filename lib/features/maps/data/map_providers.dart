import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/database_provider.dart';
import 'map_repository.dart';

final mapRepositoryProvider = Provider(
  (ref) => MapRepository(ref.watch(appDatabaseProvider)),
);

final mapsProvider = StreamProvider.autoDispose.family<List<MapRow>, String>(
  (ref, campaignId) => ref.watch(mapRepositoryProvider).watchMaps(campaignId),
);

final mapProvider = StreamProvider.autoDispose.family<MapRow?, String>(
  (ref, id) => ref.watch(mapRepositoryProvider).watchMap(id),
);

final mapPinsProvider = StreamProvider.autoDispose
    .family<List<MapPinRow>, String>(
      (ref, mapId) => ref.watch(mapRepositoryProvider).watchPins(mapId),
    );
