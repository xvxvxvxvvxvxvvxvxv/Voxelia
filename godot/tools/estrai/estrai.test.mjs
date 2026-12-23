// La prova della tappa 1: apre il gioco, conta tutto da capo con codice indipendente (conta.js) e confronta con i JSON.
// Le parti lente girano insieme, ognuna nella sua pagina.
import { after, before, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { openBrowser, openGame } from './gioco.mjs';
import { DATA, lines, list, model, readJson, readPo, unroll } from './leggi.mjs';

const COUNTER = fileURLToPath(new URL('./conta.js', import.meta.url));
const PAGES = 4;
let browser, games;

// Il primo elenco di differenze, breve: con migliaia di righe diverse l'errore non si leggerebbe.
function sameLines(actual, expected, what) {
  if (actual.length === expected.length && actual.every((l, i) => l === expected[i])) return;
  const a = new Set(actual), b = new Set(expected);
  const missing = expected.filter(l => !a.has(l)), extra = actual.filter(l => !b.has(l));
  assert.fail(`${what}: ${expected.length} valori nel gioco, ${actual.length} nel file; mancano ${missing.length} (${missing.slice(0, 4).join(' | ')}), in più ${extra.length} (${extra.slice(0, 4).join(' | ')})`);
}

const split = (items, n) => Array.from({ length: n }, (_, i) => items.filter((_, j) => j % n === i));
const share = (items, work) => Promise.all(split(items, PAGES).map((part, i) => work(games[i].page, part))).then(r => r.flat());

const histogram = values => values.reduce((o, v) => { o[v] = (o[v] || 0) + 1; return o }, {});
const sorted = o => Object.fromEntries(Object.entries(o).sort(([a], [b]) => a < b ? -1 : 1));

// Gli stessi conti di Conta.zone, fatti sul file.
function countZone(z) {
  const decor = {};
  for (const code in z.decor) decor[code] = z.decor[code].length;
  return {
    size: z.size, terrain: sorted(histogram([...z.terrain.join('')])), decor: sorted(decor), buildings: z.buildings.length,
    buildingCells: Object.values(z.building_cells).reduce((n, cells) => n + cells.length, 0),
    entities: sorted(histogram(z.entities.map(e => e.k))), names: z.entities.reduce((n, e) => n + (e.n || '').length, 0),
    enemies: sorted(histogram(z.entities.filter(e => e.k === 'en').map(e => e.t))),
    doors: z.entities.filter(e => e.k === 'po').map(e => e.to).sort(), spawn: z.spawn, pier: z.pier || [],
  };
}
const tidy = z => ({ ...z, terrain: sorted(z.terrain), decor: sorted(z.decor), entities: sorted(z.entities), enemies: sorted(z.enemies) });

// Una zona com'è in un certo momento della storia: la base più le differenze.
function applyState(base, state) {
  const z = structuredClone(base), n = z.size;
  const rows = z.terrain.map(r => [...r]);
  for (const [cell, code] of Object.entries(state.terrain || {})) rows[Math.floor(cell / n)][cell % n] = String(code);
  z.terrain = rows.map(r => r.join(''));
  const cells = new Map(Object.entries(z.decor).flatMap(([code, list]) => list.map(c => [c, code])));
  for (const [cell, code] of Object.entries(state.decor || {})) code ? cells.set(+cell, code) : cells.delete(+cell);
  z.decor = {};
  for (const [cell, code] of cells) (z.decor[code] ||= []).push(cell);
  if (state.buildings) { z.buildings = state.buildings; z.building_cells = state.building_cells }
  if (state.spawn) z.spawn = state.spawn;
  if (state.pier) z.pier = state.pier;
  const e = state.entities || {}, gone = new Set(e.removed || []);
  for (const [i, fields] of e.changed || []) for (const k in fields) fields[k] === null ? delete z.entities[i][k] : z.entities[i][k] = fields[k];
  z.entities = z.entities.filter((_, i) => !gone.has(i)).concat(e.added || []);
  return z;
}

describe('estrazione dei dati', { concurrency: true }, () => {
  before(async () => {
    assert.ok(existsSync(join(DATA, 'counts.json')), 'godot/data non c\'è: lancia node godot/tools/estrai/estrai.mjs');
    browser = await openBrowser();
    games = await Promise.all(Array.from({ length: PAGES + 1 }, () => openGame(browser, { scripts: [COUNTER] })));
    await Promise.all(games.map(g => g.page.evaluate(() => Conta.start())));
  });
  after(async () => {
    const problems = games ? games.flatMap(g => g.problems) : [];
    await browser?.close();
    assert.deepEqual(problems, [], 'il gioco si è lamentato durante la prova');
  });

  test('i numeri sono quelli del gioco', async () => {
    const live = await games[PAGES].page.evaluate(() => (Conta.visit(), {
      zones: Object.keys(Z).length, dungeons: Object.keys(DG).length, characters: Object.keys(NPCS).length, enemies: Object.keys(E).length,
      bosses: Object.values(E).filter(e => e.boss).length, quests: Object.keys(QT).length, films: Object.keys(FILMS).length,
      scenes: Object.values(FILMS).reduce((n, f) => n + f.L.length, 0), tracks: Object.keys(TRK).length, weapons: Object.keys(CBW).length,
      texts: new Set([...Object.keys(EN), ...Object.keys(ENX)]).size,
    }));
    const counts = readJson('counts.json');
    for (const key in live) assert.equal(counts[key], live[key], key);
    // Quelli scritti nel documento del remake.
    const { zones, dungeons, characters, enemies, bosses, quests, films, scenes, tracks } = live;
    assert.deepEqual({ zones, dungeons, characters, enemies, bosses, quests, films, scenes, tracks },
      { zones: 138, dungeons: 12, characters: 216, enemies: 113, bosses: 25, quests: 130, films: 55, scenes: 192, tracks: 112 });
    assert.ok(live.texts > 14500 && live.texts < 15500, `testi: ${live.texts}`);
  });

  test('ogni tabella è uguale a quella del gioco, valore per valore', async () => {
    const names = [];
    for (const domain of list('tables')) for (const name in readJson(`tables/${domain}.json`)) names.push([domain, name]);
    assert.ok(names.length > 500, `solo ${names.length} tabelle`);
    await share(names, async (page, part) => {
      const live = await page.evaluate(names => { Conta.visit(); return names.map(n => Conta.lines(n)) }, part.map(([, n]) => n));
      part.forEach(([domain, name], i) => sameLines(lines(name, readJson(`tables/${domain}.json`)[name]).filter(l => !l.endsWith(' = ∅')), live[i].filter(l => !l.endsWith(' = ∅')), name));
    });
  });

  test('ogni tabella del gioco ha una spiegazione: estratta, oppure perché no', async () => {
    const cdp = await games[PAGES].page.context().newCDPSession(games[PAGES].page);
    const { names } = await cdp.send('Runtime.globalLexicalScopeNames', {});
    const tables = await games[PAGES].page.evaluate(names => names.filter(n => { let v; try { v = (0, eval)(n) } catch { return false } return v !== null && typeof v === 'object' }), names);
    assert.ok(tables.length > 700, `solo ${tables.length} tabelle nel gioco`);
    const known = new Map(readJson('report.json').globals.map(g => [g.name, g]));
    const inFiles = new Set(list('tables').flatMap(d => Object.keys(readJson(`tables/${d}.json`))));
    const unknown = tables.filter(n => !known.has(n)), noReason = tables.filter(n => known.has(n) && !known.get(n).why);
    assert.deepEqual(unknown, [], 'tabelle mai viste: vanno classificate in globali.json');
    assert.deepEqual(noReason, [], 'tabelle senza spiegazione');
    const lost = tables.filter(n => ['contenuto', 'editor'].includes(known.get(n).class) && !inFiles.has(n) && !known.get(n).file);
    assert.deepEqual(lost, [], 'contenuti non estratti');
  });

  test('ogni campo non estratto è nel rapporto, con la sua spiegazione', async () => {
    const report = readJson('report.json'), explained = new Map(report.fields.map(f => [f.path, f]));
    const names = list('tables').flatMap(d => Object.keys(readJson(`tables/${d}.json`)));
    const odd = (await share(names, (page, part) => page.evaluate(names => names.flatMap(n => Conta.odd(n)), part))).concat(
      await games[PAGES].page.evaluate(() => Conta.odd('Z')));
    const missing = [], poor = [];
    for (const line of odd) {
      const path = line.slice(0, -2), field = explained.get(path);
      if (!field && line.endsWith('ƒ')) missing.push(line);
      else if (field && !(field.what && field.remake && Number.isInteger(field.stage))) poor.push(path);
    }
    assert.deepEqual(missing.slice(0, 20), [], `${missing.length} funzioni fuori dal rapporto`);
    assert.deepEqual(poor.slice(0, 20), [], `${poor.length} campi senza spiegazione`);
    const alive = new Set(odd.map(l => l.slice(0, -2)));
    assert.deepEqual(report.fields.filter(f => f.kind === 'funzione' && !alive.has(f.path)).map(f => f.path).slice(0, 20), [], 'nel rapporto ci sono campi che nel gioco non esistono');
  });

  test('ogni zona ha lo stesso terreno, le stesse decorazioni, gli stessi abitanti', async () => {
    const keys = list('world/zones');
    assert.deepEqual([...keys].sort(), (await games[PAGES].page.evaluate(() => Object.keys(Z))).sort());
    await share(keys, async (page, part) => {
      const live = await page.evaluate(keys => { Conta.start(); return keys.map(k => Conta.zone(k)) }, part);
      part.forEach((key, i) => assert.deepEqual(countZone(readJson(`world/zones/${key}.json`)), tidy(live[i]), key));
    });
  });

  test('la geometria registrata ha gli stessi blocchi che il gioco disegna', async () => {
    await share(list('world/zones'), async (page, part) => {
      const live = await page.evaluate(keys => { Conta.start(); return keys.map(k => Conta.zone(k, true)) }, part);
      part.forEach((key, i) => {
        const g = readJson(`world/geometry/${key}.json`), n = readJson(`world/zones/${key}.json`).size;
        const pieces = [unroll(g.floors), unroll(g.objects)];
        assert.deepEqual(pieces.map(p => p.length), [n * n, n * n], `${key}: caselle`);
        const boxes = pieces.flat().concat(g.buildings).filter(p => p >= 0).flatMap(p => g.pieces[p]);
        assert.equal(boxes.length, live[i].boxes, `${key}: blocchi`);
        // Il volume arrotondato può scartare di pochissimo: le misure nel file hanno quattro decimali.
        const volume = boxes.reduce((v, b) => v + b[3] * b[4] * (b[5] + 1), 0);
        assert.ok(Math.abs(volume - live[i].volume) <= 1 + live[i].volume * 1e-3, `${key}: volume ${volume} invece di ${live[i].volume}`);
        assert.ok(boxes.every(b => g.palette[b[6]]), `${key}: colori`);
      });
    });
  });

  test('ogni momento della storia rifà la zona come nel gioco', async () => {
    const variants = readJson('world/variants.json');
    assert.ok(variants.length >= 134, `solo ${variants.length} varianti`);
    await share(variants, async (page, part) => {
      for (const v of part) {
        const keys = Object.keys(v.zones);
        const live = await page.evaluate(({ js, keys }) => { Conta.start(js); return keys.map(k => Conta.zone(k)) }, { js: v.js, keys });
        keys.forEach((key, i) => {
          const state = readJson(`world/variants/${key}.json`).states[v.zones[key]];
          assert.deepEqual(countZone(applyState(readJson(`world/zones/${key}.json`), state)), tidy(live[i]), `${v.id} · ${key}`);
        });
      }
    });
  });

  test('le traduzioni sono tutte nel file .po', async () => {
    const po = readPo(readFileSync(join(PROJECT, 'i18n/game.en.po'), 'utf8'));
    const live = await games[PAGES].page.evaluate(() => { Conta.visit(); const all = { ...EN }; for (const k in ENX) if (ENX[k] != null && ENX[k] !== '') all[k] = ENX[k]; delete all['']; return all });
    const wrong = Object.keys(live).filter(k => po.get(k) !== live[k]);
    assert.deepEqual(wrong.slice(0, 5), [], `${wrong.length} testi mancanti o diversi`);
    assert.equal(po.size, Object.keys(live).length);
  });

  test('ogni arredo che compare nei piani dei dungeon ha il suo pezzo', () => {
    const { whole } = JSON.parse(readFileSync(join(PROJECT, 'tests/data/dungeon_floors.json'), 'utf8')), pieces = readJson('world/dungeons.json'), missing = new Set();
    for (const key in whole) {
      const id = key.split('@')[0];
      for (const cell of whole[key].decor.split(' ').filter(Boolean)) if (!pieces[id][`arredo ${cell.slice(cell.indexOf(':') + 1)}`]) missing.add(`${id}: ${cell.slice(cell.indexOf(':') + 1)}`);
    }
    assert.deepEqual([...missing], []);
  });

  test('le zone che il gioco rimescola a ogni ingresso sono quelle dichiarate', async () => {
    const live = (await share(list('world/zones'), (page, part) => page.evaluate(keys => { Conta.start(); return keys.filter(k => Conta.where(k, 1) !== Conta.where(k, 2)) }, part))).sort();
    assert.ok(live.includes('forest') && live.includes('torre1') && !live.includes('campi'), live.join());
    assert.deepEqual(Object.keys(readJson('report.json').rerolled).sort(), live);
  });

  test('i muri dello Studio hanno tutte le forme che il caso può dare', async () => {
    const walls = readJson('tables/editor.json').EWAL;
    const live = await games[PAGES].page.evaluate(() => { Conta.start(); return EWAL.map((w, i) => [...new Set(Array.from({ length: 21 }, (_, n) => Conta.wall(i, n / 20)))].sort((a, b) => a - b)) });
    live.forEach((counts, i) => {
      const saved = [walls[i].f.$result, ...Object.values(walls[i].f.$variants || {})].map(m => model(m.$model).blocks.length);
      assert.deepEqual([...new Set(saved)].sort((a, b) => a - b), counts, walls[i].n);
    });
  });

  test('una scena che si muove resta fra le cose da rifare, anche se un fotogramma c\'è', () => {
    const report = readJson('report.json'), sets = report.fields.filter(f => f.path.startsWith('FSET.')), text = readFileSync(join(DATA, 'RAPPORTO.md'), 'utf8');
    assert.equal(sets.length, 20);
    for (const f of sets) {
      assert.ok(f.result && f.partial, f.path);
      const row = text.split('\n').find(l => l.startsWith(`| \`${f.path}\``));
      assert.ok(row.includes(f.result) && row.includes(f.remake), row);
    }
  });

  test('ogni regola scritta nel codice indica una riga che esiste', () => {
    const plain = s => s.replaceAll("\\'", "'").replace(/(\\n)+/g, ' ');   // negli esempi apostrofi e a capo sono già sciolti
    const wrong = [];
    for (const h of readJson('report.json').hidden) {
      const [, file, line] = h.where.match(/^(.+):(\d+)$/), source = plain(readFileSync(join(PROJECT, '..', file), 'utf8')).split('\n'), start = h.example.slice(0, 40);
      // Le voci che contano testi indicano dove cominciano; le regole la riga precisa.
      if (h.what.includes(' testi, ') || h.what.includes(' testo, ') ? !source.some(l => l.includes(start.slice(0, 16))) : !source[line - 1].includes(plain(start))) wrong.push(h.where);
    }
    assert.deepEqual(wrong, []);
  });

  test('i modelli: nessuno vuoto, nessun riferimento perso', () => {
    let models = 0;
    for (const category of list('models')) for (const [id, m] of Object.entries(readJson(`models/${category}.json`))) {
      models++;
      assert.equal(id.split('/')[0], category, id);
      assert.ok(Array.isArray(m.blocks) && (m.blocks.length || m.note), `${id} è vuoto`);
      for (const b of m.blocks) assert.ok(b.length >= 7 && b.slice(0, 6).every(Number.isFinite) && /^#[0-9a-f]{6}$/.test(b[6]), `${id}: ${JSON.stringify(b)}`);
      for (const g in m.groups || {}) for (const i of m.groups[g]) assert.ok(i < m.blocks.length, `${id}: il gruppo ${g} chiede il blocco ${i}`);
    }
    for (const key of list('world/zones')) for (const e of readJson(`world/zones/${key}.json`).entities) if (e.m) model(e.m.$model);
    assert.equal(readJson('counts.json').models, models);
  });
});
