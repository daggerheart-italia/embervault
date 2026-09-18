# Third-party notices

Embervault's own source code is MIT-licensed (see `LICENSE`). This file
covers everything else the app bundles or depends on.

## Daggerheart System Reference Document

`assets/srd/` bundles game content (Adversaries, Environments, Classes,
Subclasses, Domains, Ancestries, Communities, Abilities, Weapons, Armor,
Items, Consumables, Transformations, Motherboard Augments) from the
**Daggerheart System Reference Document**, sourced from the
community-maintained dataset at
[`daggerheart-italia/hod-italy`](https://github.com/daggerheart-italia/hod-italy).

This content is used under the **Darrington Press Community Gaming
License (DPCGL)**, not the MIT license above. Full terms:
<https://darringtonpress.com/license/>.

Required attribution (also shown in-app under Library > About):

> This product includes materials from the Daggerheart System Reference
> Document, © Critical Role, LLC, under the terms of the Darrington Press
> Community Gaming License. More information at www.daggerheart.com.

See `docs/decisions/ADR-006-bundling-daggerheart-srd.md` for the full
reasoning behind bundling this content.

## Embervault branding

The Embervault name, logo, and artwork under `assets/branding/` are not
covered by the MIT license and are not licensed for reuse.

## Open-source dependencies

Embervault is built with Flutter and Dart, and depends on a number of
open-source packages — each under its own license (MIT, BSD, Apache 2.0,
etc.). See `pubspec.yaml` for the full list and
[pub.dev](https://pub.dev) for each package's license, or run:

```
flutter pub deps
```

to list the full dependency tree.
