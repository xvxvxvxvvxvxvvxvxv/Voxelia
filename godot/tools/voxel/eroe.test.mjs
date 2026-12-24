import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { DYE, inkOf } from './griglia.mjs';
import { catalog } from './catalogo.mjs';
import { bake } from './cuoci.mjs';
import { mesh } from './mesh.mjs';
import * as eroe from './modelli/eroe.mjs';
import { UNIQUES, WEAPONS, SHIELDS, shield, weapon } from './modelli/armi.mjs';
import { ARMORS, FACE, HATS, HELMETS, armor, helmetGrid } from './modelli/guardaroba.mjs';

const TABLES = JSON.parse(readFileSync(join(PROJECT, 'data', 'tables', 'aspetto.json'), 'utf8'));
const cells = grid => { const s = new Set(); grid.each((x, y, z) => s.add(`${x},${y},${z}`)); return s };
const cached = new Map(), once = (name, make) => { if (!cached.has(name)) cached.set(name, cells(make())); return cached.get(name) };
function checkApart(layers) {
  const owner = new Map();
  for (const [name, set] of Object.entries(layers)) for (const at of set) {
    assert.ok(!owner.has(at), `${name} e ${owner.get(at)} si attraversano a ${at}`);
    owner.set(at, name);
  }
}

test('ogni forma dell\'originale ha il suo modello, addosso e nello zaino', () => {
  const names = new Set(catalog().map(e => e.name)), folder = { w: 'arma', h: 'elmo', c: 'corazza', s: 'scudo' };
  for (const [slot, types] of Object.entries({ w: WEAPONS, h: HELMETS, c: ARMORS, s: SHIELDS })) {
    const wanted = [...TABLES.EQT[slot]];
    assert.deepEqual([...types].sort(), wanted.sort(), `slot ${slot}`);
    for (const type of types) { assert.ok(names.has(`eroe/${folder[slot]}_${type}`), type); for (let r = 0; r < 5; r++) assert.ok(names.has(`oggetti/${type}_${r}`), `${type}_${r}`) }
  }
  for (const type of UNIQUES) assert.ok(names.has(`eroe/arma_${type}`) && names.has(`oggetti/${type}_3`), type);
  // Un pezzo del guardaroba, quando è un oggetto, poggia sul suo piano e non ha più tinte da decidere.
  for (const entry of catalog().filter(e => /^oggetti\/.*_3$/.test(e.name))) { const { grid, options } = entry.build(); if (options.scale !== 2) continue; assert.equal(grid.trimmed().min[1], 0, entry.name); grid.each((x, y, z, v) => assert.equal(inkOf(v).dye, 0, entry.name)) }
  assert.deepEqual(HATS.filter(h => h !== 'natale').sort(), [...TABLES.EQHAT.$set].sort()); assert.deepEqual([...FACE].sort(), [...TABLES.EQFACE.$set].sort());
});

test('sulla testa niente si attraversa: ogni elmo con ogni taglio e ogni barba', () => {
  for (const hat of [null, ...HELMETS, 'natale']) for (let style = 0; style < 6; style++) for (let beard = 0; beard < 4; beard++) {
    const layers = { testa: once('testa', () => eroe.head()) }, open = !hat || HATS.includes(hat), covered = FACE.includes(hat);
    if (open) layers.orecchie = once('orecchie', eroe.ears);
    if (!covered) layers.naso = once('naso', eroe.nose);
    if (!covered && beard) layers[`barba ${beard}`] = once(`b${beard}`, () => eroe.beard(beard));
    if (!covered && beard === 2) layers['barba lunga'] = once('lunga', eroe.longBeard);
    const under = !hat ? 'libero' : hat === 'crn' ? 'corona' : 'cappello';
    if (open && style) layers[`capelli ${style} ${under}`] = once(`c${style}${under}`, () => eroe.hair(style, under));
    if (hat) layers[`elmo ${hat}`] = once(`e${hat}`, () => helmetGrid(hat));
    checkApart(layers);
  }
});

test('la testa chiusa occupa lo stesso posto di quella aperta', () => assert.deepEqual(cells(eroe.head(true)), cells(eroe.head())));

test('sul corpo niente si attraversa: ogni corazza con mantello e ogni zaino', () => {
  for (const type of [null, ...ARMORS]) for (let level = 0; level < 4; level++) {
    const { top, tail } = eroe.cape(), parts = type ? armor(type).parts : eroe.body().parts, layers = { 'barba lunga': cells(eroe.longBeard()), mantello: cells(top), coda: cells(tail), zaino: cells(eroe.bag(level)) };
    for (const [name, grid] of Object.entries(parts)) if (name !== 'hd') layers[`${type} ${name}`] = cells(grid);
    checkApart(layers);
  }
});

test('il pugno chiude il manico: ogni arma parte dalla mano e ogni scudo dalla cinghia', () => {
  for (const type of [...WEAPONS, ...UNIQUES]) {
    const { parts: { all }, pivots } = weapon(type);
    assert.deepEqual(pivots.all, [.5, .5, .5], type);
    for (let y = -1; y < 2; y++) assert.ok(all.get(0, y, 0), `${type}: a ${y} il manico manca`);
    // Dove passano le dita non c'è altro che il manico.
    all.each((x, y, z) => { if (y >= -1 && y < 2) assert.ok(Math.abs(x) <= 2 && z >= -2 && z <= 3, `${type}: ${x},${y},${z} è dentro la mano`) });
    assert.ok(all.max[1] >= 9 && all.min[1] <= -2, `${type} va da ${all.min[1]} a ${all.max[1]}`);
  }
  for (const type of SHIELDS) assert.ok(shield(type).parts.all.min[2] >= 1, `${type}: entra nel braccio`);
});

test('la tinta sta nei tre bit alti del materiale e non disturba la mesh', () => {
  const m = mesh(weapon('swd').parts.all, { bottom: true }).solid, dyes = new Set(), materials = new Set();
  for (let i = 0; i < m.custom.length; i += 4) { dyes.add(m.custom[i] >> 5); materials.add(m.custom[i] & 31) }
  assert.deepEqual([...dyes].sort(), [0, DYE.rarity]); assert.ok(Math.max(...materials) < 16);
  weapon('swd').parts.all.each((x, y, z, v) => assert.ok((inkOf(v).dye ?? 0) <= 7));
});

test('i pezzi del guardaroba sono leggeri', () => {
  const limits = { corpo: 700, viso: 300, capelli: 700, barba: 130, zaino: 340, mantello: 200, elmo: 650, corazza: 1000, arma: 760, scudo: 360 };
  for (const entry of catalog().filter(e => e.name.startsWith('eroe/'))) {
    const quads = Object.values(bake(entry).parts).reduce((sum, m) => sum + m.solid.quads, 0), limit = limits[entry.name.match(/\/([a-z]+)/)[1]];
    assert.ok(quads > 0 && quads <= limit, `${entry.name}: ${quads} facce, al massimo ${limit}`);
  }
});
