// La griglia di voxel da 5 cm: x a est, y in alto, z a sud. Ogni voxel contiene un inchiostro (colore + materia + bagliore).
export const VOXEL = 0.05, TILE = 32;

// La materia decide come la superficie prende la luce: ruvidità, metallo e grana stanno nello shader, una riga per numero.
export const MATERIAL = {
  paint: 0, stone: 1, plaster: 2, wood: 3, tile: 4, cloth: 5, leather: 6, metal: 7, gold: 8, leaf: 9, grass: 10, skin: 11,
  hair: 12, earth: 13, bone: 14, gem: 15, fire: 16, glass: 17, water: 18, cut: 19,
};
export const CLEAR = new Set([MATERIAL.glass, MATERIAL.water]);

const inks = [null], inkIds = new Map();
export const inkOf = id => inks[id];

const clamp = v => Math.max(0, Math.min(255, Math.round(v)));
export const rgb = hex => [1, 3, 5].map(i => parseInt(hex.slice(i, i + 2), 16));
export const hex = c => '#' + c.map(v => clamp(v).toString(16).padStart(2, '0')).join('');

export function ink(color, material = 0, glow = 0, dye = 0) {
  const c = (typeof color === 'string' ? hex(rgb(color)) : hex(color)), key = `${c}|${material}|${glow}|${dye}`;
  let id = inkIds.get(key);
  if (!id) { id = inks.length; if (id > 65535) throw new Error('troppi inchiostri'); inks.push({ hex: c, rgb: rgb(c), material, glow, dye }); inkIds.set(key, id) }
  return id;
}

export const mix = (a, b, t) => hex(rgb(a).map((v, i) => v + (rgb(b)[i] - v) * t));
export const light = (color, f) => hex(rgb(color).map(v => v * f));
// Lo stesso inchiostro più chiaro o più scuro; a passi, così le facce vicine si possono ancora unire.
export function shade(id, f) { const k = inks[id]; return f === 1 ? id : ink(k.rgb.map(v => v * f), k.material, k.glow, k.dye) }

// Le sfumature di un colore, a passi del 6%: poche, così le facce si uniscono, e pronte, così non si ricalcolano.
export function tones(color, material = 0, glow = 0) {
  const made = [];
  return f => { const k = Math.round(f / .06); return made[k] ??= ink(light(color, k * .06), material, glow) };
}

// Le tinte: colori che si decidono nel gioco. Il voxel porta solo la sfumatura (128 = colore pieno) e il numero della tinta, che
// lo shader (dye_skin, dye_hair…) sostituisce: un modello solo per tutte le pelli, le stoffe e le rarità.
export const DYE = { skin: 1, hair: 2, eyes: 3, tunic: 4, trousers: 5, cape: 6, rarity: 7 };
export function dyed(dye, material = 0, glow = 0, hue = [1, 1, 1]) {
  const made = [];
  return f => { const k = Math.round(f / .06); return made[k] ??= ink(hue.map(v => 128 * k * .06 * v), material, glow, dye) };
}

// Numeri fissi per ogni posto: lo stesso modello viene sempre uguale.
export function hash(x, y = 0, z = 0, seed = 0) {
  let h = Math.imul(x | 0, 374761393) ^ Math.imul(y | 0, 668265263) ^ Math.imul(z | 0, 1274126177) ^ Math.imul(seed | 0, 1597334677);
  h = Math.imul(h ^ h >>> 13, 1274126177); h ^= h >>> 16; h = Math.imul(h, 2246822519); return ((h ^ h >>> 13) >>> 0) / 4294967296;
}
const ease = t => t * t * (3 - 2 * t), lerp = (a, b, t) => a + (b - a) * t;
export function noise(x, y, z, scale = 8, seed = 0) {
  x /= scale; y /= scale; z /= scale;
  const X = Math.floor(x), Y = Math.floor(y), Z = Math.floor(z), u = ease(x - X), v = ease(y - Y), w = ease(z - Z), h = (a, b, c) => hash(X + a, Y + b, Z + c, seed);
  return lerp(lerp(lerp(h(0, 0, 0), h(1, 0, 0), u), lerp(h(0, 1, 0), h(1, 1, 0), u), v), lerp(lerp(h(0, 0, 1), h(1, 0, 1), u), lerp(h(0, 1, 1), h(1, 1, 1), u), v), w);
}
export const pick = (list, r) => list[Math.min(list.length - 1, Math.floor(r * list.length))];

