// L'elenco dei modelli da costruire: { name, build() }. I dati vengono da data/, il disegno da modelli/ e da blocchi.mjs.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { character, hero, prop } from './blocchi.mjs';
import { Grid } from './griglia.mjs';
import { building } from './modelli/edifici.mjs';
import * as natura from './modelli/natura.mjs';
import * as arredi from './modelli/arredi.mjs';
import { ITEM_TYPES, item, wornItem } from './modelli/oggetti.mjs';
import * as terreno from './modelli/terreno.mjs';
import * as borgo from './modelli/borgo.mjs';
import * as tana from './modelli/tana.mjs';
import * as bosco from './modelli/bosco.mjs';
import * as cose from './modelli/cose.mjs';
import { goblin, rider } from './modelli/goblin.mjs';
import * as bestie from './modelli/bestie.mjs';
import { brokenCrown, crown } from './modelli/corona.mjs';
import * as film from './modelli/filmati.mjs';
import { ROOMS, room } from './modelli/stanze.mjs';
import * as mobili from './modelli/mobili.mjs';
import * as botteghe from './modelli/botteghe.mjs';
import * as palazzo from './modelli/palazzo.mjs';
import { chamberlain, king, watchman } from './modelli/corte.mjs';
import * as eroe from './modelli/eroe.mjs';
import * as merce from './modelli/merce.mjs';
import { ARMORS, HELMETS, armor, helmet, helmetGrid, wholeArmor } from './modelli/guardaroba.mjs';
import { CHAPTERS } from './capitoli/indice.mjs';
import { SHIELDS, UNIQUES, WEAPONS, shield, weapon, wholeWeapon } from './modelli/armi.mjs';

// Chi ha qualcosa di suo oltre al corpo dei dati.
const COURT = { 'personaggio/re@in_castle': king, 'personaggio/ciambellano@in_castle': chamberlain };

const cache = new Map();
export const data = path => { if (!cache.has(path)) cache.set(path, JSON.parse(readFileSync(join(PROJECT, 'data', path), 'utf8'))); return cache.get(path) };
const model = id => { const [file, name] = id.split('/'), m = data(`models/${file}.json`)[`${file}/${name}`]; if (!m) throw new Error(`modello sconosciuto: ${id}`); return m };

// L'eroe delle foto: corazza e scudo del Regno, spada leggendaria, mantello rosso.
const wearing = () => {
  const p = (name, color, group) => ({ model: model(`eroe-pezzo/${name}`), color, group });
  return [p('gambe', '#3b3a52'), p('busto', '#35619a', 'bd'), p('braccia', '#ffdfc0'), p('testa', '#ffdfc0', 'hd'), p('occhi', '#2f5f8a', 'hd'), p('capelli_Corti', '#7a4524', 'hd'), p('mantello_1', '#a8303a', 'bd'), p('zaino_1', undefined, 'bd'),
    { model: model('corazza-indossato/plate_r1') }, { model: model('scudo-indossato/kite_r2'), group: 'al' }, { model: model('arma-indossato/swd_r3'), group: 'wp' }];
};

// Chi si muove salta, rotola e cade: le suole si devono vedere.
const FIGURE = { bottom: true };

