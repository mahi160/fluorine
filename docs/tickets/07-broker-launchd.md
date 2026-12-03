# 07 — broker: bundle and LaunchAgent install

- **Status:** open
- **Size:** S
- **Depends on:** 03

## Goal

The broker is one bundled file that launchd keeps running.

## Read first

- `vp pack --help`, https://viteplus.dev (pack guide)
- `docs/design.md`: "Constants"
- `man launchd.plist` (`KeepAlive`, `RunAtLoad`, `StandardOutPath`)

## Do

1. Configure `vp pack` for `packages/broker` to emit `dist/broker.mjs`, a single ESM file with all dependencies bundled (including `@fluorine/protocol`).
2. Add a `bin` entry `fluorine-broker` → `dist/broker.mjs` with a `#!/usr/bin/env node` banner.
3. Subcommands in `src/main.ts` (`process.argv[2]`):
   - none / `run`: start the servers (current behaviour).
   - `install`: write `~/Library/LaunchAgents/dev.fluorine.broker.plist` with `ProgramArguments` = `[process.execPath, <absolute path of dist/broker.mjs>, "run"]`, `RunAtLoad` and `KeepAlive` true, logs to `~/.local/state/fluorine/broker.log` (stdout and stderr). Then run `launchctl bootout gui/<uid>/dev.fluorine.broker` (ignore failure) and `launchctl bootstrap gui/<uid> <plist>`. Print what it did.
   - `uninstall`: bootout and delete the plist.
   - `status`: print whether the socket exists, the port is listening, and a pairing file exists.
4. Note in the README (create `packages/broker/README.md`): `process.execPath` is fnm's current Node, so after a Node upgrade, run `install` again.

## Done when

- [ ] `vp run` (or the package's build script) produces `dist/broker.mjs`; `node dist/broker.mjs status` runs.
- [ ] Manual: `node dist/broker.mjs install`, then `lsof -iTCP:47821 -sTCP:LISTEN` shows node; after `kill`ing it, launchd restarts it. Record the output in Notes. Ask the user before running `kill`.
