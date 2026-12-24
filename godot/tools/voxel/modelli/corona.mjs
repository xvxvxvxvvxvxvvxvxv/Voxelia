// La Corona di Voxel del menu: la sagoma è quella dell'originale (fascia, sei punte con la gemma, archi, globo e croce).
// Le gemme sono parti separate: ognuna si accende da sola.
import { Grid, MATERIAL as M, hash, ink, tones } from '../griglia.mjs';

const GOLD = tones('#eba61f', M.gold), DEEP = tones('#be8428', M.gold), LIGHT = tones('#ffc53d', M.gold), PEARL = ink('#f4eee2', M.bone), VELVET = tones('#8c1830', M.cloth), CRACK = ink('#0b0d18', M.earth);
const BAND = 25, EDGE = 26.5, STEP = Math.PI / 3, CENTER = 8;
const canvas = () => new Grid([-34, -1, -34], [34, 66, 34]);

// Riempie tutto quello che sta sopra un anello: `fill` riceve raggio, angolo dalla gemma più vicina, altezza e giro.
const around = (g, y0, y1, r0, r1, fill) => {
  for (let y = y0; y < y1; y++) for (let z = -34; z < 34; z++) for (let x = -34; x < 34; x++) {
    const r = Math.hypot(x + .5, z + .5); if (r < r0 || r >= r1) continue;
    const a = Math.atan2(z + .5, x + .5), v = fill(r, a, y, x, z); if (v !== undefined) g.set(x, y, z, v);
  }
};
// Quanto si è di lato, in voxel, rispetto alla direzione `at`.
const side = (r, a, at) => { let d = (a - at) % (Math.PI * 2); if (d > Math.PI) d -= Math.PI * 2; if (d < -Math.PI) d += Math.PI * 2; return Math.abs(d) > 1.2 ? 99 : Math.sin(d) * r };

