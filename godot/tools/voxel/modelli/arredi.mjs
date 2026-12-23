// Gli arredi delle città: fontana, banchi del mercato, lampioni, panchine, pozzi, casse…
import { Grid, MATERIAL as M, hash, ink, light, mix, noise, pick, tones } from '../griglia.mjs';
import { flowerBed } from './natura.mjs';

const WOOD = tones('#7a5535', M.wood), DARK = tones('#4b3423', M.wood), IRON = tones('#34363e', M.metal), GOLD = tones('#eeb040', M.gold), WATER = ink('#4a9be0', M.water), FALL = ink('#cfeaf8', M.water, .06);
const GEMS = ['#c0263a', '#1f9d63', '#7a3fc4', '#e0922a', '#d9ecf4', '#2a62c8'];
const planks = (t, seed, w = 5) => (x, y, z) => t((x + 100 * w) % w === 0 ? .66 : .88 + .24 * hash(Math.floor(x / w), 0, z >> 6, seed));

// La Corona della fontana, che dice a chi appartiene la piazza.
function crown(grid, cx, y, cz, r) {
  grid.cylinder(cx, cz, y, y + 5, r, (x, Y, z) => Math.hypot(x + .5 - cx, z + .5 - cz) > r - 2.2 ? GOLD(Y === y || Y === y + 4 ? 1.1 : .94) : undefined);
  for (let k = 0; k < 6; k++) {
    const a = k / 6 * Math.PI * 2 + Math.PI / 6, x = cx + Math.cos(a) * (r - 1), z = cz + Math.sin(a) * (r - 1);
    grid.box([x - 1.5, y + 5, z - 1.5], [x + 1.5, y + 9, z + 1.5], GOLD(1)); grid.box([x - 1, y + 9, z - 1], [x + 1, y + 12, z + 1], ink(GEMS[k], M.gem, .12));
    const b = a + Math.PI / 6; grid.box([cx + Math.cos(b) * (r - 1) - 1, y + 5, cz + Math.sin(b) * (r - 1) - 1], [cx + Math.cos(b) * (r - 1) + 1, y + 7, cz + Math.sin(b) * (r - 1) + 1], GOLD(.9));
  }
}

