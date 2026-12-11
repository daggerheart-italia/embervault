**English** | [Italiano](ADR-012-managed-attachments.it.md)

# ADR-012: Managed image attachments

Status: accepted. Date: 2026-12-11. Scope: redesign R4.

Schema v10 adds `attachments`: one managed image per (`ownerType`, `ownerId`,
`role`), where `ownerType` is an `EntityTypes` value. The table is generic so
that R5 maps reuse it without another migration. There is no foreign key to the
owner (same trade-off as ADR-003); rows cascade with the campaign and
`AttachmentService.sweepOrphans` removes rows of deleted characters and world
entries, plus files with no row, once per launch.

Bytes live in `<app support>/attachments/<id>.<ext>`. Choosing an image copies
it there after a fixed-ratio crop (banner 16:9, portrait 1:1) done with an
`InteractiveViewer` captured by a `RepaintBoundary`: no cropping dependency. The
crop is re-encoded as PNG, so GIF/WebP animation is lost by design. Accepted
types are PNG, JPG, WebP and GIF, up to 10 MB. Thumbnails are produced by
decoding at display size (`cacheWidth`), not stored.

`.dhcampaign` format v4 lists attachment rows in `data.json` and stores bytes as
`attachments/<id>.<ext>` in the zip. Import treats them as untrusted: owner
campaign, extension, owner type, size and file presence are checked, rows with a
missing file are skipped, and files written before a failed import are removed.
v1–v3 files still import.

`campaigns.bannerImagePath` and `characters.portraitPath` are left in place and
unused; the attachment rows are the source of truth.

The campaign banner is the card background and the detail app bar background,
under a surface-colored scrim for text legibility (`AttachmentImage`). Not done:
free-form cropping is deferred.
