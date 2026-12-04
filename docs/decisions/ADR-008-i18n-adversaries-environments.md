**English** | [Italiano](ADR-008-i18n-adversaries-environments.it.md)

# ADR-008: Internationalization Architecture for SRD Data, Adversaries, Environments and Homebrew

## Status
Implemented (schema v6 + v7, two-pass import, GC, portability v2).

---

## Context
With the introduction of the Daggerheart System Reference Document (SRD) data (ADR-006) and UI i18n support (ADR-005), the application currently handles data in two disjoint ways:

1. **Generic reference entries (`SrdReferenceEntries`)**:
   They use a table with a `locale` column (`category`, `locale`, `name`, `dataJson`). The importer loads `classes.json` (locale `en`) and `classes-it.json` (locale `it`) separately, creating duplicate rows with different IDs for each language.
2. **Adversaries and Environments (`Adversaries`, `Environments`)**:
   They have dedicated tables to manage game state and instances inside encounters (`Encounters`, `EncounterAdversaries`). However, these tables **have no `locale` column**, and the importer loads only the English files (`adversaries.json` and `environments.json`), completely ignoring the translated files already present in the repository (`adversaries-it.json` and `environments-it.json`).
3. **Encounter Integrity and Portability**:
   Every instance in an encounter (`EncounterAdversary`) has a mandatory foreign key to `Adversaries.id` (`onDelete: KeyAction.cascade`). Likewise, `Encounter.environmentId` points to `Environments.id`. Moreover, builtin record IDs are generated randomly as UUIDs on first import; as a consequence, campaign export (`CampaignPortabilityService`) has to store the adversary name in plain text (`builtinAdversaryName`) in order to try to re-link it by string on import.

### Goals of the Rethink
- **Language switch transparent to the user**: Changing the language in settings must neither alter nor corrupt prepared or active encounters (current HP, marked Stress, conditions, ordering and custom names remain intact, while the information sheets instantly appear in the active language).
- **Localizable Homebrew support**: User-created content must work without friction (quick creation in a single language) and optionally support multiple translations.
- **Independence from the raw JSON format**: The import processing (ETL) must digest the current JSON files without forcing invasive manual changes to the assets.
- **Future-proofing and per-source slicing**: Groundwork to distinguish the provenance of content (`core`, `hope_and_fear`, `homebrew`, `third_party`).

---

## User Experience (UX) Impact Analysis

### 1. Smooth, "Zero-Surprise" Language Switching
In a Game Master's (GM) real play flow:
- A GM prepares an encounter the evening before, with the app in English or Italian.
- If the interface language changes on the day of the session (or if a bilingual GM alternates languages):
  - **What must NOT happen**: Encounters empty out, adversaries get unlinked, or the recorded stats (remaining HP, armor slots, status tags) are reset.
  - **What MUST happen**: The encounter stays 100% identical. The adversary's title ("Sciogliterra" vs "Acid Burrower"), description, moves and reactions adapt automatically to the chosen language. If the GM had assigned a custom name (e.g. "Wolf Pack Leader"), that name takes precedence as an alias while keeping the translated stats of the underlying template.

### 2. Bilingual Search and English Alias
In Italian roleplaying communities it is extremely common for GMs to know monster terms or names both in English and in the community's Italian translation.
- When the app is in Italian, searching "Acid Burrower" or "Sciogliterra" in the adversary picker must return the same result.
- The adversary sheet can discreetly show the original English name next to the translated name (e.g. *Sciogliterra — ing. Acid Burrower*), making consultation easier for people with physical manuals or mixed notes.

### 3. Frictionless Homebrew Creation and Management
- A GM improvising a monster during the session does not want to be forced to fill in dictionaries or multilingual configurations.
- **Creation UX**: The GM enters data in their usual language (`defaultLocale`). The system saves the entity associating that language with it.
- **Viewing UX in another language**: If the app is set to a language for which the homebrew has no translation (fallback), the item is shown with the data of its original language instead of disappearing or raising errors.
- **Advanced UX for module creators**: The homebrew editor provides an optional language/translation selector, allowing creators who share campaigns to offer both the Italian and the English text.

