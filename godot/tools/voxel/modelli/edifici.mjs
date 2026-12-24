// Gli edifici: pianta, colori, porta e carattere vengono dai dati dell'originale; muri, travi, tegole e finestre si costruiscono qui.
import { Grid, MATERIAL as M, hash, ink, light, mix, noise, pick, tones } from '../griglia.mjs';

const WOOD = '#5b3d26', IRON = ink('#2c2d33', M.metal), GLASS = ink('#28405a', M.gem), HOME = ink('#28405a', M.gem, 2 / 255), LIT = ink('#ffd27a', M.gem, .35);
const wood = (seed, c = WOOD) => { const t = tones(c, M.wood); return (x, y, z) => t(.88 + .24 * hash(x >> 5, y >> 5, z >> 5, seed)) };

// Una faccia dell'edificio vista di fronte: `a` da sinistra a destra, `y` in alto, `d` in fuori (0 è il primo voxel che sporge).
class Facade {
  constructor(grid, side, x0, z0, x1, z1) { Object.assign(this, { grid, side, x0, z0, x1, z1 }); this.width = side === 's' || side === 'n' ? x1 - x0 : z1 - z0 }
  at(a, y, d) {
    const { x0, z0, x1, z1 } = this;
    return this.side === 's' ? [x0 + a, y, z1 + d] : this.side === 'n' ? [x1 - 1 - a, y, z0 - 1 - d] : this.side === 'e' ? [x1 + d, y, z1 - 1 - a] : [x0 - 1 - d, y, z0 + a];
  }
  box(a0, y0, d0, a1, y1, d1, fill) {
    for (let a = a0; a < a1; a++) for (let y = y0; y < y1; y++) for (let d = d0; d < d1; d++) this.grid.put(...this.at(a, y, d), typeof fill === 'function' ? (x, Y, z, old) => fill(a, y, d, old) : fill);
  }
}

const bricks = (c, seed, w = 9, h = 5) => {
  const t = tones(c, M.stone), joint = t(.64);
  return (a, y) => {
    const row = Math.floor(y / h), s = a + (row % 2) * (w >> 1), col = Math.floor(s / w);
    return y % h === h - 1 || s - col * w === w - 1 ? joint : t(.86 + .26 * hash(col, row, 0, seed));
  };
};

// Una luce di 2 su 255 non si vede: è il segno che dice allo shader «qui la sera qualcuno accende». Tre finestre su quattro.
function window(f, a, y, w, h, o) {
  const { seed, shutters, box } = o, frame = wood(seed, '#4a3120'), lit = o.lit ? LIT : hash(a, y, 3, seed) > .25 ? HOME : GLASS;
  f.box(a - 2, y - 2, -1, a + w + 2, y + h + 2, 1, frame);
  f.box(a, y, -1, a + w, y + h, 1, 0);
  f.box(a, y, -2, a + w, y + h, -1, lit);
  const cx = a + (w >> 1), cy = y + Math.floor(h * .62);
  f.box(cx - 1, y, -1, cx + 1, y + h, 0, frame); f.box(a, cy, -1, a + w, cy + 1, 0, frame);
  f.box(a - 3, y - 3, 0, a + w + 3, y - 2, 3, frame);
  if (shutters) for (const s of [a - 2 - (w >> 1), a + w + 2]) {
    const sw = w >> 1;
    f.box(s, y - 1, 0, s + sw, y + h + 1, 1, (b, Y) => tones(shutters, M.paint)((Y - y) % 3 === 0 ? .72 : 1));
    f.box(s, y + 2, 1, s + sw, y + 3, 2, IRON); f.box(s, y + h - 3, 1, s + sw, y + h - 2, 2, IRON);
  }
  if (box) {
    f.box(a - 2, y - 7, 0, a + w + 2, y - 3, 4, wood(seed + 5, '#6e4a2c'));
    for (let b = a - 2; b < a + w + 2; b++) for (let d = 0; d < 5; d++) {
      const r = hash(b, y, d, seed), top = y - 3 + Math.floor(1 + r * 3);
      f.box(b, y - 3, d, b + 1, top, d + 1, ink(light('#4f8a3a', .8 + r * .4), M.leaf));
      if (r > .72) f.box(b, top, d, b + 1, top + 1, d + 1, ink(pick(['#e4576b', '#f2c14e', '#f4efe6', '#b76ad6'], hash(b, d, y, seed + 9)), M.leaf));
    }
  }
}

