// Le stanze di Aldoria come case di bambola: pavimento, muri alti a nord e a ovest, muri segati bassi a sud e a est (da lì si guarda),
// finestre e passaggi. Una stanza è un modello solo, fatto dalla pianta dei dati e da due righe che dicono che cosa c'è sui muri alti.
// Ogni zona sceglie uno stile (STYLES) e la sua riga in ROOMS. In cima ai muri c'è sempre lo stesso taglio (M.cut).
import { Grid, MATERIAL as M, hash, ink, light, mix, noise, pick, shade, tones } from '../griglia.mjs';

import { hearth } from './mobili.mjs';
import { forge } from './botteghe.mjs';
import { altar, thrones } from './palazzo.mjs';

export const INSET = 4, THICK = 14, LOW = 13, DIVIDER = 22, SLAB = 14, REACH = 30; // in voxel: quanto il muro sta indietro dalla casella, quanto è spesso, quanto è alto dove è segato…
const T = 32, CUT = ink('#241a14', M.cut), IRON = tones('#3b3d46', M.metal), GOLD = tones('#e6ab3c', M.gold), BRASS = tones('#c9973f', M.gold), WAX = tones('#f2e8cf', M.bone);
const FLAME = [ink('#ffd76a', M.fire, .5), ink('#ff9c2a', M.fire, .42), ink('#f2641a', M.fire, .36)];
const at = (x, y, z, radius, color, energy) => ({ at: [x, y, z], radius, color, energy });

// ---- pavimenti: (x, z) in voxel della zona → inchiostro ---------------------------------------------------------------------

const FLOORS = {
  // Lastre quadrate a due toni, con la fuga scura.
  lastre: ({ a, b, size = 32, joint = .66, material = M.stone }) => { const A = tones(a, material), B = tones(b, material), j = tones(mix(a, b, .5), material)(joint); return (x, z) => { const X = Math.floor(x / size), Z = Math.floor(z / size); return x - X * size === 0 || z - Z * size === 0 ? j : ((X + Z) & 1 ? A : B)(.92 + .14 * hash(X, Z, 0, 5)) } },
  // Assi lunghe, sfalsate, lungo x.
  assi: ({ a, width = 8, joint = .62, spread = .3, gaps = 0 }) => { const t = tones(a, M.wood), hole = ink('#1d1511', M.earth); return (x, z) => { const row = Math.floor(z / width), s = x + Math.floor(hash(row, 1, 0, 9) * 80), k = Math.floor(s / 74); if (gaps && hash(row, k, 4, 9) < gaps && s - k * 74 < 20 + 40 * hash(row, k, 5, 9)) return hole; return z - row * width === 0 || s - k * 74 === 0 ? t(joint) : t(1 - spread / 2 + spread * hash(row, k, 0, 9)) } },
  // Quadri di listelli messi una volta per lungo e una per largo.
  parquet: ({ a, b, size = 24, strip = 6 }) => { const A = tones(a, M.wood), B = tones(b, M.wood); return (x, z) => { const X = Math.floor(x / size), Z = Math.floor(z / size), turned = (X + Z) & 1, u = turned ? z - Z * size : x - X * size, k = Math.floor(u / strip); return (turned ? A : B)((u % strip === 0 ? .74 : .9) + .16 * hash(X, Z, k, 6)) } },
  // Sassi squadrati in file di altezza diversa.
  ciottoli: ({ a, size = 11, joint = .55, spread = .36 }) => { const t = tones(a, M.stone); return (x, z) => { const row = Math.floor(z / size), w = size + 3 + Math.floor(6 * hash(row, 2, 0, 7)), s = x + Math.floor(40 * hash(row, 3, 0, 7)), k = Math.floor(s / w); return z - row * size === 0 || s - k * w === 0 ? t(joint) : t(1 - spread / 2 + spread * hash(row, k, 0, 7)) } },
  // Marmo chiaro con un rombo d'intarsio a ogni incrocio.
  marmo: ({ a, b, inlay, size = 32 }) => { const A = tones(a, M.stone), B = tones(b, M.stone), I = tones(inlay, M.stone); return (x, z) => { const X = Math.floor(x / size), Z = Math.floor(z / size), u = x - X * size, v = z - Z * size, near = Math.min(u, size - u) + Math.min(v, size - v); return near < 6 ? I(near < 2 ? 1.12 : 1) : u === 0 || v === 0 ? A(.8) : ((X * 3 + Z) & 1 ? A : B)(.95 + .1 * hash(X, Z, 0, 8)) } },
  // Terra battuta a macchie larghe, con la paglia.
  terra: ({ a, straw = 0 }) => { const t = tones(a, M.earth), s = tones('#d0ad58', M.grass); return (x, z) => { const X = x >> 2, Z = z >> 2, n = noise(X, 0, Z, 5, 12); if (straw && noise(X, 3, Z, 6, 13) > 1 - straw && hash(x >> 3, z >> 1, 0, 14) > .5) return s(.84 + .1 * Math.round(3 * hash(x >> 3, z >> 1, 1, 14))); return t(.88 + .08 * Math.round(3 * n)) } },
};

// ---- tappeti: d è la distanza dal bordo, (u, v) il posto rispetto al centro ---------------------------------------------------

const CARPETS = {
  reale: { base: '#8c1f2c', deep: '#691622', trim: '#e2aa3d', motif: 'corone' }, tempio: { base: '#4f78ae', deep: '#365a8c', trim: '#e2b349', motif: 'raggi' }, persiano: { base: '#7c2b32', deep: '#27405f', trim: '#cfa45a', motif: 'rombi' },
  stelle: { base: '#2a3154', deep: '#1f2540', trim: '#cda74e', motif: 'stelle' }, verde: { base: '#2f6148', deep: '#234a38', trim: '#cfa24a', motif: 'rombi' }, motel: { base: '#a4483a', deep: '#2f7378', trim: '#e6c27a', motif: 'rosa' },
  viola: { base: '#7a4a78', deep: '#55325a', trim: '#e2c08a', motif: 'rombi' }, casino: { base: '#1f6a4c', deep: '#154a36', trim: '#e2aa3d', motif: 'rombi' }, rustico: { base: '#b06a3c', deep: '#7c3f2a', trim: '#e3cd9a', motif: 'righe' },
  blu: { base: '#3f6a94', deep: '#2b4a70', trim: '#e6d9b4', motif: 'righe' }, logoro: { base: '#77695e', deep: '#5d5148', trim: '#8f8270', motif: 'righe' }, pelle: { base: '#8a6040', deep: '#6b472d', trim: '#8a6040', motif: 'pelo' }, regina: { base: '#5a6ea6', deep: '#3f4f80', trim: '#e6d6a6', motif: 'corone' },
};
function carpet(name) {
  const c = CARPETS[name], base = tones(c.base, M.cloth), deep = tones(c.deep, M.cloth), trim = tones(c.trim, M.cloth);
  const motif = {
    // Losanghe d'oro sfalsate: viste di sbieco restano losanghe, una corona no.
    corone: (u, v) => { const r = Math.floor(v / 14), X = (((u + (r & 1) * 14) % 28) + 28) % 28 - 14 + .5, Z = v - r * 14 - 7 + .5, k = Math.abs(X) + Math.abs(Z); return k < 2 ? deep(1) : k < 4.1 ? trim(.92) : Math.abs(X) > 12 && Math.abs(Z) < 1 ? trim(.8) : null },
    raggi: (u, v) => (((v % 24) + 24) % 24 < 2) && Math.abs(u) < 5 ? trim(1) : Math.abs(u) < 1 ? trim(.94) : null,
    rombi: (u, v) => { const X = Math.abs(((u % 22) + 22) % 22 - 11 + .5), Z = Math.abs(((v % 22) + 22) % 22 - 11 + .5), k = Math.floor(X + Z); return k === 9 ? trim(.84) : k < 4 ? deep(1.06) : null },
    stelle: (u, v) => { const X = Math.floor(u / 9), Z = Math.floor(v / 9), h = hash(X, Z, 0, 31); if (h < .55) return null; const a = Math.abs(u - X * 9 - 4), b = Math.abs(v - Z * 9 - 4); return a + b < (h > .85 ? 3 : 1) ? trim(1.1) : null },
    rosa: (u, v) => { const a = Math.abs(u + .5), b = Math.abs(v + .5), lo = Math.min(a, b), hi = Math.max(a, b), r = Math.hypot(a, b); return lo < (26 - hi) * .32 && hi < 26 ? (lo < 1 ? trim(.8) : trim(1.02)) : Math.abs(r - 20) < 1 ? deep(1) : null },
    righe: (u, v) => { const k = ((Math.floor(u) % 16) + 16) % 16; return k < 3 ? deep(1) : k === 4 || k === 14 ? trim(.92) : null }, pelo: () => null,
  }[c.motif];
  return (d, u, v) => d < 2 ? null : d < 3 ? deep(.9) : d < 5 ? trim(1) : d < 6 ? deep(1) : d === 8 ? trim(.8) : motif(u, v) ?? base(.97 + .06 * hash(Math.floor(u) >> 3, Math.floor(v) >> 3, 0, 3));
}

// ---- i muri alti: (a, y) → inchiostro, più quello che sporge -------------------------------------------------------------------

const bricks = (c, seed, w, h, joint = .66, spread = .26) => { const t = tones(c, M.stone), j = t(joint); return (a, y) => { const row = Math.floor(y / h), s = a + (row % 2) * (w >> 1) + 640, col = Math.floor(s / w); return y - row * h === h - 1 || s - col * w === w - 1 ? j : t(1 - spread / 2 + spread * hash(col, row, 0, seed)) } };
const WALLS = {
  mattoni: ({ color, w = 18, h = 9, joint, spread, seed = 21 }) => bricks(color, seed, w, h, joint, spread),
  intonaco: ({ color, bare = 0, under = '#a8745a' }) => { const t = tones(color, M.plaster), b = bricks(under, 4, 9, 5); return (a, y) => bare && noise(a, y, 9, 13, 22) + (y < 20 ? .1 : 0) > 1 - bare ? b(a, y) : t(.97 + .06 * Math.round(noise(a >> 2, y >> 2, 3, 6, 23))) },
  carta: ({ color, stripe, width = 8 }) => { const t = tones(color, M.plaster), s = tones(stripe, M.plaster); return (a, y) => { const k = Math.floor((a + 640) / width); return k % 2 ? s(1) : (a + 640) % (width * 2) === width >> 1 && y % 12 === 6 ? s(.9) : t(1) } },
  marmo: ({ color }) => { const t = tones(color, M.stone); return (a, y) => { const row = Math.floor(y / 20), s = a + 640 + (row % 2) * 16, col = Math.floor(s / 32); return y - row * 20 === 19 || s - col * 32 === 31 ? t(.84) : t(.96 + .1 * hash(col, row, 0, 24)) } },
  assi: ({ color, width = 7, spread = .3 }) => { const t = tones(color, M.wood); return (a, y) => { const k = Math.floor((a + 640) / width); return (a + 640) % width === 0 ? t(.6) : t(1 - spread / 2 + spread * hash(k, y >> 5, 0, 25)) } },
  stelle: ({ color }) => { const t = tones(color, M.plaster), s = tones('#e6cf8a', M.plaster); return (a, y) => { const X = Math.floor(a / 9), Y = Math.floor(y / 9), h = hash(X, Y, 0, 26); if (h > .72 && y > 34) { const u = Math.abs(a - X * 9 - 4), v = Math.abs(y - Y * 9 - 4); if (u + v < (h > .92 ? 3 : 1)) return s(1) } return t(1.12 - .3 * Math.round(y / 12) / 8) } },
};

