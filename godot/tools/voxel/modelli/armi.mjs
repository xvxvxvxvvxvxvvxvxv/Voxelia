/* Le armi come si impugnano e gli scudi al braccio. Un voxel è sempre 5 cm.
   Le armi stanno in piedi con il pugno in (0, 0, 0): il manico passa per la colonna x 0, z 0 e il perno è il centro di quel voxel.
   Il pugno è alto 3 e largo 4, e il polso gira: guardie e pomoli stanno fuori da y −3…3. Il filo guarda +z, dove va un colpo dall'alto. */
import { DYE, Grid, MATERIAL as M, dyed, hash, ink, tones } from '../griglia.mjs';

export const RARE = dyed(DYE.rarity, M.metal), RARE_GEM = dyed(DYE.rarity, M.gem, 0, [1.04, 1.04, 1.04]), RARE_CLOTH = dyed(DYE.rarity, M.cloth), RARE_LIGHT = dyed(DYE.rarity, M.gem, .22);
export const STEEL = tones('#a8b0bc', M.metal), IRON = tones('#565b66', M.metal), GOLD = tones('#d9a441', M.gold), BONE = tones('#e8e0c8', M.bone);
const HIDE = tones('#6b4428', M.leather), WOOD = tones('#7a5230', M.wood), BLACK = tones('#2a2730', M.leather), RED = tones('#b23a3a', M.cloth);
export const GRIP = [.5, .5, .5];

const canvas = () => new Grid([-12, -12, -14], [13, 48, 18]);
// Estremi compresi: con le misure dispari il centro è un voxel, non una linea.
const put = (g, x0, x1, y0, y1, z0, z1, fill) => g.box([x0, y0, z0], [x1 + 1, y1 + 1, z1 + 1], fill);
const wrap = (g, y0, y1, T = HIDE) => put(g, 0, 0, y0, y1, 0, 0, (x, y) => T(((y % 2) + 2) % 2 ? .84 : 1.1));
const shaft = (g, y0, y1, T = WOOD) => put(g, 0, 0, y0, y1, 0, 0, (x, y) => T(.9 + .18 * hash(y >> 3, 0, 0, 5)));
const pommel = (g, y = -4) => { put(g, -1, 1, y, y + 1, -1, 1, GOLD(.96)); put(g, 0, 0, y - 1, y - 1, 0, 0, GOLD(.8)); for (const x of [-1, 1]) g.set(x, y, 0, RARE_GEM(1)) };
/* Una lama nel piano y-z: `spans` dà, per ogni riga da y0 in su, [dietro, davanti]; il bordo che taglia è più chiaro. */
function blade(g, y0, spans, T = RARE, { rib = 0, one = false } = {}) {
  spans.forEach(([a, b], k) => { const y = y0 + k; for (let z = a; z <= b; z++) { const next = spans[k + 1], tip = !next || z < next[0] || z > next[1]; g.set(0, y, z, T(z === b && b > a || tip ? 1.2 : z === a && b > a ? (one ? .7 : 1.14) : .9)) } if (k < rib) for (const x of [-1, 1]) g.set(x, y, Math.round((a + b) / 2), T(.76)) });
}
const rows = (n, f) => Array.from({ length: n }, (_, k) => f(k));

