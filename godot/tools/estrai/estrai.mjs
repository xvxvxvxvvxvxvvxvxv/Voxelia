#!/usr/bin/env node
// Legge il gioco originale mentre gira e scrive i suoi contenuti in godot/data/ e godot/i18n/game.en.po.
//   node godot/tools/estrai/estrai.mjs              riscrive tutto
//   node godot/tools/estrai/estrai.mjs --verifica   non scrive niente: dice se i file sul disco sono ancora quelli giusti
// Lanciato due volte dà gli stessi file, byte per byte. Vedi LEGGIMI.md per il formato.
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import { PROJECT } from '../comune/ambiente.mjs';
import { openBrowser, openGame } from './gioco.mjs';
import { formatJson, formatPo } from './scrivi.mjs';
import { buildReport } from './rapporto.mjs';
import { findRules } from './regole.mjs';

const PAGES = 6;
const SOURCE = join(PROJECT, '..', 'src');
const CHECK = process.argv.includes('--verifica');
const here = name => fileURLToPath(new URL(name, import.meta.url));
const input = name => JSON.parse(readFileSync(here(name), 'utf8'));
const GLOBALS = input('./globali.json'), RULES = input('./funzioni.json'), HIDDEN = input('./nascosti.json');
const VARIANTS = input('./varianti.json'), RECIPES = input('./modelli.json');

// Le tabelle che hanno un posto loro: le zone una per file, i testi nel file delle traduzioni.
const ELSEWHERE = { Z: 'world/zones/*.json, campo definition', EN: '../i18n/game.en.po', ENX: '../i18n/game.en.po' };

const files = new Map();
const problems = [];
const split = (items, n) => Array.from({ length: n }, (_, i) => items.filter((_, j) => j % n === i));

// ---------------------------------------------------------------- modelli: ognuno una volta sola, con un nome
const models = new Map(), byContent = new Map(), aliases = {};
function register(id, model, note) {
  const text = JSON.stringify(model);
  if (byContent.has(text)) {
    const first = byContent.get(text);
    if (first !== id && note !== undefined) (aliases[first] ||= []).push(id);
    return first;
  }
  let name = id;
  for (let n = 2; models.has(name); n++) name = `${id}.${n}`;
  models.set(name, note ? { ...model, note } : model);
  byContent.set(text, name);
  return name;
}
// Il nome di un modello trovato dentro una tabella o addosso a un'entità.
function nameOf(path) {
  const entity = path.match(/^@(\w+):([^@]+)@(.+)$/);
  if (entity) return `${{ npc: 'personaggio', en: 'nemico' }[entity[1]] || 'entita'}/${entity[2]}@${entity[3]}`;
  return 'tabella/' + path;
}
// Nei dati letti da una pagina i modelli sono numeri di quella pagina: qui diventano i nomi definitivi.
function rename(value, notes) {
  const names = notes.models.map(({ path, model }) => register(nameOf(path), model));
  const walk = v => {
    if (!v || typeof v !== 'object') return v;
    if (Array.isArray(v)) return v.map(walk);
    if (typeof v.$model === 'number') return { $model: names[v.$model] };
    return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, walk(x)]));
  };
  return walk(value);
}

const notes = { fields: [], empty: {}, skipped: {} };
function collect(n) {
  notes.fields.push(...n.fields);
  for (const k in n.empty) notes.empty[k] = (notes.empty[k] || 0) + n.empty[k];
  Object.assign(notes.skipped, n.skipped);
}

