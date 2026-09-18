import 'srd_reference_entry.dart';

abstract class SrdReferenceRepository {
  /// All entries in [category] for [locale], falling back to English for
  /// any [category] the current locale has no translation for yet (the
  /// bundled Italian dataset is partial — see ADR-006).
  Stream<List<SrdReferenceEntry>> watchByCategory(
    String category,
    String locale,
  );

  Stream<List<SrdReferenceEntry>> watchSearch(String query, String locale);

  /// Used only by the SRD importer (ADR-006).
  Future<void> upsert(SrdReferenceEntry entry);
}
