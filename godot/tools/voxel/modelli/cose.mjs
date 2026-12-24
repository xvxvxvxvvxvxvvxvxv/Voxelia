// Le cose che cambiano mentre si gioca: il forziere che si apre, la leva che si abbassa, la grata che si alza, quello che resta a terra.
// Le parti che si muovono stanno a sé, con il loro perno: le gira e le sposta ThingsView.
import { DYE, Grid, MATERIAL as M, dyed, hash, ink, tones } from '../griglia.mjs';

const lamp = (x, y, z, radius, color, energy) => ({ at: [x * 20, y * 20, z * 20], radius, color, energy }); // il posto in metri
const GOLD = tones('#e8ac3c', M.gold), IRON = tones('#4c4e58', M.metal), STONE = tones('#8a7a68', M.stone), OLD = tones('#6a4d33', M.wood), RAG = tones('#a83a2a', M.cloth), EARTH = tones('#5a4632', M.earth);
const PAPER = tones('#efe2c4', M.cloth), INK = ink('#6b5440', M.cloth), RARE = dyed(DYE.rarity, M.cloth);
const BOTTOM = { bottom: true };

// La cassa è cava, con le monete dentro; il coperchio è un guscio a mezza botte che gira sul bordo di dietro.
export function chest(rich) {
  const wood = rich ? tones('#5c2630', M.leather) : tones('#8a5a2a', M.wood), inner = tones('#33211a', M.wood);
  const box = new Grid([-13, 0, -10], [13, 14, 11]), lid = new Grid([-13, 11, -10], [13, 22, 12]);
  box.box([-12, 0, -8], [12, 11, 8], (x, y, z) => {
    const wall = x < -10 || x >= 10 || z < -6 || z >= 6 || y < 2, corner = Math.abs(x + .5) > 10 || y === 0 || y === 10;
    if (!wall) { const top = 6 + 2.6 * hash(x >> 1, 0, z >> 1, 7) - Math.hypot(x + .5, z + .5) * .16; return y < top ? GOLD(.9 + .3 * hash(x, y, z, 3)) : 0 }
    return x >= -10 && x < 10 && z >= -6 && z < 6 ? inner(1) : corner ? GOLD(.92) : wood(.84 + .24 * hash(y >> 2, x >> 4, 0, 1));
  });
  if (rich) for (const [x, y, z, c] of [[-5, 8, -1, '#4aa3ff'], [4, 8, 1, '#d83a4a'], [0, 9, 2, '#6fe07c']]) box.box([x, y, z], [x + 2, y + 2, z + 2], ink(c, M.gem, .1));
  box.box([-3, 7, 8], [3, 11, 10], GOLD(1.15));
  for (let y = 11; y < 20; y++) {
    const at = k => Math.sqrt(Math.max(0, 1 - ((k - 11) / 9) ** 2)) * 8, d = Math.round(at(y)), in_ = Math.round(at(y + 2)) - 1;
    lid.box([-12, y, -d], [12, y + 1, d], (x, Y, z) => Math.abs(x + .5) < 10 && Math.abs(z + .5) < in_ ? undefined : Math.abs(x + .5) > 10 || y === 11 || (x + 100) % 9 === 0 ? GOLD(1.02) : wood(1.02));
  }
  lid.box([-3, 11, 8], [3, 14, 10], GOLD(1.15)); lid.box([-1, 11, 10], [1, 13, 11], rich ? ink('#d83a4a', M.gem, .1) : ink('#2a1a10', M.wood));
  return { parts: { all: box.trimmed(), coperchio: lid.trimmed() }, pivots: { coperchio: [0, 11, -8] }, height: 1, options: BOTTOM };
}

// Il braccio è disegnato dritto: l'inclinazione la dà il gioco.
export function lever() {
  const base = new Grid([-8, 0, -8], [8, 8, 8]), arm = new Grid([-4, 5, -4], [4, 26, 4]);
  base.box([-6, 0, -4], [6, 5, 4], (x, y, z) => STONE((y === 4 ? 1 : .8) + .12 * hash(x >> 2, y >> 1, z >> 2, 4)));
  for (const z of [-3, 2]) base.box([-3, 5, z], [3, 8, z + 1], (x, y) => y === 7 && Math.abs(x + .5) > 2 ? 0 : IRON(.9));
  arm.box([-1, 5, -1], [1, 20, 1], (x, y) => y < 7 ? IRON(1.1) : OLD(1 + .16 * (y % 4 === 0))); arm.ellipsoid([0, 21.5, 0], [2.6, 2.6, 2.6], RAG(1.1));
  return { parts: { all: base.trimmed(), braccio: arm.trimmed() }, pivots: { braccio: [0, 6, 0] }, height: 1.2, options: BOTTOM };
}

