import { defineConfig } from "vite-plus";

export default defineConfig({
  pack: {
    entry: { broker: "src/main.ts" },
    format: "esm",
    target: "node24",
    fixedExtension: true,
    dts: false,
    shims: true,
    deps: { alwaysBundle: [/.*/], onlyBundle: false, onlyImport: [] },
  },
});
