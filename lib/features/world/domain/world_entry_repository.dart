import 'world_entry.dart';

abstract class WorldEntryRepository {
  Stream<List<WorldEntry>> watch(String campaignId, WorldEntryKind kind);

  Future<void> create({
    required String campaignId,
    required WorldEntryKind kind,
    required String name,
    String description = '',
  });

  Future<void> update(String id, {String? name, String? description});

  Future<void> delete(String id);
}
