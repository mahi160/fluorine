# 17 — mobile: chat screen

- **Status:** open
- **Size:** L
- **Depends on:** 16

## Goal

A clean Gemini-style chat for one session: read what happened, answer questions, send a prompt, stop.

## Read first

- `docs/design.md`: "App screens" (Chat), "Chat items", "Questions", "Broker ↔ app protocol" (`open`, `prompt`, `abort`, `answer`)
- `flutter_markdown_plus` on pub.dev
- `lib/state/store.dart`

## Do

1. Add `flutter_markdown_plus` (exact version).
2. `lib/screens/chat_screen.dart`:
   - On enter: `store.open(sessionId)`, and again after every reconnect (the store bumps a `connectionEpoch` you can watch).
   - App bar: tmux label, the status chip from 16, project as a subtitle.
   - A message list, newest at the bottom, auto-scrolling only while the user is at the bottom:
     - user → right-aligned bubble in `surfaceContainer`, radius 20
     - assistant → left, no bubble, markdown with code blocks in a rounded container with horizontal scroll
     - tool → a compact chip: an icon by status (spinner / check / cross) and the one-line text in muted monospace
     - notice → small centred muted text
   - Pending questions render after the last item as a card in the accent outline:
     - `confirm` → title, message, Yes / No buttons
     - `select` → title and one full-width button per option (scrollable when long)
     - `input` → title and a text field with a send button
     - `questionnaire` → one item at a time: prompt, option buttons, an "Other…" field when `allowOther`, Next / Submit; Submit sends the answers list
     - `view` → title and "Answer in the terminal" (no controls)
     - every answerable card has a "Cancel" text button that sends `null`
   - Composer: a pill text field (multi-line, up to 5 lines), a send button, and while `working`: a segmented toggle "Steer · Follow-up" (default Follow-up) and a stop button (error colour) that sends `abort`. Disabled with the hint "Disconnected" while not connected.
3. Widgets in `lib/widgets/`: `message_bubble.dart`, `tool_chip.dart`, `question_card.dart`, `composer.dart`.

## Done when

- [ ] `flutter analyze` passes.
- [ ] Manual: history appears on open, a streaming answer grows in place (no duplicates), a prompt sent while idle starts a run, a steer while working arrives in pi, stop aborts, and each question kind can be answered (use pi-permissions for confirm, and ask pi to use ask_user_question). Record it in Notes.
