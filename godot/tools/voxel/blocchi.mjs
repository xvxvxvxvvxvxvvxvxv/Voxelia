// Dai blocchi dell'originale ai voxel: stessa sagoma e stessi colori, con sopra quello che mancava.
// Ogni voxel appartiene a un solo pezzo (vince l'ultimo blocco disegnato): niente facce una dentro l'altra, niente sfarfallio.
import { Grid, MATERIAL as M, hash, ink, inkOf, light, mix, noise, rgb, tones } from './griglia.mjs';

const hsv = c => { const [r, g, b] = rgb(c).map(v => v / 255), v = Math.max(r, g, b), d = v - Math.min(r, g, b); return [d ? 60 * (v === r ? ((g - b) / d + 6) % 6 : v === g ? (b - r) / d + 2 : (r - g) / d + 4) : 0, v ? d / v : 0, v] };

// Che materia è, a giudicare da colore e forma. `living` è un personaggio: lì il bianco è stoffa, non ferro.
function guess(color, size, glow, living) {
  const [h, s, v] = hsv(color);
  if (glow > 1.16) return v > .5 ? M.gem : M.fire;
  if (h > 36 && h < 52 && s > .55 && v > .7) return M.gold;
  if (s < .22 && v > .42 && v < (living ? .86 : .97) && (living ? h > 190 && h < 260 && s > .03 : true)) return M.metal;
  if (h > 12 && h < 42 && s > .3 && v < .66) return living ? M.leather : M.wood;
  if (h > 80 && h < 150 && s > .35 && v < .75) return living ? M.cloth : M.leaf;
  return living ? M.cloth : M.paint;
}

// Il disegno dentro un blocco, secondo la materia.
function detail(color, material, lo, hi, seed, glow) {
  const t = tones(color, material, glow), size = hi.map((v, i) => v - lo[i]), long = size.indexOf(Math.max(...size)), others = [0, 1, 2].filter(i => i !== long);
  const big = [...size].sort((a, b) => a - b), rim = p => { const e = p.map((v, i) => Math.min(v - lo[i], hi[i] - 1 - v)).sort((a, b) => a - b); return e[1] };
  if (material === M.metal || material === M.gold) {
    if (size[long] >= 3 * big[1] && big[1] >= 3) { const wide = size[others[0]] >= size[others[1]] ? others[0] : others[1]; return (x, y, z) => { const p = [x, y, z], e = Math.min(p[wide] - lo[wide], hi[wide] - 1 - p[wide]); return t(e === 0 ? 1.14 : e >= (size[wide] - 1) / 2 - .5 ? .84 : 1) } }
    if (big[1] >= 6) return (x, y, z) => { const p = [x, y, z], e = p.map((v, i) => Math.min(v - lo[i], hi[i] - 1 - v)).sort((a, b) => a - b); return t(e[1] === 0 ? 1.1 : e[1] === 1 ? .8 : e[1] === 2 && e[2] === 2 ? 1.2 : .98) };
    return (x, y, z) => t(rim([x, y, z]) === 0 ? 1.06 : .95);
  }
  if (material === M.wood) return (x, y, z) => { const p = [x, y, z]; if (big[1] <= 3) return t(Math.floor((p[long] - lo[long]) / 3) % 2 && size[long] < 14 ? .78 : .9 + .2 * hash(p[long] >> 3, 0, 0, seed)); const k = Math.floor((p[others[0]] - lo[others[0]]) / 5), j = (p[others[0]] - lo[others[0]]) % 5 === 4; return t(j ? .68 : .88 + .24 * hash(k, p[long] >> 4, 1, seed)) };
  if (material === M.cloth) return (x, y, z) => { const n = noise(x, y * .3, z, 2.6, seed); return t((y === lo[1] && size[1] > 5 ? .84 : 1) * (n > .66 ? 1.06 : n < .34 ? .92 : 1)) };
  if (material === M.leather) return (x, y, z) => t(rim([x, y, z]) === 0 && big[1] > 4 ? .82 : .92 + .16 * noise(x, y, z, 3, seed));
  if (material === M.leaf) return (x, y, z) => t(.82 + .3 * hash(x >> 1, y >> 1, z >> 1, seed));
  if (material === M.hair) return (x, y, z) => t([.82, .94, 1.04, 1.12][Math.floor(4 * hash(x + (z >> 1), y >> 3, z >> 2, seed))]);
  if (material === M.gem) return (x, y, z) => t(((x - lo[0]) + (y - lo[1]) + (z - lo[2])) % 5 < 2 ? 1.12 : .92);
  if (material === M.skin) return () => t(1);
  return (x, y, z) => t(rim([x, y, z]) === 0 && big[1] > 5 ? .9 : 1);
}

