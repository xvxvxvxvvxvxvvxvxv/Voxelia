import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { DOCUMENT, SRC, events, scan, table } from './inventario.mjs';

const skip = !existsSync(SRC) && 'manca src/ dell\'originale';

test('ogni punto di src/ che suona ha il suo evento, e nessun evento è inventato', { skip }, () => {
  const places = new Set(scan().map(f => `${f.file} ${f.name}`)), known = events();
  assert.deepEqual([...places].filter(p => !known.has(p)), [], 'senza evento');
  assert.deepEqual([...known.keys()].filter(p => !places.has(p)), [], 'eventi di funzioni che non suonano');
});

test('il documento è aggiornato', { skip }, () => {
  const text = readFileSync(DOCUMENT, 'utf8').replaceAll('\r\n', '\n');
  assert.ok(text.includes(table().rows), 'lancia inventario.mjs');
});

test('i suoni citati esistono', () => {
  const catalog = JSON.parse(readFileSync(new URL('../../audio/catalogo.json', import.meta.url), 'utf8'));
  for (const e of events().values()) if (e.sound) assert.ok(catalog.suoni[e.sound], e.sound);
});
