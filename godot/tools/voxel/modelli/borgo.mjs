// Le cose di Aldoria che non sono case né arredi ripetuti: botteghe all'aperto, porte della città, attrezzi.
import { Grid, MATERIAL as M, hash, ink, noise, tones } from '../griglia.mjs';
import { barrel, crate } from './arredi.mjs';

const lamp = (x, y, z, radius, color, energy) => ({ at: [x * 20, y * 20, z * 20], radius, color, energy }); // il posto in metri
const WOOD = tones('#7a5535', M.wood), DARK = tones('#4b3423', M.wood), PALE = tones('#a5784a', M.wood), IRON = tones('#4a4d57', M.metal), STONE = tones('#8d8f98', M.stone), ROPE = tones('#b79a62', M.cloth);
const planks = (t, w = 7, seed = 1) => (x, y, z) => t((x + 700) % w === 0 ? .7 : .88 + .22 * hash(Math.floor((x + 700) / w), y >> 4, 0, seed));

// Una tenda tesa fra due altezze, a strisce: ogni fila scende fino a quella dopo.
function awning(grid, x0, x1, z0, z1, high, low, colors, stripe = 7) {
  const at = z => Math.round(high + (low - high) * (z - z0) / (z1 - z0) - 2 * Math.sin((z - z0) / (z1 - z0) * Math.PI));
  for (let x = x0; x < x1; x++) { const c = colors[Math.floor((x - x0) / stripe) % 2]; for (let z = z0; z < z1; z++) grid.box([x, Math.min(at(z), at(z + 1) + 1), z], [x + 1, at(z) + 1, z + 1], c(1)); const drop = 3 + (Math.floor((x - x0) / 3.5) % 2); grid.box([x, at(z1) - drop, z1], [x + 1, at(z1) + 1, z1 + 1], c(.92)) }
}