const DRAW = {
  swd(g) { pommel(g); wrap(g, -2, 2); put(g, -1, 1, 3, 3, -4, 4, (x, y, z) => Math.abs(z) === 4 ? x ? 0 : GOLD(1.1) : GOLD(.96)); for (const z of [-4, 4]) g.set(0, 4, z, GOLD(1.1)); blade(g, 4, [...rows(17, () => [-1, 1]), [-1, 1], [0, 1], [0, 0]], RARE, { rib: 13 }); for (const x of [-1, 1]) g.set(x, 4, 0, RARE_GEM(1.1)) },
  dag(g) { put(g, 0, 0, -4, -3, 0, 0, GOLD(1)); put(g, -1, 1, -4, -4, 0, 0, GOLD(.9)); wrap(g, -2, 2); put(g, 0, 0, 3, 3, -3, 3, GOLD(1)); for (const x of [-1, 1]) g.set(x, 3, 0, RARE_GEM(1)); for (const z of [-3, 3]) g.set(0, 4, z, GOLD(1.1)); blade(g, 4, [...rows(8, () => [-1, 1]), [0, 1], [0, 0]], RARE, { rib: 5 }) },
  axe(g) { shaft(g, -5, 19); wrap(g, -2, 2); put(g, -1, 1, -5, -5, -1, 1, GOLD(.95)); put(g, -1, 1, 11, 17, -1, 1, (x, y) => IRON(y === 11 || y === 17 ? 1.3 : 1)); for (let y = 8; y <= 20; y++) { const k = Math.abs(y - 14) / 6, end = 7 - Math.round(k * k * 1.6), from = k > .55 ? Math.round(2 + 3.4 * k) - 1 : 2; put(g, 0, 0, y, y, from, end, (x, Y, z) => RARE(z >= end - 1 ? 1.2 : z === from ? .74 : .94)) } put(g, 0, 0, 13, 15, -4, -2, (x, y, z) => z === -4 && y !== 14 ? 0 : IRON(1.1)); put(g, 0, 0, 20, 21, 0, 0, GOLD(1)); for (const x of [-1, 1]) g.set(x, 14, 0, RARE_GEM(1.1)) },
  ham(g) { shaft(g, -5, 12); wrap(g, -2, 2); put(g, -1, 1, -5, -5, -1, 1, GOLD(.95)); put(g, -3, 3, 12, 18, -6, 6, (x, y, z) => { const e = (Math.abs(x) === 3 ? 1 : 0) + (y === 12 || y === 18 ? 1 : 0), far = Math.abs(z); if (e > 1 || (e && far === 6)) return undefined; return far === 3 ? GOLD(1) : far === 6 ? RARE(1.14) : far > 3 ? RARE(1) : RARE(.84) }); put(g, -1, 1, 19, 19, -1, 1, GOLD(1)); for (const x of [-4, 4]) put(g, x, x, 14, 16, -1, 1, (X, y, z) => y === 15 && !z ? RARE_GEM(1.1) : GOLD(.94)) },
  spr(g) { shaft(g, -7, 24); wrap(g, -2, 3); g.set(0, -7, 0, IRON(1.2)); put(g, -1, 1, 23, 24, -1, 1, (x, y) => Math.abs(x) && y === 24 ? GOLD(1.1) : GOLD(.95)); blade(g, 25, [[0, 0], [-1, 1], [-2, 2], [-2, 2], [-2, 2], [-1, 1], [-1, 1], [0, 0], [0, 0]], RARE, { rib: 6 }); put(g, 1, 1, 19, 22, 0, 0, RED(1)); put(g, -1, -1, 18, 22, 0, 0, RED(.86)); put(g, 0, 0, 20, 22, -1, -1, RED(1.1)) },
  tri(g) { shaft(g, -7, 21); wrap(g, -2, 3); g.set(0, -7, 0, IRON(1.2)); put(g, -1, 1, 20, 21, -1, 1, GOLD(.95)); put(g, 0, 0, 22, 23, -4, 4, (x, y, z) => y === 23 && Math.abs(z) > 0 && Math.abs(z) < 4 ? RARE(.8) : RARE(1)); for (const z of [-4, 4]) { put(g, 0, 0, 24, 29, z, z, (x, y) => RARE(y > 27 ? 1.24 : 1.02)); g.set(0, 27, z + Math.sign(z), RARE(1.2)) } put(g, 0, 0, 24, 32, 0, 0, (x, y) => RARE(y > 30 ? 1.24 : 1)); for (const z of [-1, 1]) g.set(0, 29, z, RARE(1.16)); for (const x of [-1, 1]) g.set(x, 22, 0, RARE_GEM(1.1)) },
  stf(g) { shaft(g, -7, 20); wrap(g, -2, 3); g.set(0, -7, 0, GOLD(.9)); put(g, -1, 1, 19, 20, -1, 1, GOLD(1)); for (const [x, z] of [[2, 0], [-2, 0], [0, 2], [0, -2]]) { put(g, x, x, 21, 24, z, z, (X, y) => GOLD(y === 24 ? 1.16 : .94)); g.set(x / 2, 21, z / 2, GOLD(.86)) } put(g, -1, 1, 22, 26, -1, 1, (x, y, z) => x && z ? undefined : RARE_LIGHT((x + y + z) & 1 ? 1.14 : .94)); put(g, 0, 0, 21, 28, 0, 0, RARE_LIGHT(1.2)) },
  scy(g) { shaft(g, -7, 25); wrap(g, -2, 3); put(g, 0, 0, 10, 11, 1, 3, (x, y, z) => y === 11 && z < 3 ? undefined : WOOD(.8)); put(g, -1, 1, 23, 26, -1, 1, (x, y) => GOLD(y === 23 || y === 26 ? 1.1 : .86)); const top = [26, 27, 27, 27, 27, 26, 26, 25, 25, 24, 23, 22, 21]; top.forEach((t, k) => { const low = t - [3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 1, 1, 0][k]; put(g, 0, 0, low, t, 2 + k, 2 + k, (x, y) => RARE(y === low ? 1.24 : y === t ? .72 : .95)) }); put(g, 0, 0, 24, 25, -3, -2, (x, y, z) => z === -3 && y === 25 ? 0 : IRON(1.1)); for (const x of [-1, 1]) g.set(x, 25, 0, RARE_GEM(1.1)) },
  kat(g) { put(g, 0, 0, -5, 2, 0, 0, (x, y) => (y & 1 ? ink('#d9c48a', M.cloth) : BLACK(1.1))); g.set(0, -5, 0, GOLD(1)); put(g, -2, 2, 3, 3, -2, 2, (x, y, z) => Math.abs(x) === 2 && Math.abs(z) === 2 ? 0 : Math.abs(x) === 2 || Math.abs(z) === 2 ? GOLD(1.08) : IRON(.8)); put(g, 0, 0, 4, 4, 0, 1, GOLD(1)); blade(g, 5, rows(20, k => { const c = -Math.round((k / 19) ** 2 * 4); return [c + (k === 19 ? 1 : 0), c + 1] }), RARE, { one: true }) },
  sci(g) { pommel(g); wrap(g, -2, 2); put(g, 0, 0, 3, 3, -3, 3, GOLD(1)); g.set(0, 4, -3, GOLD(1.1)); g.set(0, 2, 3, GOLD(1.1)); for (const x of [-1, 1]) g.set(x, 3, 0, RARE_GEM(1)); blade(g, 4, [[-1, 1], [-1, 1], [-1, 1], [-1, 1], [-1, 2], [-1, 2], [-1, 2], [-2, 2], [-2, 2], [-3, 2], [-3, 2], [-4, 1], [-5, 1], [-6, 0], [-6, -1], [-6, -3], [-6, -5]], RARE, { one: true, rib: 6 }) },
  mzc(g) { shaft(g, -5, 12); wrap(g, -2, 2); put(g, -1, 1, -5, -5, -1, 1, IRON(1.1)); put(g, -1, 1, 11, 12, -1, 1, GOLD(1)); put(g, -2, 2, 13, 17, -2, 2, (x, y, z) => { const e = [x, y - 15, z].filter(v => Math.abs(v) === 2).length; return e > 2 ? 0 : IRON(e > 1 ? 1.24 : 1) }); for (const [x, y, z] of [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 0, -1]]) for (let k = 3; k < 5; k++) g.set(x * k, 15 + y * k, z * k, RARE(k === 4 ? 1.24 : .96)); for (const [a, b] of [[1, 1], [1, -1], [-1, 1], [-1, -1]]) { g.set(0, 15 + a * 3, b * 3, RARE(1.16)); g.set(0, 15 + a * 2, b * 2, RARE(.9)) } },
  fla(g) { shaft(g, -5, 9); wrap(g, -2, 3); put(g, -1, 1, -5, -5, -1, 1, GOLD(.95)); put(g, -1, 1, 9, 10, -1, 1, (x, y) => IRON(y === 10 ? 1.2 : 1)) },
  hal(g) { shaft(g, -7, 26); wrap(g, -2, 3); g.set(0, -7, 0, IRON(1.2)); put(g, -1, 1, 17, 26, -1, 1, (x, y, z) => x && z ? 0 : IRON(y === 17 || y === 26 ? 1.3 : .94)); for (let y = 15; y <= 26; y++) { const k = Math.abs(y - 21) / 6, end = 6 - (k > .8 ? 1 : 0), from = k > .6 ? 4 : 2; put(g, 0, 0, y, y, from, end, (x, Y, z) => RARE(z === end ? 1.22 : z === from ? .76 : .94)) } put(g, 0, 0, 20, 22, -3, -2, IRON(1.1)); put(g, 0, 0, 19, 21, -4, -4, RARE(1.1)); g.set(0, 18, -5, RARE(1.2)); g.set(0, 19, -5, RARE(1.1)); blade(g, 27, [[-1, 1], [-1, 1], [-1, 1], [-1, 1], [0, 1], [0, 0], [0, 0]], RARE, { rib: 3 }) },
  gsw(g) { pommel(g, -5); wrap(g, -3, 2); put(g, -1, 1, 3, 4, -5, 5, (x, y, z) => (Math.abs(z) > 3 && x) || (y === 4 && Math.abs(z) < 5 && Math.abs(z) > 1) ? 0 : GOLD(Math.abs(z) === 5 ? 1.12 : .95)); for (const x of [-2, 2]) g.set(x, 3, 0, RARE_GEM(1.1)); blade(g, 5, [[-1, 1], [-1, 1], [-2, 2], ...rows(18, () => [-2, 2]), [-2, 2], [-1, 2], [-1, 1], [0, 0]], RARE, { rib: 20 }); for (const z of [-3, 3]) g.set(0, 7, z, IRON(1.1)) },
  stc(g) { pommel(g, -4); wrap(g, -2, 2, BLACK); put(g, -2, 2, 3, 3, -2, 2, (x, y, z) => Math.abs(x) + Math.abs(z) > 3 ? 0 : GOLD(Math.abs(x) + Math.abs(z) > 1 ? 1.08 : .8)); put(g, 0, 0, 4, 4, -4, 4, GOLD(1.05)); put(g, 0, 0, -3, 2, 3, 3, GOLD(1)); g.set(0, -4, 2, GOLD(1)); put(g, 0, 0, 5, 27, 0, 0, (x, y) => RARE(y > 24 ? 1.24 : y & 1 ? .98 : 1.08)); for (const x of [-1, 1]) g.set(x, 4, 0, RARE_GEM(1.1)); put(g, 0, 0, 5, 7, -1, 1, (x, y, z) => z ? RARE(.8) : undefined) },
  bip(g) { shaft(g, -5, 20); wrap(g, -2, 2); put(g, -1, 1, -5, -5, -1, 1, GOLD(.95)); put(g, -1, 1, 11, 18, -1, 1, (x, y) => IRON(y === 11 || y === 18 ? 1.3 : 1)); for (let y = 8; y <= 21; y++) { const k = Math.abs(y - 14.5) / 6.5, end = 7 - Math.round(k * k * 1.6), from = k > .5 ? Math.round(2 + 3 * k) - 1 : 2; for (const s of [-1, 1]) for (let z = from; z <= end; z++) g.set(0, y, z * s, RARE(z >= end - 1 ? 1.2 : z === from ? .74 : .94)) } put(g, 0, 0, 21, 24, 0, 0, (x, y) => RARE(y > 22 ? 1.24 : 1)); for (const x of [-1, 1]) put(g, x, x, 14, 15, 0, 0, RARE_GEM(1.1)) },
  wrh(g) { shaft(g, -6, 16); wrap(g, -2, 3); put(g, -1, 1, -6, -6, -1, 1, GOLD(.95)); put(g, -1, 1, 14, 20, -1, 1, (x, y) => y === 14 || y === 20 ? GOLD(1) : IRON(1)); put(g, -2, 2, 15, 19, 2, 6, (x, y, z) => { const e = (Math.abs(x) === 2 ? 1 : 0) + (y === 15 || y === 19 ? 1 : 0); return z === 3 && e ? 0 : z === 2 && e ? 0 : e > 1 ? 0 : RARE(z === 6 ? 1.2 : z === 4 ? .8 : .96) }); [[16, 18], [16, 18], [16, 17], [15, 17], [15, 16], [14, 15], [14, 14]].forEach(([a, b], k) => put(g, 0, 0, a, b, -2 - k, -2 - k, RARE(k > 4 ? 1.24 : .94))); put(g, 0, 0, 21, 25, 0, 0, (x, y) => RARE(y > 23 ? 1.24 : 1)); for (const x of [-2, 2]) g.set(x, 17, 0, RARE_GEM(1.1)) },
  run(g) { const rune = ink('#7affea', M.gem, .4); shaft(g, -7, 5); wrap(g, -2, 3); [[6, 11, 1], [12, 17, 0], [18, 21, 1]].forEach(([a, b, z]) => put(g, 0, 0, a, b, z, z, (x, y) => WOOD(.84 + .2 * hash(y >> 1, 3, 0, 5)))); for (const [y, z] of [[5, 1], [12, 1], [17, 1]]) g.set(0, y, z, WOOD(.8)); for (const [y, z] of [[9, 1], [15, 0], [20, 1]]) put(g, -1, 1, y, y, z - 1, z + 1, RARE(1)); for (const [y, x] of [[7, 0], [13, 0]]) for (const z of [y === 7 ? 2 : 1]) g.set(x, y, z, rune); /* due corna di legno che abbracciano la runa sospesa */ for (const s of [-1, 1]) { put(g, 0, 0, 22, 23, 1 + s * 2, 1 + s * 2, WOOD(.9)); g.set(0, 22, 1 + s, WOOD(.84)); put(g, 0, 0, 24, 28, 1 + s * 3, 1 + s * 3, WOOD(1)); put(g, 0, 0, 29, 30, 1 + s * 2, 1 + s * 2, (x, y) => RARE(y === 30 ? 1.2 : 1)) } put(g, 0, 0, 22, 22, 1, 1, RARE(1)); put(g, -1, 1, 24, 28, 0, 2, (x, y, z) => Math.abs(x) + Math.abs(y - 26) + Math.abs(z - 1) > 2 ? 0 : x || y !== 26 || z !== 1 ? ink('#7affea', M.gem, .4) : ink('#ffffff', M.gem, .4)) },
  drl(g) { shaft(g, -7, 21); wrap(g, -2, 3, RED); g.set(0, -7, 0, GOLD(1)); put(g, -1, 1, 20, 22, -1, 1, (x, y) => GOLD(y === 21 ? .84 : 1.06)); put(g, 0, 0, 17, 19, 1, 1, RED(1.1)); put(g, 0, 0, 16, 19, -1, -1, RED(.9)); put(g, 1, 1, 17, 19, 0, 0, RED(1)); put(g, -1, -1, 18, 19, 0, 0, RED(.86)); /* testa di drago: due corna all'indietro, gli occhi, e la lama che esce dalla bocca */ put(g, -1, 1, 23, 26, -2, 2, (x, y, z) => x && Math.abs(z) === 2 ? 0 : RARE(y === 23 ? .76 : Math.abs(z) === 2 ? 1.1 : .92)); for (const s of [-1, 1]) { put(g, 0, 0, 22, 23, s * 3, s * 3, BONE(1)); put(g, 0, 0, 20, 21, s * 4, s * 4, BONE(1.05)); for (const x of [-1, 1]) g.set(x, 25, s, ink('#ffd84a', M.gem, .15)) } blade(g, 27, [[-2, 2], [-1, 1], [-1, 1], [-1, 1], [0, 1], [0, 0], [0, 0]], RARE, { rib: 3 }) },
  gla(g) { shaft(g, -7, 21); wrap(g, -2, 3); g.set(0, -7, 0, IRON(1.2)); put(g, -1, 1, 20, 22, -1, 1, (x, y) => GOLD(y === 21 ? .84 : 1.06)); put(g, 0, 0, 17, 19, -1, -1, RED(1)); blade(g, 23, [[-1, 1], [-1, 2], [-2, 2], [-1, 3], [-1, 3], [-1, 3], [-1, 3], [-2, 3], [-2, 2], [-3, 2], [-3, 1], [-4, 0], [-4, -2]], RARE, { one: true, rib: 5 }); g.set(0, 26, -2, RARE(1.1)); for (const x of [-1, 1]) g.set(x, 24, 0, RARE_GEM(1.1)) },
  // Le due armi dei capi della fetta: leggendarie, e nessun'altra ha la loro sagoma.
  troll(g) {
    const bark = (x, y, z) => WOOD([.72, .84, .94, 1.04][Math.floor(4 * hash(x, y >> 2, z, 17))]); shaft(g, -5, 5); wrap(g, -2, 3); put(g, -1, 1, -5, -4, -1, 1, IRON(.9));
    const wide = [1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 4, 3, 3]; wide.forEach((r, k) => { const y = 5 + k, off = k > 8 ? 1 : 0; for (let x = -r; x <= r; x++) for (let z = -r; z <= r; z++) if (x * x + z * z <= r * r + (r > 1 ? 1 : 0)) g.set(x, y, z + off, k === 15 ? WOOD(1.24) : bark(x, y, z)) });
    for (const y of [9, 16]) { const r = y === 9 ? 3 : 5, o = y === 9 ? 0 : 1; for (let x = -r; x <= r; x++) for (let z = -r; z <= r; z++) { const d = x * x + z * z; if (d <= r * r + 1 && d > (r - 1) ** 2 + 1) g.set(x, y, z + o, RARE(1)) } }
    for (const [x, y, z] of [[0, 13, 6], [0, 19, 6], [0, 13, -4], [0, 19, -4], [5, 13, 1], [-5, 13, 1], [4, 19, 1], [-4, 19, 1]]) { const d = Math.sign(z - 1) * (x ? 0 : 1), e = Math.sign(x); g.set(x, y, z, BONE(.94)); g.set(x + e, y, z + d, BONE(1.05)); g.set(x + e, y + 1, z + d, BONE(1.1)) }
    for (const [x, z] of [[-1, 1], [0, 2], [1, 0], [2, 1], [-2, 0]]) g.set(x, 21, z, tones('#4c7a30', M.leaf)(.8 + .3 * hash(x, z))); g.set(-3, 15, 4, tones('#4c7a30', M.leaf)(1));
  },
  re_goblin(g) {
    put(g, 0, 0, -5, 6, 0, 0, (x, y) => BONE(y % 3 === 0 ? .8 : 1)); put(g, -1, 1, -5, -5, -1, 1, BONE(1.05)); put(g, -1, 1, -4, -4, 0, 0, BONE(.9)); wrap(g, -2, 2, HIDE); put(g, -1, 1, 5, 6, -1, 1, GOLD(1));
    // La mannaia: una lastra larga, il dorso d'oro, il filo sbeccato, il buco per appenderla.
    for (let y = 7; y <= 22; y++) for (let z = -2; z <= 7; z++) { const chip = z === 7 && [10, 15, 16, 20].includes(y); if (chip || (y === 22 && z > 5) || (y === 7 && z > 6) || (y >= 18 && y <= 19 && z >= 0 && z <= 1)) continue; const edge = z >= 6 || (z === 5 && [10, 15, 16, 20].includes(y)); g.set(0, y, z, z === -2 ? GOLD(y & 1 ? .9 : 1.05) : edge ? RARE(1.24) : RARE((y >> 2) & 1 ? .84 : .92)) }
    for (const x of [-1, 1]) { put(g, x, x, 8, 21, -2, -1, (X, y, z) => z === -2 ? GOLD(y & 1 ? .9 : 1.05) : IRON(.9)); put(g, x, x, 11, 14, 2, 4, (X, y, z) => (y === 14 && z === 3) ? 0 : y === 11 ? GOLD(.9) : z === 3 && y === 12 ? RARE_GEM(1.1) : GOLD(1.08)) } // la coroncina del re
    put(g, 0, 0, 23, 24, -2, -1, (x, y, z) => y === 24 && z === -1 ? 0 : GOLD(1.1)); put(g, 0, 0, 7, 9, -4, -3, (x, y, z) => z === -4 && y !== 9 ? 0 : RED(1)); // uno straccio rosso
  },
};
export const WEAPONS = Object.keys(DRAW).filter(k => k.length === 3), UNIQUES = Object.keys(DRAW).filter(k => k.length > 3);

