// Trasformata di Fourier veloce, sul posto, per lunghezze potenza di due.
const PLANS = new Map();

function plan(size) {
  if (PLANS.has(size)) return PLANS.get(size);
  if (size & size - 1) throw new Error('la FFT vuole una potenza di due');
  const swap = new Uint32Array(size), cos = new Float64Array(size / 2), sin = new Float64Array(size / 2);
  const bits = Math.log2(size);
  for (let i = 0; i < size; i++) swap[i] = bits ? swap[i >> 1] >> 1 | (i & 1) << bits - 1 : 0;
  for (let i = 0; i < size / 2; i++) { cos[i] = Math.cos(2 * Math.PI * i / size); sin[i] = Math.sin(2 * Math.PI * i / size); }
  const made = { swap, cos, sin };
  PLANS.set(size, made);
  return made;
}

export function fft(re, im, inverse = false) {
  const size = re.length, { swap, cos, sin } = plan(size), sign = inverse ? 1 : -1;
  for (let i = 0; i < size; i++) {
    const j = swap[i];
    if (j > i) { let t = re[i]; re[i] = re[j]; re[j] = t; t = im[i]; im[i] = im[j]; im[j] = t; }
  }
  for (let half = 1; half < size; half *= 2) {
    const step = size / (2 * half);
    for (let from = 0; from < size; from += 2 * half) {
      for (let k = 0, w = 0; k < half; k++, w += step) {
        const a = from + k, b = a + half, c = cos[w], s = sign * sin[w];
        const x = re[b] * c - im[b] * s, y = re[b] * s + im[b] * c;
        re[b] = re[a] - x; im[b] = im[a] - y; re[a] += x; im[a] += y;
      }
    }
  }
  if (inverse) for (let i = 0; i < size; i++) { re[i] /= size; im[i] /= size; }
}

// Modulo dello spettro con finestra di Hann: `size/2` valori, da 0 alla metà della frequenza di campionamento.
export function spectrum(signal, at, size) {
  const re = new Float64Array(size), im = new Float64Array(size);
  for (let i = 0; i < size; i++) re[i] = (signal[at + i] || 0) * (0.5 - 0.5 * Math.cos(2 * Math.PI * i / size));
  fft(re, im);
  const out = new Float64Array(size / 2);
  for (let i = 0; i < size / 2; i++) out[i] = Math.hypot(re[i], im[i]);
  return out;
}

// Convoluzione a blocchi. Con `ring` il suono è un anello: la coda che supera la fine rientra all'inizio.
export function convolve(signal, kernel, ring = 0) {
  let size = 1;
  while (size < 2 * kernel.length) size *= 2;
  const block = size - kernel.length + 1;
  const kr = new Float64Array(size), ki = new Float64Array(size);
  kr.set(kernel);
  fft(kr, ki);
  const out = new Float32Array(ring || signal.length + kernel.length - 1);
  const re = new Float64Array(size), im = new Float64Array(size);
  // Due blocchi reali alla volta, uno come parte reale e uno come immaginaria.
  for (let at = 0; at < signal.length; at += 2 * block) {
    re.fill(0); im.fill(0);
    for (let i = 0; i < block; i++) { re[i] = signal[at + i] || 0; im[i] = signal[at + block + i] || 0; }
    fft(re, im);
    for (let i = 0; i < size; i++) { const x = re[i] * kr[i] - im[i] * ki[i]; im[i] = re[i] * ki[i] + im[i] * kr[i]; re[i] = x; }
    fft(re, im, true);
    for (let i = 0; i < size; i++) {
      const a = at + i, b = at + block + i;
      if (ring) { out[a % ring] += re[i]; out[b % ring] += im[i]; }
      else { if (a < out.length) out[a] += re[i]; if (b < out.length) out[b] += im[i]; }
    }
  }
  return out;
}
