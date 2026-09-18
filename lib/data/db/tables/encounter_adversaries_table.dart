import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'adversaries_table.dart';
import 'encounters_table.dart';

/// A single adversary *instance* placed into an encounter — HP/Stress start
/// at the linked [Adversaries] template's max values and live independently
/// from there. Deleting the template adversary cascades here too: an
/// encounter instance with no template left to read stats from isn't
/// useful.
@DataClassName('EncounterAdversary')
class EncounterAdversaries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get encounterId =>
      text().references(Encounters, #id, onDelete: KeyAction.cascade)();
  TextColumn get adversaryId =>
      text().references(Adversaries, #id, onDelete: KeyAction.cascade)();

  /// e.g. "Raider #2" to tell duplicates apart — null uses the template's
  /// name as-is.
  TextColumn get customName => text().nullable()();
  IntColumn get currentHp => integer().withDefault(const Constant(0))();
  IntColumn get currentStress => integer().withDefault(const Constant(0))();
  BoolColumn get isDefeated => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