// Due mezze grate su due piani: salendo quella di sotto scorre dietro quella di sopra.
export function grate() {
  const half = (y0, y1, z, spikes) => {
    const g = new Grid([-14, y0 - 3, z], [14, y1, z + 2]);
    for (let x = -12; x <= 10; x += 4) { g.box([x, y0, z], [x + 2, y1, z + 2], (a, y) => IRON(.86 + .2 * hash(a, y >> 2, z, 2))); if (spikes) g.box([x, y0 - 0, z], [x + 1, y0 + 1, z + 1], IRON(1.2)) }
    for (const y of [y0 + 5, y1 - 5]) g.box([-13, y, z], [13, y + 2, z + 2], IRON(1.08));
    return g.trimmed();
  };
  const top = half(20, 39, 16, false), low = half(0, 20, 14, true);
  return { parts: { alto: top, basso: low }, pivots: {}, height: 2, options: BOTTOM };
}

// L'uscita che si apre dopo il boss: un arco di pietra chiara che prima non c'era, pieno di luce.
export function exitPortal() {
  const arch = new Grid([-16, 0, -5], [16, 48, 5]), veil = new Grid([-10, 2, -1], [10, 40, 1]), pale = tones('#c9bfae', M.stone), rune = ink('#9fe0ff', M.fire, .7);
  const inside = (x, y) => y < 28 ? Math.abs(x + .5) < 9 : (x + .5) ** 2 + ((y - 28) * .95) ** 2 < 81;
  for (let y = 0; y < 46; y++) for (let x = -15; x < 15; x++) {
    const out = y < 28 ? Math.abs(x + .5) < 13.5 : (x + .5) ** 2 + ((y - 28) * .95) ** 2 < 182, foot = y < 4 && Math.abs(x + .5) < 15;
    if (inside(x, y)) { if (y < 2) continue; const r = Math.hypot((x + .5) * 1.7, y - 20), swirl = Math.sin(r * .75 - Math.atan2(y - 20, x + .5) * 2); veil.box([x, y, 0], [x + 1, y + 1, 1], ink(r < 4 ? '#f2fbff' : swirl > .35 ? '#9fdcff' : swirl > -.3 ? '#4f9fe0' : '#2b66b8', M.fire, r < 4 ? .55 : .3)) }
    else if (out || foot) arch.box([x, y, foot ? -4 : -3], [x + 1, y + 1, foot ? 4 : 3], (a, b, z) => (b % 7 === 6 || (a + 60 + (b >> 3) % 2 * 4) % 9 === 0) && z > 1 ? pale(.72) : pale(.88 + .2 * hash(a >> 2, b >> 2, z >> 2, 6)));
  }
  for (const [x, y] of [[-12, 10], [-12, 20], [11, 10], [11, 20], [0, 42], [-9, 36], [8, 36]]) arch.box([x, y, 2], [x + 1, y + 3, 3], rune);
  arch.box([-10, 0, -4], [10, 2, 4], pale(1.04));
  return { parts: { all: arch.trimmed(), velo: veil.trimmed() }, pivots: { velo: [0, 20, 0] }, height: 2.3, lights: [lamp(0, 1.1, .6, 4.5, '#bfe0ff', 1.5)], options: BOTTOM };
}

// Una pagina strappata: il foglio si arriccia agli angoli e le righe sono d'inchiostro.
export function page() {
  const g = new Grid([-5, 0, -6], [5, 4, 6]);
  for (let x = -4; x < 4; x++) for (let z = -5; z < 5; z++) { if ((x === 3 && z < -3) || hash(x, z, 0, 2) > .96) continue; const curl = (x === -4 ? 1 : 0) + (z === 4 ? 1 : 0); g.set(x, curl, z, z % 2 === 0 && x > -3 && x < 2 ? INK : PAPER(1 + .04 * curl)) }
  return { grid: g, options: BOTTOM };
}

