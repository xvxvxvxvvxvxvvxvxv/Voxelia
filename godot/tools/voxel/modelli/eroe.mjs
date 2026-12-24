/* L'eroe, a strati: corpo, capelli, barba, elmo, mantello e zaino sono pezzi staccati che non hanno mai un voxel in comune, così
   si combinano senza attraversarsi. I colori scelti dal giocatore e le rarità sono tinte (DYE): non cambiano il modello.

   Il posto di ogni strato, in voxel (il davanti è +z, il lato dell'arma +x):
     testa    x −5…5, y 22…32, z −4…4 · capelli ed elmi un voxel più in fuori · sotto y 22 non scende niente che giri con la testa,
              tranne barba lunga e mento finto (x −4…4, y 18…22, z 5)
     busto    x −7…7, y 9…21, z −5…5 · rilievi solo a z 5, x −4…4, sotto y 18 · colletti a y 21 dentro x −4…4, z −4…4
     schiena  z −6 mantello, bretelle e imbottitura dello zaino · da z −7 in poi lo zaino
     braccia  x 7…11, y 10…20 · gambe x 1…6, y 0…9 · falde (vesti lunghe) appese a y 9, a filo del busto */
import { DYE, Grid, MATERIAL as M, dyed, hash, ink, tones } from '../griglia.mjs';

export const SKIN = dyed(DYE.skin, M.skin), HAIR = dyed(DYE.hair, M.hair), TUNIC = dyed(DYE.tunic, M.cloth), TROUSERS = dyed(DYE.trousers, M.cloth), CAPE = dyed(DYE.cape, M.cloth);
export const LEATHER = tones('#5f4029', M.leather), DARK = tones('#3a2a20', M.leather), GOLD = tones('#d9a441', M.gold);
const IRIS = dyed(DYE.eyes, M.gem), BLUSH = dyed(DYE.skin, M.skin, 0, [1.08, .86, .82]), LIPS = dyed(DYE.skin, M.skin, 0, [.80, .56, .52]);

export const canvas = () => new Grid([-20, -2, -20], [20, 48, 20]);
// Una fetta con gli angoli tagliati: `cut` 1 toglie lo spigolo, 2 ne toglie tre voxel, e così via.
export function slab(g, y0, y1, hx, z0, z1, cut, fill) {
  return g.box([-hx, y0, z0], [hx, y1, z1], (x, y, z, old) => Math.min(x + hx, hx - 1 - x) + Math.min(z - z0, z1 - 1 - z) < cut ? undefined : typeof fill === 'function' ? fill(x, y, z, old) : fill);
}
// Stoffa a pieghe verticali e ciocche di capelli: sfumature lunghe, così le facce si uniscono.
export const folds = (T, seed = 1) => (x, y, z) => T([.94, 1, 1, 1.06][Math.floor(4 * hash(x >> 1, y >> 3, z >> 1, seed))]);
const strands = (x, y, z) => HAIR([.82, .94, 1.04, 1.12][Math.floor(4 * hash(x + (z >> 1), y >> 3, z >> 2, 7))]);
export const minus = (g, ...others) => { for (const o of others) o.each((x, y, z) => g.set(x, y, z, 0)); return g };
const both = fn => { for (const s of [-1, 1]) fn(s, (x0, x1) => s > 0 ? [x0, x1] : [-x1, -x0]) };

export const PIVOTS = { hd: [0, 22, 0], bd: [0, 9, 0], al: [-9, 18, 0], ar: [9, 18, 0], ll: [-3.5, 9, 0], lr: [3.5, 9, 0], wp: [9, 11.5, 0], wl: [-9, 12.5, 0] };

/* ---- testa ---- */
export function head(shut = false) {
  const g = canvas(), skin = SKIN(1);
  slab(g, 23, 31, 5, -4, 4, 1, skin); slab(g, 31, 32, 5, -4, 4, 2, skin); slab(g, 22, 23, 5, -4, 4, 2, SKIN(.94)); slab(g, 19, 22, 3, -3, 3, 2, SKIN(.82)); // il collo entra nel busto: quando la testa si piega non resta un vuoto
  both((s, at) => {
    const [a, b] = at(1, 3), [e, f] = at(3, 5);
    if (shut) g.box([a, 25, 3], [b, 26, 4], SKIN(.6));
    else { g.box([a, 25, 3], [b, 28, 4], (x, y) => IRIS(y === 27 ? .72 : y === 26 ? 1 : 1.3)); g.set(a, 27, 3, ink('#f2f5f7', M.gem)) }
    g.box([a, 29, 3], [b, 30, 4], HAIR(.84)); g.box([e, 24, 3], [f - (s > 0 ? 1 : 0), 25, 4], (x, y, z, old) => old ? BLUSH(1) : 0);
  });
  g.box([-1, 23, 3], [1, 24, 4], LIPS(1)); return g;
}
export const ears = () => { const g = canvas(); both((s, at) => { const [a, b] = at(5, 6); g.box([a, 25, -1], [b, 28, 1], (x, y, z) => y === 26 && z === 0 ? SKIN(.78) : SKIN(.96)) }); return g };
export const nose = () => canvas().box([-1, 24, 4], [1, 26, 5], (x, y) => SKIN(y === 24 ? .88 : 1.06));

