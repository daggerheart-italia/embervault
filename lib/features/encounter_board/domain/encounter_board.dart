import 'dart:convert';

/// A practical, finite coordinate space; corrupted values never reach painters.
const boardCoordinateLimit = 1000000000.0;
const boardDimensionLimit = 100000.0;
const boardJsonLimitBytes = 256 * 1024;
const minionGroupEntityType = 'encounterMinionGroup';

String storyBoardId(String campaignId) => 'story:$campaignId';
String encounterBoardId(String encounterId) => 'encounter:$encounterId';

void validateBoardPoint(double x, double y) {
  if (!x.isFinite ||
      !y.isFinite ||
      x.abs() > boardCoordinateLimit ||
      y.abs() > boardCoordinateLimit) {
    throw ArgumentError('Invalid board coordinates');
  }
}

void validateBoardSize(double width, double height) {
  if (!width.isFinite ||
      !height.isFinite ||
      width <= 0 ||
      height < 0 ||
      width > boardDimensionLimit ||
      height > boardDimensionLimit) {
    throw ArgumentError('Invalid board dimensions');
  }
}

/// Encodes an object only. Detailed battle-rule validation belongs to its module.
String encodeBoardJson(Map<String, dynamic> value) {
  final encoded = jsonEncode(value);
  if (utf8.encode(encoded).length > boardJsonLimitBytes) {
    throw ArgumentError('Board JSON is too large');
  }
  return encoded;
}

Map<String, dynamic> decodeBoardJson(String value) {
  if (utf8.encode(value).length > boardJsonLimitBytes) {
    throw const FormatException('Board JSON is too large');
  }
  final decoded = jsonDecode(value);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }
  return decoded;
}

class BoardViewport {
  const BoardViewport({this.x = 0, this.y = 0, this.scale = 1});
  final double x, y, scale;
  bool get valid =>
      x.isFinite &&
      y.isFinite &&
      x.abs() <= boardCoordinateLimit &&
      y.abs() <= boardCoordinateLimit &&
      scale.isFinite &&
      scale >= 0.1 &&
      scale <= 3;
  String toJson() {
    if (!valid) throw ArgumentError('Invalid viewport');
    return jsonEncode({'x': x, 'y': y, 'scale': scale});
  }

  /// Stored viewport corruption is recoverable; it must not hide combat state.
  factory BoardViewport.fromJson(String value) {
    try {
      final json = decodeBoardJson(value);
      final viewport = BoardViewport(
        x: (json['x'] as num?)?.toDouble() ?? 0,
        y: (json['y'] as num?)?.toDouble() ?? 0,
        scale: (json['scale'] as num?)?.toDouble() ?? 1,
      );
      return viewport.valid ? viewport : const BoardViewport();
    } catch (_) {
      return const BoardViewport();
    }
  }
}

class CanvasBoard {
  const CanvasBoard({
    required this.id,
    required this.campaignId,
    required this.encounterId,
    required this.title,
    required this.viewport,
    this.budget = const {},
  });
  final String id, campaignId, title;
  final String? encounterId;
  final BoardViewport viewport;
  final Map<String, dynamic> budget;
  bool get isStory => encounterId == null;
}

class EncounterMinionGroup {
  const EncounterMinionGroup({
    required this.id,
    required this.encounterId,
    required this.title,
    required this.instanceIds,
  });
  final String id, encounterId, title;
  final List<String> instanceIds;
}

class EncounterBudgetDraft {
  const EncounterBudgetDraft({
    required this.id,
    required this.campaignId,
    required this.payload,
    required this.committedEncounterId,
    required this.committedAt,
  });
  final String id, campaignId;
  final Map<String, dynamic> payload;
  final String? committedEncounterId;
  final DateTime? committedAt;
  bool get isCommitted => committedAt != null;
}
