// La Foresta di Elmwood: alberi, rocce, rovine e tutto quello che ci hanno lasciato i cacciatori e i goblin.
// Se ne vedono centinaia insieme: le chiome e le rocce sono fatte a ciuffi di 3-4 voxel (Clumps), che diventano facce grandi.
// La grana da 5 cm la dà comunque lo shader.
import { Clumps, Grid, MATERIAL as M, hash, ink, noise, tones } from '../griglia.mjs';

const lamp = (x, y, z, radius, color, energy) => ({ at: [x, y, z], radius, color, energy }); // il posto in voxel
const TAU = Math.PI * 2;
const BARK = tones('#5f422b', M.wood), DARK_BARK = tones('#4a3322', M.wood), PALE_BARK = tones('#e6e0d2', M.wood), WOOD = tones('#7a5535', M.wood), OLD = tones('#5a432e', M.wood), CUT_WOOD = tones('#c8a070', M.wood);
const STONE = tones('#86857b', M.stone), RUIN = tones('#98958a', M.stone), MOSS = tones('#55783a', M.leaf), BONE = tones('#e6dfca', M.bone), ROPE = tones('#b79a62', M.cloth);
const sway = (base, slow) => (x, y, z, k) => k.material === M.leaf ? Math.max(0, (y - base) / slow) : 0;

// Una chioma a ciuffi: `q` è il lato di un ciuffo. Torna la griglia larga. Più scura e più rada in basso, più chiara dove arriva il sole.
function crown(grid, balls, colors, seed, q = 4) {
  const t = colors.map(c => tones(c, M.leaf)), top = Math.max(...balls.map(b => b[1] + b[3])), low = Math.min(...balls.map(b => b[1] - b[3]));
  const clumps = new Clumps(grid.min, grid.max, q), { min, max } = clumps;
  for (let Y = min[1]; Y < max[1]; Y++) for (let Z = min[2]; Z < max[2]; Z++) for (let X = min[0]; X < max[0]; X++) {
    const x = (X + .5) * q, y = (Y + .5) * q, z = (Z + .5) * q, rough = (hash(X, Y, Z, seed) - .5) * .34;
    if (!balls.some(([a, b, c, r, flat = 1.15]) => Math.hypot(x - a, (y - b) * flat, z - c) / r + rough < .95)) continue;
    const l = (y - low) / (top - low), k = noise(x, y, z, 9, seed + 1), band = Math.round(l * 5) / 5;
    clumps.set(X, Y, Z, t[k > .6 ? 1 : k < .36 ? 2 : 0](.7 + .42 * band));
  }
  return clumps.bury(grid);
}

// Il tronco si allarga in basso in poche radici grosse. `lean` lo piega un poco.
function trunk(grid, h, r, seed, bark, lean = 0, roots = 4) {
  for (let y = 0; y < h; y++) {
    const R = r * (1 - y / h * .35), cx = Math.round(lean * y / h * 5), cz = Math.round(-lean * y / h * 3);
    grid.cylinder(cx, cz, y, y + 1, R, (x, Y, z) => bark(.84 + .3 * hash(Math.round(Math.atan2(z - cz, x - cx) * 1.6), y >> 3, 0, seed)));
  }
  for (let k = 0; k < roots; k++) { const a = k / roots * TAU + seed; for (let j = 0; j < r + 5; j++) { const w = j < r + 1 ? 2 : 1, x = Math.round(Math.cos(a) * j), z = Math.round(Math.sin(a) * j); grid.box([x - w, 0, z - w], [x + w, Math.max(1, Math.round(9 - j * 1.1)), z + w], bark(.84)) } }
}

function ring(cx, y, cz, n, reach, radius, seed) {
  const out = [];
  for (let k = 0; k < n; k++) { const a = k / n * TAU + seed, r = reach * (.8 + .4 * hash(k, 0, 0, seed)); out.push([cx + Math.cos(a) * r, y + 8 * (hash(k, 1, 0, seed) - .5), cz + Math.sin(a) * r, radius * (.85 + .3 * hash(k, 2, 0, seed))]) }
  return out;
}

