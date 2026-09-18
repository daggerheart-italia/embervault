import 'package:flutter/foundation.dart';

/// `timer` is reserved for a future wall-clock countdown; only `numeric`
/// and `segmented` are creatable today (see ARCHITECTURE.md).
enum CountdownType { numeric, segmented, timer }

@immutable
class Countdown {
  const Countdown({
    required this.id,
    required this.campaignId,
    required this.sessionId,
    required this.name,
    required this.type,
    required this.currentValue,
    required this.maxValue,
    required this.isPinned,
    required this.isCompleted,
  });

  final String id;
  final String campaignId;
  final String? sessionId;
  final String name;
  final CountdownType type;
  final int currentValue;
  final int maxValue;
  final bool isPinned;
  final bool isCompleted;
}