// La Bottega dei mestieri: forgia, incudine e alambicco sotto una tenda rossa.
export function workshop() {
  const grid = new Grid([-40, 0, -24], [40, 66, 26]), red = tones('#a8352c', M.cloth), cream = tones('#ece0c4', M.cloth);
  for (const x of [-34, 31]) { grid.box([x, 0, -16], [x + 3, 54, -13], DARK(1)); grid.box([x, 0, 14], [x + 3, 44, 17], DARK(1)) }
  grid.box([-34, 50, -16], [34, 53, -13], DARK(.9)); grid.box([-34, 41, 14], [34, 44, 17], DARK(.9)); awning(grid, -37, 37, -20, 20, 56, 44, [red, cream], 8);
  grid.box([-31, 0, -12], [31, 40, -10], (x, y) => x < 30 && y % 13 === 12 ? DARK(.8) : WOOD(.72 + .2 * hash(Math.floor((x + 700) / 6), 0, 0, 3)));
  grid.box([-31, 0, -8], [-11, 14, 10], (x, y, z) => STONE((y % 5 === 4 || (x + (Math.floor(y / 5) % 2) * 4 + 80) % 8 === 0) ? .5 : .66 + .2 * hash(x >> 3, Math.floor(y / 5), z >> 3, 2))); grid.box([-28, 13, -5], [-14, 15, 7], (x, y, z) => hash(x, y, z, 3) > .5 ? ink('#ff7a22', M.fire, .7) : ink('#3a231a', M.earth)); grid.box([-28, 14, -8], [-14, 36, -6], STONE(.6)); grid.box([-30, 26, -8], [-12, 31, 6], (x, y, z) => STONE(y === 26 ? .8 : .62)); for (let y = 31; y < 46; y++) { const r = Math.max(4, 8 - (y - 31) * .6); grid.box([-21 - r, y, -4 - r], [-21 + r, y + 1, -4 + r], STONE(.6 + .1 * (y % 5 === 0))) }
  grid.cylinder(1, 4, 0, 10, 5, (x, y, z) => PALE(y === 9 ? 1.1 : .8 + .2 * hash(x >> 1, 0, z >> 1, 4))); grid.box([-4, 10, 2], [6, 12, 7], IRON(.9)); grid.box([-2, 12, 3], [4, 14, 6], IRON(.8)); grid.box([-6, 14, 1], [6, 18, 8], IRON(1.12)); grid.box([6, 15, 3], [10, 18, 6], IRON(1.05)); grid.line([2, 18, 4], [-3, 20, 6], .8, WOOD(1)); grid.box([1, 18, 3], [4, 21, 6], IRON(1.3));
  grid.box([12, 0, -7], [30, 13, 9], planks(PALE, 6, 5)); grid.box([11, 13, -8], [31, 15, 10], planks(WOOD, 9, 6));
  const glass = (x, z, r, c, h) => { grid.ellipsoid([x, 15 + r, z], [r, r, r], ink(c, M.gem, .12)); grid.cylinder(x, z, 15 + 2 * r - 1, 15 + 2 * r + h, 1, ink('#d8eef4', M.gem)); grid.cylinder(x, z, 15 + 2 * r + h, 15 + 2 * r + h + 1, 1.5, WOOD(1.1)) }; glass(16, 3, 3.4, '#46c0a8', 3); glass(24, 5, 2.6, '#c84a8a', 2); glass(27, -2, 2.8, '#e8a83a', 3); grid.box([15, 15, -5], [22, 18, -1], tones('#7a2f3a', M.cloth)(1)); grid.box([15, 16, -1], [22, 17, 0], ink('#f0e6cc', M.cloth));
  for (const [x, l] of [[-6, 9], [0, 7], [6, 10], [12, 8]]) { grid.box([x, 38 - l, -10], [x + 1, 38, -9], WOOD(1.1)); grid.box([x - 2, 36 - l, -10], [x + 3, 39 - l, -8], IRON(1.15)) }
  grid.stamp(barrel(1).grid, 30, 0, 18); return { grid, lights: [lamp(-1.05, .9, .1, 2.6, '#ff8a3a', 1.1)], options: { sway: (x, y, z, k) => k.material === M.cloth && y > 36 && y < 45 ? .12 : 0 } };
}

// Il Negozio degli animali: una casetta azzurra con la cuccia, il trespolo e il recinto.
export function petShop() {
  const grid = new Grid([-34, 0, -24], [34, 66, 26]), wall = tones('#e6d3ae', M.plaster), blue = tones('#2f7fb0', M.cloth), cream = tones('#f2ead6', M.cloth), roof = tones('#3f7f9c', M.tile);
  grid.box([-24, 0, -18], [24, 3, 8], STONE(.8)); grid.box([-22, 3, -16], [22, 36, 6], (x, y, z) => (x < -19 || x >= 19 || y > 33 || y < 5) && (z >= 4 || z < -14 || x < -20 || x >= 20) ? DARK(1.05) : wall(1));
  grid.box([-17, 12, 5], [17, 30, 6], (x, y) => x === -17 || x === 16 || y === 12 || y === 29 ? DARK(.95) : 0); grid.box([-16, 13, -6], [16, 29, 5], 0); grid.box([-16, 13, -7], [16, 29, -6], WOOD(.6)); grid.box([-20, 11, 5], [20, 13, 11], planks(PALE, 8, 2)); awning(grid, -21, 21, 6, 17, 38, 31, [blue, cream], 6);
  for (let k = 0; k < 13; k++) { const z0 = -20 + k * 1.15, z1 = 10 - k * 1.15; grid.box([-26, 36 + k, Math.round(z0)], [26, 37 + k, Math.round(z1)], (x, y, z) => z - Math.round(z0) < 3 || Math.round(z1) - z <= 3 ? roof(.8 + .26 * hash(Math.floor((x + 90 + (k % 2) * 3) / 6), k >> 1, z > 0, 2) - ((x + 90 + (k % 2) * 3) % 6 === 0 ? .12 : 0)) : wall(.95)) }
  for (const [x, c] of [[-11, '#e08a3a'], [-1, '#f0ece0'], [9, '#8a6a4a']]) { const t = tones(c, M.hair); grid.ellipsoid([x + 1, 16, 0], [4, 3.6, 3.4], (a, y, b) => t(.86 + .24 * noise(a, y, b, 2, 1))); grid.ellipsoid([x + 1, 20, 2], [3, 2.8, 2.6], t(1.05)); for (const s of [-2, 2]) grid.box([x + s, 22, 1], [x + s + 1, 25, 2], t(.8)); for (const s of [-1, 1]) grid.set(x + s, 20, 4, ink('#20160f', M.gem)) }
  grid.box([25, 0, 8], [27, 30, 10], DARK(1)); grid.box([20, 28, 8], [33, 30, 10], DARK(1.1)); const bird = tones('#3fae5a', M.leaf); grid.ellipsoid([29, 33, 9], [2, 3.4, 2], bird(1)); grid.box([28, 35, 10], [30, 36, 12], ink('#f0b030', M.paint)); grid.ellipsoid([23, 32.4, 9], [1.8, 3, 1.8], tones('#d8443a', M.leaf)(1));
  grid.stamp(crate(1).grid, 14, 0, 18);
  return { grid, lights: [lamp(0, 1.2, .1, 2.2, '#ffd890', .7)], options: { sway: (x, y, z, k) => k.material === M.cloth && z > 14 ? .12 : 0 } };
}

