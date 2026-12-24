// Quello che si compra e si vende sul banco di un mercante: visto da vicino e dall'alto, quindi ogni cosa ha una sagoma sua.
import { Grid, MATERIAL as M, hash, ink, light, pick, tones } from '../griglia.mjs';

const CORK = tones('#b08a5a', M.wood), GLASS = ink('#dce8ea', M.gem), TWINE = tones('#c8a870', M.cloth), RED = tones('#c23b2c', M.cloth), KRAFT = tones('#c99e66', M.cloth);
const grid = (x, y, z) => new Grid([-x, 0, -z], [x, y, z]);
const plank = (c, seed) => { const t = tones(c, M.wood); return (x, y, z) => t(.88 + .2 * hash(Math.floor(y / 4), Math.floor(x / 9), 0, seed) + .06 * hash(x, y, z, seed)) };

// Un vetro pieno: il colore è più chiaro dove batte la luce, più scuro in fondo, e in alto resta un dito d'aria.
function vial(g, cx, cz, y0, radius, tall, colour, shape) {
  const inside = (x, y, z) => { const f = (y - y0) / tall, side = (x - cx) / (radius + 1); return f > .8 ? GLASS : ink(light(colour, 1.18 - .42 * side - .3 * (1 - f)), M.gem) };
  if (shape === 'square') g.box([cx - radius, y0, cz - radius], [cx + radius, y0 + tall, cz + radius], inside);
  else g.cylinder(cx, cz, y0, y0 + tall, y => { const t = (y - y0 + .5) / tall; return radius * Math.min(1, .62 + 1.15 * Math.sin(Math.PI * Math.min(.98, t * .8 + .1)) * .62) }, inside);
  const neck = y0 + tall; g.cylinder(cx, cz, neck, neck + 3, radius * .42, GLASS); g.cylinder(cx, cz, neck + 3, neck + 4, radius * .56, GLASS); g.cylinder(cx, cz, neck + 4, neck + 7, radius * .4, y => CORK(1 - .06 * (y % 2)));
  g.cylinder(cx, cz, neck + 1, neck + 2, radius * .5, (x, y, z) => TWINE(.9 + .1 * ((x + z) & 1)));
}

export function potion(colour = '#c8332a', shape = 'round') {
  const g = grid(9, 26, 9); vial(g, 0, 0, 0, shape === 'square' ? 5 : 7, 14, colour, shape);
  if (shape === 'square') { g.box([-4, 4, 5], [4, 10, 6], KRAFT(1.1)); g.box([-2, 6, 6], [2, 8, 7], ink('#5a6470', M.stone)) }
  return { grid: g };
}

// Cinque ampolle nella paglia di una cassetta.
export function potionCrate() {
  const g = grid(15, 24, 12), w = plank('#c08d54', 3); g.box([-14, 0, -11], [14, 9, 11], w); g.box([-12, 2, -9], [12, 9, 9], 0); g.box([-12, 2, -9], [12, 5, 9], (x, y, z) => tones('#d8b862', M.cloth)(.8 + .35 * hash(x, y, z, 8)));
  for (const x of [-14, 13]) g.box([x, 3, -4], [x + 1, 7, 4], 0);
  for (const [x, z] of [[-7, -5], [7, -5], [0, 0], [-7, 5], [7, 5]]) vial(g, x, z, 4, 4.2, 9, '#c8332a');
  return { grid: g };
}

// Un pacco di carta kraft legato col filo rosso: dentro, chissà.
export function mystery() {
  const g = grid(14, 26, 12), paper = (x, y, z) => KRAFT(.94 + .1 * hash(x >> 2, y >> 2, z >> 2, 5) + (y === 0 ? -.1 : 0)); g.box([-12, 0, -10], [12, 18, 10], paper);
  for (const x of [-12, 11]) for (let k = 0; k < 6; k++) g.box([x, 9 - k, -6 + k], [x + 1, 10 + k, 6 - k], (X, y, z) => KRAFT(.84));
  const band = (a, b) => g.box(a, b, (x, y, z) => RED(.95 + .1 * ((x + y + z) & 1))); band([-13, 0, -2], [13, 19, 1]); band([-7, 0, -11], [-4, 19, 11]);
  g.box([-12, 0, -10], [12, 18, 10], paper); band([-1, 18, -11], [1, 19, 11]); band([-13, 18, -1], [13, 19, 1]); for (const s of [-1, 1]) { band([s < 0 ? -1 : -1, 0, s * 10 - (s < 0 ? 1 : 0)], [1, 18, s * 10 + (s < 0 ? 0 : 1)]); band([s * 12 - (s < 0 ? 1 : 0), 0, -1], [s * 12 + (s < 0 ? 0 : 1), 18, 1]) }
  for (const s of [-1, 1]) { g.ellipsoid([s * 5, 21.5, 0], [5, 3.2, 2.4], (x, y, z) => RED(.92 + .16 * (y > 21))); g.ellipsoid([s * 5, 21.5, 0], [2.6, 1.3, 3], 0) } g.box([-2, 19, -2], [2, 23, 2], RED(.8));
  // Il punto di domanda a carboncino, davanti e di sopra non c'è: si guarda di tre quarti.
  const mark = ['.###.', '#...#', '....#', '...#.', '..#..', '.....', '..#..'], coal = ink('#33241a', M.cloth);
  mark.forEach((row, r) => [...row].forEach((c, k) => { if (c === '#') g.box([3 + k, 13 - r, 9], [4 + k, 14 - r, 10], coal) }));
  return { grid: g };
}

