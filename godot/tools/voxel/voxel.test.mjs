import { test } from 'node:test';
import assert from 'node:assert/strict';
import { Clumps, Grid, ink, MATERIAL } from './griglia.mjs';
import { mesh, meshOf } from './mesh.mjs';
import { pack, unpack } from './pacco.mjs';
import { character } from './blocchi.mjs';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';

const RED = ink('#c03030', MATERIAL.paint), BLUE = ink('#3050c0', MATERIAL.paint);

// Rifà le facce una per una, voxel per voxel, e controlla che la mesh copra le stesse: né buchi, né facce doppie, né facce interne.
function checkCoverage(grid, surface, { bottom = false } = {}) {
  const expected = new Map(), at = (x, y, z, d) => `${x},${y},${z},${d}`;
  const N = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
  grid.each((x, y, z, v) => N.forEach(([a, b, c], d) => {
    if (grid.get(x + a, y + b, z + c)) return;
    if (!bottom && d === 3 && y === grid.min[1]) return;
    expected.set(at(x, y, z, d), v);
  }));
  const seen = new Set();
  for (let q = 0; q < surface.quads; q++) {
    const p = [0, 1, 2, 3].map(k => surface.position.slice((q * 4 + k) * 3, (q * 4 + k) * 3 + 3).map(v => v / 0.05));
    const n = [...surface.normal.slice(q * 12, q * 12 + 3)], d = N.findIndex(m => m.every((v, i) => v === n[i])), axis = n.findIndex(v => v);
    const lo = [0, 1, 2].map(i => Math.round(Math.min(...p.map(c => c[i])))), hi = [0, 1, 2].map(i => Math.round(Math.max(...p.map(c => c[i]))));
    if (n[axis] > 0) lo[axis] -= 1; else hi[axis] += 1;
    for (let x = lo[0]; x < hi[0]; x++) for (let y = lo[1]; y < hi[1]; y++) for (let z = lo[2]; z < hi[2]; z++) {
      const key = at(x, y, z, d);
      assert.ok(expected.has(key), `faccia di troppo: ${key}`);
      assert.ok(!seen.has(key), `faccia doppia: ${key}`);
      seen.add(key);
    }
    // Il verso dei triangoli: in Godot la faccia si vede quando i vertici girano in senso orario.
    const [a, b, c] = [0, 1, 2].map(k => p[surface.index[q * 6 + k] - q * 4]);
    const u = b.map((v, i) => v - a[i]), w = c.map((v, i) => v - a[i]);
    const cross = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]];
    assert.ok(cross.reduce((s, v, i) => s + v * n[i], 0) < 0, 'faccia girata al contrario');
  }
  assert.equal(seen.size, expected.size, 'facce mancanti');
}

test('un cubo pieno ha sei facce, una per lato, e quella appoggiata a terra si toglie', () => {
  const g = new Grid([0, 0, 0], [8, 8, 8]);
  g.box([0, 0, 0], [8, 8, 8], RED);
  assert.equal(mesh(g, { bottom: true }).solid.quads, 6);
  assert.equal(mesh(g).solid.quads, 5);
  checkCoverage(g, mesh(g, { bottom: true }).solid, { bottom: true });
});

test('due colori vicini non si uniscono, ma fra loro non resta nessuna faccia', () => {
  const g = new Grid([0, 0, 0], [8, 4, 4]);
  g.box([0, 0, 0], [4, 4, 4], RED); g.box([4, 0, 0], [8, 4, 4], BLUE);
  const s = mesh(g, { bottom: true }).solid;
  assert.equal(s.quads, 10);
  checkCoverage(g, s, { bottom: true });
});

test('forme a caso: ogni faccia visibile c\'è una volta sola', () => {
  let seed = 7; const rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647;
  for (let round = 0; round < 12; round++) {
    const g = new Grid([-5, 0, -6], [6, 9, 5]);
    for (let k = 0; k < 260; k++) g.set(-5 + Math.floor(rnd() * 11), Math.floor(rnd() * 9), -6 + Math.floor(rnd() * 11), rnd() < .5 ? RED : BLUE);
    g.box([-3, 0, -3], [3, 5, 2], RED);
    checkCoverage(g, mesh(g).solid);
  }
});

