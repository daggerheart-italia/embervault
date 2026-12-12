import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart' as db;
import '../../../data/db/tables/adversaries_table.dart' as db;
import '../../../core/constants/entity_types.dart';
import '../../attachments/data/attachment_service.dart';
import '../domain/campaign_import_result.dart';
import '../domain/campaign_portability_exceptions.dart';
import '../../world/domain/world_entry.dart';

const _formatVersion = 8;
const _attachmentsDir = 'attachments/';
const _dataFileName = 'data.json';

/// Exports/imports a single campaign as a `.dhcampaign` file — a zip
/// containing one `data.json` with every row that belongs to that campaign,
/// across every table. A GM can hand this file to another GM, or use it as
/// a manual backup of one campaign.
///
/// Row ids are preserved as-is rather than remapped on import — see
/// `CampaignAlreadyExistsException`. Two references don't survive a plain
/// id copy, though: an Encounter's `environmentId` and an
/// `EncounterAdversary`'s `adversaryId` can point at a *builtin* (SRD)
/// Environment/Adversary, and builtin rows get fresh, install-specific ids
/// the first time `SrdImportService` seeds them (see ARCHITECTURE.md) — the
/// same "Frost Wolf" has a different id on every install. Those two are
/// exported with an extra name field and re-resolved by name on import
/// instead of by id.
class CampaignPortabilityService {
  CampaignPortabilityService(this._db, [this._attachments]);

  final db.AppDatabase _db;
  final Future<AttachmentService> Function()? _attachments;