export function oak(variant) {
  const seed = 1040 + variant * 11, h = [50, 44, 56, 47][variant], lean = [.4, -.8, 0, 1][variant], grid = new Grid([-32, 0, -32], [32, 104, 32]);
  trunk(grid, h, [4.2, 3.7, 4.6, 3.9][variant], seed, BARK, lean, 5);
  const cx = lean * 5, cz = -lean * 3, balls = [[cx, h + 8, cz, 18], ...ring(cx, h + 2, cz, 6, 12, 11, seed), [cx + 3, h + 21, cz - 2, 12], [cx - 6, h + 17, cz + 4, 9]];
  for (let k = 0; k < 4; k++) { const a = k / 4 * TAU + .6 + variant; grid.line([cx * .6, h * .6, cz * .6], [cx + Math.cos(a) * 12, h, cz + Math.sin(a) * 12], 2, BARK(.8)) }
  const clumps = crown(grid, balls, [['#3f7a35', '#569144', '#2f6530'], ['#4a8238', '#66994a', '#386c33'], ['#386f33', '#4c863f', '#2a5a2d'], ['#558a3a', '#73a24b', '#417534']][variant], seed);
  return { grid, clumps, options: { sway: sway(34, 70) } };
}

// Il pino: palchi staccati, ognuno largo in basso e stretto in alto, con le punte che pendono.
export function pine(variant) {
  const seed = 1100 + variant * 7, H = [108, 96, 120][variant], q = 4, grid = new Grid([-28, 0, -28], [28, 140, 28]), clumps = new Clumps(grid.min, grid.max, q), first = 6, floors = Math.round((H / q - first - 3) / 3);
  trunk(grid, (first + floors * 3) * q - 8, 3.2, seed, DARK_BARK, 0, 4);
  const [dark, fresh] = [['#22513a', '#33704a'], ['#28593a', '#3f7a4a'], ['#1f4a38', '#2f6648']][variant].map(c => tones(c, M.leaf));
  for (let f = 0; f < floors; f++) {
    const u = f / (floors - 1), Y = first + f * 3, R = 6.2 - 4.6 * u;
    for (let Z = -7; Z < 7; Z++) for (let X = -7; X < 7; X++) {
      const d = Math.hypot(X + .5, Z + .5) + (hash(X, Z, f, seed) - .5) * .7, tip = d > R - 1.1 && (X + Z + f & 1) === 0;
      if (d < R) clumps.set(X, Y, Z, (tip ? fresh : dark)(d > R - 1.1 ? 1.06 : .8));
      if (d < R && tip && R > 2.5) clumps.set(X, Y - 1, Z, dark(.98));
      if (d < R * .66) clumps.set(X, Y + 1, Z, (hash(X, f, Z, seed) > .6 ? fresh : dark)(1.02));
      if (d < R * .4) clumps.set(X, Y + 2, Z, dark(.8));
    }
  }
  const top = (first + floors * 3) * q; grid.box([-2, top - 6, -2], [2, top + 4, 2], fresh(1.05)); grid.box([-1, top + 4, -1], [1, top + 9, 1], fresh(1.2));
  clumps.bury(grid);
  return { grid, clumps, options: { sway: sway(30, 110) } };
}

export function birch(variant) {
  const seed = 1160 + variant * 9, h = [62, 54, 68][variant], lean = [.5, -.7, .2][variant], grid = new Grid([-26, 0, -26], [26, 104, 26]);
  trunk(grid, h, 2.7, seed, PALE_BARK, lean, 3);
  grid.recolor((x, y, z) => y < h && y > 3 && hash(Math.floor(y / 2), Math.round(Math.atan2(z, x - lean * y / h * 5) * 1.2), 0, seed) > .86 ? ink('#38342f', M.wood) : undefined);
  const cx = lean * 5, cz = -lean * 3; for (const k of [0, 1, 2]) { const a = k * 2.1 + variant; grid.line([cx * .7, h * .62, cz * .7], [cx + Math.cos(a) * 9, h * .9, cz + Math.sin(a) * 9], 1, PALE_BARK(.8)) }
  const clumps = crown(grid, [[cx, h + 6, cz, 13, .8], ...ring(cx, h - 3, cz, 5, 8, 8, seed), [cx, h + 19, cz, 8]], [['#7fae4c', '#9cc45e', '#689a44'], ['#8ab04a', '#adc75c', '#719c42'], ['#74a64a', '#90bd5a', '#5f9140']][variant], seed, 3);
  return { grid, clumps, options: { sway: sway(36, 55) } };
}

