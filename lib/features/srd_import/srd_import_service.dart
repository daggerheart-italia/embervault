import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/constants/entity_types.dart';
import '../../core/logging/app_logger.dart';
import '../../core/storage/settings_store.dart';
import '../../data/db/app_database.dart' show AppDatabase;
import '../../shared/models/feat.dart';
import '../adversaries/domain/adversary.dart';
import '../adversaries/domain/adversary_repository.dart';
import '../environments/domain/environment.dart';
import '../environments/domain/environment_repository.dart';
import '../srd_reference/domain/srd_reference_entry.dart';
import '../srd_reference/domain/srd_reference_repository.dart';

/// Imports the bundled Daggerheart SRD dataset (ADR-006) into the local
/// database. Idempotent: re-running only updates `builtin`/bundled rows,
/// never touches homebrew content, and is a no-op once
/// [bundledDataVersion] has already been imported (tracked in
/// [SettingsStore] under `srd.importedVersion`).
class SrdImportService {
  SrdImportService({
    required this.database,
    required this.adversaryRepository,
    required this.environmentRepository,
    required this.srdReferenceRepository,
  });

  final AppDatabase database;
  final AdversaryRepository adversaryRepository;
  final EnvironmentRepository environmentRepository;
  final SrdReferenceRepository srdReferenceRepository;

  /// Bump this when the bundled `assets/srd/*.json` files change, so
  /// existing installs re-import on next launch.
  static const int bundledDataVersion = 2;

  static const _versionSettingKey = 'srd.importedVersion';

  /// A generic reference category and which asset files back it —
  /// `it` may be null if no translation is bundled yet (ADR-006).
  static const Map<String, ({String en, String? it})> _referenceFiles = {
    'ability': (en: 'abilities.json', it: 'abilities-it.json'),
    'ancestry': (en: 'ancestries.json', it: 'ancestries-it.json'),
    'armor': (en: 'armor.json', it: 'armor-it.json'),
    'class': (en: 'classes.json', it: 'classes-it.json'),
    'community': (en: 'communities.json', it: 'communities-it.json'),
    'consumable': (en: 'consumables.json', it: null),
    'domain': (en: 'domains.json', it: 'domains-it.json'),
    'item': (en: 'items.json', it: null),
    'subclass': (en: 'subclasses.json', it: null),
    'transformation': (en: 'transformations.json', it: null),
    'weapon': (en: 'weapons.json', it: 'weapons-it.json'),
  };

  Future<void> importIfNeeded(SettingsStore settings) async {
    final importedVersion = settings.get<int>(_versionSettingKey) ?? 0;
    if (importedVersion >= bundledDataVersion) return;
    await _runImport(settings);
  }

  /// Re-imports regardless of the stored version — for Settings > Data's
  /// "Refresh SRD content" action, so an edited bundled JSON file (e.g. a
  /// GM filling in a missing `-it.json` translation) can be picked up
  /// without waiting for a `bundledDataVersion` bump. Safe to call anytime:
  /// every builtin write is an upsert, and homebrew is never touched.
  Future<void> forceReimport(SettingsStore settings) => _runImport(settings);

  Future<void>? _inFlightImport;

  /// Runs the import at most once at a time. The startup seed
  /// ([importIfNeeded]) and the Settings "Refresh SRD content" action
  /// ([forceReimport]) can both fire while a previous import is still
  /// running; without this guard they would each re-import the whole
  /// dataset concurrently, doubling the work and logging "complete" twice.
  Future<void> _runImport(SettingsStore settings) {
    final inFlight = _inFlightImport;
    if (inFlight != null) return inFlight;
    final future = _doImport(settings);
    _inFlightImport = future;
    return future.whenComplete(() {
      if (identical(_inFlightImport, future)) _inFlightImport = null;
    });
  }

  Future<void> _doImport(SettingsStore settings) async {
    try {
      await importAll();
      await settings.set(_versionSettingKey, bundledDataVersion);
      AppLogger.instance.i('SRD import complete (version $bundledDataVersion)');
    } catch (error, stackTrace) {
      AppLogger.instance.e('SRD import failed', error, stackTrace);
      rethrow;
    }
  }

  Future<void> importAll() async {
    // Load and parse every asset up front so the write transaction stays
    // short (no asset I/O inside it) and all rows land in a single commit
    // rather than one fsync per row.
    final data = await _loadSrdData();
    await database.transaction(() => _writeSrdData(data));
  }

