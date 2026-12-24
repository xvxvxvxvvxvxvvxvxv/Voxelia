// Dalle note al suono: sceglie il campione più vicino, lo intona, gli dà forza, attacco, tenuta e rilascio, e lo scrive su un anello lungo quanto il brano.
import path from 'node:path';
import { readStored } from '../campioni.mjs';
import { readWav } from './wav.mjs';
import { spectrum } from './fft.mjs';
import { kFilters } from './volume.mjs';
import { filter } from './filtri.mjs';
import { nameToMidi } from './partitura.mjs';

export const midiToHz = midi => 440 * Math.pow(2, (midi - 69) / 12);
const db = value => Math.pow(10, value / 20);
// Dopo la normalizzazione il tratto più forte di ogni campione sta qui: i volumi scritti negli spartiti partono tutti dallo stesso punto.
const REFERENCE = -20;
// L'escursione vera di un'orchestra (14 LU) in un gioco costringe a toccare il volume: qui i decibel si stringono, il colore no.
const DEPTH = 0.62;

// Quanti centesimi di semitono è fuori un campione rispetto alla nota che dichiara, guardando le prime armoniche.
export function measureCents(signal, rate, from, midi) {
  const size = 32768, at = Math.max(0, Math.min(from, signal.length - size)), m = spectrum(signal, at, size), hz = midiToHz(midi), found = [];
  let top = 0;
  for (const v of m) if (v > top) top = v;
  for (let h = 1; h <= 6; h++) {
    const want = hz * h * size / rate, low = Math.max(1, Math.floor(want * Math.pow(2, -70 / 1200))), high = Math.ceil(want * Math.pow(2, 70 / 1200));
    if (high >= m.length - 1 || want < 40 * size / rate) continue;
    let best = low;
    for (let i = low; i <= high; i++) if (m[i] > m[best]) best = i;
    if (m[best] < top * 0.02 || m[best] < m[best - 1] || m[best] < m[best + 1]) continue;
    const a = Math.log(m[best - 1]), b = Math.log(m[best]), c = Math.log(m[best + 1]);
    found.push({ cents: 1200 * Math.log2((best + (a - c) / (2 * (a - 2 * b + c))) / want), weight: m[best] });
  }
  if (!found.length) return null;
  const total = found.reduce((a, f) => a + f.weight, 0);
  return found.reduce((a, f) => a + f.cents * f.weight, 0) / total;
}

// Il punto in cui il suono comincia davvero, il suo tratto più forte e il volume di quel tratto (pesato come lo sente l'orecchio).
export function analyse(channels, rate, kind) {
  const length = channels[0].length, hop = Math.round(rate * 0.005);
  const [shelf, high] = kFilters(rate), weighted = channels.map(c => filter(filter(c, shelf), high));
  const slots = Math.max(1, Math.floor(length / hop)), raw = new Float64Array(slots), power = new Float64Array(slots);
  channels.forEach((c, k) => {
    for (let s = 0; s < slots; s++) for (let i = s * hop; i < (s + 1) * hop && i < length; i++) { raw[s] += c[i] * c[i]; power[s] += weighted[k][i] * weighted[k][i]; }
  });
  const loudest = raw.reduce((a, b) => Math.max(a, b), 0);
  let start = 0;
  while (start < slots - 1 && raw[start] < loudest * 0.0016) start++;
  // Per un suono tenuto conta il corpo, per uno percosso l'inizio.
  const window = Math.min(slots, Math.round((kind === 'tenuto' ? 0.4 : 0.12) / 0.005));
  let sum = 0, best = 0, bestAt = 0;
  for (let s = 0; s < slots; s++) {
    sum += power[s] - (s >= window ? power[s - window] : 0);
    if (sum > best) { best = sum; bestAt = s - window + 1; }
  }
  const level = 10 * Math.log10(best / (window * hop * channels.length) + 1e-12);
  // Da quanto è cominciato quando arriva a metà della sua forza: gli archi ci mettono, e vanno fatti partire prima.
  const full = best / window;
  let rise = start;
  while (rise < slots - 1 && power[rise] < full * 0.25) rise++;
  let peak = 0, peakAt = 0;
  for (let s = 0; s < slots; s++) if (raw[s] > peak) { peak = raw[s]; peakAt = s; }
  let end = slots - 1;
  while (end > start && raw[end] < loudest * 1e-6) end--;
  return { start: Math.max(0, start * hop - Math.round(rate * 0.002)), rise: (rise - start) * hop / rate, level, bodyAt: Math.max(0, bestAt) * hop, peakAt: peakAt * hop, end: Math.min(length, (end + 1) * hop) };
}