// Gli alberi che chiudono la mappa: alti, scuri, stretti uno all'altro.
export function edgeTree(variant) {
  const seed = 1220 + variant * 5, h = [54, 62, 48][variant], grid = new Grid([-28, 0, -28], [28, 120, 28]);
  trunk(grid, h, 4, seed, DARK_BARK, 0, 3);
  const clumps = crown(grid, [[0, h + 6, 0, 19, .8], ...ring(0, h - 4, 0, 5, 9, 12, seed), [1, h + 30, -1, 13, .85]], [['#28583a', '#35693f', '#1f4a33'], ['#2c5e36', '#3a7040', '#224f30'], ['#255236', '#31643d', '#1c4530']][variant], seed);
  return { grid, clumps, options: { sway: sway(40, 120) } };
}

export function bush(variant) {
  const seed = 1280 + variant * 7, grid = new Grid([-18, 0, -18], [18, 28, 18]);
  const clumps = crown(grid, [[0, 6, 0, 13], [-7, 5, 4, 9], [6, 7, 4, 9.5], [2, 6, -7, 9], [-3, 13, -1, 8]], [['#3f7a32', '#54903f', '#30652d'], ['#4a8037', '#629642', '#396c31'], ['#386f34', '#4b8440', '#2b5a2c']][variant % 3], seed, 3);
  if (variant !== 1) { const berry = ink(variant ? '#4a5ac0' : '#c0392b', M.paint), n = 14; for (let k = 0; k < n; k++) { const a = hash(k, 1, 0, seed) * TAU, y = 4 + Math.floor(12 * hash(k, 2, 0, seed)); for (let r = 17; r > 4; r--) { const x = Math.round(Math.cos(a) * r), z = Math.round(Math.sin(a) * r); if (clumps.at(x, y, z)) { grid.box([x, y, z], [x + 2, y + 2, z + 2], (a, c, e) => clumps.at(a, c, e) ? undefined : berry); break } } } }
  return { grid, clumps, options: { sway: (x, y) => y / 110 } };
}

// Le felci e il muschio che riempiono il sottobosco, dove non si passa.
export function fern(variant) {
  const seed = 1310 + variant * 3, grid = new Grid([-16, 0, -16], [16, 16, 16]), t = [tones('#4d8a3c', M.leaf), tones('#3c7434', M.leaf)];
  for (let p = 0; p < 3; p++) { const px = -8 + 16 * hash(p, 1, 0, seed), pz = -8 + 16 * hash(p, 2, 0, seed); for (let k = 0; k < 6; k++) { const a = k / 6 * TAU + p, l = 7 + 3 * hash(p, k, 0, seed); for (let j = 1; j < l; j++) { const u = j / l, w = u < .75 ? 1 : 0, x = Math.round(px + Math.cos(a) * j), z = Math.round(pz + Math.sin(a) * j), y = Math.round(Math.sin(u * 2.5) * 7); grid.box([x - w, y, z - w], [x + 1 + w, y + 1, z + 1 + w], t[p % 2](.86 + .3 * u)) } } }
  return { grid, options: { sway: (x, y) => y / 40 } };
}

export function rock(variant) {
  const seed = 1340 + variant * 13, q = 3, clumps = new Clumps([-18, 0, -18], [18, 36, 18], q), H = [20, 27, 15][variant];
  const lumps = [[0, 2, 0, 14, H], [variant ? 7 : -7, 1, 6, 8, H * .55], [-6, 1, variant ? -7 : 7, 7, H * .4]];
  for (let Y = 0; Y < 11; Y++) for (let Z = -5; Z < 5; Z++) for (let X = -5; X < 5; X++) {
    const x = (X + .5) * q, y = (Y + .5) * q, z = (Z + .5) * q;
    if (!lumps.some(([a, b, c, r, h]) => Math.max(Math.hypot(x - a, z - c) / r, 0) ** 2.6 + ((y - b) / h) ** 2.4 + (hash(X, Y, Z, seed) - .5) * .3 < 1)) continue;
    clumps.set(X, Y, Z, STONE(.8 + .3 * Math.round(3 * noise(x, y, z, 9, seed)) / 3));
  }
  // Il muschio è un velo di un voxel sopra i ciuffi: così la roccia tiene il suo colore sui fianchi.
  const grid = new Grid([-18, 0, -18], [18, 37, 18]);
  grid.box(grid.min, grid.max, (x, y, z) => y > 5 && !clumps.at(x, y, z) && clumps.at(x, y - 1, z) && noise(Math.floor(x / q) * q, 0, Math.floor(z / q) * q, 9, seed + 2) > .5 ? MOSS(1) : undefined);
  return { grid, clumps };
}

