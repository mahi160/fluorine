# Fluorine broker

From the workspace root, build the standalone broker with `vp run @fluorine/broker#build`.
From `packages/broker`, use:

- `node dist/broker.mjs run` to start it in the foreground.
- `node dist/broker.mjs install` to start it as a macOS LaunchAgent.
- `node dist/broker.mjs status` to check the socket, port, and pairing file.
- `node dist/broker.mjs uninstall` to stop and remove the LaunchAgent.

The LaunchAgent uses the Node executable that ran `install` (`process.execPath`).
If you upgrade the active Node version with fnm or move the bundle, run `install` again.
The broker writes its logs to `~/.local/state/fluorine/broker.log`.
