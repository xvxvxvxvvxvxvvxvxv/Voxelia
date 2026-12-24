// I pezzi con cui si fanno gli arredi: legni, gambe, libri, bottiglie, candele, stoffe. Li usano mobili.mjs, botteghe.mjs e palazzo.mjs.
// Un arredo grande w×h caselle sta intorno all'origine: x da -16w a 16w, z da -16h a 16h, il davanti verso +z (sud).
import { Grid, MATERIAL as M, hash, ink, noise, pick, tones } from '../griglia.mjs';

export const IRON = tones('#3b3d46', M.metal), STEEL = tones('#b9c2cc', M.metal), GOLD = tones('#e6ab3c', M.gold), BRASS = tones('#c9973f', M.gold), WAX = ink('#f4ead0', M.bone), PAPER = tones('#f0e4c6', M.cloth), INKED = ink('#6f6250', M.cloth), ROPE = tones('#c9b48a', M.cloth);
export const FLAME = [ink('#ffd76a', M.fire, .5), ink('#ff9c2a', M.fire, .42), ink('#f2641a', M.fire, .36)];
export const OAK = '#8f6238', WALNUT = '#6b4429', DARKWOOD = '#4b3020', PINE = '#b1814f';

export const piece = (w = 1, h = 1, top = 100) => new Grid([-16 * w - 2, 0, -16 * h - 4], [16 * w + 2, top, 16 * h + 4]);
// Legno in un blocco solo (venatura larga) e legno ad assi (la fuga ogni `s` voxel lungo l'asse).
export const wood = (c, seed = 1) => { const t = tones(c, M.wood); return (x, y, z) => t(.9 + .2 * hash((x + 640) >> 4, y >> 3, (z + 640) >> 4, seed)) };
export const boards = (c, axis = 0, s = 6, seed = 1) => { const t = tones(c, M.wood); return (x, y, z) => { const u = [x, y, z][axis] + s * 100; return u % s === 0 ? t(.68) : t(.9 + .2 * hash(Math.floor(u / s), 0, 0, seed)) } };
export const cloth = (c, spread = .08) => { const t = tones(c, M.cloth); return (x, y, z) => t(1 - spread / 2 + spread * hash(x >> 1, y >> 1, z >> 1, 3)) };
export const stone = (c, w = 10, h = 6, seed = 4, spread = .16) => { const t = tones(c, M.stone); return (x, y, z) => { const row = Math.floor(y / h), u = x + z + 640 + (row % 2) * (w >> 1); return y - row * h === h - 1 || u % w === 0 ? t(.76) : t(1 - spread / 2 + spread * hash(Math.floor(u / w), row, 0, seed)) } };