  Future<Uint8List> exportCampaign(String campaignId) async {
    final campaign = await (_db.select(
      _db.campaigns,
    )..where((t) => t.id.equals(campaignId))).getSingle();

    final notes = await (_db.select(
      _db.notes,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final sessions = await (_db.select(
      _db.sessions,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final tags = await (_db.select(
      _db.tags,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final characters = await (_db.select(
      _db.characters,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final countdowns = await (_db.select(
      _db.countdowns,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final adversaries = await (_db.select(
      _db.adversaries,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final environments = await (_db.select(
      _db.environments,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final encounters = await (_db.select(
      _db.encounters,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final canvasNodes = await (_db.select(
      _db.canvasNodes,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final maps = await (_db.select(
      _db.campaignMaps,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final mapPins = maps.isEmpty
        ? const <db.MapPinRow>[]
        : await (_db.select(
            _db.mapPins,
          )..where((t) => t.mapId.isIn(maps.map((m) => m.id)))).get();
    final tracks = await (_db.select(
      _db.timelineTracks,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final timelineEvents = tracks.isEmpty
        ? const <db.TimelineEventRow>[]
        : await (_db.select(
            _db.timelineEvents,
          )..where((t) => t.trackId.isIn(tracks.map((x) => x.id)))).get();
    final fearHistory = await (_db.select(
      _db.fearHistory,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final worldEntries = await (_db.select(
      _db.worldEntries,
    )..where((t) => t.campaignId.equals(campaignId))).get();

    final tagIds = tags.map((t) => t.id).toSet();
    final entityTags = tagIds.isEmpty
        ? const <db.EntityTag>[]
        : await (_db.select(
            _db.entityTags,
          )..where((t) => t.tagId.isIn(tagIds))).get();

    final entityLinks = await (_db.select(
      _db.entityLinks,
    )..where((t) => t.campaignId.equals(campaignId))).get();

    final encounterIds = encounters.map((e) => e.id).toSet();
    final encounterAdversaries = encounterIds.isEmpty
        ? const <db.EncounterAdversary>[]
        : await (_db.select(
            _db.encounterAdversaries,
          )..where((t) => t.encounterId.isIn(encounterIds))).get();

    // Resolve builtin-template names once, in bulk, for the two references
    // that don't survive a plain id copy (see class doc).
    final referencedAdversaryIds = encounterAdversaries
        .map((e) => e.adversaryId)
        .toSet();
    final referencedEnvironmentIds = encounters
        .map((e) => e.environmentId)
        .whereType<String>()
        .toSet();
    final builtinAdversaryNames = await _builtinAdversaryNamesById(
      referencedAdversaryIds,
    );
    final builtinEnvironmentNames = await _builtinEnvironmentNamesById(
      referencedEnvironmentIds,
    );

    final attachmentRows = await (_db.select(
      _db.attachments,
    )..where((t) => t.campaignId.equals(campaignId))).get();
    final attachmentService = await _attachments?.call();

    final data = <String, dynamic>{
      'attachments': [for (final a in attachmentRows) a.toJson()],
      'manifest': {
        'formatVersion': _formatVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'campaignName': campaign.name,
      },
      'campaign': campaign.toJson(),
      'notes': notes.map((e) => e.toJson()).toList(),
      'worldEntries': worldEntries.map((e) => e.toJson()).toList(),
      'sessions': sessions.map((e) => e.toJson()).toList(),
      'tags': tags.map((e) => e.toJson()).toList(),
      'characters': characters.map((e) => e.toJson()).toList(),
      'countdowns': countdowns.map((e) => e.toJson()).toList(),
      'adversaries': adversaries.map((e) => e.toJson()).toList(),
      'environments': environments.map((e) => e.toJson()).toList(),
      'encounters': [
        for (final e in encounters)
          {
            ...e.toJson(),
            'builtinEnvironmentName': e.environmentId == null
                ? null
                : builtinEnvironmentNames[e.environmentId],
          },
      ],
      'canvasNodes': canvasNodes.map((e) => e.toJson()).toList(),
      'timelineTracks': tracks.map((e) => e.toJson()).toList(),
      'timelineEvents': timelineEvents.map((e) => e.toJson()).toList(),
      'maps': maps.map((e) => e.toJson()).toList(),
      'mapPins': mapPins.map((e) => e.toJson()).toList(),
      'fearHistory': fearHistory.map((e) => e.toJson()).toList(),
      'entityTags': entityTags.map((e) => e.toJson()).toList(),
      'entityLinks': entityLinks.map((e) => e.toJson()).toList(),
      'encounterAdversaries': [
        for (final ea in encounterAdversaries)
          {
            ...ea.toJson(),
            'builtinAdversaryName': builtinAdversaryNames[ea.adversaryId],
          },
      ],
    };

    final jsonBytes = utf8.encode(jsonEncode(data));
    final archive = Archive()
      ..addFile(ArchiveFile(_dataFileName, jsonBytes.length, jsonBytes));
    for (final row in attachmentRows) {
      final bytes = await attachmentService?.readBytes(row);
      if (bytes == null) continue;
      archive.addFile(
        ArchiveFile(
          '$_attachmentsDir${row.id}.${row.extension}',
          bytes.length,
          bytes,
        ),
      );
    }
    final zipBytes = ZipEncoder().encode(archive);
    return Uint8List.fromList(zipBytes);
  }

  /// [ids] -> name, but only for the ones that are builtin (global,
  /// `campaignId == null`) — homebrew rows are already in the export by id,
  /// so they don't need name resolution.
  Future<Map<String, String>> _builtinAdversaryNamesById(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await (_db.select(
      _db.adversaries,
    )..where((t) => t.id.isIn(ids) & t.campaignId.isNull())).get();
    return {for (final r in rows) r.id: r.name};
  }

  Future<Map<String, String>> _builtinEnvironmentNamesById(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await (_db.select(
      _db.environments,
    )..where((t) => t.id.isIn(ids) & t.campaignId.isNull())).get();
    return {for (final r in rows) r.id: r.name};
  }

  Future<CampaignImportResult> importCampaign(Uint8List zipBytes) async {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (_) {
      throw const InvalidCampaignFileException('Not a valid .dhcampaign file.');
    }
    final dataFile = archive.findFile(_dataFileName);
    if (dataFile == null) {
      throw const InvalidCampaignFileException('Not a valid .dhcampaign file.');
    }

    final Map<String, dynamic> data;
    try {
      data =
          jsonDecode(utf8.decode(dataFile.content as List<int>))
              as Map<String, dynamic>;
    } catch (_) {
      throw const InvalidCampaignFileException('Not a valid .dhcampaign file.');
    }

    final manifest = data['manifest'] as Map<String, dynamic>?;
    final formatVersion = manifest?['formatVersion'] as int?;
    if (formatVersion == null) {
      throw const InvalidCampaignFileException('Not a valid .dhcampaign file.');
    }
    if (formatVersion > _formatVersion) {
      throw const UnsupportedCampaignFormatException();
    }

    final campaignJson = Map<String, dynamic>.from(data['campaign'] as Map);
    final campaignId = campaignJson['id'] as String;
    final campaignName =
        manifest!['campaignName'] as String? ?? campaignJson['name'] as String;

    final existing = await (_db.select(
      _db.campaigns,
    )..where((t) => t.id.equals(campaignId))).getSingleOrNull();
    if (existing != null) {
      throw CampaignAlreadyExistsException(campaignName);
    }

    final worldRows = <Map<String, dynamic>>[];
    try {
      for (final row in _rows(data, 'worldEntries')) {
        if (row['campaignId'] != campaignId) {
          throw const FormatException('Foreign world entry');
        }
        WorldEntryKind.values.byName(row['kind'] as String);
        final properties = row['propertiesJson'] as String? ?? '[]';
        final blocks = row['blocksJson'] as String? ?? '[]';
        decodeWorldProperties(properties);
        decodeWorldBlocks(blocks);
        worldRows.add({
          ...row,
          'propertiesJson': properties,
          'blocksJson': blocks,
        });
      }
    } catch (_) {
      throw const InvalidCampaignFileException('Invalid world metadata.');
    }
    // Attachments are validated like any other untrusted input: owner scope,
    // type, size and the file's presence in the zip. Rows without a file are
    // dropped rather than imported dangling.
    final attachmentRows = <db.AttachmentRow>[];
    final attachmentBytes = <db.AttachmentRow, Uint8List>{};
    try {
      for (final raw in _rows(data, 'attachments')) {
        final row = db.AttachmentRow.fromJson(raw);
        final file = archive.findFile(
          '$_attachmentsDir${row.id}.${row.extension}',
        );
        if (row.campaignId != campaignId ||
            !attachmentExtensions.contains(row.extension) ||
            !EntityTypes.all.contains(row.ownerType) ||
            file == null) {
          if (file == null && row.campaignId == campaignId) continue;
          throw const FormatException('Invalid attachment');
        }
        final bytes = Uint8List.fromList(file.content as List<int>);
        if (bytes.isEmpty || bytes.length > attachmentMaxBytes) {
          throw const FormatException('Invalid attachment size');
        }
        attachmentRows.add(row);
        attachmentBytes[row] = bytes;
      }
    } catch (_) {
      throw const InvalidCampaignFileException('Invalid attachments.');
    }
    final attachmentService = attachmentRows.isEmpty
        ? null
        : await _attachments?.call();
    if (attachmentService != null) {
      for (final row in attachmentRows) {
        await attachmentService.writeBytes(row, attachmentBytes[row]!);
      }
    }
    try {
      await _db.transaction(() async {
        await _db
            .into(_db.campaigns)
            .insert(db.Campaign.fromJson(campaignJson).toCompanion(false));

        // A note's parent must be in the same file; a dangling or cyclic
        // parentId from a hand-edited file is dropped rather than imported.
        final noteRows = [
          for (final row in _rows(data, 'notes'))
            db.Note.fromJson({'gmOnly': false, ...row}),
        ];
        final noteIds = {for (final n in noteRows) n.id};
        final parentOf = {for (final n in noteRows) n.id: n.parentId};
        bool inCycle(String id) {
          final seen = <String>{};
          for (String? c = id; c != null; c = parentOf[c]) {
            if (!seen.add(c)) return true;
          }
          return false;
        }

        for (final note in noteRows) {
          final valid =
              note.parentId == null ||
              (noteIds.contains(note.parentId) && !inCycle(note.id));
          await _db
              .into(_db.notes)
              .insert(
                (valid ? note : note.copyWith(parentId: const Value(null)))
                    .toCompanion(false),
              );
        }
        for (final row in worldRows) {
          await _db
              .into(_db.worldEntries)
              .insert(
                db.WorldEntryRow.fromJson({
                  'gmOnly': false,
                  ...row,
                }).toCompanion(false),
              );
        }
        for (final row in _rows(data, 'sessions')) {
          await _db
              .into(_db.sessions)
              .insert(db.Session.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'tags')) {
          await _db
              .into(_db.tags)
              .insert(db.Tag.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'characters')) {
          await _db
              .into(_db.characters)
              .insert(db.Character.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'countdowns')) {
          await _db
              .into(_db.countdowns)
              .insert(db.Countdown.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'adversaries')) {
          await _db
              .into(_db.adversaries)
              .insert(db.Adversary.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'environments')) {
          await _db
              .into(_db.environments)
              .insert(db.Environment.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'encounters')) {
          var companion = db.Encounter.fromJson(row).toCompanion(false);
          final builtinName = row['builtinEnvironmentName'] as String?;
          if (builtinName != null) {
            final template = await _resolveBuiltinEnvironmentId(builtinName);
            companion = companion.copyWith(environmentId: Value(template));
          }
          await _db.into(_db.encounters).insert(companion);
        }
        final trackIds = <String>{};
        for (final row in _rows(data, 'timelineTracks')) {
          final track = db.TimelineTrackRow.fromJson(row);
          trackIds.add(track.id);
          await _db.into(_db.timelineTracks).insert(track.toCompanion(false));
        }
        for (final row in _rows(data, 'timelineEvents')) {
          final event = db.TimelineEventRow.fromJson(row);
          if (!trackIds.contains(event.trackId)) continue; // foreign track
          await _db.into(_db.timelineEvents).insert(event.toCompanion(false));
        }
        final mapIds = <String>{};
        for (final row in _rows(data, 'maps')) {
          final map = db.MapRow.fromJson(row);
          mapIds.add(map.id);
          await _db.into(_db.campaignMaps).insert(map.toCompanion(false));
        }
        for (final row in _rows(data, 'mapPins')) {
          final pin = db.MapPinRow.fromJson(row);
          if (!mapIds.contains(pin.mapId)) continue; // pin of a foreign map
          await _db
              .into(_db.mapPins)
              .insert(
                pin
                    .copyWith(
                      x: pin.x.clamp(0.0, 1.0),
                      y: pin.y.clamp(0.0, 1.0),
                    )
                    .toCompanion(false),
              );
        }
        for (final row in _rows(data, 'canvasNodes')) {
          await _db
              .into(_db.canvasNodes)
              .insert(
                db.CanvasNode.fromJson({
                  'kind': row['entityType'] != null ? 'entity' : 'sticky',
                  'title': '',
                  'width': 160.0,
                  'height': 0.0,
                  ...row,
                }).toCompanion(false),
              );
        }
        for (final row in _rows(data, 'fearHistory')) {
          await _db
              .into(_db.fearHistory)
              .insert(db.FearHistoryEntry.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'entityTags')) {
          await _db
              .into(_db.entityTags)
              .insert(db.EntityTag.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'entityLinks')) {
          await _db
              .into(_db.entityLinks)
              .insert(db.EntityLink.fromJson(row).toCompanion(false));
        }
        for (final row in _rows(data, 'encounterAdversaries')) {
          var companion = db.EncounterAdversary.fromJson(
            row,
          ).toCompanion(false);
          final builtinName = row['builtinAdversaryName'] as String?;
          if (builtinName != null) {
            final templateId = await _resolveBuiltinAdversaryId(builtinName);
            if (templateId == null) {
              // The SRD adversary this instance used no longer exists (or was
              // renamed) on this install — skip it rather than insert a
              // dangling reference.
              continue;
            }
            companion = companion.copyWith(adversaryId: Value(templateId));
          }
          await _db.into(_db.encounterAdversaries).insert(companion);
        }
        if (attachmentService != null) {
          for (final row in attachmentRows) {
            await _db.into(_db.attachments).insert(row.toCompanion(false));
          }
        }
      });
    } catch (_) {
      await attachmentService?.deleteFiles(attachmentRows);
      rethrow;
    }

    return CampaignImportResult(
      campaignId: campaignId,
      campaignName: campaignName,
    );
  }

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String key) {
    final list = data[key] as List?;
    if (list == null) return const [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Resolves a builtin adversary's id by name on this install. Builtin rows
  /// can be duplicated (a legacy UUID row plus the canonical `srd:adversary:`
  /// row for the same name) before the in-app cleanup runs, so rather than
  /// relying on `getSingleOrNull` (which throws on multiple matches) we
  /// prefer the canonical id when present and fall back to the first row.
  Future<String?> _resolveBuiltinAdversaryId(String name) async {
    final rows =
        await (_db.select(_db.adversaries)..where(
              (t) =>
                  t.campaignId.isNull() &
                  t.source.equalsValue(db.AdversarySource.builtin) &
                  t.name.equals(name),
            ))
            .get();
    return _preferCanonicalId(rows.map((r) => r.id), _adversaryIdPrefix);
  }

  Future<String?> _resolveBuiltinEnvironmentId(String name) async {
    final rows =
        await (_db.select(_db.environments)..where(
              (t) =>
                  t.campaignId.isNull() &
                  t.source.equalsValue(db.AdversarySource.builtin) &
                  t.name.equals(name),
            ))
            .get();
    return _preferCanonicalId(rows.map((r) => r.id), _environmentIdPrefix);
  }

  static String? _preferCanonicalId(Iterable<String> ids, String prefix) {
    final list = ids.toList();
    if (list.isEmpty) return null;
    for (final id in list) {
      if (id.startsWith(prefix)) return id;
    }
    return list.first;
  }

  static const _adversaryIdPrefix = 'srd:adversary:';
  static const _environmentIdPrefix = 'srd:environment:';
}
