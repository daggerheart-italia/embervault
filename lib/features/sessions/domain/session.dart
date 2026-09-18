import 'package:flutter/foundation.dart';

enum SessionStatus { planned, active, completed }

@immutable
class Session {
  const Session({
    required this.id,
    required this.campaignId,
    required this.number,
    required this.title,
    required this.date,
    required this.status,
    required this.scratchpadContent,
  });

  final String id;
  final String campaignId;
  final int number;
  final String title;
  final DateTime date;
  final SessionStatus status;
  final String scratchpadContent;
}