function door(f, a, o) {
  const { seed, color = '#6a4326' } = o, w = 20, h = 41, a0 = a - w / 2, stone = bricks('#9c958a', seed, 7, 6), plank = tones(color, M.wood), step = tones('#a59d90', M.stone);
  f.box(a0 - 5, 0, 0, a0 + w + 5, h + 6, 2, (b, y) => (b >= a0 - 1 && b < a0 + w + 1 && y < h + 1) ? 0 : stone(b, y));
  f.box(a0, 0, -4, a0 + w, h, 0, 0);
  f.box(a0, 3, -5, a0 + w, h, -3, (b, y) => plank((b - a0) % 5 === 4 ? .56 : .88 + .24 * hash((b - a0) / 5 | 0, 0, 1, seed)));
  for (const y of [10, 30]) f.box(a0, y, -3, a0 + w - 4, y + 2, -2, IRON);
  f.box(a0 + w - 4, 19, -3, a0 + w - 2, 22, -1, ink('#d9b04c', M.gold));
  // Un arco basso sopra la porta, e due gradini.
  f.box(a0, h - 3, -4, a0 + 3, h, 0, stone); f.box(a0 + w - 3, h - 3, -4, a0 + w, h, 0, stone);
  f.box(a0 - 6, 0, 0, a0 + w + 6, 3, 6, (b, y) => step(.9 + .16 * hash(b >> 4, y, 0, seed)));
  f.box(a0 - 3, 0, 6, a0 + w + 3, 1, 10, (b, y) => step(.88 + .16 * hash(b >> 4, y, 0, seed + 3)));
}

function lantern(f, a, y) {
  f.box(a, y + 7, 0, a + 1, y + 9, 5, IRON); f.box(a - 1, y + 6, 3, a + 3, y + 7, 7, IRON); f.box(a - 1, y, 3, a + 3, y + 1, 7, IRON);
  f.box(a - 1, y + 1, 3, a + 3, y + 6, 7, ink('#ffcf73', M.gem, .5));
  f.box(a - 1, y + 1, 3, a, y + 6, 4, IRON); f.box(a + 2, y + 1, 3, a + 3, y + 6, 4, IRON); f.box(a - 1, y + 1, 6, a, y + 6, 7, IRON); f.box(a + 2, y + 1, 6, a + 3, y + 6, 7, IRON);
}

// Le insegne: disegni 12 × 12, ogni lettera un colore. Si leggono da lontano prima del nome scritto.
const SIGNS = {
  in_panetteria: [{ b: '#c98a44', c: '#e8b566', d: '#8a5526' }, ['............', '....cccc....', '..ccbbbbcc..', '.cbbcbbcbbc.', '.bbcbbcbbcb.', 'cbbbbbbbbbbc', 'bbcbbcbbcbbb', 'bbbbbbbbbbbb', '.dbbbbbbbbd.', '..dddddddd..', '............', '............']],
  in_smith: [{ s: '#b9c2cc', d: '#6d7682', w: '#7a5230' }, ['............', '.dssssssssd.', '.dssssssssd.', '..dssssssd..', '....dssd....', '....dssd....', '...dssssd...', '..dssssssd..', '............', '..wwwwwwww..', '.....ww.....', '............']],
  in_alch: [{ g: '#dfeaf0', p: '#9b5de0', l: '#c79bff', w: '#7a5230' }, ['.....ww.....', '....gggg....', '.....gg.....', '.....gg.....', '....gllg....', '...glppg....', '..glppppg...', '..gpplppg...', '..gppppppg..', '..gpppplpg..', '...gggggg...', '............']],
  in_tavern: [{ w: '#a8713c', b: '#7a4b22', f: '#fff4dc', y: '#efb73e' }, ['............', '..ffffff....', '.ffffffff...', '.wyyyyyywww.', '.wbyybyyw.w.', '.wbyybyyw.w.', '.wbyybyyw.w.', '.wbyybyywww.', '.wbyybyyw...', '.wwwwwwww...', '............', '............']],
  in_library: [{ b: '#3a5f9a', p: '#f1e8d2', g: '#d9b04c' }, ['............', '.bbbbbbbbbb.', '.bggggggggb.', '.bgbbbbbbgb.', '.bgbbggbbgb.', '.bgbggggbgb.', '.bgbbggbbgb.', '.bgbbbbbbgb.', '.bggggggggb.', '.pppppppppp.', '.bbbbbbbbbb.', '............']],
  in_sartoria: [{ s: '#c9d0d8', r: '#d2486a', w: '#f4efe6' }, ['............', 's..........s', '.s........s.', '..s..rr..s..', '...s.rr.s...', '....srrs....', '.....ss.....', '....srrs....', '..ss.rr.ss..', '.s..srrs..s.', '.ss..rr..ss.', '............']],
  in_casino: [{ r: '#d23a44', w: '#f7f1e4', k: '#26222b' }, ['............', '.wwwwwwwww..', '.wkwwwwwkw..', '.wwwwrwwww..', '.wwwrrrwww..', '.wwrrrrrww..', '.wwwrrrwww..', '.wwwwrwwww..', '.wkwwwwwkw..', '.wwwwwwwww..', '............', '............']],
  in_motel: [{ g: '#e4bd58', t: '#2f7f84', w: '#f4efe6' }, ['.....g......', '....gtg.....', '....gtg.....', '...ggtgg....', '.gggttwggg..', 'gtttttwwwwg.', '.gggwttggg..', '...ggwgg....', '....gwg.....', '....gwg.....', '.....g......', '............']],
};

