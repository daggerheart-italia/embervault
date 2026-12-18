**English** | [Italiano](ENCOUNTER_BOARD_RULES.it.md)

# Encounter Board: Battle Points rules and source contract

Date: 2026-12-16. Target release: 1.0.5. Rule profile:
`daggerheart-srd-battle-points-v1`. This document specifies implementation;
it does not claim that the calculator or its tests have shipped.

## Verified sources

- [Official SRD 1.0, June 26, 2025](https://www.daggerheart.com/wp-content/uploads/2025/06/DH-SRD-1.0-June-26-2025.pdf),
  printed/PDF page 72, “Building Balanced Encounters”. The locally supplied
  `daggerheart-srd.pdf` is a spreads edition: PDF page 37 contains printed
  pages 72–73. Its text was checked against the official single-page PDF.
- [Official SRD 2.0, August 25, 2026](https://www.daggerheart.com/wp-content/uploads/2026/08/DH_SRD_2_2026_08_25.pdf),
  also supplied locally as `daggerheart-srd-2-0.pdf`: printed/PDF page 93
  describes adversary types and tier guidance; Battle Points immediately
  follows on page 94. The page-94 formula, modifiers and role costs match
  SRD 1.0 page 72. This is the section starting at page 93 requested by the user.
- The [official SRD page](https://www.daggerheart.com/srd/) links the current
  2.0 PDF. Both editions identify SRD content as Public Game Content under the
  [Darrington Press Community Gaming License](https://darringtonpress.com/license/).
  Existing attribution in [third-party notices](../THIRD_PARTY_NOTICES.md) stays.

Relevant pages were text-extracted and visually inspected. Source PDFs and
rendered review images remain outside the shipped assets, under ignored
`build/` or the user's source directory. The bundled adversary dataset remains
1.x; cross-checking these rules against 2.0 does not upgrade all bundled content.

## Calculation

For `N` PCs participating in combat, base Battle Points are `3 × N + 2`.
`N` must be a positive whole number. Current PC count is explicit; campaign
character count is only a suggested initial value.

| Adjustment | BP | Application |
|---|---:|---|
| Easier or shorter fight | -1 | GM difficulty choice |
| Two or more Solo adversaries | -2 | Derived from selected instance quantities |
| Add +1d4 or static +2 to all adversaries' damage rolls | -2 | GM damage choice, applied once for either option |
| Choose an adversary from a lower tier | +1 | Derived when any selected adversary has a tier below the encounter tier |
| No Bruisers, Hordes, Leaders or Solos | +1 | Derived from the selected roles |
| Harder or longer fight | +2 | GM difficulty choice |

Apply each adjustment once per encounter. Easier/normal/harder is a single
choice; easier and harder cannot both be active. More than two Solos still
applies one -2 adjustment. Several lower-tier enemies still apply one +1.
These once-only and non-contradictory input policies make the SRD's listed
adjustments deterministic; the text does not define repeated stacking.

Composition-derived adjustments update when the selected roles, quantities or
tiers change, with a visible explanation. An empty draft can preview the
no-heavy-role +1, matching the public Fresh Cut Grass workflow observed by the
UI discovery task, but cannot create an empty encounter. Manual overrides must
be visibly separate and retain their signed amount and explanation.

The damage option records the GM's intent and displays it alongside the
encounter. It must not rewrite a library template or silently alter free-text
damage expressions. Actual rolls remain a GM operation in this release.

## Adversary costs

| Canonical role | BP cost |
|---|---:|
| `minion` | 1 per party-sized group |
| `social`, `support` | 1 per instance |
| `horde`, `ranged`, `skulk`, `standard` | 2 per instance |
| `leader` | 3 per instance |
| `bruiser` | 4 per instance |
| `solo` | 5 per instance |

For a selected minion group with quantity `Q`, Embervault charges
`ceil(Q / N)` BP; zero quantity costs zero and is omitted at creation.
Each explicit selected group is costed separately, preserving its member IDs.
The SRD states a party-sized group costs one point but does not state how to
price an incomplete group. Rounding an incomplete group up to one full group
is an explicit conservative product policy, not an additional quoted SRD rule.

Role codes are stable English identifiers; localized labels are display text.
Unknown homebrew roles require an explicit mapping or manual unit cost.
Unknown costs are never silently zero. Quantities must be whole, non-negative
numbers; the composer only creates selected lines with a positive quantity.

`adjustedBudget = base + adjustments + explicitManualOverride`;
`spent = sum(selected line costs)`; `remaining = adjustedBudget - spent`.
Negative remaining BP is preserved and shown as an over-budget warning.
Creation above budget requires an explicit confirmation, not fabricated costs.

## Tier and runtime semantics

SRD 2.0 page 93 says adversaries from another tier require stat adjustments.
The Battle Points section gives a lower-tier +1 adjustment but no universal
formula for scaling a stat block up or down. Show a tier-mismatch advisory and
keep stat changes explicit; do not infer automatic buffs from the budget.
The lower-tier adjustment is based on the selected encounter tier, not a
translated label or an inferred average character level.

Each combat card targets an encounter instance. Existing `currentHp` stores
remaining HP; `currentStress` stores marked Stress. A new/duplicated instance
starts with template maximum HP and zero marked Stress, preserving the existing
repository convention. Damage, conditions and defeated state do not change
the composition cost or reset when the budget/layout is reopened.

Minion membership is explicit and each member keeps its own instance state.
The SRD's Minion feature describes defeat on damage and possible additional
defeats; this release provides manual controls and does not invent an automatic
damage-to-minion targeting system. Hordes remain one adversary instance and
are distinct from groups of independently tracked minions.

## Required rule vectors

| Input | Expected result |
|---|---|
| 1 / 4 / 6 PCs, before adjustments | Base 5 / 14 / 20 BP |
| 4 PCs, empty draft | Base 14, no-heavy-role +1, budget 15; creation rejected |
| 4 PCs, one same-tier Bruiser | Budget 14, spent 4, remaining 10 |
| 4 PCs, two same-tier Solos | Budget 12, spent 10, remaining 2 |
| 4 PCs, three same-tier Solos | Budget 12, spent 15, remaining -3; explicit over-budget confirmation |
| 4 PCs, one lower-tier Bruiser | Budget 15, spent 4, remaining 11 |
| 4 PCs, two lower-tier Bruisers | Budget 15, spent 8, remaining 7; lower-tier bonus once |
| 4 PCs, one same-tier Standard + one Support + 4 Minions in one group | Budget 15, spent 4, remaining 11 |
| 4 PCs, one minion group with quantities 0 / 1 / 4 / 5 / 8 / 9 | Costs 0 / 1 / 1 / 2 / 2 / 3 |
| 6 PCs, same-tier Bruiser + 6 Minions in one group | Budget 20, spent 5, remaining 15 |
| 4 PCs, same-tier Bruiser, harder and damage boost | Budget 14 + 2 - 2 = 14; damage option recorded, template untouched |
| 0 PCs; negative/fractional quantity; unknown role without mapping/cost | Validation error; no encounter inserted |

Calculator tests must cover modifier removal, integer validation, localization,
unknown roles and overrides. Transaction tests must cover retry-safe creation,
partial-failure rollback and no changes to existing instance state.

## Reference-workflow boundary

The public [Fresh Cut Grass encounter manager](https://freshcutgrass.app/encounter-manager)
is a workflow reference, not the source of game rules. Public HTML was read;
interactive observations are recorded by the separate UI discovery task.
Embervault implements its own widgets and uses its licensed local SRD dataset;
no reference application code, private APIs, accounts or remote writes are needed.
