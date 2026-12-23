// Alberi, cespugli, siepi e fiori.
import { Grid, MATERIAL as M, hash, ink, mix, noise, pick, tones } from '../griglia.mjs';

const sway = base => (x, y) => Math.max(0, (y - base) / 60);

// Una chioma: tante palle di foglie, bucherellate sul bordo, più chiare in alto.
function canopy(grid, balls, colors, seed, holes = .5) {
  const t = colors.map(c => tones(c, M.leaf)), top = Math.max(...balls.map(b => b[1] + b[3])), low = Math.min(...balls.map(b => b[1] - b[3]));
  for (const [cx, cy, cz, r] of balls) {
    for (let y = Math.floor(cy - r); y <= cy + r; y++) for (let z = Math.floor(cz - r); z <= cz + r; z++) for (let x = Math.floor(cx - r); x <= cx + r; x++) {
      const d = Math.hypot(x + .5 - cx, (y + .5 - cy) * 1.15, z + .5 - cz) / r, n = noise(x, y, z, 4.5, seed);
      if (d + (n - .5) * .5 > .95 || (d > .72 && hash(x >> 1, y >> 1, z >> 1, seed) > 1 - holes * .55)) continue;
      const l = (y - low) / (top - low), k = noise(x, y, z, 7, seed + 1);
      grid.set(x, y, z, t[k > .6 ? 1 : k < .33 ? 2 : 0](.72 + .42 * l + .1 * (hash(x >> 1, y >> 1, z >> 1, seed + 2) - .5)));
    }
  }
}

function trunk(grid, h, r, seed, lean = 0) {
  const bark = tones('#6b4a2f', M.wood);
  for (let y = 0; y < h; y++) {
    const R = r * (1 - y / h * .35) + (y < 5 ? (5 - y) * .55 : 0), cx = lean * y / h * 5, cz = -lean * y / h * 3;
    for (let x = Math.floor(cx - R); x <= cx + R; x++) for (let z = Math.floor(cz - R); z <= cz + R; z++) {
      const d = Math.hypot(x + .5 - cx, z + .5 - cz), a = Math.atan2(z + .5 - cz, x + .5 - cx);
      if (d <= R + (y < 6 ? Math.cos(a * 5 + seed) * .9 : 0)) grid.set(x, y, z, bark(.84 + .3 * hash(Math.round(a * 3), y >> 3, 0, seed)));
    }
  }
}

export function tree(variant) {
  const seed = 40 + variant * 11, grid = new Grid([-30, 0, -30], [30, 92, 30]), lean = [0, 1, -1, .5][variant], h = [44, 40, 48, 36][variant];
  trunk(grid, h, [3.6, 3.2, 3.9, 3.3][variant], seed, lean);
  const cx = lean * 5, cz = -lean * 3, y = h + 6, colors = [['#4f8a3c', '#66a047', '#3d7434'], ['#5a9140', '#77aa4c', '#457a36'], ['#47803a', '#5c9643', '#366b31'], ['#6b9a41', '#8bb553', '#527f38']][variant];
  const balls = [[cx, y + 4, cz, 17]];
  for (let k = 0; k < 7; k++) { const a = k / 7 * Math.PI * 2 + variant, r = 10 + 4 * hash(k, 0, 0, seed); balls.push([cx + Math.cos(a) * r, y - 4 + 10 * hash(k, 1, 0, seed), cz + Math.sin(a) * r, 9.5 + 3 * hash(k, 2, 0, seed)]) }
  balls.push([cx + 3, y + 17, cz - 2, 11], [cx - 6, y + 14, cz + 4, 9]);
  for (let k = 0; k < 4; k++) { const a = k / 4 * Math.PI * 2 + .6 + variant; grid.line([cx * .6, h * .62, cz * .6], [cx + Math.cos(a) * 12, h + 4, cz + Math.sin(a) * 12], 2, ink('#5f422b', M.wood)) }
  canopy(grid, balls, colors, seed);
  if (variant === 1) for (const [x, Y, z] of balls.slice(1, 7).map(b => b)) for (let k = 0; k < 2; k++) { const a = hash(k, x | 0, z | 0, 5) * 6.28; grid.ellipsoid([x + Math.cos(a) * 9, Y - 4 + k * 5, z + Math.sin(a) * 9], [1.6, 1.6, 1.6], ink('#cf3b36', M.paint)) }
  return { grid, options: { sway: sway(30) } };
}

