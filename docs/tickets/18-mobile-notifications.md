# 18 — mobile: notifications with actions

- **Status:** open
- **Size:** M
- **Depends on:** 13 (and 17 for tap-to-open)

## Goal

The broker's `notify` messages become Android notifications, and short questions can be answered from the notification itself.

## Read first

- `docs/design.md`: "Notifications"
- `flutter_local_notifications` on pub.dev: Android setup, `AndroidNotificationAction`, `onDidReceiveNotificationResponse`, `onDidReceiveBackgroundNotificationResponse` (top-level, `@pragma('vm:entry-point')`), `getNotificationAppLaunchDetails`
- `lib/connection/task.dart` (the `fluorine.task` port)

## Do

1. Add `flutter_local_notifications` (exact version) with its Android setup.
2. Channels: `alerts` (high importance, sound) for `notify`; the foreground-service notification keeps its own low-importance channel.
3. In the task isolate, on `notify`: show a notification with an id stable per question (`questionId.hashCode`) or per session for done/error/aborted (`sessionId.hashCode`), so repeated notices replace each other. Payload = JSON `{ sessionId, questionId? }`.
   - `confirm` → actions "Yes", "No"
   - `select` with ≤ 3 options → one action per option
   - otherwise no actions
   - Actions use `showsUserInterface: false`.
4. Action handling, both foreground and background responses: look up `IsolateNameServer.lookupPortByName("fluorine.task")` and send the `answer` `AppMessage` JSON. When the port is missing (service stopped), open the app on that chat instead.
5. Tap (not an action) → open the chat for `sessionId`. Handle the cold start with `getNotificationAppLaunchDetails`.
6. On `question_closed` → cancel that question's notification. On opening a chat → cancel that session's done/error notification.

## Done when

- [ ] `flutter analyze` passes.
- [ ] Manual, with the Mac idle for 2+ minutes and the phone screen off: a finished run notifies; a pi-permissions confirm notifies with Yes/No, and tapping Yes lets the write proceed in pi without opening the app; answering in the terminal instead removes the notification. Record it in Notes.
