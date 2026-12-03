# 10 — extension: /fluorine pair

- **Status:** open
- **Size:** S
- **Depends on:** 08 (and 05 for a real run)

## Goal

`/fluorine pair` in pi shows the pairing QR; `/fluorine status` says whether the broker is connected.

## Read first

- `docs/design.md`: "Pairing and finding the Mac"
- pi docs `extensions.md`: "pi.registerCommand", "Custom Components", "ctx.ui.custom"
- `~/.pi/agent/extensions/pi-ask/index.ts` for a working `ctx.ui.custom` with `Text` from `@earendil-works/pi-tui`

## Do

1. `pi.registerCommand("fluorine", …)` with subcommands `pair` and `status` (no argument → status).
2. `pair`: when not connected, `ctx.ui.notify("fluorine: broker not running …", "error")`. Otherwise send `pair` with a `requestId`, wait up to 5 s for `pair_result`, then show `ctx.ui.custom` with the `qr` lines, the host list, and "Scan with fluorine · any key to close". Any key closes it.
3. `status`: notify with `connected`/`disconnected`, the socket path, and the session id.

## Done when

- [ ] `vp check` passes.
- [ ] Manual: `/fluorine pair` shows a scannable QR (a phone camera app decodes it to the payload JSON). Record it in Notes.