// Un pezzo della Corona: una punta spezzata con la sua gemma.
export function shard() {
  const g = new Grid([-8, 0, -3], [8, 22, 4]), rough = tones('#eba61f', M.gold);
  g.box([-6, 2, -1], [6, 8, 2], (x, y) => x > 3 + hash(y, 1, 0, 3) * 3 || x < -4 - hash(y, 2, 0, 3) * 2 ? 0 : rough(y === 2 || y === 7 ? .84 : 1));
  for (let y = 8; y < 19; y++) { const w = 4 - ((y - 8) >> 2) * 1.2; g.box([Math.round(-w), y, -1], [Math.round(w), y + 1, 2], rough(1 + .06 * ((y >> 2) & 1))) }
  g.ellipsoid([0, 19.5, .5], [1.6, 1.8, 1.6], ink('#f4eee2', M.bone));
  for (let y = -4; y <= 4; y++) for (let x = -4; x <= 4; x++) if (Math.abs(x) + Math.abs(y) <= 4) g.set(x, 7 + y, 2, Math.abs(x) + Math.abs(y) === 4 ? rough(.8) : ink(x + y > 0 ? '#ffd27a' : '#ff9c3a', M.gem, .35));
  return { grid: g, lights: [lamp(0, .5, .3, 2.4, '#ffc46a', .9)], options: BOTTOM };
}

// Quello che resta di un'erba colta: i gambi tagliati, le foglie basse.
export function cutHerb() {
  const g = new Grid([-7, 0, -7], [7, 6, 7]), leaf = tones('#7da596', M.leaf);
  for (const [x, z, h] of [[0, 0, 4], [3, -2, 3], [-3, 2, 3]]) g.box([x, 0, z], [x + 1, h, z + 1], (a, y) => y === h - 1 ? ink('#d8efd8', M.leaf) : leaf(.8));
  for (let k = 0; k < 4; k++) { const a = k / 4 * Math.PI * 2 + .5; for (let j = 1; j < 5; j++) g.set(Math.round(Math.cos(a) * j), j < 3 ? 1 : 0, Math.round(Math.sin(a) * j), leaf(.74 + j * .05)) }
  return { grid: g };
}

// Una buca scavata, con la terra buttata intorno. Il fondo è scuro: non si può bucare davvero il suolo.
export function hole() {
  const g = new Grid([-11, 0, -11], [11, 5, 11]);
  for (let x = -10; x < 10; x++) for (let z = -10; z < 10; z++) { const r = Math.hypot(x + .5, z + .5) + 1.4 * hash(x >> 1, z >> 1, 0, 6); if (r < 6) g.set(x, 0, z, ink('#2e2219', M.earth)); else if (r < 9.4) { const h = 1 + Math.floor(2.6 * hash(x >> 1, z >> 1, 1, 6)); for (let y = 0; y < h; y++) g.set(x, y, z, EARTH(.86 + .3 * hash(x, y, z, 5))) } }
  return { grid: g };
}

// Un oggetto a terra che non è un'arma: un fagotto di tela legato con un nastro del colore della rarità.
export function bundle() {
  const g = new Grid([-8, 0, -8], [8, 16, 8]), sack = tones('#b89a6c', M.cloth);
  g.ellipsoid([0, 4.6, 0], [6.6, 5.4, 6], (x, y, z) => y < 0 ? 0 : sack(.84 + .24 * hash(x >> 1, y >> 1, z >> 1, 8)));
  g.cylinder(0, 0, 9, 11, 2.6, RARE(1)); for (const [x, z, h] of [[-3, 0, 14], [2, 0, 13], [0, -3, 14], [0, 2, 13]]) g.box([x, 11, z], [x + 2, h, z + 2], sack(1.08)); g.box([-2, 11, -2], [2, 12, 2], sack(.96));
  for (const x of [-5, 3]) g.box([x, 8, 2], [x + 2, 10, 4], RARE(1.12)); g.box([-1, 5, 6], [1, 9, 7], RARE(.94));
  return { grid: g, options: BOTTOM };
}