// Allunga un suono tenuto ripetendone il corpo: ogni giro entra in dissolvenza dove l'onda combacia meglio con quella che lascia.
export function lengthen(channels, rate, info, seconds) {
  const need = info.start + Math.ceil(seconds * rate), length = info.end;
  if (length >= need) return channels;
  const fade = Math.round(rate * 0.12), from = Math.min(length - 1, info.start + Math.round(Math.max(0.35, info.rise + 0.2) * rate)), to = length - Math.round(rate * Math.min(0.35, (length - info.start) / rate * 0.2));
  if (to - from < fade * 3) return channels;
  const lead = channels[0], search = Math.round(rate * 0.03);
  let best = 0, bestScore = -Infinity;
  for (let shift = 0; shift < search; shift += 2) {
    let score = 0;
    for (let i = 0; i < fade; i += 4) score += lead[from + shift + i] * lead[to - fade + i];
    if (score > bestScore) { bestScore = score; best = shift; }
  }
  const back = from + best, turn = to - back - fade, out = channels.map(() => new Float32Array(need));
  channels.forEach((c, k) => {
    out[k].set(c.subarray(0, Math.min(need, to)));
    for (let end = to; end < need; end += turn) {
      for (let i = 0; i < fade; i++) { const w = i / fade, at = end - fade + i; if (at < need) out[k][at] = out[k][at] * Math.cos(w * Math.PI / 2) + c[back + i] * Math.sin(w * Math.PI / 2); }
      for (let i = 0; i < turn && end + i < need; i++) out[k][end + i] = c[back + fade + i];
    }
  });
  return out;
}

export class Instrument {
  constructor(name, tool, files) {
    this.name = name; this.tool = tool; this.kind = tool.suono; this.samples = []; this.last = new Map();
    const pattern = new RegExp(tool.file);
    for (const [file, [, hash]] of Object.entries(files)) {
      const m = path.posix.dirname(file) === tool.cartella && pattern.exec(path.posix.basename(file));
      if (!m) continue;
      const g = m.groups || {};
      if (g.nota && !Number.isInteger(tool.ottava)) throw new Error(`${name}: l'ottava dei campioni non è ancora misurata`);
      let midi = g.nota ? nameToMidi(g.nota) + 12 * tool.ottava : null;
      if (g.pezzo) midi = tool.pezzi?.[g.pezzo] ?? null;
      this.samples.push({ file, hash, midi, layer: Number(g.strato || 1), loaded: null });
    }
    if (!this.samples.length) throw new Error(`${name}: nessun campione`);
    this.layers = [...new Set(this.samples.map(s => s.layer))].sort((a, b) => a - b);
    this.pitched = this.samples.some(s => s.midi !== null);
  }

  async load(sample) {
    if (sample.loaded) return sample.loaded;
    const { channels, rate } = readWav(await readStored('campioni', sample.hash));
    const limit = Math.min(channels[0].length, rate * 16), cut = channels.slice(0, 2).map(c => c.slice(0, limit));
    const info = analyse(cut, rate, this.kind);
    // I colpi brevi non hanno un'altezza che si misuri bene: si corregge solo quando la misura è chiara e piccola.
    const cents = sample.midi === null || this.tool.pezzi ? null : measureCents(cut[0], rate, info.start + Math.round(rate * 0.12), sample.midi);
    return sample.loaded = { channels: cut, rate, info, cents: cents !== null && Math.abs(cents) < 45 ? cents : 0, gain: db(REFERENCE - info.level) };
  }

  // Il campione per una nota: prima l'altezza più vicina, poi lo strato della forza giusta, poi uno diverso dall'ultimo usato.
  pick(midi, force, dice) {
    let pool = this.samples;
    if (midi !== null && this.pitched) {
      const far = Math.min(...pool.map(s => Math.abs(s.midi - midi)));
      pool = pool.filter(s => Math.abs(s.midi - midi) === far);
      if (pool.length > 1) { const low = Math.min(...pool.map(s => s.midi)); pool = pool.filter(s => s.midi === low); }
    }
    const layers = this.layers.filter(l => pool.some(s => s.layer === l)), step = Math.max(0, Math.min(layers.length - 1, Math.floor((force - 0.3) / 0.65 * layers.length)));
    pool = pool.filter(s => s.layer === layers[step]);
    const key = pool[0].file, fresh = pool.length > 1 ? pool.filter(s => s !== this.last.get(key)) : pool;
    const sample = fresh[Math.floor(dice() * fresh.length)];
    this.last.set(key, sample);
    return sample;
  }
}