export function catalog() {
  const list = [], add = (name, build, options) => list.push({ name, build, options }), many = (name, n, fn, options) => { for (let k = 0; k < n; k++) add(`${name}_${k}`, () => fn(k), options) };
  const town = data('world/zones/town.json');
  town.buildings.forEach((b, i) => add(`aldoria/edificio_${i}`, () => building(b, i)));
  add('aldoria/fontana', () => arredi.fountain(), { bottom: false }); add('aldoria/piazza', () => terreno.plaza());
  const kinds = [['fruit', 'flowers', 'cloth'], ['jars', 'bread', 'fish']]; kinds.forEach((k, i) => { add(`arredi/banco_${i}`, () => arredi.stall(k, false)) });

  add('aldoria/mestieri', () => borgo.workshop()); add('aldoria/animali', () => borgo.petShop()); add('aldoria/porta_4', () => borgo.gate(4)); add('aldoria/porta_2', () => borgo.gate(2));
  many('arredi/smallStall', 4, borgo.smallStall);
  for (const name of ['dummy', 'sack', 'anvil', 'trough', 'pot', 'post', 'boat', 'candles', 'fencePost', 'fenceHalf']) add(`arredi/${name}`, () => borgo[name](0));
  // Le cose piccole che l'originale disegna dal codice, prese dalla geometria della zona così come sono.
  const drawn = data('world/geometry/town.json'), seen = new Set();
  town.entities.forEach((e, i) => { if (seen.has(e.k) || !['alv', 'alg', 'dig', 'al48', 'cls48b', 'torre43'].includes(e.k) || (e.k === 'alv' && drawn.pieces[drawn.entities[i]].length > 12)) return; seen.add(e.k); add(`aldoria/${e.k}`, () => prop({ blocks: drawn.pieces[drawn.entities[i]].map(b => { const c = [...b]; c[6] = drawn.palette[b[6]]; return c }) }, { seed: 30 + i })) });

  for (const mask of terreno.MASKS) many(`tana/roccia_${mask}`, mask === 15 ? 1 : 3, v => tana.rock(mask, v));
  for (const [style, n] of [['dirt', 3], ['plain', 4], ['moss', 3], ['straw', 3], ['rail', 1], ['rune', 4]]) many(`tana/suolo_${style}`, n, v => tana.floor(style, v));
  for (const name of ['campfire', 'spit', 'hut', 'totem', 'minecart', 'brazier', 'torch', 'goldpile', 'crystals', 'wisps', 'cage', 'chest', 'lever']) add(`tana/${name}`, () => tana[name]());
  many('tana/bones', 2, tana.bones); many('tana/mushrooms', 3, tana.mushrooms); add('tana/toadstool', () => tana.mushrooms(3)); many('tana/stalagmite', 2, tana.stalagmite); many('tana/log', 2, tana.log); many('tana/column', 2, tana.column); add('tana/islet', () => tana.islet()); add('tana/fianco', () => tana.flank()); for (const [name, id] of [['cerchio', 'ⓒ'], ['portale', 'ⓔ']]) add(`tana/${name}`, () => prop(model(`tabella/PR55.${id}`), { seed: 5 }));
  add('tana/stairs_up', () => tana.stairs(true)); add('tana/stairs_down', () => tana.stairs(false));
  ['goblin', 'arciere', 'ratto', 'sciamano_goblin', 'cavalcalupi', 're_goblin'].forEach((id, i) => { const m = model(`nemico/${id}`); add(`nemici/${id}`, () => m.kind === 'h' ? goblin(id, m, 50 + i) : id === 'cavalcalupi' ? rider(m, 50 + i) : prop(m, { seed: 50 + i, living: true }), FIGURE) });

  for (const mask of terreno.MASKS) many(`terreno/prato_${mask}`, mask === 15 ? 6 : 4, v => terreno.ground(mask, v)); many('terreno/prato_0', 4, v => terreno.ground(0, v)); many('terreno/ciuffi', 8, terreno.tufts);
  for (const mask of [0, ...terreno.MASKS]) many(`terreno/riva_${mask}`, 2, v => terreno.bank(mask, v));
  for (const mask of terreno.MASKS) many(`terreno/sentiero_${mask}`, 4, v => terreno.track(mask, v)); for (const mask of [0, ...terreno.MASKS]) many(`terreno/sponda_${mask}`, 2, v => terreno.brook(mask, v));
  many('natura/albero', 4, natura.tree); many('natura/cespuglio', 4, natura.bush); many('natura/siepe', 2, natura.hedge); many('natura/fioriera', 2, natura.planter);
  for (const name of ['lamp', 'bench', 'well', 'statue', 'board', 'hay', 'tower', 'flag']) add(`arredi/${name}`, () => arredi[name](0)); many('arredi/crate', 3, arredi.crate); many('arredi/barrel', 2, arredi.barrel); many('arredi/grave', 3, arredi.grave); many('arredi/wall', 3, arredi.wall);

  data('world/zones/forest.json').buildings.forEach((b, i) => add(`bosco/edificio_${i}`, () => building(b, 60 + i)));
  add('nemici/lupo', () => bestie.wolf({}, 3), FIGURE); add('nemici/slime', () => bestie.slime({}, 4), FIGURE); add('nemici/troll', () => bestie.troll(model('nemico/troll'), 5), FIGURE); add('nemici/goblin_forest', () => goblin('goblin', model('nemico/goblin@forest'), 61), FIGURE);
  const woods = { oak: ['quercia', 4], pine: ['pino', 3], birch: ['betulla', 3], edgeTree: ['bordo', 3], bush: ['cespuglio', 3], fern: ['felce', 3], rock: ['roccia', 3], ruin: ['rovina', 3], fallenLog: ['tronco', 2], redMushrooms: ['funghi', 2], menhir: ['menhir', 2], reeds: ['canne', 2], bridgeDeck: ['ponte', 2] };
  for (const [fn, [name, n]] of Object.entries(woods)) many(`bosco/${name}`, n, bosco[fn], fn === 'bridgeDeck' ? FIGURE : undefined);
  for (const [fn, name] of Object.entries({ greatOak: 'grande_quercia', stakePost: 'palo', stakeHalf: 'palizzata', bridgeRail: 'parapetto', bridgeEnd: 'soglia', tent: 'tenda', bonePile: 'ossa', moonAltar: 'altare', woodpile: 'legna', hideRack: 'pelli', signpost: 'cartello', moonHerb: 'erba_lunare' })) add(`bosco/${name}`, () => bosco[fn]());

  add('cose/forziere', () => cose.chest(false)); add('cose/forziere_ricco', () => cose.chest(true));
  for (const [fn, name] of Object.entries({ lever: 'leva', grate: 'grata', exitPortal: 'uscita', page: 'pagina', shard: 'frammento', cutHerb: 'erba_colta', hole: 'buca', bundle: 'fagotto', hooded: 'incappucciato' })) add(`cose/${name}`, () => cose[fn]());

  for (const name of cose.SIGN_NAMES) add(`cose/segno_${name}`, () => cose.sign(name));

  interiors(add);
  // Chi sta in città, poi chi sta nelle stanze: l'ordine decide il seme, e i primi non devono cambiare faccia.
  const motel = [2, 3, 4, 5, 6].map(k => `in_stanza${k}`), rooms = [...Object.keys(ROOMS), ...motel].map(id => data(`world/zones/${id}.json`));
  const people = new Set([town, ...rooms].flatMap(zone => zone.entities.filter(e => (e.k === 'npc' || e.k === 'dil48') && e.m?.$model).map(e => e.m.$model))); let seed = 1;
  for (const id of people) { const m = model(id), n = seed++, made = COURT[id]; add(`personaggi/${id.split('/')[1].replace('@', '_').replace('.', '_')}`, () => made ? made(m, n) : m.kind === 'h' ? character(m, n) : prop(m, { seed: n, living: true }), FIGURE) }
  // La ronda della notte non è nei dati della zona: sono quattro guardie della città con la torcia.
  ['', '_2', '_3', '_4'].forEach((end, i) => add(`personaggi/ronda_town${end}`, () => watchman(model(`personaggio/guardia@town.${i + 6}`), 200 + i), FIGURE));
  add('personaggi/eroe', () => hero(wearing(), { seed: 77 }), FIGURE);
  for (const type of ITEM_TYPES) for (let r = 0; r < 5; r++) add(`oggetti/${type}_${r}`, () => item(type, r));
  // Quello che sta sui banchi dei mercanti e non si indossa.
  for (const [name, build] of Object.entries({ pozione: () => merce.potion(), pozioni: merce.potionCrate, elisir_forza: () => merce.potion('#e0742a'), elisir_pietra: () => merce.potion('#7f8fa3', 'square'), sorpresa: merce.mystery, piccone: merce.pickaxe, forgia_1: () => merce.forging('#5fa8dc'), forgia_2: () => merce.forging('#a878d8') })) add(`merce/${name}`, () => build(), FIGURE);
  for (const id of merce.HARVESTS) add(`merce/raccolto_${id}`, () => merce.harvest(id), FIGURE);
  add('menu/corona', () => crown(data('tables/corona.json').CRGEM.map(g => ({ color: '#' + g.c.map(v => v.toString(16).padStart(2, '0')).join(''), broken: !!g.broken }))), FIGURE);
  // Un colore per frammento, nell'ordine di SHARDS: gli stessi di ShardCrown.COLORS.
  add('diario/corona', () => brokenCrown(['#4fb84a', '#8d58cc', '#e3a12c', '#8fd4ef', '#e2532a', '#1f9a93']), FIGURE);

  // Il guardaroba: un modello per forma; pelle, stoffe e rarità sono tinte che mette HeroFigure.
  const layer = (grid, pivots) => () => ({ parts: { all: grid().trimmed() }, pivots: { all: pivots }, height: 1 }), { hd, bd } = eroe.PIVOTS;
  add('eroe/corpo', () => eroe.body(), FIGURE); add('eroe/viso', () => eroe.face(), FIGURE);
  for (let k = 1; k < eroe.HAIRCUTS; k++) for (const under of Object.keys(eroe.HAIR_UNDER)) add(`eroe/capelli_${k}_${under}`, layer(() => eroe.hair(k, under), hd), FIGURE);
  for (let k = 1; k < 4; k++) add(`eroe/barba_${k}`, layer(() => eroe.beard(k), hd), FIGURE); add('eroe/barba_lunga', layer(eroe.longBeard, bd), FIGURE); for (let k = 0; k < 4; k++) add(`eroe/zaino_${k}`, layer(() => eroe.bag(k), bd), FIGURE);
  add('eroe/mantello', () => { const { top, tail } = eroe.cape(); return { parts: { all: top.trimmed(), coda: tail.trimmed() }, pivots: { all: bd, coda: [0, 11, -5] } } }, FIGURE);
  for (const type of [...HELMETS, 'natale']) add(`eroe/elmo_${type}`, () => helmet(type)); for (const type of ARMORS) add(`eroe/corazza_${type}`, () => armor(type));
  for (const type of [...WEAPONS, ...UNIQUES]) add(`eroe/arma_${type}`, () => weapon(type)); for (const type of SHIELDS) add(`eroe/scudo_${type}`, () => shield(type));
  // Quello che non ha ancora un modello da vicino (l'armeria) nello zaino e per terra si mostra com'è addosso, con i colori veri.
  for (const [types, grid] of [[WEAPONS, t => wholeWeapon(t).turned(3)], [HELMETS, helmetGrid], [ARMORS, wholeArmor], [SHIELDS, t => shield(t).parts.all]])
    for (const type of types) if (!ITEM_TYPES.includes(type)) for (let r = 0; r < 5; r++) add(`oggetti/${type}_${r}`, () => wornItem(grid(type), r));
  for (const type of UNIQUES) add(`oggetti/${type}_3`, () => wornItem(wholeWeapon(type).turned(3), 3)); // le armi dei capi sono sempre leggendarie
  films(add, many);
  // Dopo tutto il resto: chi c'era già non deve cambiare faccia. `make` sono i costruttori comuni.
  for (const chapter of CHAPTERS) chapter.models({ add, many, data, model, make: { building, character, prop, FIGURE } });
  return list;
}

