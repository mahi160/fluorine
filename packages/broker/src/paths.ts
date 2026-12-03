import { homedir } from "node:os";
import { join } from "node:path";

export function resolvePaths(home = homedir()) {
  const stateDir = join(home, ".local", "state", "fluorine");
  return {
    stateDir,
    configDir: join(home, ".config", "fluorine"),
    socketPath: join(stateDir, "broker.sock"),
  };
}
