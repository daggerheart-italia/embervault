import 'dart:convert';

/// SRD 1.0 p72, cross-checked against SRD 2.0 pp93–94. See
/// docs/ENCOUNTER_BOARD_RULES.md for rules versus explicit product policies.
const battlePointsRulesVersion = 'daggerheart-srd-battle-points-v1';
const battlePlanSchemaVersion = 1;

// Storage/workload limits, not limits imposed by the Daggerheart rules.
const maxBattlePcCount = 100;
const maxBattleQuantity = 1000;
const maxBattleLines = 200;
const maxBattleManualCost = 10000;
const maxBattleManualAdjustment = 10000;
const maxBattlePlanJsonBytes = 256 * 1024;

enum BattleRole {
  unknown,
  minion,
  social,
  support,
  horde,
  ranged,
  skulk,
  standard,
  leader,
  bruiser,
  solo;

  /// Input normalization only. Calculations and saved drafts use enum codes,
  /// never localized labels. Italian aliases match the bundled SRD dataset.
  static BattleRole fromSource(String label) {
    final normalized = label.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    if (RegExp(
      r'^(horde|orda)(?:\s*\(\d+\s*/\s*(hp|pf)\))?$',
    ).hasMatch(normalized)) {
      return BattleRole.horde;
    }
    return switch (normalized) {
      'minion' || 'scagnozzo' || 'seguace' || 'servitore' => BattleRole.minion,
      'social' || 'sociale' || 'controparte' => BattleRole.social,
      'support' || 'supporto' => BattleRole.support,
      'ranged' || 'a distanza' || 'tiratore' => BattleRole.ranged,
      'skulk' || 'in agguato' || 'sicario' => BattleRole.skulk,
      'standard' || 'avversario base' => BattleRole.standard,
      'leader' || 'capo' || 'condottiero' => BattleRole.leader,
      'bruiser' || 'bruto' => BattleRole.bruiser,
      'solo' || 'solitario' => BattleRole.solo,
      _ => BattleRole.unknown,
    };
  }

  /// For minions, this is the cost of a party-sized group, not one member.
  int? get standardUnitCost => switch (this) {
    BattleRole.unknown => null,
    BattleRole.minion || BattleRole.social || BattleRole.support => 1,
    BattleRole.horde ||
    BattleRole.ranged ||
    BattleRole.skulk ||
    BattleRole.standard => 2,
    BattleRole.leader => 3,
    BattleRole.bruiser => 4,
    BattleRole.solo => 5,
  };

  bool get isHeavy =>
      this == horde || this == leader || this == bruiser || this == solo;
}

enum BattleDifficulty { normal, easier, harder }

enum BattleDamageBoost { none, d4, static2 }

enum BattleAdjustmentKind {
  easier,
  multipleSolos,
  damageBoost,
  lowerTier,
  noHeavyRoles,
  harder,
  manual,
}

class BattleAdjustment {
  const BattleAdjustment(this.kind, this.amount, {this.reason = ''});
  final BattleAdjustmentKind kind;
  final int amount;
  final String reason;
}

/// One explicit selection/group. Two minion lines are intentionally costed as
/// separate groups even when they use the same template.
class BattleLine {
  BattleLine({
    required this.id,
    required this.adversaryId,
    required this.role,
    this.tier = 1,
    this.quantity = 1,
    this.displayName = '',
    this.sourceRole = '',
    this.sourceBook = '',
    String? customName,
    this.manualUnitCost,
    this.manualCostReason = '',
  }) : customName = _optionalName(customName) {
    _id(id, 'line id');
    _id(adversaryId, 'adversary id');
    _bounded(tier, 1, 4, 'tier');
    _bounded(quantity, 0, maxBattleQuantity, 'quantity');
    _text(displayName, 200, 'display name');
    _text(sourceRole, 200, 'source role');
    _text(sourceBook, 100, 'source book');
    _text(manualCostReason, 500, 'manual cost reason');
    if (manualUnitCost != null) {
      _bounded(manualUnitCost!, 0, maxBattleManualCost, 'manual unit cost');
      if (manualUnitCost != role.standardUnitCost &&
          manualCostReason.trim().isEmpty) {
        throw ArgumentError('A nonstandard cost needs an explanation');
      }
    }
  }

  final String id, adversaryId, displayName, sourceRole, sourceBook;
  final BattleRole role;
  final int tier, quantity;
  final String? customName;
  final int? manualUnitCost;
  final String manualCostReason;

