# Embervault

A fast GM companion for **Daggerheart** campaigns — session prep, live
session tooling, and campaign knowledge management. Not a virtual tabletop.

Embervault bundles the Daggerheart System Reference Document (Adversaries,
Environments, classes, domains, ancestries, and more) under the Darrington
Press Community Gaming License — see `docs/decisions/ADR-006-bundling-daggerheart-srd.md`
and Library > About in the app for the required attribution. Anything
beyond the SRD (the full rulebook, official art, third-party homebrew) is
never bundled; add your own homebrew Adversaries/Environments per campaign
instead.

See `ARCHITECTURE.md` for how the codebase is organized, `ROADMAP.md` for
what ships in which milestone, and `docs/decisions/` for the reasoning
behind the major technical choices.

## Getting started

Requires Flutter 3.47+ (stable channel).

```
flutter pub get
dart run build_runner build -d   # regenerate Drift/Riverpod codegen
flutter run -d windows           # or macos / linux / chrome / an attached device
```

## Development

```
flutter analyze
flutter test
```

Run `dart run build_runner watch -d` while editing `lib/data/db/**` or any
`@riverpod`-annotated file, so generated code stays in sync.

## Supported platforms

Windows, macOS, Android, iOS as first-class targets. Linux is supported on a
best-effort basis, matching the current maturity of Flutter's Linux desktop
tooling.

## Downloads

Pre-built binaries for each platform are attached to
[GitHub Releases](../../releases).

## License

Embervault's own source code is [MIT-licensed](LICENSE). The bundled
Daggerheart SRD content, the Embervault name/logo, and third-party
dependencies are covered separately — see
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
