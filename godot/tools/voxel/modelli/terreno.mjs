// Il terreno a mattonelle di una casella. Ogni mattonella sta a cavallo di quattro caselle (griglia doppia): così i bordi fra
// erba e pietra vengono curvi. Vertici: 1 nord-ovest, 2 nord-est, 4 sud-est, 8 sud-ovest. Le altre pose si ottengono girando.
import { Grid, MATERIAL as M, hash, ink, noise, pick, tones } from '../griglia.mjs';

export const MASKS = [1, 3, 5, 7, 15]; // le combinazioni che, girate, danno tutte le altre
const HALF = 16, PAD = 5, REGION = [[-HALF, -8, -HALF], [HALF, 12, HALF]];
const EARTH = tones('#6b5138', M.earth);

// Quanto di ognuno dei quattro vertici c'è in un punto: 0,5 è il confine. Sui lati non c'è rumore, così le mattonelle combaciano.
function field(mask, seed, rough = .34, scale = 7) {
  const c = [1, 2, 4, 8].map(b => mask & b ? 1 : 0);
  return (x, z) => {
    const u = Math.min(1, Math.max(0, (x + .5 + HALF) / 32)), v = Math.min(1, Math.max(0, (z + .5 + HALF) / 32)), calm = Math.min(1, Math.max(0, Math.min(u, 1 - u, v, 1 - v)) * 5);
    return (c[0] * (1 - u) + c[1] * u) * (1 - v) + (c[3] * (1 - u) + c[2] * u) * v + (noise(x, 0, z, scale, seed) - .5) * rough * calm;
  };
}

// Pietre a taglio irregolare. Quelle a cavallo dei lati sono uguali in ogni mattonella, quindi ogni mattonella combacia con tutte.
function slabs(seed, thin = 1.15) {
  const points = [];
  for (const [x, z] of [[-16, -16], [16, -16], [16, 16], [-16, 16]]) points.push([x, z, 1, 0]);
  for (const t of [-5.5, 5.5]) for (const [x, z] of [[-16, t], [16, t], [t, -16], [t, 16]]) points.push([x, z, .95, 0]);
  for (let k = 0; k < 60 && points.length < 21; k++) {
    const x = -9 + 18 * hash(k, 1, 0, seed), z = -9 + 18 * hash(k, 2, 0, seed);
    if (points.every(p => Math.abs(p[0] - x) ** 3 + Math.abs(p[1] - z) ** 3 > 7.6 ** 3)) points.push([x, z, .86 + .28 * hash(k, 3, 0, seed), k + 1]);
  }
  return (x, z) => {
    let best = 1e9, second = 1e9, stone = null;
    for (const p of points) { const d = Math.cbrt(Math.abs(p[0] - x - .5) ** 3 + Math.abs(p[1] - z - .5) ** 3); if (d < best) { second = best; best = d; stone = p } else if (d < second) second = d }
    return second - best < thin ? null : stone;
  };
}

export const PATH = '#a89a84', GRASS = ['#7d9a5b', '#6f8d50', '#88a562'];

export function paving(x, z, stone, tone) { return stone ? tone(stone[2]) : null }

function grassTop(grid, x, z, seed, base = 1) {
  const n = noise(x, 0, z, 9, 40) * .5 + noise(x, 0, z, 4, 41) * .5, inside = Math.max(-x - HALF, x + 1 - HALF, -z - HALF, z + 1 - HALF) < -1, high = base + (n > .62 && inside ? 1 : 0); // sul bordo sempre piatta: l'altra mattonella non sa se qui c'è un rialzo
  grid.box([x, -3, z], [x + 1, 0, z + 1], EARTH(.9));
  grid.box([x, 0, z], [x + 1, high, z + 1], GREEN[n > .56 ? 2 : n < .4 ? 1 : 0]);
}
const GREEN = GRASS.map(c => ink(c, M.grass));

// Mattonella erba/pietra. Le sfumature dell'erba devono tornare uguali sui lati: dipendono solo dal posto nella mattonella.
export function ground(mask, variant) {
  const seed = mask * 31 + variant * 7, grid = new Grid([-HALF - PAD, -4, -HALF - PAD], [HALF + PAD, 6, HALF + PAD]);
  const f = field(mask, seed), at = slabs(seed), tone = tones(PATH, M.stone);
  for (let x = -HALF - PAD; x < HALF + PAD; x++) for (let z = -HALF - PAD; z < HALF + PAD; z++) {
    const k = f(x, z), out = x < -HALF || z < -HALF || x >= HALF || z >= HALF;
    if (k > .5) {
      grid.box([x, -4, z], [x + 1, -1, z + 1], EARTH(.86));
      const stone = at(x, z); if (out) { grid.set(x, -1, z, tone(1)); continue }
      if (stone && k > .53) { grid.set(x, -1, z, tone(stone[2])) } else if (hash(x, z, 1, seed) > .8) grid.set(x, -1, z, ink('#6f7f49', M.grass));
    } else if (k > .455) { grid.box([x, -4, z], [x + 1, -1, z + 1], EARTH(1.02)); if (hash(x, z, 5, seed) > .7) grid.set(x, -1, z, EARTH(1.14)) }
    else grassTop(grid, x, z, seed);
  }
  return { grid, options: { region: REGION } };
}

