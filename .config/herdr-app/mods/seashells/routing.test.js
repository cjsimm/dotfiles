import assert from 'node:assert/strict';
import { test } from 'node:test';
import { PARTS, partOf } from './routing.js';
test('every explicit role wins over host-shaped fields', () => {
 for (const part of PARTS) assert.equal(partOf({ part, tab: 'pane', target: { pane: 'p1' }, title: 'Notice' }), part);
 assert.equal(partOf({ part: 'agents', sortMenu: true }), 'agents');
 assert.equal(partOf({ part: 'pane', pane: 'p1', terminal: 'remote/t1' }), 'pane');
});
test('untagged host terminal menus and notifications route deterministically', () => {
 for (const tab of ['pane', 'space', 'tab']) assert.equal(partOf({ tab, target: { terminal: 'remote/t1' }, overlay: 'o1' }), 'menu');
 for (const p of [{ title: 'Done' }, { body: 'Hello' }, { level: 'info' }, { action: { name: 'tab.next' } }]) assert.equal(partOf(p), 'toast');
});
test('missing, unknown and malformed role props have a safe toast fallback', () => {
 for (const p of [undefined, null, [], 42, 'agents', {}, { part: 'unknown' }, { tab: 'pane', target: null }]) assert.equal(partOf(p), 'toast');
});
test('dispatcher forwards init, render and optional close to the same role instance', async () => {
 const { readFile } = await import('node:fs/promises');
 let source = await readFile(new URL('./main.js', import.meta.url), 'utf8');
 source = source.replace(/^import .*;\n/gm, '');
 const classes = ['Agents','Spaces','Tabs','Pane','Menu','NewMenu','Toast'];
 const prelude = `const View = class {}; let current; const props = () => current;\n${partOf.toString()}\nconst PARTS_LIST = ${JSON.stringify(PARTS)};\n`;
 // partOf's constant name differs from the role constructor map.
 const routing = prelude.replace('if (PARTS.includes', 'if (PARTS_LIST.includes');
 const mocks = classes.map(name => `class ${name} { init(p,cx) { this.p = p; this.cx = cx; } render(cx) { return ["${name}", this.p, this.cx, cx]; } close(cx) { return Promise.resolve(cx); } }`).join('\n');
 const { default: Dispatcher, setProps } = await import(`data:text/javascript,${encodeURIComponent(routing + mocks + '\n' + source + '\nexport const setProps = p => { current = p; };')}`);
 for (const [i, part] of PARTS.entries()) {
   const p = { part, pane: 'p1', terminal: 'remote/t1', sortMenu: part === 'agents' };
   setProps(p);
   const d = new Dispatcher(); d.init({}, 'init-cx');
   assert.deepEqual(d.render('render-cx'), [classes[i], p, 'init-cx', 'render-cx']);
   assert.equal(await d.close('close-cx'), 'close-cx');
 }
});
