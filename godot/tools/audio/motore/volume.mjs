// Misuratore di volume secondo ITU-R BS.1770-5: filtro K, blocchi da 400 ms ogni 100, soglia assoluta a -70 LUFS e relativa a -10; picco vero con 4 campioni in più.
import { filter } from './filtri.mjs';

// I due stadi del filtro K, ricavati per qualunque frequenza di campionamento (a 48 kHz danno i coefficienti della norma).
export function kFilters(rate) {
  let k = Math.tan(Math.PI * 1681.974450955533 / rate), q = 0.7071752369554196;
  const vh = Math.pow(10, 3.999843853973347 / 20), vb = Math.pow(vh, 0.4996667741545416);
  let a0 = 1 + k / q + k * k;
  const shelf = [(vh + vb * k / q + k * k) / a0, 2 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0];
  k = Math.tan(Math.PI * 38.13547087602444 / rate); q = 0.5003270373238773;
  a0 = 1 + k / q + k * k;
  return [shelf, [1, -2, 1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0]];
}

// Potenze pesate dei blocchi da 400 ms. Con `ring` i blocchi passano anche sopra la giunzione, come quando il brano gira.
export function blockPowers(channels, rate, ring = false, window = 0.4) {
  const [shelf, high] = kFilters(rate), length = channels[0].length;
  const hop = Math.round(rate * 0.1), size = Math.round(window * 10);
  const steps = Math.floor(length / hop), hops = new Float64Array(steps);
  for (const channel of channels) {
    const y = filter(filter(channel, shelf, ring), high, ring);
    for (let s = 0; s < steps; s++) for (let i = s * hop, end = i + hop; i < end; i++) hops[s] += y[i] * y[i];
  }
  const out = [], last = ring ? steps : steps - size + 1;
  for (let s = 0; s < last; s++) {
    let sum = 0;
    for (let k = 0; k < size; k++) sum += hops[(s + k) % steps];
    out.push(sum / (size * hop));
  }
  return out;
}

export const toLufs = power => power > 0 ? -0.691 + 10 * Math.log10(power) : -Infinity;

export function gated(powers) {
  const mean = list => list.reduce((a, b) => a + b, 0) / list.length;
  const loud = powers.filter(p => toLufs(p) > -70);
  if (!loud.length) return -Infinity;
  const limit = toLufs(mean(loud)) - 10;
  return toLufs(mean(loud.filter(p => toLufs(p) > limit)));
}

export const loudness = (channels, rate, ring = false) => gated(blockPowers(channels, rate, ring));

// Un suono di combattimento dura meno di un blocco: qui conta il momento più forte, con il silenzio attorno.
export function momentaryMax(channels, rate) {
  const pad = Math.round(rate * 0.4);
  const padded = channels.map(c => { const p = new Float32Array(c.length + 2 * pad); p.set(c, pad); return p; });
  return toLufs(blockPowers(padded, rate).reduce((a, b) => Math.max(a, b), 0));
}

// Differenza fra i momenti forti e quelli piano (EBU Tech 3342): blocchi da 3 s, fra il 10 e il 95 per cento.
export function range(channels, rate, ring = false) {
  const powers = blockPowers(channels, rate, ring, 3).filter(p => toLufs(p) > -70);
  if (!powers.length) return 0;
  const limit = toLufs(powers.reduce((a, b) => a + b, 0) / powers.length) - 20;
  const sorted = powers.map(toLufs).filter(l => l > limit).sort((a, b) => a - b);
  const at = p => sorted[Math.min(sorted.length - 1, Math.round(p * (sorted.length - 1)))];
  return at(0.95) - at(0.1);
}

const TAPS = 32, PHASES = Array.from({ length: 4 }, (_, phase) => {
  const taps = new Float64Array(TAPS);
  let sum = 0;
  for (let i = 0; i < TAPS; i++) {
    const x = i - TAPS / 2 + 1 - phase / 4, w = 0.5 + 0.5 * Math.cos(Math.PI * x / (TAPS / 2));
    sum += taps[i] = (x === 0 ? 1 : Math.sin(Math.PI * x) / (Math.PI * x)) * Math.max(0, w);
  }
  return taps.map(t => t / sum);
});

// Il valore più alto fra un campione e il successivo, con la curva ricostruita: è quello che arriva davvero alle casse.
export function peakCurve(channel, ring = false) {
  const n = channel.length, out = new Float32Array(n);
  for (let i = 0; i < n; i++) {
    let top = Math.abs(channel[i]);
    const near = Math.max(top, Math.abs(channel[i + 1 < n ? i + 1 : ring ? 0 : i]));
    // Sotto un decimo il punto in mezzo non può contare: si risparmia il conto.
    if (near > 0.1) for (let phase = 1; phase < 4; phase++) {
      const taps = PHASES[phase];
      let sum = 0;
      for (let k = 0; k < TAPS; k++) {
        let j = i + k - TAPS / 2 + 1;
        if (j < 0 || j >= n) { if (!ring) continue; j = (j + n) % n; }
        sum += channel[j] * taps[k];
      }
      top = Math.max(top, Math.abs(sum));
    }
    out[i] = top;
  }
  return out;
}

export function truePeak(channels, ring = false) {
  let top = 0;
  for (const c of channels) for (const v of peakCurve(c, ring)) if (v > top) top = v;
  return 20 * Math.log10(top);
}
