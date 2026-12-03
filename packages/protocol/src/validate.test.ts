import { parseAppMessage, parsePairingPayload } from "@fluorine/protocol";
import { expect, test } from "vite-plus/test";
import messages from "../fixtures/messages.json" with { type: "json" };

const appMessageTypes = new Set<string>(["hello", "open", "prompt", "abort", "answer"]);

test("accepts every valid app message fixture unchanged", () => {
  const appMessages = messages.valid.filter(({ t }) => appMessageTypes.has(t));
  expect(new Set(appMessages.map(({ t }) => t))).toEqual(appMessageTypes);
  for (const message of appMessages) {
    expect(parseAppMessage(message)).toEqual(message);
  }
});

test("rejects malformed app message fixtures", () => {
  for (const message of messages.invalid) {
    expect(parseAppMessage(message)).toBeNull();
  }
});

test("accepts input at the text, ID and client limits", () => {
  const prompt = { t: "prompt", sessionId: "a".repeat(128), text: "x".repeat(20_000) };
  const hello = { t: "hello", c: "AAECAwQFBgcICQoLDA0ODw==", client: "c".repeat(64) };
  expect(parseAppMessage(prompt)).toEqual(prompt);
  expect(parseAppMessage(hello)).toEqual(hello);
});

test("validates pairing payloads", () => {
  const payload = {
    v: 1,
    k: "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=",
    p: 47821,
    h: ["fluorine.local"],
  };
  expect(parsePairingPayload(payload)).toEqual(payload);
  expect(parsePairingPayload({ ...payload, k: "AAAA" })).toBeNull();
  expect(parsePairingPayload({ ...payload, p: 47822 })).toBeNull();
});
