import { View, div, svg } from "gpui-kit";
import { h_flex } from "gpui-base";
import { spaces, agents, panes, focused, settings, theme, run, window, keys, checking, exec } from "herdr";

export function formatClock(date) {
  const pad = value => String(value).padStart(2, "0");
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

export async function batteryPercent(execute) {
  try {
    const result = await execute("pmset", ["-g", "batt"], { timeout: 2000 });
    const match = result.code === 0 && result.stdout.match(/\b(\d{1,3})%;/);
    return match && Number(match[1]) <= 100 ? `${Number(match[1])}%` : null;
  } catch {
    return null;
  }
}

function formatShortcut(keys, mac) {
  const labels = mac
    ? { control: "⌃", alt: "⌥", shift: "⇧", platform: "⌘", function: "Fn" }
    : { control: "Ctrl", alt: "Alt", shift: "⇧", platform: "Super", function: "Fn" };
  const modifier = new Map([
    ["ctrl", "control"], ["alt", "alt"], ["shift", "shift"], ["fn", "function"],
    ["cmd", "platform"], ["super", "platform"], ["win", "platform"],
    ["secondary", mac ? "platform" : "control"],
  ]);
  const keyLabels = new Map([...Object.entries(labels), ["escape", "Esc"], ["pageup", "Page Up"], ["pagedown", "Page Down"]]);
  const lowerAscii = text => text.replace(/[A-Z]/g, letter => letter.toLowerCase());

  return (keys ?? "").split(/\p{White_Space}+/u).filter(Boolean).map(stroke => {
    const parts = stroke.split("-");
    const held = new Set();
    let key;
    for (let i = 0; i < parts.length; i++) {
      const part = parts[i];
      const lower = lowerAscii(part);
      const mod = modifier.get(lower);
      if (mod) {
        held.add(mod);
      } else if (i === parts.length - 1) {
        if (/^[A-Z]$/.test(part)) held.add("shift");
        key = lower;
      } else if (parts[i + 1] === "" && stroke.endsWith("-")) {
        key = "-";
        break;
      } else if (parts[i + 1].length > 1 && parts[i + 1].startsWith(">")) {
        key = part;
        i++;
      } else {
        return stroke;
      }
    }
    // A modifier-only stroke presses the first held key in GPUI's priority order.
    if (key === undefined) {
      key = ["shift", "control", "alt", "platform", "function"].find(mod => held.has(mod));
      if (key === undefined) return stroke;
      held.delete(key);
    }
    const first = [...key][0] ?? "";
    const label = keyLabels.get(key) ?? first.toUpperCase() + key.slice(first.length);
    return [...Object.keys(labels).filter(mod => held.has(mod)).map(mod => labels[mod]), label].join(mac ? "" : " ");
  }).join(", ");
}

export default class WorkspaceStatus extends View {
  init(_props, cx) {
    this.clock = formatClock(new Date());
    this.hostname = "This computer";
    this.battery = null;
    if (checking()) return;
    this.active = true;
    cx.spawn(async cx => {
      try {
        const result = await exec("hostname", [], { timeout: 2000 });
        if (this.active && result.code === 0 && result.stdout.trim()) this.hostname = result.stdout.trim();
      } catch {}
      if (this.active) cx.notify();
    });
    if (window()?.platform === "macos") {
      const refresh = cx => cx.spawn(async cx => {
        const battery = await batteryPercent(exec);
        if (this.active) { this.battery = battery; cx.notify(); }
      });
      refresh(cx);
      cx.timer.every(60000, refresh);
    }
    cx.timer.every(1000, cx => {
      const clock = formatClock(new Date());
      if (clock !== this.clock) { this.clock = clock; cx.notify(); }
    });
  }

  close() { this.active = false; }

  // The palette key as actually bound, not a hardcoded one; without a
  // binding the hint stays useful ("commands") instead of lying.
  hint(t) {
    const b = keys().find((k) => k.section === "global" && k.action === "app.palette");
    const key = formatShortcut(b?.keys, window()?.platform === "macos");
    return key ? `${key}  commands` : "commands";
  }

  render() {
    const t = theme();
    const space = spaces().find(s => s.active);
    const pane = panes().find(p => p.pane === focused()?.pane);
    const tab = space?.tabs.find(tab => tab.active);
    const list = agents();
    const working = list.filter(a => a.status === "working").length;
    const ready = list.filter(a => a.status === "done").length;
    const needs = list.filter(a => a.status === "blocked").length;
    const label = (icon, text) => h_flex().gap(6).items_center().child(svg(`mods/workspace-chrome/${icon}.svg`).size(13)).child(text);
    return h_flex().size_full().px(14).gap(16).items_center().bg(t.chrome).border_t(1).border_color(t.border).text_size(11.8).text_color(t.muted)
      .when(Boolean(tab?.zoomed), el => el.child(div().text_color(t.accent).child("ZOOM")))
      .child(label(space?.machine ? "server" : "monitor", space?.machine ?? this.hostname))
      .when(Boolean(pane?.branch), el => el.child(label("branch", pane.branch)))
      .child(h_flex().gap(6).items_center().child(div().size(6).rounded(0).bg(t.dim)).child(`${list.length} ${list.length === 1 ? "agent" : "agents"}`)
        .when(needs > 0, el => el.child(div().text_color(t.blocked).child(`· ${needs} ${needs === 1 ? "needs" : "need"} you`))))
      .when(working > 0, el => el.child(div().text_color(t.working).child(`> ${working} running`)))
      .when(ready > 0, el => el.child(div().text_color(t.done).child(`+ ${ready} ready`)))
      .child(div().flex_1())
      .child(div().id("palette").text_color(t.dim).on_click(() => run("app.palette")).child(this.hint(t)))
      .child(div().text_color(t.ansi7).child([this.battery && `BAT ${this.battery}`, `UI ${Math.round(settings().zoom * 100)}%`, this.clock].filter(Boolean).join("  ·  ")));
  }
}
