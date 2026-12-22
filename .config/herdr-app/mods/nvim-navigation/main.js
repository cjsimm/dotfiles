import { View, div } from "gpui-kit";
import { checking, exec, focused, hc, nextCommand, notify, panes, run } from "herdr";

const chords = { left: "ctrl-h", down: "ctrl-j", up: "ctrl-k", right: "ctrl-l" };

export async function navigate(direction, source, api) {
  if (!Object.hasOwn(chords, direction) || !source?.terminal) return;
  const current = () => api.focused()?.pane === source.pane && api.focused()?.terminal === source.terminal;
  if (!current()) return;
  if (source.program?.key !== "nvim") {
    api.run("pane.go", { direction });
    return;
  }
  const metadata = await api.hc(["get", source.terminal, "--json"]);
  if (metadata.code !== 0) throw new Error("Cannot inspect Neovim's terminal");
  const pid = JSON.parse(metadata.stdout).foreground?.pid;
  if (!Number.isSafeInteger(pid) || pid <= 0) throw new Error("No foreground Neovim process");
  const slash = source.terminal.lastIndexOf("/");
  const machine = slash < 0 ? null : source.terminal.slice(0, slash);
  const terminal = source.terminal.slice(slash + 1);
  if (!/^t[0-9a-z]+$/.test(terminal) || !current()) return;
  const expression = `luaeval("require('config.herdr_navigation').app_move('${direction}', ${pid})")`;
  // HOME must be resolved on the editor's machine; argv never becomes shell code.
  const result = await api.exec("sh", ["-c",
    'exec nvim --server "$HOME/.cache/herdr-nvim-navigation/$1-$2.sock" --remote-expr "$3"',
    "herdr-nvim-navigation", terminal, String(pid), expression,
  ], { on: machine, timeout: 1500 });
  if (result.code !== 0) throw new Error("Neovim RPC failed; reopen Neovim with the updated dotfiles");
  if (!current()) return;
  const answer = result.stdout.trim();
  if (answer === "moved" || answer === "unsupported") return;
  if (answer !== "edge" && answer !== "passthrough") throw new Error("Unexpected Neovim RPC response");
  const latest = await api.hc(["get", source.terminal, "--json"]);
  if (latest.code !== 0 || JSON.parse(latest.stdout).foreground?.pid !== pid || !current()) return;
  if (answer === "edge") api.run("pane.go", { direction });
  else api.run("terminal.send_key", { terminal: source.terminal, keys: chords[direction] });
}

export default class NeovimNavigation extends View {
  init(_props, cx) {
    if (checking()) return;
    this.active = true;
    let pending = Promise.resolve();
    cx.spawn(async () => {
      for (;;) {
        const direction = await nextCommand();
        if (!this.active) return;
        const source = panes().find(p => p.pane === focused()?.pane);
        pending = pending.then(async () => {
          if (this.active) await navigate(direction, source, {
            focused: () => this.active ? focused() : null, hc, exec, run,
          });
        }).catch(error => notify({ title: "Neovim navigation", body: String(error), level: "warning" }));
      }
    });
  }

  close() { this.active = false; }
  render() { return div(); }
}