/* ---- capelli: 1 corti, 2 lunghi, 3 coda, 4 cresta, 5 ricci ---- */
export const HAIRCUTS = 6;
function haircut(style) {
  const g = canvas(), S = strands;
  const cap = (low, front = 0) => { // calotta: scende fino a `low` dietro e sui lati, lascia libero il viso
    slab(g, 30, 33, 6, -5, 5, 2, S); slab(g, 33, 34, 5, -4, 4, 2, S);
    slab(g, low, 30, 6, -5, 5, 2, (x, y, z) => z < front - ((30 - y) >> 2) ? S(x, y, z) : undefined);
  };
  if (style === 1) {
    cap(26, 1); g.box([-5, 29, 4], [5, 30, 5], (x, y, z) => [-5, -4, -2, 3, 4].includes(x) ? S(x, y, z) : undefined); // frangia spettinata
    g.box([-3, 34, -2], [2, 35, 2], (x, y, z) => hash(x, 1, z, 4) > .45 ? S(x, y, z) : undefined);
  } else if (style === 2) {
    cap(24, 2); slab(g, 22, 31, 7, -7, 3, 3, (x, y, z) => z < -4 || Math.abs(x + .5) > 6 && (y < 29 && z < 1 || z < -2) ? S(x, y, z) : undefined);
    both((s, at) => { const [a, b] = at(5, 6); g.box([a, 22, 1], [b, 30, 4], S); const [c, d] = at(4, 6); g.box([c, 27, 4], [d, 31, 5], S) });
    g.box([-1, 30, 4], [4, 31, 5], S); g.box([1, 29, 4], [4, 30, 5], S);
  } else if (style === 3) {
    cap(26, 0); g.box([-5, 30, 4], [5, 31, 5], S); g.box([-2, 28, -7], [2, 32, -5], S); g.box([-2, 29, -8], [2, 31, -7], tones('#a83a3a', M.cloth)(1));
    g.box([-2, 26, -10], [2, 31, -8], S); g.box([-1, 25, -9], [1, 26, -8], S); g.box([-2, 31, -9], [2, 32, -8], S);
  } else if (style === 4) {
    for (let z = -5; z < 5; z++) { const top = 37 - Math.round(((z - .5) / 3.6) ** 2 * .7) - (hash(z, 0, 0, 5) > .6 ? 1 : 0); g.box([-1, 32, z], [1, top, z + 1], (x, y, w) => HAIR(y > top - 2 ? 1.16 : hash(z >> 1, y >> 1, 0, 2) > .5 ? 1 : .88)) }
    g.box([-1, 26, -5], [1, 32, -4], S); g.box([-1, 30, 4], [1, 32, 5], S);
    // Ai lati i capelli rasati: un velo sulla pelle, che ha già preso il posto dello strato.
    slab(g, 28, 32, 6, -5, 5, 2, (x, y, z, old) => old || z < 1 ? old || HAIR(.62) : undefined);
  } else if (style === 5) {
    const curl = (x, y, z) => HAIR([.8, .94, 1.06, 1.18][Math.floor(4 * hash(x >> 1, y >> 1, z >> 1, 9))]);
    slab(g, 30, 35, 7, -6, 5, 3, (x, y, z) => (y === 34 || Math.abs(x + .5) > 6 || z < -5) && hash(x >> 1, y >> 1, z >> 1, 3) < .4 ? undefined : curl(x, y, z));
    slab(g, 23, 30, 7, -6, 2, 3, (x, y, z) => (Math.abs(x + .5) > 6 || z < -5) && hash(x >> 1, y >> 1, z >> 1, 3) < .4 ? undefined : curl(x, y, z));
    g.box([-5, 29, 4], [5, 31, 5], (x, y, z) => y === 30 || hash(x >> 1, 0, 0, 8) > .5 ? curl(x, y, z) : undefined);
  }
  return minus(g, head(), ears());
}
// La barba lunga scende sul petto: è un pezzo a parte perché quando la testa si gira resta appoggiata lì, invece di entrarci.
export const longBeard = () => { const g = canvas(), S = folds(HAIR, 12); g.box([-4, 20, 5], [4, 23, 6], S); g.box([-3, 19, 5], [3, 20, 6], S); return g.box([-1, 18, 5], [1, 19, 6], S) };
// Sotto un cappello restano solo i capelli più bassi della tesa; una corona si prende il giro della fronte e lascia uscire il resto.
export const HAIR_UNDER = { libero: () => true, cappello: (x, y) => y < 30, corona: (x, y, z) => y < 30 || y > 32 && x >= -5 && x < 5 && z >= -4 && z < 4 };
export const hair = (style, under) => haircut(style).recolor((x, y, z, v) => HAIR_UNDER[under](x, y, z) ? v : 0);