export function pickaxe() {
  const g = new Grid([-16, 0, -3], [16, 40, 3]), w = tones('#8a5f38', M.wood), s = tones('#8b949e', M.metal); g.box([-2, 0, -2], [2, 36, 2], (x, y) => w(.9 + .14 * hash(0, y >> 1, 0, 4)));
  for (let x = -15; x < 15; x++) { const a = Math.abs(x + .5) / 15, y = Math.round(35 - 9 * a * a), t = Math.max(1, Math.round(5 - 4 * a)); g.box([x, y - t, a > .75 ? -1 : -2], [x + 1, y + 1, a > .75 ? 1 : 2], s(a > .7 ? 1.25 : 1)) }
  g.box([-3, 29, -3], [3, 38, 3], tones('#5b636d', M.metal)(1)); return { grid: g };
}

// Quello che Borin promette di forgiare: tre lingotti della tinta della rarità, con il martello appoggiato sopra.
export function forging(colour) {
  const g = new Grid([-16, 0, -13], [16, 24, 13]), bar = tones(colour, M.metal), steel = tones('#6d757f', M.metal), wood = tones('#8a5f38', M.wood);
  const ingot = (cx, y, cz, along) => { for (let h = 0; h < 6; h++) { const s = h >> 1, a = 10 - s, b = 4.5 - s; const [w, d] = along ? [a, b] : [b, a]; g.box([Math.round(cx - w), y + h, Math.round(cz - d)], [Math.round(cx + w), y + h + 1, Math.round(cz + d)], (x, Y, z) => bar(h === 5 ? 1.16 : .84 + .05 * h + .05 * hash(x >> 1, Y, z >> 1, 6))) } };
  ingot(0, 0, -6, true); ingot(0, 0, 6, true); ingot(-3, 6, 0, false);
  for (let x = -6; x < 15; x++) g.box([x, 13, -1], [x + 1, 15, 1], wood(.9 + .12 * hash(x >> 2, 0, 0, 3)));
  g.box([-12, 11, -5], [-5, 17, 5], (x, y, z) => steel(z === -5 || z === 4 ? 1.25 : 1)); return { grid: g };
}

// Il raccolto: un sacco aperto con dentro quello che si vende; la legna è una fascina.
const HARVEST = {
  grano: ['#e2b84a', M.leaf, 1], mela: ['#c8402f', M.gem, 3], uova: ['#f1e4cc', M.bone, 3], rosa: ['#c94a6a', M.leaf, 2], cimelio: ['#b08a3e', M.gold, 2], conchiglia: ['#f0c9b0', M.bone, 2], scarab: ['#d9a62e', M.gold, 2],
  ghiaccio: ['#a8dcf0', M.gem, 2], pietra: ['#8d8f94', M.stone, 3], argilla: ['#b56a45', M.earth, 3], ferro: ['#9a8478', M.metal, 2], carbone: ['#2f2d32', M.stone, 2], rame: ['#c4774a', M.metal, 2], marmo: ['#e8e6e0', M.stone, 3], pepita: ['#f0c23a', M.gold, 2], gemma: ['#4fb8a0', M.gem, 2], lunare: ['#b9e6d6', M.leaf, 2],
};
export const HARVESTS = [...Object.keys(HARVEST), 'legna'];
export function harvest(id) {
  if (id === 'legna') return firewood();
  const g = grid(13, 26, 13), [colour, material, lump] = HARVEST[id], t = tones(colour, material), sack = tones('#c7a978', M.cloth);
  g.cylinder(0, 0, 0, 15, y => 8.6 + 2.6 * Math.sin(Math.PI * Math.min(1, (y + 3) / 15)), (x, y, z) => sack(.88 + .1 * ((x + y) & 1) + .1 * hash(x >> 1, y >> 1, z >> 1, 2)));
  g.cylinder(0, 0, 14, 17, 10.6, (x, y, z) => sack(1.06 + .06 * (y & 1))); g.cylinder(0, 0, 13, 17, 8.4, 0); g.cylinder(0, 0, 12, 14, 8.4, t(.7));
  for (let x = -8; x < 8; x += lump) for (let z = -8; z < 8; z += lump) { if (Math.hypot(x + lump / 2, z + lump / 2) > 7.6) continue; const h = hash(x, z, 1, 9), y = 14 + Math.round(3.4 * (1 - Math.hypot(x + 1, z + 1) / 9) + 1.4 * h); g.box([x, 13, z], [x + lump, y + Math.max(1, lump - 1), z + lump], t(.82 + .4 * h)) }
  return { grid: g };
}
function firewood() {
  const g = new Grid([-16, 0, -11], [16, 20, 11]), bark = tones('#6f4d33', M.wood), core = tones('#d9b27c', M.wood);
  for (const [z, y] of [[-7, 3], [0, 3], [7, 3], [-3, 9], [4, 9], [0, 15]]) for (let x = -15; x < 15; x++) for (let a = -4; a < 4; a++) for (let b = -4; b < 4; b++) { const r = Math.hypot(a + .5, b + .5); if (r < 3.7) g.set(x, y + a, z + b, x === -15 || x === 14 ? core(r > 2.9 ? .62 : 1 - .12 * (Math.floor(r) & 1)) : bark(.86 + .24 * hash(x >> 2, a, b + z, 7))) }
  for (const x of [-9, 7]) g.recolor((X, y, z, v, was) => X >= x && X < x + 2 && [[0, 1, 0], [0, 0, 1], [0, 0, -1]].some(([, j, k]) => !was.get(X, y + j, z + k)) ? TWINE(1) : undefined); return { grid: g };
}
