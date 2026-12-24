// La Tana dei Goblin: roccia, terra battuta e tutto quello che i goblin hanno portato dentro.
// La roccia usa la griglia doppia del terreno: le stanze vengono scavate, non fatte a scacchi. In alto è tagliata piatta,
// come un plastico in sezione: il taglio ha una materia sua (M.cut), che ogni regione colora a modo suo.
import { Grid, MATERIAL as M, hash, ink, noise, pick, tones } from '../griglia.mjs';

export const ROCK_HEIGHT = 46;
const lamp = (x, y, z, radius, color, energy) => ({ at: [x * 20, y * 20, z * 20], radius, color, energy }); // il posto in metri
const HALF = 16, PAD = 5;
const ROCK = tones('#66564a', M.stone), DEEP = tones('#4d4038', M.stone), VEIN = tones('#86715a', M.stone), DIRT = tones('#6e5a45', M.earth), PEBBLE = tones('#8a7a68', M.stone), MOSS = tones('#56693a', M.leaf);
const WOOD = tones('#7a5535', M.wood), OLD = tones('#55402c', M.wood), BONE = tones('#e6dfca', M.bone), IRON = tones('#4c4e58', M.metal), ROPE = tones('#b79a62', M.cloth), HIDE = tones('#8a6a48', M.leather), RAG = tones('#a83a2a', M.cloth);
const CUT = ink('#241a14', M.cut), FIRE = [ink('#ffd76a', M.fire, .5), ink('#ff9c2a', M.fire, .42), ink('#f2641a', M.fire, .36), ink('#c8371a', M.fire, .3)];

function field(mask) {
  const c = [1, 2, 4, 8].map(b => mask & b ? 1 : 0);
  const cell = a => Math.min(1, Math.max(0, Math.floor((a + HALF) / 4) / 7)); // otto blocchi per lato: il primo e l'ultimo stanno proprio sul confine
  return (x, z) => { const u = cell(x), v = cell(z); return [(c[0] * (1 - u) + c[1] * u) * (1 - v) + (c[3] * (1 - u) + c[2] * u) * v, Math.min(1, Math.max(0, Math.min(u, 1 - u, v, 1 - v)) * 4)] };
}

// Quanto la roccia rientra o sporge salendo: uguale per tutte le mattonelle, così gli strati continuano da una all'altra.
const LEDGE = [[0, .40], [5, .455], [12, .50], [17, .475], [25, .53], [31, .50], [39, .55], [43, .52], [99, .52]];
const ledge = y => LEDGE.find((s, i) => y < LEDGE[i + 1][0])[1];

export function rock(mask, variant) {
  const seed = 60 + mask * 19 + variant * 5, grid = new Grid([-HALF - PAD, 0, -HALF - PAD], [HALF + PAD, ROCK_HEIGHT, HALF + PAD]), f = field(mask);
  for (let x = -HALF - PAD; x < HALF + PAD; x++) for (let z = -HALF - PAD; z < HALF + PAD; z++) {
    const [k, calm] = f(x, z), Z0 = Math.floor(z / 4);
    for (let y = 0; y < ROCK_HEIGHT; y++) {
      const X = Math.floor(x / 4), Y = Math.floor((y + (X * 3 + Z0 * 5 & 3)) / 5), Z = Z0, chunk = (hash(X, Y, Z, seed) - .5) * .2 + (noise(X * 4, y, Z * 4, 9, seed) - .5) * .2;
      const solid = k > ledge(y) + chunk * calm; if (!solid) continue;
      if (y === ROCK_HEIGHT - 1) { grid.set(x, y, z, CUT); continue }
      const layer = Math.floor((y + 2 * noise(x, 0, z, 14, 3) * calm) / 6), tone = [1, .9, 1.06, .84, .98, .92, 1.1, .88][layer % 8], n = hash(X, Y, Z, seed + 1);
      grid.set(x, y, z, y > ROCK_HEIGHT - 3 ? DEEP(.7) : n > .93 ? VEIN(1.05) : y < 5 ? DEEP(.96 + .16 * n) : ROCK(tone * (.88 + .24 * n)));
    }
  }
  // Un po' di muschio sulle cenge e qualche sasso ai piedi, mai sui lati della mattonella.
  if (mask !== 15) for (let k = 0; k < 40; k++) {
    const x = Math.floor(-13 + 26 * hash(k, 1, 0, seed)), z = Math.floor(-13 + 26 * hash(k, 2, 0, seed));
    if (k < 11) for (let y = 4; y < ROCK_HEIGHT - 6; y++) if (grid.get(x, y, z) && !grid.get(x, y + 1, z) && hash(k, y, 3, seed) > .45) { for (const [a, b] of [[0, 0], [1, 0], [0, 1], [-1, 0]]) if (grid.get(x + a, y, z + b) && !grid.get(x + a, y + 1, z + b)) grid.set(x + a, y, z + b, MOSS(.8 + .3 * hash(a, b, k, 1))) }
    if (k >= 26 && !grid.get(x, 0, z)) { const r = 1 + Math.floor(2.4 * hash(k, 4, 0, seed)); grid.box([x, 0, z], [x + r, Math.max(1, r - 1), z + r], (a, y, b, old) => old || PEBBLE(.75 + .3 * hash(a >> 1, y, b >> 1, k))) }
  }
  return { grid, options: { region: [[-HALF, 0, -HALF], [HALF, ROCK_HEIGHT, HALF]] } };
}