function sign(f, a, y, key) {
  const s = SIGNS[key]; if (!s) return;
  f.box(a, y + 15, 0, a + 2, y + 17, 15, IRON);
  f.box(a, y + 14, 3, a + 2, y + 15, 4, IRON); f.box(a, y + 14, 11, a + 2, y + 15, 12, IRON);
  f.box(a, y, 1, a + 2, y + 14, 15, wood(77, '#7a5433'));
  s[1].forEach((row, r) => [...row].forEach((ch, c) => { if (ch !== '.') { f.box(a - 1, y + 12 - r, 2 + c, a, y + 13 - r, 3 + c, ink(s[0][ch], M.paint)); f.box(a + 2, y + 12 - r, 13 - c, a + 3, y + 13 - r, 14 - c, ink(s[0][ch], M.paint)) } }));
}

function roof(grid, o) {
  const { x0, z0, x1, z1, y, color, over = 7, slope = .8, hip = 0, seed = 1, material = M.tile } = o;
  const X0 = x0 - over, X1 = x1 + over, Z0 = z0 - over, Z1 = z1 + over, alongX = o.alongX ?? (x1 - x0 >= z1 - z0);
  const run = 5, rise = Math.max(2, Math.round(run * slope)), tile = 7, drop = Math.round(over / run) * rise, t = tones(color, material), under = tones(WOOD, M.wood)(.8), moss = tones(mix(color, '#6d7f3c', .6), M.leaf)(.95);
  const level = q => y - drop + Math.floor(q / run) * rise, half = Math.floor(((alongX ? Z1 - Z0 : X1 - X0) - 1) / 2);
  for (let x = X0; x < X1; x++) for (let z = Z0; z < Z1; z++) {
    const long = alongX ? x - X0 : z - Z0, longEnd = alongX ? X1 - 1 - x : Z1 - 1 - z, side = Math.min(alongX ? z - Z0 : x - X0, alongX ? Z1 - 1 - z : X1 - 1 - x), end = Math.min(long, longEnd);
    let q = side, a = long, face = alongX ? (z - Z0 < Z1 - 1 - z ? 1 : 2) : (x - X0 < X1 - 1 - x ? 1 : 2);
    if (hip && end * hip < q) { q = end * hip; a = alongX ? z - Z0 : x - X0; face = long < longEnd ? 3 : 4 }
    const k = Math.floor(q / run), shifted = a + (k % 2) * 3, col = Math.floor(shifted / tile), joint = shifted - col * tile === 0, h = level(q);
    const c = joint ? t(.68) : noise(col * 7, k * 7, face * 50, 34, seed + 4) > .74 && hash(col, k, face, seed + 4) > .45 ? moss : t(.86 + .3 * hash(col, k, face, seed));
    for (let Y = h - rise - 1; Y <= h; Y++) grid.set(x, Y, z, Y > h - rise ? c : under);
    if (side >= half - 2 && (!hip || end * hip >= side - 2)) { grid.set(x, h + 1, z, t(long % 9 === 0 ? .6 : .8 + .2 * hash(Math.floor(long / 9), 0, 0, seed))); grid.set(x, h + 2, z, grid.get(x, h + 1, z)) }
  }
  // Sotto il tetto: il timpano, chiuso con lo stesso muro.
  for (let x = x0; x < x1; x++) for (let z = z0; z < z1; z++) {
    let high = level(half) + 1; while (high >= y - 2 && !grid.get(x, high, z)) high--;
    for (let Y = y - 2; Y < high; Y++) if (!grid.get(x, Y, z)) grid.set(x, Y, z, o.fill(x, Y, z));
  }
  return level(half);
}

function chimney(grid, x, z, y0, y1, seed) {
  const b = bricks('#a3654a', seed, 6, 4);
  grid.box([x, y0, z], [x + 13, y1, z + 11], (X, Y, Z) => b(X + Z, Y));
  grid.box([x - 1, y1, z - 1], [x + 14, y1 + 3, z + 12], tones('#8f8a82', M.stone)(.95));
  grid.box([x + 3, y1 + 1, z + 3], [x + 10, y1 + 3, z + 8], 0);
  return [x + 6.5, y1 + 3, z + 5.5];
}

function ivy(grid, f, a, h, seed) {
  for (let b = a - 22; b < a + 22; b++) for (let y = 0; y < h; y++) {
    const reach = 1 - Math.abs(b - a - 5 * Math.sin(y / 14)) / 22 - y / h * .6, n = noise(b, y, 0, 6, seed);
    if (n * .55 + reach < .62 || b < 0 || b >= f.width) continue;
    const [x, Y, z] = f.at(b, y, 0); if (grid.get(x, Y, z)) continue;
    const t = hash(b, y, 0, seed); f.box(b, y, 0, b + 1, y + 1, t > .55 ? 2 : 1, ink(light(pick(['#47702f', '#557f36', '#3a6230'], t), .85 + .35 * hash(y, b, 1, seed)), M.leaf));
  }
}

