import { startAppServer } from "./app-server.ts";
import { startExtServer } from "./ext-server.ts";
import { createPairing } from "./pairing.ts";
import { Registry } from "./registry.ts";

const registry = new Registry();
const pairing = createPairing();
const app = await startAppServer({
  port: 47821,
  host: "0.0.0.0",
  getKey: pairing.loadKey,
  registry,
});
await startExtServer({
  registry,
  onPair: (id) => pairing.handlePair(id, () => app.closeAll(4001)),
});
