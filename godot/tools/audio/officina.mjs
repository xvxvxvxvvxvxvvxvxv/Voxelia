// Il lavoro di rifai.mjs: resa, codifica, misura sui file finiti, catalogo per il gioco e tabelle per chi legge.
import { mkdir, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { GODOT, ensureSamples, instruments, recipes, sampleList, scores } from './campioni.mjs';
import { RATE, renderTrack, seam, songInSound } from './motore/brano.mjs';
import { openPacks, renderSound } from './motore/suoni.mjs';
import { decodeOgg, encodeOgg } from './motore/ogg.mjs';
import { fromDb, sum } from './motore/mixer.mjs';
import { loudness, momentaryMax, range, truePeak } from './motore/volume.mjs';
import { spectrum } from './motore/fft.mjs';
import { readScore } from './motore/partitura.mjs';
import { writeTables } from './tabelle.mjs';

const AUDIO = path.join(GODOT, 'audio'), CATALOG = path.join(AUDIO, 'catalogo.json');
const MUSIC_QUALITY = 5, SOUND_QUALITY = 5;
const round = (v, digits = 2) => Number(v.toFixed(digits));
const seconds = from => `${((Date.now() - from) / 1000).toFixed(1)} s`;
const load = async file => { const bytes = await readFile(path.join(GODOT, file)); return { ...await decodeOgg(bytes), bytes: bytes.length, sha256: createHash('sha256').update(bytes).digest('hex') }; };

export async function build({ only = null, original = false, measureOnly = false } = {}) {
  const songs = await scores(), book = await recipes(), wanted = name => !only || only.includes(name);
  const unknown = (only || []).filter(n => !songs[n] && !book.suoni[n]);
  if (unknown.length) throw new Error(`non conosco: ${unknown.join(', ')}`);
  const catalog = existsSync(CATALOG) ? JSON.parse(await readFile(CATALOG, 'utf8')) : { brani: {}, suoni: {}, originale: { brani: {}, suoni: {} } };
  for (const folder of ['musica', 'suoni']) await mkdir(path.join(AUDIO, folder), { recursive: true });
  let tools = null, list = null;
  if (!measureOnly) { await ensureSamples(); tools = await instruments(); list = await sampleList(); }

  for (const [id, score] of Object.entries(songs)) {
    if (!wanted(id)) continue;
    const begun = Date.now();
    if (!measureOnly) await makeTrack(id, score, tools, list, catalog);
    await measureTrack(id, score, catalog.brani[id]);
    console.log(`✓ ${id} (${seconds(begun)}): ${Object.entries(catalog.brani[id].stati).map(([s, v]) => `${s} ${v.misure.lufs} LUFS, picco ${v.misure.picco} dBTP`).join(' · ')}`);
  }
  const openFile = measureOnly ? null : await openPacks(book, list);
  for (const [name, recipe] of Object.entries(book.suoni)) {
    if (!wanted(name)) continue;
    if (!measureOnly) await makeSound(name, recipe, openFile, tools, list, catalog);
    // Come il gioco lo fa variare: tutto dalla ricetta. I suoni che danno un'informazione tengono l'altezza ferma.
    Object.assign(catalog.suoni[name], { altezza: recipe.altezza ?? 0.035, volume: recipe.casoVolume ?? 0.8, voci: recipe.voci ?? 4 });
    await measureSound(catalog.suoni[name]);
    const m = catalog.suoni[name].misure;
    console.log(`✓ ${name}: ${catalog.suoni[name].file.length} varianti, ${m.lufs[0]}…${m.lufs[1]} LUFS, picco ${m.picco} dBTP`);
  }
  for (const [name] of Object.entries(catalog.brani)) if (!songs[name]) delete catalog.brani[name];
  for (const [name] of Object.entries(catalog.suoni)) if (!book.suoni[name]) delete catalog.suoni[name];

  if (original) {
    const { recordOriginal } = await import('./originale/registra.mjs'), moments = {};
    for (const [name, recipe] of Object.entries(book.suoni)) if (wanted(name) && recipe.originale) moments[recipe.originale] = Math.max(moments[recipe.originale] ?? -99, recipe.volume);
    const made = await recordOriginal(moments, only && Object.keys(songs).filter(wanted));
    Object.assign(catalog.originale.brani, made.brani);
    Object.assign(catalog.originale.suoni, made.suoni);
  }
  await writeFile(CATALOG, pretty(catalog));
  await writeTables(catalog, path.join(GODOT, 'docs/AUDIO.md'));
}

async function makeTrack(id, score, tools, list, catalog) {
  const track = await renderTrack(id, score, tools, list), folder = path.join(AUDIO, 'musica');
  for (const old of await readdir(folder)) if (old.startsWith(`${id}_`) && old.endsWith('.ogg')) await rm(path.join(folder, old));
  const files = {};
  for (const [layer, sound] of Object.entries(track.layers)) {
    files[layer] = `audio/musica/${id}_${layer}.ogg`;
    await writeFile(path.join(GODOT, files[layer]), await encodeOgg(sound, RATE, MUSIC_QUALITY));
  }
  catalog.brani[id] = {
    titolo: score.titolo, bpm: score.bpm, campioni: track.frames, strati: files, battute: track.bars.map(t => round(t, 4)),
    stati: Object.fromEntries(Object.entries(score.stati).map(([s, v]) => [s, { strati: v.strati, db: round(track.stateDb[s]) }])),
    originale: `audio/originale/musica/${id}.ogg`, limitatore: round(track.reduction),
  };
}

// Le misure si prendono dal file scritto, riaperto: è quello che si sente, non quello che c'era prima della codifica.
async function measureTrack(id, score, entry) {
  const layers = {}, { parts, times } = readScore(score);
  entry.sha256 = {}; entry.byte = 0;
  for (const [layer, file] of Object.entries(entry.strati)) {
    const sound = await load(file);
    if (sound.channels[0].length !== entry.campioni) throw new Error(`${file}: ${sound.channels[0].length} campioni invece di ${entry.campioni}: gli strati non starebbero insieme`);
    layers[layer] = sound.channels.map(c => Float32Array.from(c));
    entry.sha256[layer] = sound.sha256; entry.byte += sound.bytes;
  }
  const melody = shift => Object.fromEntries(Object.entries(parts).map(([n, notes]) => [n, notes.filter(note => note.song).map(note => ({ ...note, midi: note.midi + shift }))]));
  const singing = melody(0), wrong = melody(1);
  for (const state of Object.values(entry.stati)) {
    const mix = sum(state.strati.map(l => layers[l])), k = fromDb(state.db);
    for (const c of mix) for (let i = 0; i < c.length; i++) c[i] *= k;
    // Il controllo: le stesse note un semitono sopra. Se se ne trovassero altrettante, la misura non direbbe niente.
    const song = songInSound(mix, { singing, times }, RATE), control = songInSound(mix, { singing: wrong, times }, RATE);
    state.misure = {
      lufs: round(loudness(mix, RATE, true)), picco: round(truePeak(mix, true)), escursione: round(range(mix, RATE, true), 1), giunzione: round(seam(mix)),
      tagliati: mix.reduce((a, c) => a + c.reduce((n, v) => n + (Math.abs(v) >= 0.9999 ? 1 : 0), 0), 0), canto: [song.heard, song.checked], controllo: control.heard,
    };
  }
}

async function makeSound(name, recipe, openFile, tools, list, catalog) {
  const folder = path.join(AUDIO, 'suoni'), files = [];
  for (const old of await readdir(folder)) if (new RegExp(`^${name}_\\d+\\.ogg$`).test(old)) await rm(path.join(folder, old));
  let least = 0;
  for (let v = 0; v < recipe.varianti; v++) {
    const { sound, reduction } = await renderSound(name, recipe, v, openFile, tools, list);
    files.push(`audio/suoni/${name}_${v + 1}.ogg`);
    least = Math.min(least, reduction);
    await writeFile(path.join(GODOT, files[v]), await encodeOgg([sound], RATE, SOUND_QUALITY));
  }
  catalog.suoni[name] = { evento: recipe.evento, file: files, originale: recipe.originale ? `audio/originale/suoni/${recipe.originale}.ogg` : '', limitatore: round(least) };
}

async function measureSound(entry) {
  const each = [];
  entry.sha256 = []; entry.byte = 0;
  for (const file of entry.file) {
    const { channels, rate, bytes, sha256 } = await load(file), x = channels[0];
    let peakAt = 0, clipped = 0;
    for (let i = 0; i < x.length; i++) { if (Math.abs(x[i]) > Math.abs(x[peakAt])) peakAt = i; if (Math.abs(x[i]) >= 0.9999) clipped++; }
    // Dove sta il peso del suono, dal grave all'acuto: serve a vedere che i tre avvisi non si somiglino.
    const m = spectrum(x, 0, 32768);
    let up = 0, down = 0;
    m.forEach((v, i) => { up += v * v * i; down += v * v; });
    each.push({ lufs: momentaryMax([x], rate), picco: truePeak([x]), secondi: x.length / rate, attacco: peakAt / rate * 1000, centro: up / down * rate / 32768, clipped });
    entry.sha256.push(sha256); entry.byte += bytes;
  }
  const span = (key, digits) => [Math.min(...each.map(e => e[key])), Math.max(...each.map(e => e[key]))].map(v => round(v, digits));
  entry.misure = { lufs: span('lufs', 1), picco: span('picco', 2)[1], secondi: span('secondi', 2), attacco: span('attacco', 0), centro: span('centro', 0), tagliati: each.reduce((a, e) => a + e.clipped, 0) };
}

// JSON leggibile: gli elenchi di numeri e di testi stanno su una riga.
function pretty(value) {
  return JSON.stringify(value, null, '\t').replace(/\[\s+([^[\]{}]*?)\s+\]/g, (_, inside) => `[${inside.split(/,\s+/).join(', ')}]`) + '\n';
}