export const STYLES = {
  castello: { h: 100, wall: ['mattoni', { color: '#b1b1bb', w: 20, h: 10, spread: .16 }], low: '#7f8393', dado: { h: 30, color: '#4d6592', kind: 'pannelli', cap: '#d3a03c' }, cornice: '#cfcdd2', gilt: true, floor: ['lastre', { a: '#a3a4b0', b: '#8b8e9e' }], border: '#4f6796', carpet: 'reale', window: 'vetrata', sconce: 'oro', door: '#4a3222', frame: '#c9c7cd' },
  fucina: { h: 74, wall: ['mattoni', { color: '#7a6a60', w: 14, h: 7, joint: .52, spread: .34 }], low: '#4c4642', beams: '#4b3426', floor: ['ciottoli', { a: '#6d6964', joint: .5 }], window: 'griglia', sconce: 'ferro', door: '#5a3a24', frame: '#8b8078' },
  taverna: { h: 64, wall: ['intonaco', { color: '#e2bf86' }], low: '#8a5c38', dado: { h: 24, color: '#7b4e2e', kind: 'assi', cap: '#5b3a22' }, beams: '#573822', floor: ['assi', { a: '#9b6e42' }], carpet: 'rustico', window: 'casa', curtain: '#a8443a', sconce: 'ferro', door: '#6a4326', frame: '#573822' },
  tempio: { h: 96, wall: ['marmo', { color: '#f0eadb' }], low: '#d9d0bc', dado: { h: 22, color: '#d7cdb8', kind: 'lastra', cap: '#e0ae45' }, cornice: '#f6f1e4', gilt: true, floor: ['marmo', { a: '#e8e1d0', b: '#dcd4c2', inlay: '#c99b48' }], border: '#c9a35a', carpet: 'tempio', window: 'vetrata', sconce: 'oro', door: '#8a6236', frame: '#f6f1e4' },
  erbe: { h: 64, wall: ['intonaco', { color: '#cfdcae' }], low: '#6d7c4e', dado: { h: 22, color: '#5f7a4a', kind: 'assi', cap: '#4b6239' }, beams: '#6a4d30', floor: ['assi', { a: '#8b7a50' }], carpet: 'verde', window: 'casa', curtain: '#6e9a55', sconce: 'ferro', door: '#4f6b3c', frame: '#6a4d30' },
  casa: { h: 58, wall: ['intonaco', { color: '#ecdab4' }], low: '#a07a50', dado: { h: 8, color: '#8a6240', kind: 'assi', cap: '#6d4a2e' }, beams: '#6b482d', floor: ['assi', { a: '#a8794a' }], carpet: 'rustico', window: 'casa', curtain: '#c96a5a', sconce: 'ferro', door: '#7a5030', frame: '#6b482d' },
  abbandonata: { h: 58, wall: ['intonaco', { color: '#b3a68e', bare: .42, under: '#8d6654' }], low: '#75664f', dado: { h: 8, color: '#67543f', kind: 'assi', cap: '#54432f' }, beams: '#54432f', floor: ['assi', { a: '#86735a', gaps: .1, spread: .36 }], carpet: 'logoro', window: 'rotta', sconce: 'ferro', door: '#5c4a36', frame: '#54432f' },
  biblioteca: { h: 86, wall: ['carta', { color: '#3d5f56', stripe: '#36554d' }], low: '#5b3b26', dado: { h: 30, color: '#6b4429', kind: 'pannelli', cap: '#8a5a34' }, beams: '#573622', floor: ['parquet', { a: '#8e5f38', b: '#7c5030' }], carpet: 'persiano', window: 'alta', sconce: 'oro', door: '#55351f', frame: '#6b4429' },
  caserma: { h: 74, wall: ['mattoni', { color: '#a5a397', w: 18, h: 9 }], low: '#6d6c64', dado: { h: 9, color: '#77766e', kind: 'lastra', cap: '#8b8a80' }, beams: '#5b412b', floor: ['lastre', { a: '#8d8b83', b: '#827f77', size: 24, joint: .7 }], window: 'griglia', sconce: 'torcia', door: '#5b3d26', frame: '#7d7b73' },
  baita: { h: 58, wall: 'tronchi', color: '#9a6a40', low: '#7b5231', floor: ['assi', { a: '#94683f', width: 10 }], carpet: 'pelle', window: 'casa', curtain: '#5f7f52', sconce: 'ferro', door: '#5f3f24', frame: '#6b482d' },
  forno: { h: 60, wall: ['intonaco', { color: '#f3e3c2' }], low: '#b07a4e', dado: { h: 24, color: '#c97f55', kind: 'piastrelle', cap: '#8a5a36' }, beams: '#7a5232', floor: ['lastre', { a: '#d0a472', b: '#bf8a5a', size: 16, material: M.tile, joint: .72 }], carpet: 'rustico', window: 'casa', curtain: '#e0a040', sconce: 'ferro', door: '#7a5030', frame: '#7a5232' },
  sartoria: { h: 64, wall: ['carta', { color: '#ecd3da', stripe: '#dfbfca' }], low: '#8a6274', dado: { h: 20, color: '#a98a97', kind: 'pannelli', cap: '#7c5a68' }, cornice: '#f1e4e6', floor: ['parquet', { a: '#a8825f', b: '#977150', size: 32, strip: 8 }], carpet: 'viola', window: 'casa', curtain: '#8a4f80', sconce: 'oro', door: '#7c5a68', frame: '#a98a97' },
  cucina: { h: 74, wall: ['mattoni', { color: '#cfc0a2', w: 18, h: 9, joint: .74, spread: .14 }], low: '#8b7a5f', dado: { h: 34, color: '#e4ded0', kind: 'piastrelle', cap: '#4f6f96' }, beams: '#5d432c', floor: ['lastre', { a: '#b58a63', b: '#a2764f', size: 16, material: M.tile, joint: .7 }], window: 'griglia', sconce: 'ferro', door: '#5a3a24', frame: '#a89a80' },
  appartamento: { h: 88, wall: ['carta', { color: '#8c3a44', stripe: '#7f323d', width: 6 }], low: '#6c5a52', dado: { h: 26, color: '#6b4429', kind: 'pannelli', cap: '#d3a03c' }, cornice: '#dcc9a0', gilt: true, floor: ['parquet', { a: '#7d4a34', b: '#6d3e2c' }], carpet: 'reale', window: 'alta', sconce: 'oro', door: '#4a2f1e', frame: '#dcc9a0' },
  municipio: { h: 78, wall: ['intonaco', { color: '#efe2c4' }], low: '#8f7650', dado: { h: 30, color: '#7a5434', kind: 'pannelli', cap: '#a87a45' }, cornice: '#f4ead0', floor: ['parquet', { a: '#c09a68', b: '#b08a58', size: 32, strip: 8 }], border: '#7a5434', carpet: 'verde', window: 'alta', curtain: '#2f6148', sconce: 'oro', door: '#5f3f26', frame: '#7a5434' },
  stelle: { h: 86, wall: ['stelle', { color: '#3c4468' }], low: '#4c4f60', dado: { h: 26, color: '#c2bba9', kind: 'lastra', cap: '#cda74e' }, cornice: '#cda74e', floor: ['lastre', { a: '#7d8092', b: '#6d7084' }], carpet: 'stelle', window: 'tonda', sconce: 'oro', door: '#3a2f4a', frame: '#c2bba9' },
  stalla: { h: 66, wall: ['assi', { color: '#a8764a' }], low: '#7c5636', beams: '#5f412a', floor: ['terra', { a: '#8c6b48', straw: .52 }], carpet: 'rustico', window: 'griglia', sconce: 'lanterna', door: '#6a4628', frame: '#5f412a' },
  locanda: { h: 62, wall: ['carta', { color: '#ecd59a', stripe: '#e2c684' }], low: '#8c5a42', dado: { h: 22, color: '#2f7378', kind: 'pannelli', cap: '#c9973f' }, beams: '#70462f', floor: ['assi', { a: '#9a6248' }], carpet: 'motel', window: 'casa', curtain: '#2f7378', sconce: 'ferro', door: '#7a4a30', frame: '#70462f' },
  casino: { h: 78, wall: ['carta', { color: '#4a2744', stripe: '#3f1f3b' }], low: '#3a1d30', dado: { h: 26, color: '#5c2230', kind: 'pannelli', cap: '#e2aa3d' }, cornice: '#e2aa3d', gilt: true, floor: ['lastre', { a: '#7a2434', b: '#5a1a2a', size: 16, joint: .8 }], carpet: 'casino', window: 'tonda', sconce: 'oro', door: '#5c2230', frame: '#e2aa3d' },
  redazione: { h: 66, wall: ['mattoni', { color: '#b98f6e', w: 12, h: 6, joint: .74, spread: .2 }], low: '#6f5a42', dado: { h: 22, color: '#5b4230', kind: 'assi', cap: '#46321f' }, beams: '#46321f', floor: ['assi', { a: '#94795a' }], carpet: 'rustico', window: 'griglia', sconce: 'lanterna', door: '#5b4230', frame: '#46321f' },
  serraglio: { h: 66, wall: ['assi', { color: '#c4a878', width: 9 }], low: '#7c6238', dado: { h: 20, color: '#6e5432', kind: 'assi', cap: '#57401f' }, beams: '#57401f', floor: ['terra', { a: '#8a744c', straw: .4 }], carpet: 'verde', window: 'griglia', sconce: 'lanterna', door: '#5f4526', frame: '#57401f' },
  cantina: { h: 50, wall: ['mattoni', { color: '#8c7d6c', w: 16, h: 8, joint: .56, spread: .34 }], low: '#57493c', beams: '#46331f', floor: ['ciottoli', { a: '#6f6152', joint: .56 }], window: 'feritoia', sconce: 'ferro', door: '#4b3423', frame: '#7a6c5c' },
  cripta: { h: 60, wall: ['mattoni', { color: '#c6c0b0', w: 22, h: 11, joint: .66, spread: .2 }], low: '#8f8a7c', dado: { h: 8, color: '#a8a294', kind: 'lastra', cap: '#b8b2a4' }, floor: ['lastre', { a: '#aca797', b: '#9d9888', joint: .62 }], window: 'feritoia', sconce: 'torcia', door: '#4b3423', frame: '#d8d2c2' },
  segreta: { h: 60, wall: ['mattoni', { color: '#6a6b76', w: 20, h: 10, joint: .5, spread: .3 }], low: '#45464f', dado: { h: 8, color: '#565761', kind: 'lastra', cap: '#62636e' }, floor: ['lastre', { a: '#5f606a', b: '#555660', joint: .56 }], window: 'feritoia', sconce: 'torcia', door: '#3a2c22', frame: '#7c7d88' },
  archivio: { h: 66, wall: ['mattoni', { color: '#b8a47e', w: 18, h: 9, joint: .7, spread: .2 }], low: '#6d5236', dado: { h: 24, color: '#5f3f26', kind: 'pannelli', cap: '#7f5733' }, beams: '#4b311d', floor: ['assi', { a: '#7f5836' }], carpet: 'persiano', window: 'feritoia', sconce: 'lanterna', door: '#4f3320', frame: '#5f3f26' },
};

