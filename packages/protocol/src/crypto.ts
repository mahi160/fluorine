import { Buffer } from "node:buffer";
import { TextDecoder } from "node:util";
import nacl from "tweetnacl";
import type { Envelope } from "./types.ts";

const { secretbox } = nacl;
const decoder = new TextDecoder("utf-8", { fatal: true });

export function seal(key: Uint8Array, envelope: Envelope): string {
  const nonce = nacl.randomBytes(secretbox.nonceLength);
  const box = secretbox(Buffer.from(JSON.stringify(envelope), "utf8"), nonce, key);
  return Buffer.concat([nonce, box]).toString("base64");
}

export function open(key: Uint8Array, frame: string): { seq: number; msg: unknown } | null {
  if (key.length !== secretbox.keyLength) return null;

  const bytes = Buffer.from(frame, "base64");
  if (
    bytes.length < secretbox.nonceLength + secretbox.overheadLength ||
    bytes.toString("base64") !== frame
  ) {
    return null;
  }

  const nonce = bytes.subarray(0, secretbox.nonceLength);
  const plaintext = secretbox.open(bytes.subarray(secretbox.nonceLength), nonce, key);
  if (plaintext === null) return null;

  let envelope: unknown;
  try {
    envelope = JSON.parse(decoder.decode(plaintext));
  } catch {
    return null;
  }

  if (
    typeof envelope !== "object" ||
    envelope === null ||
    !("seq" in envelope) ||
    typeof envelope.seq !== "number" ||
    !Number.isSafeInteger(envelope.seq) ||
    !("msg" in envelope)
  ) {
    return null;
  }

  return { seq: envelope.seq, msg: envelope.msg };
}

export function newKey(): Uint8Array {
  return nacl.randomBytes(secretbox.keyLength);
}

export function newChallenge(): string {
  return Buffer.from(nacl.randomBytes(16)).toString("base64");
}
