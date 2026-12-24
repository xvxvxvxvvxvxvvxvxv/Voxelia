// I luoghi dove si suona, come risposta all'impulso: prime riflessioni contate una per una, poi una coda di rumore che si spegne prima negli acuti.
import { seeded } from './caso.mjs';
import { biquad, filter } from './filtri.mjs';

// `code`: secondi per scendere di 60 dB nei bassi, nei medi e negli acuti. `primo`: quando torna la prima riflessione, in millisecondi.
export const ROOMS = {
  sala: { primo: 19, riflessioni: 14, entro: 90, code: [2.3, 2.0, 1.1], presto: 0.35 },
  piazza: { primo: 27, riflessioni: 9, entro: 140, code: [0.8, 1.0, 0.6], presto: 0.6 },
  grotta: { primo: 11, riflessioni: 22, entro: 110, code: [2.9, 2.2, 0.8], presto: 0.4 },
  stretta: { primo: 6, riflessioni: 10, entro: 40, code: [0.35, 0.35, 0.22], presto: 0.55 },
};

export function impulse(room, rate) {
  const r = ROOMS[room];
  if (!r) throw new Error(`stanza sconosciuta: ${room}`);
  const length = Math.round(rate * (Math.max(...r.code) * 1.05 + r.primo / 1000)), split = [400, 3500];
  return [0, 1].map(side => {
    const dice = seeded(`${room}${side}`), noise = Float32Array.from({ length }, () => dice.gauss(1)), late = new Float32Array(length), begin = Math.round(rate * r.primo / 1000 * 1.6);
    const low = filter(noise, biquad('passabasso', rate, split[0])), high = filter(noise, biquad('passaalto', rate, split[1]));
    for (let i = begin; i < length; i++) {
      const t = (i - begin) / rate, enter = Math.min(1, t / 0.03);
      const fall = r.code.map(s => Math.pow(10, -3 * t / s));
      late[i] = enter * (low[i] * fall[0] * 1.3 + (noise[i] - low[i] - high[i]) * fall[1] + high[i] * fall[2] * 0.6);
    }
    let early = new Float32Array(length);
    const steps = seeded(`${room} pareti`);
    for (let k = 0; k < r.riflessioni; k++) {
      const ms = r.primo + (r.entro - r.primo) * Math.pow((k + steps() * 0.8) / r.riflessioni, 1.4), lean = steps.between(-0.7, 0.7) * (side ? 1 : -1);
      early[Math.round(rate * (ms + side * steps.between(0, 0.6)) / 1000)] += Math.pow(r.primo / ms, 0.9) * (1 + lean) * (steps() < 0.5 ? -1 : 1);
    }
    early = filter(early, biquad('passabasso', rate, 5500));
    const scale = (x, energy) => { const e = Math.sqrt(x.reduce((a, v) => a + v * v, 0)) || 1; return x.map(v => v * Math.sqrt(energy) / e); };
    const a = scale(early, r.presto), b = scale(late, 1 - r.presto);
    return a.map((v, i) => v + b[i]);
  });
}
