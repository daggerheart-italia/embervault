import 'dart:convert';
import 'dart:io';

import 'package:embervault/features/encounter_board/domain/battle_points.dart';
import 'package:flutter_test/flutter_test.dart';

BattleLine line(
  BattleRole role, {
  String id = 'a',
  int quantity = 1,
  int tier = 1,
  int? manualCost,
  String reason = '',
}) => BattleLine(
  id: id,
  adversaryId: 'template-$id',
  role: role,
  tier: tier,
  quantity: quantity,
  manualUnitCost: manualCost,
  manualCostReason: reason,
);

BattlePlan plan({
  int pcs = 4,
  int tier = 1,
  List<BattleLine> lines = const [],
  BattleDifficulty difficulty = BattleDifficulty.normal,
  BattleDamageBoost boost = BattleDamageBoost.none,
}) => BattlePlan(
  name: 'Bridge encounter',
  pcCount: pcs,
  tier: tier,
  lines: lines,
  difficulty: difficulty,
  damageBoost: boost,
);

Map<String, dynamic> jsonCopy(BattlePlan value) =>
    jsonDecode(value.encode()) as Map<String, dynamic>;

void main() {
  group('Source-backed Battle Points vectors', () {
    test('base is 3N+2 for one, four and six PCs', () {
      expect(
        [
          for (final pcs in [1, 4, 6]) plan(pcs: pcs).calculate().base,
        ],
        [5, 14, 20],
      );
    });

    test(
      'empty four-PC preview includes no-heavy bonus but cannot compose',
      () {
        final result = plan().calculate();
        expect(result.base, 14);
        expect(result.adjustedBudget, 15);
        expect(result.spent, 0);
        expect(result.remaining, 15);
        expect(result.isComplete, isTrue);
        expect(result.canCompose, isFalse);
      },
    );

    test('a same-tier Bruiser spends four and removes no-heavy bonus', () {
      final result = plan(lines: [line(BattleRole.bruiser)]).calculate();
      expect(result.adjustedBudget, 14);
      expect(result.spent, 4);
      expect(result.remaining, 10);
      expect(result.canCompose, isTrue);
      expect(result.hasTierMismatch, isFalse);
    });

    test('two or more Solos subtract two once, including across selections', () {
      final two = plan(lines: [line(BattleRole.solo, quantity: 2)]).calculate();
      expect(two.adjustedBudget, 12);
      expect(two.spent, 10);
      expect(two.remaining, 2);
      final three = plan(
        lines: [
          line(BattleRole.solo, quantity: 2),
          line(BattleRole.solo, id: 'b'),
        ],
      ).calculate();
      expect(three.adjustedBudget, 12);
      expect(three.spent, 15);
      expect(three.remaining, -3);
      expect(three.overBudget, isTrue);
      // Structural validity does not erase the need for over-budget confirmation.
      expect(three.canCompose, isTrue);
      expect(
        three.adjustments.where(
          (a) => a.kind == BattleAdjustmentKind.multipleSolos,
        ),
        hasLength(1),
      );
    });

    test('lower-tier bonus applies once regardless of number or quantity', () {
      final one = plan(tier: 2, lines: [line(BattleRole.bruiser)]).calculate();
      expect(one.adjustedBudget, 15);
      expect(one.spent, 4);
      expect(one.remaining, 11);
      final two = plan(
        tier: 2,
        lines: [line(BattleRole.bruiser, quantity: 2)],
      ).calculate();
      expect(two.adjustedBudget, 15);
      expect(two.spent, 8);
      expect(two.remaining, 7);
      expect(
        two.adjustments.where((a) => a.kind == BattleAdjustmentKind.lowerTier),
        hasLength(1),
      );
      expect(two.tierMismatchLineIds, ['a']);
    });

    test('Standard, Support and one four-member minion group spend four', () {
      final result = plan(
        lines: [
          line(BattleRole.standard),
          line(BattleRole.support, id: 'support'),
          line(BattleRole.minion, id: 'group', quantity: 4),
        ],
      ).calculate();
      expect(result.adjustedBudget, 15);
      expect(result.spent, 4);
      expect(result.remaining, 11);
      expect(result.lineCosts, {'a': 2, 'support': 1, 'group': 1});
      expect(result.selectedQuantity, 6);
    });

    test('partial minion groups round up independently', () {
      expect(
        [
          for (final quantity in [0, 1, 4, 5, 8, 9])
            line(BattleRole.minion, quantity: quantity).costForPcCount(4),
        ],
        [0, 1, 1, 2, 2, 3],
      );
      final separate = plan(
        lines: [
          line(BattleRole.minion, quantity: 2),
          line(BattleRole.minion, id: 'b', quantity: 2),
        ],
      ).calculate();
      expect(separate.spent, 2);
      expect(
        plan(lines: [line(BattleRole.minion, quantity: 4)]).calculate().spent,
        1,
      );
      final result = plan(
        pcs: 6,
        lines: [
          line(BattleRole.bruiser),
          line(BattleRole.minion, id: 'b', quantity: 6),
        ],
      ).calculate();
      expect(result.adjustedBudget, 20);
      expect(result.spent, 5);
      expect(result.remaining, 15);
    });

    test(
      'difficulty and either damage boost apply once and can be removed',
      () {
        final initial = plan(lines: [line(BattleRole.bruiser)]);
        final input = initial.encode();
        for (final boost in [BattleDamageBoost.d4, BattleDamageBoost.static2]) {
          final changed = initial.copyWith(
            difficulty: BattleDifficulty.harder,
            damageBoost: boost,
          );
          final result = changed.calculate();
          expect(result.adjustedBudget, 14);
          expect(result.adjustments.map((a) => a.amount), [-2, 2]);
          final restored = changed.copyWith(
            difficulty: BattleDifficulty.normal,
            damageBoost: BattleDamageBoost.none,
          );
          expect(restored.calculate().adjustments, isEmpty);
          expect(restored.encode(), input);
        }
        expect(
          initial
              .copyWith(difficulty: BattleDifficulty.easier)
              .calculate()
              .adjustedBudget,
          13,
        );
        expect(initial.encode(), input);
      },
    );

    test('higher tier warns without inventing scaling or a budget bonus', () {
      final result = plan(
        lines: [line(BattleRole.bruiser, tier: 3)],
      ).calculate();
      expect(result.adjustedBudget, 14);
      expect(result.hasTierMismatch, isTrue);
      expect(result.tierMismatchLineIds, ['a']);
    });

    test('all canonical roles have the SRD cost', () {
      final expected = <BattleRole, int>{
        BattleRole.minion: 1,
        BattleRole.social: 1,
        BattleRole.support: 1,
        BattleRole.horde: 2,
        BattleRole.ranged: 2,
        BattleRole.skulk: 2,
        BattleRole.standard: 2,
        BattleRole.leader: 3,
        BattleRole.bruiser: 4,
        BattleRole.solo: 5,
      };
      for (final entry in expected.entries) {
        expect(
          line(
            entry.key,
            quantity: entry.key == BattleRole.minion ? 4 : 1,
          ).costForPcCount(4),
          entry.value,
        );
      }
    });
  });

  group('Explicit homebrew and manual costs', () {
    test(
      'unclassified selection is incomplete and never gets a free cost/bonus',
      () {
        final result = plan(lines: [line(BattleRole.unknown)]).calculate();
        expect(result.isComplete, isFalse);
        expect(result.canCompose, isFalse);
        expect(result.unknownCostLineIds, ['a']);
        expect(result.lineCosts.containsKey('a'), isFalse);
        expect(result.adjustedBudget, 14);
        final zero = plan(
          lines: [line(BattleRole.unknown, quantity: 0)],
        ).calculate();
        expect(zero.isComplete, isTrue);
        expect(zero.adjustedBudget, 15);
        expect(zero.canCompose, isFalse);
      },
    );

    test('explicit manual zero is meaningful but requires an explanation', () {
      expect(
        () => line(BattleRole.unknown, manualCost: 0),
        throwsArgumentError,
      );
      final resolved = plan(
        lines: [
          line(
            BattleRole.unknown,
            manualCost: 0,
            reason: 'Narrative bystander',
          ),
        ],
      ).calculate();
      expect(resolved.canCompose, isTrue);
      expect(resolved.spent, 0);
      expect(resolved.lineCosts['a'], 0);
      expect(
        resolved.adjustedBudget,
        14,
      ); // Still unclassified, not a light role.
      expect(
        () => line(BattleRole.bruiser, manualCost: 3),
        throwsArgumentError,
      );
      expect(line(BattleRole.bruiser, manualCost: 4).costForPcCount(4), 4);
    });

    test(
      'manual override can be cleared and reasons survive serialization',
      () {
        final custom = line(
          BattleRole.minion,
          quantity: 5,
          manualCost: 3,
          reason: 'Stronger homebrew group',
        );
        expect(custom.costForPcCount(4), 6);
        expect(custom.copyWith(clearManualCost: true).costForPcCount(4), 2);
        final adjusted = plan(
          lines: [custom],
        ).copyWith(manualAdjustment: -3, manualReason: 'Exhausted party');
        final result = adjusted.calculate();
        expect(result.adjustments.last.kind, BattleAdjustmentKind.manual);
        expect(result.adjustments.last.amount, -3);
        expect(result.adjustments.last.reason, 'Exhausted party');
        expect(
          BattlePlan.decode(adjusted.encode()).encode(),
          adjusted.encode(),
        );
        expect(() => adjusted.copyWith(manualReason: ' '), throwsArgumentError);
        expect(
          adjusted
              .copyWith(manualAdjustment: 0, manualReason: '')
              .calculate()
              .adjustments
              .any((a) => a.kind == BattleAdjustmentKind.manual),
          isFalse,
        );
      },
    );
  });

  group('Role normalization and stable codecs', () {
    test(
      'every bundled Italian source role maps to its English canonical role',
      () {
        final english =
            jsonDecode(File('assets/srd/adversaries.json').readAsStringSync())
                as List;
        final italian =
            jsonDecode(
                  File('assets/srd/adversaries-it.json').readAsStringSync(),
                )
                as List;
        final byName = {
          for (final row in english)
            row['name'] as String: row['type'] as String,
        };
        for (final row in italian) {
          final source = byName[row['original']];
          expect(source, isNotNull, reason: row['original'] as String);
          final role = BattleRole.fromSource(source!);
          expect(role, isNot(BattleRole.unknown), reason: source);
          expect(
            BattleRole.fromSource(row['type'] as String),
            role,
            reason: row['type'] as String,
          );
        }
        expect(BattleRole.fromSource('  HORDE (3/HP)  '), BattleRole.horde);
        expect(BattleRole.fromSource('Orda (3/PF)'), BattleRole.horde);
        expect(BattleRole.fromSource('Horde-special'), BattleRole.unknown);
        expect(BattleRole.fromSource('My homebrew role'), BattleRole.unknown);
      },
    );

    test('round trip preserves selections, rule identity and custom names', () {
      final original = BattlePlan(
        name: 'Il ponte',
        pcCount: 6,
        tier: 2,
        lines: [
          BattleLine(
            id: 'minions',
            adversaryId: 'guard',
            role: BattleRole.minion,
            quantity: 7,
            tier: 2,
            displayName: 'Guardia',
            sourceRole: 'Minion',
            sourceBook: 'core',
            customName: '  Sentinelle  ',
          ),
        ],
        damageBoost: BattleDamageBoost.d4,
      );
      final restored = BattlePlan.decode(original.encode());
      expect(restored.encode(), original.encode());
      expect(restored.rulesVersion, battlePointsRulesVersion);
      expect(restored.lines.single.customName, 'Sentinelle');
      expect(
        restored.lines.single.copyWith(clearCustomName: true).customName,
        isNull,
      );
      expect(restored.lines.single.sourceRole, 'Minion');
      expect(restored.calculate().lineCosts, original.calculate().lineCosts);
    });

    test(
      'optional environment round trips and older schema1 drafts still load',
      () {
        final selected = plan(
          lines: [line(BattleRole.standard)],
        ).copyWith(environmentId: 'forest');
        expect(BattlePlan.decode(selected.encode()).environmentId, 'forest');
        expect(selected.copyWith(clearEnvironment: true).environmentId, isNull);
        final legacy = selected.toJson()..remove('environmentId');
        expect(BattlePlan.fromJson(legacy).environmentId, isNull);
        expect(() => selected.copyWith(environmentId: ''), throwsArgumentError);
        expect(
          () => BattlePlan.fromJson(selected.toJson()..['environmentId'] = 1),
          throwsFormatException,
        );
      },
    );

    test('plan and result collections are immutable snapshots', () {
      final entries = [line(BattleRole.standard)];
      final original = plan(lines: entries);
      entries.clear();
      expect(original.lines, hasLength(1));
      expect(() => original.lines.clear(), throwsUnsupportedError);
      final result = original.calculate();
      expect(() => result.lineCosts.clear(), throwsUnsupportedError);
      expect(() => result.adjustments.clear(), throwsUnsupportedError);
      expect(() => result.tierMismatchLineIds.clear(), throwsUnsupportedError);
    });

    test('invalid typed inputs and technical limits are rejected', () {
      expect(() => plan(pcs: 0), throwsArgumentError);
      expect(() => plan(pcs: -1), throwsArgumentError);
      expect(() => plan(pcs: maxBattlePcCount + 1), throwsArgumentError);
      expect(() => plan(tier: 5), throwsArgumentError);
      expect(
        () => line(BattleRole.standard, quantity: -1),
        throwsArgumentError,
      );
      expect(
        () => line(BattleRole.standard, quantity: maxBattleQuantity + 1),
        throwsArgumentError,
      );
      expect(() => line(BattleRole.standard, id: ' '), throwsArgumentError);
      expect(
        () => BattleLine(id: 'a', adversaryId: '', role: BattleRole.standard),
        throwsArgumentError,
      );
      expect(
        () => plan(lines: [line(BattleRole.standard), line(BattleRole.minion)]),
        throwsArgumentError,
      );
      expect(
        () => plan(
          lines: [
            line(BattleRole.minion, quantity: maxBattleQuantity),
            line(BattleRole.minion, id: 'b'),
          ],
        ),
        throwsArgumentError,
      );
      expect(
        () => line(BattleRole.unknown, manualCost: -1, reason: 'Bad'),
        throwsArgumentError,
      );
      expect(
        () => plan().copyWith(
          manualAdjustment: maxBattleManualAdjustment + 1,
          manualReason: 'Bad',
        ),
        throwsArgumentError,
      );
      expect(
        () => plan().copyWith(rulesVersion: 'unverified-future-rules'),
        throwsArgumentError,
      );
      expect(
        BattlePlan(lines: [line(BattleRole.standard)]).calculate().canCompose,
        isFalse,
      );
    });

    test(
      'fractional/negative/non-numeric JSON and unsupported versions fail',
      () {
        final valid = plan(lines: [line(BattleRole.bruiser)]);
        final mutations = <void Function(Map<String, dynamic>)>[
          (j) => j['pcCount'] = 0,
          (j) => j['pcCount'] = 1.5,
          (j) => j['pcCount'] = '4',
          (j) => j['pcCount'] = true,
          (j) => j['tier'] = 1.5,
          (j) => j['schemaVersion'] = 2,
          (j) => j['rulesVersion'] = 'not-supported',
          (j) => j['difficulty'] = 'easier-and-harder',
          (j) => j['damageBoost'] = 'both',
          (j) => j['manualAdjustment'] = double.infinity,
          (j) => j['lines'][0]['quantity'] = -1,
          (j) => j['lines'][0]['quantity'] = 0.5,
          (j) => j['lines'][0]['manualUnitCost'] = 1.5,
          (j) => j['lines'][0]['role'] = 'Bruto',
          (j) => j['lines'][0]['adversaryId'] = '',
          (j) => j['lines'] = {},
        ];
        for (final mutate in mutations) {
          final input = jsonCopy(valid);
          mutate(input);
          expect(() => BattlePlan.fromJson(input), throwsFormatException);
        }
        expect(() => BattlePlan.decode('[]'), throwsFormatException);
        expect(() => BattlePlan.decode('{broken'), throwsFormatException);
        expect(() => BattlePlan.fromJson({}), throwsFormatException);
        expect(
          () => BattlePlan.decode(' ' * (maxBattlePlanJsonBytes + 1)),
          throwsFormatException,
        );
      },
    );
  });
}