const box = (b, k = 1) => {
  const lo = [b[0] * 32 * k, b[2] * k, b[1] * 32 * k], size = [b[3] * 32 * k, b[5] * k, b[4] * 32 * k], a = lo.map(Math.round);
  return [a, lo.map((v, i) => Math.max(a[i] + 1, Math.round(v + size[i])))];
};

function paint(grid, owner, group, b, material, seed, scale) {
  const [lo, hi] = box(b, scale), glow = (b[7] ?? 1) > 1.16 ? Math.min(.6, (b[7] - 1) * 1.6) : 0, fill = detail(b[6], material, lo, hi, seed, glow), angle = b[8] ?? 0;
  const put = (x, y, z, a, c, d) => { const i = grid.index(x, y, z); if (i < 0) return; grid.data[i] = fill(a, c, d); owner.data[i] = group };
  if (!angle) { for (let y = lo[1]; y < hi[1]; y++) for (let z = lo[2]; z < hi[2]; z++) for (let x = lo[0]; x < hi[0]; x++) put(x, y, z, x, y, z); return }
  const cx = (lo[0] + hi[0]) / 2, cz = (lo[2] + hi[2]) / 2, r = Math.hypot(hi[0] - lo[0], hi[2] - lo[2]) / 2 + 1, c = Math.cos(-angle), s = Math.sin(-angle);
  for (let z = Math.floor(cz - r); z <= cz + r; z++) for (let x = Math.floor(cx - r); x <= cx + r; x++) {
    const dx = x + .5 - cx, dz = z + .5 - cz, X = Math.floor(cx + dx * c - dz * s), Z = Math.floor(cz + dx * s + dz * c);
    if (X >= lo[0] && X < hi[0] && Z >= lo[2] && Z < hi[2]) for (let y = lo[1]; y < hi[1]; y++) put(x, y, z, X, y, Z);
  }
}

function canvas(blocks, scale) {
  const lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9]; for (const b of blocks) { const [a, c] = box(b, scale), r = b[8] ? 8 : 0; a.forEach((v, i) => { lo[i] = Math.min(lo[i], v - 3 - r); hi[i] = Math.max(hi[i], c[i] + 3 + r) }) }
  return [new Grid(lo, hi), new Grid(lo, hi)];
}

// Un oggetto o un arredo: un pezzo solo.
export function prop(model, { scale = 1, seed = 1, living = false } = {}) {
  const [grid, owner] = canvas(model.blocks, scale);
  model.blocks.forEach((b, i) => { if ((b[9] ?? 0) > 1) return; paint(grid, owner, 1, b, guess(b[6], b, b[7] ?? 1, living), seed + i, scale) });
  grid.chamfer(() => false, 2);
  const g = grid.trimmed(), base = living ? 0 : g.min[1];
  return { grid: g, height: (g.max[1] - Math.min(0, base)) * .05 };
}

// Quello che si impugna: 'wp' nella destra, 'wl' nella sinistra.
const HELD = { ar: 'wp', al: 'wl' }, ARMS = new Set(['ar', 'al', 'wp', 'wl']);
const GROUPS = ['bd', 'hd', 'al', 'ar', 'll', 'lr'];

