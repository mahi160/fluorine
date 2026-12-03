# 16 — mobile: sessions screen

- **Status:** open
- **Size:** M
- **Depends on:** 15 (and 14 for the Re-pair menu item)

## Goal

A glanceable list of every pi session with its status.

## Read first

- `docs/design.md`: "App screens" (Sessions), "Session model"
- `lib/state/store.dart`, `lib/ui/theme.dart`

## Do

1. `lib/screens/sessions_screen.dart`:
   - App bar: "fluorine", a connection dot (success colour when connected, warning while connecting, error when disconnected) with the host as a tooltip, and an overflow menu with "Re-pair" and "Disconnect".
   - A list of cards, "needs you" (`waiting`) first, then by `updatedAt` desc. Each card: tmux label (or "no tmux") as the title, project in muted text, a status chip (idle = muted, working = accent with a small progress ring, needs you = warning, error = error), `lastLine` on one line with ellipsis, the model in small muted text, and relative time ("2m").
   - An empty state: "No pi sessions. Start pi in tmux."
   - Disconnected: keep the last list, dimmed, with a "Reconnecting…" banner.
   - Tap → chat route with `sessionId`.
2. Extract the card as `lib/widgets/session_card.dart`.

## Done when

- [ ] `flutter analyze` passes.
- [ ] Manual: two pi sessions in two tmux windows show as two cards with correct labels; running a prompt flips one to working, then idle; a confirm prompt shows "needs you" and sorts it first.
