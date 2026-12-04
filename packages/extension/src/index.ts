import { randomUUID } from "node:crypto";
import { basename } from "node:path";
import type {
  ExtensionContext,
  ExtensionFactory,
  MessageStartEvent,
} from "@earendil-works/pi-coding-agent";
import { Text } from "@earendil-works/pi-tui";
import type { BrokerToExt, ChatItem, SessionInfo, Status } from "@fluorine/protocol";
import { connectAskBridge } from "./ask-bridge.ts";
import { createLink } from "./link.ts";
import {
  entriesToItems,
  messageErrorToItem,
  messageToItem,
  outcomeOf,
  toolEndToItem,
  toolStartToItem,
} from "./map.ts";
import { Questions } from "./questions.ts";

type PairResult = Extract<BrokerToExt, { t: "pair_result" }>;

const fluorine: ExtensionFactory = (pi) => {
  if (process.env.PI_CHILD) return;

  const link = createLink();
  const questions = new Questions((message) => {
    link.send(message);
    sendStatus();
  });
  const activeMessages = new Map<"assistant" | "user", { id: string; lastSent: number }>();
  const activeTools = new Map<string, ChatItem>();
  let current: ExtensionContext | undefined;
  let restoreNotify: (() => void) | undefined;
  let disconnectAskBridge: (() => void) | undefined;
  let tmux: SessionInfo["tmux"] = null;
  let status: Status = "idle";
  let waiting = false;
  let startedAt: number | undefined;
  let outcome = outcomeOf([]);
  let pendingPair: { id: string; finish: (result?: PairResult) => void } | undefined;

  function updateContext(ctx: ExtensionContext): boolean {
    if (!current) return false;
    current = ctx;
    return true;
  }

  function sendStatus() {
    link.send({ t: "status", status: waiting || questions.hasPending ? "waiting" : status });
  }

  function register() {
    if (!current) return;
    const { sessionManager, cwd, model } = current;
    link.send({
      t: "register",
      session: {
        id: sessionManager.getSessionId(),
        pid: process.pid,
        cwd,
        project: basename(cwd),
        tmux,
        model: model ? `${model.provider}/${model.id}` : null,
      },
    });
    sendStatus();
  }

  function notice(text: string) {
    link.send({
      t: "item",
      item: { id: randomUUID(), role: "notice", text: text.slice(0, 4_000), ts: Date.now() },
    });
  }

  link.onMessage((message) => {
    if (!current) return;
    switch (message.t) {
      case "open":
        link.send({
          t: "history",
          requestId: message.requestId,
          items: entriesToItems(current.sessionManager.buildContextEntries()),
        });
        break;
      case "prompt":
        try {
          if (current.isIdle()) pi.sendUserMessage(message.text);
          else pi.sendUserMessage(message.text, { deliverAs: message.deliverAs });
        } catch {
          notice("Could not deliver the phone prompt");
        }
        break;
      case "abort":
        current.abort();
        break;
      case "answer":
        questions.answer(message.questionId, message.value);
        break;
      case "pair_result":
        if (pendingPair?.id === message.requestId) pendingPair.finish(message);
        break;
    }
  });

  pi.registerCommand("fluorine", {
    description: "Pair a phone with Fluorine or check the broker connection",
    handler: async (args, ctx) => {
      if (!updateContext(ctx)) return;
      const command = args.trim() || "status";
      if (command === "status") {
        const state = link.connected ? "connected" : "disconnected";
        ctx.ui.notify(
          `Fluorine: ${state} · ${link.path} · session ${ctx.sessionManager.getSessionId()}`,
        );
        return;
      }
      if (command !== "pair") {
        ctx.ui.notify("Usage: /fluorine [pair|status]", "warning");
        return;
      }
      if (!link.connected) {
        ctx.ui.notify("Fluorine: broker not running or still connecting.", "error");
        return;
      }
      if (pendingPair) {
        ctx.ui.notify("Fluorine: pairing request already pending.", "warning");
        return;
      }

      const id = randomUUID();
      const result = await new Promise<PairResult | undefined>((resolve) => {
        const timer = setTimeout(() => pendingPair?.finish(), 5_000);
        pendingPair = {
          id,
          finish(value) {
            clearTimeout(timer);
            pendingPair = undefined;
            resolve(value);
          },
        };
        link.send({ t: "pair", requestId: id });
      });
      if (!current) return;
      if (!result) {
        ctx.ui.notify("Fluorine: no pairing response from the broker.", "error");
        return;
      }

      const qr = result.qr.replace(/\n$/, "").split("\n");
      const qrWidth = Math.max(...qr.map((line) => line.length));
      await ctx.ui.custom<void>(
        (tui, _theme, _keys, done) => {
          const info = new Text(
            `Hosts: ${result.payload.h.join(", ")}\nScan with fluorine · any key to close`,
            0,
            0,
          );
          const resize = new Text("Enlarge the terminal to show the entire QR code.", 0, 0);
          return {
            render(width) {
              const instructions = info.render(width);
              const fits = width >= qrWidth && qr.length + instructions.length <= tui.terminal.rows;
              const code = fits
                ? qr.map((line) => `\x1b[38;2;0;0;0;48;2;255;255;255m${line}\x1b[0m`)
                : resize.render(width);
              return [...code, ...instructions];
            },
            handleInput: () => done(),
            invalidate: () => {
              info.invalidate();
              resize.invalidate();
            },
          };
        },
        { overlay: true, overlayOptions: { width: "100%" } },
      );
    },
  });

  pi.on("session_start", async (_, ctx) => {
    if (ctx.mode !== "tui") return;
    current = ctx;
    const pane = process.env.TMUX_PANE;
    if (pane) {
      try {
        const result = await pi.exec("tmux", ["display-message", "-p", "-t", pane, "#S:#I #W"], {
          timeout: 1_000,
        });
        const label = result.stdout.trim();
        if (result.code === 0 && label) tmux = { pane, label };
      } catch {
        // The pane may disappear while Pi starts.
      }
    }
    if (!current) return;
    const { ui } = current;
    const original = ui.notify.bind(ui);
    const notify: typeof ui.notify = (message, type) => {
      original(message, type);
      notice(message);
    };
    ui.notify = notify;
    restoreNotify = () => {
      if (ui.notify === notify) ui.notify = original;
    };
    questions.install(ui);
    disconnectAskBridge = connectAskBridge(pi.events, questions);
    if (questions.problem) ui.notify(questions.problem, "warning");
    link.start(() => {
      register();
      for (const question of questions.list()) link.send({ t: "question", question });
    });
  });

  pi.on("session_shutdown", () => {
    current = undefined;
    restoreNotify?.();
    link.close();
    pendingPair?.finish();
    disconnectAskBridge?.();
    questions.clear();
  });

  pi.on("model_select", (_, ctx) => {
    if (updateContext(ctx)) register();
  });

  pi.on("agent_start", (_, ctx) => {
    if (!updateContext(ctx)) return;
    status = "working";
    startedAt = Date.now();
    outcome = outcomeOf([]);
    sendStatus();
  });

  pi.on("agent_end", (event, ctx) => {
    if (updateContext(ctx)) outcome = outcomeOf(event.messages);
  });

  pi.on("agent_settled", (event, ctx) => {
    if (!updateContext(ctx)) return;
    const result =
      event.aborted && outcome.outcome !== "aborted"
        ? { outcome: "aborted" as const, preview: "Agent stopped" }
        : outcome;
    const durationMs = startedAt === undefined ? 0 : Date.now() - startedAt;
    startedAt = undefined;
    status = result.outcome === "error" ? "error" : "idle";
    link.send({ t: "settled", ...result, durationMs });
    sendStatus();
  });

  pi.on("ui_prompt_start", (_, ctx) => {
    if (!updateContext(ctx)) return;
    waiting = true;
    sendStatus();
  });

  pi.on("ui_prompt_end", (_, ctx) => {
    if (!updateContext(ctx)) return;
    waiting = false;
    sendStatus();
  });

  function publishMessage(
    message: MessageStartEvent["message"],
    phase: "start" | "update" | "end",
  ) {
    if (message.role !== "user" && message.role !== "assistant") return;
    let stream = phase === "start" ? undefined : activeMessages.get(message.role);
    if (!stream) {
      stream = { id: randomUUID(), lastSent: -Infinity };
      activeMessages.set(message.role, stream);
    }
    if (phase === "end") activeMessages.delete(message.role);
    const now = Date.now();
    if (phase === "update" && now - stream.lastSent < 250) return;
    const item = messageToItem(stream.id, message);
    if (item) {
      stream.lastSent = now;
      link.send({ t: "item", item });
    }
    if (phase === "end") {
      const error = messageErrorToItem(stream.id, message);
      if (error) link.send({ t: "item", item: error });
    }
  }

  pi.on("message_start", (event, ctx) => {
    if (updateContext(ctx)) publishMessage(event.message, "start");
  });
  pi.on("message_update", (event, ctx) => {
    if (updateContext(ctx)) publishMessage(event.message, "update");
  });
  pi.on("message_end", (event, ctx) => {
    if (updateContext(ctx)) publishMessage(event.message, "end");
  });

  pi.on("tool_execution_start", (event, ctx) => {
    if (!updateContext(ctx)) return;
    const item = toolStartToItem(event, Date.now());
    activeTools.set(item.id, item);
    link.send({ t: "item", item });
  });
  pi.on("tool_execution_end", (event, ctx) => {
    if (!updateContext(ctx)) return;
    const item = toolEndToItem(event, Date.now(), activeTools.get(event.toolCallId));
    activeTools.delete(item.id);
    link.send({ t: "item", item });
  });
};

export default fluorine;
