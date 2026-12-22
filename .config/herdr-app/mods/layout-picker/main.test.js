import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";

const source = (await readFile(new URL("main.js", import.meta.url), "utf8"))
  .replace(/^import .*;\n/gm, "");
const { visibleLayouts } = await import(`data:text/javascript,${encodeURIComponent("const View = class {};\n" + source)}`);

test("bundled exclusions stay hidden while current and future personal layouts remain", () => {
  assert.deepEqual(visibleLayouts(["main", "terminals", "tui-seashells", "win98", "my-new-layout"]),
    ["tui-seashells", "win98", "my-new-layout"]);
});

test("search ignores case and surrounding spaces, and cannot reveal excluded layouts", () => {
  const names = ["main", "terminals", "tui-seashells", "win98"];
  assert.deepEqual(visibleLayouts(names, " SEA "), ["tui-seashells"]);
  assert.deepEqual(visibleLayouts(names, "term"), []);
  assert.deepEqual(visibleLayouts([], ""), []);
});

test("navigation copies replace originals without revealing excluded layouts", () => {
  const names = ["main", "terminals", "win98", "tui-seashells",
    "main-navigation", "terminals-navigation", "win98-navigation"];
  assert.deepEqual(visibleLayouts(names), ["tui-seashells", "win98-navigation"]);
  assert.deepEqual(visibleLayouts(names, "win98"), ["win98-navigation"]);
});