// Il sentiero del bosco: terra battuta, sassolini e solchi, con l'erba che rientra dai bordi.
const TRACK = tones('#8f6f49', M.earth), GRAVEL = tones('#a59a86', M.stone);
export function track(mask, variant) {
  const seed = 1700 + mask * 31 + variant * 7, grid = new Grid([-HALF - PAD, -4, -HALF - PAD], [HALF + PAD, 6, HALF + PAD]), f = field(mask, seed, .4, 6);
  for (let x = -HALF - PAD; x < HALF + PAD; x++) for (let z = -HALF - PAD; z < HALF + PAD; z++) {
    const k = f(x, z), calm = Math.min(x + HALF, HALF - 1 - x, z + HALF, HALF - 1 - z) > 1;
    if (k <= .47) { grassTop(grid, x, z, seed); continue }
    const n = calm ? noise(x, 0, z, 6, seed + 1) : .5; grid.box([x, -4, z], [x + 1, -1, z + 1], TRACK(.8)); grid.set(x, -1, z, TRACK(k < .53 ? .82 : .92 + .2 * Math.round(n * 3) / 3));
  }
  if (mask === 15 || variant % 2) for (let k = 0; k < 4 + variant * 2; k++) { const x = Math.floor(-13 + 25 * hash(k, 1, 0, seed)), z = Math.floor(-13 + 25 * hash(k, 2, 0, seed)), s = 1 + Math.floor(2.4 * hash(k, 3, 0, seed)); if (f(x, z) > .6) grid.box([x, 0, z], [x + s, 1, z + s], GRAVEL(.74 + .3 * hash(k, 4, 0, seed))) }
  return { grid, options: { region: REGION } };
}

// La sponda del ruscello: erba, un gradino di terra, sassi tondi e l'acqua bassa. La mattonella 0 è acqua aperta.
export function brook(mask, variant) {
  const seed = 1800 + mask * 17 + variant, grid = new Grid([-HALF - PAD, -20, -HALF - PAD], [HALF + PAD, 8, HALF + PAD]), f = field(mask, seed, .3, 6), water = ink('#3f8fc4', M.water), bed = tones('#6d705a', M.earth), pebble = tones('#8f8d80', M.stone);
  for (let x = -HALF - PAD; x < HALF + PAD; x++) for (let z = -HALF - PAD; z < HALF + PAD; z++) {
    const k = f(x, z);
    if (k > .56) { grid.box([x, -20, z], [x + 1, 0, z + 1], EARTH(.95)); grassTop(grid, x, z, seed) }
    else if (k > .48) grid.box([x, -20, z], [x + 1, -3, z + 1], EARTH(1.1));
    else { const deep = k < .3 ? -14 : -9; grid.box([x, -20, z], [x + 1, deep, z + 1], bed(.9 + .2 * Math.round(noise(x, 0, z, 6, seed) * 2) / 2)); grid.box([x, deep, z], [x + 1, -6, z + 1], water) }
  }
  if (mask) for (let k = 0; k < 9; k++) { const x = -12 + 24 * hash(k, 1, 0, seed), z = -12 + 24 * hash(k, 2, 0, seed), r = 1.6 + 2 * hash(k, 3, 0, seed), v = f(Math.floor(x), Math.floor(z)); if (v > .3 && v < .56) grid.ellipsoid([x, -5, z], [r, r * .9, r], (a, y, b) => pebble(.82 + .26 * hash(k, 5, 0, seed))) }
  return { grid, options: { region: [[-HALF, -20, -HALF], [HALF, 12, HALF]] } };
}

export function grass(variant) { return ground(0, variant) }

// I ciuffi stanno a parte: si muovono col vento e sui PC deboli se ne mettono meno.
export function tufts(variant) {
  const seed = 500 + variant * 13, grid = new Grid([-HALF, 0, -HALF], [HALF, 12, HALF]), blades = [tones('#86a556', M.grass), tones('#6d8f48', M.grass), tones('#9ab667', M.grass)];
  for (let k = 0; k < 26; k++) {
    const x = Math.floor(-15 + 30 * hash(k, 0, 0, seed)), z = Math.floor(-15 + 30 * hash(k, 1, 0, seed)), n = 1 + Math.floor(3 * hash(k, 2, 0, seed)), t = blades[k % 3];
    for (let j = 0; j < n; j++) { const X = x + [0, 1, 0, -1][j], Z = z + [0, 0, 1, 0][j], h = 3 + Math.floor(3 * hash(k, j, 3, seed)); grid.box([X, 1, Z], [X + 1, 1 + h, Z + 1], (a, y) => t(.82 + .07 * y)) }
  }
  const petals = [['#f4efe2', '#f0c040'], ['#e8718a', '#f6d860'], ['#f2c545', '#c9762c'], ['#a987e0', '#f4efe2']][variant % 4];
  if (variant < 6) for (let k = 0; k < 2 + variant % 4; k++) {
    const x = Math.floor(-13 + 26 * hash(k, 7, 0, seed)), z = Math.floor(-13 + 26 * hash(k, 8, 0, seed)), h = 4 + Math.floor(2 * hash(k, 9, 0, seed)), p = ink(petals[0], M.leaf);
    grid.box([x, 1, z], [x + 1, h, z + 1], ink('#5f8240', M.grass)); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) grid.set(x + a, h, z + b, p); grid.set(x, h, z, ink(petals[1], M.leaf));
  }
  return { grid, options: { sway: (x, y) => (y - 1) / 6 } };
}

