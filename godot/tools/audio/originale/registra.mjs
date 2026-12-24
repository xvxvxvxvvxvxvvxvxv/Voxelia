// Registra l'originale dal gioco vero, per il confronto: apre voxelia.html in un browser nascosto e fa suonare il suo codice.
// Il suono è quello; cambia solo il volume, portato allo stesso livello del remake (a volumi diversi vince sempre il più forte).
import { mkdir, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { openBrowser, openGame } from '../../estrai/gioco.mjs';
import { GODOT, scores } from '../campioni.mjs';
import { encodeOgg } from '../motore/ogg.mjs';
import { loudness, momentaryMax, truePeak } from '../motore/volume.mjs';

const PAGE = fileURLToPath(new URL('pagina.js', import.meta.url)), PIECE = 1 << 20;

async function fetchSound(page, length, from = 0) {
  const channels = [new Float32Array(length), new Float32Array(length)];
  for (const c of [0, 1]) for (let at = 0; at < length; at += PIECE) {
    const count = Math.min(PIECE, length - at), bytes = Buffer.from(await page.evaluate(([c, a, n]) => REG.piece(c, a, n), [c, from + at, count]), 'base64');
    channels[c].set(new Float32Array(bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.length)), at);
  }
  return channels;
}

function setVolume(channels, now, wanted, ring) {
  const gain = Math.min(wanted - now, -1.3 - truePeak(channels, ring)), k = Math.pow(10, gain / 20);
  for (const c of channels) for (let i = 0; i < c.length; i++) c[i] *= k;
  return gain;
}

// Toglie il silenzio prima e dopo un suono.
function trim(channels, rate) {
  const loud = i => Math.max(Math.abs(channels[0][i]), Math.abs(channels[1][i]));
  let from = 0, to = channels[0].length - 1;
  while (from < to && loud(from) < 1e-4) from++;
  while (to > from && loud(to) < 1e-4) to--;
  if (from >= to) return null;
  return channels.map(c => c.slice(Math.max(0, from - Math.round(rate * 0.005)), to + Math.round(rate * 0.02)));
}

// `moments`: nome del momento e volume a cui portarlo. Restituisce quello che ha scritto.
export async function recordOriginal(moments, songsWanted = null) {
  const folder = path.join(GODOT, 'audio/originale'), out = { brani: {}, suoni: {} }, browser = await openBrowser();
  await mkdir(path.join(folder, 'musica'), { recursive: true });
  await mkdir(path.join(folder, 'suoni'), { recursive: true });
  try {
    const { page, problems } = await openGame(browser, { scripts: [PAGE] });
    for (const [id, score] of Object.entries(await scores())) {
      if (songsWanted && !songsWanted.includes(id)) continue;
      const info = await page.evaluate(name => REG.song(name), score.originale), sound = await fetchSound(page, info.count, info.from);
      const raw = loudness(sound, info.rate, true), gain = setVolume(sound, raw, -16, true);
      await writeFile(path.join(folder, 'musica', `${id}.ogg`), await encodeOgg(sound, info.rate, 4));
      out.brani[id] = { secondi: info.count / info.rate, lufsVero: raw, spostato: gain };
    }
    for (const [name, wanted] of Object.entries(moments)) {
      const info = await page.evaluate(n => REG.moment(MOMENTI[n](), 1.6), name), sound = trim(await fetchSound(page, info.length), info.rate);
      if (!sound) throw new Error(`l'originale non suona in: ${name}`);
      const raw = momentaryMax(sound, info.rate), gain = setVolume(sound, raw, wanted, false);
      await writeFile(path.join(folder, 'suoni', `${name}.ogg`), await encodeOgg(sound, info.rate, 4));
      out.suoni[name] = { secondi: sound[0].length / info.rate, lufsVero: raw, spostato: gain };
    }
    if (problems.length) throw new Error([...new Set(problems)].slice(0, 5).join('\n'));
    return out;
  } finally {
    await browser.close();
  }
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const guard = setTimeout(() => { console.error('la registrazione non finisce'); process.exit(2); }, 240000);
  const names = process.argv.slice(2);
  console.log(await recordOriginal(Object.fromEntries((names.length ? names : ['fendente', 'fendente_pesante', 'colpo', 'critico', 'colpo_caricato', 'affondo', 'capriola', 'avviso_nemico', 'schivata_perfetta', 'colpo_perfetto', 'parata', 'eroe_colpito', 'pozione', 'morte_nemico', 'arco', 'magia']).map(n => [n, -18])), names.length ? [] : null));
  clearTimeout(guard);
}