// Un personaggio in piedi. `blocks` sono in ordine di disegno, `groupOf(i)` dice il pezzo dello scheletro.
export function humanoid(blocks, groupOf, { seed = 1, scale = 1, eyes = null } = {}) {
  const [grid, owner] = canvas(blocks, scale), names = [...new Set(blocks.map((_, i) => groupOf(i)))], id = g => names.indexOf(g) + 1;
  const of = g => blocks.filter((_, i) => groupOf(i) === g), head = of('hd').find(b => b[5] > 5 && b[3] * 32 > 5), skin = head?.[6], isEye = b => b[4] * 32 < .7 && b[5] >= 1.2 && b[5] <= 2.8 && b[3] * 32 < 2.6 && (b[6] === '#111111' || b === eyes?.[0] || b === eyes?.[1] || (b[2] > head[2] + 2 && head && Math.abs(b[1] - head[1] - head[4]) < .03 && b[3] * 32 > 1.3 && hsv(b[6])[1] > .4 && !hairOf(b)));
  const back = of('hd').find(b => b !== head && b[5] > 4 && b[4] * 32 < 2.6 && b[3] * 32 > 6 && b[1] < head[1] + .01), hairColor = back?.[6], hairOf = b => b[6] === hairColor;
  const pants = blocks[blocks.findIndex((_, i) => groupOf(i) === 'll')], lit = new Set(of('hd').filter(b => head && isEye(b)));
  const K = scale, foot = tones(pants ? mix(pants[6], '#2e2219', .62) : '#3a2a1e', M.leather);
  blocks.forEach((b, i) => {
    if (lit.has(b) || (b[9] ?? 0) > 1) return; const g = groupOf(i); let m = guess(b[6], b, b[7] ?? 1, true);
    if (b[6] === skin && (g !== 'bd' || b[3] * 32 < 6)) m = M.skin; else if (g === 'hd' && hairOf(b)) m = M.hair; else if (g === 'hd' && m === M.gold && b[3] * 32 > 9 * K && b[5] < 3) m = M.cloth; else if (ARMS.has(g) && b[5] > 14 && m === M.leather) m = M.wood; else if ((g === 'll' || g === 'lr') && b[5] < 3) m = M.leather;
    paint(grid, owner, id(g), b, m, seed + i, scale);
  });
  const at = (x, y, z, v, g) => { grid.set(x, y, z, v); owner.set(x, y, z, id(g)) }, isInk = (x, y, z, c, m) => { const k = grid.get(x, y, z); return k && inkOf(k).material === m && (!c || inkOf(k).hex === c) };

  // Scarponi con risvolto e suola al posto del semplice zoccolo.
  for (const g of ['ll', 'lr']) {
    const legs = of(g); if (!legs.length) continue; const [lo, hi] = box(legs[0], K); if (hi[1] - lo[1] < 5) continue; const top = lo[1] + Math.round(4 * K);
    for (let y = lo[1]; y < top; y++) for (let z = lo[2]; z < hi[2] + (y < lo[1] + 2 ? 2 : 0); z++) for (let x = lo[0]; x < hi[0]; x++) at(x, y, z, foot(y === lo[1] ? .7 : y === top - 1 ? 1.2 : .96), g);
  }
  // Mani, polsini, orlo.
  for (const g of ['al', 'ar']) { const arm = of(g)[0]; if (!arm) continue; const [lo, hi] = box(arm, K); grid.box([lo[0], lo[1], lo[2]], [hi[0], lo[1] + 1, hi[2]], (x, y, z, old) => owner.get(x, y, z) === id(g) && inkOf(old)?.material === M.cloth ? ink(light(arm[6], .72), M.cloth) : undefined); for (const z of [lo[2], hi[2] - 1]) { const x = g === 'al' ? lo[0] : hi[0] - 1; if (owner.get(x, hi[1] - 1, z) === id(g)) grid.set(x, hi[1] - 1, z, 0) } }
  // Il viso: occhi con la luce dentro, sopracciglia, naso, bocca, orecchie. Solo dove si vede la pelle.
  if (head) {
    const [lo, hi] = box(head, K), z = hi[2] - 1, cx = (lo[0] + hi[0]) / 2, tone = tones(skin, M.skin), s = (x, y, v) => { if (isInk(x, y, z, tone(1) && null, M.skin) && !grid.get(x, y, z + 1)) at(x, y, z, v, 'hd') };
    const brow = ink(light(hairColor ?? mix(skin, '#2a1a10', .7), .8), M.hair), eyeInk = [...lit][0]?.[6] ?? '#111111', glowing = hsv(eyeInk)[2] > .75;
    for (const b of lit) {
      const [a, c] = box(b, K); for (let x = a[0]; x < c[0]; x++) for (let y = a[1]; y < a[1] + Math.max(2, Math.round(2 * K)); y++) s(x, y, ink(glowing ? eyeInk : mix(eyeInk, '#1b1a22', .5), M.gem, glowing ? .35 : 0));
      if (!glowing) { if (!grid.get(a[0], a[1] + 1, z + 1)) at(a[0], a[1] + 1, z, ink('#e9eef2', M.gem), 'hd'); for (let x = a[0]; x < c[0]; x++) s(x, a[1] + 3, brow) } else for (let x = a[0]; x < c[0]; x++) s(x, a[1] + 2, tone(.7));
    }
    const eye = lit.size ? box([...lit][0], K)[0][1] : Math.round((lo[1] + hi[1]) / 2), nose = eye - 1;
    if (isInk(Math.floor(cx - .5), nose, z, null, M.skin) && !grid.get(Math.floor(cx - .5), nose, z + 1)) for (let x = Math.ceil(cx - 1); x < cx + 1; x++) { at(x, nose, z + 1, tone(.92), 'hd'); if (K > .9) at(x, nose - 1, z + 1, tone(.86), 'hd') }
    const mouth = ink(mix(light(skin, .74), '#7a2f2a', .3), M.skin); for (let x = Math.ceil(cx - 1); x < cx + 1 + (K > .9 ? 1 : 0); x++) s(x, Math.max(lo[1] + 1, eye - 3), mouth);
    for (const e of [-1, 1]) { const x = e < 0 ? lo[0] : hi[0] - 1, X = e < 0 ? lo[0] - 1 : hi[0]; s(e < 0 ? lo[0] + 1 : hi[0] - 2, eye - 2, ink(mix(skin, '#e0705e', .28), M.skin)); for (let y = eye - 1; y < eye + 2; y++) for (let k = -1; k < 1; k++) if (isInk(x, y, k, null, M.skin) && !grid.get(X, y, k)) at(X, y, k, tone(y === eye ? .84 : .96), 'hd') }
  }
  // Bottoni o lacci sul petto, fibbia sulla cintura.
  const chest = of('bd').find(b => b[5] > 8 * K && b[3] * 32 > 9 * K && b[2] > 5 * K);
  if (chest) { const [lo, hi] = box(chest, K), z = hi[2] - 1; const t = tones(chest[6], M.cloth); for (let y = lo[1] + 3; y < hi[1]; y++) if (isInk(0, y, z, null, M.cloth) && !grid.get(0, y, z + 1) && !grid.get(-1, y, z + 1)) { at(-1, y, z, t(.8), 'bd'); if ((y - lo[1]) % 3 === 0) at(0, y, z, ink('#d9c48a', M.bone), 'bd') } for (const y of [lo[1], lo[1] + 1]) for (const x of [-1, 0]) { const k = grid.get(x, y, z + 1) ? z + 1 : z; if (grid.get(x, y, k) && !grid.get(x, y, k + 1)) at(x, y, k, ink('#e2b14a', M.gold), 'bd') } }
  // Spigoli: via gli angoli, e per testa e busto anche i bordi verticali.
  const whole = grid.copy(); whole.each((x, y, z) => { const o = owner.get(x, y, z), side = a => { const p = [x, y, z], q = [x, y, z]; p[a]++; q[a]--; return whole.get(...p) && owner.get(...p) === o && whole.get(...q) && owner.get(...q) === o ? 0 : 1 }, f = [side(0), side(1), side(2)]; const n = names[o - 1]; if (f[0] + f[1] + f[2] === 3 || ((n === 'hd' || n === 'bd') && f[0] && f[2] && !f[1] && inkOf(whole.get(x, y, z)).material !== M.gold && thick(whole, owner, o, x, y, z))) grid.set(x, y, z, 0) });
  // Il manico scava la mano: dentro il pugno si rimette la pelle, così quando il polso gira non si vede un buco.
  const inner = {}; for (const [arm, held] of Object.entries(HELD)) { if (!names.includes(held)) continue; const hand = of(arm).reduce((a, b) => b[2] < a[2] ? b : a), [lo, hi] = box(hand, K), top = Math.min(hi[1] - 1, lo[1] + 5), fill = tones(hand[6], M.skin)(.9); inner[arm] = g => { for (let y = lo[1] + 1; y < top; y++) for (let z = lo[2] + 1; z < hi[2] - 1; z++) for (let x = lo[0] + 1; x < hi[0] - 1; x++) if (owner.get(x, y, z) === id(held)) g.set(x, y, z, fill) } }
  const parts = {}, pivots = {}, grip = (name, lo, hi) => { const hand = box(of(name === 'wp' ? 'ar' : 'al').reduce((a, b) => b[2] < a[2] ? b : a), K); return [Math.floor((lo[0] + hi[0]) / 2), hand[0][1] + Math.min(2, Math.round((hand[1][1] - hand[0][1]) / 2)), Math.floor((lo[2] + hi[2]) / 2)] };
  names.forEach((name, k) => {
    const g = new Grid(grid.min, grid.max); grid.each((x, y, z, v) => { if (owner.get(x, y, z) === k + 1) g.set(x, y, z, v) }); inner[name]?.(g); const t = g.trimmed(); if (t.data.every(v => !v)) return; const first = of(name)[0], [lo, hi] = box(first, K), mid = Math.round((lo[0] + hi[0]) / 2);
    parts[name] = t; pivots[name] = name === 'hd' ? [0, lo[1], 0] : name === 'bd' ? [0, lo[1], 0] : name === 'al' || name === 'ar' ? [mid, hi[1] - 2, 0] : name === 'wp' || name === 'wl' ? grip(name, lo, hi) : name === 'll' || name === 'lr' ? [mid, hi[1], 0] : [0, 0, 0];
  });
  return { parts, pivots, height: Math.max(...Object.values(parts).map(p => p.max[1])) * .05 };
}
// Un bordo verticale si toglie solo se il pezzo è abbastanza grosso: sui dettagli sottili resterebbe un buco.
function thick(g, owner, o, x, y, z) { let a = 0, b = 0; for (let k = -6; k <= 6; k++) { if (g.get(x + k, y, z) && owner.get(x + k, y, z) === o) a++; if (g.get(x, y, z + k) && owner.get(x, y, z + k) === o) b++ } return a >= 6 && b >= 5 }