// La Grande Quercia: tre caselle per lato, un tronco con l'incavo e una chioma che copre la radura.
export function greatOak() {
  const seed = 1400, grid = new Grid([-84, 0, -84], [84, 232, 84]), h = 118;
  for (let y = 0; y < h + 20; y++) {
    const R = 19 + (y < 26 ? ((26 - y) / 26) ** 2 * 9 : 0) - y * .05;
    grid.cylinder(0, 0, y, y + 1, R + 2, (x, Y, z) => { const a = Math.atan2(z + .5, x + .5), rib = 1.6 * Math.sin(a * 9 + Math.sin(y * .05) * 1.2); return Math.hypot(x + .5, z + .5) < R + rib ? BARK(rib < -.6 ? .7 : .9 + .16 * hash(Math.round(a * 5), y >> 4, 0, seed)) : undefined });
  }
  for (let k = 0; k < 9; k++) { const a = k / 9 * TAU + .2, l = 38 + 9 * hash(k, 0, 0, seed); for (let j = 16; j < l; j += 1) { const u = (j - 16) / (l - 16), b = a + Math.sin(u * 3 + k) * .16, w = 5 * (1 - u) + 1.5, x = Math.cos(b) * j, z = Math.sin(b) * j; grid.ellipsoid([x, 0, z], [w, 12 * (1 - u) ** 1.6 + 2, w], (X, y, Z, old) => old || BARK(.78 + .16 * hash(X >> 2, y >> 2, Z >> 2, seed))) } }
  // L'incavo guarda a sud, verso il sentiero: dentro è buio, con due piccole luci.
  for (let y = 5; y < 44; y++) { const w = 9.5 * Math.sqrt(Math.max(0, 1 - ((y - 20) / 24) ** 2)); grid.box([-w, y, 8], [w, y + 1, 40], (x, Y, z) => z < 10 ? ink('#120c08', M.earth) : 0) }
  for (const x of [-5, 3]) grid.box([x, 22, 10], [x + 2, 24, 11], ink('#ffcf5a', M.fire, .5));
  for (let k = 0; k < 7; k++) { const a = k / 7 * TAU + .4; grid.line([0, h * .82, 0], [Math.cos(a) * 44, h + 14 + 12 * hash(k, 3, 0, seed), Math.sin(a) * 44], 7, BARK(.84)) }
  const balls = [[0, h + 52, 0, 48], ...ring(0, h + 30, 0, 9, 44, 27, seed), ...ring(6, h + 64, 0, 6, 26, 24, seed + 1), [0, h + 84, 0, 26]];
  const clumps = crown(grid, balls, ['#36742e', '#4c8a3b', '#285e26'], seed, 5);
  for (let k = 0; k < 16; k++) { const a = k / 16 * TAU + .3, r = 30 + 22 * hash(k, 5, 0, seed), x = Math.round(Math.cos(a) * r), z = Math.round(Math.sin(a) * r); let y = 90; while (y < 170 && !clumps.at(x, y, z)) y++; if (y < 170) grid.box([x, y - 10 - Math.floor(22 * hash(k, 6, 0, seed)), z], [x + 1, y, z + 1], MOSS(1)) }
  for (let k = 0; k < 11; k++) { const a = k / 11 * TAU + .1, r = 50 + 5 * hash(k, 7, 0, seed), x = Math.round(Math.cos(a) * r), z = Math.round(Math.sin(a) * r), s = 2 + Math.floor(2 * hash(k, 8, 0, seed)); grid.box([x - 1, 0, z - 1], [x + 1, s + 2, z + 1], BONE(.95)); grid.box([x - s, s + 2, z - s], [x + s, s + 4, z + s], ink('#c0392b', M.paint)); grid.box([x - s + 1, s + 4, z - s + 1], [x + s - 1, s + 5, z + s - 1], ink('#e8c8b8', M.paint)) }
  return { grid, clumps, options: { sway: sway(100, 700) }, lights: [lamp(0, 23, 24, 2.4, '#ffc24a', .8)] };
}

