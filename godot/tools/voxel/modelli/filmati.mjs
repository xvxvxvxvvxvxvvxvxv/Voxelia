// Quello che serve solo ai filmati: la Corona intera, la scheggia, i mattoni del cancello, e i due luoghi che il remake non ha ancora
// (sabbie di Khem e Picchi Gelidi), quel tanto che si vede in un'inquadratura.
import { Clumps, DYE, Grid, MATERIAL as M, dyed, hash, ink, noise, tones } from '../griglia.mjs';
import { pine, rock } from './bosco.mjs';

const TAU = Math.PI * 2, lamp = (x, y, z, radius, color, energy) => ({ at: [x, y, z], radius, color, energy });
const GOLD = tones('#e9a92a', M.gold), DEEP = tones('#b87f26', M.gold), LIGHT = tones('#ffc94a', M.gold), PEARL = ink('#f4eee2', M.bone), VELVET = tones('#8c1830', M.cloth);
const WALNUT = tones('#6a4a2a', M.wood), SAND = [tones('#e2bf7c', M.earth), tones('#d6b06a', M.earth), tones('#ecca8c', M.earth)], SANDSTONE = tones('#d2a765', M.stone), SNOW = [tones('#eef3f8', M.plaster), tones('#e0e9f3', M.plaster), tones('#f8fbfd', M.plaster)], ICE = tones('#9ed6ee', M.gem, .04);

// La Corona di Voxel com'era prima di spezzarsi: larga un metro e trenta. Ogni gemma è una parte, così può volar via da sola.
export function wholeCrown(gems) {
  const g = new Grid([-16, 0, -16], [16, 34, 16]), parts = {}, pivots = {}, R = 12.6;
  const ring = (y0, y1, r0, r1, fill) => { for (let y = y0; y < y1; y++) for (let z = -16; z < 16; z++) for (let x = -16; x < 16; x++) { const r = Math.hypot(x + .5, z + .5); if (r < r0 || r >= r1) continue; const v = fill(Math.atan2(z + .5, x + .5), y, r); if (v !== undefined) g.set(x, y, z, v) } };
  const off = (a, at) => Math.abs(Math.atan2(Math.sin(a - at), Math.cos(a - at)));
  ring(0, 8, R - 2.4, R, (a, y) => GOLD(.94 + .12 * hash(Math.round(a * 9), y >> 1, 0, 5)));
  ring(0, 1, R - 2.4, R + 1, () => DEEP(1)); ring(7, 9, R - 2.8, R + 1, () => DEEP(1.1));
  g.ellipsoid([0, 3, 0], [R - 2.2, 12, R - 2.2], (x, y, z) => y < 1 ? undefined : VELVET(.86 + .22 * hash(x >> 1, y >> 1, z >> 1, 8)));
  for (let k = 0; k < 6; k++) {
    const at = k * TAU / 6, between = at + TAU / 12;
    ring(9, 19, R - 2, R, (a, y) => off(a, at) * R <= 3.4 - ((y - 9) >> 1) * .62 ? ((y - 9) >> 1) & 1 ? GOLD(1) : LIGHT(1) : undefined);
    ring(9, 13, R - 2, R, (a, y) => off(a, between) * R <= 1.9 - ((y - 9) >> 1) * .6 ? GOLD(.96) : undefined);
    const bx = Math.round(Math.cos(between) * (R - 1)), bz = Math.round(Math.sin(between) * (R - 1)); g.box([bx - 1, 13, bz - 1], [bx + 1, 15, bz + 1], PEARL);
    for (let s = 0; s <= 24; s++) { const f = s / 24, r = 11 * (1 - f), x = Math.round(Math.cos(at) * r), y = Math.round(15 + Math.sin(f * Math.PI / 2) * 9), z = Math.round(Math.sin(at) * r); g.box([x - 1, y - 1, z - 1], [x + 1, y + 1, z + 1], s % 6 < 3 ? GOLD(1.02) : DEEP(1.06)) }
    const px = Math.round(Math.cos(at) * (R - 1)), pz = Math.round(Math.sin(at) * (R - 1)); g.box([px - 1, 19, pz - 1], [px + 1, 21, pz + 1], PEARL);
    ring(1, 7, R, R + 1, (a, y) => off(a, at) * R + Math.abs(y + .5 - 4) <= 3.8 ? DEEP(1.14) : undefined);
    const gem = new Grid([-16, 0, -16], [16, 34, 16]), t = tones(gems[k], M.gem, .1);
    for (let y = 1; y < 7; y++) for (let z = -16; z < 16; z++) for (let x = -16; x < 16; x++) { const r = Math.hypot(x + .5, z + .5), a = off(Math.atan2(z + .5, x + .5), at) * R; if (r >= R + 1 && r < R + 3 && a + Math.abs(y + .5 - 4) <= 3.1 - Math.max(0, r - R - 2)) gem.set(x, y, z, t(y > 4 ? 1.24 : y < 3 ? .8 : 1.04)) }
    parts[`g${k}`] = gem.trimmed(); pivots[`g${k}`] = [Math.cos(at) * (R + 2), 4, Math.sin(at) * (R + 2)];
  }
  g.ellipsoid([0, 25, 0], [3.4, 3.4, 3.4], (x, y) => y === 25 ? DEEP(1.1) : LIGHT(1)); g.box([-1, 28, -1], [1, 34, 1], LIGHT(1.04)); g.box([-3, 30, -1], [3, 32, 1], LIGHT(1.04));
  parts.all = g.trimmed(); pivots.all = [0, 0, 0];
  return { parts, pivots, height: 1.7 };
}

