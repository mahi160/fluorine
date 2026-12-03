import { execFile } from "node:child_process";
import { promisify } from "node:util";

const execute = promisify(execFile);

export async function macIdleMs(): Promise<number | null> {
  try {
    const { stdout } = await execute("ioreg", ["-c", "IOHIDSystem"], { timeout: 3_000 });
    const nanoseconds = Number(/"HIDIdleTime"\s*=\s*(\d+)/.exec(stdout)?.[1]);
    return Number.isFinite(nanoseconds) ? nanoseconds / 1e6 : null;
  } catch {
    return null;
  }
}
