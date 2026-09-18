import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Generic bucket for bundled SRD content that Embervault only needs to
/// *display*, not track live state for — classes, subclasses, domains,
/// ancestries, communities, abilities, weapons, armor, items, consumables,
/// transformations. See ADR-006: a bespoke table per category isn't worth
/// it for read-only reference content.
///
/// [category] values are freeform (matching the bundled asset file names,
/// e.g. "class", "weapon") rather than an enum, so a future asset update
/// can add a new category without a migration.
@DataClassName('SrdReferenceEntry')
class SrdReferenceEntries extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get category => text()();
  TextColumn get locale => text()();
  TextColumn get name => text()();
  IntColumn get tier => integer().nullable()();

  /// The full raw JSON object for this entry, for detail rendering.
  TextColumn get dataJson => text()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {category, locale, name},
  ];
}
