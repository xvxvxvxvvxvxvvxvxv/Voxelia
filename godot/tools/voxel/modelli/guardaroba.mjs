/* Elmi e corazze addosso. Stanno negli strati descritti in eroe.mjs: un elmo non tocca mai la testa, una corazza rifà busto, braccia e
   gambe tutti interi (così sotto non resta niente di nascosto). La rarità è la tinta RARE; i pezzi delle fazioni hanno i loro colori
   e della rarità portano una gemma. Le vesti lunghe hanno due falde (fronte, retro) appese alla cintura, che si scostano dalle gambe. */
import { MATERIAL as M, Grid, hash, ink, tones } from '../griglia.mjs';
import { DARK, GOLD, LEATHER, PIVOTS, SKIN, TROUSERS, TUNIC, arm, boot, canvas, ears, fist, folds, head, leg, minus, nose, slab, toes, torso, trim } from './eroe.mjs';
import { BONE, IRON, RARE, RARE_CLOTH, RARE_GEM, STEEL } from './armi.mjs';

const cloth = c => tones(c, M.cloth), BLUE = cloth('#2a5aa8'), WINE = cloth('#7a2a3a'), OCHRE = cloth('#c89a2a'), VIOLET = cloth('#5a2a7a'), LILAC = cloth('#c88aff'), CREAM = cloth('#f4ecd0'), WHITE = cloth('#ecf0f1');
const LINEN = cloth('#d8c8a0'), GREEN = cloth('#4a7a3a'), NAVY = cloth('#1f4468'), BLACK = cloth('#24242e'), RED = cloth('#c0302a'), STRAW = tones('#d8b860', M.hair), NIGHT = tones('#2b1c36', M.metal), DUSK = tones('#4a2560', M.metal), TIN = tones('#8a909a', M.metal);
const both = fn => { for (const s of [-1, 1]) fn(s, (x0, x1) => s > 0 ? [x0, x1] : [-x1, -x0]) };
const gem = (g, x, y, z, f = 1.1) => { g.set(x, y, z, RARE_GEM(f)); g.set(x - 1, y, z, RARE_GEM(f * .8)) };

/* ---- elmi ---- */
// Il guscio aperto davanti: calotta, guance, nuca. `open` è metà larghezza del viso scoperto.
function shell(T, { low = 23, top = 34, open = 4, brow = 30 } = {}) {
  const g = canvas(); slab(g, low, top - 1, 6, -5, 5, 2, (x, y, z) => z === 4 && y < brow && x >= -open && x < open ? undefined : T(y === low ? .84 : 1)); slab(g, top - 1, top, 5, -4, 4, 2, T(1.06)); return g;
}
function brim(g, y, hx, z0, z1, cut, T) { return slab(g, y, y + 1, hx, z0, z1, cut, (x, Y, z) => T(Math.min(x + hx, hx - 1 - x, z - z0, z1 - 1 - z) < 1 ? 1.1 : .94)) }

