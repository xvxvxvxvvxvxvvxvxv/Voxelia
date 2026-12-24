// Un suono di combattimento: strati (registrazioni libere, strumenti, un soffio o un tono sintetico) messi insieme secondo la sua ricetta.
// Ogni variante pesca registrazioni diverse e cambia di poco altezza, attesa e forza: la stessa ricetta non dà mai due volte lo stesso colpo.
import { seeded } from './caso.mjs';
import { biquad, filterChain } from './filtri.mjs';
import { readWav } from './wav.mjs';
import { decodeOgg } from './ogg.mjs';
import { listZip, readZip } from './zip.mjs';
import { impulse } from './stanza.mjs';
import { addVoice, analyse, midiToHz, openInstruments } from './campionatore.mjs';
import { convolve } from './fft.mjs';
import { limiterGain } from './mixer.mjs';
import { momentaryMax, peakCurve } from './volume.mjs';
import { readStored } from '../campioni.mjs';

export const RATE = 44100, CEILING = -1.6;
const db = value => Math.pow(10, value / 20);

// Le registrazioni dei pacchetti, aperte una volta sola.
export async function openPacks(book, list) {
  const packs = {}, cache = new Map();
  for (const name of Object.keys(book.pacchetti)) { const bytes = await readStored('pacchetti', list.pacchetti[name].sha256); packs[name] = { bytes, index: listZip(bytes) }; }
  return async (pack, file) => {
    const key = `${pack}/${file}`;
    if (!cache.has(key)) {
      const p = packs[pack];
      if (!p) throw new Error(`pacchetto sconosciuto: ${pack}`);
      const raw = readZip(p.bytes, file, p.index), { channels, rate } = /\.wav$/i.test(file) ? readWav(raw) : await decodeOgg(raw);
      const info = analyse(channels, rate, 'percosso');
      cache.set(key, { channels, rate, info, cents: 0, gain: db(-20 - info.level) });
    }
    return cache.get(key);
  };
}

// Un valore che si muove fra i punti dati, uguali nel tempo; `curve` fa girare le frequenze come le sente l'orecchio.
const glide = (points, x) => { const at = x * (points.length - 1), i = Math.min(points.length - 2, Math.floor(at)); return points.length === 1 ? points[0] : points[i] * Math.pow(points[i + 1] / points[i], at - i); };

// Inviluppo: salita, tenuta, discesa, in millisecondi. La salita è dolce, la discesa si spegne come un suono vero.
function shape([up, hold, down], i) {
  const t = i / RATE * 1000;
  if (t < up) return Math.pow(Math.sin(t / up * Math.PI / 2), 2);
  return t < up + hold ? 1 : Math.pow(10, -3 * (t - up - hold) / down);
}

function synth(layer, dice, bend) {
  const env = layer.inviluppo, length = Math.round((env[0] + env[1] + env[2]) * RATE / 1000), out = new Float32Array(length);
  if (layer.sintesi === 'soffio') {
    // Rumore dentro una banda che si sposta: è l'aria mossa da una lama o da un corpo.
    let x1 = 0, x2 = 0, y1 = 0, y2 = 0, c = null;
    for (let i = 0; i < length; i++) {
      if (i % 32 === 0) c = biquad('passabanda', RATE, glide(layer.hz, i / length) * bend, 0, layer.q || 1.2);
      const x = dice() * 2 - 1, y = c[0] * x + c[1] * x1 + c[2] * x2 - c[3] * y1 - c[4] * y2;
      x2 = x1; x1 = x; y2 = y1; y1 = y;
      out[i] = y * shape(env, i);
    }
  } else if (layer.sintesi === 'tono') {
    const parts = layer.armoniche || [1], phase = parts.map(() => dice() * 6.283);
    for (let i = 0; i < length; i++) {
      const hz = glide(layer.hz, i / length) * bend, tremble = layer.tremito ? 1 + layer.tremito * Math.sin(i / RATE * 2 * Math.PI * 27) : 1;
      let sum = 0;
      parts.forEach((v, h) => { phase[h] += 2 * Math.PI * hz * tremble * (h + 1) / RATE; sum += v * Math.sin(phase[h]) * (h ? Math.exp(-h * i / RATE * 4) : 1); });
      out[i] = sum * shape(env, i);
    }
  } else throw new Error(`sintesi sconosciuta: ${layer.sintesi}`);
  const info = analyse([out], RATE, 'percosso');
  return { channels: [out], rate: RATE, info: { ...info, start: 0 }, cents: 0, gain: db(-20 - info.level) };
}