  int? get unitCost => manualUnitCost ?? role.standardUnitCost;
  bool get hasCostOverride => manualUnitCost != null;

  int? costForPcCount(int pcCount) {
    _bounded(pcCount, 1, maxBattlePcCount, 'PC count');
    if (quantity == 0) return 0;
    final cost = unitCost;
    if (cost == null) return null;
    final units = role == BattleRole.minion
        ? (quantity + pcCount - 1) ~/ pcCount
        : quantity;
    return units * cost;
  }

  BattleLine copyWith({
    String? id,
    String? adversaryId,
    BattleRole? role,
    int? tier,
    int? quantity,
    String? displayName,
    String? sourceRole,
    String? sourceBook,
    String? customName,
    bool clearCustomName = false,
    int? manualUnitCost,
    String? manualCostReason,
    bool clearManualCost = false,
  }) => BattleLine(
    id: id ?? this.id,
    adversaryId: adversaryId ?? this.adversaryId,
    role: role ?? this.role,
    tier: tier ?? this.tier,
    quantity: quantity ?? this.quantity,
    displayName: displayName ?? this.displayName,
    sourceRole: sourceRole ?? this.sourceRole,
    sourceBook: sourceBook ?? this.sourceBook,
    customName: clearCustomName ? null : customName ?? this.customName,
    manualUnitCost: clearManualCost
        ? null
        : manualUnitCost ?? this.manualUnitCost,
    manualCostReason: clearManualCost
        ? ''
        : manualCostReason ?? this.manualCostReason,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'adversaryId': adversaryId,
    'role': role.name,
    'tier': tier,
    'quantity': quantity,
    'displayName': displayName,
    'sourceRole': sourceRole,
    'sourceBook': sourceBook,
    'customName': customName,
    'manualUnitCost': manualUnitCost,
    'manualCostReason': manualCostReason,
  };

  factory BattleLine.fromJson(Map<String, dynamic> json) => _decode(
    () => BattleLine(
      id: _string(json, 'id'),
      adversaryId: _string(json, 'adversaryId'),
      role: _enum(json, 'role', BattleRole.values),
      tier: _integer(json, 'tier'),
      quantity: _integer(json, 'quantity'),
      displayName: _string(json, 'displayName', fallback: ''),
      sourceRole: _string(json, 'sourceRole', fallback: ''),
      sourceBook: _string(json, 'sourceBook', fallback: ''),
      customName: json['customName'] == null
          ? null
          : _string(json, 'customName'),
      manualUnitCost: json['manualUnitCost'] == null
          ? null
          : _integer(json, 'manualUnitCost'),
      manualCostReason: _string(json, 'manualCostReason', fallback: ''),
    ),
  );
}

class BattlePlan {
  BattlePlan({
    this.name = '',
    this.environmentId,
    this.pcCount = 4,
    this.tier = 1,
    Iterable<BattleLine> lines = const [],
    this.difficulty = BattleDifficulty.normal,
    this.damageBoost = BattleDamageBoost.none,
    this.manualAdjustment = 0,
    this.manualReason = '',
    this.rulesVersion = battlePointsRulesVersion,
  }) : lines = List.unmodifiable(lines) {
    _text(name, 200, 'name');
    if (environmentId != null) _id(environmentId!, 'environment id');
    _bounded(pcCount, 1, maxBattlePcCount, 'PC count');
    _bounded(tier, 1, 4, 'tier');
    _bounded(
      manualAdjustment,
      -maxBattleManualAdjustment,
      maxBattleManualAdjustment,
      'manual adjustment',
    );
    _text(manualReason, 500, 'manual adjustment reason');
    if (manualAdjustment != 0 && manualReason.trim().isEmpty) {
      throw ArgumentError('A manual adjustment needs an explanation');
    }
    if (rulesVersion != battlePointsRulesVersion) {
      throw ArgumentError('Unsupported Battle Points rules version');
    }
    if (this.lines.length > maxBattleLines ||
        this.lines.map((line) => line.id).toSet().length != this.lines.length) {
      throw ArgumentError('Too many or duplicate selection lines');
    }
    if (this.lines.fold<int>(0, (total, line) => total + line.quantity) >
        maxBattleQuantity) {
      throw ArgumentError('Too many selected adversaries');
    }
  }

  final String name, rulesVersion, manualReason;
  final String? environmentId;
  final int pcCount, tier, manualAdjustment;
  final List<BattleLine> lines;
  final BattleDifficulty difficulty;
  final BattleDamageBoost damageBoost;