export function fountain() {
  const grid = new Grid([-98, -4, -98], [98, 122, 98]), stone = tones('#ddd5c4', M.stone), dark = tones('#a89f8e', M.stone), oct = (x, z) => { x = Math.abs(x + .5); z = Math.abs(z + .5); return Math.max(x, z, (x + z) * .7071) };
  const wrap = (x, z) => Math.round((Math.atan2(z + .5, x + .5) + Math.PI) * 24);
  for (let x = -98; x < 98; x++) for (let z = -98; z < 98; z++) {
    const r = oct(x, z), a = wrap(x, z), joint = (w, s = 0) => ((a + s) % w + w) % w === 0;
    if (r < 96) grid.box([x, -1, z], [x + 1, 4, z + 1], (X, y) => (r > 94.5 || joint(19)) && y === 3 ? dark(.92) : stone(.9 + .12 * hash(Math.floor(a / 19), 1, 0, 3)));
    if (r < 86) grid.box([x, 4, z], [x + 1, 8, z + 1], (X, y) => joint(17, 8) && y === 7 ? dark(.92) : stone(.95 + .1 * hash(Math.floor((a + 8) / 17), 2, 0, 3)));
    if (r < 80 && r >= 68) { const cap = r >= 66; grid.box([x, 8, z], [x + 1, 22, z + 1], (X, y) => r >= 78 && y < 19 ? (joint(15, y > 13 ? 7 : 0) || y === 13 ? dark(.84) : stone(.88 + .14 * hash(Math.floor((a + (y > 13 ? 7 : 0)) / 15), y > 13 ? 1 : 0, 0, 7))) : cap ? stone(joint(21) ? .86 : 1.04) : 0); if (r >= 78 && r < 80) grid.box([x, 8, z], [x + 1, 10, z + 1], dark(.95)) }
    if (r < 68) { grid.box([x, 8, z], [x + 1, 10, z + 1], ink(pick(['#2f6f9d', '#397fb0', '#2a638f', '#3f8dba'], hash(x >> 2, z >> 2, 0, 3)), M.stone)); grid.box([x, 10, z], [x + 1, 17, z + 1], WATER) }
  }
  // Il piede, la coppa grande, la coppa piccola.
  const ribs = (x, y, z) => stone((Math.round(Math.atan2(z + .5, x + .5) * 5.1) & 1) ? .88 : 1.02);
  grid.cylinder(0, 0, 8, 22, y => 17 - (y > 17 ? 2 : 0), ribs); grid.cylinder(0, 0, 22, 44, y => 8 + Math.abs(y - 33) * .28, ribs);
  grid.cylinder(0, 0, 44, 56, y => 14 + (y - 44) * 2.1, (x, y, z) => { const d = Math.hypot(x + .5, z + .5); return y > 47 && d < 12 + (y - 47) * 2.1 ? 0 : stone(y > 53 ? 1.06 : (Math.round(Math.atan2(z + .5, x + .5) * 9) & 1) ? .9 : 1) });
  grid.cylinder(0, 0, 49, 54, y => 11 + (y - 47) * 2.05, (x, y, z, old) => old ? undefined : WATER);
  grid.cylinder(0, 0, 47, 78, y => 5 + Math.abs(y - 64) * .12, ribs);
  grid.cylinder(0, 0, 76, 84, y => 6 + (y - 76) * 1.6, (x, y, z) => { const d = Math.hypot(x + .5, z + .5); return y > 78 && d < 5 + (y - 78) * 1.6 ? 0 : stone(y > 81 ? 1.06 : 1) });
  grid.cylinder(0, 0, 79, 83, y => 4.5 + (y - 78) * 1.55, (x, y, z, old) => old ? undefined : WATER);
  grid.cylinder(0, 0, 78, 94, 3.4, ribs); crown(grid, 0, 94, 0, 9);
  // I veli d'acqua: otto dalla coppa grande, quattro da quella piccola.
  const jet = (a, r0, y0, r1, y1, w) => { for (let t = 0; t <= 1; t += .012) { const r = r0 + (r1 - r0) * t, y = y0 + (y1 - y0) * t * t, x = Math.cos(a) * r, z = Math.sin(a) * r; grid.box([x - w / 2, y, z - w / 2], [x + w / 2, y + 2, z + w / 2], (X, Y, Z, old) => old && old !== WATER ? undefined : FALL) } };
  for (let k = 0; k < 8; k++) jet(k * Math.PI / 4, 36, 55, 47, 17, 3); for (let k = 0; k < 4; k++) jet(k * Math.PI / 2 + Math.PI / 4, 16, 83, 24, 54, 2);
  // Quattro fioriere negli angoli, come nell'originale.
  for (const [sx, sz] of [[-1, -1], [1, -1], [1, 1], [-1, 1]]) {
    const cx = sx * 82, cz = sz * 82; grid.box([cx - 14, -1, cz - 14], [cx + 14, 5, cz + 14], stone(.92)); flowerBed(grid, cx - 12, cz - 12, cx + 12, cz + 12, 5, ['#e4576b', '#f3efe4', '#b76ad6', '#f4c542'], 60 + sx + sz * 3, '#d8d0bf');
    grid.cylinder(cx, cz, 5, 34, 2.6, stone(.95)); grid.box([cx - 4, 34, cz - 4], [cx + 4, 36, cz + 4], stone(1.05)); grid.ellipsoid([cx, 40, cz], [4.6, 4.6, 4.6], GOLD(1));
  }
  return { grid, options: { sway: null }, lights: [{ at: [0, 40, 0], radius: 6, color: '#8fd0ff', energy: .5 }] };
}