/* Ogni stanza: lo stile e che cosa sta sui muri alti, una lettera per casella (n: da ovest a est, w: da nord a sud).
   w finestra · V vetrata a sesto acuto · R rosone · l lume · | lesena · b stendardo · D drappo del trono (due caselle) · q quadro · Q quadro grande (due)
   s scudo e spade · c mensola con stoviglie · h erbe appese · t attrezzi · k chiavi · e mensola di libri · a trofeo di corna · m carte e avvisi
   g prosciutti e aglio · x ragnatela · i edera · r stoffe appese · u orologio. Dove c'è un passaggio il muro ci pensa da solo. */
export const ROOMS = {
  in_castle: { style: 'castello', n: '..VbV|D-|VbV..', w: '.V|bV.|.V.|V..' },
  in_smith: { style: 'fucina', n: 'stst.t..l', w: 'lwt.lw.tl' },
  in_tavern: { style: 'taverna', n: '..wecccwa.wc', w: 'lwb.wl.qw...', rug: [[8.55, 10.15, 3.2, 2.5, 'rustico']] },
  in_temple: { style: 'tempio', n: '.V.|.R.|.V.', w: '|V|V|V|V|V|' },
  in_alch: { style: 'erbe', n: 'hhhwihhh', w: 'iwh.wlwi' },
  in_house1: { style: 'casa', n: 'q.wcwl', w: 'lw.wqw', rug: [[1.2, 5.2, 4.4, 1.5, 'blu']] },
  in_house2: { style: 'abbandonata', n: 'xwx...', w: 'xw.xwx', rug: [[1.3, 3.2, 1.6, 2.4, 'logoro']] },
  in_house3: { style: 'casa', n: 'mswaqw', w: 'lwm.wq', rug: [[2.6, 2.3, 3, 2.6, 'verde']] },
  in_library: { style: 'biblioteca', n: '....wl....', w: '.wQ-...wlw' },
  in_caserma: { style: 'caserma', n: 'bwswsl.wlswswb', w: 'lws.wbw.wsw..l' },
  in_capanna: { style: 'baita', n: '.w..w..', w: '.waltwm' },
  in_panetteria: { style: 'forno', n: '.l.wcw..w.', w: 'wg.cw.wlwg' },
  in_sartoria: { style: 'sartoria', n: 'wlwqwrr.w.', w: 'wrqwlwrw..' },
  cas_galleria: { style: 'castello', n: 'b.|V||.|V|.b', w: '.V|bV..V|..|' },
  cas_consiglio: { style: 'castello', n: 'b.|.VQ-V.|.b', w: '|V|Vb..V|VbV' },
  cas_cucine: { style: 'cucina', n: '..wccccwgg', w: '.wcgw.wclw' },
  cas_appartamenti: { style: 'appartamento', n: '.wl.wQ-.wlw.', w: '.wqwl..xwqwx' },
  in_municipio: { style: 'municipio', n: 'wbl.w.bQ-.w.lw', w: 'bwlwqwlwqw.lw.' },
  in_osservatorio: { style: 'stelle', n: '..w.ww.w..', w: '.w.wmwlw..' },
  in_scuderia: { style: 'stalla', n: 'wltwltwltwt.', w: 'w.wtlwrw.wtw' },
  in_motel: { style: 'locanda', n: '.w.wkkkkkkw.w.', w: 'lwqwql.lw.qwlw' },
  in_casino: { style: 'casino', n: '..l.wb..bw.l..', w: 'wlqwlwqwlwqwlw' },
  in_gazzetta: { style: 'redazione', n: '..m..ww..m..', w: 'wlmw.wlwmw.w' },
  in_serraglio: { style: 'serraglio', n: '..wlwbw..wbwlw..', w: 'lwtwlwtw.lw.bw.w' },
  lib_archivio: { style: 'archivio', n: '...l..l...', w: '.lw.l.w.mw' },
  tav_camere: { style: 'taverna', n: 'w..qw..lw.', w: '.wl.qw..w.' },
  tav_cantina: { style: 'cantina', n: '..wl..wl..', w: 'l.w.l.w.l.' },
  tem_cripta: { style: 'cripta', n: '|w.|..|.w|', w: '|w|.w.|w|.' },
  casino_vip: { style: 'casino', n: '..b..b.l..', w: 'lQ-wlwqwl.' },
  bar_dorm: { style: 'caserma', n: 'w.ws.wsl.w', w: '.lw..ws.lw' },
  oss_cupola: { style: 'stelle', n: '.w..mw..w.', w: '.wlw..wl.w' },
  mun_piano: { style: 'municipio', n: '...w.lw...', w: 'wlQ-w..lwl' },
  in_motel2: { style: 'locanda', n: 'wl...q.l.q.l..lw', w: '.w.' },
  cas_armeria: { style: 'castello', n: 'b..|s.s|..', w: 's|Vs|Vs..b' },
  cas_passaggio: { style: 'segreta', n: '...xl.xl.x', w: 'x.lx.x.lx.' },
  cas_archivio: { style: 'archivio', n: '....wl....', w: '.w.w.lm..w' },
  in_stanza1: { style: 'locanda', n: 'qw..w..lw.', w: '.wl.wqw.lw' },
  cas_prigioni: { style: 'segreta', n: 'w.l.w...w.l', w: 'x.....x.xw.' },
  cas_cripta: { style: 'segreta', n: '|.........|.', w: '|w.|.w.|.w|.' },
};
// Le sei camere del motel hanno la stessa pianta: un guscio solo.
export const roomOf = id => /^in_stanza[1-6]$/.test(id) ? 'in_stanza1' : id;

// Quello che è murato: entra nella rientranza fino al muro, e lì il muro non ha né zoccolo né travi. Codice → modello, per zona; gli altri arredi stanno
// nella loro casella, davanti allo zoccolo.
const NOBLE_HEARTHS = ['cas_consiglio', 'cas_appartamenti', 'mun_piano'];
const builtIn = (id, code) => code === 'F' ? id === 'in_smith' ? forge : () => hearth(NOBLE_HEARTHS.includes(id) ? 1 : 0) : code === 'K' && id === 'in_castle' ? thrones : code === 'X' && id === 'in_temple' ? () => altar(3) : null;

export const TALL = 'SFwKɱ<|12ŧȼMŞƥƪ3!'; // gli arredi alti: quello che sta sul muro dietro di loro sale più su

// La pianta: dove si sta (anche sugli arredi), dove ci sono i muri, che rettangolo occupa.
export function plan(zone) {
  const n = zone.size, gate = new Set(zone.entities.filter(e => e.k === 'po' && e.st === 'exit').map(e => `${Math.floor(e.px)},${Math.floor(e.py)}`)); // la casella dell'uscita sta dentro il muro: la fa il passaggio
  const floor = (x, y) => x >= 0 && y >= 0 && x < n && y < n && zone.terrain[y][x] !== '1' && zone.terrain[y][x] !== '9' && !gate.has(`${x},${y}`), box = [n, n, 0, 0];
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) if (floor(x, y)) { box[0] = Math.min(box[0], x); box[1] = Math.min(box[1], y); box[2] = Math.max(box[2], x + 1); box[3] = Math.max(box[3], y + 1) }
  const code = new Map(); for (const [c, cells] of Object.entries(zone.decor)) for (const i of cells) code.set(i, c);
  const doors = zone.entities.filter(e => e.k === 'po' || e.k === 'portac').map(e => ({ x: Math.floor(e.px), y: Math.min(box[3], Math.floor(e.py)), kind: e.k === 'portac' ? 'occhio' : e.st, face: e.k === 'portac' ? 'n' : e.st === 'exit' ? 's' : e.face ?? 's', at: e.k === 'portac' ? e.px * T : Math.floor(e.st === 'exit' || e.face === 's' || e.face === 'n' ? e.px : e.py) * T + 16, title: e.n, locked: !!e.locked }));
  return { n, floor, box, code: (x, y) => code.get(y * n + x) ?? '', carpet: (x, y) => floor(x, y) && zone.terrain[y][x] === '8', doors };
}

// Un muro alto visto da dentro: `a` lungo il muro, `y` in alto, `d` verso la stanza (0 è il primo voxel che sporge; il muro va da -THICK a -1).
class Wall {
  constructor(grid, side, base) { Object.assign(this, { grid, side, base }) }
  at(a, y, d) { return this.side === 'n' ? [a, y, this.base + d] : [this.base + d, y, a] }
  box(a0, y0, d0, a1, y1, d1, fill) {
    for (let a = Math.round(a0); a < Math.round(a1); a++) for (let y = Math.round(y0); y < Math.round(y1); y++) for (let d = d0; d < d1; d++) this.grid.put(...this.at(a, y, d), typeof fill === 'function' ? (x, Y, z, old) => fill(a, y, d, old) : fill);
  }
  // Un disegno: ogni lettera un colore. Le righe vanno dall'alto in basso, `m` è il centro.
  picture(m, y, d, rows, inks, depth = 1) { rows.forEach((row, r) => [...row].forEach((ch, c) => { if (inks[ch]) this.box(m - (row.length >> 1) + c, y + rows.length - 1 - r, d, m - (row.length >> 1) + c + 1, y + rows.length - r, d + depth, inks[ch]) })) }
}

const grain = (c, seed = 1) => { const t = tones(c, M.wood); return (a, y, d) => t(.9 + .2 * hash(a >> 5, y >> 4, d >> 3, seed)) };