export function character(model, seed) {
  const g = {}; for (const [name, list] of Object.entries(model.groups ?? {})) for (const i of list) g[i] = GROUPS.includes(name) ? name : 'bd';
  // Un braccio comincia con manica e mano; da quello che tocca la mano in poi è roba impugnata.
  for (const arm of ['ar', 'al']) { const list = model.groups?.[arm] ?? [], [lo, hi] = list.length > 2 ? box(model.blocks[list[1]]) : []; let held = false; list.slice(2).forEach(i => { const [a, b] = box(model.blocks[i]); held ||= [0, 1, 2].every(k => a[k] <= hi[k] && b[k] >= lo[k]); if (held) g[i] = HELD[arm] }) }
  const torso = model.blocks.find((b, i) => g[i] === 'bd'), scale = 1; void torso;
  return humanoid(model.blocks, i => g[i] ?? 'bd', { seed, scale });
}

// L'eroe: corpo, aspetto ed equipaggiamento indossato. I suoi pezzi non hanno gruppi: si riconoscono dal posto.
export function hero(pieces, extra = {}) {
  const blocks = pieces.flatMap(p => p.model.blocks.map(b => { const c = [...b]; if (p.color) c[6] = p.color; c.group = p.group; return c }));
  const groupOf = i => { const b = blocks[i]; if (b.group) return b.group; const cx = (b[0] + b[3] / 2) * 32, z = b[2]; return z < .5 && b[5] > 3 ? (cx < 0 ? 'll' : 'lr') : cx > 5.8 && z > 5 ? 'ar' : cx < -8 && z > 5 && z < 22 ? 'al' : z >= 20.5 ? 'hd' : z < 9 && b[5] < 5 ? (cx < 0 ? 'll' : 'lr') : 'bd' };
  return humanoid(blocks, groupOf, extra);
}