// Aggiunge una voce a un anello stereo. `length` è la tenuta in secondi, `release` quanto ci mette a scendere di 30 dB dopo.
export function addVoice(out, rate, sound, { at, seconds, cents = 0, semitones = 0, gain, gainEnd = gain, release, dull = 1, body = false }) {
  const { info } = sound, ring = out[0].length, step = sound.rate / rate * Math.pow(2, (semitones + (cents - sound.cents) / 100) / 12);
  const tail = release * 2, total = seconds + tail;
  const source = body ? lengthen(sound.channels, sound.rate, info, (total + 0.05) * step * rate / sound.rate) : sound.channels;
  const left = source[0], right = source[1] || left, end = (body ? left.length : info.end) - 3;
  const count = Math.min(Math.ceil(total * rate), Math.floor((end - info.start) / step), ring);
  const hold = Math.round(seconds * rate), attack = Math.round(rate * 0.003), fall = Math.pow(10, -30 / 20 / (release * rate));
  const last = Math.min(count, Math.round(rate * 0.01));
  let index = ((Math.round(at * rate) % ring) + ring) % ring, position = info.start, fade = 1, smoothL = 0, smoothR = 0;
  const slope = hold > 0 ? (gainEnd - gain) / hold : 0;
  for (let i = 0; i < count; i++) {
    const n = Math.floor(position), x = position - n;
    let volume = (i < hold ? gain + slope * i : gainEnd) * sound.gain;
    if (i < attack) volume *= i / attack;
    if (i >= hold) { fade *= fall; volume *= fade; }
    if (i > count - last) volume *= (count - i) / last;
    const l = cubic(left, n, x), r = right === left ? l : cubic(right, n, x);
    smoothL += dull * (l - smoothL); smoothR += dull * (r - smoothR);
    out[0][index] += smoothL * volume; out[1][index] += smoothR * volume;
    if (++index === ring) index = 0;
    position += step;
  }
}

function cubic(s, n, x) {
  const a = n > 0 ? s[n - 1] : 0, b = s[n], c = s[n + 1], d = s[n + 2];
  return b + 0.5 * x * (c - a + x * (2 * a - 5 * b + 4 * c - d + x * (3 * (b - c) + d - a)));
}

// Una parte intera: le sue note, con le piccole imprecisioni di chi suona, su un anello di `frames` campioni.
export async function playPart(part, notes, times, instruments, dice, frames, rate) {
  const out = [new Float32Array(frames), new Float32Array(frames)], long = instruments[part.strumento], brief = part.breve && instruments[part.breve];
  const report = { notes: 0, far: 0, clipped: 0 };
  // Ogni parte ha il suo modo di stare sul tempo: un poco avanti o un poco indietro, sempre uguale.
  const lean = dice.gauss(0.002);
  for (const note of notes) {
    const tool = brief && note.short ? brief : long, start = times[note.at], end = times[note.at + note.steps];
    const force = Math.max(0.08, Math.min(1.05, note.force + dice.gauss(0.028))), forceEnd = Math.max(0.08, Math.min(1.05, note.forceEnd));
    const sample = tool.pick(note.midi, force, dice), sound = await tool.load(sample);
    const semitones = note.midi === null || sample.midi === null ? 0 : note.midi - sample.midi;
    report.notes++;
    if (Math.abs(semitones) > Math.abs(report.far)) { report.far = semitones; report.at = `${note.section} ${note.midi}`; }
    let seconds = (end - start) * note.hold, at = start + lean + dice.gauss(0.005);
    if (tool.kind === 'tenuto') { seconds *= note.short ? 0.55 : 0.99; at -= Math.min(0.07, sound.info.rise * 0.7); seconds += Math.min(0.07, sound.info.rise * 0.7); }
    if (tool.kind === 'breve') seconds = Math.max(seconds, 0.45);
    if (part.strappo && note.of) at += note.rank * part.strappo / 1000;
    // Un crescendo di piatto finisce, non comincia, sul tempo scritto.
    if (part.arrivo) { at = end - (sound.info.peakAt - sound.info.start) / sound.rate; seconds = end - at; }
    const loud = f => db((f - 1) * tool.tool.escursione * DEPTH + (part.volume || 0) + note.db);
    addVoice(out, rate, sound, {
      at, seconds, semitones, cents: dice.gauss(note.midi === null ? 12 : 2.5), gain: loud(force), gainEnd: loud(tool.kind === 'tenuto' ? forceEnd : force),
      release: tool.tool.rilascio / 1000, body: tool.kind === 'tenuto',
      // Piano è anche più scuro, non solo più basso: un filtro dolce dove manca un campione suonato piano.
      dull: tool.layers.length > 1 ? 1 : Math.min(1, 0.3 + 0.95 * force),
    });
  }
  return { sound: out, report };
}

export async function openInstruments(names, book, list) {
  const out = {};
  for (const name of names) {
    const tool = book.strumenti[name];
    if (!tool) throw new Error(`strumento sconosciuto: ${name}`);
    out[name] = new Instrument(name, tool, list.campioni[tool.fonte]);
  }
  return out;
}
