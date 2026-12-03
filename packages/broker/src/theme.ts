import { readFileSync, watch, type FSWatcher } from "node:fs";
import { homedir } from "node:os";
import { basename, dirname, join } from "node:path";
import type { Theme } from "@fluorine/protocol";
import * as v from "valibot";

const fallback: Theme = {
  name: "kanagawa-wave",
  bg: "#16161d",
  surface: "#1f1f28",
  text: "#dcd7ba",
  muted: "#727169",
  accent: "#7e9cd8",
  success: "#98bb6c",
  warning: "#e6c384",
  error: "#e46876",
};

const strings = v.record(v.string(), v.string());
const themeFile = v.object({ vars: v.optional(strings), colors: v.optional(strings) });

function readText(path: string): string {
  try {
    return readFileSync(path, "utf8");
  } catch {
    return "";
  }
}

export function createThemeSource(home = homedir()) {
  const selection = join(home, ".config", "theme");
  const current = join(home, ".pi", "agent", "themes", "current.json");

  function readTheme(): Theme {
    const name = readText(selection).trim() || fallback.name;
    let input: unknown;
    try {
      input = JSON.parse(readText(current));
    } catch {
      return { ...fallback, name };
    }
    const result = v.safeParse(themeFile, input);
    if (!result.success) return { ...fallback, name };
    const { vars, colors } = result.output;
    function resolve(key: string) {
      const value = colors?.[key];
      if (!value) return undefined;
      return value.startsWith("#") ? value : vars?.[value];
    }
    return {
      name,
      bg: vars?.bg0 ?? fallback.bg,
      surface: resolve("userMessageBg") ?? fallback.surface,
      text: resolve("userMessageText") ?? fallback.text,
      muted: resolve("muted") ?? fallback.muted,
      accent: resolve("accent") ?? fallback.accent,
      success: resolve("success") ?? fallback.success,
      warning: resolve("warning") ?? fallback.warning,
      error: resolve("error") ?? fallback.error,
    };
  }

  function watchTheme(onChange: (theme: Theme) => void) {
    let timer: ReturnType<typeof setTimeout> | undefined;
    function scheduleUpdate() {
      clearTimeout(timer);
      timer = setTimeout(() => onChange(readTheme()), 200);
    }
    const stops = [selection, current].map((path) => {
      const filename = basename(path);
      let watcher: FSWatcher | undefined;
      let retry: ReturnType<typeof setTimeout> | undefined;
      function start(retried = false) {
        try {
          watcher = watch(dirname(path), (_, changed) => {
            if (changed === null || changed === filename) scheduleUpdate();
          });
          watcher.on("error", () => {
            watcher?.close();
            retry = setTimeout(() => start(true), 1_000);
          });
          if (retried) scheduleUpdate();
        } catch {
          retry = setTimeout(() => start(true), 1_000);
        }
      }
      start();
      return () => {
        clearTimeout(retry);
        watcher?.close();
      };
    });
    return () => {
      clearTimeout(timer);
      for (const stop of stops) stop();
    };
  }

  return { readTheme, watchTheme };
}
