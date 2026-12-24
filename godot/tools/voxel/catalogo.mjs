// L'elenco dei modelli da costruire: { name, build() }. I dati vengono da data/, il disegno da modelli/ e da blocchi.mjs.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { character, hero, prop } from './blocchi.mjs';
import { building } from './modelli/edifici.mjs';
import * as natura from './modelli/natura.mjs';
import * as arredi from './modelli/arredi.mjs';
import { ITEM_TYPES, item } from './modelli/oggetti.mjs';
import * as terreno from './modelli/terreno.mjs';
import * as borgo from './modelli/borgo.mjs';
import * as tana from './modelli/tana.mjs';
import * as bosco from './modelli/bosco.mjs';
import { goblin, rider } from './modelli/goblin.mjs';
import * as bestie from './modelli/bestie.mjs';
import { crown } from './modelli/corona.mjs';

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
  for (const [style, n] of [['dirt', 3], ['plain', 4], ['moss', 3], ['straw', 3], ['rail', 1], ['rune', 1]]) many(`tana/suolo_${style}`, n, v => tana.floor(style, v));
  for (const name of ['campfire', 'spit', 'hut', 'totem', 'minecart', 'brazier', 'torch', 'goldpile', 'crystals', 'wisps', 'cage', 'chest', 'lever']) add(`tana/${name}`, () => tana[name]());
  many('tana/bones', 2, tana.bones); many('tana/mushrooms', 4, tana.mushrooms); many('tana/stalagmite', 2, tana.stalagmite); many('tana/log', 2, tana.log); many('tana/column', 2, tana.column); add('tana/islet', () => tana.islet()); add('tana/fianco', () => tana.flank()); for (const [name, id] of [['cerchio', 'ⓒ'], ['portale', 'ⓔ']]) add(`tana/${name}`, () => prop(model(`tabella/PR55.${id}`), { seed: 5 }));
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

  const people = new Set(town.entities.filter(e => (e.k === 'npc' || e.k === 'dil48') && e.m?.$model).map(e => e.m.$model)); let seed = 1;
  for (const id of people) { const m = model(id), n = seed++; add(`personaggi/${id.split('/')[1].replace('@', '_').replace('.', '_')}`, () => m.kind === 'h' ? character(m, n) : prop(m, { seed: n, living: true }), FIGURE) }
  add('personaggi/eroe', () => hero(wearing(), { seed: 77 }), FIGURE);
  for (const type of ITEM_TYPES) for (let r = 0; r < 5; r++) add(`oggetti/${type}_${r}`, () => item(type, r));
  add('menu/corona', () => crown(data('tables/corona.json').CRGEM.map(g => ({ color: '#' + g.c.map(v => v.toString(16).padStart(2, '0')).join(''), broken: !!g.broken }))), FIGURE);
  return list;
}