// Il fianco del plastico, dove finisce: la sezione del terreno, a strati. Si disegna solo la faccia verso sud, poi si gira.
export function flank() {
  const grid = new Grid([-HALF, -8, -HALF], [HALF, ROCK_HEIGHT, HALF]);
  grid.box(grid.min, grid.max, (x, y, z) => { if (z < HALF - 1) return ROCK(1); if (y >= ROCK_HEIGHT - 1) return CUT; const w = y + 2.4 * Math.sin((x + HALF) / 32 * Math.PI * 2) + 1.4 * Math.sin((x + HALF) / 32 * Math.PI * 4 + 1), k = Math.floor(w / 6), stone = hash(Math.floor((x + HALF) / 3), Math.floor(y / 3), 0, 9); return y > ROCK_HEIGHT - 4 ? DEEP(.6) : stone > .93 ? PEBBLE(.8) : (k % 3 === 0 ? DEEP : k % 3 === 1 ? DIRT : ROCK)(.72 + .1 * (k % 2)) });
  return { grid, options: { sides: side => side === 4 } };
}

// Il suolo di una casella intera. I lati restano piani e dello stesso tono: ogni mattonella combacia con tutte.
export function floor(style, variant) {
  const seed = 700 + variant * 11, grid = new Grid([-HALF - 2, -3, -HALF - 2], [HALF + 2, 8, HALF + 2]), calm = (x, z) => Math.min(1, Math.max(0, Math.min(x + 16, 15 - x, z + 16, 15 - z)) / 5);
  for (let x = -HALF - 2; x < HALF + 2; x++) for (let z = -HALF - 2; z < HALF + 2; z++) {
    grid.box([x, -3, z], [x + 1, 0, z + 1], (a, y) => { const n = noise(x, 0, z, 6, seed) - .5; return DIRT(y < -1 ? .8 : 1 + n * .34 * calm(x, z)) });
    if (calm(x, z) > .4 && noise(x, 0, z, 5, seed * 3 + 2) > .72) grid.set(x, -1, z, DIRT(.8));
  }
  const spread = (n, draw) => { for (let k = 0; k < n; k++) draw(Math.floor(-13 + 25 * hash(k, 1, 7, seed)), Math.floor(-13 + 25 * hash(k, 2, 7, seed)), hash(k, 3, 7, seed), k) };
  const stones = (n, big = 2.6) => spread(n, (x, z, r, k) => { const s = 1 + Math.floor(big * r); grid.box([x, 0, z], [x + s, Math.max(1, s - 1), z + s - (k % 2 && s > 1 ? 1 : 0)], (a, y, b) => PEBBLE(.72 + .32 * hash(a >> 1, y, b >> 1, k))) });
  if (style === 'dirt') stones(3 + variant * 2);
  if (style === 'plain') { stones(2, 1.8); spread(3, (x, z, r) => grid.box([x, -1, z], [x + 4 + Math.floor(3 * r), 0, z + 3], (a, y, b) => ROCK(.92 + .14 * hash(a >> 1, b >> 1, 0, 3)))) }
  if (style === 'moss') { for (let x = -15; x < 15; x++) for (let z = -15; z < 15; z++) { const n = noise(x, 0, z, 5, seed + 9) * calm(x, z); if (n > .52) grid.set(x, 0, z, MOSS(n > .62 ? 1.12 : .92)) } stones(2) }
  if (style === 'straw') { spread(34, (x, z, r, k) => { const l = 3 + Math.floor(4 * r), t = tones(k % 3 ? '#cdb164' : '#a98d48', M.grass)(.85 + .3 * r); if (k % 2) grid.box([x, 0, z], [Math.min(15, x + l), 1, z + 1], t); else grid.box([x, 0, z], [x + 1, 1, Math.min(15, z + l)], t) }) }
  if (style === 'rail') { for (const x of [-13, -5, 3, 11]) grid.box([x, 0, -9], [x + 3, 1, 9], (a, y, b) => OLD(.85 + .2 * hash(a, b >> 2, x, 1))); for (const z of [-6, 5]) grid.box([-16, 1, z], [16, 2, z + 1], IRON(1.1)) }
  // Lastre antiche: solo una su quattro porta un segno acceso. Un cerchio luminoso per casella si confonderebbe con quelli degli attacchi.
  if (style === 'rune') {
    for (let x = -16; x < 16; x++) for (let z = -16; z < 16; z++) {
      const joint = x === -16 || z === -16 || (z < 0 ? x === 3 : x === -5) || z === 0, slab = hash((z < 0 ? x > 3 : x > -5) ? 1 : 0, z < 0 ? 0 : 1, variant, 5), crack = Math.abs(noise(x, 0, z, 9, seed + 4) - .5) < .012;
      grid.set(x, -1, z, joint || crack ? DEEP(.9) : ROCK(1.16 + .16 * slab + .1 * (noise(x, 0, z, 4, seed) - .5)));
    }
    const glyph = variant === 3 ? ['..#..', '.#.#.', '#.#.#', '.#.#.', '..#..', '..#..', '.###.'] : [];
    glyph.forEach((row, j) => [...row].forEach((c, i) => { if (c === '#') grid.set(-11 + i, -1, -12 + j, tones('#8fd0ff', M.gem, .25)(1)) }));
  }
  return { grid, options: { region: [[-HALF, -3, -HALF], [HALF, 8, HALF]] } };
}

