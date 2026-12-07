#!/usr/bin/env bash
# Build a signed release APK and publish it as a GitHub release: scripts/release.sh 0.2.0
set -euo pipefail

version="${1:?usage: scripts/release.sh X.Y.Z}"
[[ "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]] || { echo "Version must be X.Y.Z" >&2; exit 1; }
build=$((BASH_REMATCH[1] * 10000 + BASH_REMATCH[2] * 100 + BASH_REMATCH[3]))
root="$(cd "$(dirname "$0")/.." && pwd)"
flutter="${FLUTTER:-flutter}"

[[ -z "$(git -C "$root" status --porcelain)" ]] || { echo "Commit your changes first" >&2; exit 1; }
[[ -f "$root/apps/mobile/android/key.properties" ]] || { echo "Missing apps/mobile/android/key.properties" >&2; exit 1; }

(cd "$root/apps/mobile" && "$flutter" build apk --release --build-name "$version" --build-number "$build")
apk="$(mktemp -d)/fluorine.apk"
cp "$root/apps/mobile/build/app/outputs/flutter-apk/app-release.apk" "$apk"
gh release create "v$version" "$apk" --repo mahi160/fluorine --target "$(git -C "$root" rev-parse HEAD)" --title "v$version" --generate-notes
