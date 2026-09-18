import 'session.dart';

abstract class SessionRepository {
  Stream<List<Session>> watchAllForCampaign(String campaignId);

  /// The campaign's in-progress session, if any. Embervault only allows one
  /// active session per campaign at a time (enforced here, not by the
  /// schema — see `start`).
  Stream<Session?> watchActiveForCampaign(String campaignId);

  /// Creates a new session with the next sequential number and marks it
  /// active. Throws a [StateError] if one is already active — callers
  /// should check [watchActiveForCampaign] first and offer "Resume"
  /// instead.
  Future<Session> start(String campaignId);

  Future<void> updateScratchpad(String id, String content);

  Future<void> end(String id);
}