### 4. Sharing Campaigns Between Users with Different Languages
- An Italian GM exports a campaign `.dhcampaign` file.
- A foreign GM (or a player using English) imports the campaign.
- Since the encounter refers to the adversary's canonical identity and not to the localized name string, the encounter will load exactly the same adversary, displaying it in the language of the importing user's client.

---

## Architectural Decision

The relational pattern **Canonical Entity + Dedicated Translations (Parent-Child Normalization)** is adopted, with **Deterministic Canonical IDs**.

```mermaid
erDiagram
    ADVERSARIES ||--o{ ADVERSARY_TRANSLATIONS : "has translations"
    ADVERSARIES ||--o{ ENCOUNTER_ADVERSARIES : "instantiated in"
    ENCOUNTERS ||--o{ ENCOUNTER_ADVERSARIES : "contains"
    ENVIRONMENTS ||--o{ ENVIRONMENT_TRANSLATIONS : "has translations"
    ENVIRONMENTS ||--o{ ENCOUNTERS : "active environment"

    ADVERSARIES {
        string id PK "srd:adv:acid-burrower or UUID"
        string campaignId FK "null if global/srd"
        enum source "builtin | homebrew"
        string sourceBook "core | hope_and_fear | homebrew"
        int tier
        int difficulty
        string thresholds
        int hpMax
        int stressMax
        string attackModifier
        string damage
        string defaultLocale "e.g. en"
        bool isFavorite
    }

    ADVERSARY_TRANSLATIONS {
        string adversaryId PK,FK
        string locale PK "en | it"
        string name "Acid Burrower / Sciogliterra"
        string originalName "Acid Burrower"
        string role "Solo / Solitario"
        string description
        string motivesAndTactics
        string attackName "Claws / Artigli"
        string attackRange "Very Close / Prossima"
        string experience
        text featsJson "Translated moves and reactions"
    }

    ENVIRONMENTS {
        string id PK "srd:env:abandoned-grove or UUID"
        string campaignId FK
        enum source "builtin | homebrew"
        string sourceBook "core | hope_and_fear | homebrew"
        int tier
        string difficulty
        string defaultLocale
        bool isFavorite
    }

    ENVIRONMENT_TRANSLATIONS {
        string environmentId PK,FK
        string locale PK "en | it"
        string name "Abandoned Grove / Bosco Abbandonato"
        string originalName "Abandoned Grove"
        string type "Exploration / Esplorazione"
        string description
        string impulses
        string potentialAdversaries
        text featsJson
    }
```

### 1. Separation Between Mechanics and Textual Presentation
- **Parent Entity (`Adversaries`, `Environments`)**:
  Holds all mathematical, game and relational data that **does not change with the language**:
  - Maximum Hit Points (`hpMax`), maximum Stress (`stressMax`), damage thresholds (`thresholds`), Difficulty (`difficulty`), Tier (`tier`), attack modifier (`attackModifier`), base damage (`damage`).
  - System flags: `source` (`builtin` or `homebrew`), `campaignId` (null for SRD, set for campaign homebrew), `sourceBook` (e.g. `core`, `hope_and_fear`, `homebrew`).
  - `defaultLocale`: indicates the entity's native language (essential for homebrew fallback).
- **Child Entity (`AdversaryTranslations`, `EnvironmentTranslations`)**:
  Holds the language-specific text fields:
  - Composite primary key: `(adversaryId, locale)` and `(environmentId, locale)`.
  - Fields: `name`, `originalName`, `role`/`type`, `description`, `motivesAndTactics`, `attackName`, `attackRange`, `experience`, `featsJson`.

### 2. Deterministic Canonical IDs for the SRD
To definitively solve the volatility of the random UUIDs generated on first launch:
- Builtin SRD content receives a fixed ID computed from the slug of the original English name:
  - Adversary example: `srd:adversary:acid-burrower`
  - Environment example: `srd:environment:abandoned-grove`
- Homebrew created by users keeps generating a standard v4 UUID (`uuid.v4()`).
- **Consequence**: Any Embervault installation on any device (desktop, mobile, future sync) recognizes the ID `srd:adversary:acid-burrower`. Campaign export/import no longer requires lookups by name string.