const HELM = {
  helm() {
    const g = shell(RARE); slab(g, 29, 30, 6, -5, 5, 2, (x, y, z, old) => old && z < 4 ? GOLD(1) : old); g.box([-5, 30, 4], [5, 31, 5], GOLD(1.05)); g.box([-1, 26, 4], [1, 30, 5], RARE(1.12)); gem(g, 0, 31, 5);
    both((s, at) => { const [a, b] = at(5, 6); g.box([a, 23, 2], [b, 25, 4], 0); g.set(a, 27, -1, GOLD(1.1)); g.set(a, 25, -3, GOLD(.9)) });
    g.box([-1, 34, -5], [1, 35, 4], GOLD(1)); for (let z = -7; z < 4; z++) { const h = z > 2 ? 1 : z > 0 ? 2 : 3, y = z < -5 ? 32 : 35; g.box([-1, y, z], [1, y + h, z + 1], cloth('#b23a3a')(z & 1 ? .9 : 1.06)) } return g;
  },
  crn() {
    const g = canvas(); slab(g, 30, 33, 6, -5, 5, 1, (x, y) => GOLD(y === 31 ? .84 : 1.08)); g.box([-5, 30, -4], [5, 33, 4], 0);
    for (const [x, z, h] of [[-1, 4, 4], [-5, 4, 2], [4, 4, 2], [-3, 4, 1], [2, 4, 1], [-6, 0, 3], [5, 0, 3], [-6, -3, 1], [5, -3, 1], [-6, 2, 1], [5, 2, 1], [-5, -5, 2], [4, -5, 2], [-1, -5, 3]]) g.box([x, 33, z], [x + (x === -1 ? 2 : 1), 33 + h, z + 1], (X, y) => y === 32 + h && h > 1 ? (h > 2 ? RARE_GEM(1.15) : ink('#f4f1ea', M.gem)) : GOLD(1));
    g.box([-1, 31, 4], [1, 32, 5], RARE_GEM(1.1)); for (const x of [-4, 3]) g.set(x, 31, 4, RARE_GEM(1)); for (const x of [-6, 5]) g.box([x, 31, -1], [x + 1, 32, 1], RARE_GEM(1)); return g;
  },
  hood() {
    const F = folds(RARE_CLOTH, 41), g = canvas(), inside = f => RARE_CLOTH(f * .56); slab(g, 22, 34, 6, -5, 5, 2, (x, y, z) => z === 4 && y < 31 && x >= -4 && x < 4 ? undefined : F(x, y, z)); slab(g, 22, 24, 7, -6, 4, 2, F); slab(g, 34, 35, 4, -5, 2, 2, F); g.box([-2, 33, -7], [2, 35, -4], F); g.box([-1, 32, -8], [1, 34, -7], F);
    // Il bordo sporge e fa ombra sulla fronte.
    g.box([-5, 22, 4], [-4, 31, 6], RARE_CLOTH(1.24)); g.box([4, 22, 4], [5, 31, 6], RARE_CLOTH(1.24)); g.box([-4, 31, 4], [4, 32, 6], RARE_CLOTH(1.24)); g.box([-4, 30, 4], [4, 31, 5], inside(1)); for (const x of [-5, 4]) g.box([x, 22, 5], [x + 1, 24, 6], GOLD(1)); return g;
  },
  mask() {
    const g = canvas(), stripe = (x, y, z) => (y & 1) ? RARE_CLOTH(1) : GOLD(.95); slab(g, 31, 34, 6, -5, 5, 2, (x, y, z) => (Math.floor((z + 10) / 2) & 1) ? RARE_CLOTH(1.06) : GOLD(1)); slab(g, 22, 31, 6, -5, 4, 1, stripe); slab(g, 22, 28, 7, -4, 3, 1, (x, y, z) => Math.abs(x + .5) > 6 ? stripe(x, y, z) : undefined);
    g.box([-5, 22, 4], [5, 31, 5], (x, y) => GOLD(y < 24 ? .94 : 1.05)); g.box([-5, 30, 4], [5, 31, 6], GOLD(1.16));
    both((s, at) => { const [a, b] = at(1, 4); g.box([a, 26, 4], [b, 28, 5], ink('#1d1d24', M.gem)); g.box([a, 28, 4], [b, 29, 5], ink('#234a7a', M.paint)); const [c, d] = at(4, 5); g.set(c, 26, 4, ink('#234a7a', M.paint)); const [e] = at(1, 2); g.set(e, 27, 4, ink('#ffffff', M.gem)); void d });
    g.box([-1, 24, 5], [1, 27, 6], GOLD(1.12)); g.box([-1, 23, 4], [1, 24, 5], GOLD(.66)); g.box([-1, 21, 5], [1, 23, 6], (x, y) => y & 1 ? RARE_CLOTH(.9) : GOLD(1)); g.box([-1, 31, 5], [1, 34, 6], GOLD(1.1)); g.box([-1, 34, 4], [1, 35, 6], RARE_GEM(1.1)); return g;
  },
  hgua() {
    const g = shell(STEEL); brim(g, 30, 8, -7, 7, 3, STEEL); slab(g, 31, 32, 6, -5, 5, 2, GOLD(1)); g.box([-1, 34, -5], [1, 36, 4], (x, y, z) => y === 35 && (z < -4 || z > 2) ? 0 : BLUE(y === 35 ? 1.1 : .94)); g.box([-1, 32, 4], [1, 34, 5], STEEL(1.16)); gem(g, 0, 32, 5);
    both((s, at) => { const [a, b] = at(5, 6); g.box([a, 23, 2], [b, 25, 4], 0); g.set(a, 26, -1, GOLD(1)) }); return g;
  },
  hgil() {
    const g = canvas(); brim(g, 30, 9, -8, 8, 4, WINE); slab(g, 31, 34, 6, -5, 5, 2, (x, y) => y === 31 ? GOLD(1) : WINE(1)); slab(g, 34, 35, 5, -4, 4, 2, WINE(1.06)); both((s, at) => { if (s < 0) { const [a, b] = at(8, 9); g.box([a, 31, -4], [b, 33, 4], WINE(1.08)) } });
    // Una penna bianca lunga, piegata all'indietro.
    for (let k = 0; k < 9; k++) { const y = 32 + Math.round(5 * Math.sin(k / 8 * 2.1)), z = 2 - k; g.box([6, y - 1, z], [7, y + 1, z + 1], WHITE(k & 1 ? .94 : 1.04)); if (k > 1) g.set(7, y, z, WHITE(.86)) }
    g.box([4, 31, 5], [6, 33, 6], GOLD(1)); gem(g, 1, 32, 5); return g;
  },
  hcol() {
    const g = canvas(), F = folds(VIOLET, 45); brim(g, 30, 9, -8, 8, 4, VIOLET); slab(g, 31, 34, 6, -5, 5, 2, (x, y, z) => y === 31 ? LILAC(1) : F(x, y, z));
    [[34, 36, 5, 0, -4, 4], [36, 38, 4, 0, -4, 3], [38, 40, 3, 1, -4, 2], [40, 42, 2, 2, -5, 0], [42, 43, 1, 3, -6, -3]].forEach(([a, b, hx, off, z0, z1]) => { const part = canvas(); slab(part, a, b, hx, z0, z1, hx > 2 ? 1 : 0, F); g.stamp(part, off, 0, 0) });
    for (const [x, y] of [[-3, 33], [3, 35]]) { g.set(x, y, y === 33 ? 4 : 3, OCHRE(1.2)) } gem(g, 0, 32, 5); g.set(4, 42, -7, GOLD(1.2)); return g;
  },
  htem() {
    const g = canvas(); slab(g, 22, 33, 6, -5, 6, 2, (x, y, z) => STEEL(y === 22 || y === 32 ? 1.2 : 1.06)); slab(g, 33, 34, 5, -4, 5, 2, STEEL(1.24)); slab(g, 22, 23, 6, -5, 6, 2, (x, y, z, old) => GOLD(1));
    g.box([-4, 27, 5], [4, 28, 6], ink('#1d1d24', M.earth)); g.box([-1, 23, 6], [1, 33, 7], (x, y) => y === 27 ? undefined : GOLD(1.05)); g.box([-3, 29, 6], [3, 30, 7], GOLD(1.05)); g.box([-1, 29, 6], [1, 30, 7], RARE_GEM(1.1));
    both((s, at) => { for (const [x, y] of [[2, 24], [4, 24], [3, 25]]) { const [a] = at(x, x + 1); g.set(a, y, 5, STEEL(.42)) } const [c, d] = at(6, 7); g.box([c, 26, -1], [d, 29, 2], GOLD(.94)) }); return g;
  },
  hcam() {
    const g = canvas(), S = (x, y, z) => STRAW([.84, 1, 1.1][Math.floor(3 * hash(x >> 1, y, z >> 1, 6))]); slab(g, 30, 31, 9, -8, 8, 5, S); slab(g, 31, 34, 6, -5, 5, 2, (x, y, z) => y === 31 ? GREEN(1) : S(x, y, z)); slab(g, 34, 35, 4, -3, 3, 1, S);
    for (const [x, z] of [[-9, 1], [8, -2], [2, 7], [-3, -8]]) g.set(x, 30, z, 0); for (const [x, y, z] of [[4, 32, 5], [5, 31, 5]]) g.set(x, y, z, GREEN(1.2)); g.set(3, 31, 5, RED(1.1)); gem(g, 0, 31, 5); return g;
  },
  hpor() {
    const g = canvas(); slab(g, 30, 34, 6, -5, 5, 2, (x, y) => NAVY(y === 33 ? 1.1 : .96));
    // La tesa a tre punte: una davanti, due dietro, con i lati rialzati.
    for (let z = -8; z < 10; z++) { const w = z > 4 ? 10 - z : z < -5 ? 9 : 9 - Math.round((z + 5) * .22); g.box([-w, 30, z], [w, 31, z + 1], (x, y, Z, old) => old || NAVY(.94)); if (z > -8 && z < 8) for (const x of [-w, w - 1]) { const up = z < 3 ? 3 : 2; g.box([x, 31, z], [x + 1, 31 + up, z + 1], (X, y) => y === 30 + up ? GOLD(1) : NAVY(1.06)) } }
    g.box([-9, 31, -8], [9, 34, -7], (x, y) => Math.abs(x + .5) < 3 && y > 31 ? undefined : y === 33 || (Math.abs(x + .5) < 3 && y === 31) ? GOLD(1) : NAVY(1.06)); g.box([-1, 31, 8], [1, 33, 9], GOLD(1.1)); g.box([-2, 31, 5], [2, 33, 6], WHITE(1)); gem(g, 0, 33, 5); return g;
  },
  hocc() {
    const F = folds(BLACK, 47), g = canvas(); slab(g, 22, 34, 6, -5, 5, 2, (x, y, z) => z === 4 && y < 30 && x >= -4 && x < 4 ? undefined : F(x, y, z)); slab(g, 22, 24, 7, -6, 4, 2, F); slab(g, 34, 36, 4, -5, 1, 2, F); g.box([-1, 34, -7], [1, 37, -4], F);
    g.box([-5, 22, 4], [-4, 30, 6], RED(1)); g.box([4, 22, 4], [5, 30, 6], RED(1)); g.box([-4, 30, 4], [4, 33, 6], BLACK(1.1)); g.box([-5, 30, 4], [5, 31, 6], RED(1));
    g.box([-3, 31, 6], [3, 33, 7], (x, y) => (x === -3 || x === 2) && y === 32 ? 0 : BONE(1)); g.box([-1, 31, 6], [1, 33, 7], RARE_GEM(1.1)); return g;
  },
  hleg() {
    const g = shell(NIGHT); g.box([-5, 30, 4], [5, 31, 5], GOLD(1)); g.box([-5, 30, 5], [5, 31, 6], GOLD(1.08)); g.box([-1, 26, 4], [1, 30, 5], NIGHT(1.3)); slab(g, 29, 30, 6, -5, 4, 2, (x, y, z, old) => old ? GOLD(.96) : undefined); g.box([-1, 34, -4], [1, 36, 3], NIGHT(1.3)); gem(g, 0, 31, 5);
    both((s, at) => [[6, 8, 30, 32, -2, 1], [8, 10, 30, 32, -2, 1], [9, 11, 32, 34, -1, 1], [9, 11, 34, 36, -1, 1], [8, 10, 36, 38, 0, 1]].forEach(([x0, x1, y0, y1, z0, z1], k) => { const [a, b] = at(x0, x1); g.box([a, y0, z0], [b, y1, z1], GOLD(k > 2 ? 1.16 : k ? 1 : .86)) })); return g;
  },
  // Il cappellino di Natale: non è un elmo, si sceglie nell'aspetto.
  natale() {
    const g = canvas(), F = folds(RED, 49); slab(g, 30, 32, 7, -6, 6, 2, (x, y, z) => WHITE(hash(x >> 1, y, z >> 1, 2) > .5 ? 1.02 : .92)); slab(g, 32, 35, 5, -4, 4, 1, F);
    [[35, 37, 4, 0, -4, 3], [37, 39, 3, 1, -4, 2], [39, 41, 2, 3, -4, 0]].forEach(([a, b, hx, off, z0, z1]) => { const part = canvas(); slab(part, a, b, hx, z0, z1, hx > 2 ? 1 : 0, F); g.stamp(part, off, 0, 0) });
    g.box([5, 37, -3], [7, 40, -1], F); g.box([5, 34, -4], [8, 37, 0], WHITE(1.04)); return g;
  },
};
export const HELMETS = Object.keys(HELM).filter(k => k !== 'natale'), HATS = ['crn', 'hgil', 'hcol', 'hcam', 'hpor', 'natale'], FACE = ['mask', 'htem'];
export const helmetGrid = type => { const g = minus(HELM[type](), head()); if (!FACE.includes(type)) minus(g, nose()); if (HATS.includes(type)) minus(g, ears()); return g };
export const helmet = type => ({ parts: { all: helmetGrid(type).trimmed() }, pivots: { all: PIVOTS.hd }, height: 1, options: { bottom: true } });