// Muri in rovina: tre altezze. Le pietre dei corsi continuano da una casella all'altra.
export function ruin(variant) {
  const seed = 1460 + variant * 5, H = [14, 26, 38][variant], grid = new Grid([-17, 0, -17], [17, 46, 17]);
  grid.box([-16, 0, -16], [16, H + 6, 16], (x, y, z) => {
    const row = Math.floor(y / 6), side = Math.max(Math.abs(x + .5), Math.abs(z + .5)), a = Math.abs(x + .5) > Math.abs(z + .5) ? z : x, s = Math.floor((a + 16 + (row % 2) * 5) / 10), n = hash(s, row, side === Math.abs(x + .5) ? (x < 0 ? 1 : 2) : (z < 0 ? 3 : 4), seed);
    if (y >= H - 6 && hash(x >> 3, row, z >> 3, seed) > (y >= H ? .2 : .62)) return undefined;
    if (y >= H && !grid.get(x, y - 1, z)) return undefined;
    return (y % 6 === 5 || (a + 16 + (row % 2) * 5) % 10 === 0) && side > 15 ? RUIN(.66) : side > 15 && n > .9 && row ? undefined : RUIN(.86 + .24 * n);
  });
  const bare = grid.copy(); grid.recolor((x, y, z) => !bare.get(x, y + 1, z) && noise(x, 0, z, 7, seed) > .5 ? MOSS(.92 + .16 * hash(x >> 1, z >> 1, 0, seed)) : undefined);
  return { grid };
}

// La palizzata dei goblin: un palo grosso al centro della casella e mezze campate da girare verso le caselle vicine.
const stake = (grid, x, z, h, r, seed) => { for (let y = 0; y < h; y++) { const w = y > h - 7 ? Math.max(0, Math.ceil(r * (h - y) / 7)) : r; grid.box([x - w, y, z - w], [x + w + 1, y + 1, z + w + 1], y > h - 7 ? CUT_WOOD(.9) : (y >> 3) % 2 ? OLD(.92 + .12 * hash(seed, y >> 3)) : WOOD(.84 + .12 * hash(seed, y >> 3))) } };
export function stakePost() { const grid = new Grid([-7, 0, -7], [8, 62, 8]); stake(grid, 0, 0, 56, 3, 1); for (const y of [16, 40]) grid.box([-4, y, -4], [5, y + 3, 5], ROPE(.9)); return { grid } }
export function stakeHalf() { const grid = new Grid([-2, 0, -6], [18, 60, 7]); [[6, 47, 2], [11, 52, 2], [16, 45, 1]].forEach(([x, h, r], k) => stake(grid, x, 0, h, r, k + 3)); for (const y of [17, 41]) grid.box([4, y, 2], [16, y + 2, 4], OLD(1.1)); return { grid } }

// Il ponte: assi di traverso su due travi. Il parapetto sta a parte, sul bordo.
export function bridgeDeck(variant) { const grid = new Grid([-16, -8, -16], [16, 1, 16]); for (const z of [-11, 8]) grid.box([-16, -7, z], [16, -2, z + 3], OLD(.8)); for (let k = 0; k < 6; k++) { const x = -16 + Math.round(k * 32 / 6), w = Math.round((k + 1) * 32 / 6) - Math.round(k * 32 / 6) - 1; grid.box([x, -2, -16], [x + w, 0, 16], (a, y, z) => WOOD(.84 + .26 * hash(k, z >> 4, 0, variant + 3))) } return { grid, options: { bottom: true } } }
// La soglia: tre assi che scendono sulla riva, dalla fine del ponte (a ovest, x = 0) fino a dove comincia il sentiero.
export function bridgeEnd() { const grid = new Grid([-17, -8, -16], [0, 3, 16]); for (let k = 0; k < 3; k++) { const x = -17 + Math.round(k * 17 / 3), e = -17 + Math.round((k + 1) * 17 / 3) - 1; grid.box([x, -1, -16], [e, 2 + (k > 0 ? 1 : 0), 16], (a, y, z) => WOOD(.84 + .24 * hash(k, z >> 4, 1, 5))) } return { grid } }
export function bridgeRail() { const grid = new Grid([-16, -8, -3], [16, 22, 3]); for (const x of [-15, 11]) { grid.box([x, -8, -2], [x + 4, 18, 2], OLD(1)); grid.box([x - 1, 18, -3], [x + 5, 20, 3], WOOD(1.1)) } grid.box([-16, 11, -1], [16, 14, 1], (x, y) => WOOD(y === 13 ? 1.15 : .95)); grid.box([-11, 3, -1], [11, 5, 1], WOOD(.85)); return { grid, options: { bottom: true } } }