export class Grid {
  constructor(min, max) {
    this.min = min.map(Math.floor); this.max = max.map(Math.ceil);
    this.size = this.max.map((v, i) => v - this.min[i]);
    this.data = new Uint16Array(this.size[0] * this.size[1] * this.size[2]);
  }
  index(x, y, z) {
    x -= this.min[0]; y -= this.min[1]; z -= this.min[2];
    return x < 0 || y < 0 || z < 0 || x >= this.size[0] || y >= this.size[1] || z >= this.size[2] ? -1 : x + this.size[0] * (z + this.size[2] * y);
  }
  get(x, y, z) { const i = this.index(x, y, z); return i < 0 ? 0 : this.data[i] }
  set(x, y, z, v) { const i = this.index(x, y, z); if (i >= 0) this.data[i] = v }
  // `fill` è un inchiostro o una funzione (x, y, z, com'era) → inchiostro; se non torna niente, il voxel resta com'è.
  put(x, y, z, fill) {
    const i = this.index(x, y, z); if (i < 0) return;
    const v = typeof fill === 'function' ? fill(x, y, z, this.data[i]) : fill;
    if (v !== undefined) this.data[i] = v;
  }
  box(a, b, fill) {
    const lo = a.map((v, i) => Math.max(Math.round(v), this.min[i])), hi = b.map((v, i) => Math.min(Math.round(v), this.max[i]));
    for (let y = lo[1]; y < hi[1]; y++) for (let z = lo[2]; z < hi[2]; z++) for (let x = lo[0]; x < hi[0]; x++) this.put(x, y, z, fill);
    return this;
  }
  ellipsoid(c, r, fill) {
    for (let y = Math.floor(c[1] - r[1]); y <= c[1] + r[1]; y++) for (let z = Math.floor(c[2] - r[2]); z <= c[2] + r[2]; z++) for (let x = Math.floor(c[0] - r[0]); x <= c[0] + r[0]; x++)
      if (((x + .5 - c[0]) / r[0]) ** 2 + ((y + .5 - c[1]) / r[1]) ** 2 + ((z + .5 - c[2]) / r[2]) ** 2 <= 1) this.put(x, y, z, fill);
    return this;
  }
  // Cilindro in piedi: centro (cx, cz), raggio che può cambiare con l'altezza (`radius` numero o funzione di y).
  cylinder(cx, cz, y0, y1, radius, fill) {
    for (let y = Math.round(y0); y < Math.round(y1); y++) {
      const r = typeof radius === 'function' ? radius(y) : radius;
      for (let z = Math.floor(cz - r); z <= cz + r; z++) for (let x = Math.floor(cx - r); x <= cx + r; x++) if ((x + .5 - cx) ** 2 + (z + .5 - cz) ** 2 <= r * r) this.put(x, y, z, fill);
    }
    return this;
  }
  line(a, b, thick, fill) {
    const n = Math.ceil(Math.max(...a.map((v, i) => Math.abs(b[i] - v)))) || 1;
    for (let k = 0; k <= n; k++) { const p = a.map((v, i) => v + (b[i] - v) * k / n - thick / 2); this.box(p, p.map(v => Math.round(v) + thick), fill) }
    return this;
  }
  each(fn) {
    let i = 0; const [ax, ay, az] = this.min, [bx, by, bz] = this.max;
    for (let y = ay; y < by; y++) for (let z = az; z < bz; z++) for (let x = ax; x < bx; x++, i++) { const v = this.data[i]; if (v) fn(x, y, z, v) }
    return this;
  }
  // Cambia i voxel pieni tutti insieme, guardando com'erano prima.
  recolor(fn) {
    const before = this.copy();
    this.each((x, y, z, v) => { const w = fn(x, y, z, v, before); if (w !== undefined) this.set(x, y, z, w) });
    return this;
  }
  copy() { const g = new Grid(this.min, this.max); g.data.set(this.data); return g }
  stamp(other, dx = 0, dy = 0, dz = 0, { under = false, flipX = false } = {}) {
    other.each((x, y, z, v) => { const X = flipX ? -1 - x : x; if (under && this.get(X + dx, y + dy, z + dz)) return; this.set(X + dx, y + dy, z + dz, v) });
    return this;
  }
  // Quarti di giro intorno all'origine, in senso orario visti dall'alto (est → sud).
  turned(quarters) {
    let g = this;
    for (let k = ((quarters % 4) + 4) % 4; k > 0; k--) {
      const n = new Grid([-g.max[2], g.min[1], g.min[0]], [-g.min[2], g.max[1], g.max[0]]);
      g.each((x, y, z, v) => n.set(-1 - z, y, x, v)); g = n;
    }
    return g;
  }
  // La griglia più piccola che contiene tutto.
  trimmed() {
    const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
    this.each((x, y, z) => { [x, y, z].forEach((v, i) => { if (v < lo[i]) lo[i] = v; if (v + 1 > hi[i]) hi[i] = v + 1 }) });
    if (lo[0] === Infinity) return new Grid([0, 0, 0], [1, 1, 1]);
    const g = new Grid(lo, hi); this.each((x, y, z, v) => g.set(x, y, z, v)); return g;
  }
  // Smussa: toglie i voxel che hanno almeno `sides` facce libere su assi diversi e che `keep` non protegge.
  chamfer(keep = () => false, axes = 2) {
    const b = this.copy();
    b.each((x, y, z, v) => {
      if (keep(x, y, z, v)) return;
      const free = (b.get(x - 1, y, z) && b.get(x + 1, y, z) ? 0 : 1) + (b.get(x, y - 1, z) && b.get(x, y + 1, z) ? 0 : 1) + (b.get(x, y, z - 1) && b.get(x, y, z + 1) ? 0 : 1);
      if (free > axes) this.set(x, y, z, 0);
    });
    return this;
  }
}

// Una griglia di ciuffi: ogni cella è un cubo di `scale` voxel. Il posto (0, 0, 0) è lo stesso della griglia fine.
export class Clumps extends Grid {
  constructor(min, max, scale) { super(min.map(v => v / scale), max.map(v => v / scale)); this.scale = scale }
  at(x, y, z) { const q = this.scale; return this.get(Math.floor(x / q), Math.floor(y / q), Math.floor(z / q)) }
  // Toglie dalla griglia fine quello che resta sepolto nei ciuffi: non si vedrebbe mai.
  bury(fine) { fine.each((x, y, z) => { if (this.at(x, y, z)) fine.set(x, y, z, 0) }); return this }
}