// Il flagello ha la palla appesa: catena e palla pendono dal loro perno, in cima al manico.
function flailBall() {
  const g = canvas(); [[0, 0], [1, 1], [0, 2], [1, 3], [0, 4]].forEach(([o, k]) => { if (o) { g.set(-1, -k, 0, IRON(1.2)); g.set(1, -k, 0, IRON(1.2)); g.set(0, -k, 0, IRON(1)) } else { g.set(0, -k, -1, IRON(1.2)); g.set(0, -k, 1, IRON(1.2)); g.set(0, -k, 0, IRON(1)) } });
  const c = -7; put(g, -2, 2, c - 2, c + 2, -2, 2, (x, y, z) => { const e = [x, y - c, z].filter(v => Math.abs(v) === 2).length; return e > 2 ? 0 : IRON(e > 1 ? 1.24 : 1) });
  for (const [x, y, z] of [[1, 0, 0], [-1, 0, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]]) { g.set(x * 3, c + y * 3, z * 3, RARE(.96)); g.set(x * 4, c + y * 4, z * 4, RARE(1.24)) }
  return g;
}

export function weapon(type) {
  const g = canvas(); DRAW[type](g); const parts = { all: g.trimmed() }, pivots = { all: GRIP };
  if (type === 'fla') { parts.palla = flailBall().trimmed(); pivots.palla = [.5, 1, .5] }
  return { parts, pivots, height: g.trimmed().max[1] * .05, options: { bottom: true } };
}
// Il flagello intero, per le icone: la palla appesa di lato.
export function wholeWeapon(type) { const g = canvas(); DRAW[type](g); if (type === 'fla') { const b = flailBall(); b.each((x, y, z, v) => g.set(x, 11 - z + 0, -y + 1, v)) } return g.trimmed() }