// Chi si vede solo nei filmati, e gli oggetti di scena. I colori delle gemme sono quelli dei sei frammenti.
const CAST = ['aldric_primo', 'malakar_p', 'aldric_y', 'aldric_k', 'malakar_k', 'muratore', 'bimbo1', 'bimbo2', 'fuggiasco', 'fuggiasca', 'giardiniere', 'ronda'];
function films(add, many) {
  CAST.forEach((id, i) => add(`personaggi/${id}`, () => character(model(`personaggio/${id}`), 900 + i), FIGURE));
  add('film/corona', () => film.wholeCrown(data('tables/filmati.json').FCOL), FIGURE); add('film/piedistallo', () => film.pedestal()); add('film/scheggia', () => film.shard(), FIGURE);
  many('film/mattone', 4, film.brick, FIGURE); add('film/mattoni', () => film.brickPile());
  many('film/sabbia', 4, film.sand); many('film/duna', 3, film.dune); many('film/palma', 2, film.palm); many('film/colonna', 2, film.column); add('film/piramide', () => film.pyramid());
  many('film/neve', 4, film.snow); many('film/pino', 3, film.snowPine); many('film/roccia', 3, film.snowRock); many('film/ghiaccio', 2, film.ice); many('film/monte', 3, film.mountain);
}