export function bush(variant) {
  const seed = 90 + variant * 7, grid = new Grid([-17, 0, -17], [17, 26, 17]);
  canopy(grid, [[0, 7, 0, 11], [-6, 6, 4, 8], [6, 7, 3, 8.5], [2, 6, -6, 8], [-3, 12, -2, 8]], [['#4d8639', '#639c45', '#3b7032'], ['#5b8d42', '#74a54d', '#46793a'], ['#47793a', '#5a9145', '#386530']][variant % 3], seed, .35);
  const petal = ink(['#e86a8a', '#f3efe4', '#e4b13e', '#b06bdc'][variant], M.leaf), before = grid.copy();
  before.each((x, y, z) => { if (y > 6 && !before.get(x, y + 1, z) && hash(x, y, z, seed) > .83) { grid.set(x, y + 1, z, petal); if (hash(x, z, y, seed) > .5) grid.set(x + 1, y + 1, z, petal) } });
  return { grid, options: { sway: (x, y) => y / 90 } };
}

export function hedge(variant) {
  const seed = 130 + variant, grid = new Grid([-17, 0, -17], [17, 30, 17]), t = tones('#46803a', M.leaf), t2 = tones('#5b9545', M.leaf);
  grid.box([-15, 0, -13], [15, 24, 13], (x, y, z) => { const e = Math.min(x + 15, 14 - x, z + 13, 12 - z, 23 - y); if (e < 1 + 2.2 * noise(x, y, z, 4, seed) - .8 && hash(x >> 1, y >> 1, z >> 1, seed) > .4) return 0; return (noise(x, y, z, 6, seed + 1) > .55 ? t2 : t)(.76 + y / 80 + .1 * hash(x >> 1, y >> 1, z >> 1, seed + 3)) });
  return { grid, options: { sway: (x, y) => y / 160 } };
}

// Un'aiuola fiorita bordata di pietra o di legno, larga e profonda quanto serve.
export function flowerBed(grid, x0, z0, x1, z1, y0, colors, seed, border = '#cfc5b0', borderMaterial = M.stone) {
  const b = tones(border, borderMaterial), g = tones('#4c8238', M.leaf);
  grid.box([x0, y0, z0], [x1, y0 + 7, z1], (x, y, z) => b(.92 + .14 * hash((x + z) >> 3, y >> 2, 0, seed)));
  grid.box([x0 + 2, y0 + 5, z0 + 2], [x1 - 2, y0 + 7, z1 - 2], ink('#5b432e', M.earth));
  for (let x = x0 + 2; x < x1 - 2; x++) for (let z = z0 + 2; z < z1 - 2; z++) {
    const h = 1 + Math.floor(4 * noise(x, 0, z, 3.2, seed) + 1.6 * hash(x, z, 0, seed)); grid.box([x, y0 + 7, z], [x + 1, y0 + 7 + h, z + 1], (X, y) => g(.76 + .1 * (y - y0 - 7)));
    if (hash(x, z, 4, seed) > .74) { const c = pick(colors, noise(x, 5, z, 6, seed + 1)); grid.set(x, y0 + 7 + h, z, ink(c, M.leaf)); if (hash(x, z, 6, seed) > .6) grid.set(x, y0 + 8 + h, z, ink(mix(c, '#ffffff', .3), M.leaf)) }
  }
}

export function planter(variant) {
  const grid = new Grid([-17, 0, -17], [17, 24, 17]);
  flowerBed(grid, -14, -14, 14, 14, 0, [['#ff8a4a', '#f4c542', '#f3efe4'], ['#e4576b', '#f3efe4', '#c46bdc']][variant % 2], 200 + variant, '#7a5535', M.wood);
  return { grid, options: { sway: (x, y) => Math.max(0, y - 7) / 80 } };
}