### 3. ETL Ingestion Pipeline (Idempotence, Versioning and Mapping)
The current JSON files in `assets/srd/` stay untouched and are processed in two ordered passes:
1. **Pass 1 (English - Source of Truth and Mechanical Structure)**:
   - Reads `adversaries.json` and `environments.json`.
   - Generates the deterministic canonical ID from the slug of the `name` field (e.g. `srd:adversary:acid-burrower`).
   - Upserts (`insertOnConflictUpdate`) into the parent table (`Adversaries` / `Environments`), setting `sourceBook = 'core'`, `defaultLocale = 'en'`, and updating the numeric stats.
   - Upserts into the translations table (`AdversaryTranslations`) with `locale = 'en'`, `originalName = name`.
2. **Pass 2 (Italian - Translations)**:
   - Reads `adversaries-it.json` and `environments-it.json`.
   - For each record, retrieves the canonical ID derived from the `"original"` field (which in `adversaries-it.json` holds the original English name).
   - Upserts into the translations table with `locale = 'it'`, linking the matching `adversaryId`, `name = "Sciogliterra"`, `originalName = "Acid Burrower"`.
3. **Guaranteed Idempotence**:
   The whole import process is idempotent: running it once or a hundred times produces the same final state. Updates act only on `source = builtin` records, guaranteeing that `source = homebrew` content is never overwritten or altered.

### 4. Garbage Collection (GC) and Impact on Saved Encounters
When the SRD dataset is updated in the app bundle, two critical cases can occur:
- A slug is **changed/renamed** (e.g. to fix a typo in the JSON or an official Darrington Press erratum, e.g. `srd:adversary:dire-wolf-typo` -> `srd:adversary:dire-wolf`).
- An entity is **removed** from the SRD dataset.

If the database performed a blind cascading removal (`DELETE FROM adversaries WHERE id NOT IN (...)`), the `onDelete: KeyAction.cascade` constraint on the `encounter_adversaries` table **would instantly delete the adversary from all of the GM's prepared or active encounters**, causing serious data loss and disorientation during the session.

To avoid any UX breakage, the Garbage Collection adopts a differentiated 3-level strategy:

```mermaid
flowchart TD
    Start["Detection of obsolete records<br/>(In the local DB but not in the new JSON files)"] --> CheckAlias{"Is it present in an<br/>Alias/Rename Map?"}
    CheckAlias -- Yes --> MigrateRefs["Migrate foreign keys to the new slug<br/>(EncounterAdversaries, EntityLinks, CanvasNodes)"]
    MigrateRefs --> SafeDeleteOld["Delete the old orphan record"]
    CheckAlias -- No --> CheckUsage{"Is the entity referenced<br/>in Encounters, Notes or Canvas?"}
    CheckUsage -- No --> HardDelete["Immediate Hard Delete<br/>(Safe DB cleanup)"]
    CheckUsage -- Yes --> Freeze["Freeze / Soft Retirement:<br/>- isArchived = true<br/>- Hidden from the Library for new encounters<br/>- Preserved in existing encounters"]
```

1. **Level 1: Slug Rename handled through an Alias Map (`_slugAliases`)**:
   - To handle typo fixes or official renames, the import service includes a static redirect dictionary:
     ```dart
     static const Map<String, String> _slugAliases = {
       'srd:adversary:acid-burrower-errata': 'srd:adversary:acid-burrower',
     };
     ```
   - Before deletion, the instances in encounters (`EncounterAdversary.adversaryId`), the canvas nodes (`CanvasNode.entityId`) and the polymorphic links (`EntityLink`) pointing to the old slug are updated to the new slug.
   - The old record is then removed safely: the GM's encounter stays intact and updated to the new monster.

2. **Level 2: Safe Cleanup (Hard Delete for unreferenced entities)**:
   - If an obsolete entity is not in the alias map, the GC checks whether its ID appears in `encounter_adversaries`, `encounters.environment_id`, `canvas_nodes` or `entity_links`.
   - If the entity **has never been used** in any campaign or encounter, it is permanently deleted from the DB (cascading to its translations). This avoids the accumulation of "zombie" records.

