import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/database_provider.dart';
import '../domain/canvas_node.dart';
import '../domain/canvas_repository.dart';
import 'canvas_repository_drift.dart';

final canvasRepositoryProvider = Provider<CanvasRepository>((ref) {
  return CanvasRepositoryDrift(ref.watch(appDatabaseProvider));
});

final canvasNodesProvider = StreamProvider.family<List<CanvasNode>, String>((
  ref,
  campaignId,
) {
  return ref.watch(canvasRepositoryProvider).watchAllForCampaign(campaignId);
});

final boardCanvasNodesProvider = StreamProvider.autoDispose
    .family<List<CanvasNode>, String>(
      (ref, boardId) =>
          ref.watch(canvasRepositoryProvider).watchForBoard(boardId),
    );