function raise(wall, a0, a1, s, H) {
  const paint = s.wall === 'tronchi' ? null : WALLS[s.wall[0]](s.wall[1]), outer = tones(s.low, M.stone)(.8);
  if (!paint) { // tronchi: ogni fila è un tondo, sporgente al centro
    const t = tones(s.color, M.wood);
    wall.box(a0, 0, -THICK, a1, H, 1, (a, y, d) => { const k = Math.floor(y / 8), r = y - k * 8, bulge = r === 0 || r === 7 ? -2 : r === 1 || r === 6 ? 0 : 1; if (d >= bulge) return undefined; return r === 0 ? t(.55) : t((r > 5 ? 1.1 : r < 2 ? .82 : 1) * (.92 + .16 * hash(Math.floor((a + k * 37) / 70), k, 0, 5))) });
  } else wall.box(a0, 0, -THICK, a1, H, 0, (a, y, d) => d === -THICK ? outer : paint(a, y));
  if (s.dado) {
    const { h, color, kind, cap } = s.dado, wood = tones(color, M.wood), stone = tones(color, M.stone), tile = tones(color, M.tile);
    const fill = { assi: (a, y) => wood((a + 640) % 7 === 0 ? .64 : .9 + .2 * hash(Math.floor((a + 640) / 7), 0, 0, 3)), pannelli: (a, y) => { const u = (a + 640) % 16, e = Math.min(u, 15 - u, y - 5, h - 3 - y); return wood(y < 4 ? .8 : e === 1 ? .7 : e < 1 ? 1.04 : .92) }, lastra: (a, y) => stone((a + 640) % 32 === 0 ? .78 : .96 + .08 * hash((a + 640) >> 5, 0, 0, 4)), piastrelle: (a, y) => tile(y % 6 === 5 || (a + 640) % 6 === 5 ? .76 : .94 + .14 * hash((a + 640) / 6 | 0, y / 6 | 0, 0, 4)) }[kind];
    wall.box(a0, 0, 0, a1, h, 1, fill); wall.box(a0, h, 0, a1, h + 2, 2, s.gilt || kind === 'lastra' && cap !== color ? tones(cap, s.gilt ? M.gold : M.stone)(1) : grain(cap, 7));
  }
  if (s.beams) { const b = grain(s.beams, 11); wall.box(a0, H - 9, 0, a1, H - 3, 2, b); for (let a = a0 + INSET + THICK - 3; a < a1 - 4; a += 64) if (a > a0) wall.box(a, s.dado ? s.dado.h + 2 : 0, 0, a + 6, H - 9, 2, b); }
  if (s.cornice) { const c = tones(s.cornice, M.stone); wall.box(a0, H - 12, 0, a1, H - 9, 1, c(.92)); wall.box(a0, H - 9, 0, a1, H - 4, 2, c(1)); wall.box(a0, H - 4, 0, a1, H, 3, c(1.05)); if (s.gilt) wall.box(a0, H - 11, 1, a1, H - 10, 2, GOLD(1)) }
}
const cap = (wall, a0, a1, H) => { wall.box(a0, H - 1, -THICK, a1, H, 4, (a, y, d, old) => old ? CUT : undefined) };

// ---- quello che sta sui muri ------------------------------------------------------------------------------------------------

const PANE = c => ink(c, M.glass, .3), LEAD = ink('#3a3a44', M.metal);
const daylight = (wall, m, y, lights, energy = .55, color = '#dbe6ff') => { const [x, Y, z] = wall.at(m, y, 9); lights.push(at(x, Y, z, 3.4, color, energy)) };

function opening(wall, m, y0, half, h, arch) { // buca il muro da parte a parte; `arch` dice quanto è alto l'arco a una certa distanza dal centro
  const top = c => y0 + h + (arch ? arch(c) : 0);
  for (let a = m - half; a < m + half; a++) wall.box(a, y0, -THICK, a + 1, top(Math.abs(a + .5 - m)), 4, 0);
  return top;
}

const WINDOWS = {
  casa(wall, m, high, s, lights) {
    const y = high ? Math.min(s.h - 34, 40) : 24, frame = grain(s.frame, 13), top = opening(wall, m, y, 10, 21);
    wall.box(m - 12, y - 2, -3, m + 12, y + 23, 2, (a, Y, d, old) => a < m - 10 || a >= m + 10 || Y < y || Y >= y + 21 ? frame(a, Y, d) : undefined);
    wall.box(m - 10, y, -8, m + 10, y + 21, -7, (a, Y) => Math.abs(a + .5 - m) < 1 || Y - y === 12 ? frame(a, Y, 0) : PANE((a * 3 + Y) % 11 < 3 ? '#f2f6ff' : '#d3e4f6'));
    wall.box(m - 14, y - 4, 0, m + 14, y - 2, 4, frame);
    if (s.curtain) { const c = tones(s.curtain, M.cloth); wall.box(m - 15, y + 24, 1, m + 15, y + 25, 3, IRON(1)); for (const e of [-1, 1]) for (let k = 0; k < 6; k++) { const a = e < 0 ? m - 14 + k : m + 13 - k, low = k < 3 ? 0 : (k - 2) * 4; wall.box(a, y + low, 2, a + 1, y + 24, k % 2 ? 3 : 4, c(k % 2 ? .84 : 1.04)) } }
    void top; daylight(wall, m, y + 12, lights);
  },
  alta(wall, m, high, s, lights) {
    const y = 34, half = 10, h = s.h - 34 - y + 8, round = c => Math.round(Math.sqrt(Math.max(0, half * half - c * c))), frame = grain(s.frame, 13); if (h < 12) return;
    const top = opening(wall, m, y, half, h, round); for (let a = m - half - 2; a < m + half + 2; a++) for (let Y = y - 2; Y < y + h + half + 3; Y++) { const c = Math.abs(a + .5 - m), inside = c < half && Y >= y && Y < top(c); if (inside) wall.box(a, Y, -8, a + 1, Y + 1, -7, c < 1 || (Y - y) % 12 === 11 || ((a - m + 400 + Y) % 8 === 0) ? LEAD : PANE(hash((a - m + 400 + Y) >> 3, (a - m + 400 - Y) >> 3, 0, 5) > .7 ? '#f6e6b8' : '#dcebf4')); else if (Y < y ? c < half + 2 : Math.hypot(c, Math.max(0, Y - y - h)) < half + 2.2) wall.box(a, Y, -3, a + 1, Y + 1, 2, frame) }
    wall.box(m - 14, y - 4, 0, m + 14, y - 2, 4, frame);
    if (s.curtain) { const c = tones(s.curtain, M.cloth); for (const e of [-1, 1]) for (let k = 0; k < 5; k++) { const a = e < 0 ? m - 15 + k : m + 14 - k; wall.box(a, y - 6, 2, a + 1, y + h + 4, k % 2 ? 3 : 4, (b, Y) => Math.abs(Y - y - 8) < 2 ? GOLD(1) : c(k % 2 ? .82 : 1.04)) } wall.box(m - 17, y + h + 4, 1, m + 17, y + h + 6, 4, BRASS(1)) }
    daylight(wall, m, y + 20, lights, .6);
  },
  vetrata(wall, m, high, s, lights) {
    const y = 38, half = 11, h = Math.min(30, s.h - 70), peak = c => Math.round(16 * Math.pow(Math.max(0, 1 - c / half), .62)), stone = tones(s.frame, M.stone), top = opening(wall, m, y, half, h, peak), royal = s.floor[0] === 'lastre';
    const field = royal ? ['#2c5fb4', '#3f7fd0', '#234a94'] : ['#e8c25a', '#f3dd94', '#8fc0e8'], accents = royal ? ['#e8b53c', '#c7343f'] : ['#d8704a', '#5f9fd8'];
    for (let a = m - half - 3; a < m + half + 3; a++) for (let Y = y - 3; Y < y + h + 20; Y++) {
      const c = Math.abs(a + .5 - m), inside = c < half && Y >= y && Y < top(c), v = Y - y;
      if (!inside) { const near = Y < y ? c < half + 3 : c < half + 3 && Y < y + h + Math.round(19 * Math.pow(Math.max(0, 1 - c / (half + 3)), .6)) + 1; if (near) wall.box(a, Y, -4, a + 1, Y + 1, Y < y ? 4 : 2, stone(Y < y ? 1.04 : .96)); continue }
      const u = a - m + 400, ring = Math.hypot(a + .5 - m, v - h * .62), lead = c < 1 && ring > 8 || Math.abs(ring - 8) < .6 || (ring > 8 && (v % 11 === 10 || (u + (v / 11 | 0) * 4) % 9 === 0));
      const row = CROWN[Math.round(h * .62) + 2 - v], crown = royal && row?.[a - m + 4] > '.';
      const sun = ring < 7.4 && !royal && ring < 4;
      wall.box(a, Y, -8, a + 1, Y + 1, -7, lead ? LEAD : crown || sun ? PANE('#ffe08a') : ring < 7.4 ? PANE(accents[1]) : PANE(v < 11 || v > h + 4 ? accents[0] : pick(field, hash(Math.floor(u / 9), Math.floor(v / 11), a >= m ? 1 : 0, 8))));
    }
    daylight(wall, m, y + 20, lights, .8, royal ? '#a9c4ff' : '#ffe8b8');
  },
  tonda(wall, m, high, s, lights) {
    const y = Math.min(s.h - 24, 52), frame = tones('#cda74e', M.gold);
    for (let a = -13; a < 13; a++) for (let b = -13; b < 13; b++) { const r = Math.hypot(a + .5, b + .5); if (r < 10) { wall.box(m + a, y + b, -THICK, m + a + 1, y + b + 1, 4, 0); wall.box(m + a, y + b, -8, m + a + 1, y + b + 1, -7, Math.abs(a + .5) < 1 || Math.abs(b + .5) < 1 || Math.abs(r - 5) < .6 ? LEAD : PANE(r < 5 ? '#ffe6a4' : '#b8d0f4')) } else if (r < 12.6) wall.box(m + a, y + b, -3, m + a + 1, y + b + 1, 2, frame(r < 11 ? .86 : 1.04)) }
    daylight(wall, m, y, lights, .6, '#c4d4ff');
  },
  griglia(wall, m, high, s, lights) {
    const y = high ? Math.min(s.h - 30, 46) : 34, frame = tones(s.frame, M.stone); opening(wall, m, y, 9, 18);
    wall.box(m - 12, y - 3, -4, m + 12, y + 21, 1, (a, Y) => a < m - 9 || a >= m + 9 || Y < y || Y >= y + 18 ? frame((a + Y) % 9 === 0 ? .8 : 1) : undefined); wall.box(m - 13, y - 4, 0, m + 13, y - 2, 3, frame(1.06));
    wall.box(m - 9, y, -8, m + 9, y + 18, -7, (a, Y) => (a - m + 9) % 6 === 5 || (Y - y) % 6 === 5 ? IRON(1) : PANE('#dbe6ee')); daylight(wall, m, y + 9, lights, .5);
  },
  feritoia(wall, m, high, s, lights) {
    const y = s.h - 26, frame = tones(s.frame, M.stone); opening(wall, m, y, 7, 11); wall.box(m - 9, y - 2, -4, m + 9, y + 13, 1, (a, Y) => a < m - 7 || a >= m + 7 || Y < y || Y >= y + 11 ? frame(1) : undefined);
    wall.box(m - 7, y, -8, m + 7, y + 11, -7, PANE('#a9bfe0')); for (const a of [-5, -1, 3]) wall.box(m + a, y, -5, m + a + 2, y + 11, -3, IRON(1)); daylight(wall, m, y, lights, .45, '#9fb8ff');
  },
  rotta(wall, m, high, s, lights) {
    const y = 24, frame = grain(s.frame, 13), board = tones('#7a6448', M.wood); opening(wall, m, y, 10, 21);
    wall.box(m - 12, y - 2, -3, m + 12, y + 23, 2, (a, Y) => a < m - 10 || a >= m + 10 || Y < y || Y >= y + 21 ? frame(a, Y, 0) : undefined);
    wall.box(m - 10, y, -8, m + 10, y + 21, -7, (a, Y) => Math.abs(a + .5 - m) < 1 || Y - y === 11 ? frame(a, Y, 0) : hash((a - m) >> 2, (Y - y) >> 2, 0, m) > .45 ? PANE('#b9c6c8') : 0);
    for (const [y0, tilt] of [[3, .25], [12, -.2]]) for (let a = -14; a < 14; a++) { const Y = y + y0 + Math.round((a + 14) * tilt * .4 + (tilt < 0 ? 4 : 0)); wall.box(m + a, Y, 2, m + a + 1, Y + 5, 3, board(a === -12 || a === 11 ? .6 : .92 + .12 * hash(a >> 3, y0, 0, 2))) }
    daylight(wall, m, y + 12, lights, .4, '#cfe0e8');
  },
};