export async function renderSound(name, recipe, variant, openFile, book, list) {
  const dice = seeded(`${name} ${variant}`), frames = Math.round(RATE * recipe.durata), mix = [new Float32Array(frames), new Float32Array(frames)];
  for (const layer of recipe.strati) {
    const bend = dice.between(-1, 1) * (layer.caso ?? 0.8), one = [new Float32Array(frames), new Float32Array(frames)];
    let sound, semitones = (layer.semitoni || 0) + bend;
    if (layer.file) {
      // Le varianti girano le registrazioni in ordine: finché bastano, due varianti non hanno la stessa.
      sound = await openFile(layer.da, layer.file[(variant + (layer.giro || 0)) % layer.file.length]);
    } else if (layer.strumento) {
      const tool = (await openInstruments([layer.strumento], book, list))[layer.strumento], sample = tool.pick(layer.nota ?? null, layer.forza ?? 0.8, dice);
      sound = await tool.load(sample);
      if (layer.nota) semitones += layer.nota - sample.midi;
    } else {
      sound = synth(layer, dice, Math.pow(2, semitones / 12));
      semitones = 0;
    }
    let at = Math.max(0, (layer.ritardo || 0) + dice.between(-1, 1) * (layer.attesa || 0)) / 1000;
    // `picco`: il momento più forte del suono cade lì, non il suo inizio. Un fendente fischia prima di arrivare.
    if (layer.picco !== undefined) at = Math.max(0, layer.picco / 1000 - (sound.info.peakAt - sound.info.start) / sound.rate / Math.pow(2, semitones / 12));
    const seconds = Math.min(layer.tieni ? layer.tieni / 1000 : frames / RATE, frames / RATE - at);
    if (seconds <= 0) throw new Error(`${name}: uno strato comincia dopo la fine`);
    const linear = db((layer.db || 0) + dice.between(-1, 1) * (layer.casoDb ?? 1));
    addVoice(one, RATE, sound, { at, seconds: Math.max(0.01, seconds), semitones, gain: linear, release: (layer.rilascio || 60) / 1000 });
    const shaped = filterChain(one, layer.eq, RATE);
    for (const c of [0, 1]) for (let i = 0; i < frames; i++) mix[c][i] += shaped[c][i];
  }
  // Un canale solo: la posizione la dà il gioco, e uno stereo già largo la confonderebbe.
  let mono = mix[0].map((v, i) => (v + mix[1][i]) / 2);
  if (recipe.stanza) { const wet = convolve(mono, impulse(recipe.stanza, RATE)[0]); mono = mono.map((v, i) => v + wet[i] * db(recipe.riverbero ?? -14)); }
  const [passes] = filterChain([mono], [['passaalto', 35], ...(recipe.eq || [])], RATE);
  mono = passes;
  // Si taglia dove non si sente più, con una dissolvenza corta.
  const loudest = mono.reduce((a, v) => Math.max(a, Math.abs(v)), 0);
  let end = frames - 1;
  while (end > 0 && Math.abs(mono[end]) < loudest * 0.0015) end--;
  mono = mono.slice(0, Math.min(frames, end + Math.round(RATE * 0.01)));
  const fade = Math.min(mono.length, Math.round(RATE * 0.03));
  for (let i = 0; i < fade; i++) mono[mono.length - 1 - i] *= i / fade;
  // Volume del momento più forte, con le varianti più lontane di poco: poi il limitatore, e daccapo finché il volume torna, perché il limitatore abbassa.
  const wanted = recipe.volume + dice.between(-1, 1) * (recipe.casoVolume ?? 0.6);
  let least = 1;
  for (let turn = 0; turn < 10; turn++) {
    const miss = wanted - momentaryMax([mono], RATE);
    if (turn && Math.abs(miss) < 0.2) break;
    const gain = db(miss);
    mono = mono.map(v => v * gain);
    const hold = limiterGain(peakCurve(mono), db(CEILING), RATE, 0.0015, 0.05);
    least = Math.min(least, hold.reduce((a, b) => Math.min(a, b), 1));
    mono = mono.map((v, i) => v * hold[i]);
  }
  return { sound: mono, reduction: 20 * Math.log10(least) };
}

export { midiToHz };
