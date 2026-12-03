import { startAppServer } from "./app-server.ts";
import { startExtServer } from "./ext-server.ts";
import { Registry } from "./registry.ts";

const registry = new Registry();
await startExtServer({ registry });
await startAppServer({ port: 47821, host: "0.0.0.0", getKey: () => null, registry });