// Una casa di Aldoria: zoccolo di pietra, intonaco del colore originale, travi a vista, tetto di tegole.
export function house(b, index) {
  const W = b.w * 32, D = b.h * 32, seed = 100 + index * 17, inset = 5, x0 = inset, z0 = inset, x1 = W - inset, z1 = D - inset;
  const floors = b.floors ?? (b.ht >= 40 ? 3 : b.ht >= 28 ? 2 : 1), story = 56, top = 6 + floors * story - (floors > 1 ? 6 : 0);
  const hip = b.w * b.h >= 60 ? 1.1 : 0, short = Math.min(W, D);
  const grid = new Grid([-14, 0, -14], [W + 14, top + Math.ceil(short * .45) + 40, D + 16]);
  const wall = tones(b.wall, M.plaster), bare = bricks('#a8745a', seed, 8, 4);
  const plaster = (x, y, z) => noise(x + z, y, 9, 13, seed + 2) - y / 95 > .6 ? bare(x + z, y) : wall(1);
  grid.box([x0, 0, z0], [x1, top, z1], plaster);
  const sides = ['s', 'n', 'e', 'w'].map(s => new Facade(grid, s, x0, z0, x1, z1)), [south] = sides, doorAt = b.to ? (b.dx - b.x) * 32 + 16 - x0 : null;
  const shutters = mix(b.roof, '#d8d2c0', .12);
  for (const f of sides) {
    f.box(-1, 0, 0, f.width + 1, 9, 1, bricks('#8d877d', seed + 1, 11, 5)); f.box(-1, 9, 0, f.width + 1, 10, 1, ink('#a39c90', M.stone));
    const beam = wood(seed + 3), bays = Math.max(1, Math.round(f.width / 46)), bay = f.width / bays;
    for (let k = 0; k <= bays; k++) { const a = Math.max(-1, Math.min(f.width - 4, Math.round(k * bay) - 2)); if (f === south && doorAt !== null && Math.abs(a + 2 - doorAt) < 19) { f.box(a, 49, 0, a + 5, top, 1, beam); continue } f.box(a, 10, 0, a + 5, top, 1, beam) }
    for (let s = 1; s <= floors; s++) { const y = s === floors ? top - 5 : 6 + s * story - 6; f.box(-1, y, 0, f.width + 1, y + 5, s === floors ? 1 : 2, beam); if (s < floors) for (let a = 6; a < f.width - 4; a += 12) f.box(a, y - 2, 0, a + 4, y, 2, beam) }
    for (let k = 0; k < bays; k++) for (let s = 0; s < floors; s++) {
      const mid = Math.round((k + .5) * bay), y0 = 6 + s * story + 18 - (s ? 8 : 0), r = hash(k, s, f.side.charCodeAt(0), seed);
      if (f === south && s === 0 && doorAt !== null && Math.abs(mid - doorAt) < 34) continue;
      if (bay > 40 && r > .18) window(f, mid - 7, y0, 14, 19, { seed: seed + k + s * 7, shutters: r > .35 && bay > 44 ? shutters : null, box: r > .62, lit: hash(s, k, 5, seed) > .93 });
      else { const lo = 10 + s * story, hi = lo + 34; for (let j = 0; j < 34; j++) { const a = Math.round(k * bay) + 4 + Math.round(j * (bay - 10) / 34); f.box(a, lo + j, 0, a + 5, lo + j + 1, 1, beam) } void hi }
    }
  }
  if (doorAt !== null) { door(south, doorAt, { seed, color: mix(light(b.roof, .8), WOOD, .5) }); lantern(south, doorAt + 18, 34); sign(south, doorAt - 22, 38, b.to) }
  ivy(grid, sides[index % 2 ? 2 : 0], index % 2 ? 24 : sides[0].width - 26, 62, seed + 30);
  const ridge = roof(grid, { x0, z0, x1, z1, y: top, color: b.roof, hip, seed, fill: (x, y, z) => {
    const f = Math.min(x - x0, x1 - 1 - x, z - z0, z1 - 1 - z) === 0;
    return f && (y - top) % 26 === 20 ? ink(light(WOOD, .9), M.wood) : plaster(x, y, z);
  } });
  const lights = []; let smoke = null;
  if (doorAt !== null) lights.push({ at: [(x0 + doorAt + 19), 38, z1 + 6], radius: 4, color: '#ffbe68', energy: .8 });
  if (b.smoke || index % 3 !== 1) { const alongX = W >= D, c = chimney(grid, alongX ? Math.round(W * .72) : Math.round(W * .3), alongX ? Math.round(D * .3) : Math.round(D * .7), top - 4, ridge + 9, seed); if (b.smoke) smoke = c }
  return { grid, lights, smoke };
}

// ---- Edifici unici ----------------------------------------------------------------------------------------------------------

const course = (c, seed, w = 14, h = 7) => bricks(c, seed, w, h);
const around = (b, i, height) => { const W = b.w * 32, D = b.h * 32; return { W, D, seed: 300 + i * 13, grid: new Grid([-16, 0, -16], [W + 16, height, D + 22]) } };
const doorX = b => (b.dx - b.x) * 32 + 16;
const GOLD = ink('#eeb040', M.gold), GOLD2 = ink('#c98a2a', M.gold);

function crenels(grid, x0, z0, x1, z1, y, fill, step = 14) {
  for (let x = x0; x < x1; x++) for (let z = z0; z < z1; z++) {
    const e = Math.min(x - x0, x1 - 1 - x, z - z0, z1 - 1 - z); if (e > 4) continue;
    const along = Math.min(x - x0, x1 - 1 - x) <= 4 ? z - z0 : x - x0, top = Math.floor(along / (step / 2)) % 2 === 0 ? 9 : 4;
    for (let Y = y; Y < y + top; Y++) grid.set(x, Y, z, fill(x + z, Y));
  }
}

