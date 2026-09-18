import 'package:flutter/foundation.dart';

@immutable
class Tag {
  const Tag({required this.id, required this.campaignId, required this.name});

  final String id;
  final String campaignId;
  final String name;
}