// Gli arredi murati toccano il muro (stanze.mjs gli fa posto); gli altri si fermano al bordo della loro casella, così zoccoli, tende e mensole non ci finiscono dentro.
const BUILT_IN = new Set(['fucina/forgia', 'castello/troni', 'tempio/altare', 'mobili/camino_0', 'mobili/camino_1']);
function settled(made) {
  const back = made.grid.min[2] + 4; let first = Infinity; made.grid.each((x, y, z) => { if (z < first) first = z }); const by = back - first; // le griglie degli arredi hanno 4 voxel oltre la casella
  if (by <= 0) return made;
  const grid = new Grid(made.grid.min, made.grid.max.map((v, i) => v + (i === 2 ? by : 0))).stamp(made.grid, 0, 0, by);
  return { ...made, grid, lights: (made.lights ?? []).map(l => ({ ...l, at: [l.at[0], l.at[1], l.at[2] + by] })) };
}

// Gli interni: un guscio per stanza e gli arredi. Le misure nei nomi sono in caselle, larghezza × profondità.
function interiors(raw) {
  const add = (name, build, options) => raw(name, name.startsWith('stanze/') || BUILT_IN.has(name) ? build : () => settled(build()), options), many = (name, n, fn, options) => { for (let k = 0; k < n; k++) add(`${name}_${k}`, () => fn(k), options) };
  for (const id of Object.keys(ROOMS)) add(`stanze/${id}`, () => room(data(`world/zones/${id}.json`)));
  const sized = (name, sizes, fn) => { for (const w of sizes) add(`${name}_${w}`, () => fn(w)) }, all = (folder, from, names) => { for (const [fn, name] of Object.entries(names)) add(`${folder}/${name}`, () => from[fn]()) };
  const m = mobili, b = botteghe, p = palazzo;
  many('mobili/letto_1x1', 4, m.shortBed); many('mobili/letto_1x2', 4, m.longBed); many('mobili/letto_2x1', 4, m.daybed); many('mobili/castello', 2, m.bunk); add('mobili/letto_reale', () => m.royalBed());
  sized('mobili/libreria', [1, 2, 3, 4], w => m.bookcase(w)); sized('mobili/libreria_reale', [1, 2], w => m.bookcase(w, true)); for (const w of [1, 2, 3]) many(`mobili/scaffale_${w}`, 2, k => m.lowShelf(w, k)); sized('mobili/credenza', [1, 2], m.hutch); sized('mobili/armadio', [1, 2], m.wardrobe);
  many('mobili/tavolino', 3, m.smallTable); many('mobili/lettura', 2, m.readingTable); sized('mobili/mensa', [9], m.messTable); sized('mobili/scrittoio', [1, 2], m.desk); many('mobili/camino', 2, m.hearth); many('mobili/pianta', 3, m.plant); sized('mobili/panca', [2, 3], m.bench); sized('mobili/rastrelliera', [1, 2], m.weaponRack); many('mobili/armatura', 2, m.armour); many('mobili/busto', 2, m.bust); many('mobili/telo', 3, m.sheeted);
  add('mobili/cassettone_basso', () => m.dresser(false)); add('mobili/poltrona', () => m.sofa(1, '#7a2434')); add('mobili/divano', () => m.sofa(2)); add('mobili/stendardo', () => m.banner()); add('mobili/stendardo_verde', () => m.banner('#2f6148')); for (const [k, name] of ['nota', 'libro', 'cassetta'].entries()) add(`segreti/${name}`, () => m.note(k));
  all('mobili', m, { brokenShelf: 'scaffale_rotto', dresser: 'cassettone', footlocker: 'baule', familyTable: 'tavolo_famiglia', ruinedTable: 'tavolo_rotto', mapTable: 'mappe', lectern: 'leggio', scrolls: 'rotoli', flowerBox: 'fioriera', candelabrum: 'candelabro', floorCandles: 'candele', clock: 'pendola', stoolModel: 'sgabello' });
  all('fucina', b, { forge: 'forgia', anvilBlock: 'incudine', quench: 'tempra', coal: 'carbone', smithBench: 'banco' });
  all('taverna', b, { tavernBar: 'bancone', cardTable: 'carte' }); sized('taverna/botti', [1, 2, 3], b.caskRack); many('taverna/tavolo', 3, b.tavernTable);
  all('erbe', b, { apothecary: 'scaffale', herbCounter: 'bancone', cauldron: 'calderone' });
  all('forno', b, { breadOven: 'forno', doughTable: 'impasto' }); sized('forno/scaffale', [1, 2], b.breadShelf); sized('forno/bancone', [2, 3], b.breadCounter); many('forno/farina', 2, b.flourSacks);
  all('cucina', b, { stove: 'stufa', herbPot: 'erbe' }); add('cucina/piano_4', () => b.worktop(4, true)); add('cucina/piano_2', () => b.worktop(2, false)); many('cucina/tavolo', 2, b.kitchenTable);
  many('sartoria/manichino', 4, b.mannequin); many('sartoria/macchina', 2, b.sewingTable); all('sartoria', b, { clothShelf: 'stoffe', clothCounter: 'bancone' });
  all('gazzetta', b, { press: 'pressa', newsShelf: 'scaffale', newsPiles: 'pile' }); many('gazzetta/tavolo_2', 2, b.typeCase); many('gazzetta/tavolo_1', 2, b.newsTable); many('gazzetta/foglio', 2, b.looseNews);
  all('motel', b, { reception: 'reception', lowTable: 'tavolino' }); many('motel/divani', 2, b.lounge); sized('stalla/divisorio', [2, 3], b.stallDivider); all('stalla', b, { manger: 'mangiatoia', saddleRack: 'selle' }); many('stalla/fieno', 2, b.hayPile);
  many('serraglio/scaffale', 2, b.elementShelf); many('serraglio/nido', 2, b.nest); all('serraglio', b, { flaskCounter: 'banco', mutationAltar: 'altare', elementPool: 'vasca', trainingPole: 'palo', pen: 'paletto', penRail: 'staccionata' });
  many('casino/slot', 3, b.slotMachine); all('casino', b, { roulette: 'roulette', gamingTable: 'carte', diceTable: 'dadi', casinoBar: 'bar' });
  add('castello/colonna', () => p.pillar(true)); add('castello/colonna_segata', () => p.pillar(false)); many('castello/ritratto', 4, p.portrait); all('castello', p, { thrones: 'troni', console: 'consolle', councilTable: 'consiglio', armouryTable: 'tavolo_armi' }); sized('castello/seggi', [8], p.chairRow);
  add('tempio/altare', () => p.altar(3)); all('tempio', p, { pew: 'panca', lilies: 'gigli' }); add('cripta/altare', () => p.altar(2, true)); many('cripta/tomba', 3, p.tomb); all('cripta', p, { longTomb: 'tomba_lunga', royalTomb: 'sarcofago', sentinel: 'guardiana' });
  all('cella', p, { straw: 'pagliericcio', bars: 'sbarre', barsPost: 'stipite', barsDoor: 'porta' }); many('cella/macerie', 2, p.rubble); all('municipio', p, { mayorSeat: 'seggio', councilDesk: 'banco' }); many('municipio/sportello', 2, p.counterDesk);
  add('cielo/telescopio', () => p.telescope(false)); add('cielo/telescopio_grande', () => p.telescope(true)); all('cielo', p, { globe: 'globo', armillary: 'armillare' });
}