const CROWN = ['....g....', 'g..ggg..g', 'gg.ggg.gg', 'ggggggggg', 'grgbgbgrg', 'ggggggggg'], CROWN_INKS = { g: GOLD(1), r: ink('#c0263a', M.gem), b: ink('#2a62c8', M.gem) };

const HANGINGS = {
  w: (wall, m, high, s, lights) => WINDOWS[s.window](wall, m, high, s, lights),
  V: (wall, m, high, s, lights) => WINDOWS.vetrata(wall, m, high, s, lights),
  // Il rosone del Tempio: il sole della Luce.
  R(wall, m, high, s, lights) {
    const y = 60, stone = tones(s.frame, M.stone);
    for (let a = -29; a < 29; a++) for (let b = -29; b < 29; b++) {
      const r = Math.hypot(a + .5, b + .5), t = Math.atan2(b + .5, a + .5), k = ((t / Math.PI * 6) % 1 + 1) % 1, petal = Math.floor((t + Math.PI) / Math.PI * 6);
      if (r >= 28.6) continue; if (r > 24) { wall.box(m + a, y + b, -3, m + a + 1, y + b + 1, r > 27 ? 2 : 3, r > 27 ? stone(.94) : GOLD(1)); continue }
      wall.box(m + a, y + b, -THICK, m + a + 1, y + b + 1, 4, 0);
      const lead = Math.abs(r - 8) < .7 || Math.abs(r - 17) < .7 || (r > 8 && (k < .5 / r * 2 || k > 1 - .5 / r * 2));
      wall.box(m + a, y + b, -8, m + a + 1, y + b + 1, -7, lead ? LEAD : PANE(r < 8 ? '#fff0b0' : r < 17 ? (petal % 2 ? '#f2b83c' : '#ffd878') : petal % 2 ? '#6fa8e0' : '#e27a4e'));
    }
    const [x, Y, z] = wall.at(m, y, 14); lights.push(at(x, Y, z, 7, '#ffe6a8', 1.5));
  },
  l(wall, m, high, s, lights) {
    const y = high ? 62 : 38, metal = s.sconce === 'oro' ? GOLD : IRON;
    if (s.sconce === 'torcia') { wall.box(m - 2, y - 4, 0, m + 2, y + 2, 1, IRON(.9)); wall.box(m - 1, y - 2, 1, m + 1, y, 5, IRON(1)); wall.box(m - 1, y - 6, 4, m + 1, y + 6, 6, grain('#6b4a2e', 3)); wall.box(m - 2, y + 5, 3, m + 2, y + 8, 7, IRON(1.05)); fire(wall, m, y + 8, 5, 9) }
    else if (s.sconce === 'lanterna') { wall.box(m - 1, y + 8, 0, m + 1, y + 10, 7, IRON(1)); wall.box(m - 3, y - 3, 2, m + 3, y - 2, 8, IRON(1)); wall.box(m - 3, y + 6, 2, m + 3, y + 7, 8, IRON(1)); wall.box(m - 1, y + 7, 4, m + 1, y + 8, 6, IRON(1)); wall.box(m - 2, y - 2, 3, m + 2, y + 6, 7, (a, Y, d) => (a === m - 2 || a === m + 1) && (d === 3 || d === 6) ? IRON(1) : ink('#ffc65e', M.fire, .3)) }
    else { wall.box(m - 3, y - 6, 0, m + 3, y + 3, 1, metal(.9)); wall.box(m - 1, y - 4, 1, m + 1, y - 2, 5, metal(1)); for (const e of [-4, 3]) { wall.box(Math.min(m, m + e), y - 3, 3, Math.max(m, m + e + 1), y - 2, 5, metal(1)); wall.box(m + e - 1, y - 2, 3, m + e + 2, y - 1, 6, metal(1.06)); wall.box(m + e, y - 1, 4, m + e + 1, y + 4, 5, WAX(1)); wall.box(m + e, y + 4, 4, m + e + 1, y + 7, 5, FLAME[0]) } }
    const [x, Y, z] = wall.at(m, y + 8, 12); lights.push(at(x, Y, z, 4.6, '#ffb35c', 1.25));
  },
  // Una lesena con il capitello: divide il muro in campate.
  '|'(wall, m, high, s) { const c = tones(s.frame, M.stone), H = s.h - 12; wall.box(m - 7, 0, 0, m + 7, 8, 4, c(.92)); wall.box(m - 5, 8, 0, m + 5, H - 8, 3, (a, y) => c((a - m + 5) % 5 === 2 ? .86 : 1.02)); wall.box(m - 6, H - 8, 0, m + 6, H - 6, 4, s.gilt ? GOLD(1) : c(.9)); wall.box(m - 7, H - 6, 0, m + 7, H, 4, c(1.06)) },
  b(wall, m, high, s) {
    const y1 = s.h - 16, y0 = high ? 58 : Math.max(34, y1 - 46), blue = tones(s === STYLES.casino ? '#1f6a4c' : s === STYLES.serraglio ? '#a8402f' : '#2b4f97', M.cloth), w = 8;
    wall.box(m - w - 3, y1, 2, m + w + 3, y1 + 2, 4, BRASS(1)); wall.box(m - w, y0, 2, m + w, y1, 3, (a, y) => { const c = Math.abs(a + .5 - m); if (y - y0 < (w - c) * .9) return undefined; return c > w - 1.6 ? GOLD(1) : y > y1 - 4 ? GOLD(.94) : blue((a - m + 40) % 6 === 0 ? .86 : 1) });
    if (y1 - y0 > 24) wall.picture(m, y0 + ((y1 - y0) >> 1) - 1, 3, CROWN, { ...CROWN_INKS, r: GOLD(.8), b: GOLD(.8) });
  },
  // Il drappo dietro i troni: due caselle, dal baldacchino al pavimento.
  D(wall, m0, high, s) {
    const m = m0 + 16, blue = tones('#24468c', M.cloth), y1 = s.h - 14;
    wall.box(m - 30, 0, 0, m + 30, y1, 2, (a, y) => { const c = Math.abs(a + .5 - m), fold = Math.floor(Math.abs(a - m) / 4) % 2; return c > 27 ? GOLD(fold ? .9 : 1) : blue((fold ? .8 : 1) * (y < 20 ? .9 : 1)) });
    wall.box(m - 33, y1, 0, m + 33, y1 + 4, 9, BRASS(1)); wall.box(m - 32, y1 - 10, 2, m + 32, y1, 8, (a, y, d) => { if (d < 7 && Math.abs(a + .5 - m) < 31) return undefined; const k = (((a - m) % 11) + 11) % 11; return y1 - y > 10 - Math.abs(k - 5) * .8 ? undefined : y1 - y > 8 - Math.abs(k - 5) * .8 ? GOLD(1) : tones('#a32431', M.cloth)(k < 2 ? .84 : 1) });
    for (const [dy, scale] of [[52, 3]]) CROWN.forEach((row, r) => [...row].forEach((ch, c) => { if (CROWN_INKS[ch]) wall.box(m + (c - 4.5) * scale, dy + (5 - r) * scale, 2, m + (c - 3.5) * scale, dy + (6 - r) * scale, 3, CROWN_INKS[ch]) }));
  },
  q: (wall, m, high, s) => painting(wall, m, high ? 58 : 34, 9, 18, m + s.h),
  Q: (wall, m, high, s) => { if (s === STYLES.municipio || s === STYLES.castello || s === STYLES.biblioteca) return map(wall, m + 16, high ? 58 : 38); painting(wall, m + 16, high ? 58 : 38, 20, 24, m) },
  s(wall, m, high, s) {
    const y = high ? 58 : 44, red = tones('#2b4f97', M.paint), steel = tones('#c3cbd4', M.metal);
    for (const e of [-1, 1]) for (let k = -13; k < 14; k++) { const a = m + e * k * .82; wall.box(a - 1, y + k, 1, a + 1, y + k + 1, 2, k < -8 ? GOLD(.9) : steel(1)) }
    for (let a = -8; a < 8; a++) for (let b = -10; b < 9; b++) { const c = Math.abs(a + .5), wide = b > -2 ? 8 : 8 * Math.sqrt(Math.max(0, 1 - ((b + 2) / 8.5) ** 2)); if (c < wide) wall.box(m + a, y + b, 1, m + a + 1, y + b + 1, 4, c > wide - 1.5 || b === 8 ? GOLD(1) : (a < 0) !== (b < 0) ? red(1) : tones('#e8e0cc', M.paint)(1)) }
  },
  c(wall, m, high, s) {
    const y = high ? 60 : 36, wood = grain('#7a5030', 4); for (const Y of [y, y + 14]) { if (Y + 12 > s.h) continue; wall.box(m - 15, Y, 0, m + 15, Y + 2, 7, wood); for (const e of [-12, 10]) wall.box(m + e, Y - 4, 0, m + e + 2, Y, 3, wood) }
    for (let k = 0; k < 4; k++) { const a = m - 12 + k * 7, c = pick(['#d9d0ba', '#b8603a', '#5f86a8', '#c9973f'], hash(m, k, 0, 4)), t = tones(c, M.tile); wall.box(a, y + 2, 2, a + 4, y + 7 + k % 2, 6, t(1)); if (y + 24 < s.h) { wall.box(a, y + 16, 1, a + 6, y + 22, 2, tones('#efe6d0', M.tile)(1)); wall.box(a + 1, y + 17, 2, a + 5, y + 21, 3, tones(k % 2 ? '#4f7aa8' : '#c9694a', M.tile)(1)) } }
  },
  e(wall, m, high, s) { const y = high ? 60 : 38; wall.box(m - 15, y, 0, m + 15, y + 2, 7, grain('#6b4429', 4)); let a = m - 14, k = 0; while (a < m + 11) { const w = 2 + Math.floor(2 * hash(m, k, 1, 3)), h = 7 + Math.floor(4 * hash(m, k, 2, 3)); wall.box(a, y + 2, 1, a + w, y + 2 + h, 6, tones(pick(['#8a3030', '#2f5a80', '#3f7048', '#a8803a', '#5a3a68'], hash(m, k, 3, 3)), M.leather)(1)); a += w; k++ } },
  h(wall, m, high, s) {
    const y = Math.min(s.h - 12, high ? 60 : 50); wall.box(m - 15, y, 1, m + 15, y + 2, 3, grain('#6b482d', 4));
    for (let k = 0; k < 5; k++) { const a = m - 13 + k * 6, l = 9 + Math.floor(6 * hash(m, k, 0, 6)), c = pick(['#6f9a48', '#8fae5a', '#4f7a40', '#a88fc0', '#c9a24a'], hash(m, k, 1, 6)), t = tones(c, M.leaf); wall.box(a + 1, y - 3, 1, a + 2, y, 3, tones('#c9b48a', M.cloth)(1)); for (let q = 0; q < l; q++) { const w = q < 2 ? 1 : 2; wall.box(a + 1 - w, y - 4 - q, 1, a + 2 + w, y - 3 - q, 2 + (q % 3 !== 0) * 1, t(.8 + .4 * hash(k, q >> 1, m, 7))) } }
  },
  i(wall, m, high, s) { for (let a = m - 16; a < m + 16; a++) for (let y = 14; y < s.h - 10; y++) { const reach = 1 - Math.abs(a - m - 5 * Math.sin(y / 9)) / 17 - (s.h - y) / s.h * .35, n = noise(a, y, 0, 5, m); if (n * .6 + reach < .72) continue; const h = hash(a >> 1, y >> 1, 0, m); wall.box(a, y, 2, a + 1, y + 1, h > .6 ? 4 : 3, tones(pick(['#4f7f35', '#6a9a45', '#3f6d2f'], h), M.leaf)(.85 + .3 * hash(y >> 1, a >> 1, 1, m))) } },
  t(wall, m, high, s) {
    const y = high ? 62 : 46, wood = grain('#6b482d', 4), steel = tones('#8f97a3', M.metal); wall.box(m - 15, y, 1, m + 15, y + 2, 3, wood);
    for (const [a, l, kind] of [[-12, 14, 0], [-4, 12, 1], [4, 15, 2], [11, 11, 0]]) { wall.box(m + a, y - l, 2, m + a + 1, y, 3, kind === 2 ? steel(1) : wood); if (kind === 0) wall.box(m + a - 2, y - l - 1, 1, m + a + 3, y - l + 3, 5, steel(.95)); if (kind === 1) { wall.box(m + a - 2, y - l, 2, m + a - 1, y - 4, 3, steel(1)); wall.box(m + a + 2, y - l, 2, m + a + 3, y - 4, 3, steel(1)) } if (kind === 2) { wall.box(m + a - 2, y - l, 2, m + a + 3, y - l + 1, 3, steel(1)); wall.box(m + a - 2, y - l, 2, m + a - 1, y - l + 5, 3, steel(1)); wall.box(m + a + 2, y - l, 2, m + a + 3, y - l + 5, 3, steel(1)) } }
  },
  k(wall, m, high, s) { const y = 28; wall.box(m - 16, y, 0, m + 16, y + 20, 2, grain('#7a4a30', 5)); for (const a of [-12, -5, 2, 9]) for (const Y of [4, 13]) { wall.box(m + a, y + Y + 3, 2, m + a + 2, y + Y + 4, 4, BRASS(1)); if (hash(a, Y, m, 4) > .3) { wall.box(m + a, y + Y, 2, m + a + 2, y + Y + 3, 3, BRASS(1.1)); wall.box(m + a, y + Y - 2, 2, m + a + 1, y + Y, 3, BRASS(.9)); wall.box(m + a + 1, y + Y - 2, 2, m + a + 3, y + Y - 1, 3, tones('#b8352c', M.cloth)(1)) } } },
  a(wall, m, high, s) { const y = high ? 60 : 44, bone = tones('#e6dcc2', M.bone); wall.box(m - 5, y - 8, 0, m + 5, y + 4, 2, (a, Y) => Math.abs(a + .5 - m) > 5 - Math.max(0, y - 4 - Y) ? undefined : grain('#5f3f26', 4)(a, Y, 0)); wall.box(m - 2, y - 4, 2, m + 2, y + 2, 5, bone(.96)); for (const e of [-1, 1]) for (let k = 0; k < 13; k++) { const a = m + e * (2 + k) - (e < 0 ? 1 : 0), Y = y + 2 + Math.round(Math.sqrt(k) * 2.6); wall.box(a, Y, 2, a + 1, Y + 2, 4, bone(1)); if (k % 4 === 3) wall.box(a, Y, 2, a + 1, Y + 7, 3, bone(1.04)) } },
  m(wall, m, high, s) { const y = high ? 58 : 32; wall.box(m - 14, y, 0, m + 14, y + 22, 2, grain('#8a6240', 6)); for (const [a, b, w, h, c] of [[-12, 9, 9, 11, '#f0e4c4'], [-1, 12, 6, 8, '#e6d4a8'], [6, 8, 6, 12, '#f5ecd6'], [-11, 2, 7, 6, '#ead9b0'], [-2, 2, 7, 8, '#f3e8cc'], [6, 2, 5, 5, '#d9c290']]) { wall.box(m + a, y + b, 2, m + a + w, y + b + h, 3, ink(c, M.cloth)); for (let r = 2; r < h - 1; r += 2) wall.box(m + a + 1, y + b + r, 2, m + a + w - 1 - (r % 3), y + b + r + 1, 3, ink(c === '#e6d4a8' ? '#a8503a' : '#8a7860', M.cloth)); wall.box(m + a + (w >> 1), y + b + h - 1, 3, m + a + (w >> 1) + 1, y + b + h, 4, ink('#c0392b', M.metal)) } },
  g(wall, m, high, s) { const y = Math.min(s.h - 12, high ? 62 : 52), ham = tones('#a8543a', M.leather), rope = tones('#c9b48a', M.cloth); wall.box(m - 15, y, 1, m + 15, y + 2, 4, IRON(1)); for (const [a, l] of [[-10, 0], [7, 2]]) { wall.box(m + a, y - 4 - l, 2, m + a + 1, y, 3, rope(1)); for (let q = 0; q < 12; q++) { const w = q < 3 ? 1 : q < 9 ? 3 : 2; wall.box(m + a - w, y - 5 - l - q, 1, m + a + 1 + w, y - 4 - l - q, 1 + w + 1, ham(q < 3 ? 1.3 : .9 + .14 * hash(q >> 1, a, 0, 3))) } } wall.box(m - 2, y - 16, 2, m, y, 3, rope(1)); for (let q = 0; q < 5; q++) wall.box(m - 3, y - 5 - q * 3, 2, m + 1, y - 3 - q * 3, 5, tones('#f0e8d4', M.bone)(q % 2 ? 1 : .92)) },
  x(wall, m, high, s) { const web = ink('#d9d9d2', M.cloth), y = s.h - 12; for (let k = 0; k < 20; k++) { wall.box(m - 14 + k, y - k, 1, m - 13 + k, y - k + 1, 2, web); if (k < 14) { wall.box(m - 14 + Math.round(k * 1.5), y - (k >> 2), 1, m - 13 + Math.round(k * 1.5), y - (k >> 2) + 1, 2, web); wall.box(m - 14 + (k >> 2), y - Math.round(k * 1.5), 1, m - 13 + (k >> 2), y - Math.round(k * 1.5) + 1, 2, web) } } for (const r of [7, 13]) for (let a = 0; a <= r; a++) { const b = Math.round(Math.sqrt(r * r - a * a)); wall.box(m - 14 + a, y - b, 1, m - 13 + a, y - b + 1, 2, web) } },
  r(wall, m, high, s) { const y = high ? 62 : 52; wall.box(m - 15, y, 1, m + 15, y + 2, 4, grain('#6b482d', 4)); ['#b84a62', '#3f6fa8', '#d8b04a', '#4f8a62'].forEach((c, k) => { const t = tones(c, M.cloth), a = m - 14 + k * 7, l = 20 + Math.floor(9 * hash(m, k, 0, 5)); wall.box(a, y - l, 1, a + 7, y + 3, 4, (b, Y, d) => d === 3 && (b - a) % 3 === 1 ? undefined : t(Y - (y - l) < 2 ? 1.2 : (b - a) % 3 === 1 ? .82 : 1)) }) },
  u() {},
};
function fire(wall, m, y, d, h) { for (let a = -2; a < 2; a++) for (let b = -2; b < 2; b++) { const top = Math.round(h * (.5 + .5 * hash(a, b, 1, 3)) * (Math.abs(a + .5) + Math.abs(b + .5) > 2 ? .5 : 1)); wall.box(m + a, y, d + b, m + a + 1, y + top, d + b + 1, (A, Y) => FLAME[Math.min(2, Math.floor((Y - y) / h * 3))]) } }
function painting(wall, m, y, half, h, seed) {
  const sky = pick(['#9cc4d8', '#e0b878', '#7f94c4'], hash(seed, 1)), land = pick(['#5f8a48', '#a8804a', '#4f6a58'], hash(seed, 2)), hill = pick(['#7a8ab0', '#8a6a5a', '#6f8f7a'], hash(seed, 3));
  wall.box(m - half - 2, y - 2, 0, m + half + 2, y + h + 2, 3, (a, Y) => { const e = Math.min(a - m + half + 2, m + half + 1 - a, Y - y + 2, y + h + 1 - Y); return e < 2 ? GOLD(e === 0 ? 1 : .8) : undefined });
  wall.box(m - half, y, 0, m + half, y + h, 1, (a, Y) => { const u = (a - m + half) / (2 * half), v = (Y - y) / h, line = .42 + .16 * Math.sin(u * 7 + seed), low = .26 + .08 * Math.sin(u * 4 + seed * 2); return ink(v < low ? land : v < line ? hill : (u - .7) ** 2 + (v - .8) ** 2 < .012 ? '#fff0c0' : sky, M.paint) });
}
function map(wall, m, y) {
  const sea = tones('#8fb4c0', M.cloth), land = tones('#d8c08a', M.cloth), wood = tones('#a88a52', M.cloth); wall.box(m - 28, y + 32, 0, m + 28, y + 34, 4, BRASS(1)); wall.box(m - 28, y - 2, 0, m + 28, y, 4, BRASS(1));
  wall.box(m - 26, y, 1, m + 26, y + 32, 2, (a, Y) => { const n = noise(a, Y, 0, 11, 41) + .28 - Math.hypot((a - m) / 30, (Y - y - 16) / 20) * .5, e = Math.min(a - m + 26, m + 25 - a, Y - y, y + 31 - Y); if (e < 2) return land(.8); if (n < .46) return sea(1); return n < .49 ? wood(.7) : noise(a, Y, 4, 5, 42) > .62 ? tones('#7f9a5a', M.cloth)(1) : land(1) });
  for (const [a, b] of [[-14, 10], [2, 16], [12, 9], [-4, 22]]) wall.box(m + a, y + b, 2, m + a + 2, y + b + 2, 3, ink('#b8302c', M.paint));
}

