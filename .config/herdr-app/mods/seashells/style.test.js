import assert from 'node:assert/strict';
import { test } from 'node:test';
import { statusStyle, harnessGlyph, workingFrames } from './style.js';
test('throbber choices stay distinct and missing or unknown choices retain square dots', () => {
 assert.deepEqual(workingFrames('ascii'), ['|', '/', '-', '\\']);
 assert.deepEqual(workingFrames('corners'), ['┌', '┐', '┘', '└']);
 const dots = ['⣾', '⣽', '⣻', '⢿', '⡿', '⣟', '⣯', '⣷'];
 for (const style of ['dots', undefined, 'unknown']) assert.deepEqual(workingFrames(style), dots);
});
test('unread completion stays distinct from idle across selected and hovered presentation', () => {
 const t = { blocked: '#ed927f', working: '#68d4f1', done: '#f6c177', idle: '#a18b74', dim: '#927f6c' };
 const styles = ['blocked', 'working', 'done', 'idle'].map(s => statusStyle(t, s));
 for (const field of ['mark', 'label', 'color', 'selected', 'hover']) assert.equal(new Set(styles.map(s => s[field])).size, 4);
 assert.equal(styles[2].label, 'READY');
 assert.equal(styles[3].label, 'IDLE');
 assert.equal(statusStyle(t, null).label, 'UNKNOWN');
});
test('harness glyphs cover installed brands and retain safe generic fallbacks', () => {
 for (const [key, glyph] of Object.entries({ codex: '\uec81', claude: '\uec82', cursor: '\uec5c', copilot: '\uec1e', gemini: '*' })) assert.equal(harnessGlyph({ key, agent: true }), glyph);
 assert.equal(harnessGlyph({ key: 'future', agent: true }), '\uec20');
 assert.equal(harnessGlyph(null), '\uf120');
});
test('focus remains distinct from status and survives hover, including quiet shells', async () => {
 const { focusStyle } = await import('./style.js');
 const t = { foreground: '#deb88d', accent: '#68d4f1', blocked: '#ed927f', working: '#68d4f1', done: '#f6c177', idle: '#a18b74', dim: '#927f6c' };
 for (const status of ['blocked', 'working', 'done', 'idle', null]) {
   const active = focusStyle(t, status, true), inactive = focusStyle(t, status, false);
   assert.notEqual(active.fill, inactive.fill);
   assert.ok(active.edge > inactive.edge);
   assert.equal(active.fill, active.hover);
   assert.equal(active.text, ['blocked', 'working', 'done'].includes(status) ? t[status] : t.accent);
 }
 assert.notEqual(focusStyle(t, 'idle', true).fill, focusStyle(t, 'working', false).fill);
});
