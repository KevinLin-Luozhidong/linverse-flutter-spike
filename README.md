# linverse-flutter-spike

Linverse Flutter **stage-0 validation spike** (V0 toolchain freeze + V7 cloud build).
Fake data only. No secrets, no production APIs, no production accounts, no textbook files.
This is not the production app and must not be treated as one.

## Purpose

Prove, with evidence, whether the frozen Flutter toolchain and the full
dependency set (PDF + formula rendering) build on Web / Android / iOS /
macOS / Windows before any production rewrite is approved.

## Frozen versions (2026-12-28)

See [docs/V0-toolchain.md](docs/V0-toolchain.md) for the freeze table,
platform-support findings, blockers, and CI evidence.

- Flutter 3.50.4 (stable) / Dart 3.14.4
- pdfrx 3.9.1 — Android/iOS/Windows/macOS/Linux/Web(WASM)
- ratex_flutter 0.1.16 — Android/iOS/Windows/macOS/Linux, **no Web** (FFI only)

## Known blocker

`ratex_flutter` does not support Web, so formula rendering on Web is
**not validated** by this skeleton (conditional-import stub on Web).
Options are recorded in docs/V0-toolchain.md (BLOCKER-1).

## Building

Cloud build is the main path (GitHub Actions, `.github/workflows/build.yml`).
The VM used for authoring has no Flutter/Dart/Java/Android SDK and little
free memory, so no heavy local builds are run there.

Platform folders (android/ios/macos/windows/web) are generated in CI from
the frozen SDK templates by `tool/scaffold.sh` if missing, then committed
so the repo becomes self-contained.

## Data rules

- Public repo: only fake samples and evidence confirmed safe to publish.
- Historical answers, raw screenshots, textbook PDFs, and real API logs
  stay private and never enter this repo.
