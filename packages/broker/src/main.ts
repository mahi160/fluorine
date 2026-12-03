import { startAppServer } from "./app-server.ts";
import { startExtServer } from "./ext-server.ts";
import { macIdleMs } from "./idle.ts";
import { startNotifier } from "./notifier.ts";
import { createPairing } from "./pairing.ts";
import { Registry } from "./registry.ts";
import { createThemeSource } from "./theme.ts";

const registry = new Registry();
const pairing = createPairing();
const theme = createThemeSource();
const app = await startAppServer({
  port: 47821,
  host: "0.0.0.0",
  getKey: pairing.loadKey,
  getTheme: theme.readTheme,
  registry,
});
theme.watchTheme((theme) => app.broadcast({ t: "theme", theme }));
startNotifier({ registry, readIdle: macIdleMs, send: app.broadcast });
await startExtServer({
  registry,
  onPair: (id) => pairing.handlePair(id, () => app.closeAll(4001)),
});