3. **Level 3: Protection of Existing Encounters ("Soft Retirement")**:
   - If an entity removed from the SRD **is currently used** in an encounter or a note:
     - It is **not physically deleted**, preventing the cascading destruction of game state.
     - It is marked `is_archived = true` (column added in schema v7), without changing `source` or `campaignId`.
     - **UX impact**:
       - The entity stops appearing in the public SRD Library and in the pickers for *new* encounters (library queries filter `is_archived = 0`).
       - In existing encounters, the sheet keeps working perfectly (HP, stress, attacks and descriptions remain viewable) because `watchById` does not filter archived rows.
       - Note: the "SRD deprecated / Archived" chip in the UI is not yet implemented; the entity is simply hidden from the library and stays operational in encounters.

### 5. Repository-Level Queries and Resolution
At the Dart/Drift code level, the repositories (`AdversaryRepositoryDrift`, `EnvironmentRepositoryDrift`) expose a unified `Adversary` domain model enriched with the active language:
```sql
SELECT a.*, 
       COALESCE(t_active.name, t_def.name) AS resolved_name,
       t_active.original_name,
       COALESCE(t_active.role, t_def.role) AS resolved_role,
       COALESCE(t_active.description, t_def.description) AS resolved_description,
       COALESCE(t_active.motives_and_tactics, t_def.motives_and_tactics) AS resolved_motives,
       COALESCE(t_active.attack_name, t_def.attack_name) AS resolved_attack_name,
       COALESCE(t_active.attack_range, t_def.attack_range) AS resolved_attack_range,
       COALESCE(t_active.feats_json, t_def.feats_json) AS resolved_feats_json
FROM adversaries a
LEFT JOIN adversary_translations t_active 
       ON t_active.adversary_id = a.id AND t_active.locale = :currentLocale
LEFT JOIN adversary_translations t_def 
       ON t_def.adversary_id = a.id AND t_def.locale = a.default_locale
```
- If the translation for the current language (`:currentLocale`) exists, it is used directly.
- If it is missing (e.g. a homebrew written only in Italian and viewed while the app is in English, or a newly added language), `COALESCE` guarantees a transparent fallback to `default_locale`.
- The domain object exposed to the UI stays clean (`Adversary`), avoiding complicating presentation widgets with fallback logic or dictionaries.

---

## Alternatives Considered

### Alternative 1: Row duplication for each language (current state of `SrdReferenceEntries`)
- **Description**: Simply add `locale` to `Adversaries`, saving one full row for "Acid Burrower" and a separate row for "Sciogliterra".
- **Reason for rejection**:
  - It breaks the integrity constraint with `EncounterAdversaries`. An encounter created in English points to `id_en`. If the user switches to Italian, the encounter either shows the English sheet or, worse, loses the link.
  - It duplicates numeric data (HP, Stress, difficulty) that should never be decoupled.
  - It causes problems when stats are later edited or rebalanced.

### Alternative 2: JSON maps / Embedded Document (`i18n_json`)
- **Description**: Keep a single table with JSON columns such as `name_i18n: {"en": "Acid Burrower", "it": "Sciogliterra"}`.
- **Reason for rejection**:
  - Text searches (`LIKE '%sciogliterra%'`) and alphabetical ordering (`ORDER BY name ASC`) become complex and inefficient in standard SQLite without complex json_extract extensions or FTS virtual indexes.
  - Loss of type-safety on Drift's relational columns.

### Alternative 3: Generic polymorphic `EntityTranslations` table
- **Description**: A single global table `(entityType, entityId, locale, field, value)`.
- **Reason for rejection**:
  - Excessive relational fragmentation (Entity-Attribute-Value pattern) that drastically slows list queries and requires dozens of joins to rebuild a single adversary stat block.

---

## Migration Plan and Implementation Details

1. **SQLite Schema Migration (Drift)**:
   - Bump `schemaVersion` in `AppDatabase` (from 5 to 6, then to 7 for the GC).
   - Create the `adversary_translations` and `environment_translations` tables.
   - Add the `source_book` (`default 'core'`) and `default_locale` (`default 'en'`) columns to `adversaries` and `environments` (v6).
   - Add the `is_archived` column (`default 0`) to `adversaries` and `environments` for soft-retirement (v7).
   - Data migration script: for every adversary/environment already in the local DB, migrate the current texts into the respective translation row (with `locale = 'en'`).
2. **Ingestion Update (`SrdImportService`)**:
   - Rewrite `_importAdversaries()` and `_importEnvironments()` to run the two-pass pipeline (load `en` with deterministic canonical ID, followed by merging `it` by matching the `"original"` field).
   - Bump `bundledDataVersion = 2` to force a clean regeneration of the data at startup.