async function main() {
  const started = Date.now(), lap = what => console.log(`  ${what} (${((Date.now() - started) / 1000).toFixed(1)} s)`);
  const browser = await openBrowser();
  try {
    const games = await Promise.all(Array.from({ length: PAGES }, () => openGame(browser, { scripts: [here('./pagina.js')] })));
    const [first, fresh] = games.map(g => g.page);
    const newGame = (await Promise.all(games.map(g => g.page.evaluate(() => Extractor.start()))))[0];
    lap('gioco aperto');

    // I modelli con un nome loro: personaggi, nemici, e le ricette (equipaggiamento, animali, compagni, filmati…).
    const named = await first.evaluate(recipes => {
      const notes = Extractor.notebook(), out = [], failed = [];
      const add = (id, make, note = '') => {
        try {
          let v = make();
          v = v && typeof v[0] === 'number' ? { blocks: Extractor.blocksOf(v) } : Extractor.isModel(v) ? Extractor.toModel(v, id, notes) : Array.isArray(v) && !v.length ? { blocks: [] } : null;
          if (!v) throw new Error('non è un modello');
          out.push({ id, model: v, note });
        } catch (e) { failed.push(`${id}: ${e.message}`) }
      };
      for (const id of new Set([...Object.keys(NPCS), ...Object.keys(NPS)])) add('personaggio/' + id, () => { t = 0; return mkNpc(id, 5, 5).m });
      for (const id of Object.keys(E)) add('nemico/' + id, () => E[id].m, E[id].m.length ? '' : 'nell\'originale la lista è vuota: lo disegna una funzione (vedi nemico-abominio)');
      // d3Rec inghiotte gli errori: durante le ricette li facciamo uscire.
      const plain = d3Rec;
      d3Rec = (draw, fix, time) => { let error = null; const list = plain(() => { try { draw() } catch (e) { error = e } }, fix, time); if (error) throw error; return list };
      for (const r of recipes) add(r.id, () => { t = 0; NK = 0; return (0, eval)(r.js) }, r.note || '');
      d3Rec = plain;
      return { out, failed, notes: Extractor.close(notes) };
    }, RECIPES);
    collect(named.notes);
    problems.push(...named.failed.map(f => 'ricetta ' + f));
    for (const { id, model, note } of named.out) register(id, model, note);
    lap(`${named.out.length} modelli con un nome`);

    // Tabelle, zone e momenti della storia: le zone si dividono fra le pagine.
    const names = GLOBALS.filter(g => ['contenuto', 'editor'].includes(g.class) && !ELSEWHERE[g.name]).map(g => g.name);
    const zoneKeys = await first.evaluate(() => Object.keys(Z));
    const [tables, zones] = await Promise.all([
      fresh.evaluate(({ names, callable, drawable }) => {   // una pagina che non ha ancora fatto altro
        Extractor.start();
        for (const key of Object.keys(Z)) Extractor.enter(key);   // qualche tabella si completa entrando nelle zone (il cielo della stiva)
        Extractor.start();
        const notes = Extractor.notebook(), write = Extractor.serializer(notes, { callable, drawable }), out = {}, failed = [];
        for (const n of names) try { out[n] = write((0, eval)(n), n) } catch (e) { failed.push(`${n}: ${e.message}`) }
        const texts = { ...EN };
        const untranslated = [];
        for (const k in ENX) if (ENX[k] == null || ENX[k] === '') untranslated.push(k); else texts[k] = ENX[k];
        const live = { gear: Object.keys(CBW).length };
        return { out, failed, texts, untranslated, live, notes: Extractor.close(notes) };
      }, { names, callable: RULES.filter(r => r.callable).map(r => r.path), drawable: RULES.filter(r => r.drawable).map(r => r.path) }),
      Promise.all(split(zoneKeys, PAGES - 1).map((keys, i) => games.filter(g => g.page !== fresh)[i].page.evaluate(keys => keys.map(key => {
        const notes = Extractor.notebook();
        const zone = Extractor.zone(key, notes);
        return { key, zone, geometry: Extractor.geometry(Extractor.survey()), rerolled: Extractor.rerolled(key), notes: Extractor.close(notes) };
      }), keys))),
    ]);
    problems.push(...tables.failed.map(f => 'tabella ' + f));
    const tableData = rename(tables.out, tables.notes);
    collect(tables.notes);
    const zoneData = new Map(), rerolled = {};
    for (const z of zones.flat().sort((a, b) => zoneKeys.indexOf(a.key) - zoneKeys.indexOf(b.key))) {
      collect(z.notes);
      zoneData.set(z.key, rename(z.zone, z.notes));
      if (z.rerolled) rerolled[z.key] = z.rerolled;
      files.set(`data/world/zones/${z.key}.json`, formatJson(zoneData.get(z.key), 2));
      files.set(`data/world/geometry/${z.key}.json`, formatJson(z.geometry, 1, { pieces: 2 }));
    }
    lap(`${Object.keys(tableData).length} tabelle e ${zoneData.size} zone`);

    const invisible = await readDungeons(games.map(g => g.page));
    lap('dungeon');

    const states = await readVariants(games.map(g => g.page));
    lap(`${VARIANTS.length} momenti della storia`);

    // ---------------------------------------------------------------- si scrive
    const domains = {};
    for (const g of GLOBALS) if (g.name in tableData) (domains[g.domain] ||= {})[g.name] = tableData[g.name];
    for (const d in domains) files.set(`data/tables/${d}.json`, formatJson(domains[d], 2));
    const byCategory = {};
    for (const [id, m] of models) (byCategory[id.split('/')[0]] ||= {})[id] = m;
    for (const c in byCategory) files.set(`data/models/${c}.json`, formatJson(byCategory[c], 1));
    files.set('data/world/new_game.json', formatJson(newGame, 1));
    files.set('data/world/sample_hero.json', formatJson(await first.evaluate(() => Extractor.sampleHero()), 2));
    files.set('data/world/index.json', formatJson(Object.fromEntries([...zoneData].map(([k, z]) => [k, summary(z)])), 1));
    files.set('i18n/game.en.po', formatPo(tables.texts));

    const q = name => tableData[name];
    const counts = {
      zones: zoneData.size, dungeons: Object.keys(q('DG')).length, characters: Object.keys(q('NPCS')).length, enemies: Object.keys(q('E')).length,
      bosses: Object.values(q('E')).filter(e => e.boss).length, quests: Object.keys(q('QT')).length, films: Object.keys(q('FILMS')).length,
      scenes: Object.values(q('FILMS')).reduce((n, f) => n + f.L.length, 0), tracks: Object.keys(q('TRK')).length, weapons: Object.keys(q('CBW')).length,
      texts: Object.keys(tables.texts).filter(Boolean).length, tables: Object.keys(tableData).length, models: models.size,
      blocks: [...models.values()].reduce((n, m) => n + m.blocks.length, 0), entities: [...zoneData.values()].reduce((n, z) => n + z.entities.length, 0),
      variants: VARIANTS.length, variant_states: states,
    };
    files.set('data/counts.json', formatJson(counts, 1));

    const results = new Map();
    const look = v => { if (!v || typeof v !== 'object') return; if (v.$code && '$result' in v) results.set(v.$code, describe(v.$result)); for (const k in v) look(v[k]) };
    look(tableData);
    const report = buildReport({
      results, rerolled, invisible, gameRules: findRules(SOURCE, HIDDEN), removedVariants: VARIANTS.filter(v => v.removed),
      globals: GLOBALS, rules: RULES, hidden: HIDDEN, notes, counts, elsewhere: ELSEWHERE, untranslated: tables.untranslated, aliases,
      extracted: new Map(Object.entries(domains).flatMap(([d, t]) => Object.keys(t).map(n => [n, `tables/${d}.json`]))),
      entitySkip: await first.evaluate(() => Extractor.skipped()), strength: await first.evaluate(() => Extractor.strength()),
    });
    problems.push(...report.problems);
    files.set('data/report.json', formatJson(report.json, 2));
    files.set('data/RAPPORTO.md', report.markdown);
    files.set('data/INDICE.md', report.index);
    for (const g of games) problems.push(...g.problems);
    lap('rapporto');
  } finally { await browser.close() }

  if (problems.length) {
    console.error(`\n✗ ${problems.length} problemi: non scrivo niente`);
    for (const p of problems.slice(0, 40)) console.error('  ' + p);
    process.exit(1);
  }
  CHECK ? compare() : write();
}

