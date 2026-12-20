import assert from 'node:assert/strict';
import fs from 'node:fs';
import test from 'node:test';
import vm from 'node:vm';

const model = vm.createContext({});
vm.runInContext(fs.readFileSync(new URL('../build/dhruv.lock/Status.js', import.meta.url), 'utf8'), model);

test('hide the network name while keeping signal strength', () => {
  const raw = 'wifi\tExample\t83\t5200\n';
  assert.equal(model.network(raw, false).name, 'Wi-Fi');
  assert.equal(model.network(raw, false).strength, 83);
  assert.equal(model.network(raw, true).name, 'Example');
});

test('wired and disconnected states do not expose interface names', () => {
  assert.equal(model.network('ethernet\teth0\t\t', true).name, 'Ethernet');
  assert.equal(model.network('', true).name, 'Offline');
});

test('missing and invalid Wi-Fi strength', () => {
  for (const value of ['', 'bad', '-2', '101'])
    assert.equal(model.network('wifi\tExample\t' + value, true).strength, -1);
});

test('skip Calcurse headings, incomplete rows and blank tasks', () => {
  const items = model.tasks('to do:\r\ninvalid\n1\t  \n0\tPlan\n2\tReview\tcode\n');
  assert.equal(items.length, 2);
  assert.equal(items[0].priority, 0);
  assert.equal(items[1].description, 'Review\tcode');
});

test('preserve every task for the overflow count', () => {
  const items = model.tasks('1\tExample\n'.repeat(9));
  assert.equal(items.length, 9);
  assert.equal(model.tasks('to do:\n').length, 0);
});