test('l\'angolo fra un muro e il pavimento è più scuro del resto', () => {
  const g = new Grid([0, 0, 0], [10, 10, 10]);
  g.box([0, 0, 0], [10, 1, 10], RED); g.box([0, 1, 0], [1, 10, 10], RED);
  const s = mesh(g).solid; let dark = 1, light = 0;
  for (let v = 0; v < s.quads * 4; v++) { if (s.normal[v * 3 + 1] !== 1) continue; dark = Math.min(dark, s.color[v * 4 + 3]); light = Math.max(light, s.color[v * 4 + 3]) }
  assert.ok(dark < light, `occlusione: ${dark} contro ${light}`);
  assert.equal(light, 1);
});

test('i bordi sporgenti e gli angoli rientranti sono segnati per lo shader', () => {
  const g = new Grid([0, 0, 0], [4, 4, 4]);
  g.box([0, 0, 0], [4, 4, 4], RED);
  const s = mesh(g).solid;
  for (let v = 0; v < s.quads * 4; v++) assert.equal(s.custom[v * 4 + 1], 0b01010101, 'tutti e quattro i lati sporgono');
});

test('vetro e acqua stanno in una superficie a parte e non nascondono quello che c\'è dietro', () => {
  const g = new Grid([0, 0, 0], [4, 4, 4]), glass = ink('#a0c0e0', MATERIAL.glass);
  g.box([0, 0, 0], [4, 4, 2], RED); g.box([0, 0, 2], [4, 4, 4], glass);
  const m = mesh(g, { bottom: true });
  assert.ok(m.clear.quads > 0);
  assert.equal(m.solid.quads, 6, 'la faccia dietro il vetro si vede');
});

test('un timbro girato quattro volte torna uguale', () => {
  const a = new Grid([0, 0, 0], [6, 4, 3]); a.box([0, 0, 0], [2, 4, 1], RED); a.set(5, 2, 2, BLUE);
  let b = a; for (let k = 0; k < 4; k++) b = b.turned(1);
  assert.deepEqual([...b.min, ...b.max], [...a.min, ...a.max]);
  a.each((x, y, z, v) => assert.equal(b.get(x, y, z), v));
});

test('il pacco si rilegge uguale', () => {
  const g = new Grid([0, 0, 0], [5, 5, 5]); g.box([1, 0, 1], [4, 4, 4], RED);
  const s = mesh(g).solid, back = unpack(pack([{ name: 'prova/cubo', parts: { all: { solid: s } }, extra: { height: 4 } }]));
  assert.equal(back[0].name, 'prova/cubo');
  assert.equal(back[0].extra.height, 4);
  assert.deepEqual([...back[0].parts.all.solid.position], [...s.position]);
  assert.deepEqual([...back[0].parts.all.solid.index], [...s.index]);
  assert.deepEqual([...back[0].parts.all.solid.custom], [...s.custom]);
});

test('una mattonella disegna solo il suo quadrato, e i lati dove il terreno continua restano aperti', () => {
  const g = new Grid([-4, 0, -4], [12, 6, 12]);
  g.box([-4, 0, -4], [12, 3, 12], RED);
  const s = mesh(g, { region: [[0, 0, 0], [8, 6, 8]] }).solid;
  assert.equal(s.quads, 1, 'solo la faccia di sopra');
  for (let v = 0; v < 4; v++) assert.ok(s.position[v * 3] <= .401 && s.position[v * 3] >= -.001);
});