// Dove si trova il risultato di una funzione che è stata chiamata.
const describe = r => r && r.$model ? `modello \`${r.$model}\`` : Array.isArray(r) && !r.length ? 'una lista vuota' : 'valore accanto al segno `$code`';

function summary(z) {
  const d = z.definition;
  // Il gioco alza `lv` secondo il livello dell'eroe e tiene in `lv0` quello della zona.
  return { name: z.name, size: z.size, level: d.lv0 ?? d.lv, interior: !!d.int, music: d.mus ?? null, entities: z.entities.length };
}

// Ogni momento della storia: si rifà la partita fino a lì, si entra in tutte le zone e si guarda che cosa è cambiato.
// Tanti momenti lasciano una zona nello stesso stato: ogni stato si scrive una volta sola, e solo di quello si registra la geometria.
async function readVariants(pages) {
  // Prima passata: terreno, decorazioni, edifici, entità.
  const parts = await Promise.all(split(VARIANTS, PAGES).map((list, i) => pages[i].evaluate(list => {
    const inline = Extractor.inline, fresh = Extractor.start(), keys = Object.keys(Z), base = new Map(keys.map(k => [k, inline(k)]));
    const seen = new Map(), pool = [], out = [];
    for (const v of list) {
      const save = Extractor.start(v.js), state = {}, zones = {};
      for (const f of new Set([...Object.keys(fresh), ...Object.keys(save)])) if (JSON.stringify(fresh[f]) !== JSON.stringify(save[f])) state[f] = save[f] ?? null;
      for (const key of keys) {
        const { diff } = Extractor.difference(base.get(key), inline(key)), text = JSON.stringify(diff);
        if (text === '{}') continue;
        if (!seen.has(key + text)) { seen.set(key + text, pool.length); pool.push(diff) }
        zones[key] = seen.get(key + text);
      }
      out.push({ id: v.id, state, zones });
    }
    return { pool, out };
  }, list)));
  const pools = {}, byId = new Map();
  for (const { pool, out } of parts) for (const v of out) byId.set(v.id, { ...v, pool });
  const variants = VARIANTS.map(v => {
    const { state, zones, pool } = byId.get(v.id), named = {};
    if (!Object.keys(zones).length) problems.push(`${v.id}: non cambia nessuna zona`);
    for (const key in zones) {
      const states = pools[key] ||= { states: [], texts: new Map() }, text = JSON.stringify(pool[zones[key]]);
      if (!states.texts.has(text)) { states.texts.set(text, states.states.length); states.states.push({ first: v.id, ...unwrap(pool[zones[key]]) }) }
      named[key] = states.texts.get(text);
    }
    return { ...v, state, zones: named };
  });
  // Seconda passata: la geometria di ogni stato diverso, nel primo momento in cui compare.
  const jobs = new Map();
  for (const key in pools) for (const s of pools[key].states) { if (!jobs.has(s.first)) jobs.set(s.first, []); jobs.get(s.first).push(key) }
  const work = [...jobs].map(([id, keys]) => ({ id, keys, js: VARIANTS.find(v => v.id === id).js })).sort((p, q) => q.keys.length - p.keys.length);
  const drawn = (await Promise.all(split(work, PAGES).map((list, i) => pages[i].evaluate(list => {
    const inline = Extractor.inline, base = new Map(), out = [];
    Extractor.start();
    for (const key of new Set(list.flatMap(j => j.keys))) base.set(key, { zone: inline(key), survey: Extractor.survey() });
    for (const j of list) {
      Extractor.start(j.js);
      for (const key of j.keys) { const b = base.get(key), d = Extractor.difference(b.zone, inline(key)); out.push({ id: j.id, key, geometry: Extractor.geometryDifference(b.survey, Extractor.survey(), d) }) }
    }
    return out;
  }, list)))).flat();
  let n = 0;
  for (const { id, key, geometry } of drawn) if (geometry) pools[key].states.find(s => s.first === id).geometry = geometry;
  for (const key in pools) { n += pools[key].states.length; files.set(`data/world/variants/${key}.json`, formatJson({ zone: key, states: pools[key].states }, 3)) }
  files.set('data/world/variants.json', formatJson(variants, 1));
  return n;
}
// I piani dei dungeon li rifà il generatore del remake (scripts/world/dungeon_generator.gd). Da qui escono due cose: com'è fatto
// ogni pezzo, e i piani dell'originale con cui la prova confronta il generatore. Di quasi tutti basta l'impronta.
const RUNS = { whole: [[0, '']], digest: [[1, ''], [2, ''], [9, ''], [0, 'K7QX'], [3, 'K7QX']] };
async function readDungeons(pages) {
  const list = await pages[0].evaluate(() => Object.entries(DG).map(([id, d]) => [id, d.fls]));
  const done = (await Promise.all(split(list, PAGES).map((part, i) => pages[i].evaluate(({ part, RUNS }) => part.map(([id, floors]) => {
    Extractor.start();
    const notes = Extractor.notebook(), whole = {}, digest = {};
    for (let f = 1; f <= floors; f++) {
      for (const [run, room] of RUNS.whole) whole[`${id}@${f}#${run}${room}`] = Extractor.dungeonFloor(id, f, run, room);
      for (const [run, room] of RUNS.digest) digest[`${id}@${f}#${run}${room}`] = hs(Object.values(Extractor.dungeonFloor(id, f, run, room)).join('\n'));
    }
    return { id, whole, digest, pieces: Extractor.dungeonPieces(id, notes), models: Extractor.close(notes).models };
  }), { part, RUNS })))).flat().sort((a, b) => list.findIndex(l => l[0] === a.id) - list.findIndex(l => l[0] === b.id));
  const pieces = {}, whole = {}, digest = {};
  for (const d of done) {
    const names = d.models.map(({ path, model }) => register(path.replaceAll(' ', '_'), model));
    pieces[d.id] = Object.fromEntries(Object.entries(d.pieces).sort(([a], [b]) => a < b ? -1 : 1).map(([group, list]) => [group, list.map(n => names[n])]));
    Object.assign(whole, d.whole);
    Object.assign(digest, d.digest);
  }
  files.set('data/world/dungeons.json', formatJson(pieces, 2));
  const invisible = {};
  for (const id in pieces) for (const group in pieces[id]) if (group.startsWith('arredo ')) for (const { note } of pieces[id][group].map(n => models.get(n))) if (note) {
    const entry = invisible[group.replace('arredo ', '')] ||= { note, dungeons: [] };
    if (!entry.dungeons.includes(id)) entry.dungeons.push(id);
  }
  files.set('tests/data/dungeon_floors.json', formatJson({ whole, digest }, 3));
  return invisible;
}

