// Il banco: posizione, riverbero, limitatore a guadagno condiviso. Tutto gira su anelli, così la fine del brano è già attaccata all'inizio.
import { convolve } from './fft.mjs';
import { loudness, peakCurve } from './volume.mjs';

export const toDb = gain => 20 * Math.log10(gain);
export const fromDb = value => Math.pow(10, value / 20);
export const stereo = frames => [new Float32Array(frames), new Float32Array(frames)];

// Posizione a potenza costante. I campioni sono già stereo: si stringono un poco e si spostano, senza perdere un lato.
export function place(target, sound, pan, gain = 1, width = 0.65) {
  const angle = (pan + 1) * Math.PI / 4, l = Math.cos(angle) * Math.SQRT2, r = Math.sin(angle) * Math.SQRT2;
  for (let i = 0; i < target[0].length; i++) {
    const mid = (sound[0][i] + sound[1][i]) / 2, side = (sound[0][i] - sound[1][i]) / 2 * width;
    target[0][i] += (mid * l + side) * gain;
    target[1][i] += (mid * r - side) * gain;
  }
}

// Riverbero sull'anello: la coda dell'ultima battuta rientra sotto la prima.
export function addReverb(dry, send, impulse) {
  send.forEach((s, c) => { const wet = convolve(s, impulse[c], s.length); for (let i = 0; i < wet.length; i++) dry[c][i] += wet[i]; });
}

export function sum(layers) {
  const out = stereo(layers[0][0].length);
  for (const layer of layers) for (const c of [0, 1]) for (let i = 0; i < out[c].length; i++) out[c][i] += layer[c][i];
  return out;
}

// Il guadagno che tiene `curve` (il picco vero, campione per campione) sotto `ceiling`: scende prima del picco e risale piano.
export function limiterGain(curve, ceiling, rate, lookahead = 0.004, release = 0.12) {
  const n = curve.length, ahead = Math.round(lookahead * rate), wanted = new Float32Array(n), out = new Float32Array(n);
  for (let i = 0; i < n; i++) wanted[i] = curve[i] > ceiling ? ceiling / curve[i] : 1;
  // Minimo su una finestra che scorre, con una coda di indici; due giri, il secondo conosce già la fine del brano.
  const least = new Float32Array(n), queue = new Int32Array(n + 2 * ahead + 1);
  let head = 0, tail = 0;
  for (let i = -ahead; i < n + ahead; i++) {
    const v = wanted[(i + n) % n];
    while (tail > head && wanted[(queue[tail - 1] + n) % n] >= v) tail--;
    queue[tail++] = i;
    const centre = i - ahead;
    while (queue[head] < centre - ahead) head++;
    if (centre >= 0 && centre < n) least[centre] = wanted[(queue[head] + n) % n];
  }
  const back = 1 - Math.exp(-1 / (release * rate));
  let g = 1;
  for (let turn = 0; turn < 2; turn++) for (let i = 0; i < n; i++) { g = Math.min(least[i], g + (1 - g) * back); wanted[i] = g; }
  // Media mobile larga quanto l'anticipo: il guadagno non fa scalini, e non supera mai il minimo che c'era da rispettare.
  const width = 2 * ahead + 1;
  let total = 0;
  for (let i = -ahead; i <= ahead; i++) total += wanted[(i + n) % n];
  for (let i = 0; i < n; i++) { out[i] = total / width; total += wanted[(i + ahead + 1) % n] - wanted[(i - ahead + n) % n]; }
  return out;
}

// Gli strati si suonano sommati, in combinazioni diverse. Un solo guadagno per tutti, calcolato sullo stato più severo istante per istante:
// così nessuna combinazione supera il tetto e gli strati restano gli stessi in ogni stato.
export function master(layers, states, rate, ceilingDb) {
  const names = Object.keys(states), ceiling = fromDb(ceilingDb), n = layers[Object.keys(layers)[0]][0].length;
  const mixes = names.map(s => sum(states[s].strati.map(l => layers[l])));
  const curves = mixes.map(m => { const [a, b] = m.map(c => peakCurve(c, true)); return a.map((v, i) => Math.max(v, b[i])); });
  const gains = mixes.map((m, k) => fromDb(states[names[k]].volume - loudness(m, rate, true)));
  let shared = null;
  for (let turn = 0; turn < 5; turn++) {
    const worst = new Float32Array(n);
    curves.forEach((c, k) => { for (let i = 0; i < n; i++) worst[i] = Math.max(worst[i], c[i] * gains[k]); });
    shared = limiterGain(worst, ceiling, rate);
    let off = 0;
    mixes.forEach((m, k) => {
      const now = loudness(m.map(c => c.map((v, i) => v * shared[i] * gains[k])), rate, true), miss = states[names[k]].volume - now;
      gains[k] *= fromDb(miss);
      off = Math.max(off, Math.abs(miss));
    });
    if (off < 0.05) break;
  }
  const base = Math.max(...gains);
  for (const name in layers) for (const c of layers[name]) for (let i = 0; i < n; i++) c[i] *= shared[i] * base;
  const reduction = shared.reduce((a, b) => Math.min(a, b), 1);
  return { stateDb: Object.fromEntries(names.map((s, k) => [s, toDb(gains[k] / base)])), reduction: toDb(reduction), busy: shared.reduce((a, g) => a + (g < 0.94 ? 1 : 0), 0) / n };
}