// ---- passaggi ---------------------------------------------------------------------------------------------------------------

const door = (c, seed = 1) => { const t = tones(c, M.wood); return (a, y) => t((a + 640) % 5 === 4 ? .6 : .9 + .2 * hash(Math.floor((a + 640) / 5), 0, 0, seed)) };
const arch = (half, straight) => c => straight + Math.round(half * .8 * Math.sqrt(Math.max(0, 1 - (c / half) ** 2)));

// Nei muri alti: un portale ad arco, con la porta chiusa o la scala dentro una nicchia.
function tallPassage(wall, p, s, lights) {
  const m = p.at, stone = tones(s.frame, s.beams && !['mattoni'].includes(s.wall[0]) ? M.wood : M.stone), half = 12, top = arch(half, 30), outer = arch(half + 4, 32), leaf = door(s.door, p.at);
  if (p.kind === 'tap') return tapestry(wall, m);
  if (p.kind === 'occhio') return eyeDoor(wall, m, s, lights);
  const inside = tones(s.low, M.stone);
  for (let a = m - half - 4; a < m + half + 4; a++) { const c = Math.abs(a + .5 - m); wall.box(a, 0, -4, a + 1, outer(c) + 1, 4, (A, y) => c < half && y < top(c) ? 0 : (y > outer(c) - 1 || (y + (c > half ? 0 : A)) % 9 === 0) ? stone(.86) : stone(1.04)) }
  if (p.kind === 'door') {
    for (let a = m - half; a < m + half; a++) { const c = Math.abs(a + .5 - m); wall.box(a, 0, -THICK, a + 1, top(c), -4, 0); wall.box(a, 0, -8, a + 1, top(c), -5, leaf); for (const y of [8, 24]) wall.box(a, y, -5, a + 1, y + 2, -4, IRON(1)) }
    wall.box(m + half - 5, 16, -5, m + half - 2, 19, -2, BRASS(1.1)); if (p.locked) plate(wall, m, 27, p.title);
  } else {
    // La nicchia: gradini che salgono verso la luce o scendono nel buio.
    const up = p.kind === 'up', depth = THICK + 24;
    wall.box(m - half - 4, -SLAB, -depth - 4, m + half + 4, 48, -THICK, inside(.7)); for (let a = m - half; a < m + half; a++) wall.box(a, 0, -depth, a + 1, up ? 46 : top(Math.abs(a + .5 - m)), 0, 0);
    if (!up) wall.box(m - half, -SLAB + 1, -depth, m + half, 0, -THICK, 0);
    for (let k = 0; k < 6; k++) { const d1 = up ? -4 - k * 5 : -THICK - k * 4, d0 = d1 - (up ? 5 : 4), y = up ? (k + 1) * 5 : -(k + 1) * 2; wall.box(m - half, up ? 0 : -SLAB, Math.max(d0, -depth), m + half, y, d1, (a, Y, d) => stone((Y === y - 1 ? 1.08 : .8) * (d === d1 - 1 ? 1.06 : 1))) }
    const [x, Y, z] = wall.at(m, up ? 34 : 14, -THICK - 8); lights.push(at(x, Y, z, 3, up ? '#ffd59a' : '#6f8cff', up ? 1.2 : .8));
  }
}
function plate(wall, m, y, title) { const n = +(title.match(/\d+/)?.[0] ?? 0); wall.box(m - 4, y, -5, m + 4, y + 6, -3, BRASS(1.06)); for (let k = 0; k < n; k++) { const a = m - 3 + (k % 3) * 2 + (k % 3), Y = y + (n > 3 ? (k < 3 ? 4 : 1) : 2); wall.box(a, Y, -3, a + 1, Y + 1, -2, IRON(.7)) } }
function tapestry(wall, m) {
  const y0 = 6, h = 46, C = { g: '#4f7a45', d: '#35583a', s: '#d8c48a', b: '#7a4a2a', r: '#a8323a', y: '#d9a53e', w: '#efe4c8' };
  wall.box(m - 17, y0 + h, 0, m + 17, y0 + h + 2, 4, BRASS(1)); wall.box(m - 14, y0, 1, m + 14, y0 + h, 3, (a, y) => { const u = a - m + 14, v = y - y0, e = Math.min(u, 27 - u, v, h - 1 - v), t = c => ink(C[c], M.cloth); if (e < 1) return t('y'); if (e < 3) return t((u + v) % 4 < 2 ? 'r' : 'y'); return v < 12 ? t(noise(u, v, 0, 4, 3) > .55 ? 'd' : 'g') : v < 26 && noise(u, 0, 0, 5, 9) > .5 ? t('d') : t('s') });
  // Il cervo e il cavaliere della caccia reale.
  const beast = ['.b.b......', 'bbb.......', '.bb.......', '.bbbbbbb..', '..bbbbbbb.', '..bbbbbb..', '..b.b..b..', '..b.b..b..'], knight = ['...ww....', '..rrr....', '..rrryyyy', '.bbbbbb..', 'bbbbbbbb.', '.b.b..b..', '.b.b..b..'], inks = Object.fromEntries(Object.entries(C).map(([k, c]) => [k, ink(c, M.cloth)]));
  wall.picture(m + 4, y0 + 27, 3, beast, inks); wall.picture(m - 3, y0 + 10, 3, knight, inks);
}
function eyeDoor(wall, m, s, lights) {
  const stone = tones('#26262d', M.stone); wall.box(m - 30, 0, 0, m + 30, 50, 3, (a, y) => { const c = Math.abs(a + .5 - m); return c > 26 || y > 46 ? stone(1.3) : c < .6 ? ink('#0d0d11', M.stone) : stone((y % 12 === 11 ? .7 : .94) + .1 * hash(a >> 3, y / 12 | 0, 0, 5)) });
  for (let a = -15; a < 15; a++) for (let b = -8; b < 8; b++) { const lid = 8 * (1 - ((a + .5) / 15) ** 2), v = Math.abs(b + .5), r = Math.hypot(a + .5, b + .5); if (v > lid) continue; wall.box(m + a, 28 + b, 3, m + a + 1, 29 + b, 5, v > lid - 1.4 ? stone(1.6) : r < 2.2 ? ink('#120606', M.gem) : r < 5.5 ? ink('#e0301f', M.gem, .5) : ink('#c9c2b4', M.bone)) }
  const [x, y, z] = wall.at(m, 28, 14); lights.push(at(x, y, z, 4, '#ff4a36', 1.3));
}