/* ---- corazze ---- */
const GLOVE = f => DARK(f * 1.1), belt = (T, y0 = 10, y1 = 12) => (x, y, z, old) => old && y >= y0 && y < y1 ? T(y === y1 - 1 ? 1.1 : .92) : undefined;
const over = (g, fill) => g.box([-7, 9, -5], [7, 21, 5], fill), collar = (g, T) => slab(g, 21, 22, 4, -4, 4, 1, (x, y, z) => x >= -3 && x < 3 && z >= -3 && z < 3 ? undefined : T(1.1));
const buckle = (g, T = GOLD, y = 10) => g.box([-2, y, 5], [2, y + 2, 6], (x) => x === -2 || x === 1 ? T(1.1) : RARE_GEM(1));
const SIDES = [['al', -1], ['ar', 1]], LEGS = [['ll', -1], ['lr', 1]];
const arms = bands => Object.fromEntries(SIDES.map(([n, s]) => [n, arm(s, bands)]));
const legs = (bands, T) => Object.fromEntries(LEGS.map(([n, s]) => [n, toes(leg(s, [...boot(T), ...bands]), s, T)]));
// Uno spallaccio: a cupola, con il bordo di sotto di un altro colore.
const pauldron = (T, edge, y0 = 17, y1 = 22) => [[y0, y1, (x, y) => y === y0 ? edge(1) : T(y === y1 - 1 ? 1.1 : (y - y0) & 1 ? .9 : 1), 2, 1], [y1 - 1, y1, 0, 2], [y1 - 1, y1, T(1.12), 1, 1]];
const flap = (z, half, low, fill) => canvas().box([-half, low, z], [half, 9, z + 1], fill);
const pants = (from = 4) => [from, 9, folds(TROUSERS, 33)];