/* ---- barba: 1 corta, 2 lunga, 3 baffi ---- */
export function beard(style) {
  const g = canvas(), S = (x, y, z) => HAIR([.88, 1, 1.08][Math.floor(3 * hash(x, y >> 1, z, 12))]);
  if (style === 1) { g.box([-4, 22, 4], [4, 24, 5], S); both((s, at) => { const [a, b] = at(2, 4); g.box([a, 24, 4], [b, 25, 5], S) }); g.box([-1, 23, 4], [1, 24, 5], 0) }
  if (style === 2) { g.box([-4, 22, 4], [4, 25, 5], S); g.box([-1, 23, 4], [1, 24, 5], 0) }
  if (style === 3) { g.box([-3, 23, 4], [3, 24, 5], S); both((s, at) => { const [a, b] = at(3, 4); g.box([a, 22, 4], [b, 24, 5], S) }) }
  return minus(g, nose());
}

/* ---- mantello: collo e schiena fermi, la coda appesa sotto lo zaino ---- */
const PAD = [[-4, 12, -6], [4, 19, -5]];
const straps = (g, fill) => both((s, at) => { const [a, b] = at(4, 6); g.box([a, 21, -6], [b, 22, 5], fill); g.box([a, 12, 5], [b, 22, 6], fill); g.box([a, 17, -6], [b, 21, -5], fill) });
export function cape() {
  const F = folds(CAPE, 21), top = canvas(), tail = canvas(), busy = canvas().box(...PAD, 1); straps(busy, 1);
  top.box([-7, 11, -6], [7, 22, -5], F); slab(top, 21, 22, 7, -6, 3, 1, (x, y, z) => x >= -4 && x < 4 && z >= -4 ? undefined : CAPE(1.08));
  both((s, at) => { const [a, b] = at(4, 7); top.box([a, 21, 2], [b, 22, 3], GOLD(1)) });
  minus(top, busy);
  tail.box([-7, 8, -6], [7, 11, -5], F); tail.box([-8, 3, -6], [8, 8, -5], (x, y, z) => y === 3 ? CAPE(.82) : F(x, y, z)); for (const x of [-8, -3, 2, 7]) tail.set(x, 3, -6, 0);
  return { top, tail };
}

/* ---- zaino: un livello per ogni zaino che si compra ---- */
const BAGS = [['#8a6a42', '#5a3a22', 5, 19], ['#6a4a2a', '#4a8a3a', 5, 20], ['#4a3a2a', '#3a6aa8', 6, 21], ['#5a2a6a', '#d4af37', 6, 22]];
export function bag(level) {
  const [main, trim, hx, top] = BAGS[level], g = canvas(), B = tones(main, M.leather), T = level === 3 ? tones(trim, M.gold) : tones(trim, M.cloth), roll = tones('#c8b890', M.cloth);
  straps(g, (x, y, z) => T(z === 5 && y === 15 ? 1.3 : .9)); g.box(...PAD, B(.7));
  slab(g, 11, top, hx, -11, -6, 1, (x, y, z) => B(y === 11 ? .8 : 1)); g.box([-hx, top - 1, -11], [hx, top, -6], (x, y, z, old) => old ? B(1.12) : 0);
  g.box([-hx + 1, top - 5, -12], [hx - 1, top, -11], (x, y) => T(y === top - 5 ? .8 : 1)); g.box([-1, top - 6, -12], [1, top - 4, -11], GOLD(1)); // patta e fibbia
  g.box([-3, 11, -12], [3, 14, -11], (x, y) => B(y === 13 ? 1.2 : .92)); // tasca
  if (level > 0) { slab(g, top, top + 3, hx + 1, -12, -9, 0, (x, y, z) => roll((y === top + 1) !== (z === -11) ? 1 : .9)); for (const x of [-4, 3]) g.box([x, top, -12], [x + 1, top + 3, -9], T(.8)) }
  if (level > 1) g.box([hx, 12, -10], [hx + 2, 17, -8], (x, y) => y === 12 || y === 16 ? tones('#8a6a30', M.metal)(1) : ink('#ffe08a', M.gem, .3)); // lanterna
  if (level > 2) both((s, at) => { const [a, b] = at(hx - 1, hx); g.box([a, 11, -12], [b, top, -11], GOLD(1)) });
  return g;
}