// Una porta nelle mura, larga `tiles` caselle: due torrioni, l'arco e la saracinesca alzata.
export function gate(tiles) {
  const w = tiles * 16, grid = new Grid([-w - 30, 0, -26], [w + 30, 142, 26]), brick = (x, y, z) => { const row = Math.floor(y / 7), s = x + z + 160 + (row % 2) * 8; return y % 7 === 6 || s % 16 === 0 ? STONE(.62) : STONE(.84 + .24 * hash(Math.floor(s / 16), row, z > 0, 8)) };
  grid.box([-w, 0, -13], [w, 96, 13], brick); const r = w; grid.box([-w, 0, -13], [w, 82, 13], (x, y, z, old) => y < 40 || Math.hypot((x + .5) / r, (y - 40) / 40) < 1 ? 0 : old);
  for (let x = -w; x < w; x++) { const h = 40 + Math.round(40 * Math.sqrt(Math.max(0, 1 - ((x + .5) / r) ** 2))); grid.box([x, h, -15], [x + 1, h + 5, 15], (a, y) => STONE((Math.floor((a + 200) / 6)) % 2 ? 1.12 : .98)) } for (let x = -w + 4; x < w - 2; x += 8) { const h = 40 + Math.round(40 * Math.sqrt(Math.max(0, 1 - ((x + .5) / r) ** 2))); grid.box([x, h - 14, -2], [x + 2, h, 0], IRON(.9)) }
  grid.box([-w, 96, -16], [w, 101, 16], STONE(1.08)); for (let x = -w; x < w - 6; x += 16) for (const z of [-16, 12]) grid.box([x + 3, 101, z], [x + 13, 110, z + 4], brick);
  for (const s of [-1, 1]) { const cx = s * (w + 13); grid.cylinder(cx, 0, 0, 118, y => y < 10 ? 16 : 14.4, (x, y, z) => brick(Math.round((Math.atan2(z + .5, x + .5 - cx) + 4) * 14), y, 0)); grid.cylinder(cx, 0, 114, 120, 16.4, STONE(1.08)); for (let k = 0; k < 8; k++) { const a = k / 8 * 6.283; grid.box([cx + Math.cos(a) * 13.6 - 3, 120, Math.sin(a) * 13.6 - 3], [cx + Math.cos(a) * 13.6 + 3, 128, Math.sin(a) * 13.6 + 3], STONE(.95)) } grid.box([cx - 5, 60, 13], [cx + 5, 100, 16], (x, y) => tones(Math.abs(x + .5 - cx) > 4 || y > 97 ? '#e8b03a' : '#2a5a9a', M.cloth)(y < 66 && Math.abs(x + .5 - cx) < (66 - y) * .7 ? .7 : 1)) }
  return { grid };
}
export function dummy() { const grid = new Grid([-14, 0, -8], [14, 44, 9]), t = tones('#c8a45a', M.cloth); grid.box([-1, 0, -1], [2, 18, 2], DARK(1)); grid.box([-7, 0, -1], [8, 2, 2], DARK(.9)); grid.ellipsoid([.5, 24, .5], [6, 8, 4.6], (x, y, z) => y % 6 === 0 ? ROPE(.7) : t(.86 + .24 * hash(x, y >> 1, z, 3))); grid.box([-13, 27, 0], [14, 29, 2], DARK(1.1)); grid.ellipsoid([.5, 36, .5], [4.6, 4.6, 4.2], (x, y, z) => t(.9 + .2 * hash(x, y, z, 1))); grid.cylinder(.5, 5, 21, 28, 0, 0); for (const [x, y] of [[0, 24], [-2, 22], [2, 22], [0, 20]]) grid.box([x, y, 4], [x + 2, y + 2, 6], tones('#b8352c', M.cloth)(1)); return { grid } }
export function sack(v) { const grid = new Grid([-11, 0, -9], [11, 22, 9]), t = tones('#b79b6c', M.cloth); grid.ellipsoid([0, 6, 0], [8, 7.4, 6.6], (x, y, z) => y < 0 ? undefined : t(.84 + .26 * noise(x, y, z, 3, v))); grid.box([-3, 13, -2], [3, 16, 2], t(.95)); grid.box([-3, 13, -3], [3, 14, 3], ROPE(.6)); return { grid } }
export function anvil() { const grid = new Grid([-10, 0, -8], [12, 22, 8]); grid.cylinder(0, 0, 0, 10, 6, (x, y, z) => PALE(.8 + .24 * hash(x >> 1, 0, z >> 1, 2))); grid.box([-5, 10, -2], [5, 12, 3], IRON(.85)); grid.box([-3, 12, -1], [3, 14, 2], IRON(.8)); grid.box([-7, 14, -3], [7, 18, 4], IRON(1.1)); grid.box([7, 15, -1], [11, 18, 2], IRON(1)); return { grid } }
export function trough() { const grid = new Grid([-16, 0, -8], [16, 14, 8]); grid.box([-14, 0, -6], [14, 10, 6], (x, y, z) => y > 3 && Math.abs(x + .5) < 12 && Math.abs(z + .5) < 4 ? undefined : WOOD(.8 + .24 * hash(Math.floor(y / 4), x >> 4, z > 0, 3))); grid.box([-12, 3, -4], [12, 8, 4], ink('#4a9be0', M.water)); return { grid } }
export function pot() { const grid = new Grid([-9, 0, -9], [9, 30, 9]), t = tones('#b05a36', M.tile), g = tones('#4f8a3c', M.leaf); grid.cylinder(0, 0, 0, 10, y => 4 + y * .2, (x, y, z) => t(y === 9 ? 1.12 : .95)); for (let k = 0; k < 14; k++) { const a = k * 2.4, h = 8 + 9 * hash(k, 1); grid.line([0, 9, 0], [Math.cos(a) * 6.4, 10 + h, Math.sin(a) * 6.4], .8, g(.8 + .4 * hash(k, 2))) } return { grid, options: { sway: (x, y) => Math.max(0, y - 10) / 20 } } }
export function post() { const grid = new Grid([-4, 0, -4], [16, 40, 4]); grid.box([-1, 0, -1], [2, 36, 2], DARK(1.1)); grid.box([0, 25, 1], [15, 33, 2], (x, y) => PALE(y === 25 || y === 32 ? .8 : 1)); return { grid } }
export function boat() { const grid = new Grid([-46, -6, -18], [46, 24, 18]); for (let x = -44; x < 44; x++) { const u = Math.abs(x + .5) / 44, r = 15 * Math.sqrt(1 - u ** 2.6), lift = Math.floor(6 * u ** 3); for (let y = 0; y < 13 + lift; y++) { const R = Math.round(r * (.62 + .38 * Math.min(1, y / 9))); for (let z = -R; z < R; z++) { if (y > 2 && z >= -R + 2 && z < R - 2 && u < .95) continue; grid.set(x, y - 5 + lift * .3 | 0, z, y > 10 + lift ? tones('#b8443a', M.paint)(1) : WOOD(.78 + .26 * hash(Math.floor(y / 3), x >> 4, z > 0, 3))) } } } for (const x of [-22, 0, 20]) grid.box([x, 4, -11], [x + 5, 6, 11], PALE(1)); return { grid } }
// Il recinto: un palo per casella e mezza ringhiera verso ogni vicino, così gli angoli tornano sempre.
export function fencePost() { const grid = new Grid([-3, 0, -3], [3, 34, 3]); grid.box([-3, 0, -3], [3, 7, 3], STONE(1)); grid.box([-1, 7, -1], [1, 30, 1], IRON(1)); grid.box([-2, 28, -2], [2, 30, 2], IRON(1.1)); grid.box([-1, 30, -1], [1, 32, 1], IRON(1.2)); return { grid } }
export function fenceHalf() { const grid = new Grid([3, 0, -3], [16, 30, 3]); grid.box([3, 0, -2], [16, 5, 2], STONE(.88)); for (const x of [5, 9, 13]) { grid.box([x, 5, 0], [x + 1, 25, 1], IRON(1)); grid.box([x - 1, 23, 0], [x + 2, 24, 1], IRON(1)) } for (const y of [9, 19]) grid.box([3, y, 0], [16, y + 1, 1], IRON(1)); return { grid } }
export function smallStall(v) {
  const grid = new Grid([-19, 0, -16], [19, 50, 18]), c = tones(['#2980b9', '#c0392b', '#27ae60', '#c8783a'][v], M.cloth), cream = tones('#f2ead6', M.cloth); for (const x of [-15, 13]) for (const z of [-13, 11]) grid.box([x, 0, z], [x + 2, z < 0 ? 42 : 36, z + 2], DARK(1));
  grid.box([-15, 3, -10], [15, 14, 11], planks(WOOD, 6, v)); grid.box([-17, 14, -12], [17, 16, 13], planks(PALE, 8, v + 3)); awning(grid, -18, 18, -15, 15, 44, 37, [c, cream], 6);
  for (let k = 0; k < 12; k++) { const x = -12 + (k % 4) * 7, z = -7 + Math.floor(k / 4) * 7, f = ['#e74c3c', '#f1c40f', '#7ab83a', '#e08a3a'][(k % 4 + v) % 4]; grid.ellipsoid([x + 1, 18, z + 1], [2.8, 2.4, 2.8], tones(f, M.paint)(.9 + .2 * hash(k, v))) } return { grid };
}
export function candles() { const grid = new Grid([-10, 0, -10], [10, 16, 10]); for (const [x, z, h] of [[-4, -3, 8], [3, 0, 11], [-1, 5, 6]]) { grid.box([x - 2, 0, z - 2], [x + 3, 1, z + 3], tones('#d8c9a0', M.bone)(.8)); grid.box([x - 1, 1, z - 1], [x + 2, h, z + 2], tones('#f0e8d0', M.bone)(1)); grid.box([x, h, z], [x + 1, h + 3, z + 1], ink('#ffc24a', M.fire, .5)) } return { grid, lights: [lamp(0, .6, 0, 1.8, '#ffb860', .5)] } }