// Un banco lungo tre caselle, con una tenda a strisce per ogni merce, come nell'originale.
const GOODS = {
  fruit: { awning: '#c0392b', draw: (g, x) => heap(g, x, ['#d03a2a', '#f39c12', '#6ab83a'], 3) },
  flowers: { awning: '#e86a8a', draw: (g, x) => { for (const [k, c] of ['#e0304a', '#f5c342', '#c46bff', '#fff6ee', '#ff8a4a', '#e86a8a'].entries()) { const X = x + 4 + (k % 3) * 9, Z = -5 + Math.floor(k / 3) * 9; g.cylinder(X + 2, Z + 2, 19, 25, 2.6, tones('#a8b2ba', M.metal)(.95)); g.cylinder(X + 2, Z + 2, 25, 28, 3, tones('#4c8238', M.leaf)(.95)); g.ellipsoid([X + 2, 30, Z + 2], [3.4, 2.8, 3.4], (a, y, b) => hash(a, y, b, k) > .3 ? ink(hash(a, y, b, 3) > .8 ? mix(c, '#ffffff', .4) : c, M.leaf) : undefined) } } },
  cloth: { awning: '#27ae60', draw: (g, x) => { for (const [k, c] of ['#c0392b', '#2980b9', '#f5c342', '#8a3a6a', '#e9dfc8'].entries()) { const X = x + 3 + k * 5; g.box([X, 19, -6], [X + 4, 24 + (k % 2) * 2, 9], tones(c, M.cloth)(1)); g.box([X, 19, 6], [X + 4, 23, 7], tones(c, M.cloth)(.8)) } } },
  bread: { awning: '#c8783a', cream: '#f4e4c0', draw: (g, x) => { for (let k = 0; k < 6; k++) { const X = x + 6 + (k % 3) * 8.5, Z = -3 + Math.floor(k / 3) * 8, t = tones('#d8a04e', M.paint); g.ellipsoid([X, 20.5, Z], [k % 2 ? 4.4 : 3.6, 2.8, 3.2], (a, y, b) => t(y < 20 ? .8 : (a + b) % 4 === 0 && y > 21 ? 1.22 : 1)) } } },
  jars: { awning: '#8a3a6a', draw: (g, x) => { for (let k = 0; k < 8; k++) { const X = x + 5 + (k % 4) * 7, Z = -4 + Math.floor(k / 4) * 8, c = ['#b8603a', '#9a4a2a', '#cf8a4a'][k % 3], t = tones(c, M.tile); g.cylinder(X, Z, 19, 26, y => 2.6 - Math.abs(y - 22) * .25, (a, y) => t(y === 22 ? 1.2 : .96)); g.cylinder(X, Z, 26, 27, 2, t(1.1)) } } },
  fish: { awning: '#2980b9', draw: (g, x) => { g.box([x + 2, 19, -7], [x + 30, 21, 10], (a, y, b) => ink(hash(a, y, b, 1) > .6 ? '#eef6fa' : '#d3e4ee', M.gem)); for (let k = 0; k < 6; k++) { const X = x + 5 + (k % 3) * 9, Z = -4 + Math.floor(k / 3) * 8, t = tones(k % 2 ? '#7f9db8' : '#c98a7a', M.metal); g.box([X, 21, Z], [X + 6, 23, Z + 3], t(1)); g.box([X + 6, 21, Z - 1], [X + 8, 23, Z + 4], t(.85)); g.set(X, 22, Z + 3, ink('#22252b', M.paint)) } } },
};
function heap(g, x, colors, rows) {
  colors.forEach((c, k) => { const X = x + 2 + k * 9.5, t = tones(c, M.paint); g.box([X, 19, -7], [X + 9, 22, 10], WOOD(.8)); g.box([X + 1, 20, -6], [X + 8, 22, 9], 0); for (let i = 0; i < 2; i++) for (let j = 0; j < 4; j++) for (let h = 0; h < 2; h++) { if (h && (i + j) % 2) continue; const cx = X + 2.6 + i * 3.8, cz = -4 + j * 4, cy = 21.6 + h * 2.4; g.ellipsoid([cx, cy, cz], [2, 2, 2], (a, y) => t(y > cy ? 1.08 : .92)); g.set(Math.floor(cx), Math.round(cy + 1.6), Math.floor(cz), ink('#5a4020', M.wood)) } }); void rows;
}

