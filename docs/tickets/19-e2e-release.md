# 19 — End-to-end check and release APK

- **Status:** open
- **Size:** M
- **Depends on:** all others

## Goal

A signed release APK on the phone, with v1 checked end to end.

## Read first

- `docs/design.md` in full
- Flutter docs "Build and release an Android app" (signing with a keystore, `key.properties`)

## Do

1. **Human:** create an upload keystore outside the repo (for example `~/.config/fluorine/release.jks`) and a `apps/mobile/android/key.properties` pointing to it. Gitignore `key.properties`. The agent writes the Gradle signing config and never prints passwords.
2. `flutter build apk --release`; install with `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
3. Run the checklist below with the user on the real phone. Write pass/fail per line into Notes.

## Checklist

- [ ] Broker runs under launchd (`fluorine-broker status`)
- [ ] An unrelated QR shows `Not a fluorine code`; scanning stays active.
- [ ] `/fluorine pair` → scan → connected over LAN
- [ ] Wi-Fi off, Tailscale on → reconnects through Tailscale
- [ ] Two tmux sessions with pi → two cards, correct labels; active sessions show working then idle, and a pending confirmation shows Needs you and sorts first
- [ ] Opening chat loads history, and streaming text grows in place without duplicates
- [ ] Prompt from the phone while idle → run starts; steer while working → arrives
- [ ] Stop → run aborts, card shows idle
- [ ] select / confirm / input / questionnaire answered from the chat
- [ ] Confirm answered from a notification action with the app closed
- [ ] Mac active → no phone notification; Mac idle 2+ min → notification
- [ ] `theme` on the Mac → app colours change
- [ ] Re-pair → the old pairing is rejected, the new one connects
- [ ] Screen off for 30 min → still connected; battery use acceptable (Android battery settings). This also covers ticket 13's 10-minute foreground-service check.

## Done when

- [ ] Every checklist line passes, or has a follow-up ticket filed in `docs/tickets/`.
- [ ] `00-overview.md` is ticked through.
