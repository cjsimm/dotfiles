import { View, div } from "gpui-kit";
import { v_flex, InputState, Input } from "gpui-base";
import { layouts, shared, theme, run, props, closeOverlay } from "herdr";

export function visibleLayouts(names, query = "") {
  return names.filter(name => !["main", "terminals", "main-navigation", "terminals-navigation"].includes(name))
    .filter(name => !names.includes(`${name}-navigation`))
    .filter(name => name.toLowerCase().includes(query.trim().toLowerCase()));
}

export default class LayoutPicker extends View {
  init(_props, cx) {
    this.query = "";
    this.at = Math.max(0, visibleLayouts(layouts()).indexOf(shared("layout")));
    this.input = InputState.new({ placeholder: "Find a layout…" });
    this.input.on("change", (_e, cx) => {
      this.query = this.input.value();
      this.at = 0;
      cx.notify();
    });
    this.input.on("submit", () => this.choose(this.rows()[this.at]));
    this.input.focus();
    this.handle = cx.focus_handle();
  }

  rows() { return visibleLayouts(layouts(), this.query); }
  close() { closeOverlay(props().overlay); }

  choose(name) {
    if (!name) return;
    this.close();
    run("layout.switch", { name });
  }

  render() {
    const t = theme();
    const square = shared("layout") === "tui-seashells";
    const names = this.rows();
    this.at = Math.max(0, Math.min(this.at, names.length - 1));
    const start = Math.max(0, this.at - 7);
    return v_flex().id("layout-picker").track_focus(this.handle)
      .w_full().p(16).gap(10).rounded(square ? 0 : 8).border_1().border_color(t.border)
      .bg(t.background).text_color(t.ansi7)
      .on_key_down((event, cx) => {
        if (event.key === "escape") this.close();
        else if (names.length && event.key === "down") this.at = (this.at + 1) % names.length;
        else if (names.length && event.key === "up") this.at = (this.at + names.length - 1) % names.length;
        else return;
        cx.stop_propagation();
        cx.notify();
      })
      .child(div().text_size(16).font_semibold().child("Switch layout"))
      .child(Input.new(this.input).w_full().h(34).px(10).rounded(square ? 0 : 6)
        .border_1().border_color(t.accent).bg(t.background).text_color(t.ansi7))
      .children(names.slice(start, start + 8).map((name, i) =>
        div().id(`layout-${name}`).px(10).py(7).rounded(square ? 0 : 6)
          .text_color(t.ansi7)
          .cursor_pointer().when(start + i === this.at, el => el.bg(t.selection))
          .hover(el => el.bg(t.selection)).on_click(() => this.choose(name))
          .child(`${name === shared("layout") ? "✓ " : ""}${name}`)))
      .when(!names.length, el => el.child(div().text_color(t.dim).child("No matching layouts")))
      .child(div().text_size(11).text_color(t.dim).child("↑ ↓ select · Enter switch · Esc close"));
  }
}
