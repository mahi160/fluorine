# 09 — extension: answer dialogs from the phone

- **Status:** open
- **Size:** L
- **Depends on:** 08

## Goal

When any extension in this pi process calls `ctx.ui.select`, `confirm` or `input`, the phone sees the question and can answer it. The terminal dialog still works, and the first answer wins.

## Read first

- `docs/design.md`: "Questions", "Extension ↔ broker protocol"
- pi docs `extensions.md`: "Dialogs", "Manual Dismissal with AbortSignal", "ui_prompt_start / ui_prompt_end"
- PiRC's implementation (MIT): `extension/src/questions.ts` in https://github.com/pirc-dev/pirc, especially `install()` and `ask()`. Reuse its approach, keep its MIT notice in a header comment, and skip its pi-tui-kit and rpiv parts.

## Do

1. `src/questions.ts`, a class `Questions`:
   - `install(ui)` wraps `select`, `confirm`, `input`, `editor`, `custom` on the shared ui object, once. Store the originals under `Symbol.for("fluorine.questions.originals")` so a reload wraps pi's originals, not the old wrappers. If assignment doesn't stick, record a `problem` string and leave the ui untouched.
   - `select` / `confirm` / `input` → `ask()`: add a `Question` (id = 8 random bytes in hex, `answerable: true`), send `question`, run the original with a merged `AbortSignal`. A phone answer resolves the promise with the value and aborts the terminal dialog. A terminal answer resolves normally. Both paths send `question_closed` exactly once.
   - Cancel from the phone (`value: null`) resolves like Escape: `undefined` for select/input, `false` for confirm.
   - `editor` / `custom` → a `view` question (`answerable: false`) for as long as the original runs.
   - `answer(questionId, value)` is called from the broker link.
   - Keep `notify` unwrapped in v1.
2. Call `install(ctx.ui)` on `session_start`, and on each `session_start` after a session switch. When `problem` is set, show it once with `ctx.ui.notify(…, "warning")`.
3. Unit test with a fake ui object whose `select` returns a promise that only settles when its signal aborts or a test calls `resolveTerminal(v)`:
   - a phone answer → the caller gets the phone value, the fake saw its signal aborted, and one `question_closed` was sent
   - a terminal answer → the caller gets the terminal value, one `question_closed`, and a later phone answer is ignored
   - a phone cancel on `confirm` → `false`

## Done when

- [ ] `vp check` and `vp test` pass, including all three cases.
- [ ] Manual: in pi, trigger a `confirm` (for example a pi-permissions prompt by writing outside the project), answer it with a test client or the app, and the terminal dialog closes. Record it in Notes.
