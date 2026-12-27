#!/usr/bin/env bash
# Generate platform folders with the frozen Flutter SDK if they are missing.
# Hand-writing android/ios/macos/windows runners would drift from the SDK
# templates; generating them in CI keeps them exactly matched to 3.50.4.
# Once the generated folders are committed, this script is a no-op.
set -euo pipefail

if [ -d android ] && [ -d ios ] && [ -d web ]; then
  echo "Platform folders already present, skipping scaffold."
  exit 0
fi

TMP="$(mktemp -d)"
echo "Scaffolding into $TMP"
flutter create \
  --platforms=android,ios,macos,windows,web \
  --org com.kevinlin \
  --project-name linverse_flutter_spike \
  --no-pub \
  "$TMP/app"

for d in android ios macos windows web; do
  if [ ! -d "$d" ]; then
    cp -r "$TMP/app/$d" "./$d"
    echo "copied $d"
  fi
done
[ -f .metadata ] || cp "$TMP/app/.metadata" ./.metadata || true
echo "Scaffold done:"
ls -d android ios macos windows web