// Chi guarda da lontano: un mantello scuro fino a terra e un cappuccio senza volto. È una sagoma, non una persona: niente gambe né mani.
export function hooded() {
  const g = new Grid([-14, 0, -14], [14, 44, 16]), cloak = tones('#4b3a4e', M.cloth), edge = tones('#705468', M.cloth), wax = tones('#b02a2a', M.paint), empty = ink('#0b080a', M.earth);
  const ring = (y, rx, rz, cz, fill) => { for (let z = -13; z < 15; z++) for (let x = -13; x < 13; x++) if (((x + .5) / rx) ** 2 + ((z + .5 - cz) / rz) ** 2 <= 1) g.put(x, y, z, fill) };
  // Le pieghe scendono dritte: dodici teli, uno chiaro e uno scuro.
  const fold = (x, z, n = 12) => Math.floor((Math.atan2(z + .5, x + .5) / Math.PI + 1) * n / 2) & 1 ? .86 : 1.04;
  for (let y = 0; y < 21; y++) { const k = y / 20; ring(y, 9.6 - 3 * k, 8.4 - 2.8 * k, 0, (x, Y, z) => y === 0 && hash(x >> 1, 0, z >> 1, 4) < .3 ? 0 : y < 2 ? edge(.72) : cloak(fold(x, z) - .08 * (1 - k))) }
  // Una mantellina sulle spalle, con l'orlo più chiaro: da dietro è lei che dice «una persona».
  for (let y = 13; y < 22; y++) { const k = Math.max(0, y - 17) / 4; ring(y, 10.4 - 4 * k * k, 7.6 - 2 * k * k, 0, (x, Y, z) => y === 13 ? edge(1.04) : cloak(fold(x, z, 8) + .14)) }
  // Il cappuccio: stretto sul collo, tondo, con una punta bassa che ricade dietro.
  for (let y = 21; y < 36; y++) { const k = (y - 28) / 8, r = 7.6 * Math.sqrt(Math.max(.05, 1 - k * k)); ring(y, y < 25 ? Math.max(r, 6.4) : r, y < 25 ? Math.max(r, 6.4) : r, .6, (x, Y, z) => cloak((Math.abs(x + .5) < 1.2 ? .94 : 1.16) - .02 * (36 - y) / 3)) }
  for (let k = 0; k < 6; k++) g.box([-3 + (k >> 1), 34 - k * 2, -6 - (k >> 1)], [3 - (k >> 1), 36 - k * 2, -3], cloak(1.1));
  for (let y = 23; y < 33; y++) { const w = y < 25 || y > 31 ? 3 : 4; g.box([-w, y, 4], [w, y + 1, 14], 0); g.box([-w, y, 3], [w, y + 1, 4], empty); for (const x of [-w - 1, w]) g.box([x, y, 5], [x + 1, y + 1, 9], edge(1.2)) }
  g.box([-3, 33, 5], [3, 34, 9], edge(1.28));
  // Un fermaglio di cera rossa: l'occhio del culto, chiuso.
  g.box([-2, 20, 5], [2, 22, 8], wax(1)); g.box([-1, 20, 8], [1, 21, 9], wax(.6));
  return { grid: g.trimmed(), options: BOTTOM };
}

// I segni sopra la testa di chi ha qualcosa per l'eroe: ritagliati nel legno e dipinti. Diversi per forma, non solo per colore.
const SIGNS = {
  novita: ['#c23b2c', ['.###.', '.###.', '.###.', '.###.', '..#..', '.....', '..#..', '..#..']],
  premio: ['#e0a63a', ['.###.', '#...#', '....#', '..##.', '..#..', '.....', '..#..', '..#..']],
  attesa: ['#2f6f8f', ['.....', '.....', '.....', '#.#.#', '#.#.#', '.....', '.....', '.....']],
};
export const SIGN_NAMES = Object.keys(SIGNS);
export function sign(name) {
  const [color, rows] = SIGNS[name], g = new Grid([-7, 0, -2], [7, 17, 2]), paint = tones(color, M.paint), edge = tones('#f3eee2', M.paint), on = (c, r) => rows[r]?.[c] === '#';
  for (let r = 0; r < 8; r++) for (let c = 0; c < 5; c++) if (on(c, r)) g.box([c * 2 - 5, (7 - r) * 2, -1], [c * 2 - 3, (7 - r) * 2 + 2, 1], paint(1));
  const inner = g.copy(); g.box([-7, 0, -1], [7, 17, 0], (x, y, z, old) => !old && [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([a, b]) => inner.get(x + a, y + b, z)) ? edge(1) : old || undefined);
  return { grid: g.trimmed(), options: BOTTOM };
}
