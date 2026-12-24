// Dalla griglia alla mesh: solo le facce che si vedono, quelle uguali unite, occlusione ambientale nei vertici.
import { CLEAR, VOXEL, inkOf } from './griglia.mjs';

// Per ogni verso: asse della normale, segno, e i due assi della faccia scelti perché u × v guardi fuori.
const SIDES = [[0, 1, 1, 2], [0, -1, 2, 1], [1, 1, 2, 0], [1, -1, 0, 2], [2, 1, 0, 1], [2, -1, 1, 0]];
const OVERLAP = 0.0002; // le facce si sovrappongono di un quinto di millimetro: fra due facce lunghe diverse non si vede lo sfondo

class Surface {
  constructor() { this.quads = 0; this.position = []; this.normal = []; this.color = []; this.uv = []; this.size = []; this.custom = []; this.index = [] }
  done() {
    for (const k of ['position', 'normal', 'color', 'uv', 'size']) this[k] = Float32Array.from(this[k]);
    this.custom = Uint8Array.from(this.custom); this.index = Uint32Array.from(this.index); return this;
  }
}

/* Ogni vertice porta:
   color   colore (rgb, sRGB) e occlusione (a: 1 aperto, 0 in un angolo)
   uv      posto nella faccia, in voxel;  size  misure della faccia, in voxel
   custom  materia, con la tinta nei tre bit alti · bordi (2 bit per lato −u +u −v +v: 1 sporge, 2 rientra) · bagliore · peso del vento */
