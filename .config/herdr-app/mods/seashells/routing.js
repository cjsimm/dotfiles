// Explicit layout/overlay parts win. Host terminal menus/toasts have no part.
export const PARTS = ['agents', 'spaces', 'tabs', 'pane', 'menu', 'new-menu', 'toast'];
export function partOf(value) {
  const p = value && typeof value === 'object' && !Array.isArray(value) ? value : {};
  if (PARTS.includes(p.part)) return p.part;
  if (['pane', 'space', 'tab', 'app'].includes(p.tab) && p.target && typeof p.target === 'object') return 'menu';
  return 'toast';
}