const ARMOR = {
  plate() {
    const bd = torso((x, y, z) => y < 12 ? RARE(.8) : y === 20 ? GOLD(.94) : z === 4 && (x === -1 || x === 0) ? RARE(1.18) : y === 14 || y === 16 && z !== 4 ? RARE(.78) : RARE(y > 16 ? 1.06 : .96)); over(bd, belt(LEATHER)); buckle(bd); collar(bd, GOLD);
    bd.box([-4, 17, 5], [4, 18, 6], (x) => x === -1 || x === 0 ? RARE_GEM(1.15) : GOLD(1)); bd.box([-1, 15, 5], [1, 17, 6], GOLD(1)); bd.box([-1, 13, 5], [1, 15, 6], GOLD(.9));
    return { bd, ...arms([fist(GLOVE), [13, 17, IRON(.9)], [13, 16, (x, y) => RARE(y === 13 ? 1.16 : 1), 1, 1], ...pauldron(RARE, GOLD)]), ...legs([pants(), [6, 9, (x, y) => RARE(y === 6 ? 1.14 : y === 8 ? .84 : 1), 1, 1], [2, 5, (x, y, z) => z > 1 ? RARE(y === 4 ? 1.16 : .96) : DARK(1), 0]], LEATHER) };
  },
  mail() {
    const R = (x, y, z) => RARE(((x >> 1) + (z >> 1) + (y >> 1)) & 1 ? .82 : 1.06), bd = torso(R); over(bd, belt(LEATHER, 10, 12)); buckle(bd); collar(bd, LEATHER); bd.box([-7, 19, -5], [7, 21, 5], (x, y, z, old) => old && Math.abs(x + .5) > 3 ? LEATHER(y === 20 ? 1.1 : .94) : old); gem(bd, 0, 17, 5);
    return { bd, ...arms([fist(), [13, 15, LEATHER(1)], [15, 20, R, 1, 1], [15, 16, RARE(1.2), 1, 1], [20, 21, LEATHER(1), 0, 1]]), ...legs([pants(), [5, 9, R, 1, 1], [5, 6, RARE(1.2), 1, 1]]), fronte: flap(4, 3, 5, (x, y) => TUNIC(y === 5 ? .8 : 1)), retro: flap(-5, 3, 5, (x, y) => TUNIC(y === 5 ? .8 : 1)) };
  },
  robe() {
    const F = folds(RARE_CLOTH, 51), bd = torso((x, y, z) => z === 4 && Math.abs(x + .5) < 2 ? GOLD(y & 1 ? .9 : 1) : F(x, y, z)); over(bd, belt(GOLD, 11, 12)); bd.box([-1, 17, 4], [1, 21, 5], ink('#241c2a', M.cloth)); collar(bd, GOLD); bd.box([-1, 10, 5], [1, 13, 6], RARE_GEM(1)); bd.box([2, 10, 5], [4, 11, 6], GOLD(1)); bd.box([3, 9, 5], [4, 10, 6], GOLD(.9));
    const skirt = (x, y, z) => y === 2 ? GOLD(1) : F(x, y, z), front = (x, y, z) => y === 2 || Math.abs(x + .5) < 1 ? GOLD(1) : F(x, y, z);
    return { bd, ...arms([fist(), [13, 19, F, 1, 1], [12, 14, RARE_CLOTH(.94), 2, 1], [12, 13, GOLD(1), 2, 1], [19, 20, F, 0, 1]]), ...legs([[2, 9, skirt, 1, 1]]), fronte: flap(4, 6, 2, front), retro: flap(-5, 6, 2, skirt) };
  },
  cgua() {
    const bd = torso((x, y, z) => (z === 4 || z === -5) && x >= -4 && x < 4 ? BLUE(x === -4 || x === 3 ? .8 : 1) : STEEL(y === 15 ? .8 : 1)); over(bd, belt(LEATHER)); buckle(bd); collar(bd, STEEL); bd.box([-1, 13, 5], [1, 18, 6], GOLD(1)); bd.box([-3, 15, 5], [3, 17, 6], (x, y) => y === 16 || x === -3 || x === 2 ? GOLD(1.06) : undefined); // la torre d'oro
    const tab = (x, y) => y === 4 ? GOLD(1) : BLUE(x === -4 || x === 3 ? .8 : 1);
    return { bd, ...arms([fist(GLOVE), [13, 17, BLUE(.94)], [13, 16, STEEL(1), 1, 1], ...pauldron(STEEL, BLUE)]), ...legs([pants(), [6, 9, (x, y) => STEEL(y === 6 ? 1.14 : .96), 1, 1]]), fronte: flap(4, 4, 4, tab), retro: flap(-5, 4, 4, tab) };
  },
  cgil() {
    const F = folds(WINE, 53), bd = torso((x, y, z) => z === 4 && x >= -2 && x < 2 ? CREAM(y & 1 ? 1 : .94) : z === 4 && (x === -3 || x === 2) ? OCHRE(1) : F(x, y, z)); over(bd, belt(LEATHER)); buckle(bd); collar(bd, OCHRE); for (const y of [13, 15, 17]) bd.set(-1, y, 5, GOLD(1.1));
    bd.box([3, 9, 5], [6, 11, 7], (x, y) => tones('#8a5a32', M.leather)(y === 10 ? 1.1 : .92)); bd.set(4, 10, 7, GOLD(1.1)); // la borsa delle monete
    const coat = (x, y, z) => y === 3 || x === -2 || x === 1 ? OCHRE(1) : F(x, y, z);
    return { bd, ...arms([fist(), [13, 19, F], [13, 15, OCHRE(1), 1, 1], [17, 21, (x, y) => y === 17 ? OCHRE(1) : WINE(1.06), 1, 1]]), ...legs([pants(), [3, 9, (x, y, z) => y === 3 ? OCHRE(1) : F(x, y, z), 1, 1]]), fronte: canvas().box([-6, 3, 4], [6, 9, 5], (x, y, z) => x >= -1 && x < 1 ? undefined : coat(x, y, z)), retro: flap(-5, 6, 3, (x, y, z) => y === 3 ? OCHRE(1) : F(x, y, z)) };
  },
  ccol() {
    const F = folds(VIOLET, 55), bd = torso((x, y, z) => y >= 19 ? VIOLET(1.16) : y === 18 ? LILAC(.94) : F(x, y, z)); over(bd, belt(GOLD, 11, 12)); collar(bd, LILAC); bd.box([-1, 14, 5], [1, 18, 6], LILAC(1)); bd.box([-2, 15, 5], [2, 17, 6], LILAC(1)); gem(bd, 0, 16, 6); bd.box([-1, 10, 5], [1, 12, 6], GOLD(1.1));
    const skirt = (x, y, z) => y === 1 || y === 2 ? LILAC(.94) : F(x, y, z), front = (x, y, z) => Math.abs(x + .5) < 1 ? LILAC(1) : skirt(x, y, z);
    return { bd, ...arms([fist(), [13, 19, F, 1, 1], [11, 14, VIOLET(1), 2, 1], [11, 12, LILAC(.94), 2, 1], [19, 20, F, 0, 1]]), ...legs([[2, 9, skirt, 1, 1]]), fronte: flap(4, 6, 2, front), retro: flap(-5, 6, 2, skirt) };
  },
  ctem() {
    const F = folds(CREAM, 57), bd = torso(F); over(bd, belt(GOLD, 10, 11)); collar(bd, TIN); bd.box([-1, 12, 5], [1, 18, 6], GOLD(1)); bd.box([-3, 15, 5], [3, 17, 6], GOLD(1)); gem(bd, 0, 16, 6); bd.box([-7, 20, -5], [7, 21, 5], (x, y, z, old) => old && TIN(1));
    const skirt = (x, y, z) => y === 3 ? GOLD(.94) : F(x, y, z);
    return { bd, ...arms([fist(GLOVE), [13, 17, TIN(.8)], [13, 16, TIN(1.05), 1, 1], ...pauldron(TIN, GOLD)]), ...legs([[3, 9, skirt, 1, 1]], TIN), fronte: flap(4, 6, 3, (x, y, z) => Math.abs(x + .5) < 1 && y > 3 ? GOLD(1) : skirt(x, y, z)), retro: flap(-5, 6, 3, skirt) };
  },
  ccam() {
    const L = folds(LINEN, 59), G = folds(GREEN, 60), bd = torso((x, y, z) => z === 4 && x >= -2 && x < 2 ? L(x, y, z) : z === 4 && (x === -3 || x === 2) ? GREEN(1.2) : G(x, y, z)); over(bd, belt(tones('#6a4a2a', M.leather))); collar(bd, LINEN); bd.box([-2, 10, 5], [2, 12, 6], (x) => x === -2 || x === 1 ? LEATHER(1.2) : RARE_GEM(1)); for (const y of [14, 16]) bd.set(0, y, 5, tones('#6a4a2a', M.wood)(1)); bd.box([-6, 13, 4], [-4, 15, 5], GREEN(.76));
    const apron = tones('#8a6a3a', M.cloth);
    return { bd, ...arms([fist(), [13, 15, SKIN(1)], [15, 17, LINEN(1.1), 1, 1], [17, 20, L, 0, 1]]), ...legs([pants(), [4, 6, folds(TROUSERS, 33)]]), fronte: flap(4, 5, 4, (x, y) => y === 4 ? apron(.8) : x >= -2 && x < 2 && y > 5 && y < 8 ? apron(y === 7 ? .74 : 1.12) : apron(1)), retro: flap(-5, 6, 7, G) };
  },
  cpor() {
    const F = folds(NAVY, 61), bd = torso((x, y, z) => z === 4 && x >= -3 && x < 3 ? (y & 1 ? WHITE(1) : cloth('#2a6aa8')(1)) : z === 4 && (x === -4 || x === 3) ? GOLD(1) : F(x, y, z)); over(bd, belt(tones('#c8a878', M.cloth))); collar(bd, WHITE); buckle(bd);
    for (let k = 0; k < 6; k++) bd.box([-4 + k, 17 - k, 5], [-2 + k, 18 - k, 6], cloth('#6ad0ff')(k & 1 ? .84 : 1)); // la cima a tracolla
    const coat = (x, y, z) => y === 4 ? GOLD(1) : F(x, y, z);
    return { bd, ...arms([fist(), [13, 14, WHITE(1)], [14, 19, F], [14, 16, (x, y) => y === 15 ? GOLD(1) : NAVY(1.1), 1, 1], [19, 21, (x, y) => y === 19 ? GOLD(.86) : GOLD(1.06), 1, 1]]), ...legs([pants(), [4, 9, coat, 1, 1]]), fronte: canvas().box([-6, 4, 4], [6, 9, 5], (x, y, z) => x >= -3 && x < 3 ? undefined : x === -4 || x === 3 ? GOLD(1) : coat(x, y, z)), retro: flap(-5, 6, 4, coat) };
  },
  cocc() {
    const F = folds(BLACK, 63), bd = torso(F); over(bd, belt(RED, 10, 11)); collar(bd, RED); bd.box([-4, 13, 5], [4, 18, 6], (x, y) => { const X = Math.abs(x + .5), Y = Math.abs(y - 15); return X / 4.4 + Y / 3 > 1.02 ? undefined : X / 3.2 + Y / 1.9 > 1 ? RED(1) : BONE(1) }); bd.box([-1, 14, 5], [1, 17, 6], (x, y) => y === 15 ? RARE_GEM(1.1) : ink('#1a0a0a', M.gem));
    const skirt = (x, y, z) => y === 2 ? RED(1) : F(x, y, z), front = (x, y, z) => Math.abs(x + .5) < 1 ? RED(1) : skirt(x, y, z);
    return { bd, ...arms([fist(), [13, 19, F, 1, 1], [11, 14, BLACK(1.1), 2, 1], [11, 12, RED(1), 2, 1], [19, 20, F, 0, 1]]), ...legs([[2, 9, skirt, 1, 1]]), fronte: flap(4, 6, 2, front), retro: flap(-5, 6, 2, skirt) };
  },
  cleg() {
    const bd = torso((x, y, z) => z === 4 && y > 12 && y < 20 && x >= -6 && x < 6 ? NIGHT(y === 16 ? 1.3 : 1.1) : DUSK(y === 15 ? .82 : 1)); over(bd, belt(NIGHT)); buckle(bd); collar(bd, GOLD); bd.box([-1, 13, 5], [1, 18, 6], GOLD(1)); for (const y of [13, 16]) bd.box([-3, y, 5], [3, y + 1, 6], GOLD(1.06));
    const a = arms([fist(GLOVE), [13, 17, NIGHT(.9)], [13, 16, (x, y) => y === 15 ? GOLD(1) : DUSK(1.05), 1, 1], ...pauldron(NIGHT, GOLD)]); for (const [n, s] of SIDES) { const x = s > 0 ? 9 : -11; a[n].box([x, 22, -1], [x + 2, 24, 1], GOLD(1)); a[n].box([x + (s > 0 ? 1 : 0), 24, 0], [x + (s > 0 ? 2 : 1), 26, 1], GOLD(1.16)) }
    return { bd, ...a, ...legs([pants(), [6, 9, (x, y) => y === 6 ? GOLD(1) : DUSK(1), 1, 1], [2, 5, (x, y, z) => z > 1 ? NIGHT(y === 4 ? 1.4 : 1.1) : DARK(1)]], DARK) };
  },
};
export const ARMORS = Object.keys(ARMOR);
export const HINGES = { fronte: [0, 9, 5], retro: [0, 9, -5] };
export const armor = type => ({ parts: trim(ARMOR[type]()), pivots: { ...PIVOTS, ...HINGES }, height: 1.6, options: { bottom: true } });
// Una corazza tutta intera, per le icone.
export function wholeArmor(type) { const g = new Grid([-20, -2, -20], [20, 48, 20]), parts = ARMOR[type](); for (const k of ['bd', 'al', 'ar', 'fronte', 'retro']) if (parts[k]) g.stamp(parts[k]); return g.trimmed() }