function spire(grid, cx, cz, y, r, h, color, seed) {
  const t = tones(color, M.tile);
  for (let Y = 0; Y < h; Y += 4) {
    const R = r * (1 - Y / h);
    grid.cylinder(cx, cz, y + Y, y + Y + 4, R, (x, yy, z) => { const a = Math.floor((Math.atan2(z - cz, x - cx) + Math.PI) * R / 5 + (Y / 4 % 2) * .5); return t(.84 + .3 * hash(a, Y, 0, seed)) });
  }
  grid.cylinder(cx, cz, y + h - 2, y + h + 8, 1.2, GOLD); grid.ellipsoid([cx, y + h + 9, cz], [2.5, 2.5, 2.5], GOLD);
}

function banner(f, a, y, w, h, color, emblem = GOLD) {
  const t = tones(color, M.cloth);
  f.box(a - 2, y + h, 0, a + w + 2, y + h + 2, 3, ink('#5a4028', M.wood));
  for (let b = 0; b < w; b++) for (let Y = 0; Y < h; Y++) { const tail = Math.abs(b - (w - 1) / 2); if (Y < 6 - tail && Y < 6) continue; f.box(a + b, y + Y, 1, a + b + 1, y + Y + 1, 2, b === 0 || b === w - 1 ? emblem : t(b % 5 === 2 ? .86 : 1)) }
  // La Corona.
  const m = a + (w >> 1), c = y + Math.floor(h * .58);
  f.box(m - 4, c, 2, m + 4, c + 2, 3, emblem); for (const [d, k] of [[-4, 4], [-1, 5], [3, 4]]) f.box(m + d, c + 2, 2, m + d + (d === -1 ? 2 : 1), c + k, 3, emblem);
}

function arch(f, a, w, h, depth, fill) {
  for (let b = 0; b < w; b++) { const c = Math.abs(b + .5 - w / 2), rise = h - w / 2 + Math.sqrt(Math.max(0, w * w / 4 - c * c)); f.box(a + b, 0, -depth, a + b + 1, Math.round(rise), 5, 0); f.box(a + b, 0, -depth - 1, a + b + 1, Math.round(rise), -depth, fill) }
}

function castle(b, i) {
  const { W, D, seed, grid } = around(b, i, 330), stone = course(b.wall, seed), trim = tones('#c4c2c8', M.stone), dark = course(light(b.wall, .8), seed + 1);
  grid.box([14, 0, 14], [W - 14, 118, D - 14], (x, y, z) => stone(x + z, y));
  grid.box([10, 0, 10], [W - 10, 14, D - 10], (x, y, z) => dark(x + z, y));
  grid.box([10, 112, 10], [W - 10, 118, D - 10], trim(.95)); grid.box([20, 116, 20], [W - 20, 118, D - 20], trim(.7));
  crenels(grid, 10, 10, W - 10, D - 10, 118, stone);
  const kx0 = W / 2 - 74, kx1 = W / 2 + 74, kz0 = 44, kz1 = D - 92;
  grid.box([kx0, 118, kz0], [kx1, 196, kz1], (x, y, z) => stone(x + z, y)); grid.box([kx0 - 4, 192, kz0 - 4], [kx1 + 4, 197, kz1 + 4], trim(.95));
  crenels(grid, kx0 - 4, kz0 - 4, kx1 + 4, kz1 + 4, 197, stone);
  const keep = new Facade(grid, 's', kx0, kz0, kx1, kz1);
  for (const a of [18, 58, 100]) window(keep, a, 140, 14, 30, { seed: seed + a, shutters: null, box: false });
  for (const [x, z, r, h] of [[26, 26, 25, 176], [W - 26, 26, 25, 176], [26, D - 26, 25, 160], [W - 26, D - 26, 25, 160], [W / 2, 74, 30, 246]]) {
    grid.cylinder(x, z, 0, h, r, (X, y, Z) => stone(Math.round((Math.atan2(Z - z, X - x) + 4) * r), y));
    grid.cylinder(x, z, h - 6, h, r + 4, trim(.95)); grid.cylinder(x, z, 0, 14, r + 3, (X, y, Z) => dark(Math.round((Math.atan2(Z - z, X - x) + 4) * r), y));
    spire(grid, x, z, h, r + 6, 74, '#3d5c94', seed + x);
    for (const y of [70, 120]) if (y < h - 20) for (const [dx, dz] of [[0, 1], [1, 0], [-1, 0]]) grid.box([x + dx * (r - 2) - (dz ? 2 : 1), y, z + dz * (r - 2) - (dx ? 2 : 1)], [x + dx * (r - 2) + (dz ? 2 : 3), y + 16, z + dz * (r - 2) + (dx ? 2 : 3)], GLASS);
  }
  const south = new Facade(grid, 's', 14, 14, W - 14, D - 14), a = doorX(b) - 14;
  south.box(a - 30, 0, 0, a + 30, 92, 8, (x, y) => stone(x, y)); south.box(a - 32, 88, 0, a + 32, 93, 11, trim(.95)); south.box(a - 24, 0, 8, a + 24, 4, 14, trim(.8));
  const gate = new Facade(grid, 's', 14, 14, W - 14, D - 6); arch(gate, a - 16, 32, 62, 10, (b2, y) => (b2 % 6 === 0 || y % 8 === 0) ? IRON : ink('#4a3222', M.wood));
  banner(gate, a - 6, 66, 12, 22, '#a3262f');
  for (const s of [-78, 62]) banner(south, a + s, 52, 18, 46, '#a3262f');
  return { grid, lights: [{ at: [doorX(b) - 26, 46, D + 6], radius: 5, color: '#ffbe68', energy: 1 }, { at: [doorX(b) + 26, 46, D + 6], radius: 5, color: '#ffbe68', energy: 1 }] };
}

