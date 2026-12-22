export function workingFrames(style) {
  switch (style) {
    case "ascii": return ["|", "/", "-", "\\"];
    case "corners": return ["┌", "┐", "┘", "└"];
    default: return ["⣾", "⣽", "⣻", "⢿", "⡿", "⣟", "⣯", "⣷"];
  }
}

// Presentation only: status urgency and helper normalization stay in the shipped components.
export function statusStyle(t, status) {
  const labels = { blocked: ["!", "ATTENTION"], working: [">", "RUNNING"], done: ["+", "READY"], idle: ["-", "IDLE"] };
  const [mark, label] = labels[status] ?? ["?", "UNKNOWN"];
  const color = t[status] ?? t.dim;
  return { mark, label, color, fill: color + "12", selected: color + "28", hover: color + "20" };
}

// Verified against installed FiraCode Nerd Font Mono / Nerd Fonts 3.5.1.
export function harnessGlyph(program) {
  const key = (program?.key ?? program?.name ?? "").toLowerCase();
  if (/codex|openai/.test(key)) return "\uec81";
  if (/claude/.test(key)) return "\uec82";
  if (/cursor/.test(key)) return "\uec5c";
  if (/copilot/.test(key)) return "\uec1e";
  if (/gemini/.test(key)) return "*";
  return program?.agent ? "\uec20" : "\uf120";
}

// Focus is independent of status: quiet shells still get the active cyan edge.
export function focusStyle(t, status, active) {
  const st = statusStyle(t, status);
  const color = active && !["blocked", "working", "done"].includes(status) ? t.accent : st.color;
  return { color, text: active ? color : t.foreground,
    fill: active ? color + "38" : st.fill,
    hover: active ? color + "38" : st.hover,
    edge: active ? 3 : 1 };
}