test('quello che si impugna è una parte sua, con il perno nella mano', () => {
  const read = (file, name) => JSON.parse(readFileSync(join(PROJECT, 'data', 'models', `${file}.json`), 'utf8'))[`${file}/${name}`];
  const goblin = character(read('nemico', 'goblin'), 1), archer = character(read('nemico', 'arciere'), 1), bare = character(read('personaggio', 'lino'), 1);
  assert.ok(goblin.parts.wp, 'la mazza del goblin'); assert.ok(!goblin.parts.wl);
  assert.ok(archer.parts.wl, "l'arco sta nella sinistra"); assert.ok(!archer.parts.wp);
  assert.ok(!bare.parts.wp && !bare.parts.wl, 'a mani vuote non c\'è niente');
  const hand = goblin.pivots.wp, arm = goblin.parts.ar;
  assert.ok(hand[1] >= arm.min[1] && hand[1] <= arm.min[1] + 4, `il perno è all'altezza della mano: ${hand}, braccio da ${arm.min[1]}`);
  assert.ok(goblin.parts.wp.min[0] <= hand[0] && goblin.parts.wp.max[0] >= hand[0], 'il perno sta dentro il manico');
});

test('gli alberi del bosco sono leggeri: nella foresta se ne vedono centinaia insieme', async () => {
  const bosco = await import('./modelli/bosco.mjs');
  for (const [name, limit] of [['oak', 1800], ['pine', 1600], ['birch', 1500], ['edgeTree', 1800], ['bush', 700], ['rock', 700]]) for (let v = 0; v < 3; v++) {
    const quads = meshOf(bosco[name](v)).solid.quads;
    assert.ok(quads <= limit, `${name} ${v}: ${quads} facce, al massimo ${limit}`);
    assert.ok(quads > 100, `${name} ${v} è quasi vuoto`);
  }
});

test('un albero del bosco poggia a terra e il tronco sta nella sua casella', async () => {
  const bosco = await import('./modelli/bosco.mjs');
  for (const name of ['oak', 'pine', 'birch', 'edgeTree']) for (let v = 0; v < 3; v++) {
    const { grid, clumps } = bosco[name](v), q = clumps.scale; let ground = 0, wide = 0;
    grid.each((x, y, z) => { if (y === 0) ground++; if (y < 12) wide = Math.max(wide, Math.abs(x + .5), Math.abs(z + .5)) });
    clumps.each((x, y, z) => { if (y * q < 12) wide = Math.max(wide, Math.abs(x + .5) * q, Math.abs(z + .5) * q) });
    assert.ok(ground > 6, `${name} ${v} non tocca terra`);
    assert.ok(wide <= 16, `${name} ${v}: in basso arriva a ${wide} voxel dal centro`);
  }
});

test('una griglia a ciuffi dà le stesse facce della griglia fine, ma unite', () => {
  const wide = new Clumps([-8, 0, -8], [8, 12, 8], 4), fine = new Grid([-8, 0, -8], [8, 12, 8]);
  for (const [X, Y, Z] of [[-1, 0, 0], [0, 0, 0], [0, 1, 0], [1, 2, -2]]) { wide.set(X, Y, Z, RED); fine.box([X * 4, Y * 4, Z * 4], [X * 4 + 4, Y * 4 + 4, Z * 4 + 4], RED) }
  checkCoverage(fine, mesh(wide, { bottom: true, scale: 4 }).solid, { bottom: true });
  assert.ok(wide.at(-1, 3, 2) && !wide.at(-5, 3, 2));
});

// ---- interni -------------------------------------------------------------------------------------------------------------------

const interiors = async () => { const { catalog, data } = await import('./catalogo.mjs'), stanze = await import('./modelli/stanze.mjs'); return { ...stanze, data, list: catalog(), ids: Object.keys(stanze.ROOMS) } };
const FURNITURE = ['mobili', 'fucina', 'taverna', 'erbe', 'forno', 'cucina', 'sartoria', 'gazzetta', 'motel', 'stalla', 'serraglio', 'casino', 'castello', 'tempio', 'cripta', 'cella', 'municipio', 'cielo'];
const BUILT_IN = ['fucina/forgia', 'castello/troni', 'tempio/altare', 'mobili/camino_0', 'mobili/camino_1'];