/* ---- busto, braccia, gambe: i mattoni con cui si fanno la tunica e le corazze ---- */
export const torso = (fill, cut = 1) => slab(canvas(), 9, 21, 7, -5, 5, cut, fill);
// Le fasce di un arto: [da y, a y, colore, quanto sporge]. In dentro non sporge mai, lì c'è il busto o l'altra gamba.
function limb(bands, x0, x1, z0, z1, side) {
  const g = canvas();
  for (const [y0, y1, fill, out = 0, inset = 0] of bands) g.box([side > 0 ? x0 : -x1 - out, y0, z0 - out], [side > 0 ? x1 + out : -x0, y1, z1 + out], (x, y, z, old) => {
    const far = side > 0 ? x1 + out - 1 - x : x + x1 + out, edge = Math.min(z - z0 + out, z1 + out - 1 - z);
    return inset && far + edge < inset ? undefined : typeof fill === 'function' ? fill(x, y, z, old) : fill;
  });
  return g;
}
export const arm = (side, bands) => limb(bands, 7, 11, -2, 2, side);
export const leg = (side, bands) => limb(bands, 1, 6, -3, 3, side);
// Il pugno: le dita sono righe più scure sul davanti.
export const fist = (T = SKIN) => [10, 13, (x, y, z) => T(z === 1 && (x & 1) ? .88 : y === 10 ? .92 : 1), 0, 1];
export function boot(T = LEATHER, cuff = 1.18) {
  return [[0, 1, T(.62)], [1, 3, T(.92)], [3, 4, T(cuff)]];
}
export function toes(g, side, T = LEATHER) { const [a, b] = side > 0 ? [1, 6] : [-6, -1]; g.box([a, 0, 3], [b, 1, 5], T(.62)); g.box([a, 1, 3], [b, 2, 5], T(1)); for (const x of [a, b - 1]) g.box([x, 0, 4], [x + 1, 2, 5], 0); return g }

export function tunic() {
  const F = folds(TUNIC, 31), bd = torso((x, y, z) => y === 11 || y === 12 ? LEATHER(y === 12 ? 1.1 : .92) : y === 9 ? TUNIC(.82) : F(x, y, z));
  bd.box([-1, 18, 4], [1, 21, 5], SKIN(.94)); bd.box([-2, 17, 4], [2, 21, 5], (x, y, z, old) => (x === -2 || x === 1) || y === 17 ? TUNIC(1.24) : old); // scollo
  bd.box([-2, 11, 5], [2, 13, 6], (x) => x === -2 || x === 1 ? GOLD(1.06) : GOLD(.8)); slab(bd, 21, 22, 4, -4, 4, 1, (x, y, z) => x >= -3 && x < 3 && z >= -3 ? undefined : TUNIC(1.18));
  const parts = { bd };
  for (const [n, s] of [['al', -1], ['ar', 1]]) parts[n] = arm(s, [fist(), [13, 14, LEATHER(.9)], [14, 16, SKIN(1)], [16, 17, TUNIC(.8), 0], [17, 19, F], [19, 20, F, 0, 1]]);
  for (const [n, s] of [['ll', -1], ['lr', 1]]) parts[n] = toes(leg(s, [...boot(), [4, 9, folds(TROUSERS, 33)]]), s);
  return parts;
}

export function body() {
  return { parts: trim({ hd: head(), ...tunic() }), pivots: PIVOTS, height: 1.6 };
}
// Le parti del viso che si accendono e si spengono: occhi chiusi, e orecchie e naso che un elmo può coprire.
export const face = () => ({ parts: trim({ chiusi: head(true), orecchie: ears(), naso: nose() }), pivots: { chiusi: PIVOTS.hd, orecchie: PIVOTS.hd, naso: PIVOTS.hd }, height: 1.6 });
export const trim = parts => Object.fromEntries(Object.entries(parts).map(([k, g]) => [k, g.trimmed()]));