export function fallenLog(variant) {
  const seed = 1500 + variant, grid = new Grid([-17, 0, -9], [17, 20, 9]);
  for (let x = -15; x < 15; x++) grid.box([x, 0, -7], [x + 1, 13, 7], (X, y, z) => { const r = Math.hypot(y + .5 - 5.6, z + .5); if (r > 6.2) return undefined; if (x === -15 || x === 14) return r < 3 ? ink('#2a1c12', M.earth) : CUT_WOOD(Math.floor(r) % 2 ? .82 : 1.02); return y > 8 && noise(x, 0, z, 6, seed) > .42 ? MOSS(1) : BARK(.84 + .26 * hash(x >> 3, Math.round(Math.atan2(z, y - 5.6) * 1.5), 0, seed)) });
  for (const [x, h, r] of variant ? [[-7, 15, 3], [6, 14, 2]] : [[4, 15, 3]]) { grid.box([x, 11, -1], [x + 2, h, 1], BONE(.95)); grid.box([x + 1 - r, h, -r], [x + 1 + r, h + 2, r], ink('#c0392b', M.paint)) }
  return { grid };
}

export function redMushrooms(variant) {
  const seed = 1530 + variant * 3, grid = new Grid([-16, 0, -16], [16, 20, 16]);
  [[-8, -7, 9, 5], [6, -4, 13, 6], [-5, 6, 7, 4], [8, 8, 10, 4]].forEach(([x, z, h, r], k) => {
    if (k && hash(k, 0, 0, seed) < .25) return;
    grid.cylinder(x, z, 0, h, y => 1.4 + (y < 2 ? .8 : 0), BONE(.95));
    grid.ellipsoid([x, h, z], [r, r * .7, r], (a, y, b) => y < h - 1 ? undefined : y < h ? BONE(.8) : hash(a >> 1, y >> 1, b >> 1, seed) > .84 ? ink('#f6efe0', M.paint) : ink(y > h + r * .4 ? '#d2473a' : '#b8362c', M.paint));
  });
  return { grid };
}

// La tenda dei goblin: pelli cucite su due pali.
export function tent() {
  const grid = new Grid([-18, 0, -18], [18, 46, 18]), skin = ['#8a6a48', '#76563a', '#97794f', '#6d5b3e'].map(c => tones(c, M.leather));
  for (let x = -15; x < 16; x++) for (let y = 0; y < 34; y++) { const w = 16 * (1 - y / 35), patch = skin[Math.floor(hash((x + 15) >> 3, y >> 3, 0, 5) * 4)], seam = (x + 15) % 8 === 0 || y % 8 === 7; for (const s of [-1, 1]) { const z = Math.round(s * w); grid.box([x, y, z - 1], [x + 1, y + 1, z + 1], seam ? ROPE(.72) : patch(.9 + .2 * hash(x >> 2, y >> 2, s, 6))) } }
  for (let y = 0; y < 32; y++) { const w = Math.round(16 * (1 - y / 35)); grid.box([-14, y, -w], [-13, y + 1, w], skin[1](.8)); grid.box([13, y, -w], [14, y + 1, w], (x, Y, z) => Math.abs(z + .5) < 6 - Y / 5 && Y < 24 ? ink('#1c130d', M.earth) : skin[0](.86)) }
  for (const x of [-16, 15]) grid.box([x, 0, -1], [x + 2, 41, 1], OLD(1)); grid.box([14, 41, -2], [18, 45, 2], BONE(1)); grid.box([17, 42, -1], [18, 43, 1], ink('#1a120e', M.earth));
  return { grid };
}

export function bonePile() { const grid = new Grid([-14, 0, -14], [14, 10, 14]); grid.box([-4, 0, -5], [4, 6, 3], (x, y) => BONE(y > 4 ? 1.05 : .95)); for (const x of [-3, 1]) grid.box([x, 2, 2], [x + 2, 4, 3], ink('#1a120e', M.earth)); grid.box([-3, 0, 3], [3, 2, 4], (x) => BONE(x % 2 ? .75 : 1)); for (const [a, b, c, d] of [[-12, 7, -3, 11], [2, 9, 12, 7], [6, -10, 11, -2], [-12, -8, -7, -3]]) { grid.line([a, 1, b], [c, 1, d], 1.2, BONE(.9)); for (const [x, z] of [[a, b], [c, d]]) grid.box([x - 1, 0, z - 1], [x + 2, 2, z + 2], BONE(1)) } return { grid } }

