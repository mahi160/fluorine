import { EventEmitter, once } from "node:events";
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { expect, test } from "vite-plus/test";
import { createThemeSource } from "./theme.ts";

test("reads the selected theme and fills in missing colors", () => {
  const home = mkdtempSync(join(tmpdir(), "fluorine-"));
  try {
    const config = join(home, ".config");
    const themes = join(home, ".pi", "agent", "themes");
    mkdirSync(config, { recursive: true });
    mkdirSync(themes, { recursive: true });
    writeFileSync(join(config, "theme"), "test-theme\n");
    writeFileSync(
      join(themes, "current.json"),
      JSON.stringify({
        vars: { bg0: "#123456", bg1: "#234567" },
        colors: { userMessageBg: "bg1", accent: "#fedcba", muted: "missing" },
      }),
    );

    expect(createThemeSource(home).readTheme()).toEqual({
      name: "test-theme",
      bg: "#123456",
      surface: "#234567",
      text: "#dcd7ba",
      muted: "#727169",
      accent: "#fedcba",
      success: "#98bb6c",
      warning: "#e6c384",
      error: "#e46876",
    });
  } finally {
    rmSync(home, { recursive: true, force: true });
  }
});

test("watches a theme directory that appears after startup", async () => {
  const home = mkdtempSync(join(tmpdir(), "fluorine-"));
  const updates = new EventEmitter();
  const stop = createThemeSource(home).watchTheme((theme) => updates.emit("theme", theme));
  try {
    const changed = once(updates, "theme", { signal: AbortSignal.timeout(3_000) });
    const themes = join(home, ".pi", "agent", "themes");
    mkdirSync(themes, { recursive: true });
    writeFileSync(join(themes, "current.json"), '{"vars":{"bg0":"#123456"}}');
    expect((await changed)[0]).toMatchObject({ bg: "#123456" });
  } finally {
    stop();
    rmSync(home, { recursive: true, force: true });
  }
});