test('gli arredi poggiano a terra, stanno nella loro casella e non pesano', async () => {
  const { list } = await interiors(), pieces = list.filter(e => FURNITURE.includes(e.name.split('/')[0]));
  assert.ok(pieces.length > 120, `solo ${pieces.length} arredi`);
  for (const { name, build, options } of pieces) {
    const made = build(), { grid } = made; let first = Infinity, lowest = Infinity, touching = 0;
    grid.each((x, y, z) => { first = Math.min(first, z); lowest = Math.min(lowest, y); if (y === 0) touching++ });
    if (name !== 'serraglio/staccionata') { assert.equal(lowest, 0, `${name} non poggia a terra`); assert.ok(touching > 3, `${name} sta su un punto`) } // la staccionata la reggono i paletti
    if (!BUILT_IN.includes(name)) assert.ok(first >= grid.min[2] + 4, `${name} entra nel muro: comincia a ${first}`);
    const quads = mesh(grid, { ...options, ...made.options }).solid.quads, cells = Math.round(grid.size[0] / 32) * Math.round((grid.size[2] - 8) / 32); assert.ok(quads < 3000 * Math.max(1, cells), `${name}: ${quads} facce su ${cells} caselle`);
  }
});

test('dietro un mobile alto il muro è libero, e quello che sporge basso non entra in nessun arredo', async () => {
  const { ids, data, room, plan, TALL } = await interiors(), wrong = [];
  for (const id of ids) {
    const zone = data(`world/zones/${id}.json`), p = plan(zone), { parts } = room(zone), hits = new Set();
    for (const part of ['nord', 'ovest']) parts[part].each((x, y, z) => {
      const X = Math.floor(x / 32), Z = Math.floor(z / 32); if (y < 0 || !p.floor(X, Z)) return;
      const code = p.code(X, Z); if (code && (TALL.includes(code) ? y < 44 : y < 30)) hits.add(`${id} ${X},${Z} «${code}»`);
    });
    wrong.push(...hits);
  }
  assert.deepEqual(wrong, []);
});

test('ogni passaggio di una stanza è un varco nel muro, con lo zerbino davanti', async () => {
  const { ids, data, room, plan } = await interiors();
  for (const id of ids) {
    const zone = data(`world/zones/${id}.json`), p = plan(zone), { parts } = room(zone);
    for (const q of p.doors.filter(d => d.face === 's' || d.face === 'e')) {
      const edge = (q.face === 's' ? p.box[3] : p.box[2]) * 32 + 8; // dentro lo spessore del muro
      const at = q.face === 's' ? [q.at, 6, edge] : [edge, 6, q.at]; if (q.kind !== 'up') assert.equal(parts.basso.get(...at), 0, `${id}: ${q.title} è murato`);
      assert.ok(parts.basso.get(...(q.face === 's' ? [q.at + 15, 6, edge] : [edge, 6, q.at + 15])), `${id}: ${q.title} non ha lo stipite`);
    }
  }
});

test('la corte porta i suoi segni: corona, scettro e bastone stanno nelle parti che si muovono', async () => {
  const { list } = await interiors(), get = n => list.find(e => e.name === `personaggi/${n}`).build();
  const king = get('re_in_castle'), chamberlain = get('ciambellano_in_castle');
  assert.ok(king.parts.wp, 'lo scettro nella destra'); assert.ok(king.height > 1.85, `la corona si alza sulla testa: ${king.height}`);
  assert.ok(chamberlain.parts.wl, 'il bastone nella sinistra'); assert.ok(chamberlain.parts.wp, 'la pergamena nella destra');
  const { inkOf } = await import('./griglia.mjs'); for (const made of [king, chamberlain]) for (const g of Object.values(made.parts)) g.each((x, y, z, v) => assert.ok(!inkOf(v).glow, 'né il re né il ciambellano fanno luce'));
});
