// Run the patched handlers with simulated players and key events.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import test from 'node:test';
import {fileURLToPath} from 'node:url';
import vm from 'node:vm';

const read = file => readFileSync(file, 'utf8');
const base = process.argv[2] || fileURLToPath(new URL('./build/', import.meta.url));
const widget = read(base + '/io.github.saikomantisu.playerwidget/BarWidget.qml');
const service = read(base + '/bibek.media/Service.qml');
const bar = read(base + '/bibek.media/BarWidget.qml');

function extract(source, pattern) {
  const match = source.match(pattern);
  assert.ok(match, 'Missing handler ' + pattern);
  return match[1];
}

const keys = extract(widget, /Keys\.onPressed: (function\(event\) \{[\s\S]*?\n      \})/);
const Qt = {Key_Left: 1, Key_Right: 2, Key_Space: 3, Key_Escape: 4};
function panel() {
  const calls = [];
  const root = {panelOpen: true, hasMedia: true, runAction: key => calls.push(key),
                close: () => { root.panelOpen = false; }};
  const context = vm.createContext({root, Qt});
  const press = vm.runInContext('(' + keys + ')', context);
  for (const name of ['open', 'toggle']) {
    const body = extract(widget, new RegExp('function ' + name + '[(][)]: void [{]([^}]+)[}]'));
    root[name] = () => vm.runInContext(body, context);
  }
  return {root, calls, press};
}

for (const [key, action] of [[Qt.Key_Left, 'previous'], [Qt.Key_Right, 'next'], [Qt.Key_Space, 'playPause']]) {
  test(action + ' fires once per press', () => {
    const {calls, press} = panel();
    for (const isAutoRepeat of [false, true, true]) {
      const event = {key, isAutoRepeat};
      press(event);
      assert.equal(event.accepted, true);
    }
    assert.deepEqual(calls, [action]);
  });
}

test('Escape closes the panel and inactive shortcuts pass through', () => {
  const {root, calls, press} = panel();
  const unknown = {key: 25};
  press(unknown);
  assert.ok(!unknown.accepted);
  press({key: Qt.Key_Escape});
  assert.equal(root.panelOpen, false);
  const space = {key: Qt.Key_Space};
  press(space);
  assert.ok(!space.accepted);
  assert.deepEqual(calls, []);
});

test('IPC opens and toggles only with media available', () => {
  const {root} = panel();
  root.toggle();
  assert.equal(root.panelOpen, false);
  root.open();
  assert.equal(root.panelOpen, true);
  root.hasMedia = false;
  root.open();
  root.toggle();
  assert.equal(root.panelOpen, false);
});

const action = extract(service, /  (function runAction\(action, showFeedback, targetKey\) \{[\s\S]*?\n  \})/);
const icon = extract(bar, /property string playIcon: (.+)/);
for (const playing of [true, false]) {
  test('bar state and action agree when playing = ' + playing, () => {
    const calls = [];
    let reads = 0;
    const player = {
      get isPlaying() { reads++; return playing; },
      canPlay: true, canPause: true,
      play: () => calls.push('Play'), pause: () => calls.push('Pause'),
    };
    assert.equal(vm.runInNewContext(icon, {activePlayer: player}), playing ? '󰐊' : '󰏤');
    reads = 0;
    const runAction = vm.runInNewContext('(' + action + ')', {
      playerForAction: () => player, playerKey: () => 'test', trackSignature: () => '',
      scheduleOsd: (label, glyph) => calls.push(label, glyph),
    });
    assert.equal(runAction('playPause', true), true);
    assert.equal(reads, 1);
    assert.deepEqual(calls, playing ? ['Pause', 'Pause', 'media-pause'] : ['Play', 'Play', 'media-play']);
  });
}
