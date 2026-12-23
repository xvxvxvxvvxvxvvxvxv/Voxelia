// Le bestie della foresta, fatte a mano: nell'originale sono poche scatole, qui si guardano da vicino. Tutte guardano verso +Z.
import { Grid, MATERIAL as M, hash, ink, noise, tones } from '../griglia.mjs';
import { character } from '../blocchi.mjs';

const BONE = tones('#ece4cc', M.bone);

// Ogni pezzo sta nella sua griglia, con il perno dove si piega.
const assemble = (parts, pivots) => { const out = {}; let top = 0; for (const [k, g] of Object.entries(parts)) { out[k] = g.trimmed(); top = Math.max(top, out[k].max[1]) } return { parts: out, pivots, height: top * .05 } };
const canvas = () => new Grid([-20, 0, -28], [20, 44, 30]);

/* Il lupo. Le zampe davanti si chiamano come le braccia (al, ar) e quelle dietro come le gambe (ll, lr):
   braccia e gambe si muovono in opposizione, e in un quadrupede quello è il trotto. */
export function wolf({ fur = '#83848f', back = '#565866', belly = '#c3bfba', eyes = '#ffd040' } = {}, seed = 1) {
  const F = tones(fur, M.hair), B = tones(back, M.hair), W = tones(belly, M.hair), dark = ink('#17151a', M.paint), eye = ink(eyes, M.gem, .35);
  const coat = (y0, y1) => (x, y, z) => { const u = (y - y0) / (y1 - y0) + (hash(x >> 1, y >> 1, z >> 1, seed) - .5) * .22; return u > .72 ? B(.94 + .12 * hash(x, y >> 1, z >> 1, seed)) : u < .2 ? W(.92) : F(.92 + .14 * hash(x >> 1, y >> 1, z >> 1, seed + 1)) };
  const bd = canvas(), hd = canvas(), legs = { al: canvas(), ar: canvas(), ll: canvas(), lr: canvas() };
  for (let z = -13; z < 10; z++) { const u = (z + 13) / 23, w = 4.2 + 2.2 * u + (z > 2 ? 1 : 0), low = 11 - 1.6 * u, top = 20 + 2.4 * u + (z > 2 && z < 9 ? 1 : 0); for (let y = Math.round(low); y < top; y++) { const k = Math.min(1, Math.min(y - low + 1, top - y) / 3), W2 = w * (.62 + .38 * k); bd.box([-W2, y, z], [W2, y + 1, z + 1], coat(low, top)) } }
  for (let k = 0; k < 13; k++) { const w = k < 3 ? 1.4 : k > 10 ? 1.2 : 2.3, y = 19 - k * .55 + (k > 8 ? (k - 8) * .4 : 0); bd.box([-w, y - w, -14 - k], [w, y + w, -13 - k], (x, Y) => k > 10 ? W(1) : Y > y ? B(1) : F(.95)) }
  // Il collo peloso sta con il corpo, la testa gira da sola.
  bd.box([-5, 17, 8], [5, 25, 11], coat(15, 27)); hd.box([-4, 19, 10], [4, 27, 18], coat(17, 28)); hd.box([-5, 20, 12], [5, 26, 16], coat(17, 28));
  hd.box([-2, 19, 18], [2, 23, 24], (x, y) => y > 21 ? B(1.05) : F(1.05)); hd.box([-2, 18, 17], [2, 19, 23], W(1)); hd.box([-1, 22, 23], [1, 24, 25], dark); for (const x of [-2, 1]) hd.box([x, 17, 22], [x + 1, 19, 23], BONE(1.05));
  for (const s of [-1, 1]) { const x = s < 0 ? -4 : 2; hd.box([x, 23, 18], [x + 2, 24, 19], eye); hd.box([x, 24, 18], [x + 2, 25, 19], B(.7)); for (let k = 0; k < 5; k++) hd.box([s < 0 ? -5 + (k >> 1) : 2, 26 + k, 12], [s < 0 ? -2 : 5 - (k >> 1), 27 + k, 14], (X, y, z) => z === 13 && k < 4 ? tones('#b98a80', M.skin)(.9) : B(1)) }
  const leg = (g, x, z, hind) => { for (let y = 0; y < 14; y++) { const w = y > 8 ? 2 : 1.4, d = y > 8 ? (hind ? 3.4 : 2.4) : 1.5, off = hind ? (y < 9 ? -1.5 : 0) : 0; g.box([x - w, y, z + off - d], [x + w, y + 1, z + off + d], (a, Y, b) => y < 9 ? F(.86 + .1 * hash(a, y >> 1, b, seed)) : F(.96)) } g.box([x - 2, 0, z - (hind ? 3 : 1.6)], [x + 2, 2, z + (hind ? 2 : 3)], W(.95)); for (const c of [-2, 0, 1]) g.set(x + c, 0, z + (hind ? 2 : 3), dark) };
  leg(legs.al, -4, 6, false); leg(legs.ar, 4, 6, false); leg(legs.ll, -4, -9, true); leg(legs.lr, 4, -9, true);
  return assemble({ bd, hd, ...legs }, { bd: [0, 15, 0], hd: [0, 22, 10], al: [-4, 13, 6], ar: [4, 13, 6], ll: [-4, 14, -9], lr: [4, 14, -9] });
}