  BattlePlan copyWith({
    String? name,
    String? environmentId,
    bool clearEnvironment = false,
    int? pcCount,
    int? tier,
    Iterable<BattleLine>? lines,
    BattleDifficulty? difficulty,
    BattleDamageBoost? damageBoost,
    int? manualAdjustment,
    String? manualReason,
    String? rulesVersion,
  }) => BattlePlan(
    name: name ?? this.name,
    environmentId: clearEnvironment
        ? null
        : environmentId ?? this.environmentId,
    pcCount: pcCount ?? this.pcCount,
    tier: tier ?? this.tier,
    lines: lines ?? this.lines,
    difficulty: difficulty ?? this.difficulty,
    damageBoost: damageBoost ?? this.damageBoost,
    manualAdjustment: manualAdjustment ?? this.manualAdjustment,
    manualReason: manualReason ?? this.manualReason,
    rulesVersion: rulesVersion ?? this.rulesVersion,
  );

  BattleBudget calculate() {
    final selected = lines.where((line) => line.quantity > 0).toList();
    final adjustments = <BattleAdjustment>[];
    if (difficulty == BattleDifficulty.easier) {
      adjustments.add(const BattleAdjustment(BattleAdjustmentKind.easier, -1));
    }
    final soloCount = selected
        .where((line) => line.role == BattleRole.solo)
        .fold<int>(0, (total, line) => total + line.quantity);
    if (soloCount >= 2) {
      adjustments.add(
        const BattleAdjustment(BattleAdjustmentKind.multipleSolos, -2),
      );
    }
    if (damageBoost != BattleDamageBoost.none) {
      adjustments.add(
        const BattleAdjustment(BattleAdjustmentKind.damageBoost, -2),
      );
    }
    if (selected.any((line) => line.tier < tier)) {
      adjustments.add(
        const BattleAdjustment(BattleAdjustmentKind.lowerTier, 1),
      );
    }
    // Unknown classifications conservatively suppress this automatic bonus,
    // including when the GM supplied a cost without mapping a canonical role.
    if (selected.every(
      (line) => line.role != BattleRole.unknown && !line.role.isHeavy,
    )) {
      adjustments.add(
        const BattleAdjustment(BattleAdjustmentKind.noHeavyRoles, 1),
      );
    }
    if (difficulty == BattleDifficulty.harder) {
      adjustments.add(const BattleAdjustment(BattleAdjustmentKind.harder, 2));
    }
    if (manualAdjustment != 0) {
      adjustments.add(
        BattleAdjustment(
          BattleAdjustmentKind.manual,
          manualAdjustment,
          reason: manualReason.trim(),
        ),
      );
    }
    final costs = <String, int>{};
    final unknown = <String>[];
    for (final line in selected) {
      final cost = line.costForPcCount(pcCount);
      if (cost == null) {
        unknown.add(line.id);
      } else {
        costs[line.id] = cost;
      }
    }
    final base = 3 * pcCount + 2;
    final adjusted =
        base + adjustments.fold<int>(0, (total, item) => total + item.amount);
    final spent = costs.values.fold<int>(0, (total, cost) => total + cost);
    return BattleBudget._(
      base: base,
      adjustedBudget: adjusted,
      spent: spent,
      adjustments: adjustments,
      lineCosts: costs,
      unknownCostLineIds: unknown,
      tierMismatchLineIds: selected
          .where((line) => line.tier != tier)
          .map((line) => line.id),
      selectedQuantity: selected.fold<int>(
        0,
        (total, line) => total + line.quantity,
      ),
      hasName: name.trim().isNotEmpty,
    );
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': battlePlanSchemaVersion,
    'rulesVersion': rulesVersion,
    'name': name,
    'environmentId': environmentId,
    'pcCount': pcCount,
    'tier': tier,
    'lines': lines.map((line) => line.toJson()).toList(),
    'difficulty': difficulty.name,
    'damageBoost': damageBoost.name,
    'manualAdjustment': manualAdjustment,
    'manualReason': manualReason,
  };

  String encode() {
    final encoded = jsonEncode(toJson());
    if (utf8.encode(encoded).length > maxBattlePlanJsonBytes) {
      throw ArgumentError('Battle plan JSON is too large');
    }
    return encoded;
  }

  factory BattlePlan.decode(String source) => _decode(() {
    if (utf8.encode(source).length > maxBattlePlanJsonBytes) {
      throw const FormatException('Battle plan JSON is too large');
    }
    return BattlePlan.fromJson(_object(jsonDecode(source)));
  });