export function pedestal() {
  const g = new Grid([-17, 0, -17], [17, 18, 17]);
  g.box([-13, 0, -13], [13, 14, 13], (x, y, z) => WALNUT((Math.abs(x + .5) > 9 && Math.abs(z + .5) > 9 ? 1.12 : .84) + .16 * hash(x >> 2, y >> 3, z >> 2, 4)));
  g.box([-15, 0, -15], [15, 3, 15], (x, y) => WALNUT(y === 2 ? 1.2 : 1)); g.box([-14, 4, -14], [14, 5, 14], () => DEEP(1.02));
  g.box([-16, 14, -16], [16, 16, 16], (x, y, z) => Math.max(Math.abs(x + .5), Math.abs(z + .5)) > 14 ? GOLD(.96) : VELVET(.94 + .12 * hash(x >> 1, 0, z >> 1, 6)));
  return { grid: g };
}

// Una scheggia di cristallo: il colore lo mette chi la usa (la tinta «rarità»).
export function shard() {
  const g = new Grid([-6, 0, -6], [6, 24, 6]), t = dyed(DYE.rarity, M.gem, .24), core = ink('#ffffff', M.gem, .6);
  for (const [cx, cz, h, r, dx, dz] of [[0, 0, 22, 3.2, 1, 0], [-3, 1, 11, 1.8, -2, 1], [3, -2, 9, 1.6, 2, -1]]) for (let y = 0; y < h; y++) {
    const u = y / h, k = r * Math.min(1, (1 - u) * 2.2, .5 + u * 2), x0 = cx + dx * u, z0 = cz + dz * u;
    g.box([x0 - k, y, z0 - k], [x0 + k, y + 1, z0 + k], (x, Y, z) => r > 3 && y > 2 && y < 17 && Math.abs(x + .5 - x0) < 1 && z + .5 - z0 > k - 1.2 ? core : t(x - z > x0 - z0 ? 1.1 : .84));
  }
  return { grid: g };
}

const BRICKS = ['#a8503a', '#9a4632', '#b05a42', '#8e4030'];
export function brick(k) { const g = new Grid([-5, 0, -8], [5, 7, 8]), t = tones(BRICKS[k], M.stone), lime = tones('#c8bda6', M.plaster); g.box([-5, 0, -8], [5, 1, 8], lime(.92)); g.box([-5, 1, -8], [5, 7, -7], lime(.86)); g.box([-5, 1, -7], [5, 7, 8], (x, y, z) => t(.92 + .16 * hash(x >> 1, y >> 1, z >> 2, k))); return { grid: g } }
export function brickPile() { const g = new Grid([-22, 0, -16], [22, 26, 16]); let n = 0; for (const [y, list] of [[0, [[-14, -8], [-3, -8], [8, -8], [-14, 6], [-3, 6], [8, 6]]], [6, [[-11, -7], [0, -7], [-9, 6], [3, 5]]], [12, [[-6, -3], [4, 1]]]]) for (const [x, z] of list) g.box([x, y, z], [x + 10, y + 6, z + 13 > 16 ? 16 : z + 12], tones(BRICKS[n++ % 4], M.stone)(.92 + .1 * hash(x, y, z, 2))); return { grid: g } }