// Lo slime: gelatina con il nocciolo scuro, bollicine e due occhi tondi. Un pezzo solo: saltella tutto intero.
export function slime({ jelly = '#58cf62', core = '#2c7a3a' } = {}, seed = 1) {
  const g = new Grid([-14, 0, -14], [14, 24, 14]), J = tones(jelly, M.gem), C = tones(core, M.gem);
  for (let y = 0; y < 19; y++) { const u = y / 19, r = y < 2 ? 11 + y : 12.4 * Math.pow(1 - u ** 2.6, .5); g.box([-14, y, -14], [14, y + 1, 14], (x, Y, z) => { const X = Math.abs(x + .5), Z = Math.abs(z + .5), d = (X ** 2.6 + Z ** 2.6) ** (1 / 2.6); if (d > r) return undefined; const n = noise(x, y, z, 5, seed); return y < 2 ? C(1.1) : n > .74 ? C(1.35) : n < .24 ? J(1.28) : J(.82 + .34 * Math.round(u * 4) / 4) }) }
  for (const s of [-1, 1]) { const x = s < 0 ? -6 : 3; g.box([x, 7, 10], [x + 3, 12, 14], (X, y, z) => g.get(X, y, z) || z < 13 ? ink('#142414', M.gem) : undefined); g.box([x, 10, 12], [x + 1, 12, 13], ink('#ffffff', M.gem, .2)) }
  g.box([-2, 5, 11], [2, 6, 13], ink('#1d4a26', M.gem)); g.box([-5, 18, -3], [-2, 19, 0], J(1.5)); g.box([-4, 17, 2], [2, 18, 4], J(1.4));
  return { grid: g.trimmed(), height: .95 };
}

// Il troll: il corpo dai dati, la testa a mano; mento largo, zanne in su, muschio al posto dei capelli.
export function troll(model, seed = 1) {
  const made = character(model, seed), neck = made.pivots.hd[1], g = new Grid([-24, neck - 8, -20], [24, neck + 30, 26]), S = tones('#6b8a58', M.skin), D = tones('#4b6440', M.skin), MOSS = tones('#4c7a30', M.leaf), dark = ink('#1a1712', M.earth);
  const put = (x0, y0, z0, x1, y1, z1, fill) => g.box([x0, neck + y0, z0], [x1, neck + y1, z1], fill), rough = (x, y, z) => S(.9 + .18 * hash(x >> 1, y >> 1, z >> 1, seed));
  put(-8, 0, -6, 8, 13, 7, rough); put(-7, 13, -5, 7, 15, 5, rough); put(-9, -2, -4, 9, 6, 9, rough); put(-8, -3, -2, 8, -2, 8, D(1)); // cranio e mento
  put(-8, 10, 7, 8, 12, 10, D(1.1)); for (const s of [-1, 1]) { put(s < 0 ? -6 : 3, 8, 7, s < 0 ? -3 : 6, 10, 8, ink('#ffe25a', M.gem, .4)); put(s < 0 ? -4 : 3, 8, 8, s < 0 ? -3 : 4, 10, 9, dark); for (let k = 0; k < 6; k++) put(s < 0 ? -7 - (k >> 2) : 5 + (k >> 2), 2 + k, 9, s < 0 ? -5 - (k >> 2) : 7 + (k >> 2), 3 + k, 11 - (k > 3 ? 1 : 0), BONE(.95 + k * .02)); put(s < 0 ? -12 : 8, 5, -3, s < 0 ? -8 : 12, 10, 0, D(1)); put(s < 0 ? -13 : 11, 7, -3, s < 0 ? -11 : 13, 9, -1, D(.9)) }
  put(-3, 5, 7, 3, 9, 13, rough); put(-2, 5, 12, -1, 6, 13, dark); put(1, 5, 12, 2, 6, 13, dark); put(-6, 1, 9, 6, 2, 10, dark);
  for (let x = -9; x < 9; x++) for (let z = -7; z < 6; z++) { const n = noise(x, 0, z, 4, seed + 3); if (n > .34) put(x, 14, z, x + 1, 15 + Math.floor(n * 4), z + 1, MOSS(.8 + n * .4)); if (z < -4 && n > .3) put(x, 4 + Math.floor(n * 5), z - 1, x + 1, 15, z, MOSS(.78 + n * .3)) }
  made.parts.hd = g.trimmed(); made.height = made.parts.hd.max[1] * .05;
  return made;
}