const flame = (grid, x, y, z, r, h, seed = 1) => { for (let a = Math.floor(x - r); a < x + r; a++) for (let c = Math.floor(z - r); c < z + r; c++) { const d = Math.hypot(a + .5 - x, c + .5 - z) / r; if (d > 1) continue; const top = Math.round(h * (1 - d * d * .8) * (.42 + .62 * hash(a >> (r > 4 ? 1 : 0), c >> (r > 4 ? 1 : 0), 0, seed))); for (let b = 0; b < top; b++) { const u = b / h; grid.set(a, y + b, c, FIRE[Math.min(3, Math.floor(d * 1.5 + u * 3))]) } } };
const lit = (y, radius, energy = 1.4, color = '#ff9a40') => [lamp(0, y * .05, 0, radius, color, energy)];

export function campfire() {
  const grid = new Grid([-14, 0, -14], [14, 26, 14]);
  for (let k = 0; k < 9; k++) { const a = k / 9 * Math.PI * 2, x = Math.cos(a) * 9.5, z = Math.sin(a) * 9.5; grid.ellipsoid([x, 1.4, z], [2.6, 2.4, 2.4], (p, y, q) => PEBBLE(.62 + .3 * hash(p >> 1, y >> 1, q >> 1, k))) }
  for (let k = 0; k < 5; k++) { const a = k / 5 * Math.PI * 2 + .3; grid.line([Math.cos(a) * 7, .5, Math.sin(a) * 7], [Math.cos(a) * 1.2, 7, Math.sin(a) * 1.2], 1.3, (x, y, z) => y > 4 ? ink('#2b1c14', M.wood) : OLD(.8 + .3 * hash(x, y, z, k))) }
  grid.cylinder(0, 0, 0, 2, 6.5, (x, y, z) => hash(x, y, z, 5) > .55 ? FIRE[2] : ink('#33241b', M.earth)); flame(grid, 0, 3, 0, 5.4, 18, 7);
  return { grid, lights: lit(16, 6.5, 2.2) };
}
export function spit() {
  const { grid: fire } = campfire(), grid = new Grid([-17, 0, -14], [17, 30, 14]);
  grid.stamp(fire, 0, 0, 0); for (let y = 13; y < 26; y++) grid.box([-13, y, -13], [13, y + 1, 13], 0);
  for (const x of [-15, 13]) { grid.box([x, 0, -1], [x + 2, 22, 1], OLD(1)); grid.box([x, 22, -3], [x + 2, 25, -1], OLD(.9)); grid.box([x, 22, 1], [x + 2, 25, 3], OLD(.9)) }
  grid.box([-17, 22, -1], [17, 24, 1], OLD(1.15)); const meat = tones('#a8603a', M.leather); grid.ellipsoid([0, 23, 0], [8, 4.6, 4.2], (x, y, z) => meat(.8 + .36 * noise(x, y, z, 3, 4))); grid.box([8, 22, -1], [11, 24, 1], BONE(1)); grid.box([10, 21, -2], [12, 25, 2], BONE(.94));
  return { grid, lights: lit(14, 5.5, 1.9) };
}
export function hut() {
  const grid = new Grid([-19, 0, -19], [19, 44, 19]), patches = ['#8a6a48', '#9a7a52', '#74583c', '#6d6a48'].map(c => tones(c, M.leather));
  for (let y = 0; y < 26; y++) { const r = 16.5 * Math.pow(1 - y / 30, .62); grid.cylinder(0, 0, y, y + 1, r, (x, Y, z) => { const a = Math.atan2(z + .5, x + .5), d = Math.hypot(x + .5, z + .5); if (d < r - 2.2) return undefined; const s = Math.floor((a + Math.PI) * 2.3 + (y > 13 ? .5 : 0)), row = y > 13 ? 1 : 0, seam = ((a + Math.PI) * 2.3 + (y > 13 ? .5 : 0)) % 1 < .07 || y === 13; return seam ? ROPE(.7) : patches[Math.floor(4 * hash(s, row, 0, 3))](.88 + .2 * noise(x, y, z, 4, 6)) }) }
  for (let k = 0; k < 7; k++) { const a = k / 7 * Math.PI * 2 + .55; grid.line([Math.cos(a) * 17, 0, Math.sin(a) * 17], [Math.cos(a) * -2.4, 33, Math.sin(a) * -2.4], .9, (x, y) => OLD(.9 + .2 * hash(k, y >> 2, 0, 1))) }
  grid.box([-5, 0, 7], [5, 15, 19], (x, y, z, old) => y > 12 && Math.abs(x + .5) > 7 - (y - 10) ? old : 0); grid.box([-6, 0, 10], [6, 15, 12], (x, y, z) => ink('#17100c', M.earth)); grid.box([-7, 0, 14], [-5, 16, 16], BONE(.95)); grid.box([5, 0, 14], [7, 16, 16], BONE(.9)); grid.box([-7, 16, 14], [7, 18, 16], BONE(1.02));
  skull(grid, 0, 18, 15); grid.box([-1, 33, -1], [1, 42, 1], OLD(1)); for (let x = 1; x < 11; x++) grid.box([x, 36 + (x >> 3), 0], [x + 1, 42 - (x > 7 ? 1 : 0), 1], RAG(.9 + .2 * (x % 3 === 0)));
  return { grid, options: { sway: (x, y, z, k) => k.material === M.cloth && y > 33 ? x / 14 : 0 } };
}
function skull(grid, x, y, z) { grid.box([x - 3, y + 2, z - 3], [x + 3, y + 7, z + 3], (a, b) => BONE(b > y + 5 ? 1.05 : .96)); grid.box([x - 2, y, z - 2], [x + 2, y + 2, z + 3], (a, b) => (a + 50) % 2 ? BONE(.98) : BONE(.7)); for (const s of [-2, 1]) grid.box([x + s, y + 3, z + 2], [x + s + 1, y + 5, z + 3], ink('#1a120e', M.earth)) }
export function totem() { const grid = new Grid([-9, 0, -9], [9, 44, 9]); grid.box([-1, 0, -1], [2, 32, 2], (x, y) => y % 9 < 2 ? ROPE(.9) : OLD(1)); grid.box([-8, 24, 0], [9, 26, 1], OLD(.85)); for (const [x, l] of [[-7, 7], [-4, 10], [5, 9], [7, 6]]) { grid.box([x, 24 - l, 0], [x + 1, 24, 1], ROPE(.8)); grid.box([x - 1, 22 - l, 0], [x + 2, 24 - l, 1], x > 0 ? RAG(1) : BONE(1)) } skull(grid, 0, 32, 1); for (const s of [-1, 1]) grid.line([s * 3, 38, 0], [s * 7, 43, 0], .8, BONE(.9)); return { grid } }
export function bones(variant) { const grid = new Grid([-12, 0, -12], [12, 12, 12]); for (let k = 0; k < 7 + variant * 2; k++) { const a = hash(k, 1, 0, variant + 3) * 6.28, x = -7 + 14 * hash(k, 2, 0, variant + 3), z = -7 + 14 * hash(k, 3, 0, variant + 3), l = 3 + 3 * hash(k, 4, 0, variant), X = x + Math.cos(a) * l, Z = z + Math.sin(a) * l, y = 1 + (k % 3); grid.line([x, y, z], [X, y, Z], .7, BONE(.9)); for (const [p, q] of [[x, z], [X, Z]]) grid.ellipsoid([p, y, q], [1.4, 1.2, 1.4], BONE(1)) } skull(grid, variant ? -3 : 2, variant ? 2 : 1, 3); return { grid } }
export function mushrooms(variant) {
  const caps = ['#c84a8a', '#4ab8c8', '#8a6ae0'], grid = new Grid([-15, 0, -15], [15, 32, 15]), one = (x, z, h, r, c) => { const t = tones(caps[c], M.gem, .22); grid.cylinder(x, z, 0, h, y => 1.2 + r * .16 + (y < 2 ? .7 : 0), (a, y) => BONE(.86 + .1 * (y % 3 === 0))); grid.ellipsoid([x, h, z], [r, r * .62, r], (a, y, b) => y < h - 1 ? undefined : y < h ? BONE(.8) : hash(a >> 1, y, b >> 1, c + 5) > .84 ? ink('#fff2f8', M.gem, .4) : t(.9 + .16 * hash(a >> 1, y, b >> 1, 2))) };
  if (variant < 3) { one(0, 0, 17 - variant * 2, 9.5 - variant, variant); one(8, 7, 7, 4.6, variant); one(-8, 5, 9, 4, (variant + 1) % 3); one(5, -8, 5, 3.2, variant) } else { one(-4, -3, 7, 3.8, 1); one(4, 3, 5, 3.2, 1); one(5, -5, 4, 2.4, 0); one(-5, 6, 4, 2.6, 0) }
  return { grid, lights: variant < 3 ? [lamp(0, .7, 0, 2.6, caps[variant], .9)] : [lamp(0, .4, 0, 1.6, caps[1], .5)] };
}
export function minecart() {
  const grid = new Grid([-15, 0, -13], [15, 28, 13]); for (const x of [-10, 6]) for (const z of [-9, 7]) { grid.box([x, 0, z], [x + 5, 5, z + 2], IRON(.8)); grid.box([x + 1, 1, z], [x + 4, 4, z + 2], IRON(1.15)) }
  for (let y = 4; y < 17; y++) { const e = Math.floor((y - 4) / 5); grid.box([-12 - e, y, -8 - e], [12 + e, y + 1, 8 + e], (x, Y, z) => { const wall = x < -10 - e || x >= 10 + e || z < -6 - e || z >= 6 + e || y < 6; return wall ? (y === 16 || y === 4 || (Math.abs(x + .5) > 7 && Math.abs(x + .5) < 9) ? IRON(1) : WOOD(.84 + .24 * hash(Math.floor(y / 4), x >> 4, z >> 4, 2))) : undefined }) }
  for (let k = 0; k < 16; k++) { const x = -8 + 16 * hash(k, 1, 0, 4), z = -5 + 10 * hash(k, 2, 0, 4), r = 2.2 + 1.6 * hash(k, 3, 0, 4); grid.ellipsoid([x, 15 + 2 * hash(k, 5, 0, 1), z], [r, r, r], (a, y, b, old) => old || (k % 5 === 0 ? ink('#f0b840', M.gold) : k % 4 === 0 ? ink('#7fd4ff', M.gem, .2) : ROCK(.8 + .4 * hash(a >> 1, y >> 1, b >> 1, k)))) }
  return { grid };
}
export function stalagmite(variant) { const grid = new Grid([-13, 0, -13], [13, 40, 13]); for (const [x, z, h, r] of [[0, 0, 32 - variant * 7, 8], [7, 5, 15, 4.6], [-7, 4, 20 - variant * 4, 5], [2, -8, 9, 3.6]]) for (let y = 0; y < h; y++) grid.cylinder(x + Math.round(Math.sin(y * .3 + x)), z, y, y + 1, r * (1 - y / h) + .7, (a, Y, b) => ROCK((y % 7 < 2 ? .82 : 1) * (.86 + .26 * hash(a >> 1, y >> 2, b >> 1, variant)))); return { grid } }
export function brazier() { const grid = new Grid([-11, 0, -11], [11, 40, 11]); for (let k = 0; k < 3; k++) { const a = k / 3 * Math.PI * 2 + .5; grid.line([Math.cos(a) * 8, 0, Math.sin(a) * 8], [Math.cos(a) * 3, 15, Math.sin(a) * 3], .9, IRON(.85)) } grid.cylinder(0, 0, 13, 20, y => 5 + (y - 13) * .6, (x, y, z) => y > 15 && Math.hypot(x + .5, z + .5) < 3.4 + (y - 13) * .6 ? undefined : IRON(y === 19 ? 1.15 : .95)); grid.cylinder(0, 0, 16, 19, 6, (x, y, z) => hash(x, y, z, 2) > .5 ? FIRE[2] : ink('#33241b', M.earth)); flame(grid, 0, 18, 0, 5, 17, 3); return { grid, lights: lit(28, 6, 2) } }
export function torch() { const grid = new Grid([-6, 0, -6], [6, 48, 6]); grid.box([-4, 0, -4], [4, 2, 4], PEBBLE(.7)); grid.box([-1, 2, -1], [2, 30, 2], (x, y) => y % 11 < 2 ? IRON(1) : OLD(1.05)); grid.box([-2, 26, -2], [3, 31, 3], (x, y) => y === 28 ? IRON(1.1) : ROPE(.62)); flame(grid, .5, 30, .5, 3.4, 13, 9); return { grid, lights: lit(38, 6.5, 2) } }
export function goldpile() { const grid = new Grid([-14, 0, -12], [14, 14, 12]), g = tones('#f2b43a', M.gold); for (let x = -13; x < 13; x++) for (let z = -11; z < 11; z++) { const r = Math.hypot((x + .5) / 13, (z + .5) / 11), h = Math.floor(9 * (1 - r) + 2.4 * hash(x >> 1, z >> 1, 0, 3)); if (r < 1 && h > 0) grid.box([x, 0, z], [x + 1, h, z + 1], (a, y, b) => g(.8 + .4 * hash(a >> 1, y, b >> 1, 1))) } const gems = ['#d8304a', '#3a7ae0', '#2fae6a']; for (let k = 0; k < 5; k++) { const x = Math.floor(-7 + 14 * hash(k, 1, 5, 1)), z = Math.floor(-6 + 12 * hash(k, 2, 5, 1)); let y = 0; while (grid.get(x, y, z)) y++; grid.box([x, y - 1, z], [x + 2, y + 1, z + 2], ink(gems[k % 3], M.gem, .12)) } return { grid } }
export function crystals() { const grid = new Grid([-13, 0, -13], [13, 32, 13]), t = tones('#9a7aff', M.gem, .2); for (const [x, z, X, Z, h, r] of [[0, 0, 1, -1, 27, 4.4], [6, 3, 9, 5, 16, 3], [-6, 4, -9, 6, 13, 2.8], [2, 8, 3, 11, 9, 2.2], [-3, -7, -5, -10, 11, 2.4]]) for (let y = 0; y < h; y++) { const u = y / h, k = r * Math.min(1, (1 - u) * 3); grid.box([x + (X - x) * u - k, y, z + (Z - z) * u - k], [x + (X - x) * u + k, y + 1, z + (Z - z) * u + k], (a, Y, b) => t(a + b > x + z + (X - x + Z - z) * u ? .84 : 1.14)) } return { grid, lights: [lamp(0, 1, 0, 3, '#9a7aff', 1.2)] } }
export function wisps() { const grid = new Grid([-10, 0, -10], [10, 34, 10]); for (const [x, y, z, c] of [[-4, 14, 2, '#ffd070'], [5, 22, -3, '#ffb04a'], [1, 9, 6, '#ffe0a0']]) grid.ellipsoid([x, y, z], [1.8, 2.4, 1.8], ink(c, M.fire, .9)); return { grid, lights: [lamp(0, .8, 0, 2.4, '#ffb04a', .8)] } }
export function cage() { const grid = new Grid([-15, 0, -15], [15, 32, 15]); for (const y of [0, 27]) grid.box([-13, y, -13], [13, y + 3, 13], (x, Y, z) => y === 0 || Math.max(Math.abs(x + .5), Math.abs(z + .5)) > 10 ? OLD(.8 + .2 * hash(x >> 2, y, 0, 1)) : IRON(.7)); for (let k = -13; k <= 11; k += 6) for (const [x, z] of [[k, -13], [k, 11], [-13, k], [11, k]]) grid.box([x, 3, z], [x + 2, 27, z + 2], IRON(.95)); return { grid } }
export function log(variant) { const grid = new Grid([-13, 0, -7], [13, 12, 7]); grid.ellipsoid; for (let x = -11; x < 11; x++) for (let y = 0; y < 9; y++) for (let z = -5; z < 5; z++) { const r = Math.hypot(y - 3.6, z + .5); if (r > 4.6 || y < 0) continue; const end = x === -11 || x === 10; grid.set(x, y, z, end ? tones('#c8a070', M.wood)(Math.floor(r) % 2 ? .86 : 1.05) : OLD((.8 + .34 * hash(x >> 3, Math.floor((Math.atan2(y - 3.6, z + .5) + 4) * 3), variant, 2)))) } return { grid } }
export function chest() { const grid = new Grid([-13, 0, -10], [13, 22, 11]), w = tones('#8a5a2a', M.wood), g = tones('#e8ac3c', M.gold); grid.box([-12, 0, -8], [12, 11, 8], (x, y, z) => Math.abs(x + .5) > 10 || y === 0 || y === 10 ? g(.92) : w(.84 + .24 * hash(Math.floor(y / 4), x >> 4, 0, 1))); for (let y = 11; y < 20; y++) { const d = Math.sqrt(Math.max(0, 1 - ((y - 11) / 9) ** 2)) * 8; grid.box([-12, y, Math.round(-d)], [12, y + 1, Math.round(d)], (x, Y, z) => Math.abs(x + .5) > 10 || y === 11 || (x + 100) % 9 === 0 ? g(1.02) : w(1.02)) } grid.box([-3, 7, 8], [3, 14, 10], g(1.15)); grid.box([-1, 9, 10], [1, 12, 11], ink('#2a1a10', M.wood)); return { grid, lights: [lamp(0, .6, .5, 1.6, '#ffd070', .4)] } }
export function lever() { const grid = new Grid([-8, 0, -8], [8, 26, 8]); grid.box([-6, 0, -4], [6, 5, 4], (x, y) => PEBBLE(y === 4 ? 1 : .8)); grid.box([-4, 5, -2], [4, 6, 2], IRON(.8)); grid.line([0, 5, 0], [7, 19, 0], 1.2, OLD(1.1)); grid.ellipsoid([7, 20, 0], [2.4, 2.4, 2.4], RAG(1.1)); return { grid } }
// La colonna che nell'originale fermava il passo senza vedersi: pietre accatastate, legate con la corda, segate in alto come la roccia.
export function column(variant) {
  const seed = 340 + variant * 13, grid = new Grid([-13, 0, -13], [13, ROCK_HEIGHT, 13]);
  for (let y = 0; y < ROCK_HEIGHT; y++) {
    const row = Math.floor(y / 6), foot = y < 5 ? 2.4 : y >= ROCK_HEIGHT - 5 ? 1.4 : 0, r = 8.2 + foot + 1.3 * (hash(row, 1, 0, seed) - .5), dx = Math.round(1.6 * (hash(row, 2, 0, seed) - .5)), dz = Math.round(1.6 * (hash(row, 3, 0, seed) - .5));
    grid.box([-13, y, -13], [13, y + 1, 13], (x, Y, z) => {
      const a = Math.atan2(z + .5 - dz, x + .5 - dx), stone = Math.floor((a / Math.PI + 1) * 3 + (row % 2) * .5), chip = hash(row, stone, 4, seed), d = Math.hypot(x + .5 - dx, z + .5 - dz);
      if (d > r - (chip > .7 ? 1 : 0)) return undefined;
      if (y === ROCK_HEIGHT - 1) return CUT;
      if (y % 6 === 5 && d > r - 1.4) return DEEP(.8);
      return (chip > .86 ? VEIN : ROCK)(.84 + .3 * chip);
    });
  }
  for (const y of variant ? [13, 14, 31, 32] : [22, 23, 24]) { const inner = grid.copy(); grid.box([-12, y, -12], [12, y + 1, 12], (x, Y, z, old) => !old && [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([a, b]) => inner.get(x + a, y, z + b)) ? ROPE(.82 + .24 * ((x + z + y + 60) % 3 === 0)) : old) }
  if (!variant) for (let k = 0; k < 11; k++) for (let x = -3 + (k > 7 ? k - 7 : 0); x < 3 - (k > 8 ? k - 8 : 0); x++) { let z = 12; while (z > 0 && !grid.get(x, 21 - k, z - 1)) z--; grid.set(x, 21 - k, z, RAG(.88 + .2 * (k % 4 === 0))) }
  return { grid };
}
// L'isolotto che galleggia sopra le teste: nell'originale c'era, ma non si disegnava. Un sasso della tana tenuto su da un cristallo.
export function islet() {
  const grid = new Grid([-13, 50, -13], [13, 76, 13]), gem = tones('#ffb04a', M.gem, .3);
  for (let y = 54; y < 64; y++) { const r = 10.5 * Math.pow((y - 53) / 10, .55); grid.cylinder(0, 0, y, y + 1, r, (x, Y, z) => Math.hypot(x + .5, z + .5) > r - 1.6 * hash(x >> 2, y >> 1, z >> 2, 81) ? undefined : y > 61 ? DIRT(.95 + .2 * hash(x >> 1, y, z >> 1, 82)) : ROCK(.78 + .3 * hash(x >> 2, y >> 2, z >> 2, 83))) }
  grid.line([0, 62, 0], [1, 71, 0], 2.2, (x, y, z) => gem(.9 + .3 * ((x + y + z + 90) % 4 === 0))); grid.line([4, 62, 3], [6, 67, 4], 1.4, gem(1)); grid.line([-1, 55, 0], [-1, 51, 0], 1.2, gem(.85));
  return { grid, lights: [lamp(0, 3.4, 0, 3, '#ffb04a', .7)] };
}
// La scala: gradini scavati che salgono verso una luce fredda (l'uscita) o che scendono nel buio.
export function stairs(up) {
  const grid = new Grid([-20, 0, -20], [20, 60, 20]), t = tones('#7a6a5a', M.stone);
  for (let k = 0; k < 7; k++) { const z = 13 - k * 4, h = up ? (k + 1) * 4 : 28 - k * 4; grid.box([-13, 0, z - 4], [13, h, z], (x, y) => t(y === h - 1 ? 1.12 : .74 + .2 * hash(x >> 3, y >> 2, k, 5))) }
  for (const x of [-18, 13]) grid.box([x, 0, -18], [x + 5, 40, 14], (a, y, b) => t(y % 8 === 7 || (b + 40 + (y >> 3) % 2 * 6) % 12 === 0 ? .6 : .82 + .2 * hash(b >> 3, y >> 3, x, 4)));
  grid.box([-18, 0, -20], [18, 46, -17], (x, y) => up && Math.abs(x + .5) < 11 && y >= 28 && y < 40 ? ink('#dff0ff', M.fire, .55) : t(.7)); grid.box([-18, 40, -18], [18, 46, 14], (x, y, z) => Math.abs(x + .5) > 12 ? t(1) : undefined);
  return { grid, lights: [lamp(0, 2.1, .1, 4.5, up ? '#bfe0ff' : '#5a6aff', up ? .5 : .4)] };
}
void pick; void HIDE;
