# 04 — broker: app WebSocket, handshake, routing, integration test

- **Status:** done
- **Size:** L
- **Depends on:** 03

## Goal

The phone connects over WebSocket, proves it holds the pairing key, and from then on sees sessions and drives them. This is the trust boundary: everything from the app is opened, sequence-checked and validated before use.

## Read first

- `docs/design.md`: "Broker ↔ app protocol" (all of it), "Constants", "Security notes"
- `packages/protocol/src/crypto.ts` and `validate.ts`
- `ws` package README (server, `ping`, close codes)

## Do

1. Add `ws` (exact version) and its types.
2. `src/app-server.ts`, `startAppServer({ port, host, getKey, registry, onReady })`:
   - `getKey()` returns the current key from the pairing file (ticket 05 provides it; until then read `pairing.json`, or return `null`, which closes every connection with 4001).
   - Per connection: send the plaintext `challenge`, derive the hello key, and start a 10 s timer. Derive the two traffic keys after authenticating `hello`, following the design. Add the shared `fixtures/handshake.json` vector for TypeScript and Dart.
   - On a frame: decrypt with the hello key before authentication and the app traffic key afterward. Close 4001 on failed authentication or an unexpected sequence, or if the first message is not a valid `hello` matching the challenge. After authentication, a malformed app message gets an `error` reply without closing.
   - After `hello`: send `theme` (a placeholder getter until 06), then `sessions`.
   - `open` → `registry.requestHistory` → `history`; subscribe to live items when the history snapshot is sent, before the extension's next line is processed.
   - `prompt` / `abort` / `answer` → registry; unknown session → `error`.
   - Outgoing: `sealSend(msg)` wraps in `{ seq: ++lastOut, msg }`.
   - Registry events → `sessions` (all connections), `item` (connections that opened that session), `question` / `question_closed` (all).
   - Ping every 25 s; terminate when no pong arrives before the next ping.
   - Export `closeAll(code)` for re-pairing (05).
   - Log `t` values and connection open/close only, never bodies.
3. Wire it into `src/main.ts`, port 47821 on `0.0.0.0`.
4. **Integration test** (`src/app-server.test.ts`), with real sockets on random ports and a temp dir:
   - fake extension registers a session; fake app (a `ws` client using `seal`/`open`) completes the handshake and receives `theme` then `sessions` with that session
   - a wrong key → closed with 4001
   - a replayed or skipped `seq` → closed with 4001; traffic from an earlier connection must also be rejected
   - `prompt` reaches the right fake extension (two registered) with the right `deliverAs` (default `followUp`)
   - the extension sends `question`; the app receives it, answers, and the extension receives `answer` with the same `questionId` and value
   - an invalid message after `hello` → `error` reply, connection stays open
   - challenge mismatch, missing `hello`, missing pong, `closeAll`, unknown sessions, subscription filtering, and the order of history followed immediately by a live item

## Done when

- [x] `vp check` and `vp test` pass; every bullet above has a test.
- [x] `grep -rn "console" packages/broker/src` shows no logging of message bodies.

## Notes

The original design authenticated the challenge only in `hello`. The revised design derives separate keys for `hello` and each traffic direction. A shared vector lets the Dart implementation verify the same derivation without changing pairing.

The history response now subscribes to live items before the next extension line is processed, including when both arrive in one socket write.
