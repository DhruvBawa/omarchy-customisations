// Run the patched QML functions without starting a second notification daemon.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

const source = fs.readFileSync(new URL('../build/dhruv.notifications/Service.qml', import.meta.url), 'utf8');
const functions = ['activate', 'invokeSenderAction', 'raiseUrgent', 'focusWindow'].map(name => {
  const start = source.indexOf('  function ' + name + '(');
  const end = source.indexOf('\n  }', start);
  assert.ok(start >= 0 && end > start, 'Missing QML function ' + name);
  return source.slice(start, end + 4);
}).join('\n');

function fixture(app, {pid = 0, visible = true, handled = true, exec = false} = {}) {
  const calls = [], deferred = [];
  const row = {app, source: app, senderPid: pid};
  const byPid = {address: '0x42', pid: 42};
  const bySource = {address: '0x1234', pid: 12};
  const open = () => calls.push('open-chat');
  const context = {
    raiseUntil: 0, raiseFor: null,
    refs: {key: {actions: handled ? [{identifier: 'default', invoke: open}] : []}},
    rowIndexFor: () => 0, toasts: {get: () => row},
    Security: {MAX_ACTIONS: 8, parseExecArgv: () => exec ? ['test-command'] : null},
    Util: {execArgv: () => calls.push('exec')},
    openWindows: () => visible ? [byPid, bySource] : [],
    windowsForSource: () => visible ? [bySource] : [],
    windowForPid: id => visible && id === byPid.pid ? byPid : null,
    windowForSource: () => visible ? bySource : null,
    Hyprland: {dispatch: command => calls.push(command.match(/address:(0x[0-9a-f]+)/)[1])},
    closeToast: () => calls.push('close'),
    Qt: {callLater: fn => deferred.push(fn)},
    Markup: {hostname: () => ''},
  };
  context.service = context;
  vm.runInNewContext(functions, context);
  return {calls, click: () => context.activate('key', true),
          urgent: address => context.raiseUrgent(address),
          flush: () => deferred.splice(0).forEach(fn => fn())};
}

for (const app of ['WhatsApp Desktop', 'Telegram Desktop']) {
  for (const [pid, address] of [[42, '0x42'], [0, '0x1234'], [99, '0x1234']]) {
    test(app + ' opens once and focuses after dismissal with PID ' + pid, () => {
      const f = fixture(app, {pid});
      f.click();
      assert.deepEqual(f.calls, ['open-chat', 'close']);
      f.flush();
      f.urgent('1234');
      assert.deepEqual(f.calls, ['open-chat', 'close', address]);
    });
  }

  for (const [name, options, expected] of [
    ['no window', {visible: false}, ['open-chat', 'close']],
    ['no sender action', {handled: false}, ['0x1234', 'close']],
    ['explicit command', {exec: true}, ['exec', 'close']],
  ]) {
    test(app + ' preserves stock behaviour with ' + name, () => {
      const f = fixture(app, options);
      f.click();
      f.flush();
      assert.deepEqual(f.calls, expected);
    });
  }
}

test('an urgent event before the callback consumes the focus request', () => {
  const f = fixture('Telegram Desktop', {pid: 42});
  f.click();
  f.urgent('42');
  f.flush();
  assert.deepEqual(f.calls, ['open-chat', 'close', '0x42']);
});

test('only the latest click can still request focus', () => {
  const f = fixture('WhatsApp Desktop');
  f.click();
  f.click();
  f.flush();
  assert.deepEqual(f.calls, ['open-chat', 'close', 'open-chat', 'close', '0x1234']);
});

test('other apps keep the default urgent-window behaviour', () => {
  const f = fixture('Other app');
  f.click();
  f.flush();
  assert.deepEqual(f.calls, ['open-chat', 'close']);
  f.urgent('1234');
  assert.deepEqual(f.calls, ['open-chat', 'close', '0x1234']);
});