// ---- le sabbie di Khem
const wrap = v => v / 32 * TAU; // tutto quello che sta sul bordo si ripete ogni 32 voxel: le mattonelle combaciano
export function sand(k) {
  const g = new Grid([-16, -4, -16], [16, 4, 16]);
  for (let x = -16; x < 16; x++) for (let z = -16; z < 16; z++) {
    const wave = Math.sin(wrap(x + 3 * z) + 1.3 * Math.sin(wrap(z))), high = wave > .45 ? 2 : wave > -.35 ? 1 : 0;
    g.box([x, -4, z], [x + 1, 0, z + 1], SAND[1](.8)); g.box([x, 0, z], [x + 1, 1 + high, z + 1], SAND[noise(x + 40 * k, 0, z, 7, 3) > .6 ? 2 : 0](.92 + .06 * high));
  }
  return { grid: g };
}
export function dune(k) {
  const q = 4, clumps = new Clumps([-96, 0, -60], [96, 60, 60], q), grid = new Grid([0, 0, 0], [1, 1, 1]), H = [36, 24, 48][k];
  for (let X = -24; X < 24; X++) for (let Z = -15; Z < 15; Z++) { const u = X / 24, v = (Z + Math.sin(u * 3) * 3) / 15, h = H / q * Math.max(0, 1 - u * u - (v > 0 ? v * v * 2.4 : v * v)) * (.92 + .16 * noise(X, k, Z, 6, 9)); for (let Y = 0; Y < h; Y++) clumps.set(X, Y, Z, SAND[(X + Z * 2 + Y * 2 & 7) < 2 ? 1 : 0](.9 + .1 * Math.min(1, Y / 8))) }
  return { grid, clumps };
}
export function palm(k) {
  const g = new Grid([-34, 0, -34], [34, 96, 34]), bark = tones('#8a6238', M.wood), leaf = [tones('#5c8a3a', M.leaf), tones('#7aa348', M.leaf)], h = [70, 58][k], lean = [9, -12][k];
  for (let y = 0; y < h; y++) { const u = y / h, cx = Math.round(lean * u * u), r = 3.4 - 1.4 * u + (y % 6 < 2 ? .7 : 0); g.cylinder(cx, 0, y, y + 1, r, bark(y % 6 < 2 ? .78 : 1.02)) }
  for (let a = 0; a < 9; a++) { const at = a / 9 * TAU + k, reach = 24 + 5 * hash(a, k, 0, 2); for (let s = 0; s < reach; s++) { const u = s / reach, x = lean + Math.cos(at) * s, z = Math.sin(at) * s, y = h + 7 * Math.sin(u * 2.3) - 15 * u * u, w = u < .12 ? 1 : 3.2 * Math.sin(Math.min(1, u * 1.25) * Math.PI * .86) + .6; for (let e = -w; e <= w; e += .7) { const px = Math.round(x - Math.sin(at) * e), pz = Math.round(z + Math.cos(at) * e), py = Math.round(y - Math.abs(e) * .5); g.set(px, py, pz, leaf[(s >> 2) + a & 1](.8 + .36 * u)) } } }
  g.ellipsoid([lean, h - 1, 0], [4, 3, 4], bark(.7)); for (const [x, z] of [[4, 2], [-3, 4], [0, -5]]) g.ellipsoid([lean + x, h - 4, z], [2.2, 2.4, 2.2], ink('#7a4a24', M.wood));
  return { grid: g, options: { sway: (x, y) => Math.max(0, (y - h * .7) / 60) } };
}
export function column(k) {
  const g = new Grid([-14, 0, -14], [14, 84, 14]), h = [78, 40][k];
  g.box([-13, 0, -13], [13, 6, 13], (x, y, z) => SANDSTONE(.94 + .12 * hash(x >> 3, y >> 2, z >> 3, 1)));
  for (let y = 6; y < h; y++) g.box([-11, y, -11], [11, y + 1, 11], (x, Y, z) => { const a = Math.atan2(z + .5, x + .5), r = 8.6 + (Math.abs(Math.sin(a * 6)) > .5 ? .8 : 0); if (Math.hypot(x + .5, z + .5) > r || y > h - 9 && hash(x >> 2, y >> 2, z >> 2, k + 3) > (h - y) / 10) return undefined; const band = y % 24; return band < 2 ? tones('#2f6f8f', M.paint)(1) : band < 4 ? tones('#b8452f', M.paint)(1) : SANDSTONE(.9 + .16 * hash(Math.round(a * 4), y >> 3, 0, k)) });
  if (k === 0) g.box([-13, 74, -13], [13, 80, 13], (x, y, z) => hash(x >> 3, 0, z >> 3, 7) > .8 ? undefined : SANDSTONE(1.06));
  return { grid: g };
}
export function pyramid() {
  const q = 8, side = 26, clumps = new Clumps([-side * q, 0, -side * q], [side * q, (side + 2) * q, side * q], q);
  for (let Y = 0; Y < side; Y++) for (let X = -side + Y; X < side - Y; X++) for (let Z = -side + Y; Z < side - Y; Z++) if (Math.max(Math.abs(X + .5), Math.abs(Z + .5)) > side - Y - 2) clumps.set(X, Y, Z, Y > side - 5 ? tones('#f0c040', M.gold)(1) : SANDSTONE(.82 + .22 * hash(X >> 1, Y, Z >> 1, 2)));
  return { grid: new Grid([0, 0, 0], [1, 1, 1]), clumps };
}

