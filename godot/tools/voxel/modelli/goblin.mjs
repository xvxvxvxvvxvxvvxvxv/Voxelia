// Le teste dei goblin, fatte a mano: nell'originale sono un cubo verde con due occhi, e qui si guardano da vicino.
// Il corpo resta quello dei dati; la testa prende il posto del pezzo «hd» con lo stesso perno.
import { Grid, MATERIAL as M, hash, ink, tones } from '../griglia.mjs';
import { character, prop } from '../blocchi.mjs';

const BONE = tones('#e8e0c8', M.bone), GOLD = tones('#e6ae3a', M.gold);

function head(kind, neck, s, skinColor) {
  const grid = new Grid([-24, neck - 6, -20], [24, neck + 34, 24]), skin = tones(skinColor, M.skin), dark = tones('#2c4a24', M.skin), hood = tones('#4a6b34', M.cloth), put = (x0, y0, z0, x1, y1, z1, fill) => grid.box([Math.round(x0 * s), neck + Math.round(y0 * s), Math.round(z0 * s)], [Math.round(x1 * s), neck + Math.round(y1 * s), Math.round(z1 * s)], fill);
  put(-5, 0, -4, 5, 8, 4, (x, y) => skin(y < neck + 2 * s ? .9 : 1)); put(-4, 8, -3, 4, 9, 3, skin(1.06)); put(-4, -1, -3, 4, 0, 3, skin(.8)); put(-5, 1, 4, 5, 3, 5, skin(.96)); // mascella sporgente
  for (const e of [-1, 1]) { // orecchie lunghe, all'indietro e all'insù
    for (let k = 0; k < 8; k++) { const x = 5 + k, h = [4, 4, 4, 3, 3, 2, 2, 1][k], y = 3 + k * .45; put(e < 0 ? -x - 1 : x, y, -1 - k * .3, e < 0 ? -x : x + 1, y + h, 1 - k * .3, skin(k === 0 ? .82 : 1 - k * .012)); if (k > 0 && k < 6) put(e < 0 ? -x - 1 : x, y + 1, .4 - k * .3, e < 0 ? -x : x + 1, y + h - 1, 1.2 - k * .3, tones('#a8765a', M.skin)(.9)) }
  }
  const eye = kind === 'sciamano_goblin' ? '#ff7a2a' : '#ffd23a';
  if (kind === 'sciamano_goblin') { // maschera d'osso dipinta e penne
    put(-5, 0, 4, 5, 9, 6, (x, y) => BONE((x + y) % 7 === 0 ? .86 : 1)); for (const e of [-1, 1]) { put(e < 0 ? -4 : 1, 4, 5, e < 0 ? -1 : 4, 7, 6, ink('#1c1512', M.earth)); put(e < 0 ? -3 : 2, 5, 5, e < 0 ? -2 : 3, 6, 6, ink(eye, M.gem, .5)); put(e < 0 ? -5 : 4, 2, 5, e < 0 ? -4 : 5, 4, 6, tones('#c8352a', M.paint)(1)) } put(-.5, 5, 5, .5, 9, 6.4, tones('#c8352a', M.paint)(1)); for (let k = -4; k < 4; k += 2) put(k, .6, 5.6, k + 1, 2, 6.6, BONE(.8));
    [['#d8382c', -4, 8], ['#e8a63a', -2, 10], ['#3a8ae0', 0, 11], ['#e8a63a', 2, 9], ['#d8382c', 4, 7]].forEach(([c, x, h]) => { for (let k = 0; k < h; k++) put(x - .5 + x * k * .06, 8 + k, -1 - k * .25, x + .5 + x * k * .06, 9 + k, 1 - k * .25, tones(c, M.cloth)(k > h - 3 ? 1.2 : .95)) });
    return grid;
  }
  for (const e of [-1, 1]) { put(e < 0 ? -4 : 1, 4, 3, e < 0 ? -1 : 4, 6, 4, ink(eye, M.gem, .28)); put(e < 0 ? -2 : 1, 4, 3, e < 0 ? -1 : 2, 6, 4, ink('#1a1a10', M.gem)); put(e < 0 ? -4 : 1, 6, 4, e < 0 ? -1 : 4, 7, 5, dark(1)); put(e < 0 ? -5 : 3, 7, 4, e < 0 ? -3 : 5, 8, 5, dark(1)) }
  put(-1, 3, 4, 1, 6, 6, skin(1.1)); put(-1, 2, 5, 1, 4, 8, skin(1.02)); put(-1, 1, 7, 1, 2, 8, skin(.84)); // naso a uncino
  put(-4, 1, 5, 4, 2, 5.6, ink('#2a1712', M.earth)); put(-4, 1, 4, 4, 2, 5, ink('#2a1712', M.earth)); for (const x of [-4, 3]) put(x, 1, 5, x + 1, 3, 6, BONE(1.02));
  if (kind === 'arciere') { put(-6, 5, -5, 6, 11, 5, (x, y, z, old) => y < neck + 8 * s && z >= 3 * s && Math.abs(x + .5) < 5 * s ? old : hood(.86 + .22 * hash(x >> 1, y >> 1, z >> 1, 3))); put(-6, -1, -5, 6, 5, -2, hood(.9)); put(-6, 0, -4, -5, 6, 2, hood(.82)); put(5, 0, -4, 6, 6, 2, hood(.82)); put(-3, 11, -5, 3, 12, 2, hood(1.05)); put(-2, 9, -9, 2, 11, -5, hood(.92)); for (let k = 0; k < 7; k++) put(5.6, 8 + k, -2 - k * .5, 6.6, 9 + k, 0 - k * .4, tones('#d8443a', M.cloth)(1 + .04 * k)) }
  else if (kind === 're_goblin') { put(-5.6, 8, -5, 5.6, 11, 5, (x, y, z) => Math.abs(x + .5) > 4.4 * s || Math.abs(z + .5) > 3.8 * s ? GOLD(y === neck + Math.round(8 * s) ? .84 : 1) : undefined); for (const [x, z, c] of [[-5, 3.6, 0], [-.7, 3.6, 1], [3.6, 3.6, 0], [-5, -4.6, 0], [3.6, -4.6, 0], [-5, -.6, 0], [3.6, -.6, 0]]) { put(x, 11, z, x + 1.6, 13.4, z + 1.4, GOLD(1.08)); if (c) put(x + .2, 9, 4.6, x + 1.5, 10.6, 5.4, ink('#e0303a', M.gem, .15)) } }
  else { put(-5, 7, -4.6, 5, 10, 4.6, (x, y, z, old) => tones('#6b4526', M.leather)((x + 60) % 5 === 0 ? .74 : .96)); put(-4, 10, -3.6, 4, 11, 3.6, tones('#6b4526', M.leather)(1.06)); for (const x of [-3.5, 0, 3]) put(x - .4, 8, 4.6, x + .6, 9, 5.2, tones('#aab0ba', M.metal)(1.1)) }
  return grid;
}

export function goblin(id, model, seed) {
  const made = character(model, seed), neck = made.pivots.hd[1], s = id === 're_goblin' ? 1.75 : 1;
  made.parts.hd = head(id, neck, s, id === 're_goblin' ? '#569a42' : '#66ad50').trimmed(); made.height = made.parts.hd.max[1] * .05;
  return made;
}

// Il cavalcalupi: il lupo e il corpo dai dati, la testa del cavaliere fatta a mano.
export function rider(model, seed) {
  const made = prop({ blocks: model.blocks.filter((_, i) => i < 17 || i > 22) }, { seed, living: true }), grid = new Grid([-24, 0, -20], [24, 60, 26]);
  grid.stamp(made.grid, 0, 0, 0); grid.stamp(head('cavalcalupi', 22, 1, '#66ad50').trimmed(), 0, 0, 0); const g = grid.trimmed();
  return { grid: g, height: g.max[1] * .05 };
}
