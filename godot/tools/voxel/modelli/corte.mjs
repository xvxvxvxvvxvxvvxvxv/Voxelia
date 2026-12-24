// La corte di Aldoria vista da vicino: Re Aldric e il ciambellano Orsino. Il corpo è quello dei dati; qui si rifanno i segni del rango
// (corona, ermellino, scettro, collare, bastone), che nell'originale sono quattro blocchi e a questa densità non si leggono.
import { Grid, MATERIAL as M, hash, ink, inkOf, tones } from '../griglia.mjs';
import { character } from '../blocchi.mjs';

const GOLD = tones('#e6ae3a', M.gold), FUR = tones('#f2ece0', M.cloth), TAIL = ink('#26211f', M.cloth), RUBY = tones('#c0263a', M.gem), SAPPHIRE = tones('#2a62c8', M.gem), VELVET = tones('#7a1a2a', M.cloth), EBONY = tones('#33241d', M.wood);

// Solo la magia fa luce: le gemme dei dati brillano, qui restano gemme.
const unlit = model => ({ ...model, blocks: model.blocks.map(b => b[7] > 1 ? [...b.slice(0, 7), 1, ...b.slice(8)] : b) });
// Una copia della parte con spazio intorno, da modificare.
const roomy = (grid, by = 8) => { const g = new Grid(grid.min.map(v => v - by), grid.max.map(v => v + by)); return g.stamp(grid) };
// Ermellino: bianco con le codine nere sfalsate.
const ermine = (x, y, z) => (((x + z + 60) % 4) + 4) % 4 === 0 && ((y + ((x + z + 60) >> 2)) & 1) === 0 ? TAIL : FUR(.94 + .1 * hash(x >> 1, y >> 1, z >> 1, 3));

export function king(model, seed) {
  const made = character(unlit(model), seed), hd = roomy(made.parts.hd), bd = roomy(made.parts.bd), wp = roomy(made.parts.wp);
  // La corona: un cerchio con otto punte, il velluto dentro, le pietre sul davanti.
  const y = 32; hd.box([-12, y, -12], [12, 60, 12], 0);
  const X = 6, Z0 = -5, Z1 = 5, rim = (x, z) => x === -X || x === X - 1 || z === Z0 || z === Z1 - 1, corner = (x, z) => (x === -X || x === X - 1) && (z === Z0 || z === Z1 - 1);
  hd.box([-X, y, Z0], [X, y + 3, Z1], (x, Y, z) => corner(x, z) ? 0 : rim(x, z) ? GOLD(Y === y + 1 ? .84 : 1.04) : VELVET(1)); hd.box([-X + 2, y + 3, Z0 + 2], [X - 2, y + 4, Z1 - 2], VELVET(1.16));
  for (const [x, z, tall] of [[-1, Z1 - 1, 1], [-5, Z1 - 1, 0], [3, Z1 - 1, 0], [-1, Z0, 1], [-5, Z0, 0], [3, Z0, 0]]) { hd.box([x, y + 3, z], [x + 2, y + 5 + tall, z + 1], GOLD(1.04)); if (tall) hd.box([x, y + 6, z], [x + 2, y + 7, z + 1], GOLD(1.16)) }
  for (const x of [-X, X - 1]) { hd.box([x, y + 3, -1], [x + 1, y + 6, 1], GOLD(1.04)); }
  hd.box([-1, y + 1, Z1], [1, y + 3, Z1 + 1], RUBY(1)); for (const x of [-4, 3]) hd.set(x, y + 1, Z1, SAPPHIRE(1)); hd.box([-1, y, Z1], [1, y + 1, Z1 + 1], GOLD(.9));
  // L'ermellino: il collo sulle spalle e l'orlo del mantello, con la coda che ci passa sotto.
  const cloth = v => v && [M.cloth, M.leather].includes(inkOf(v).material);
  bd.recolor((x, Y, z, v) => cloth(v) && z < -3 && Y < 7 ? ermine(x, Y, z) : cloth(v) && inkOf(v).hex > '#c0' && Y > 18 ? ermine(x, Y, z) : undefined);
  // Una fascia d'oro in vita e l'orlo della veste.
  bd.recolor((x, Y, z, v) => cloth(v) && z >= -3 && Y >= 9 && Y < 12 ? (Y === 11 ? GOLD(.96) : Y === 9 ? ermine(x, Y, z) : undefined) : undefined);
  // Lo scettro: il globo stretto da quattro denti d'oro, con la crocetta in cima.
  const shaft = []; wp.each((x, Y, z) => { if (Y < 22) shaft.push([x, z]) }); const x0 = Math.min(...shaft.map(p => p[0])), z0 = Math.min(...shaft.map(p => p[1]));
  wp.box([-40, 24, -40], [40, 60, 40], 0); wp.box([x0 - 1, 23, z0 - 1], [x0 + 2, 24, z0 + 2], GOLD(.9)); wp.box([x0 - 1, 24, z0 - 1], [x0 + 2, 28, z0 + 2], (x, Y, z) => (x === x0 - 1 || x === x0 + 1) && (z === z0 - 1 || z === z0 + 1) ? (Y < 26 ? GOLD(1.04) : 0) : RUBY(1 + .1 * hash(x, Y, z, 2)));
  wp.box([x0, 28, z0], [x0 + 1, 31, z0 + 1], GOLD(1.1)); wp.box([x0 - 1, 29, z0], [x0 + 2, 30, z0 + 1], GOLD(1.1));
  Object.assign(made.parts, { hd: hd.trimmed(), bd: bd.trimmed(), wp: wp.trimmed() }); made.height = made.parts.hd.max[1] * .05;
  return made;
}