function colosseum(b, i) {
  const { W, D, seed, grid } = around(b, i, 200), stone = course(b.wall, seed), trim = tones('#ece0c0', M.stone), cx = W / 2, cz = D / 2, rx = W / 2 - 6, rz = D / 2 - 6, floors = 3, high = 48;
  const ring = (x, z, inset) => ((x + .5 - cx) / (rx - inset)) ** 2 + ((z + .5 - cz) / (rz - inset)) ** 2;
  for (let x = 0; x < W; x++) for (let z = 0; z < D; z++) {
    if (ring(x, z, 0) > 1) continue;
    const angle = Math.atan2((z + .5 - cz) / rz, (x + .5 - cx) / rx), seat = Math.floor((1 - Math.sqrt(ring(x, z, 0))) * 150);
    const ruin = angle > -.9 && angle < .3 ? 1 : 0, wall = ring(x, z, 9) > 1, top = wall ? (floors - ruin) * high + 6 : Math.max(2, 100 - Math.floor((seat - 6) / 6) * 8);
    const bay = ((angle / (Math.PI * 2) * 40) % 1 + 1) % 1, a = Math.round((angle + 4) * rx);
    for (let y = 0; y < top; y++) {
      const f = Math.floor(y / high), h = y - f * high;
      if (wall) { const half = .30, opening = Math.abs(bay - .5) < half && h > 4 && h < 30 + Math.sqrt(Math.max(0, 1 - ((bay - .5) / half) ** 2)) * 8; if (opening && ring(x, z, 5) > 1) continue; grid.set(x, y, z, opening ? ink('#3b2f28', M.stone) : h > high - 6 || y > top - 4 ? trim(.95) : Math.abs(bay - .5) > .44 ? trim(.85) : stone(a, y)) }
      else grid.set(x, y, z, seat > 78 ? ink('#d9bd86', M.earth) : stone(a, y));
    }
  }
  const south = new Facade(grid, 's', 0, 0, W, D - 6), a = doorX(b);
  south.box(a - 26, 0, -6, a + 26, 66, 4, (x, y) => stone(x, y)); south.box(a - 28, 62, -6, a + 28, 67, 6, trim(1)); arch(south, a - 15, 30, 50, 6, ink('#4a3222', M.wood));
  banner(south, a - 48, 34, 14, 40, '#b5832a', ink('#7a1f24', M.cloth)); banner(south, a + 34, 34, 14, 40, '#b5832a', ink('#7a1f24', M.cloth));
  return { grid };
}

function temple(b, i) {
  const { W, D, seed, grid } = around(b, i, 230), marble = tones(b.wall, M.stone), slab = course(b.wall, seed, 22, 11), t = tones('#d8d2c2', M.stone), X0 = 14, X1 = W - 14, Z0 = 12, Z1 = D - 14;
  for (let k = 0; k < 4; k++) grid.box([X0 - 10 + k * 3, k * 4, Z0 - 8 + k * 2], [X1 + 10 - k * 3, k * 4 + 4, Z1 + 14 - k * 5], (x, y, z) => t(.92 + .12 * hash(x >> 4, k, z >> 5, seed)));
  const y0 = 16, h = 88, cella = Z1 - 44;
  grid.box([X0 + 8, y0, Z0 + 8], [X1 - 8, y0 + h, cella], (x, y, z) => slab(x + z, y));
  const column = (x, z) => { grid.box([x - 6, y0, z - 6], [x + 6, y0 + 4, z + 6], marble(.92)); grid.cylinder(x, z, y0 + 4, y0 + h - 6, y => 4.9 - (y - y0) / 160, (X, y, Z) => marble((Math.round(Math.atan2(Z + .5 - z, X + .5 - x) * 5) & 1) ? .88 : 1.02)); grid.box([x - 6, y0 + h - 6, z - 6], [x + 6, y0 + h - 3, z + 6], GOLD); grid.box([x - 7, y0 + h - 3, z - 7], [x + 7, y0 + h, z + 7], marble(1)) };
  const n = 6; for (let k = 0; k < n; k++) for (const z of [Z1 - 9, Z1 - 32]) if (z > cella + 6) column(Math.round(X0 + 9 + k * (X1 - X0 - 18) / (n - 1)), z);
  for (let z = Z0 + 22; z < cella - 8; z += 34) { column(X0 + 6, z); column(X1 - 6, z) }
  const y1 = y0 + h; grid.box([X0 - 1, y1, Z0], [X1 + 1, y1 + 5, Z1 + 1], marble(.96)); grid.box([X0, y1 + 5, Z0 + 1], [X1, y1 + 12, Z1], (x, y, z) => ((x + z) % 12 < 3) ? GOLD2 : marble(1.02)); grid.box([X0 - 3, y1 + 12, Z0 - 2], [X1 + 3, y1 + 15, Z1 + 3], marble(.94));
  roof(grid, { x0: X0, z0: Z0, x1: X1, z1: Z1, y: y1 + 15, color: '#e0a23a', over: 5, slope: .6, alongX: false, seed, material: M.gold, fill: () => marble(1) });
  const front = new Facade(grid, 's', X0, Z0, X1, Z1), m = (X1 - X0) / 2;
  for (let a = -14; a <= 14; a++) for (let y = -14; y <= 14; y++) { const r = Math.hypot(a + .5, y + .5), ang = Math.atan2(y + .5, a + .5), ray = r > 8 && r < 14 && Math.abs(((ang / (Math.PI / 6)) % 1 + 1) % 1 - .5) > .28; if (r < 7 || ray) front.box(m + a, y1 + 33 + y, 0, m + a + 1, y1 + 34 + y, 2, r < 4.5 ? ink('#ffe9a8', M.gem, .3) : GOLD) }
  const inner = new Facade(grid, 's', X0 + 8, Z0 + 8, X1 - 8, cella), a = doorX(b) - X0 - 8; arch(new Facade(grid, 's', X0 + 8, Z0 + 8, X1 - 8, cella), a - 14, 28, 58, 6, ink('#6a4524', M.wood)); void inner;
  return { grid, lights: [{ at: [doorX(b), 60, cella + 14], radius: 6, color: '#ffe0a0', energy: .8 }] };
}

