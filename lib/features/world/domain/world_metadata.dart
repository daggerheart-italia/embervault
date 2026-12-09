import 'dart:convert';

enum WorldPropertyType { text, number, flag, date }

class WorldProperty {
  const WorldProperty({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
  });
  final String id, name;
  final WorldPropertyType type;
  final Object value;
  bool get valid =>
      id.isNotEmpty &&
      name.trim().isNotEmpty &&
      name.length <= 80 &&
      switch (type) {
        WorldPropertyType.text => value is String,
        WorldPropertyType.number => value is num && (value as num).isFinite,
        WorldPropertyType.flag => value is bool,
        WorldPropertyType.date => value is String && validDate(value as String),
      };
  static bool validDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final date = DateTime.tryParse(value);
    return date != null && date.toIso8601String().startsWith(value);
  }

  Map<String, Object> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'value': value,
  };
  factory WorldProperty.fromJson(Map<String, dynamic> json) {
    final property = WorldProperty(
      id: json['id'] as String,
      name: json['name'] as String,
      type: WorldPropertyType.values.byName(json['type'] as String),
      value: json['value'] as Object,
    );
    if (!property.valid) throw const FormatException('Invalid world property');
    return property;
  }
}

class WorldBlock {
  const WorldBlock({
    required this.id,
    required this.title,
    required this.content,
  });
  final String id, title, content;
  bool get valid =>
      id.isNotEmpty && title.trim().isNotEmpty && title.length <= 120;
  Map<String, String> toJson() => {
    'id': id,
    'title': title,
    'content': content,
  };
  factory WorldBlock.fromJson(Map<String, dynamic> json) {
    final block = WorldBlock(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
    );
    if (!block.valid) throw const FormatException('Invalid world block');
    return block;
  }
}

List<WorldProperty> decodeWorldProperties(String source) {
  final properties = (jsonDecode(source) as List)
      .map(
        (value) =>
            WorldProperty.fromJson(Map<String, dynamic>.from(value as Map)),
      )
      .toList();
  if (properties.map((p) => p.id).toSet().length != properties.length) {
    throw const FormatException('Duplicate property id');
  }
  return List.unmodifiable(properties);
}

List<WorldBlock> decodeWorldBlocks(String source) {
  final blocks = (jsonDecode(source) as List)
      .map(
        (value) => WorldBlock.fromJson(Map<String, dynamic>.from(value as Map)),
      )
      .toList();
  if (blocks.map((b) => b.id).toSet().length != blocks.length) {
    throw const FormatException('Duplicate section id');
  }
  return List.unmodifiable(blocks);
}
