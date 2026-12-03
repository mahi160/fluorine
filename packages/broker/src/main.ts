import { startExtServer } from "./ext-server.ts";
import { Registry } from "./registry.ts";

await startExtServer({ registry: new Registry() });
