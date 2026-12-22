// Shipped Win98 role-instance dispatch pattern. Component provenance: mod.json sources.
import { View } from "gpui-kit";
import { props } from "herdr";
import Agents from "./agents.js";
import Spaces from "./spaces.js";
import Tabs from "./tabs.js";
import Pane from "./pane.js";
import Menu from "./menu.js";
import NewMenu from "./new-menu.js";
import Toast from "./toast.js";
import { partOf } from "./routing.js";

const PARTS = { agents: Agents, spaces: Spaces, tabs: Tabs, pane: Pane, menu: Menu, "new-menu": NewMenu, toast: Toast };
export default class Seashells extends View {
  init(p, cx) {
    const pr = props() ?? p ?? {};
    const R = PARTS[partOf(pr)];
    this.part = new R();
    this.part.init?.(pr, cx);
  }
  render(cx) { return this.part.render(cx); }
  close(cx) { return this.part?.close?.(cx); }
}
