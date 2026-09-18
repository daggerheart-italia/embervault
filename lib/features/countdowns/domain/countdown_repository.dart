import 'countdown.dart';

abstract class CountdownRepository {
  Stream<List<Countdown>> watchAllForCampaign(String campaignId);

  Future<Countdown> create({
    required String campaignId,
    String? sessionId,
    required String name,
    required CountdownType type,
    required int maxValue,
  });

  /// Adjusts the current value by [delta], clamped to `0..maxValue`.
  Future<void> adjust(String id, int delta);

  Future<void> reset(String id);

  Future<void> setCompleted(String id, bool isCompleted);

  Future<void> setPinned(String id, bool isPinned);

  Future<void> delete(String id);
}
