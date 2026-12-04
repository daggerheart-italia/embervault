**English** | [Italiano](ADR-006-bundling-daggerheart-srd.it.md)

# ADR-006: Bundling the Daggerheart SRD as default content

## Status
Accepted (supersedes the "never bundle Daggerheart content" default from the
original brief, by explicit user decision — see below).
The localization of Adversaries/Environments and the import pipeline were
later reworked by ADR-008; where the two differ, ADR-008 prevails.

## Context
Milestones 0-3 deliberately shipped with *no* Daggerheart content: the brief
that kicked off this project said not to include copyrighted material by
default, and to design for manual entry / later authorized import instead.

For Milestone 4 (Adversary/Environment library, Encounters), the user
provided two things: a personal collection of purchased/downloaded
Daggerheart materials (`Documents/GDR/Daggerheart` — full paid core
rulebook PDFs, third-party homebrew of unclear individual licensing, private
credentials unrelated to this project) and a structured, community-maintained
JSON dataset of the Daggerheart **System Reference Document** at
a public GitHub repo, covering
adversaries, environments, classes, subclasses, domains, ancestries,
communities, abilities, weapons, armor, items, consumables, transformations —
in English and (partially) Italian.

Asked explicitly whether to (a) only support *importing* this data locally
(keeping it out of the app's repo/bundle, consistent with the original
no-bundling stance) or (b) bundle it as default content shipped with the app,
the user chose **(b)**, after the tradeoff and its tension with the original
brief were flagged directly.

## Decision
Bundle the **SRD JSON dataset only** as Flutter assets
under `assets/srd/`, imported into the local database at first run. Nothing
from `Documents/GDR/Daggerheart` (paid rulebook PDFs, third-party homebrew,
credentials) is used — that folder was reference context, not a source for
the app.

This is legally grounded, not just a preference override: the Daggerheart
SRD is released by Darrington Press under the **Darrington Press Community
Gaming License (DPCGL)**, which explicitly permits reproducing SRD game
mechanics/stat blocks (not proprietary art, maps, or logos) in third-party
tools, including commercially, provided attribution is given and the app
doesn't use "Daggerheart" in its title/primary branding (verified — the app
is "Embervault"). See https://darringtonpress.com/license/.

**Mandatory attribution** (must stay visible in the app, e.g. Library >
About): "This product includes materials from the Daggerheart System
Reference Document, © Critical Role, LLC, under the terms of the Darrington
Press Community Gaming License. More information at www.daggerheart.com."

## Consequences
- `Adversaries` and `Environments` get first-class Drift tables (they need
  runtime state — HP/Stress tracking in encounters), seeded from the bundled
  JSON with `source = builtin` (with deterministic canonical IDs since ADR-008). User-created entries use `source = homebrew`
  and are never overwritten by re-seeding.
- Every other category (classes, subclasses, domains, ancestries,
  communities, abilities, weapons, armor, items, consumables,
  transformations) goes into one generic `SrdReferenceEntries` table
  (`category`, `locale`, `name`, `dataJson`) instead of a bespoke table per
  category — these are browse-only reference content today, not live game
  state; a bespoke table per category would be a lot of structure for
  content nothing yet reads programmatically beyond display.
- The importer is idempotent (upsert keyed by category+locale+name) so
  re-running it (e.g. after updating the bundled JSON in a future release)
  never duplicates rows or clobbers homebrew content.
- The dataset ships in English and Italian (`assets/srd/*.json` and
  `*-it.json`, every category). Since ADR-008, Adversaries and Environments
  store their localized text in `AdversaryTranslations`/`EnvironmentTranslations`
  and the other categories keep one `SrdReferenceEntries` row per locale; the
  Library falls back to English for any entry missing a translation for the
  current locale.
- SRD 2.0 was also provided as a PDF, but only as a document (no
  machine-readable structure, and this session had no PDF text-extraction
  tooling available). The bundled dataset reflects SRD 1.x. Revisit if/when
  a structured SRD 2.0 source becomes available.