const sag = z => 52 - Math.floor((z + 19) / 39 * 11) - Math.round(2 * Math.sin((z + 19) / 39 * Math.PI));

export function stall(goods, back) {
  const grid = new Grid([-50, 0, -24], [50, 62, 24]);
  for (const x of [-46, -16, 14, 44]) for (const z of [-13, 12]) { grid.box([x, 0, z], [x + 3, z < 0 ? 50 : 42, z + 3], DARK(1.05)); grid.box([x - 1, 0, z - 1], [x + 4, 2, z + 4], DARK(.85)) }
  grid.box([-46, 4, -11], [47, 17, 13], (x, y, z) => y === 10 && (z === -11 || z === 12) ? WOOD(.62) : planks(WOOD, 4, 7)(x, y, z)); grid.box([-48, 17, -13], [49, 19, 15], planks(tones('#96693f', M.wood), 6, 9));
  goods.forEach((name, k) => { const g = GOODS[name], x0 = -47 + k * 32; g.draw(grid, x0);
    const main = tones(g.awning, M.cloth), cream = tones(g.cream ?? '#f4f0e0', M.cloth);
    for (let x = x0 - 1; x < x0 + 31; x++) { const s = Math.floor((x - x0 + 1) / 6.4) % 2 ? cream : main;
      for (let z = -19; z < 20; z++) { const y = sag(z); grid.box([x, Math.min(y, sag(z + 1) + 1), z], [x + 1, y + 1, z + 1], s(1)); if (z % 13 === 0) grid.box([x, sag(z + 1) - 1, z], [x + 1, Math.min(y, sag(z + 1) + 1), z + 1], DARK(1)) }
      const drop = 3 + (Math.floor((x - x0 + 1) / 3.2) % 2 ? 1 : 2); for (let y = 41 - drop; y < 41; y++) grid.set(x, y, 20, s(.92)); for (let y = 52 - drop; y < 52; y++) grid.set(x, y, -20, s(.92)) }
  });
  // Dietro: casse e un sacco.
  for (const [x, z, n] of [[-40, 15, 0], [30, 15, 1]]) { void z; grid.stamp(crate(n).grid, x + 6, 0, back ? -18 : 18) }
  return { grid, options: { sway: (x, y, z, k) => k.material === M.cloth && y < 44 ? .12 : 0 } };
}

export function crate(variant) {
  const grid = new Grid([-12, 0, -12], [12, 24, 12]), t = tones(['#a07a4a', '#94704a', '#ab8452'][variant % 3], M.wood);
  grid.box([-10, 0, -10], [10, 20, 10], (x, y, z) => { const e = [Math.min(x + 10, 9 - x), Math.min(y, 19 - y), Math.min(z + 10, 9 - z)].sort((a, b) => a - b); return e[1] < 3 ? t(.78) : (x + z + 40) % 5 === 0 ? t(.66) : t(.95 + .14 * hash(Math.floor((x + z + 40) / 5), 0, 0, variant)) });
  for (const [axis, s] of [[0, -10], [0, 9], [2, -10], [2, 9], [1, 19]]) for (let a = -7; a < 7; a++) for (let b = 3; b < 17; b++) { const p = axis === 0 ? [s, b, a] : axis === 2 ? [a, b, s] : [a, s, b - 10]; const inner = axis === 1 ? Math.abs(p[2]) < 7 : true; if (inner) grid.set(...p, 0) }
  return { grid };
}

export function barrel(variant) {
  const grid = new Grid([-12, 0, -12], [12, 26, 12]), t = tones('#8a5a30', M.wood), r = y => 8.4 + 1.9 * Math.sin((y + 1) / 24 * Math.PI);
  grid.cylinder(0, 0, 0, 23, r, (x, y, z) => { const a = Math.round((Math.atan2(z + .5, x + .5) + Math.PI) * 3.2); return [4, 5, 17, 18].includes(y) ? IRON(1) : t(.84 + .3 * hash(a, 0, 0, variant)) });
  grid.cylinder(0, 0, 21, 23, 7.2, (x, y) => y === 22 ? 0 : t(.8)); return { grid };
}