// L'altare della luna: una pietra con la runa che respira e due candele. Intorno, i menhir.
export function moonAltar() {
  const grid = new Grid([-17, 0, -15], [17, 30, 15]), rune = ink('#7ac0ef', M.gem, .5);
  grid.box([-15, 0, -11], [15, 3, 11], (x, y, z) => STONE(.8 + .16 * hash(x >> 3, z >> 3, 0, 3))); grid.box([-13, 3, -9], [13, 14, 9], (x, y, z) => STONE((y - 3) % 6 === 5 ? .68 : .84 + .16 * hash(x >> 3, y >> 2, z >> 3, 4))); grid.box([-15, 14, -11], [15, 18, 11], (x, y, z) => STONE(1 + .12 * hash(x >> 2, y, z >> 2, 5)));
  for (let x = -4; x < 5; x++) for (let y = 4; y < 13; y++) { const d = Math.hypot(x, y - 8.5), e = Math.hypot(x - 2, y - 9); if (d < 4.4 && e > 3.4) grid.set(x, y, 8, rune) }
  for (let x = -5; x < 6; x++) for (let z = -5; z < 6; z++) { const d = Math.hypot(x, z); if (d < 5.5 && d > 4.2) grid.set(x, 17, z, rune) }
  for (const [x, z, h] of [[-12, 6, 5], [11, -8, 7]]) { grid.box([x - 1, 18, z - 1], [x + 2, 18 + h, z + 2], ink('#f0e8d4', M.paint)); grid.box([x, 18 + h, z], [x + 1, 21 + h, z + 1], ink('#ffd04a', M.fire, .6)) }
  for (let k = 0; k < 26; k++) { const x = Math.floor(-14 + 27 * hash(k, 1, 0, 6)), z = Math.floor(-10 + 20 * hash(k, 2, 0, 6)); if (Math.hypot(x, z) > 7) grid.box([x, 17, z], [x + 2, 18, z + 2], MOSS(1)) }
  return { grid, lights: [lamp(0, 24, 4, 6, '#a0d2ff', 1.5)] };
}

export function menhir(variant) {
  const seed = 1580 + variant * 3, H = [42, 52][variant], grid = new Grid([-11, 0, -10], [11, 58, 10]);
  for (let y = 0; y < H; y++) { const u = y / H, w = 8.4 - 2.6 * u - (u > .88 ? (u - .88) * 26 : 0), d = 6.4 - 1.6 * u, s = Math.round(Math.sin(u * 2) * (variant ? -1.6 : 1.6)); grid.box([s - w, y, -d], [s + w, y + 1, d], (x, Y, z) => y < H * .42 && noise(x, y, z, 7, seed) > .36 + u ? MOSS(.95) : STONE(.86 + .22 * hash((x + y) >> 3, y >> 3, z >> 3, seed))) }
  const y0 = Math.round(H * .58), rune = ink('#9adcff', M.gem, .5), z = 5; for (const [x, y] of variant ? [[0, 0], [0, 1], [0, 2], [0, 3], [0, 4], [0, 5], [0, 6], [1, 5], [2, 4], [-1, 2], [-2, 1]] : [[-2, 0], [-1, 1], [0, 2], [1, 3], [2, 4], [2, 0], [1, 1], [-1, 3], [-2, 4], [0, 5], [0, 6]]) for (let c = z; c > 0; c--) if (grid.get(x, y0 + y, c)) { grid.set(x, y0 + y, c, rune); break }
  return { grid, lights: [lamp(0, y0 + 3, 9, 1.8, '#9adcff', .5)] };
}

export function woodpile() { const grid = new Grid([-17, 0, -11], [17, 32, 11]); for (let r = 0; r < 3; r++) for (let i = 0; i < 4 - r; i++) { const cx = -11.5 + i * 7.6 + r * 3.8, cy = 3.8 + r * 6.6; grid.box([cx - 4, cy - 4, -9], [cx + 4, cy + 4, 9], (x, y, z) => { const d = Math.hypot(x + .5 - cx, y + .5 - cy); return d > 3.9 ? undefined : z < -8 || z > 7 ? CUT_WOOD(Math.floor(d) % 2 ? .84 : 1.04) : BARK(.82 + .26 * hash(i, r, z >> 3, 8)) }) } return { grid } }

