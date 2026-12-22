import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";

const source = (await readFile(new URL("main.js", import.meta.url), "utf8"))
  .replace(/^import .*;\n/gm, "");
const { formatClock, batteryPercent } = await import(`data:text/javascript,${encodeURIComponent("const View = class {};\n" + source)}`);

test("clock uses local time with zero-padded calendar fields", () => {
  assert.equal(formatClock(new Date(2026, 0, 2, 3, 4)), "2026-01-02 03:04");
  assert.equal(formatClock(new Date(2026, 11, 31, 23, 59)), "2026-12-31 23:59");
});

test("battery shows valid pmset percentages and hides unavailable readings", async () => {
  for (const value of [0, 7, 100]) {
    assert.equal(await batteryPercent(async () => ({ code: 0, stdout: `Now drawing from 'Battery Power'\n -InternalBattery-0 (id=123)\t${value}%; discharging; 5:00 remaining` })), `${value}%`);
  }
  for (const result of [{ code: 0, stdout: "Now drawing from 'AC Power'" }, { code: 1, stdout: "50%;" }, { code: 0, stdout: "999%;" }]) {
    assert.equal(await batteryPercent(async () => result), null);
  }
  assert.equal(await batteryPercent(async () => { throw new Error("pmset unavailable"); }), null);
});
