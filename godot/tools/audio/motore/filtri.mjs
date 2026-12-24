// Filtri a due poli (formule di Robert Bristow-Johnson) e catena di filtri scritta nei file di dati.
export function biquad(kind, rate, hz, db = 0, q = 0.7071) {
  const a = Math.pow(10, db / 40), w = 2 * Math.PI * Math.min(hz, rate * 0.49) / rate, cos = Math.cos(w), alpha = Math.sin(w) / (2 * q);
  const s = 2 * Math.sqrt(a) * alpha;
  const [b0, b1, b2, a0, a1, a2] = {
    passabasso: () => [(1 - cos) / 2, 1 - cos, (1 - cos) / 2, 1 + alpha, -2 * cos, 1 - alpha],
    passaalto: () => [(1 + cos) / 2, -1 - cos, (1 + cos) / 2, 1 + alpha, -2 * cos, 1 - alpha],
    passabanda: () => [alpha, 0, -alpha, 1 + alpha, -2 * cos, 1 - alpha],
    campana: () => [1 + alpha * a, -2 * cos, 1 - alpha * a, 1 + alpha / a, -2 * cos, 1 - alpha / a],
    bassi: () => [a * (a + 1 - (a - 1) * cos + s), 2 * a * (a - 1 - (a + 1) * cos), a * (a + 1 - (a - 1) * cos - s), a + 1 + (a - 1) * cos + s, -2 * (a - 1 + (a + 1) * cos), a + 1 + (a - 1) * cos - s],
    alti: () => [a * (a + 1 + (a - 1) * cos + s), -2 * a * (a - 1 + (a + 1) * cos), a * (a + 1 + (a - 1) * cos - s), a + 1 - (a - 1) * cos + s, 2 * (a - 1 - (a + 1) * cos), a + 1 - (a - 1) * cos - s],
  }[kind]();
  return [b0 / a0, b1 / a0, b2 / a0, a1 / a0, a2 / a0];
}

// Con `ring` il filtro gira due volte sull'anello e tiene la seconda: nessun transitorio alla giunzione.
export function filter(signal, [b0, b1, b2, a1, a2], ring = false) {
  let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  if (ring) for (let i = Math.max(0, signal.length - 44100); i < signal.length; i++) {
    const x = signal[i], y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
    x2 = x1; x1 = x; y2 = y1; y1 = y;
  }
  const out = new Float32Array(signal.length);
  for (let i = 0; i < signal.length; i++) {
    const x = signal[i], y = b0 * x + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2;
    x2 = x1; x1 = x; y2 = y1; y1 = y;
    out[i] = y;
  }
  return out;
}

// `chain`: elenco di [tipo, hertz, decibel, fattore di merito].
export function filterChain(channels, chain, rate, ring = false) {
  for (const [kind, hz, db, q] of chain || []) {
    const c = biquad(kind, rate, hz, db, q);
    channels = channels.map(x => filter(x, c, ring));
  }
  return channels;
}
