# 23 — Update the app from GitHub Releases

- **Status:** blocked
- **Size:** M
- **Depends on:** 22

## Goal

The phone notices a newer GitHub release and installs it in a couple of taps.

## Read first

- `docs/design.md`: App updates and Security notes

## Done when

- [ ] `scripts/release.sh X.Y.Z` builds a signed release APK and publishes it as `vX.Y.Z` with the asset `fluorine.apk`.
- [x] On launch, the Sessions screen offers a newer release. The menu can check manually and reports when the app is up to date or the check fails.
- [x] Updating downloads the APK with visible progress and opens Android's installer, asking for the install permission first when needed.
- [x] Version comparison and release parsing have unit tests.
- [x] `flutter analyze`, `flutter test`, and `flutter build apk --profile` pass.

## Notes

- Blocked: publishing needs the upload keystore and `apps/mobile/android/key.properties`, the same blocker as ticket 19. `scripts/release.sh` has not been run, so the download and installer flow is unverified on the device.
