import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import test from 'node:test';
import {fileURLToPath} from 'node:url';
import vm from 'node:vm';

const base = process.argv[2] || fileURLToPath(new URL('./build/', import.meta.url));
const read = file => readFileSync(base + '/' + file, 'utf8');
const tray = read('io.github.tyrichards.tray/Tray.qml');
const manager = read('omaplug/Panel.qml');

// Execute the actual handler bodies with stand-ins for shell objects.
function handler(source, name, context) {
  const match = source.match(new RegExp('^( *)function ' + name + '[(]([^)]*)[)] [{]([\\s\\S]*?)^\\1[}]', 'm'));
  assert.ok(match, name);
  return vm.runInNewContext('(function(' + match[2] + '){' + match[3] + '})', context);
}

test('both chevrons toggle on click and dismiss the other popup', () => {
  const clicks = [...tray.matchAll(/onPressed: (function\(button\) \{[^{}]*\{[^{}]*root\.drawerPopupOpen = !root\.drawerPopupOpen\s*\}\s*\})/g)];
  assert.equal(clicks.length, 2);
  for (const [, action] of clicks) {
    const Qt = {LeftButton: 1, RightButton: 2};
    let closed = 0;
    const root = {drawerPopupOpen: false, managePopupOpen: false, closeExteriorPopout: () => closed++};
    const click = vm.runInNewContext('(' + action + ')', {root, Qt});
    click(Qt.RightButton);
    assert.equal(root.managePopupOpen, true);
    click(Qt.LeftButton);
    assert.equal(root.managePopupOpen, false);
    assert.equal(root.drawerPopupOpen, true);
    click(Qt.LeftButton);
    assert.equal(root.drawerPopupOpen, false);
    assert.equal(closed, 2);
  }
});

test('opening a hosted panel dismisses the drawer', () => {
  const root = {drawerPopupOpen: true};
  const hostedRoot = {activeItem: {opened: false}};
  const changed = handler(tray, 'onOpenedChanged', {root, hostedRoot});
  changed();
  assert.equal(root.drawerPopupOpen, true);
  hostedRoot.activeItem.opened = true;
  changed();
  assert.equal(root.drawerPopupOpen, false);
});

for (const file of ['rimuru.screentime/qml/BarWidget.qml', 'omaplug/BarWidget.qml']) {
  test(file + ' uses the bar button until hosted, then keeps the tray position', () => {
    const button = {}, panelLoader = {item: {anchorItem: null}};
    const widget = {trayAnchorItem: null, settings: null};
    const inject = handler(read(file), 'injectPanel', {root: widget, panelLoader, button});
    inject();
    assert.equal(panelLoader.item.anchorItem, button);
    const popupAnchorProxy = {};
    const root = {QsWindow: {window: {contentItem: {}}}, width: 24, height: 30,
                  mapToItem: () => ({x: 360, y: 0})};
    handler(tray, 'snapshotPopupAnchor', {root, popupAnchorProxy})();
    const widgetSettings = {compact: true};
    handler(tray, 'injectProps', {root, activeItem: widget, popupAnchorProxy, widgetSettings})();
    root.width = 80;
    inject();
    assert.equal(widget.settings, widgetSettings);
    assert.equal(panelLoader.item.anchorItem, popupAnchorProxy);
    assert.deepEqual(popupAnchorProxy, {x: 360, y: 0, width: 24, height: 30});
  });
}

test('Omaplug recognises plain and wrapped widgets and skips unlisted entries', () => {
  const root = {parseCommandJson: JSON.parse};
  const widgets = ['clock', {id: 'audio'}, {entry: {id: 'timer'}},
                   {entry: {id: 'hidden'}, listed: false}, null];
  handler(manager, 'applyPluginConfig', {root})(JSON.stringify({bar: {layout: {right: [{widgets}]}}}));
  assert.deepEqual(Object.keys(root.nestedWidgetIds).sort(), ['audio', 'clock', 'timer']);
});
