import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";

const source = (await readFile(new URL("main.js", import.meta.url), "utf8"))
  .replace(/^import .*;\n/gm, "");
const { navigate } = await import(`data:text/javascript,${encodeURIComponent("const View = class {};\n" + source)}`);

function fixture(answer = "edge", terminal = "t1") {
  const pane = { pane: "p1", terminal, program: { key: "nvim" } };
  const calls = [];
  const api = {
    focused: () => pane,
    hc: async () => ({ code: 0, stdout: JSON.stringify({ foreground: { pid: 42 } }) }),
    exec: async (...args) => { calls.push(args); return { code: 0, stdout: answer }; },
    run: (...args) => calls.push(args),
  };
  return { pane, api, calls };
}

test("window movement stays inside Neovim; an edge moves exactly one pane", async () => {
  for (const answer of ["moved", "edge", "unsupported", "passthrough"]) {
    const { pane, api, calls } = fixture(answer);
    await navigate("left", pane, api);
    assert.equal(calls.filter(c => c[0] === "pane.go").length, answer === "edge" ? 1 : 0);
    assert.equal(calls.filter(c => c[0] === "terminal.send_key").length, answer === "passthrough" ? 1 : 0);
  }
});

test("remote request resolves HOME remotely and passes the machine separately", async () => {
  const { pane, api, calls } = fixture("edge", "dev-box/t7");
  await navigate("right", pane, api);
  assert.equal(calls[0][2].on, "dev-box");
  assert.ok(calls[0][1].includes("t7"));
  assert.match(calls[0][1][1], /\$HOME/);
});

test("focus changes, a new foreground process, and RPC failures cannot cross panes", async () => {
  for (const failure of ["focus", "disposed", "pid", "error", "garbage", "timeout"]) {
    const { pane, api, calls } = fixture();
    const origin = { ...pane };
    api.exec = async () => {
      if (failure === "focus") pane.terminal = "t2";
      if (failure === "disposed") api.focused = () => null;
      if (failure === "pid") api.hc = async () => ({ code: 0, stdout: '{"foreground":{"pid":99}}' });
      if (failure === "timeout") throw new Error("timeout");
      return { code: failure === "error" ? 1 : 0, stdout: failure === "garbage" ? "bad" : "edge" };
    };
    await navigate("left", origin, api).catch(() => {});
    assert.equal(calls.length, 0, failure);
  }
});

test("stale queued origins and invalid directions never act; shells move directly", async () => {
  const { pane, api, calls } = fixture();
  await navigate("bogus", pane, api);
  await navigate("left", { ...pane, terminal: "old" }, api);
  assert.equal(calls.length, 0);
  pane.program.key = "zsh";
  await navigate("down", pane, api);
  assert.deepEqual(calls, [["pane.go", { direction: "down" }]]);
});