const unwrap = v => {
  if (!v || typeof v !== 'object') return v;
  if (Array.isArray(v)) return v.map(unwrap);
  if (v.$inline) return { $model: register(nameOf(v.$inline.path), v.$inline.model) };
  return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, unwrap(x)]));
};

// ---------------------------------------------------------------- disco
// Solo queste cartelle e questi file sono dell'estrattore: il resto di godot/ non si tocca.
function owned() {
  const out = [], walk = dir => { if (existsSync(dir)) for (const e of readdirSync(dir, { withFileTypes: true })) { const p = join(dir, e.name); e.isDirectory() ? walk(p) : out.push(relative(PROJECT, p).replaceAll('\\', '/')) } };
  for (const d of ['data/tables', 'data/models', 'data/world']) walk(join(PROJECT, d));
  return out;
}
function write() {
  const stale = owned().filter(f => !files.has(f));
  for (const f of stale) rmSync(join(PROJECT, f));
  let bytes = 0, changed = 0;
  for (const [f, text] of files) {
    const path = join(PROJECT, f);
    mkdirSync(dirname(path), { recursive: true });
    bytes += Buffer.byteLength(text);
    if (existsSync(path) && readFileSync(path, 'utf8') === text) continue;
    changed++;
    writeFileSync(path, text);
  }
  console.log(`✓ ${files.size} file, ${(bytes / 1e6).toFixed(1)} MB (${changed} scritti, ${stale.length} tolti)`);
}
function compare() {
  const wrong = [...files].filter(([f, text]) => !existsSync(join(PROJECT, f)) || readFileSync(join(PROJECT, f), 'utf8') !== text).map(([f]) => f).concat(owned().filter(f => !files.has(f)));
  if (wrong.length) {
    console.error(`✗ ${wrong.length} file non corrispondono più al gioco: ${wrong.slice(0, 12).join(', ')}\n  Rilancia: node godot/tools/estrai/estrai.mjs`);
    process.exit(1);
  }
  console.log(`✓ i ${files.size} file corrispondono al gioco`);
}

await main();