// `gems` sono i colori in ordine di giro; quella spezzata è fatta di schegge.
export function crown(gems) {
  const g = canvas(), parts = {}, pivots = {};
  // La fascia, con i due bordi sporgenti e le perle sopra.
  around(g, 0, 16, 21, BAND, (r, a, y) => GOLD(.94 + .1 * hash(Math.round(a * 14), y >> 2, 0, 5)));
  around(g, 0, 3, 21, EDGE, () => DEEP(1)); around(g, 14, 17, 20.5, EDGE, () => DEEP(1.06));
  for (let k = 0; k < 36; k++) { if (k % 6 === 0) continue; const a = k / 36 * Math.PI * 2, x = Math.round(Math.cos(a) * 24.5), z = Math.round(Math.sin(a) * 24.5); g.box([x - 1, 17, z - 1], [x + 1, 19, z + 1], PEARL) }
  // Il velluto dentro, a cupola.
  g.ellipsoid([0, 6, 0], [20.8, 23, 20.8], (x, y, z) => y < 3 ? undefined : VELVET(.86 + .2 * hash(x >> 1, y >> 1, z >> 1, 8)));
  for (let k = 0; k < 6; k++) {
    const at = k * STEP, between = at + STEP / 2, broken = gems[k].broken, color = gems[k].color;
    const point = (r, y, w = 0) => [Math.cos(at) * r - Math.sin(at) * w, y, Math.sin(at) * r + Math.cos(at) * w];
    // La punta grande si stringe a gradini; quella piccola finisce con una perla.
    around(g, 17, 38, 21.4, 24.6, (r, a, y) => Math.abs(side(r, a, at)) <= 5.4 - ((y - 17) >> 2) * .95 ? ((y - 17) >> 2) & 1 ? GOLD(1) : LIGHT(1) : undefined);
    around(g, 17, 28, 21.4, 24.6, (r, a, y) => Math.abs(side(r, a, between)) <= 3.4 - ((y - 17) >> 2) * 1.1 ? GOLD(.96) : undefined);
    g.ellipsoid([Math.cos(between) * 23, 29, Math.sin(between) * 23], [2, 2, 2], PEARL);
    // Gli archi salgono verso il globo.
    for (let s = 0; s <= 40; s++) { const f = s / 40, r = 22 * (1 - f), y = 32 + Math.sin(f * Math.PI / 2) * 13; const [x, Y, z] = [Math.cos(at) * r, y, Math.sin(at) * r]; g.box([x - 1, Y - 1, z - 1], [x + 1, Y + 1, z + 1], s % 6 < 3 ? GOLD(1.02) : DEEP(1.05)) }
    // Il castone a rombo sulla fascia.
    around(g, CENTER - 7, CENTER + 8, BAND - 1, BAND + 1.6, (r, a, y) => Math.abs(side(r, a, at)) + Math.abs(y + .5 - CENTER) <= 7.2 ? DEEP(1.12) : undefined);
    around(g, CENTER - 1, CENTER + 2, BAND - 1, BAND + 1.4, (r, a, y) => Math.abs(side(r, a, between)) <= 1.6 ? PEARL : undefined);
    const gem = canvas(), T = tones(color, M.gem, broken ? 0 : .02), hit = tones(color, M.gem, broken ? .03 : .12);
    const facet = (d, v) => v > 1.2 ? T(1.32) : v < -1.4 ? T(.7) : d > 0 ? T(.92) : T(1.1);
    around(gem, CENTER - 7, CENTER + 8, BAND + .4, BAND + 4.6, (r, a, y) => {
      const d = side(r, a, at), v = y + .5 - CENTER, far = Math.abs(d) + Math.abs(v), deep = r - BAND;
      if (far > 6 - Math.max(0, deep - 1.6) * 1.1) return undefined;
      if (broken) { const n = hash(Math.floor((d + 20) / 2.6), Math.floor((v + 20) / 2.6), k, 21); if (n < .42) return undefined; if (deep > 1.4 + n * 2.6) return undefined; return n > .8 ? hit(1.15) : T(.7 + n * .5) }
      return d < -.6 && d > -2.6 && v > .6 && v < 2.6 && deep > 2 ? hit(1.7) : facet(d, v);
    });
    if (broken) around(g, CENTER - 5, CENTER + 6, BAND + .6, BAND + 1.6, (r, a, y) => Math.abs(side(r, a, at)) + Math.abs(y + .5 - CENTER) <= 5.4 ? CRACK : undefined);
    // La gemma piccola in cima alla punta.
    const [px, , pz] = point(23, 0);
    if (broken) { gem.box([px - 1, 38, pz - 1], [px + 1, 40, pz], T(.9)); gem.set(Math.round(px), 41, Math.round(pz), T(.7)) }
    else gem.ellipsoid([px, 40.5, pz], [2.3, 3.4, 2.3], (x, y) => y > 41 ? hit(1.25) : T(y < 39 ? .75 : 1.05));
    gem.each((x, y, z) => g.set(x, y, z, 0));
    parts[`g${k}`] = gem.trimmed(); pivots[`g${k}`] = [0, 0, 0];
  }
  // Il globo con la croce.
  g.ellipsoid([0, 49, 0], [5, 5, 5], (x, y) => y === 48 || y === 49 ? DEEP(1.1) : LIGHT(1)); g.box([-1, 54, -1], [1, 62, 1], LIGHT(1)); g.box([-3, 57, -1], [3, 59, 1], LIGHT(1.04));
  parts.all = g.trimmed(); pivots.all = [0, 0, 0];
  return { parts, pivots, height: 62 * .05 };
}

// La Corona del diario: sei spicchi, uno per frammento, e il globo che li tiene insieme. Niente velluto: è ancora da ricomporre.
export function brokenCrown(colors) {
  const whole = crown(colors.map(color => ({ color }))), parts = { globo: canvas() }, pivots = { globo: [0, 0, 0] };
  for (let k = 0; k < 6; k++) { parts[`f${k}`] = canvas(); pivots[`f${k}`] = [0, 0, 0] }
  const spread = g => g.each((x, y, z, v) => {
    const r = Math.hypot(x + .5, z + .5);
    if (r < 20.6 && y < 31) return;
    if (r < 6.5 && y > 42) return void parts.globo.set(x, y, z, v);
    parts[`f${(Math.round(Math.atan2(z + .5, x + .5) / STEP) + 6) % 6}`].set(x, y, z, v);
  });
  for (const part of ['all', 'g0', 'g1', 'g2', 'g3', 'g4', 'g5']) spread(whole.parts[part]);
  for (const part in parts) parts[part] = parts[part].trimmed();
  return { parts, pivots, height: 62 * .05 };
}
