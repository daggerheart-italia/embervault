import 'dart:convert';

import 'package:flutter/foundation.dart';

/// A named rules block: an adversary/environment feature, a class feat, an
/// ancestry feat, etc. Shared shape across every SRD category that has
/// this `{name, text}` structure — see ADR-006.
@immutable
class Feat {
  const Feat({required this.name, required this.text});

  final String name;
  final String text;

  factory Feat.fromJson(Map<String, dynamic> json) => Feat(
    name: json['name'] as String? ?? '',
    text: json['text'] as String? ?? '',
  );

  static List<Feat> listFromJsonString(String jsonString) {
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .map((entry) => Feat.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<Feat> feats) =>
      jsonEncode(feats.map((f) => {'name': f.name, 'text': f.text}).toList());
}