// `scale`: quanti voxel è larga una cella (le chiome sono fatte a ciuffi); la grana per voxel la mette comunque lo shader.
// `region` [da, a]: si disegna solo quello che sta dentro; il resto della griglia serve per le ombre e per non chiudere i lati.
export function mesh(grid, { bottom = false, sway = null, sides = null, region = null, scale = 1 } = {}) {
  const solid = new Surface(), clear = new Surface(), { min, size, data } = grid;
  const stride = [1, size[0] * size[2], size[0]]; // passo di x, y, z dentro data
  const isClear = v => CLEAR.has(inkOf(v).material), clearCache = new Uint8Array(65536);
  const seeThrough = v => { if (!v) return true; let c = clearCache[v]; if (!c) clearCache[v] = c = isClear(v) ? 2 : 1; return c === 2 };

  SIDES.forEach(([axis, sign, U, V], side) => {
    if (sides && !sides(side)) return;
    const nu = size[U], nv = size[V], depth = size[axis], du = stride[U], dv = stride[V], dn = stride[axis] * sign;
    const color = new Uint16Array(nu * nv), corner = new Uint8Array(nu * nv), edge = new Uint8Array(nu * nv);
    const lo = region ? region[0].map((v, i) => v - min[i]) : [0, 0, 0], hi = region ? region[1].map((v, i) => v - min[i]) : size;
    for (let s = lo[axis]; s < hi[axis]; s++) {
      if (!bottom && side === 3 && s === 0) continue;
      const base = s * stride[axis], out = sign > 0 ? s + 1 < depth : s > 0; let any = false;
      for (let v = 0, m = 0; v < nv; v++) for (let u = 0; u < nu; u++, m++) {
        const i = base + u * du + v * dv, here = data[i]; color[m] = 0;
        if (!here || region && (u < lo[U] || u >= hi[U] || v < lo[V] || v >= hi[V])) continue;
        const front = out ? data[i + dn] : 0;
        if (front && (!seeThrough(front) || seeThrough(here))) continue;
        any = true; color[m] = here;
        // Chi sta davanti, intorno: serve all'occlusione e ai bordi rientranti.
        const L = u > 0, R = u + 1 < nu, D = v > 0, T = v + 1 < nv, j = i + dn, full = (ok, k) => ok && out && !seeThrough(data[k]) ? 1 : 0;
        const l = full(L, j - du), r = full(R, j + du), d = full(D, j - dv), t = full(T, j + dv);
        // Uno scalino di un voxel fa poca ombra: per scurire davvero, chi copre dev'essere alto almeno due.
        const deep = (ok, k) => ok && out && (sign > 0 ? s + 2 < depth : s > 1) && !seeThrough(data[k + dn]) ? 1 : 0;
        const ao = (a, b, c, tall) => { const v = a && b ? 0 : 3 - a - b - c; return v < 2 && !tall ? 2 : v };
        const L2 = l && deep(L, j - du), R2 = r && deep(R, j + du), D2 = d && deep(D, j - dv), T2 = t && deep(T, j + dv);
        corner[m] = ao(l, d, full(L && D, j - du - dv), L2 || D2) | ao(r, d, full(R && D, j + du - dv), R2 || D2) << 2 | ao(r, t, full(R && T, j + du + dv), R2 || T2) << 4 | ao(l, t, full(L && T, j - du + dv), L2 || T2) << 6;
        const border = (inside, near, wall) => wall ? 2 : inside && near ? 0 : 1;
        edge[m] = border(L, L && data[i - du], l) | border(R, R && data[i + du], r) << 2 | border(D, D && data[i - dv], d) << 4 | border(T, T && data[i + dv], t) << 6;
      }
      if (!any) continue;
      for (let v = 0, m = 0; v < nv; v++) for (let u = 0; u < nu; u++, m++) {
        const c = color[m]; if (!c) continue;
        const a = corner[m], a0 = a & 3, a1 = a >> 2 & 3, a2 = a >> 4 & 3, a3 = a >> 6;
        const alongU = a0 === a1 && a3 === a2, alongV = a0 === a3 && a1 === a2;
        let w = 1, h = 1;
        if (alongU) while (u + w < nu && color[m + w] === c && corner[m + w] === a && edge[m + w] >> 4 === edge[m] >> 4 && !(edge[m + w - 1] >> 2 & 3)) w++;
        if (alongV) grow: while (v + h < nv) {
          const row = m + h * nu;
          if (edge[row - nu] >> 6) break;
          for (let k = 0; k < w; k++) if (color[row + k] !== c || corner[row + k] !== a || edge[row + k] >> 6 !== edge[row] >> 6) break grow;
          if ((edge[row] & 3) !== (edge[m] & 3) || (edge[row + w - 1] >> 2 & 3) !== (edge[m + w - 1] >> 2 & 3)) break;
          h++;
        }
        const last = m + (h - 1) * nu, border = edge[m] & 3 | edge[m + w - 1] & 12 | edge[m] & 48 | edge[last] & 192;
        for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) color[m + y * nu + x] = 0;
        quad(isClear(c) ? clear : solid, c, axis, sign, U, V, s, u, v, w, h, [a0, a1, a2, a3], border);
      }
    }
  });

  function quad(to, id, axis, sign, U, V, s, u, v, w, h, ao, border) {
    const k = inkOf(id), at = to.quads++ * 4, p = [0, 0, 0], corners = [[0, 0], [w, 0], [w, h], [0, h]];
    for (let c = 0; c < 4; c++) {
      const [x, y] = corners[c];
      p[axis] = (min[axis] + s + (sign > 0 ? 1 : 0)) * scale * VOXEL;
      p[U] = (min[U] + u + x) * scale * VOXEL + (x ? OVERLAP : -OVERLAP); p[V] = (min[V] + v + y) * scale * VOXEL + (y ? OVERLAP : -OVERLAP);
      to.position.push(p[0], p[1], p[2]);
      to.normal.push(axis === 0 ? sign : 0, axis === 1 ? sign : 0, axis === 2 ? sign : 0);
      to.color.push(k.rgb[0] / 255, k.rgb[1] / 255, k.rgb[2] / 255, ao[c] / 3);
      to.uv.push(x * scale, y * scale); to.size.push(w * scale, h * scale);
      to.custom.push(k.material | k.dye << 5, border, Math.round(k.glow * 255), sway ? Math.round(255 * Math.max(0, Math.min(1, sway(p[0] / VOXEL, p[1] / VOXEL, p[2] / VOXEL, k)))) : 0);
    }
    // La diagonale unisce gli angoli più chiari, altrimenti l'ombra negli angoli viene storta. Senso orario: è il davanti di Godot.
    if (ao[0] + ao[2] >= ao[1] + ao[3]) to.index.push(at, at + 2, at + 1, at, at + 3, at + 2);
    else to.index.push(at + 1, at + 3, at + 2, at + 1, at, at + 3);
  }
  return { solid: solid.done(), clear: clear.done() };
}

// Più superfici in una: serve ai modelli fatti di una griglia fine e di una a ciuffi.
function join(surfaces) {
  const all = new Surface(); let vertices = 0;
  for (const s of surfaces) {
    for (const k of ['position', 'normal', 'color', 'uv', 'size', 'custom']) for (const v of s[k]) all[k].push(v);
    for (const i of s.index) all.index.push(i + vertices);
    vertices += s.quads * 4; all.quads += s.quads;
  }
  return all.done();
}

// La mesh di un modello intero: `grid` e, se c'è, `clumps` (una griglia larga con il suo `scale`).
export function meshOf(made, options = {}) {
  const all = { ...options, ...made.options }, fine = mesh(made.grid, all);
  if (!made.clumps) return fine;
  const wide = mesh(made.clumps, { ...all, bottom: true, scale: made.clumps.scale });
  return { solid: join([fine.solid, wide.solid]), clear: join([fine.clear, wide.clear]) };
}