function observatory(b, i) {
  const { W, D, seed, grid } = around(b, i, 260), stone = course(b.wall, seed), trim = tones('#efe9da', M.stone), cx = W / 2, cz = D / 2, r = W / 2 - 14, dome = tones(b.roof, M.tile);
  const wrap = (R, fn) => (x, y, z) => fn(Math.round((Math.atan2(z + .5 - cz, x + .5 - cx) + 4) * R), y);
  grid.cylinder(cx, cz, 0, 12, r + 6, wrap(r, course(light(b.wall, .78), seed + 1))); grid.cylinder(cx, cz, 12, 124, r, wrap(r, stone));
  for (const y of [60, 118]) grid.cylinder(cx, cz, y, y + 6, r + 4, trim(.95));
  for (let Y = 0; Y < r; Y += 4) grid.cylinder(cx, cz, 124 + Y, 128 + Y, Math.sqrt(Math.max(0, r * r - Y * Y)), (x, y, z) => { const a = Math.floor((Math.atan2(z - cz, x - cx) + 4) * 6); return dome(.86 + .26 * hash(a, Y, 0, seed)) });
  grid.box([cx - 8, 128, cz - 2], [cx + 8, 124 + r + 4, cz + r + 2], (x, y, z, old) => old ? ink('#1c2030', M.metal) : undefined);
  grid.line([cx, 150, cz + 8], [cx, 186, cz + r + 12], 9, ink('#c79a3a', M.gold)); grid.line([cx, 180, cz + r + 6], [cx, 188, cz + r + 14], 11, GOLD2);
  const south = new Facade(grid, 's', cx - r, 0, cx + r, Math.round(cz + r)), a = doorX(b) - (cx - r);
  south.box(a - 22, 0, -8, a + 22, 58, 4, (x, y) => stone(x, y)); south.box(a - 24, 55, -8, a + 24, 59, 6, trim(1)); door(new Facade(grid, 's', cx - r, 0, cx + r, Math.round(cz + r) + 4), a, { seed, color: '#2f4672' });
  for (let k = 0; k < 8; k++) { const g = k * Math.PI / 4 + .39, x = Math.round(cx + Math.cos(g) * (r - 1)), z = Math.round(cz + Math.sin(g) * (r - 1)); grid.box([x - 5, 78, z - 5], [x + 5, 104, z + 5], (X, y, Z, old) => old ? (Math.abs(y - 91) < 12 && ((X + Z) % 5 !== 0) ? GLASS : trim(.8)) : undefined) }
  return { grid, lights: [] };
}