3. **Extension of Global Search and Pickers**:
   - Adapt the search in `global_search` and in the encounter dialogs to match both `name` and `original_name`.
4. **Campaign Backward Compatibility (`CampaignPortabilityService`)**:
   - Exports use the `manifest.formatVersion` field (current: 2) to version the data file; older files are accepted, newer ones are rejected with `UnsupportedCampaignFormatException`.
   - Builtin references are also exported as plain-text names (`builtinAdversaryName`/`builtinEnvironmentName`) and resolved by name on import, so v1 files (random UUIDs) remain importable on installs with canonical IDs.
   - When several rows share the same name (legacy UUID duplicate + canonical `srd:...`), the resolver prefers the canonical ID instead of failing on the ambiguous match.
5. **Garbage Collection (`SrdImportService._garbageCollectBuiltinAdversariesAndEnvironments`)**:
   - Run inside the import transaction, after the dataset is written, with the 3-level strategy (see §4): slug aliases with reference migration + hard delete; hard delete of unreferenced orphans; soft retirement (`is_archived = 1`) of orphans that are still referenced.
   - Rows that are present in the dataset again are "un-retired" (`is_archived = 0`).
   - Library queries, pickers and global search filter `is_archived = 0`; `watchById` stays unfiltered so saved encounters keep resolving a retired adversary. The "SRD cleanup" button in settings keeps the legacy UUID duplicate migration.

---

## Consequences

### Positive
- **Impeccable User Experience**: Saved or active encounters always stay valid and automatically display in the chosen language with no manual intervention.
- **Zero breakage in the original JSON files**: There is no need to alter the community asset files; pairing relies on the `"original"` field that is already present.
- **Robust portability**: Exporting and importing campaigns between users with different languages works natively and without ambiguity.
- **Ready for future expansions**: The `sourceBook` field makes it easy to add future manuals (*Hope and Fear*, third-party expansions) and filter them in the Library.

### To Consider
- Drift migrations v6 (translations + `source_book`/`default_locale`) and v7 (`is_archived`), with snapshots in `drift_schemas/`.
- The existing unit and integration tests for `AdversaryRepositoryDrift`, `EnvironmentRepositoryDrift` and `EncounterRepositoryDrift` verify behavior with the active-language parameter.
- The GC does not yet render a "Legacy" badge in the UI: the retired row stays hidden from the library and keeps working in saved encounters.

---

## Future Extensions: Classes, Domains and Character Sheet (Later Milestones)

Although this ADR focuses primarily on **Adversaries and Environments** (as they are entities already tied to the operational state of encounters in Milestone 4), the **Deterministic Canonical Identity + Translations Table** architecture is designed to be extended uniformly to:

1. **Classes and Subclasses (`srd:class:*`, `srd:subclass:*`)**:
   - Currently the `characters` table stores `className` as a free string.
   - In the milestones dedicated to Character creation and management (character sheet, level-up), the character will point to a canonical `classId` (e.g. `srd:class:bard`).
   - With this model, changing the app language will instantly adapt the PC's class name ("Bardo" / "Bard"), the suggested traits and the features on the character sheet with no rewrites.
2. **Domains and Ability Cards (`srd:domain:*`, `srd:ability:*`)**:
   - A class's two domains (e.g. *Grace* / *Grazia* and *Codex* / *Codice*) and the deck of abilities/spells prepared by the player will hold references to deterministic canonical IDs.
   - The ability slots and equipment assigned to characters (weapons, armor) will be completely independent of the client language: a player using the app in Italian and the GM using the app in English will refer to the exact same underlying logical entity.
3. **Evolution of `SrdReferenceEntries`**:
   - In the next milestone, `SrdReferenceEntries` may be converted from its current shape (`category`, `locale`, `name`, `dataJson` duplicated per language) to the unified structure:
     - `srd_reference_entities`: `(id, category, sourceBook, tier)`
     - `srd_reference_translations`: `(entryId, locale, name, originalName, dataJson)`
   - This will make the whole SRD and Homebrew data ecosystem perfectly consistent, solid and ready for any sync and sharing feature.
