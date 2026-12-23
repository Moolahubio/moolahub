import assert from "node:assert/strict";
import { test } from "node:test";

import { DEFAULT_PORT, parsePort } from "../src/config.ts";

test("an unset or empty PORT falls back to the default", () => {
  assert.equal(parsePort(undefined), DEFAULT_PORT);
  assert.equal(parsePort(""), DEFAULT_PORT);
});

test("a valid PORT is used as given", () => {
  assert.equal(parsePort("1"), 1);
  assert.equal(parsePort("8080"), 8080);
  assert.equal(parsePort("65535"), 65535);
});

test("an invalid PORT is refused", () => {
  for (const value of ["0", "65536", "99999", "-1", "80.5", "8080 ", " 8080", "0x50", "1e3", "abc", "123456"]) {
    assert.throws(() => parsePort(value), /PORT must be a whole number/, `accepted ${JSON.stringify(value)}`);
  }
});