/* ---- scudi: la faccia guarda +z, il braccio passa per l'origine. Dietro z 3 non c'è altro che la cinghia. ---- */
const OUTLINE = {
  kite: y => y > 1 ? (y > 7 ? 4 : 5) : 5 + Math.floor((y - 1) * .56), buck: y => [4, 4, 4, 3, 2][Math.abs(y)] ?? -1, pav: y => y > 8 ? 9 - y + 4 : y < -8 ? 4 : 5, tor: y => y > 8 ? 4 : 5,
  rot: y => [6, 6, 6, 5, 5, 4, 2][Math.abs(y)] ?? -1, chi: y => y > 0 ? 5 : 5 + Math.floor(y * .62), ara: y => y > -2 ? 5 : 5 + Math.floor((y + 1) * .72), dra: y => y > 5 ? 5 : y > -3 ? 5 : 5 + Math.floor((y + 2) * .8), cri: y => 5 - Math.floor(Math.max(0, Math.abs(y - .5) - 3) * .8),
};
const HEIGHT = { kite: [-8, 8], buck: [-4, 4], pav: [-9, 10], tor: [-9, 9], rot: [-6, 6], chi: [-7, 7], ara: [-7, 7], dra: [-8, 7], cri: [-7, 8] };
export const SHIELDS = Object.keys(HEIGHT);
export function shield(type) {
  const g = canvas(), half = OUTLINE[type], [low, high] = HEIGHT[type], inside = (x, y) => y >= low && y <= high && Math.abs(x) <= half(y), rim = (x, y) => !inside(x + 1, y) || !inside(x - 1, y) || !inside(x, y + 1) || !inside(x, y - 1);
  const crystal = dyed(DYE.rarity, M.gem, .1), face = {
    kite: (x, y) => RARE(((x + 6) >> 2) & 1 ? .92 : 1), buck: () => RARE(1), pav: (x) => RARE(Math.abs(x) === 2 ? .76 : 1), tor: (x, y) => RARE(y % 4 === 0 ? .82 : 1), rot: (x, y) => { const a = Math.floor((Math.atan2(y, x) / Math.PI + 1) * 4); return a & 1 ? RARE(1) : WOOD(1) },
    chi: (x, y) => RARE((x + y + 20) % 4 === 0 ? .8 : .98), ara: (x, y) => (x < 0) === (y > 0) ? RARE(1) : BONE(1), dra: (x, y) => RARE((y & 1 ? x + 1 : x) & 2 ? .84 : 1.02), cri: (x, y) => crystal((x + 2 * y + 40) % 5 < 2 ? 1.2 : .94),
  }[type], border = type === 'chi' ? IRON : type === 'dra' ? n => RARE(n * .7) : type === 'cri' ? n => crystal(n * 1.24) : GOLD;
  for (let y = low; y <= high; y++) for (let x = -half(y); x <= half(y); x++) { const bent = type === 'tor' && Math.abs(x) > 3 ? -1 : 0, r = rim(x, y); g.set(x, y, 4 + bent, r ? border(1.02) : face(x, y)); g.set(x, y, 3 + bent, r ? border(.84) : WOOD((x + 8) & 2 ? .84 : 1)) }
  const on = (x0, x1, y0, y1, z0, z1, fill) => put(g, x0, x1, y0, y1, z0, z1, fill);
  ({
    kite() { on(0, 0, -6, 7, 5, 5, GOLD(1.04)); on(-4, 4, 3, 3, 5, 5, GOLD(1.04)); on(-1, 1, 2, 4, 5, 6, (x, y, z) => z === 6 ? (x || y !== 3 ? 0 : RARE_GEM(1.1)) : GOLD(.94)) },
    buck() { on(-2, 2, -2, 2, 5, 5, (x, y) => Math.abs(x) + Math.abs(y) > 3 ? 0 : GOLD(.94)); on(-1, 1, -1, 1, 6, 6, GOLD(1.06)); g.set(0, 0, 7, RARE_GEM(1.1)) },
    pav() { on(0, 0, -8, 8, 5, 5, RARE(1.16)); for (const y of [-6, 6]) on(-4, 4, y, y, 5, 5, GOLD(1)); on(-1, 1, -1, 1, 5, 6, (x, y, z) => z === 6 ? (x || y ? 0 : RARE_GEM(1.1)) : GOLD(1)) },
    tor() { on(0, 0, -7, 7, 5, 5, GOLD(1)); on(-3, 3, 0, 0, 5, 5, GOLD(1)); on(-1, 1, -1, 1, 5, 6, (x, y, z) => z === 6 && (x || y) ? 0 : RARE(1.14)) },
    rot() { on(-2, 2, -2, 2, 5, 5, (x, y) => Math.abs(x) + Math.abs(y) > 3 ? 0 : IRON(1.1)); on(-1, 1, -1, 1, 6, 6, IRON(1.3)); g.set(0, 0, 7, GOLD(1.1)); for (const [x, y] of [[4, 0], [-4, 0], [0, 4], [0, -4]]) g.set(x, y, 5, IRON(1.2)) },
    chi() { for (const [x, y] of [[-3, 4], [3, 4], [0, 1], [-3, -1], [3, -1], [0, -4]]) { on(x - 1, x + 1, y - 1, y + 1, 5, 5, (X, Y) => X !== x && Y !== y ? 0 : IRON(1)); g.set(x, y, 6, STEEL(1.1)); g.set(x, y, 7, STEEL(1.3)) } },
    ara() { on(0, 0, -5, 6, 5, 5, GOLD(1)); on(-4, 4, 1, 1, 5, 5, GOLD(1)); on(2, 3, 3, 5, 5, 5, (x, y) => y === 4 || x === 2 ? RARE_GEM(1) : 0); on(-3, -2, -3, -1, 5, 5, (x, y) => y === -2 || x === -2 ? RARE_GEM(1) : 0) },
    dra() { on(-2, 2, -6, 0, 5, 5, (x, y) => Math.abs(x) === 2 && y < -4 ? 0 : RARE(y === 0 ? 1.1 : .76)); on(-1, 1, -5, -2, 6, 6, (x, y) => y === -5 ? ink('#1a0e12', M.earth) : RARE(.9)); for (const s of [-1, 1]) { on(s * 3, s * 3, 1, 3, 5, 5, (x, y) => y === 2 ? ink('#ffd84a', M.gem, .15) : RARE(.7)); g.set(s * 2, 2, 5, ink('#ffd84a', M.gem, .15)); g.set(s, -6, 6, BONE(1.1)); on(s * 5, s * 5, 8, 9, 4, 4, BONE(1)); on(s * 6, s * 6, 9, 11, 4, 4, (x, y) => BONE(y === 11 ? 1.2 : 1.05)) } },
    cri() { on(-2, 2, -4, 5, 5, 5, (x, y) => Math.abs(x) + Math.abs(y - .5) > 5 ? 0 : crystal(x < 0 ? 1.3 : 1.06)); on(-1, 0, -1, 3, 6, 6, crystal(1.4)); g.set(-3, 9, 3, crystal(1.2)); g.set(2, 9, 3, crystal(1.3)); g.set(2, 10, 3, crystal(1.4)) },
  })[type]();
  on(-1, 1, -2, 2, 2, 2, (x, y) => y === 0 ? 0 : HIDE(.9));
  return { parts: { all: g.trimmed() }, pivots: { all: [.5, .5, 0] }, height: 1, options: { bottom: true } };
}
