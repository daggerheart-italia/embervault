import 'srd_reference_entry.dart';

abstract class SrdReferenceRepository {
  Stream<SrdReferenceEntry?> watchById(String id);

  /// All entries in [category] for [locale], falling back to English for
  /// any [category] the current locale has no translation for yet (see
  /// ADR-006).
  Stream<List<SrdReferenceEntry>> watchByCategory(
    String category,
    String locale,
  );

  Stream<List<SrdReferenceEntry>> watchSearch(String query, String locale);

  /// Used only by the SRD importer (ADR-006).
  Future<void> upsert(SrdReferenceEntry entry);

  /// Deletes every entry in [category]/[locale] whose name is not in [names].
  /// Used by the SRD importer to drop rows for entries that were renamed or
  /// removed from the bundled JSON.
  Future<void> deleteMissing(
    String category,
    String locale,
    List<String> names,
  );
}
