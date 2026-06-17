import { test } from "node:test";
import assert from "node:assert/strict";
import { greet } from "../src/index.mjs";

test("greet default", () => {
  assert.equal(greet(), "Hello, world!");
});

test("greet named", () => {
  assert.equal(greet("pnpm"), "Hello, pnpm!");
});
