import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../core/logging/app_logger.dart';
import '../../core/storage/settings_store.dart';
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
    required this.adversaryRepository,
    required this.environmentRepository,
    required this.srdReferenceRepository,
  });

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

  Future<void> _runImport(SettingsStore settings) async {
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
    await _importAdversaries();
    await _importEnvironments();
    for (final entry in _referenceFiles.entries) {
      await _importReferenceFile(
        category: entry.key,
        en: entry.value.en,
        it: entry.value.it,
      );
    }
    await _importMotherboard();
  }

  Future<void> _importAdversaries() async {
    // Pass 1 — English is the source of truth: it fixes the canonical id
    // (deterministic slug) and the language-independent mechanics.
    final enList = await _loadJsonList('adversaries.json');
    for (final raw in enList) {
      final name = _string(raw, 'name');
      if (name.isEmpty) continue;
      await adversaryRepository.upsertBuiltin(
        _adversaryFromJson(raw, id: _adversaryId(name), locale: 'en'),
        locale: 'en',
      );
    }

    // Pass 2 — Italian translations, matched to the canonical id through the
    // `"original"` field (which carries the original English name). The parent
    // row already exists, so only the translation row is written here.
    final itList = await _loadJsonList('adversaries-it.json');
    for (final raw in itList) {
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
  }

  Future<void> _importEnvironments() async {
    final enList = await _loadJsonList('environments.json');
    for (final raw in enList) {
      final name = _string(raw, 'name');
      if (name.isEmpty) continue;
      await environmentRepository.upsertBuiltin(
        _environmentFromJson(raw, id: _environmentId(name), locale: 'en'),
        locale: 'en',
      );
    }

    final itList = await _loadJsonList('environments-it.json');
    for (final raw in itList) {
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
  String _adversaryId(String name) => 'srd:adversary:${_slugify(name)}';

  String _environmentId(String name) => 'srd:environment:${_slugify(name)}';

  String _slugify(String name) {
    return name
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((part) => part.isNotEmpty)
        .join('-');
  }

  Future<void> _importReferenceFile({
    required String category,
    required String en,
    String? it,
  }) async {
    await _importReferenceLocale(
      category: category,
      locale: 'en',
      fileName: en,
    );
    if (it != null) {
      await _importReferenceLocale(
        category: category,
        locale: 'it',
        fileName: it,
      );
    }
  }

  Future<void> _importReferenceLocale({
    required String category,
    required String locale,
    required String fileName,
  }) async {
    final list = await _loadJsonList(fileName);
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

  Future<void> _importMotherboard() async {
    final raw = await _loadJsonObject('motherboard.json');
    final augments = (raw['augments'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    for (final augment in augments) {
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
