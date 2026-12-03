import { expect, test } from "vite-plus/test";
import * as entry from "../src/index.ts";

test("the package entrypoint loads without public exports", () => {
  expect(Object.keys(entry)).toEqual([]);
});