// Nei muri segati, a sud e a est: due stipiti bassi, la soglia e quello che c'è fuori. `o` va verso l'esterno.
function lowPassage(grid, p, s, box, lights) {
  const m = p.at, south = p.face === 's', base = (south ? box[3] : box[2]) * T + INSET, stone = tones(s.frame, s.beams ? M.wood : M.stone), step = tones(s.low, M.stone);
  const put = (a0, y0, o0, a1, y1, o1, fill) => grid.box(south ? [a0, y0, base + o0] : [base + o0, y0, a0], south ? [a1, y1, base + o1] : [base + o1, y1, a1], typeof fill === 'function' ? (x, y, z, old) => south ? fill(x, y, z - base, old) : fill(z, y, x - base, old) : fill);
  const half = 13; put(m - half - 5, 0, -1, m + half + 5, 40, THICK + 1, 0);
  for (const e of [-1, 1]) { const a = e < 0 ? m - half - 5 : m + half; put(a, 0, -1, a + 5, 21, THICK + 1, (A, y) => y === 20 ? CUT : y < 3 || y > 16 ? stone(1.08) : stone(.94)) }
  const paving = (a, y, o) => y < -1 ? step(.82) : step((o + 40) % 8 === 0 || (a + (Math.floor((o + 40) / 8) % 2) * 5 + 640) % 11 === 0 ? .8 : 1.1 + .16 * hash(Math.floor((a + (Math.floor((o + 40) / 8) % 2) * 5 + 640) / 11), Math.floor((o + 40) / 8), 0, 3));
  if (p.kind === 'exit' || p.kind === 'door') {
    put(m - half - 5, -SLAB, THICK, m + half + 5, 0, THICK + 14, paving); // il pianerottolo
    if (p.kind === 'exit') for (let k = 0; k < 2; k++) put(m - half - 3 + k * 2, -SLAB, THICK + 14 + k * 5, m + half + 3 - k * 2, -5 - k * 5, THICK + 19 + k * 5, paving);
    // La porta è aperta verso fuori, segata alla stessa altezza degli stipiti.
    const leaf = door(s.door, 3); for (const e of p.kind === 'exit' ? [-1, 1] : [-1]) { const a = e < 0 ? m - half - 3 : m + half; put(a, 0, THICK + 1, a + 3, 18, THICK + 13, (A, y, o) => y === 17 ? CUT : y === 4 || y === 5 || y === 12 || y === 13 ? IRON(1) : leaf(o * 1, y)) }
    const P = [m, 14, 0], w = south ? [P[0], P[1], base + THICK] : [base + THICK, P[1], P[0]]; lights.push(at(...w, 3.4, p.kind === 'exit' ? '#fff0cf' : '#ffd59a', p.kind === 'exit' ? .45 : .4));
  } else {
    const up = p.kind === 'up'; put(m - half - 5, -SLAB, THICK, m + half + 5, up ? 0 : -SLAB + 1, THICK + 26, step(.7));
    for (let k = 0; k < 5; k++) { const o0 = up ? 4 + k * 7 : THICK + k * 5, o1 = o0 + (up ? 7 : 5), y = up ? 3 + k * 3 : -2 - k * 2.4; put(m - half, up ? 0 : -SLAB, o0, m + half, y, o1, (a, Y, o) => stone(Y >= Math.round(y) - 1 ? (o === (up ? o0 : Math.round(o1) - 1) ? 1.2 : 1.04) : .74)) }
    for (const e of [-1, 1]) { const a = e < 0 ? m - half - 5 : m + half; for (let o = THICK + 1; o < THICK + 26; o++) { const y = up ? 8 + Math.floor((o - 4) / 7) * 3 : 6; put(a, -SLAB, o, a + 5, y, o + 1, (A, Y) => Y === y - 1 ? CUT : step((Y + 40) % 6 === 0 ? .74 : .96)) } }
    const Y = up ? 26 : 4, O = THICK + 14, w = south ? [m, Y, base + O] : [base + O, Y, m]; lights.push(at(...w, 3, up ? '#ffd59a' : '#7f98ff', up ? .6 : .5));
  }
}

// ---- la stanza ----------------------------------------------------------------------------------------------------------------

