import 'world_entry.dart';

abstract class WorldEntryRepository {
  Stream<List<WorldEntry>> watch(String campaignId, WorldEntryKind kind);
  Stream<WorldEntry?> watchById(String id);

  Future<WorldEntry> create({
    required String campaignId,
    required WorldEntryKind kind,
    required String name,
    String description = '',
  });

  Future<void> update(
    String id, {
    String? name,
    String? description,
    bool recordRevision = true,
  });

  /// Moves the entry to the trash (ADR-015).
  Future<void> delete(String id);
  Future<void> restore(String id);

  /// Marks an entry as GM-only (kept out of exports); not a content edit.
  Future<void> setGmOnly(String id, bool value);

  /// Deletes an entry permanently.
  Future<void> purge(String id);
  Stream<List<WorldEntry>> watchTrashed(String campaignId);
  Future<void> putProperty(String id, WorldProperty property);
  Future<void> removeProperty(String id, String propertyId);
  Future<void> putBlock(String id, WorldBlock block);
  Future<void> removeBlock(String id, String blockId);
  Future<void> reorderBlocks(String id, List<String> blockIds);
}
