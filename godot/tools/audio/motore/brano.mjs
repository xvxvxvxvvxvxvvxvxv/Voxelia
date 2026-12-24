// Un brano intero: dalle parti dello spartito agli strati finiti, con le misure che servono a giudicarlo senza ascoltarlo.
import { seeded } from './caso.mjs';
import { readScore } from './partitura.mjs';
import { openInstruments, playPart } from './campionatore.mjs';
import { filterChain } from './filtri.mjs';
import { impulse } from './stanza.mjs';
import { addReverb, fromDb, master, place, stereo, toDb } from './mixer.mjs';
import { blockPowers, toLufs } from './volume.mjs';
import { spectrum } from './fft.mjs';

export const RATE = 44100;
// Il codificatore sposta un poco i picchi: il limitatore si ferma mezzo decibel prima del limite che poi si controlla sul file finito.
export const CEILING = -1.6;

export const layerOf = (score, part) => score.parti[part].strato ?? score.strati[0];

export async function renderTrack(id, score, book, list) {
  const { parts, sections, times, steps, seconds } = readScore(score), frames = Math.round(seconds * RATE);
  const names = new Set(Object.values(score.parti).flatMap(p => [p.strumento, p.breve].filter(Boolean)));
  const instruments = await openInstruments(names, book, list);
  const layers = Object.fromEntries(score.strati.map(l => [l, stereo(frames)])), sends = Object.fromEntries(score.strati.map(l => [l, stereo(frames)]));
  const singing = {}, partLevels = {}, reports = {};
  for (const [name, part] of Object.entries(score.parti)) {
    const { sound, report } = await playPart(part, parts[name], times, instruments, seeded(`${score.seme} ${name}`), frames, RATE);
    const shaped = filterChain(sound, part.eq, RATE, true), layer = layerOf(score, name);
    place(layers[layer], shaped, part.pan || 0);
    // Il riverbero si manda più al centro del suono diretto: la stanza è una sola.
    place(sends[layer], shaped, (part.pan || 0) * 0.5, fromDb(part.riverbero ?? -12));
    partLevels[name] = blockPowers(shaped, RATE, true);
    reports[name] = report;
    singing[name] = parts[name].filter(n => n.song);
  }
  const room = impulse(score.stanza, RATE);
  for (const l of score.strati) addReverb(layers[l], sends[l], room);
  const result = master(layers, score.stati, RATE, CEILING);
  return { id, layers, frames, seconds: frames / RATE, times, steps, sections, bars: Array.from({ length: steps / 16 }, (_, b) => times[b * 16]), ...result, partLevels, reports, singing };
}

// Quanto sta sopra il canto rispetto a tutto il resto, sezione per sezione: potenza delle parti che cantano contro quella delle altre.
export function songOverRest(score, track, state) {
  const inside = Object.keys(score.parti).filter(p => score.stati[state].strati.includes(layerOf(score, p))), out = [];
  for (const section of track.sections) {
    const from = Math.floor(track.times[section.from] * 10), to = Math.floor(track.times[section.from + section.bars * 16] * 10);
    let song = 0, rest = 0;
    const parts = {}, tops = {};
    for (const p of inside) {
      const sings = track.singing[p].some(n => n.at >= section.from && n.at < section.from + section.bars * 16);
      let power = 0, top = 0;
      for (let i = from; i < to; i++) power += track.partLevels[p][i % track.partLevels[p].length] / (to - from);
      for (let i = from; i < to; i++) top = Math.max(top, track.partLevels[p][i % track.partLevels[p].length]);
      tops[p] = toLufs(top);
      parts[p] = toLufs(power);
      if (sings) song += power; else rest += power;
    }
    out.push({ section: section.id, over: song && rest ? 10 * Math.log10(song / rest) : null, parts, tops });
  }
  return out;
}

// Per ogni nota del canto lunga almeno un ottavo guarda nel suono finito se alla sua altezza c'è davvero un picco: è la prova che la melodia si sente uscire.
export function songInSound(sound, track, rate) {
  let checked = 0, heard = 0;
  const notes = new Map();
  for (const list of Object.values(track.singing)) for (const n of list) if (n.steps >= 2) { const key = n.at; if (!notes.has(key)) notes.set(key, []); notes.get(key).push(n.midi); }
  const mono = sound[0].map((v, i) => (v + sound[1][i]) / 2), size = 16384;
  for (const [at, midis] of notes) {
    const from = Math.round((track.times[at] + 0.05) * rate), m = spectrum(mono, from, size);
    checked++;
    // Il canto può stare in più ottave insieme, e di alcuni strumenti la fondamentale è debole: vale anche l'ottava sopra.
    if (midis.some(midi => [0, 12].some(up => {
      const c = 440 * Math.pow(2, (midi + up - 69) / 12) * size / rate, near = c * 0.018 + 1;
      let top = 0, around = 0, count = 0;
      for (let i = Math.floor(c - near); i <= Math.ceil(c + near); i++) top = Math.max(top, m[i]);
      for (let i = Math.floor(c * 0.84); i <= Math.ceil(c * 1.19); i++) { around += m[i]; count++; }
      return top > 2.2 * around / count;
    }))) heard++;
  }
  return { checked, heard };
}

// Giunzione del cerchio: il salto fra l'ultimo campione e il primo, contro i salti più grandi che il brano fa da solo.
export function seam(channels) {
  let worst = 0;
  for (const c of channels) {
    const n = c.length, jumps = new Float32Array(n);
    for (let i = 0; i < n; i++) jumps[i] = Math.abs(c[(i + 1) % n] - c[i]);
    const sorted = Float32Array.from(jumps).sort();
    worst = Math.max(worst, jumps[n - 1] / (sorted[Math.floor(n * 0.999)] || 1));
  }
  return worst;
}

export { toDb };