  Future<_SrdData> _loadSrdData() async {
    final references = <_ReferenceData>[];
    for (final entry in _referenceFiles.entries) {
      references.add(
        _ReferenceData(
          category: entry.key,
          en: await _loadJsonList(entry.value.en),
          it: entry.value.it == null
              ? null
              : await _loadJsonList(entry.value.it!),
        ),
      );
    }

    final motherboard = await _loadJsonObject('motherboard.json');
    final augments = (motherboard['augments'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    return _SrdData(
      adversaryEn: await _loadJsonList('adversaries.json'),
      adversaryIt: await _loadJsonList('adversaries-it.json'),
      environmentEn: await _loadJsonList('environments.json'),
      environmentIt: await _loadJsonList('environments-it.json'),
      references: references,
      motherboardAugments: augments,
    );
  }

  Future<void> _writeSrdData(_SrdData data) async {
    // Pass 1 — English is the source of truth: it fixes the canonical id
    // (deterministic slug) and the language-independent mechanics.
    for (final raw in data.adversaryEn) {
      final name = _string(raw, 'name');
      if (name.isEmpty) continue;
      await adversaryRepository.upsertBuiltin(
        _adversaryFromJson(raw, id: _adversaryId(name), locale: 'en'),
        locale: 'en',
      );
    }
    // Pass 2 — Italian translations, matched to the canonical id through the
    // `"original"` field (the original English name). The parent row already
    // exists, so only the translation row is written here.
    for (final raw in data.adversaryIt) {
      final original = _string(raw, 'original');
      if (original.isEmpty) continue;
      await adversaryRepository.upsertBuiltin(
        _adversaryFromJson(
          raw,
          id: _adversaryId(original),
          locale: 'it',
          originalName: original,
        ),
        locale: 'it',
      );
    }

    for (final raw in data.environmentEn) {
      final name = _string(raw, 'name');
      if (name.isEmpty) continue;
      await environmentRepository.upsertBuiltin(
        _environmentFromJson(raw, id: _environmentId(name), locale: 'en'),
        locale: 'en',
      );
    }
    for (final raw in data.environmentIt) {
      final original = _string(raw, 'original');
      if (original.isEmpty) continue;
      await environmentRepository.upsertBuiltin(
        _environmentFromJson(
          raw,
          id: _environmentId(original),
          locale: 'it',
          originalName: original,
        ),
        locale: 'it',
      );
    }

    for (final reference in data.references) {
      await _writeReferenceLocale(reference.category, 'en', reference.en);
      if (reference.it != null) {
        await _writeReferenceLocale(
          reference.category,
          'it',
          reference.it!,
        );
      }
    }

    for (final augment in data.motherboardAugments) {
      final name = _string(augment, 'name');
      if (name.isEmpty) continue;
      await srdReferenceRepository.upsert(
        SrdReferenceEntry(
          id: '',
          category: 'motherboardAugment',
          locale: 'en',
          name: name,
          tier: augment['tier'] == null ? null : _int(augment, 'tier'),
          data: augment,
        ),
      );
    }
  }

  Adversary _adversaryFromJson(
    Map<String, dynamic> raw, {
    required String id,
    required String locale,
    String originalName = '',
  }) => Adversary(
    id: id,
    campaignId: null,
    name: _string(raw, 'name'),
    originalName: originalName,
    tier: _int(raw, 'tier'),
    role: _string(raw, 'type'),
    description: _string(raw, 'description'),
    motivesAndTactics: _string(raw, 'motives_and_tactics'),
    difficulty: _int(raw, 'difficulty'),
    thresholds: _string(raw, 'thresholds'),
    hpMax: _int(raw, 'hp'),
    stressMax: _int(raw, 'stress'),
    attackModifier: _string(raw, 'atk'),
    attackName: _string(raw, 'attack'),
    attackRange: _string(raw, 'range'),
    damage: _string(raw, 'damage'),
    experience: _string(raw, 'experience'),
    feats: _feats(raw),
    source: AdversarySource.builtin,
    sourceBook: 'core',
    defaultLocale: 'en',
    activeLocale: locale,
    isFavorite: false,
  );

  Environment _environmentFromJson(
    Map<String, dynamic> raw, {
    required String id,
    required String locale,
    String originalName = '',
  }) => Environment(
    id: id,
    campaignId: null,
    name: _string(raw, 'name'),
    originalName: originalName,
    tier: _int(raw, 'tier'),
    type: _string(raw, 'type'),
    description: _string(raw, 'description'),
    impulses: _string(raw, 'impulses'),
    difficulty: _string(raw, 'difficulty'),
    potentialAdversaries: _string(raw, 'potential_adversaries'),
    feats: _feats(raw),
    source: EnvironmentSource.builtin,
    sourceBook: 'core',
    defaultLocale: 'en',
    activeLocale: locale,
    isFavorite: false,
  );

  /// Deterministic canonical id for an SRD adversary — e.g.
  /// `srd:adversary:acid-burrower`. Same input always yields the same id on
  /// every install, so encounters can reference it without name lookups.
  String _adversaryId(String name) => '$_adversaryIdPrefix${_slugify(name)}';

  String _environmentId(String name) => '$_environmentIdPrefix${_slugify(name)}';

  String _slugify(String name) {
    return name
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((part) => part.isNotEmpty)
        .join('-');
  }

  static const _adversaryIdPrefix = 'srd:adversary:';
  static const _environmentIdPrefix = 'srd:environment:';

  /// Legacy builtin rows (from the v1 importer, which assigned random UUIDs)
  /// that are superseded by a canonical-id row with the same name. These are
  /// what the Settings "SRD cleanup" action reconciles — never run
  /// automatically, only after the user confirms.
  Future<List<SrdDuplicate>> findLegacyDuplicates() async {
    final duplicates = <SrdDuplicate>[];

    final adversaries = await database.select(database.adversaries).get();
    final adversaryIds = adversaries.map((row) => row.id).toSet();
    for (final row in adversaries) {
      if (row.campaignId != null) continue;
      if (row.source.name != 'builtin') continue;
      if (row.id.startsWith(_adversaryIdPrefix)) continue;
      final canonicalId = _adversaryId(row.name);
      if (!adversaryIds.contains(canonicalId)) continue;
      duplicates.add(
        SrdDuplicate.adversary(row.id, canonicalId, row.name),
      );
    }

    final environments = await database.select(database.environments).get();
    final environmentIds = environments.map((row) => row.id).toSet();
    for (final row in environments) {
      if (row.campaignId != null) continue;
      if (row.source.name != 'builtin') continue;
      if (row.id.startsWith(_environmentIdPrefix)) continue;
      final canonicalId = _environmentId(row.name);
      if (!environmentIds.contains(canonicalId)) continue;
      duplicates.add(
        SrdDuplicate.environment(row.id, canonicalId, row.name),
      );
    }

    return duplicates;
  }

  /// Migrates every reference from each legacy duplicate to its canonical row
  /// and then deletes the legacy row, in one transaction. Returns how many
  /// duplicates were cleaned up. Safe to call repeatedly (idempotent once
  /// there are no duplicates left).
  Future<int> reconcileLegacyDuplicates() {
    return database.transaction(() async {
      final duplicates = await findLegacyDuplicates();
      for (final duplicate in duplicates) {
        if (duplicate.isAdversary) {
          await _migrateAdversaryReferences(
            duplicate.legacyId,
            duplicate.canonicalId,
          );
        } else {
          await _migrateEnvironmentReferences(
            duplicate.legacyId,
            duplicate.canonicalId,
          );
        }
        if (duplicate.isAdversary) {
          await (database.delete(database.adversaries)
                ..where((t) => t.id.equals(duplicate.legacyId)))
              .go();
        } else {
          await (database.delete(database.environments)
                ..where((t) => t.id.equals(duplicate.legacyId)))
              .go();
        }
      }
      return duplicates.length;
    });
  }

  Future<void> _migrateAdversaryReferences(String oldId, String newId) async {
    await database.customStatement(
      'UPDATE encounter_adversaries SET adversary_id = ? WHERE adversary_id = ?',
      [newId, oldId],
    );
    await _migratePolymorphicEntity(EntityTypes.adversary, oldId, newId);
  }

  Future<void> _migrateEnvironmentReferences(String oldId, String newId) async {
    await database.customStatement(
      'UPDATE encounters SET environment_id = ? WHERE environment_id = ?',
      [newId, oldId],
    );
    await _migratePolymorphicEntity(EntityTypes.environment, oldId, newId);
  }

  Future<void> _migratePolymorphicEntity(
    String type,
    String oldId,
    String newId,
  ) async {
    // Story Canvas cards.
    await database.customStatement(
      'UPDATE canvas_nodes SET entity_id = ? '
      'WHERE entity_type = ? AND entity_id = ?',
      [newId, type, oldId],
    );
    await _repointEntityLinks(type, oldId, newId);
    await _repointEntityTags(type, oldId, newId);
  }

  Future<void> _repointEntityLinks(
    String type,
    String oldId,
    String newId,
  ) async {
    await _repointEntityLinkColumn(
      type: type,
      oldId: oldId,
      newId: newId,
      source: true,
    );
    await _repointEntityLinkColumn(
      type: type,
      oldId: oldId,
      newId: newId,
      source: false,
    );
  }

  /// Re-points one side of an [EntityLinks] row, first dropping any row that
  /// would collide with an existing link after the move (the table's unique
  /// key is source+target).
  Future<void> _repointEntityLinkColumn({
    required String type,
    required String oldId,
    required String newId,
    required bool source,
  }) async {
    final typeColumn = source ? 'source_type' : 'target_type';
    final idColumn = source ? 'source_id' : 'target_id';
    final collision = source
        ? 'e2.source_type = entity_links.source_type '
            'AND e2.source_id = ? '
            'AND e2.target_type = entity_links.target_type '
            'AND e2.target_id = entity_links.target_id'
        : 'e2.source_type = entity_links.source_type '
            'AND e2.source_id = entity_links.source_id '
            'AND e2.target_type = entity_links.target_type '
            'AND e2.target_id = ?';
    await database.customStatement(
      'DELETE FROM entity_links WHERE $typeColumn = ? AND $idColumn = ? '
      'AND EXISTS (SELECT 1 FROM entity_links AS e2 WHERE $collision)',
      [type, oldId, newId],
    );
    await database.customStatement(
      'UPDATE entity_links SET $idColumn = ? '
      'WHERE $typeColumn = ? AND $idColumn = ?',
      [newId, type, oldId],
    );
  }

  Future<void> _repointEntityTags(
    String type,
    String oldId,
    String newId,
  ) async {
    await database.customStatement(
      'DELETE FROM entity_tags WHERE entity_type = ? AND entity_id = ? '
      'AND EXISTS (SELECT 1 FROM entity_tags AS e2 '
      'WHERE e2.tag_id = entity_tags.tag_id '
      'AND e2.entity_type = entity_tags.entity_type '
      'AND e2.entity_id = ?)',
      [type, oldId, newId],
    );
    await database.customStatement(
      'UPDATE entity_tags SET entity_id = ? '
      'WHERE entity_type = ? AND entity_id = ?',
      [newId, type, oldId],
    );
  }

  Future<void> _writeReferenceLocale(
    String category,
    String locale,
    List<Map<String, dynamic>> list,
  ) async {
    for (final raw in list) {
      final name = _string(raw, 'name');
      if (name.isEmpty) continue;
      await srdReferenceRepository.upsert(
        SrdReferenceEntry(
          id: '',
          category: category,
          locale: locale,
          name: name,
          tier: raw['tier'] == null ? null : _int(raw, 'tier'),
          data: raw,
        ),
      );
    }
  }

  Future<List<Map<String, dynamic>>> _loadJsonList(String fileName) async {
    final raw = await rootBundle.loadString('assets/srd/$fileName');
    return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _loadJsonObject(String fileName) async {
    final raw = await rootBundle.loadString('assets/srd/$fileName');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  List<Feat> _feats(Map<String, dynamic> raw) {
    final list = raw['feats'] as List<dynamic>? ?? const [];
    return list
        .cast<Map<String, dynamic>>()
        .map((f) => Feat(name: _string(f, 'name'), text: _string(f, 'text')))
        .toList();
  }

  String _string(Map<String, dynamic> raw, String key) =>
      (raw[key] as String?)?.trim() ?? '';

  /// SRD numeric fields are stored as strings in the JSON (e.g. `"14"`).
  int _int(Map<String, dynamic> raw, String key) {
    final value = raw[key];
    if (value is int) return value;
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }
}

/// Every parsed asset, loaded before the write transaction opens.
class _SrdData {
  _SrdData({
    required this.adversaryEn,
    required this.adversaryIt,
    required this.environmentEn,
    required this.environmentIt,
    required this.references,
    required this.motherboardAugments,
  });

  final List<Map<String, dynamic>> adversaryEn;
  final List<Map<String, dynamic>> adversaryIt;
  final List<Map<String, dynamic>> environmentEn;
  final List<Map<String, dynamic>> environmentIt;
  final List<_ReferenceData> references;
  final List<Map<String, dynamic>> motherboardAugments;
}

class _ReferenceData {
  _ReferenceData({
    required this.category,
    required this.en,
    required this.it,
  });

  final String category;
  final List<Map<String, dynamic>> en;
  final List<Map<String, dynamic>>? it;
}

/// A legacy builtin row (random UUID, from the v1 importer) that duplicates a
/// canonical-id row with the same name. Surfaced by
/// [SrdImportService.findLegacyDuplicates] and cleaned up by
/// [SrdImportService.reconcileLegacyDuplicates].
class SrdDuplicate {
  const SrdDuplicate._({
    required this.isAdversary,
    required this.legacyId,
    required this.canonicalId,
    required this.name,
  });

  factory SrdDuplicate.adversary(
    String legacyId,
    String canonicalId,
    String name,
  ) => SrdDuplicate._(
    isAdversary: true,
    legacyId: legacyId,
    canonicalId: canonicalId,
    name: name,
  );

  factory SrdDuplicate.environment(
    String legacyId,
    String canonicalId,
    String name,
  ) => SrdDuplicate._(
    isAdversary: false,
    legacyId: legacyId,
    canonicalId: canonicalId,
    name: name,
  );

  final bool isAdversary;
  final String legacyId;
  final String canonicalId;
  final String name;
}