function townHall(b, i) {
  const made = house({ ...b, st: undefined, floors: 2 }, i), W = b.w * 32, D = b.h * 32, seed = 300 + i, grid = new Grid([-16, 0, -16], [W + 16, 330, D + 22]).stamp(made.grid);
  const cx = doorX(b), z1 = D - 5, stone = course('#d6c8ac', seed), trim = tones('#f2e8d2', M.stone), y0 = 104;
  grid.box([cx - 26, y0, z1 - 52], [cx + 26, 216, z1 + 2], (x, y, z) => stone(x + z, y)); for (const y of [y0 + 50, 212]) grid.box([cx - 30, y, z1 - 56], [cx + 30, y + 6, z1 + 6], trim(.95));
  const front = new Facade(grid, 's', cx - 26, z1 - 52, cx + 26, z1 + 2);
  for (const f of [front, new Facade(grid, 'e', cx - 26, z1 - 52, cx + 26, z1 + 2), new Facade(grid, 'w', cx - 26, z1 - 52, cx + 26, z1 + 2)]) for (let a = -15; a < 15; a++) for (let y = -15; y < 15; y++) {
    const r = Math.hypot(a + .5, y + .5); if (r > 15) continue;
    const hand = (Math.abs(a + .5) < 1.6 && y > -2 && y < 10) || (Math.abs(y + .5) < 1.6 && a > -2 && a < 7), tick = r > 10.5 && r < 13 && (Math.abs(a + .5) < 1.2 || Math.abs(y + .5) < 1.2);
    f.box(f.width / 2 + a, 186 + y, 0, f.width / 2 + a + 1, 187 + y, 2, r > 13 ? GOLD2 : hand || tick ? ink('#2b2430', M.paint) : ink('#f7f0dc', M.paint, .08));
  }
  for (let Y = 0, half = 34; half > 0; Y += 5, half -= 3) grid.box([cx - half, 218 + Y, z1 - 25 - half], [cx + half, 223 + Y, z1 - 25 + half], (x, y, z) => tones(b.roof, M.tile)(.86 + .28 * hash((x + (Y % 2) * 3) >> 2, Y, z >> 3, seed)));
  grid.cylinder(cx, z1 - 25, 272, 290, 1.3, GOLD); grid.box([cx, 280, z1 - 25], [cx + 14, 289, z1 - 24], ink('#a3262f', M.cloth));
  banner(front, 14, 110, 24, 40, '#8a2a2a');
  return { ...made, grid };
}

// La baita: tronchi sovrapposti con le teste che sporgono agli angoli, zoccolo di sasso, corna di cervo sopra la porta.
function logCabin(b, i) {
  const { W, D, seed, grid } = around(b, i, 200), x0 = 8, z0 = 8, x1 = W - 8, z1 = D - 10, H = 66, plinth = course('#7f7c72', seed), bark = tones(b.wall, M.wood), end = tones('#c8a070', M.wood);
  const wall = (x, y, z) => { const k = (y + 60) % 7; return bark((k === 6 ? .6 : k === 0 ? .8 : .94) + .14 * hash((x + z) >> 4, Math.floor(y / 7), 0, seed)) };
  grid.box([x0 - 2, 0, z0 - 2], [x1 + 2, 9, z1 + 2], (x, y, z) => plinth(x + z, y)); grid.box([x0, 9, z0], [x1, H, z1], wall);
  for (const [x, z] of [[x0, z0], [x1, z0], [x0, z1], [x1, z1]]) for (let r = 0; r < 7; r++) { const y = 9 + r * 7, sx = x === x0 ? -1 : 1, sz = z === z0 ? -1 : 1; if (r % 2) grid.box([Math.min(x, x + sx * 5), y, z - (sz > 0 ? 6 : 0)], [Math.max(x, x + sx * 5), y + 6, z + (sz > 0 ? 0 : 6)], (X) => X === (sx < 0 ? x - 5 : x + 4) ? end(1) : bark(.9)); else grid.box([x - (sx > 0 ? 6 : 0), y, Math.min(z, z + sz * 5)], [x + (sx > 0 ? 0 : 6), y + 6, Math.max(z, z + sz * 5)], (X, Y, Z) => Z === (sz < 0 ? z - 5 : z + 4) ? end(1) : bark(.9)) }
  const ridge = roof(grid, { x0, z0, x1, z1, y: H, color: b.roof, over: 7, slope: .8, seed, material: M.wood, fill: wall }), south = new Facade(grid, 's', x0, z0, x1, z1), a = doorX(b) - x0;
  door(south, a, { seed, color: '#5a3a1e' });
  for (const s of [-1, 1]) for (let k = 0; k < 9; k++) { const u = a + s * (3 + k), y = 50 + Math.round(Math.sqrt(k) * 3); south.box(Math.min(u, u + 1), y, 0, Math.max(u, u + 1), y + 2, 3, ink('#e6dfca', M.bone)); if (k === 4 || k === 7) south.box(u, y, 1, u + 1, y + 5, 2, ink('#e6dfca', M.bone)) }
  const lights = []; for (const u of [a - 48, a + 34, a + 62]) if (u > 6 && u + 16 < x1 - x0 - 6) { window(south, u, 23, 15, 16, { seed, shutters: '#5a7a4a', lit: true }); lights.push({ at: [x0 + u + 8, 30, z1 + 12], radius: 3.2, color: '#ffc878', energy: .7 }) }
  const east = new Facade(grid, 'e', x0, z0, x1, z1); window(east, Math.round((z1 - z0) / 2) - 8, 23, 15, 16, { seed: seed + 1, shutters: '#5a7a4a', lit: true }); lantern(south, a + 18, 32);
  lights.push({ at: [x0 + a + 19, 36, z1 + 10], radius: 3.6, color: '#ffb65a', energy: 1 });
  return { grid, lights, smoke: chimney(grid, Math.round(W * .2), Math.round(D * .3), H, ridge + 14, seed) };
}

const SPECIAL = { baita: logCabin, cas: castle, col: colosseum, tem: temple, obs: observatory, mun: townHall };
export const building = (b, i) => (SPECIAL[b.st] ?? house)(b, i);