// ---- i Picchi Gelidi
export function snow(k) {
  const g = new Grid([-16, -4, -16], [16, 4, 16]);
  for (let x = -16; x < 16; x++) for (let z = -16; z < 16; z++) {
    const inside = Math.min(x + 16, 15 - x, z + 16, 15 - z) > 1, n = noise(x, k, z, 9, 12), high = inside && n > .56 ? n > .68 ? 2 : 1 : 0;
    g.box([x, -4, z], [x + 1, 0, z + 1], SNOW[1](.9)); g.box([x, 0, z], [x + 1, 1 + high, z + 1], SNOW[high === 2 ? 2 : n < .36 ? 1 : 0](1));
  }
  return { grid: g };
}
// La neve sta su tutto quello che guarda in alto.
const snowed = (made, seed) => { const { clumps } = made; clumps.recolor((x, y, z, v, before) => !before.get(x, y + 1, z) && hash(x, y, z, seed) > .12 ? SNOW[hash(x, z, y, seed) > .5 ? 0 : 2](1) : undefined); return made };
export const snowPine = k => snowed(pine(k), 5 + k);
export const snowRock = k => { const made = rock(k); return made.clumps ? snowed(made, 9 + k) : made };
export function ice(k) {
  const g = new Grid([-18, 0, -18], [18, 60, 18]);
  for (const [x, z, X, Z, h, r] of [[[0, 0, 3, -2, 54, 6], [8, 5, 14, 9, 30, 4], [-8, 5, -14, 8, 24, 4], [-3, -9, -6, -14, 20, 3.4]], [[0, 0, -4, 2, 34, 5], [7, -4, 13, -6, 22, 4], [-7, -3, -12, -7, 16, 3]]][k]) for (let y = 0; y < h; y++) { const u = y / h, w = r * Math.min(1, (1 - u) * 2.6), cx = x + (X - x) * u, cz = z + (Z - z) * u; g.box([cx - w, y, cz - w], [cx + w, y + 1, cz + w], (a, Y, b) => ICE(a + .5 - cx > b + .5 - cz ? .8 : 1.14)) }
  for (let x = -16; x < 16; x++) for (let z = -16; z < 16; z++) { const d = Math.hypot(x + .5, z + .5) / 15; if (d < 1) g.box([x, 0, z], [x + 1, Math.round(5 * (1 - d * d) + noise(x, 0, z, 5, k)), z + 1], SNOW[0](1)) }
  return { grid: g };
}
export function mountain(k) {
  const q = 16, w = 26, H = [34, 26, 30][k], clumps = new Clumps([-w * q, 0, -w * q], [w * q, (H + 3) * q, w * q], q), stone = tones('#6d7d92', M.stone);
  for (let X = -w; X < w; X++) for (let Z = -w; Z < w; Z++) { const d = Math.hypot(X * (k === 1 ? .8 : 1), Z) / w, h = H * Math.max(0, 1 - d) ** 1.15 * (.72 + .56 * noise(X, k, Z, 7, 30 + k)); for (let Y = 0; Y < h; Y++) if (Y > h - 4) clumps.set(X, Y, Z, Y > H * .34 + 6 * noise(X, 0, Z, 5, 8) || Y > h - 1 && hash(X, Y, Z, k) > .5 ? SNOW[hash(X, Y, Z, 2) > .6 ? 1 : 0](1) : stone(.86 + .24 * hash(X >> 1, Y, Z >> 1, k))) }
  return { grid: new Grid([0, 0, 0], [1, 1, 1]), clumps };
}
