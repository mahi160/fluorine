# 22 — Group Pi sessions by tmux workspace

- **Status:** done
- **Size:** M
- **Depends on:** 21

## Goal

Show the Pi windows in a Workmux project such as Ruby together without changing how their chats work.

## Read first

- `docs/design.md`: Session model and App screens
- `apps/mobile/lib/screens/sessions_screen.dart`

## Done when

- [x] Multiple Pi sessions in the same tmux session appear under one expandable heading, even when their window names and checkout directories differ. A single session or a session without tmux stays flat.
- [x] Status filters apply to sessions, and groups and rows that need an answer rank first. Opening a row still opens only that window’s chat.
- [x] `flutter analyze`, `flutter test`, and `flutter build apk --profile` pass.

Task checklists, delegated worker progress, and remote Workmux controls are out of scope.