export function lamp() {
  const grid = new Grid([-9, 0, -9], [9, 66, 9]), stone = tones('#9a9287', M.stone);
  grid.box([-6, 0, -6], [6, 3, 6], stone(.9)); grid.box([-4, 3, -4], [4, 8, 4], stone(1.05)); grid.box([-1, 8, -1], [1, 46, 1], IRON(1)); grid.box([-2, 8, -2], [2, 11, 2], IRON(.85)); grid.box([-2, 28, -2], [2, 30, 2], GOLD(.9));
  grid.box([-3, 44, -3], [3, 46, 3], IRON(1)); grid.box([-4, 46, -4], [4, 57, 4], (x, y, z) => { const e = (x === -4 || x === 3 ? 1 : 0) + (z === -4 || z === 3 ? 1 : 0); return e === 2 || y === 46 || y === 56 || (e && y === 51) ? IRON(1) : ink('#ffd78a', M.gem, .4) });
  grid.box([-5, 57, -5], [5, 58, 5], IRON(1)); grid.box([-4, 58, -4], [4, 60, 4], IRON(.9)); grid.box([-2, 60, -2], [2, 62, 2], IRON(.9)); grid.box([-1, 62, -1], [1, 65, 1], GOLD(1));
  return { grid, lights: [{ at: [0, 51, 0], radius: 7, color: '#ffc877', energy: 1.2 }] };
}

export function bench() {
  const grid = new Grid([-18, 0, -9], [18, 24, 9]), p = tones('#8f653e', M.wood);
  for (const x of [-14, 11]) { grid.box([x, 0, -5], [x + 3, 9, -2], IRON(1)); grid.box([x, 0, 4], [x + 3, 9, 6], IRON(1)); grid.box([x, 8, -5], [x + 3, 9, 6], IRON(1)); grid.box([x, 9, -6], [x + 3, 21, -4], IRON(1)) }
  for (const z of [-3, 1, 5]) grid.box([-17, 9, z], [17, 11, z + 3], p(.94 + .06 * z / 5)); for (const y of [13, 17]) grid.box([-17, y, -4], [17, y + 3, -2], p(y === 13 ? .9 : 1.04));
  return { grid };
}

export function well() {
  const grid = new Grid([-18, -4, -18], [18, 66, 18]), t = tones('#8f8a80', M.stone);
  grid.cylinder(0, 0, 0, 18, 14, (x, y, z) => { const d = Math.hypot(x + .5, z + .5), a = Math.round((Math.atan2(z + .5, x + .5) + Math.PI) * 14), row = y / 5 | 0; if (d < 10) return y < 9 ? WATER : 0; return y > 15 ? t(1.1) : (y % 5 === 4 || (a + row * 5) % 10 === 0) ? t(.66) : t(.86 + .24 * hash((a + row * 5) / 10 | 0, row, 0, 5)) });
  for (const x of [-14, 11]) grid.box([x, 14, -2], [x + 3, 48, 2], DARK(1.05)); grid.box([-14, 40, -1], [14, 42, 1], DARK(.9)); grid.box([-1, 20, 0], [0, 40, 1], ink('#c9b48a', M.cloth)); grid.cylinder(0, 0, 18, 25, 3.6, (x, y) => y === 21 ? IRON(1) : WOOD(1));
  const roof = tones('#a8402f', M.tile); for (let z = -17; z < 17; z++) { const y = 60 - Math.floor(Math.abs(z + .5) / 3) * 2; for (let x = -18; x < 18; x++) for (let Y = y - 2; Y <= y; Y++) grid.set(x, Y, z, roof((x + 18 + (Math.abs(z + .5) / 3 | 0) * 3) % 6 === 0 ? .7 : .88 + .24 * hash((x + 18 + (Math.abs(z + .5) / 3 | 0) * 3) / 6 | 0, Math.abs(z + .5) / 3 | 0, 0, 2))) }
  return { grid };
}

