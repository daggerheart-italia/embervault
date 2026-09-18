import 'package:flutter/foundation.dart';

/// One bundled SRD reference entry (a class, a weapon, an ancestry, ...).
/// See ADR-006 for why this is one generic shape instead of a table per
/// category. [data] is the entry's full raw JSON object — the presentation
/// layer renders it generically (key/value + nested lists) rather than
/// through per-category widgets.
@immutable
class SrdReferenceEntry {
  const SrdReferenceEntry({
    required this.id,
    required this.category,
    required this.locale,
    required this.name,
    required this.tier,
    required this.data,
  });

  final String id;
  final String category;
  final String locale;
  final String name;
  final int? tier;
  final Map<String, dynamic> data;
}

/// Known bundled categories, in the display order the Library uses. Kept
/// as a plain list (not an enum in the DB) so a future asset update can add
/// a category without a migration — see ADR-006.
const List<String> srdReferenceCategories = [
  'class',
  'subclass',
  'domain',
  'ancestry',
  'community',
  'ability',
  'weapon',
  'armor',
  'item',
  'consumable',
  'transformation',
  'motherboardAugment',
];