export const legs = (g, x0, z0, x1, z1, y, fill, s = 3) => { for (const x of [x0, x1 - s]) for (const z of [z0, z1 - s]) g.box([x, 0, z], [x + s, y, z + s], fill) };
export const table = (g, x0, z0, x1, z1, y, c, seed = 1) => { legs(g, x0 + 2, z0 + 2, x1 - 2, z1 - 2, y - 2, wood(c, seed)); g.box([x0 + 3, y - 5, z0 + 3], [x1 - 3, y - 2, z1 - 3], wood(c, seed + 1)); g.box([x0, y - 2, z0], [x1, y, z1], x1 - x0 > z1 - z0 ? boards(c, 2, 6, seed) : boards(c, 0, 6, seed)) };
// Un cassone con le ante sul davanti: la base di credenze, banconi e cassettoni.
export function cabinet(g, x0, z0, x1, z1, y0, y1, c, { doors = 2, drawers = 0, knob = BRASS(1), seed = 1 } = {}) {
  const w = wood(c, seed), d = tones(c, M.wood); g.box([x0, y0, z0], [x1, y1, z1], w); const span = (x1 - x0 - 2) / doors, rows = Math.max(1, drawers), tall = (y1 - y0 - 3) / rows;
  for (let k = 0; k < doors; k++) for (let r = 0; r < rows; r++) { const a = Math.round(x0 + 1 + k * span) + 1, b = Math.round(x0 + 1 + (k + 1) * span) - 1, lo = Math.round(y0 + 2 + r * tall), hi = Math.round(y0 + 2 + (r + 1) * tall) - 1; g.box([a, lo, z1], [b, hi, z1 + 1], (x, y) => d(Math.min(x - a, b - 1 - x, y - lo, hi - 1 - y) === 1 ? .74 : 1.06)); const kx = drawers ? (a + b) >> 1 : k % 2 ? a + 1 : b - 2; g.box([kx, (lo + hi) >> 1, z1 + 1], [kx + 1, ((lo + hi) >> 1) + 1, z1 + 2], knob) }
}
const SPINES = ['#8a3030', '#2f5a80', '#3f7048', '#a8803a', '#5a3a68', '#7a4a2a', '#c9b48a', '#2f6d6d'];
// Una fila di libri: alcuni inclinati, qualche vuoto. Il dorso guarda +z.
export function books(g, x0, x1, y, z0, z1, h, seed, full = .94) {
  for (let x = x0, k = 0; x < x1; k++) { const w = 2 + (hash(k, 1, 0, seed) > .6 ? 1 : 0), tall = h - Math.floor(4 * hash(k, 2, 0, seed)); if (x + w > x1) break; if (hash(k >> 1, 3, 0, seed) < full) { const t = tones(pick(SPINES, hash(k >> 1, 4, 0, seed)), M.leather), back = Math.floor(2 * hash(k, 5, 0, seed)); g.box([x, y, z0], [x + w, y + tall, z1 - back], (X, Y) => Y === y + tall - 3 || Y === y + 2 ? (hash(k, 6, 0, seed) > .5 ? BRASS(.95) : t(.8)) : t(1)) } x += w }
}
export const stack = (g, x, y, z, n, seed) => { for (let k = 0; k < n; k++) { const dx = Math.floor(2 * hash(k, 0, 0, seed)), dz = Math.floor(2 * hash(k, 1, 0, seed)), t = tones(pick(SPINES, hash(k, 2, 0, seed)), M.leather); g.box([x + dx, y + k * 2, z + dz], [x + dx + 7, y + k * 2 + 2, z + dz + 5], (X, Y, Z) => Z === z + dz + 4 && Y === y + k * 2 ? PAPER(1) : t(1)) } };
export const openBook = (g, x, y, z) => { g.box([x - 5, y, z - 3], [x + 5, y + 1, z + 4], ink('#6b3a2a', M.leather)); g.box([x - 4, y + 1, z - 3], [x + 4, y + 2, z + 3], (X, Y, Z) => X === x || X === x - 1 ? PAPER(.8) : (Z - z + 9) % 2 === 0 && X !== x - 4 && X !== x + 3 ? INKED : PAPER(1.02)) };
export const sheet = (g, x, y, z, w = 6, d = 8, c = 1) => g.box([x, y, z], [x + w, y + 1, z + d], (X, Y, Z) => (Z - z) % 2 === 1 && X > x && X < x + w - 1 - (Z % 3 === 0 ? 2 : 0) && Z < z + d - 1 ? INKED : PAPER(c));
export const candle = (g, x, y, z, h = 5, lit = true) => { g.box([x, y, z], [x + 2, y + h, z + 2], WAX); if (lit) { g.box([x, y + h, z], [x + 2, y + h + 1, z + 2], FLAME[1]); g.box([x, y + h + 1, z], [x + 1, y + h + 4, z + 1], FLAME[0]) } };
export const inkwell = (g, x, y, z) => { g.box([x, y, z], [x + 3, y + 2, z + 3], ink('#23252e', M.gem)); g.box([x + 1, y + 2, z + 1], [x + 2, y + 9, z + 2], (X, Y) => ink(Y > y + 4 ? '#f4f0e6' : '#c8bda8', M.cloth)) };
export function bottle(g, x, y, z, c, h = 8, glow = 0) { const t = ink(c, M.gem, glow); g.box([x, y, z], [x + 3, y + h - 3, z + 3], t); g.box([x + 1, y + h - 3, z + 1], [x + 2, y + h - 1, z + 2], t); g.box([x + 1, y + h - 1, z + 1], [x + 2, y + h, z + 2], ink('#b08a5a', M.wood)) }
export function flask(g, x, y, z, c, glow = 0) { const t = ink(c, M.gem, glow), v = ink('#dce8ea', M.gem); g.box([x, y, z + 1], [x + 5, y + 3, z + 4], t); g.box([x + 1, y, z], [x + 4, y + 3, z + 5], t); g.box([x + 1, y + 3, z + 1], [x + 4, y + 4, z + 4], t); g.box([x + 2, y + 4, z + 2], [x + 3, y + 7, z + 3], v); g.box([x + 1, y + 7, z + 1], [x + 4, y + 8, z + 4], v) }
export const jar = (g, x, y, z, c, h = 6) => { const t = tones(c, M.tile); g.box([x, y, z], [x + 4, y + h, z + 4], (X, Y) => Y === y + h - 2 ? t(.8) : t(1)); g.box([x + 1, y + h, z + 1], [x + 3, y + h + 1, z + 3], tones('#8a6240', M.wood)(1)) };
export const mug = (g, x, y, z) => { g.box([x, y, z], [x + 3, y + 4, z + 3], (X, Y) => Y === y + 3 ? ink('#f6edd6', M.cloth) : tones('#8a5c34', M.wood)(Y === y + 1 ? .7 : 1)); g.box([x + 3, y + 1, z + 1], [x + 4, y + 3, z + 2], IRON(1)) };
export const goblet = (g, x, y, z) => { g.box([x, y, z], [x + 3, y + 1, z + 3], GOLD(.9)); g.box([x + 1, y + 1, z + 1], [x + 2, y + 3, z + 2], GOLD(1)); g.box([x, y + 3, z], [x + 3, y + 6, z + 3], (X, Y) => Y === y + 5 && X === x + 1 ? ink('#7a1f30', M.gem) : GOLD(1.05)) };
const FOOD = { pane: ['#c98a48', '#e0ab66'], arrosto: ['#8a4a2a', '#b5663a'], formaggio: ['#efc85a', '#f6dc8a'], mele: ['#c0392b', '#d9604a'], insalata: ['#6fa03e', '#8fc05a'], stufato: ['#a85a2a', '#d98a4a'] };
export function plate(g, x, y, z, food = 'pane', r = 4) {
  const rim = tones('#e9e2d2', M.tile), [a, b] = FOOD[food].map(c => tones(c, M.leather)); g.cylinder(x, z, y, y + 1, r, rim(1));
  if (food === 'formaggio') g.box([x - 2, y + 1, z - 2], [x + 2, y + 3, z + 2], (X, Y, Z) => X + Z > x + z + 1 ? 0 : b(1)); else if (food === 'mele') for (const [u, v] of [[-2, -2], [1, -1], [-1, 1]]) { g.box([x + u, y + 1, z + v], [x + u + 2, y + 3, z + v + 2], a(1 + u * .05)) } else g.ellipsoid([x, y + 1, z], [r * .72, 2.6, r * .56], (X, Y) => Y < y + 1 ? undefined : hash(X, Y, 0, 3) > .5 ? a(1) : b(1));
}
export const loaf = (g, x, y, z, long = 7, seed = 1) => { const t = tones(pick(['#c98a48', '#d9a05a', '#b5763a'], hash(x, z, 0, seed)), M.leather); g.box([x, y, z], [x + long, y + 3, z + 4], (X, Y, Z) => (Y === y + 2 && (Z === z || Z === z + 3 || X === x || X === x + long - 1)) ? 0 : Y === y + 2 && (X - x) % 3 === 1 ? t(1.3) : t(.94)) };
// Uno sgabello rotondo, e la sedia con lo schienale a nord (chi siede guarda sud).
export const stool = (g, x, z, c = OAK, h = 11) => { for (const [a, b] of [[-3, -3], [2, -3], [-3, 2], [2, 2]]) g.box([x + a, 0, z + b], [x + a + 1, h - 2, z + b + 1], wood(c, 3)); g.cylinder(x, z, h - 2, h, 5, wood(c, 4)) };
export function chair(g, x, z, c = OAK, { seat = null, back = 26, facing = 1, gilt = false } = {}) { const f = wood(c, 5), z0 = z - 6; const Z = v => facing > 0 ? z0 + v : z + 6 - v; const b = (x0, y0, a, x1, y1, e, fill) => g.box([x0, y0, Math.min(Z(a), Z(e))], [x1, y1, Math.max(Z(a), Z(e))], fill); for (const e of [-6, 4]) { b(x + e, 0, 0, x + e + 2, back, 2, f); b(x + e, 0, 10, x + e + 2, 10, 12, f) } b(x - 6, 10, 0, x + 6, 12, 12, f); if (seat) b(x - 5, 12, 2, x + 5, 13, 11, cloth(seat)); b(x - 4, 14, 0, x + 4, back - 1, 1, seat ? cloth(seat) : boards(c, 0, 3)); b(x - 6, back - 2, 0, x + 6, back, 2, gilt ? GOLD(1) : f) }
export const rack = (g, x, y0, y1, z, fill, tip) => { g.box([x, y0, z], [x + 1, y1, z + 1], fill); if (tip) tip(x, y1, z) };
export function fire(g, x, y, z, w, h, seed = 1) { for (let a = -w; a < w; a++) for (let b = -w; b < w; b++) { const d = Math.hypot(a + .5, b + .5) / w; if (d > 1) continue; const top = Math.max(1, Math.round(h * (1 - d * .75) * (.6 + .5 * hash(a, b, 0, seed)))); g.box([x + a, y, z + b], [x + a + 1, y + top, z + b + 1], (X, Y) => FLAME[Math.min(2, Math.floor((Y - y) / h * 1.6 + d * 1.6))]) } }
export const embers = (seed = 1) => (x, y, z) => { const h = hash(x >> 1, y, z >> 1, seed); return h > .72 ? FLAME[0] : h > .4 ? ink('#e8571a', M.fire, .34) : h > .2 ? ink('#8a2a14', M.fire, .12) : ink('#2a2220', M.stone) };
// Una chioma a ciuffi di due voxel: le facce si uniscono e la sagoma resta mossa.
export function leaves(g, cx, cy, cz, r, colors, seed, dense = .86) {
  const q = Math.ceil(r / 2) + 1, mid = [cx, cy, cz].map(v => Math.floor(v / 2));
  for (let y = mid[1] - q; y <= mid[1] + q; y++) for (let z = mid[2] - q; z <= mid[2] + q; z++) for (let x = mid[0] - q; x <= mid[0] + q; x++) {
    if (Math.hypot(x * 2 + 1 - cx, (y * 2 + 1 - cy) / .9, z * 2 + 1 - cz) > r || hash(x, y, z, seed) > dense) continue;
    g.box([x * 2, y * 2, z * 2], [x * 2 + 2, y * 2 + 2, z * 2 + 2], tones(pick(colors, noise(x, y, z, 2, seed)), M.leaf)(.8 + .1 * Math.round(3 * (y * 2 - cy + r) / (2 * r))));
  }
}
export const barrel = (g, cx, cz, h, r, c = '#8a5a34') => { const t = tones(c, M.wood); g.cylinder(cx, cz, 0, h, y => r - 1.2 * Math.abs(y - h / 2) / (h / 2) - .2, (x, y, z) => { const hoop = y === 3 || y === 4 || y === h - 5 || y === h - 4, a = Math.floor((Math.atan2(z + .5 - cz, x + .5 - cx) + Math.PI) * r / 3.2); return hoop ? IRON(1) : y === h - 1 ? t(Math.hypot(x + .5 - cx, z + .5 - cz) > r - 2.6 ? 1.1 : .76) : t(.86 + .26 * hash(a, 0, 0, 5)) }) };
// Una botte coricata, il tappo verso +z.
export function cask(g, cx, cy, z0, z1, r, c = '#8a5a34', tap = false) { const t = tones(c, M.wood), mid = (z0 + z1) / 2; for (let z = z0; z < z1; z++) { const R = r - .9 * Math.abs(z + .5 - mid) / ((z1 - z0) / 2); for (let x = Math.floor(cx - r); x < cx + r; x++) for (let y = Math.floor(cy - r); y < cy + r; y++) { const d = Math.hypot(x + .5 - cx, y + .5 - cy); if (d > R) continue; const front = z === z1 - 1, hoop = z === z0 + 3 || z === z1 - 4; g.set(x, y, z, front ? (d > R - 1.6 ? t(1.12) : boards(c, 0, 4)(x, y, 0)) : hoop ? IRON(1) : t(.84 + .28 * hash(Math.floor((Math.atan2(y + .5 - cy, x + .5 - cx) + Math.PI) * r / 3), 0, 0, 6))) } } if (tap) { g.box([cx - 1, cy - r + 3, z1], [cx + 1, cy - r + 5, z1 + 3], BRASS(1)); g.box([cx - 1, cy - r + 5, z1 + 1], [cx, cy - r + 7, z1 + 2], BRASS(1.1)) } }
export const light = (x, y, z, radius = 4, color = '#ffb35c', energy = 1.1) => ({ at: [x, y, z], radius, color, energy });