export function room(zone) {
  const spec = ROOMS[roomOf(zone.key)]; if (!spec) throw new Error(`stanza senza stile: ${zone.key}`);
  const s = STYLES[spec.style], p = plan(zone), [bx0, by0, bx1, by1] = p.box, X0 = bx0 * T, Z0 = by0 * T, X1 = bx1 * T, Z1 = by1 * T, H = s.h, out = INSET + THICK, lights = [];
  const floor = new Grid([X0 - out, -SLAB, Z0 - out], [X1 + out, 0, Z1 + out]), north = new Grid([X0 - out, -SLAB, Z0 - out - 30], [X1 + out, H, Z0 + 12]), west = new Grid([X0 - out - 30, -SLAB, Z0 - INSET], [X0 + 12, H, Z1 + out]), low = new Grid([X0 - INSET, -SLAB, Z0 - INSET], [X1 + out + REACH, 40, Z1 + out + REACH]);
  paintFloor(floor, p, s, spec, zone);
  // I muri alti. Quello a nord tiene l'angolo; tutti e due finiscono con la faccia segata.
  const N = new Wall(north, 'n', Z0 - INSET), W = new Wall(west, 'w', X0 - INSET);
  raise(N, X0 - out, X1 + out, s, H); raise(W, Z0 - INSET, Z1 + out, s, H); W.box(Z0 - INSET, 0, -THICK, Z0 - INSET + 4, H, 4, (a, y, d, old) => d >= 0 ? 0 : old);
  // Quello che sporge da un muro si ferma prima dell'altro.
  N.box(X0 - out, 0, 0, X0 - INSET, H, 4, 0); N.box(X1 + INSET, 0, 0, X1 + out, H, 4, 0); W.box(Z1 + INSET, 0, 0, Z1 + out, H, 4, 0);
  for (const [wall, line, first, count] of [[N, spec.n, bx0, bx1 - bx0], [W, spec.w, by0, by1 - by0]]) for (let k = 0; k < count; k++) {
    const t = first + k, ch = line[k] ?? '.', cell = wall === N ? p.code(t, by0) : p.code(bx0, t), under = p.doors.some(q => q.face === wall.side && Math.floor(q.at / T) === t);
    if (under || !HANGINGS[ch]) continue; HANGINGS[ch](wall, t * T + 16, TALL.includes(cell) && cell !== '', s, lights);
  }
  for (const q of p.doors) if (q.face === 'n' || q.face === 'w') tallPassage(q.face === 'n' ? N : W, q, s, lights);
  for (let x = bx0; x < bx1; x++) {
    const code = p.code(x, by0), make = builtIn(roomOf(zone.key), code); if (!make || p.code(x - 1, by0) === code) continue;
    let wide = 1; while (p.code(x + wide, by0) === code) wide++;
    make().grid.each((u, y, v) => { const X = u + x * T + wide * 16, Z = v + Z0 + 16; if (Z >= Z0 - INSET) north.set(X, y, Z, 0) });
  }
  cap(N, X0 - out, X1 + out, H); cap(W, Z0 - INSET, Z1 + out, H); N.box(X1 + out - 1, 0, -THICK, X1 + out, H, 0, CUT); W.box(Z1 + out - 1, 0, -THICK, Z1 + out, H, 0, CUT);
  // I muri bassi: a sud, a est e quelli che dividono.
  const rock = tones(s.low, M.stone), stone = bricks(s.low, 27, 16, 6, .78, .18), rim = (x, y, z) => y === LOW - 1 ? CUT : stone(x + z, y);
  low.box([X0 - INSET, 0, Z1 + INSET], [X1 + out, LOW, Z1 + out], rim); low.box([X1 + INSET, 0, Z0 - INSET], [X1 + out, LOW, Z1 + out], rim);
  for (let z = Z0 - INSET; z < Z1 + INSET; z++) for (let x = X0 - INSET; x < X1 + INSET; x++) {
    const tx = Math.max(bx0, Math.min(bx1 - 1, Math.floor(x / T))), ty = Math.max(by0, Math.min(by1 - 1, Math.floor(z / T))); if (p.floor(tx, ty)) continue;
    let free = false; for (const [a, b] of [[-INSET, 0], [INSET, 0], [0, -INSET], [0, INSET], [-INSET, -INSET], [INSET, INSET], [-INSET, INSET], [INSET, -INSET]]) { const u = Math.floor((x + a) / T), v = Math.floor((z + b) / T); if (u >= bx0 && v >= by0 && u < bx1 && v < by1 && p.floor(u, v)) free = true }
    if (free) continue;
    // Dentro un blocco chiuso c'è la roccia: il taglio segna solo lo spessore del muro.
    if (zone.terrain[ty][tx] === '9') { const h = 10 + Math.round(9 * noise(x >> 2, 0, z >> 2, 4, 51)); low.box([x, 0, z], [x + 1, h, z + 1], (X, y) => rock(.6 + .4 * noise(X >> 2, y >> 1, z >> 2, 3, 52))); continue }
    low.box([x, 0, z], [x + 1, DIVIDER, z + 1], (X, y) => y === DIVIDER - 1 ? CUT : stone(X + z, y));
  }
  for (const q of p.doors) if (q.face === 's' || q.face === 'e') lowPassage(low, q, s, p.box, lights);
  return { parts: { suolo: floor, nord: north, ovest: west, basso: low }, lights, height: H * .05 };
}

function paintFloor(grid, p, s, spec, zone) {
  const [bx0, by0, bx1, by1] = p.box, tile = FLOORS[s.floor[0]](s.floor[1]), side = tones(s.low, M.stone), base = side(.72), rug = carpet(s.carpet ?? 'rustico'), edge = s.border && tones(s.border, M.stone), mats = p.doors.filter(q => q.kind !== 'occhio' && q.kind !== 'tap'), mat = tones('#c49a56', M.cloth), matEdge = tones('#6b3f2a', M.cloth);
  grid.box(grid.min, grid.max, (x, y, z) => { if (y < -1) return y > -5 ? side((x + z + 640) % 16 === 0 ? .7 : .92) : base; return tile(x, z) });
  const X0 = bx0 * T, Z0 = by0 * T, X1 = bx1 * T, Z1 = by1 * T;
  if (edge) grid.box([X0, -1, Z0], [X1, 0, Z1], (x, y, z) => { const e = Math.min(x - X0, X1 - 1 - x, z - Z0, Z1 - 1 - z); return e >= 5 && e < 8 ? edge(1) : undefined });
  // I tappeti della pianta: macchie di caselle vicine, ognuna con il suo centro.
  const seen = new Set(), inside = (x, z) => p.carpet(Math.floor(x / T), Math.floor(z / T));
  for (let y = by0; y < by1; y++) for (let x = bx0; x < bx1; x++) {
    if (!p.carpet(x, y) || seen.has(`${x},${y}`)) continue; const cells = [], queue = [[x, y]]; seen.add(`${x},${y}`);
    while (queue.length) { const [a, b] = queue.pop(); cells.push([a, b]); for (const [u, v] of [[a + 1, b], [a - 1, b], [a, b + 1], [a, b - 1]]) if (p.carpet(u, v) && !seen.has(`${u},${v}`)) { seen.add(`${u},${v}`); queue.push([u, v]) } }
    const cx = (Math.min(...cells.map(c => c[0])) + Math.max(...cells.map(c => c[0])) + 1) * 16, cz = (Math.min(...cells.map(c => c[1])) + Math.max(...cells.map(c => c[1])) + 1) * 16;
    if (s.carpet === 'pelle') { hide(grid, cx, cz); continue }
    for (const [a, b] of cells) grid.box([a * T, -1, b * T], [a * T + T, 0, b * T + T], (X, Y, Z) => { let d = 0; while (d < 9 && [[-1, 0], [1, 0], [0, -1], [0, 1], [-1, -1], [1, 1], [-1, 1], [1, -1]].every(([u, v]) => inside(X + u * (d + 1), Z + v * (d + 1)))) d++; return rug(d, X - cx, Z - cz) ?? undefined });
  }
  for (const [x, y, w, h, name] of spec.rug ?? []) { const c = carpet(name), x0 = Math.round(x * T), z0 = Math.round(y * T), x1 = Math.round((x + w) * T), z1 = Math.round((y + h) * T); grid.box([x0, -1, z0], [x1, 0, z1], (X, Y, Z) => c(Math.min(X - x0, x1 - 1 - X, Z - z0, z1 - 1 - Z) + 2, X - (x0 + x1) / 2, Z - (z0 + z1) / 2) ?? undefined) }
  if (spec.style === 'fucina') grid.box([X0, -1, Z0], [X1, 0, Z1], (x, y, z, old) => { const d = Math.hypot(x - 8.6 * T, z - 2.6 * T) / 130, n = noise(x >> 1, 0, z >> 1, 9, 33) * .7 + .3 * hash(x >> 1, z >> 1, 0, 34); if (d < .62 && hash(x >> 1, z >> 1, 1, 35) > .985 + d * .02) return ink('#d9541c', M.fire, .12); return n > .16 + d * .62 ? shade(old, n > .34 + d * .62 ? .42 : .64) : old });
  // Lo zerbino: lo stesso davanti a ogni passaggio, così si impara a riconoscerlo.
  for (const q of mats) { const ns = q.face === 'n' || q.face === 's', c = q.at, z = q.face === 's' ? Z1 - 15 : q.face === 'n' ? Z0 + 3 : 0, x = q.face === 'e' ? X1 - 15 : q.face === 'w' ? X0 + 3 : 0, a = ns ? [c - 11, z] : [x, c - 11], b = ns ? [c + 11, z + 12] : [x + 12, c + 11]; grid.box([a[0], -1, a[1]], [b[0], 0, b[1]], (X, Y, Z) => { const e = Math.min(X - a[0], b[0] - 1 - X, Z - a[1], b[1] - 1 - Z); return e === 1 ? matEdge(1) : mat((ns ? X : Z) % 2 ? .92 : 1.04) }) }
  void zone;
}
// La pelle d'orso della capanna: una sagoma, non un rettangolo.
function hide(grid, cx, cz) {
  const fur = tones('#3f2d23', M.hair), pale = tones('#5a4334', M.hair), claw = ink('#e6dcc2', M.bone); for (let x = -40; x < 40; x++) for (let z = -34; z < 36; z++) { const body = (x / 21) ** 2 + (z / 27) ** 2 < 1 + .12 * Math.sin(x * .9 + z * .7), leg = [[-28, -17], [28, -17], [-27, 19], [27, 19]].some(([a, b]) => ((x - a) / 11) ** 2 + ((z - b) / 6) ** 2 < 1), head = ((x) / 9) ** 2 + ((z + 28) / 7) ** 2 < 1; const ear = Math.abs(Math.abs(x) - 7) < 2.5 && Math.abs(z + 33) < 2, tip = leg && Math.abs(x) > 36 && (z & 1); if (body || leg || head || ear) grid.set(cx + x, -1, cz + z, tip ? claw : head && Math.abs(Math.abs(x) - 4) < 1 && Math.abs(z + 29) < 1 ? ink('#e8c86a', M.hair) : ((x / 12) ** 2 + (z / 17) ** 2 < 1 ? pale : fur)(.86 + .24 * hash(x >> 1, z >> 2, 0, 9))) }
}

