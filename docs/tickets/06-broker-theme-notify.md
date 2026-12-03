# 06 — broker: theme and notification decisions

- **Status:** done
- **Size:** M
- **Depends on:** 03 (04 to send to the app)

## Goal

The broker sends the current theme and decides when the phone should notify.

## Read first

- `docs/design.md`: "Theme", "Notifications", "Constants"
- `~/.pi/agent/themes/current.json` and `kanagawa-wave.json` (real files on this Mac) to see the shape
- `ioreg -c IOHIDSystem | grep HIDIdleTime` output on this Mac

## Do

1. `src/theme.ts`:
   - `readTheme(): Theme`, using the design's mapping and Kanagawa Wave fallbacks (copy the hex values from `kanagawa-wave.json` into a constant).
   - `watchTheme(onChange)`: `fs.watch` on `~/.config/theme` and the pi themes directory (the `current.json` file is replaced, so watch the directory), debounced 200 ms.
   - The app server sends `theme` after `hello` and to every connection on change.
2. `src/idle.ts`: `macIdleMs(): Promise<number | null>` runs `ioreg -c IOHIDSystem`, takes the first `"HIDIdleTime" = <n>` and returns `n / 1e6`. Any failure → `null`.
3. `src/notifier.ts`: subscribes to registry `settled` and `question`.
   - `settled` with `durationMs >= 3000` → `notify` with kind = outcome; titles `π ✓` / `π ✗` / `π ■`; body `<tmux label ?? project> · <preview>`, with the preview clipped to 100 characters.
   - `question` when the session had no other pending question → `notify` kind `waiting`, title `π ?`, body `<label> · <question.title>`, plus `question`.
   - Send only if `idle === null || idle >= 120000`. The idle reader is injected, for tests.
   - `notify` goes to every app connection.
4. Tests: the theme mapping for `current.json`-shaped input, including a var reference, a literal `#hex`, and a missing key; notifier sends when idle, suppresses when active, skips runs shorter than 3 s, doesn't send twice for a second pending question.

## Done when

- [x] `vp check` and `vp test` pass.
- [x] Running `theme` in a terminal changes what a connected test client receives (see Notes).

## Notes

Ran the installed `theme` command with `--no-reload` in a temporary home and an isolated dotfiles tree. A connected test client received `everforest` at handshake and `kanagawa-wave` after the switch. The real `ioreg` idle read also succeeded.
