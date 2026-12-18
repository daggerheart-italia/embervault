import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/db/database_provider.dart';
import '../domain/encounter_board.dart';
import '../domain/encounter_board_repository.dart';
import 'encounter_board_repository_drift.dart';

final encounterBoardRepositoryProvider = Provider<EncounterBoardRepository>(
  (ref) => EncounterBoardRepositoryDrift(ref.watch(appDatabaseProvider)),
);
final encounterBoardProvider = StreamProvider.autoDispose
    .family<CanvasBoard?, String>(
      (ref, id) => ref.watch(encounterBoardRepositoryProvider).watchById(id),
    );
final encounterMinionGroupsProvider = StreamProvider.autoDispose
    .family<List<EncounterMinionGroup>, String>(
      (ref, id) =>
          ref.watch(encounterBoardRepositoryProvider).watchMinionGroups(id),
    );
final encounterBudgetDraftProvider = StreamProvider.autoDispose
    .family<EncounterBudgetDraft?, String>(
      (ref, id) => ref.watch(encounterBoardRepositoryProvider).watchDraft(id),
    );
final encounterBudgetDraftsProvider = StreamProvider.autoDispose
    .family<List<EncounterBudgetDraft>, String>(
      (ref, campaignId) =>
          ref.watch(encounterBoardRepositoryProvider).watchDrafts(campaignId),
    );