// Argine: pietra verso l'acqua. La mattonella 0 è acqua aperta.
export function bank(mask, variant) {
  const seed = 900 + mask * 17 + variant, grid = new Grid([-HALF - PAD, -20, -HALF - PAD], [HALF + PAD, 6, HALF + PAD]), f = field(mask, seed, .1), at = slabs(seed), tone = tones('#9a8f7e', M.stone), water = ink('#3b86d6', M.water), bed = tones('#5d6a5e', M.earth);
  for (let x = -HALF - PAD; x < HALF + PAD; x++) for (let z = -HALF - PAD; z < HALF + PAD; z++) {
    const k = f(x, z);
    if (k > .5) { const s = at(x, z), course = Math.floor; grid.box([x, -20, z], [x + 1, -1, z + 1], (a, y, b) => tone((y + 20) % 5 === 4 ? .62 : .8 + .2 * hash((a + b) >> 3, course(y / 5), 0, 3))); if (s || k < .58) grid.set(x, -1, z, tone(k < .58 ? 1.1 : s[2])) }
    else { grid.box([x, -20, z], [x + 1, -17, z + 1], bed(.95 + .2 * noise(x, 0, z, 6, seed))); grid.box([x, -17, z], [x + 1, -7, z + 1], water) }
  }
  return { grid, options: { region: [[-HALF, -20, -HALF], [HALF, 12, HALF]] } };
}

// La piazza di Aldoria: undici caselle per lato, con anelli di pietra intorno alla fontana e le sei gemme della Corona.
export function plaza() {
  const R = 176, grid = new Grid([-R - 2, -4, -R - 2], [R + 2, 3, R + 2]), warm = tones('#b3a48a', M.stone), dark = tones('#6f665e', M.stone), red = tones('#94604a', M.stone), pale = tones('#cfc4ad', M.stone), normal = tones(PATH, M.stone);
  const gems = ['#c0263a', '#1f9d63', '#7a3fc4', '#e0922a', '#d9ecf4', '#2a62c8'].map(c => ink(c, M.gem, .05)), moss = ink('#6f7f49', M.grass), cache = {};
  for (let x = -R - 2; x < R + 2; x++) for (let z = -R - 2; z < R + 2; z++) {
    grid.box([x, -4, z], [x + 1, -1, z + 1], EARTH(.86));
    const r = Math.hypot(x + .5, z + .5), a = (Math.atan2(z + .5, x + .5) / (Math.PI * 2) + 1) % 1; let c = null;
    const ring = (r0, depth, count, color, seed) => {
      const row = Math.floor((r - r0) / depth), n = Math.round(count * (1 + row * .12)), s = a * n + (row % 2) * .5, col = Math.floor(s), edge = Math.min(s - col, 1 - s + col) * Math.PI * 2 * r / n;
      return (r - r0) % depth < 1 || edge < .55 ? null : color(.86 + .26 * hash(col % n, row, 0, seed));
    };
    if (r < 98) c = pale(1);
    else if (r < 107) c = ring(98, 9, 56, dark, 1);
    else if (r < 147) { const ray = Math.abs(((a * 8) % 1 + 1) % 1 - .5) * 2, k = (r - 107) / 40; c = ring(107, 10, 52, ray > .42 + k * .5 ? red : warm, 2) }
    else if (r < 158) {
      const g = a * 6 + .5, near = Math.abs(g - Math.floor(g) - .5) / 6 * Math.PI * 2 * r, d = Math.abs(r - 152.5);
      c = near + d < 5 ? gems[Math.floor(g) % 6] : near + d < 7 ? pale(1.05) : ring(147, 11, 60, dark, 3);
    } else if (r < 172) c = ring(158, 7, 116, pale, 4);
    else {
      const i = Math.floor((x + R) / 32), j = Math.floor((z + R) / 32), key = `${i},${j}`, at = cache[key] ??= slabs(3000 + i * 13 + j * 57), s = at(x + R - i * 32 - 16, z + R - j * 32 - 16);
      c = s ? normal(s[2]) : null;
    }
    if (c) grid.set(x, -1, z, c); else if (hash(x, z, 1, 9) > .86) grid.set(x, -1, z, moss);
  }
  return { grid, options: { region: [[-R, -4, -R], [R, 3, R]] } };
}