  factory BattlePlan.fromJson(Map<String, dynamic> json) => _decode(() {
    if (_integer(json, 'schemaVersion') != battlePlanSchemaVersion) {
      throw const FormatException('Unsupported battle plan schema version');
    }
    final rawLines = json['lines'];
    if (rawLines is! List || rawLines.length > maxBattleLines) {
      throw const FormatException('Invalid battle plan selections');
    }
    return BattlePlan(
      name: _string(json, 'name', fallback: ''),
      environmentId: json['environmentId'] == null
          ? null
          : _string(json, 'environmentId'),
      pcCount: _integer(json, 'pcCount'),
      tier: _integer(json, 'tier'),
      lines: rawLines.map((line) => BattleLine.fromJson(_object(line))),
      difficulty: _enum(
        json,
        'difficulty',
        BattleDifficulty.values,
        fallback: BattleDifficulty.normal,
      ),
      damageBoost: _enum(
        json,
        'damageBoost',
        BattleDamageBoost.values,
        fallback: BattleDamageBoost.none,
      ),
      manualAdjustment: _integer(json, 'manualAdjustment', fallback: 0),
      manualReason: _string(json, 'manualReason', fallback: ''),
      rulesVersion: _string(json, 'rulesVersion'),
    );
  });
}

class BattleBudget {
  BattleBudget._({
    required this.base,
    required this.adjustedBudget,
    required this.spent,
    required Iterable<BattleAdjustment> adjustments,
    required Map<String, int> lineCosts,
    required Iterable<String> unknownCostLineIds,
    required Iterable<String> tierMismatchLineIds,
    required this.selectedQuantity,
    required this.hasName,
  }) : adjustments = List.unmodifiable(adjustments),
       lineCosts = Map.unmodifiable(lineCosts),
       unknownCostLineIds = List.unmodifiable(unknownCostLineIds),
       tierMismatchLineIds = List.unmodifiable(tierMismatchLineIds);

  final int base, adjustedBudget;

  /// Sum of known costs only. Display as incomplete while [isComplete] is false.
  final int spent;
  final int selectedQuantity;
  final List<BattleAdjustment> adjustments;
  final Map<String, int> lineCosts;
  final List<String> unknownCostLineIds, tierMismatchLineIds;
  final bool hasName;
  int get adjustmentTotal => adjustedBudget - base;
  int get remaining => adjustedBudget - spent;
  bool get isComplete => unknownCostLineIds.isEmpty;
  bool get overBudget => isComplete && remaining < 0;
  bool get hasTierMismatch => tierMismatchLineIds.isNotEmpty;

  /// Structural readiness. An over-budget plan additionally needs the caller's
  /// explicit confirmation; this flag does not authorize creation on its own.
  bool get canCompose => isComplete && selectedQuantity > 0 && hasName;
}

void _bounded(int value, int min, int max, String field) {
  if (value < min || value > max) {
    throw ArgumentError.value(value, field, 'Out of range');
  }
}

void _text(String value, int max, String field) {
  if (value.length > max) throw ArgumentError.value(value, field, 'Too long');
}

void _id(String value, String field) {
  _text(value, 200, field);
  if (value.trim().isEmpty || value.trim() != value) {
    throw ArgumentError.value(value, field, 'Expected a non-empty ID');
  }
}

String? _optionalName(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  _text(value, 200, 'custom name');
  return value.trim();
}

Map<String, dynamic> _object(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Expected an object');
  }
  return value;
}

String _string(Map<String, dynamic> json, String key, {String? fallback}) {
  final value = json[key];
  if (value == null && fallback != null) return fallback;
  if (value is! String) throw FormatException('Expected a string: $key');
  return value;
}

int _integer(Map<String, dynamic> json, String key, {int? fallback}) {
  final value = json[key];
  if (value == null && fallback != null) return fallback;
  if (value is! int) throw FormatException('Expected an integer: $key');
  return value;
}

T _enum<T extends Enum>(
  Map<String, dynamic> json,
  String key,
  List<T> values, {
  T? fallback,
}) {
  if (json[key] == null && fallback != null) return fallback;
  final name = _string(json, key);
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unknown $key');
}

T _decode<T>(T Function() build) {
  try {
    return build();
  } on FormatException {
    rethrow;
  } on ArgumentError catch (error) {
    throw FormatException(error.message?.toString() ?? 'Invalid battle plan');
  } on TypeError {
    throw const FormatException('Invalid battle plan value types');
  }
}