export function hideRack() { const grid = new Grid([-17, 0, -6], [17, 40, 6]); for (const x of [-15, 12]) { grid.line([x, 0, -4], [x + 1, 34, 0], 2, OLD(.95)); grid.line([x, 0, 4], [x + 1, 34, 0], 2, OLD(.88)) } grid.box([-17, 33, -1], [17, 35, 1], WOOD(1)); for (const [x0, x1, y0, c] of [[-10, -1, 11, '#a87a4a'], [2, 10, 15, '#8a6a5a']]) { const t = tones(c, M.leather); for (let y = y0; y < 33; y++) { const n = Math.round(1.5 * Math.sin(y * .7 + x0)) - (y < y0 + 3 ? -2 : 0); grid.box([x0 + n, y, 0], [x1 - n, y + 1, 1], (x) => t(.9 + .16 * hash(x >> 1, y >> 2, 0, 9))) } } return { grid, options: { sway: (x, y, z, k) => k.material === M.leather ? (33 - y) / 90 : 0 } } }

// Il cartello del bivio: tre frecce, una per direzione, ognuna con la punta di un colore.
export function signpost() {
  const grid = new Grid([-17, 0, -17], [17, 50, 17]); grid.box([-2, 0, -2], [2, 46, 2], (x, y) => OLD(.9 + .16 * hash(y >> 3, 0, 0, 2))); grid.box([-3, 46, -3], [3, 48, 3], WOOD(1.1));
  const arrow = (y, dir, c) => { for (let k = -5; k < 15; k++) { const w = k > 9 ? 15 - k : 5, a = dir * k, box = Math.abs(dir) === 1; const p = [box ? a : 2, y + 3 - Math.min(3, w), box ? 2 : a / 2], q = [p[0] + 1, y + 3 + Math.min(3, w), p[2] + 1]; if (box) { q[2] = 4 } else { p[0] = 2; q[0] = 4 } grid.box(p, q, k > 9 ? ink(c, M.paint) : WOOD(1.02 + .12 * hash(k >> 2, y, 0, 3))) } };
  arrow(36, 1, '#c0392b'); arrow(27, -1, '#3a7a3a'); arrow(18, 2, '#2f62b0');
  return { grid };
}

export function reeds(variant) { const grid = new Grid([-16, 0, -16], [16, 34, 16]), t = tones('#6a9440', M.grass); for (let k = 0; k < 17; k++) { const x = Math.floor(-13 + 26 * hash(k, 1, 0, variant + 60)), z = Math.floor(-13 + 26 * hash(k, 2, 0, variant + 60)), h = 14 + Math.floor(13 * hash(k, 3, 0, variant + 60)); grid.box([x, 0, z], [x + 1, h, z + 1], t(.84 + .3 * hash(k, 4))); if (k % 3 === 0) grid.box([x - 1, h - 6, z - 1], [x + 1, h, z + 1], ink('#6a4a2a', M.cloth)) } return { grid, options: { sway: (x, y) => y / 45 } } }

// L'Erba Lunare: foglie d'argento e un fiore che si illumina.
export function moonHerb() { const grid = new Grid([-11, 0, -11], [11, 26, 11]), leaf = tones('#8fc4b4', M.leaf); for (let k = 0; k < 7; k++) { const a = k / 7 * TAU, l = 7 + (k % 2) * 2; for (let j = 1; j < l; j++) grid.box([Math.round(Math.cos(a) * j), Math.round(Math.sin(j / l * 2.4) * 6), Math.round(Math.sin(a) * j)], [Math.round(Math.cos(a) * j) + 2, Math.round(Math.sin(j / l * 2.4) * 6) + 1, Math.round(Math.sin(a) * j) + 2], leaf(.8 + j / l * .4)) } for (const [x, z, h] of [[0, 0, 18], [4, -3, 13], [-4, 3, 11]]) { grid.box([x, 0, z], [x + 1, h, z + 1], leaf(.75)); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) grid.box([x + a, h, z + b], [x + a + 1, h + 2, z + b + 1], ink('#cfe6ff', M.gem, .35)); grid.set(x, h + 1, z, ink('#ffffff', M.gem, .7)) } return { grid, options: { sway: (x, y) => y / 90 }, lights: [lamp(0, 18, 0, 1.6, '#b8dcff', .6)] } }
