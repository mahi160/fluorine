# fluorine v1 — overview

- **Status:** open

Build v1 as described in [`../design.md`](../design.md).

## Model guide

Each ticket has a **Size** field: `S` fits a small model (Haiku / Luna), `M` a mid model (Sonnet / Terra), `L` a mid model with care, or the strongest. A ticket's "Read first" list is everything it needs; nothing else in the repo matters to it.

## Order

Tickets in one group can run in parallel once their dependencies are done.

| Group | Tickets |
|---|---|
| A | 01 |
| B | 02, 12 (after 01) |
| C | 03 (after 02) |
| D | 04, 05, 06, 07 (after 03) · 08 (after 02) · 13 (after 12) |
| E | 09, 10 (after 08) · 11 (after 09) · 14, 15 (after 13) |
| F | 16, 17, 18 (after 15) |
| G | 20 (after 04, 08, 09, 10, 12, 17) |
| H | 21 (after 20) |
| I | 22 (after 21) |
| J | 23 (after 22) |
| K | 19 (after everything) |

## Tickets

- [x] [01 — Scaffold the monorepo and the Flutter app](01-scaffold.md) · S
- [x] [02 — protocol: types, validators, crypto, fixtures](02-protocol.md) · M
- [x] [03 — broker: extension socket and session registry](03-broker-registry.md) · M
- [x] [04 — broker: app WebSocket, handshake, routing, integration test](04-broker-app-server.md) · L
- [x] [05 — broker: pairing, key file, hosts, QR](05-broker-pairing.md) · S
- [x] [06 — broker: theme and notification decisions](06-broker-theme-notify.md) · M
- [x] [07 — broker: bundle and LaunchAgent install](07-broker-launchd.md) · S
- [x] [08 — extension: register, status, chat items, history, prompt, abort](08-extension-core.md) · L
- [x] [09 — extension: answer dialogs from the phone](09-extension-questions.md) · L
- [x] [10 — extension: /fluorine pair](10-extension-pair.md) · S
- [x] [11 — pi-ask: event-bus bridge (setthemacup repo)](11-pi-ask-bridge.md) · M
- [x] [12 — mobile: protocol models and crypto](12-mobile-protocol.md) · M
- [x] [13 — mobile: connection service in a foreground task](13-mobile-connection.md) · L
- [x] [14 — mobile: pairing screen](14-mobile-pairing.md) · S
- [x] [15 — mobile: theme and app shell](15-mobile-theme-shell.md) · S
- [x] [16 — mobile: sessions screen](16-mobile-sessions.md) · M
- [x] [17 — mobile: chat screen](17-mobile-chat.md) · L
- [x] [18 — mobile: notifications with actions](18-mobile-notifications.md) · M
- [x] [20 — Run Pi slash commands from chat](20-slash-commands.md) · L
- [x] [21 — Signal visual refresh for Android](21-signal-ui.md) · M
- [x] [22 — Group Pi sessions by tmux workspace](22-tmux-workspaces.md) · M
- [ ] [23 — Update the app from GitHub Releases](23-app-updates.md) · M
- [ ] [19 — End-to-end check and release APK](19-e2e-release.md) · M · human runs it on the phone

## After v1

- Wire the broker LaunchAgent and the extension path into setthemacup (Extras step, `settings.json`).
- v2: start new sessions in a tmux window from the phone, model/thinking switching.