export function statue(variant) {
  const grid = new Grid([-16, 0, -16], [16, 82, 16]), t = tones('#d6d1c4', M.stone), s = tones('#e6e2d6', M.stone);
  grid.box([-14, 0, -14], [14, 4, 14], t(.86)); grid.box([-12, 4, -12], [12, 20, 12], (x, y) => t(y === 4 || y === 19 ? 1.06 : .95)); grid.box([-13, 20, -13], [13, 23, 13], t(1.05)); grid.box([-6, 9, 12], [6, 16, 13], GOLD(.95));
  // Un re con la spada piantata a terra.
  grid.box([-5, 23, -4], [5, 40, 4], (x, y) => s((x + y * 0) % 3 === 0 ? .88 : 1)); grid.box([-6, 40, -4], [6, 54, 4], s(1)); grid.box([-9, 40, -3], [-6, 53, 3], s(.94)); grid.box([6, 40, -3], [9, 53, 3], s(.94)); grid.box([-7, 23, -6], [7, 50, -4], s(.9));
  grid.box([-4, 55, -4], [4, 63, 4], s(1.04)); grid.box([-3, 55, 4], [3, 58, 5], s(.92)); grid.box([-5, 63, -5], [5, 65, 5], GOLD(1)); for (const x of [-5, -1, 3]) for (const z of [-5, 3]) grid.box([x, 65, z], [x + 2, 68, z + 2], GOLD(1.05));
  grid.box([-1, 24, 6], [1, 46, 7], tones('#c7ccd2', M.metal)(1)); grid.box([-4, 44, 5], [4, 46, 8], GOLD(1)); grid.box([-1, 46, 5], [1, 51, 8], GOLD(.85)); grid.box([-8, 44, 3], [-2, 48, 7], s(.96)); grid.box([2, 44, 3], [8, 48, 7], s(.96)); void variant;
  return { grid };
}

export function board() {
  const grid = new Grid([-18, 0, -8], [18, 58, 8]);
  for (const x of [-15, 12]) grid.box([x, 0, -2], [x + 3, 46, 1], DARK(1.05)); grid.box([-14, 14, -1], [14, 40, 1], planks(WOOD, 3, 6)); grid.box([-16, 40, -2], [16, 42, 2], DARK(1));
  for (let z = -6; z < 6; z++) grid.box([-18, 48 - Math.floor(Math.abs(z + .5)), z], [18, 50 - Math.floor(Math.abs(z + .5)), z + 1], tones('#8a4a34', M.tile)(z & 1 ? .9 : 1.05));
  for (const [x, y, w, h, c] of [[-12, 24, 9, 12, '#f1e6cb'], [-1, 27, 7, 9, '#f6eeda'], [7, 20, 6, 14, '#e8d6b0'], [-10, 16, 7, 6, '#efe2c4']]) { grid.box([x, y, 1], [x + w, y + h, 2], ink(c, M.cloth)); for (let r = y + 2; r < y + h - 2; r += 2) grid.box([x + 1, r, 2 - 1], [x + w - 1 - (r % 3), r + 1, 2], ink('#7b6a55', M.cloth)); grid.set(x + (w >> 1), y + h - 1, 2, ink('#c0392b', M.metal)) }
  return { grid };
}


export function hay() { const grid = new Grid([-16, 0, -14], [16, 26, 14]), t = tones('#d8b84a', M.grass); grid.box([-14, 0, -11], [14, 18, 11], (x, y, z) => { const e = Math.min(x + 14, 13 - x, z + 11, 10 - z, 17 - y); return e === 0 && hash(x, y, z, 3) > .55 ? 0 : [-7, 6].includes(x) && e < 2 ? ink('#8a6a30', M.cloth) : t(.84 + .3 * hash(x >> 2, y, z >> 1, 1)) }); grid.box([-10, 18, -8], [10, 23, 8], (x, y, z) => hash(x, y, z, 6) > .8 ? 0 : t(.9 + .25 * hash(x >> 1, y, z >> 2, 7))); return { grid } }

