# 14 — mobile: pairing screen

- **Status:** open
- **Size:** S
- **Depends on:** 13

## Goal

First launch scans the QR from `/fluorine pair`, stores it securely, and starts the connection service.

## Read first

- `docs/design.md`: "Pairing and finding the Mac", "App screens"
- `mobile_scanner` README on pub.dev (camera permission setup on Android)
- `lib/protocol/models.dart` (`PairingPayload`), `lib/connection/service.dart`

## Do

1. Add `mobile_scanner` (exact version) and the camera permission.
2. `lib/screens/pair_screen.dart`: full-screen scanner with the hint "Run /fluorine pair in pi". On a barcode: parse JSON → `PairingPayload`, check `v == 1`, a base64 key that decodes to 32 bytes, a non-empty `h`, and `p` in 1..65535. Invalid → snackbar "Not a fluorine code" and keep scanning. Valid → write it to `flutter_secure_storage` under `pairing`, start the service, replace the route with the sessions screen.
3. App start: if `pairing` exists → start the service and show sessions; else → pair screen.
4. Settings entry (the sessions screen app bar's overflow menu, wired in 16): "Re-pair" (deletes `pairing`, stops the service, opens the pair screen).

## Done when

- [ ] `flutter analyze` passes.
- [ ] Manual: scanning the QR from `/fluorine pair` connects. Scanning a random QR shows the snackbar. Record it in Notes.
