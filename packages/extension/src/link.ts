import { connect, type Socket } from "node:net";
import { homedir } from "node:os";
import { join } from "node:path";
import { createInterface } from "node:readline";
import type { BrokerToExt, ExtToBroker } from "@fluorine/protocol";

type Action = Extract<BrokerToExt, { t: "open" | "prompt" | "abort" | "answer" }>;

function parseAction(line: string): Action | null {
  let value: unknown;
  try {
    value = JSON.parse(line);
  } catch {
    return null;
  }
  if (typeof value !== "object" || value === null || !("t" in value)) return null;
  switch (value.t) {
    case "open":
      if ("requestId" in value && typeof value.requestId === "string") {
        return { t: "open", requestId: value.requestId };
      }
      break;
    case "prompt":
      if (
        "text" in value &&
        typeof value.text === "string" &&
        "deliverAs" in value &&
        (value.deliverAs === "steer" || value.deliverAs === "followUp")
      ) {
        return { t: "prompt", text: value.text, deliverAs: value.deliverAs };
      }
      break;
    case "abort":
      return { t: "abort" };
    case "answer":
      if (
        "questionId" in value &&
        typeof value.questionId === "string" &&
        "value" in value &&
        (value.value === null ||
          typeof value.value === "boolean" ||
          typeof value.value === "string")
      ) {
        return { t: "answer", questionId: value.questionId, value: value.value };
      }
      break;
  }
  return null;
}

export function createLink(path = join(homedir(), ".local", "state", "fluorine", "broker.sock")) {
  let socket: Socket | undefined;
  let retry: ReturnType<typeof setTimeout> | undefined;
  let register: (() => void) | undefined;
  let onAction: ((message: Action) => void) | undefined;
  let connected = false;

  function open() {
    const conn = connect(path);
    socket = conn;
    const lines = createInterface({ input: conn, crlfDelay: Infinity });
    conn.on("error", () => conn.destroy());
    lines.on("error", () => conn.destroy());
    conn.on("connect", () => {
      if (socket !== conn) return;
      connected = true;
      register?.();
    });
    lines.on("line", (line) => {
      const message = parseAction(line);
      if (socket === conn && message) onAction?.(message);
    });
    conn.once("close", () => {
      lines.close();
      if (socket !== conn) return;
      socket = undefined;
      connected = false;
      retry = setTimeout(open, 5_000).unref();
    });
  }

  return {
    start(onConnect: () => void) {
      if (register) return;
      register = onConnect;
      open();
    },
    close() {
      clearTimeout(retry);
      const conn = socket;
      socket = undefined;
      register = undefined;
      connected = false;
      conn?.destroy();
    },
    onMessage(handler: (message: Action) => void) {
      onAction = handler;
    },
    send(message: ExtToBroker) {
      if (connected && socket?.writable) socket.write(JSON.stringify(message) + "\n");
    },
  };
}