export function grave(variant) { const grid = new Grid([-10, 0, -14], [10, 28, 14]), t = tones('#8f939b', M.stone); grid.box([-9, 0, -7], [9, 3, -1], t(.85)); grid.box([-7, 3, -6], [7, 20, -2], (x, y) => { const c = Math.abs(x + .5); return y > 13 && c > 7 - (y - 13) * .8 ? 0 : t(noise(x, y, 0, 5, variant) > .7 ? .8 : .98) }); grid.box([-4, 14, -2], [4, 15, -1], t(.7)); grid.box([-1, 9, -2], [1, 17, -1], t(.7)); grid.box([-7, 0, -1], [7, 1, 13], tones('#6b5138', M.earth)(1.05)); return { grid } }

// Le mura della città, a tratti di una casella (lungo x, il fuori verso nord) e la torre d'angolo.
export function wall(variant) {
  const grid = new Grid([-16, 0, -18], [16, 104, 18]), t = tones('#8d8f98', M.stone), c = tones('#a9aab0', M.stone);
  const bricks = (a, y) => { const row = Math.floor(y / 7), s = a + 160 + (row % 2) * 8, col = Math.floor(s / 16); return y % 7 === 6 || s % 16 === 0 ? t(.66) : t(.86 + .24 * hash(col % 2 + variant * 9, row, 0, 8)) };
  grid.box([-16, 0, -13], [16, 80, 13], (x, y, z) => bricks(x, y) ?? z); grid.box([-16, 0, -15], [16, 10, 15], (x, y) => bricks(x + 4, y)); grid.box([-16, 76, -15], [16, 80, 15], c(.95)); grid.box([-16, 80, -15], [16, 88, -10], c(.88)); grid.box([-16, 80, 11], [16, 86, 15], c(.88));
  for (const x of [-16, 0]) grid.box([x + 2, 88, -15], [x + 12, 97, -10], (X, y) => bricks(X, y)); if (variant === 1) grid.box([-2, 34, 13], [2, 52, 14], ink('#2b2c33', M.stone));
  return { grid };
}
export function tower() {
  const grid = new Grid([-34, 0, -34], [34, 220, 34]), t = tones('#8d8f98', M.stone), c = tones('#a9aab0', M.stone);
  grid.cylinder(0, 0, 0, 116, y => y < 12 ? 27 : 24, (x, y, z) => { const a = Math.round((Math.atan2(z + .5, x + .5) + 4) * 24), row = Math.floor(y / 7), s = a + (row % 2) * 8; return y % 7 === 6 || s % 16 === 0 ? t(.66) : t(.86 + .24 * hash(Math.floor(s / 16), row, 0, 12)) }); grid.cylinder(0, 0, 112, 118, 28, c(.95));
  const r = tones('#5a6f96', M.tile); for (let y = 0; y < 64; y += 4) { const R = 30 * (1 - y / 66); grid.cylinder(0, 0, 118 + y, 122 + y, R, (x, Y, z) => r(.84 + .3 * hash(Math.floor((Math.atan2(z, x) + 4) * R / 6 + (y / 4 % 2) * .5), y, 0, 4))) } grid.cylinder(0, 0, 180, 190, 1.4, GOLD(1)); return { grid };
}
export function flag() { const grid = new Grid([-4, 0, -4], [30, 90, 4]), t = tones('#2a5a9a', M.cloth); grid.box([-1, 0, -1], [1, 84, 1], DARK(1.1)); grid.ellipsoid([0, 85, 0], [2.5, 2.5, 2.5], GOLD(1)); for (let x = 1; x < 27; x++) for (let y = 58; y < 80; y++) if (x < 22 || Math.abs(y - 69) > (x - 22) * 2) grid.set(x, y, Math.round(Math.sin(x / 5) * 1.4), y > 66 && y < 72 ? GOLD(1) : t(1)); return { grid, options: { sway: (x, y, z, k) => k.material === M.cloth || k.material === M.gold ? Math.max(0, x / 60) : 0 } } }
void light;
