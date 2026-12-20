import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

const read = name => fs.readFileSync(new URL('../build/dhruv.workspaces/' + name, import.meta.url), 'utf8');
const apps = vm.createContext({});
vm.runInContext(read('WorkspaceApps.js'), apps);
const qml = read('Workspaces.qml');
const functions = ['blockOf', 'slotOf', 'workspaceIds', 'focusWorkspace'].map(name => {
  const start = qml.indexOf('  function ' + name + '(');
  const end = qml.indexOf('\n  }', start);
  assert.ok(start >= 0 && end > start, 'Missing QML function ' + name);
  return qml.slice(start, end + 4);
}).join('\n');

function bar(block, monitorName, values = []) {
  const commands = [];
  const root = {block, monitorName, slots: 10, commands, dispatch: cmd => commands.push(cmd)};
  root.root = root;
  root.Hyprland = {workspaces: {values}};
  vm.runInNewContext(functions, root);
  return root;
}

test('all ten slots stay visible on each monitor', () => {
  for (const block of [0, 1, 2]) {
    const widget = bar(block, 'DP-1');
    const slots = Array.from({length: 10}, (_, i) => i + 1);
    assert.deepEqual([...widget.workspaceIds()], slots.map(n => block * 10 + n));
    assert.deepEqual(Array.from(widget.workspaceIds(), widget.slotOf), slots);
  }
});

test('only visiting workspaces on this screen follow the local slots', () => {
  const here = {name: 'DP-2'};
  const widget = bar(1, here.name, [
    {id: 21, monitor: here}, {id: 14, monitor: here}, {id: 3, monitor: here},
    {id: -99, monitor: here}, {id: 0, monitor: here}, {id: 7, monitor: {name: 'DP-1'}}, {id: 4},
  ]);
  assert.deepEqual([...widget.workspaceIds()], [11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 3, 21]);
});

test('local clicks use the monitor and slot, visitors use their global ID', () => {
  const widget = bar(1, 'DP-2');
  widget.focusWorkspace(20);
  widget.focusWorkspace(3);
  assert.deepEqual(widget.commands, ['o.workspaces.focus(10, "DP-2")', 'hl.dsp.focus({ workspace = "3" })']);
});

const windowFor = (name, initialClass, appId) => ({
  lastIpcObject: {class: name, initialClass}, wayland: {appId},
});

for (const [name, win, key] of [
  ['mixed-case class', windowFor('  com-cburch-logisim-Main '), 'com-cburch-logisim-main'],
  ['desktop suffix', windowFor('Org.Telegram.Desktop'), 'org.telegram'],
  ['initial class', windowFor('', 'Folio'), 'folio'],
  ['Wayland ID', windowFor(null, null, 'org.omarchy.herdr'), 'org.omarchy.herdr'],
  ['packaged app', windowFor('org.mozilla.firefox'), 'firefox'],
  ['web app', windowFor('chrome-github.com__-Profile2'), 'chrome-github.com'],
  ['exact ID before partial class', windowFor('kitty-extra', '', 'folio'), 'folio'],
]) {
  test(name, () => {
    assert.ok(apps.appIcons[key]);
    assert.equal(apps.iconForToplevel(win), apps.appIcons[key]);
  });
}

test('unknown windows use the fallback icon', () => {
  for (const name of ['unmapped', 'constructor', '', null])
    assert.equal(apps.iconForToplevel(windowFor(name)), apps.defaultAppIcon);
});

test('one icon per window and names in the same order', () => {
  const ws = {toplevels: {values: ['kitty', 'kitty', 'folio'].map(name => windowFor(name))}};
  assert.equal(apps.workspaceIcons(ws), '  ');
  assert.equal(apps.workspaceTooltip(ws, '0'), 'Workspace 0 · kitty, kitty, folio');
});

test('missing and empty workspaces have an empty tooltip', () => {
  for (const ws of [null, {toplevels: {values: []}}])
    assert.equal(apps.workspaceTooltip(ws, '2'), 'Workspace 2 · Empty');
});