export function chamberlain(model, seed) {
  // Il bastone di corte va nella sinistra: comincia dalla mano, così lo scheletro lo riconosce come cosa impugnata.
  // Nei dati la pergamena galleggia davanti alla manica: la si porta nel pugno.
  const scroll = model.groups.ar.slice(2), hand = model.blocks[model.groups.al[1]], staff = [hand[0] + .02, .075, 0, .045, .045, 27, '#33241d'], n = model.blocks.length;
  const made = character(unlit({ ...model, blocks: [...model.blocks.map((b, i) => scroll.includes(i) ? [b[0], b[1] - .03, b[2] - 2.5, ...b.slice(3)] : b), staff], groups: { ...model.groups, al: [...model.groups.al, n] } }), seed), bd = roomy(made.parts.bd), wl = roomy(made.parts.wl), hd = roomy(made.parts.hd);
  const lo = [Infinity, 0, Infinity]; wl.each((x, Y, z) => { lo[0] = Math.min(lo[0], x); lo[2] = Math.min(lo[2], z) }); const [x0, , z0] = lo;
  wl.recolor((x, Y) => Y < 2 || Y === 24 ? GOLD(.96) : EBONY(.9 + .2 * hash(0, Y >> 3, 0, 4))); wl.box([x0 - 1, 26, z0 - 1], [x0 + 3, 30, z0 + 3], (x, Y, z) => (x === x0 - 1 || x === x0 + 2) && (z === z0 - 1 || z === z0 + 2) ? 0 : GOLD(Y === 29 ? 1.12 : .98)); wl.box([x0, 30, z0], [x0 + 2, 31, z0 + 2], GOLD(1.16));
  // Il collare della carica: maglie d'oro dalle spalle al petto, con il medaglione. Si posa sulla stoffa, un voxel più in fuori.
  const front = (x, Y) => { for (let z = 12; z > -2; z--) if (made.parts.bd.get(x, Y, z)) return z + 1; return null };
  for (let x = -5; x < 5; x++) { const Y = 13 + Math.round(((x + .5) / 5) ** 2 * 5), z = front(x, Y); if (z !== null) bd.set(x, Y, z, GOLD((x & 1) ? .84 : 1.08)) }
  for (const [x, Y, c] of [[-1, 12, GOLD(1.1)], [0, 12, GOLD(1.1)], [-1, 11, RUBY(1)], [0, 11, RUBY(1)], [-1, 10, GOLD(.9)], [0, 10, GOLD(.9)]]) { const z = front(x, Y); if (z !== null) bd.set(x, Y, z, c) }
  // L'orlo della giubba e la schiena: un filo d'oro in basso.
  bd.recolor((x, Y, z, v, was) => inkOf(v).material === M.cloth && !was.get(x, Y - 1, z) && Y < 12 ? GOLD(.9) : undefined);
  // Le basette: grigie ma non d'acciaio.
  const grey = tones('#a9a49c', M.hair); hd.recolor((x, Y, z, v) => inkOf(v).material === M.metal ? grey(.86 + .2 * hash(x, Y >> 1, z >> 1, 6)) : undefined);
  Object.assign(made.parts, { bd: bd.trimmed(), wl: wl.trimmed(), hd: hd.trimmed() });
  return made;
}

// La guardia di ronda: la torcia nella sinistra, tenuta alta. Il manico comincia dalla mano, come il bastone del ciambellano.
export function watchman(model, seed) {
  const hand = model.blocks[model.groups.al[1]], stick = [hand[0] + .02, .075, hand[2] - 1, .05, .05, 11, '#5a3d26'], n = model.blocks.length;
  const made = character({ ...model, blocks: [...model.blocks, stick], groups: { ...model.groups, al: [...model.groups.al, n] } }, seed), wl = roomy(made.parts.wl, 6);
  let top = -Infinity, x0 = 0, z0 = 0, count = 0; wl.each((x, y) => { top = Math.max(top, y) }); wl.each((x, y, z) => { if (y === top) { x0 += x; z0 += z; count++ } }); x0 = x0 / count + .5; z0 = z0 / count + .5;
  wl.cylinder(x0, z0, top - 2, top + 1, 1.8, (x, y, z) => tones('#2b1c14', M.wood)(1 + .3 * hash(x, y, z, 1)));
  for (let y = 0; y < 6; y++) wl.cylinder(x0, z0, top + 1 + y, top + 2 + y, [1.7, 1.9, 1.7, 1.3, .9, .6][y], ink(['#c8371a', '#f2641a', '#ff9c2a', '#ffb93a', '#ffd76a', '#ffe9a0'][y], M.fire, .45));
  made.parts.wl = wl.trimmed();
  made.lights = [{ at: [x0, top + 5, z0], radius: 5, color: '#ffaa50', energy: 1.4 }];
  return made;
}
