// Le tabelle delle misure dentro docs/AUDIO.md, fra due segni. Il resto del documento è scritto a mano e non si tocca.
import { existsSync } from 'node:fs';
import { readFile, writeFile } from 'node:fs/promises';

const comma = v => String(v).replace('.', ',').replace('-', '−'), span = ([a, b]) => a === b ? comma(a) : `${comma(a)}…${comma(b)}`;

export function tables(catalog) {
  const songs = ['| Brano | Stato | Strati | Durata | LUFS | Picco (dBTP) | Escursione (LU) | Giunzione | Tagliati | Note del canto trovate | Le stesse, un semitono sopra |', '|---|---|---|---|---|---|---|---|---|---|---|'];
  for (const [id, b] of Object.entries(catalog.brani)) for (const [state, v] of Object.entries(b.stati)) {
    const m = v.misure;
    songs.push(`| ${id} | ${state} | ${v.strati.join(' + ')} | ${comma((b.campioni / 44100).toFixed(1))} s | ${comma(m.lufs)} | ${comma(m.picco)} | ${comma(m.escursione)} | ${comma(m.giunzione)} | ${m.tagliati} | ${m.canto[0]} su ${m.canto[1]} | ${m.controllo} |`);
  }
  const sounds = ['| Suono | Evento | Varianti | Durata (s) | Momento più forte (LUFS) | Picco (dBTP) | Colpo a (ms) | Centro dello spettro (Hz) | Tagliati |', '|---|---|---|---|---|---|---|---|---|'];
  for (const [name, s] of Object.entries(catalog.suoni)) {
    const m = s.misure;
    sounds.push(`| \`${name}\` | ${s.evento} | ${s.file.length} | ${span(m.secondi)} | ${span(m.lufs)} | ${comma(m.picco)} | ${span(m.attacco)} | ${span(m.centro)} | ${m.tagliati} |`);
  }
  const old = ['| Registrazione | Durata (s) | Volume vero (LUFS) | Alzata di (dB) |', '|---|---|---|---|'];
  for (const [kind, all] of Object.entries(catalog.originale)) for (const [name, o] of Object.entries(all)) old.push(`| ${kind === 'brani' ? 'brano' : 'suono'} \`${name}\` | ${comma(o.secondi.toFixed(2))} | ${comma(o.lufsVero.toFixed(1))} | ${comma(o.spostato.toFixed(1))} |`);
  const size = [...Object.values(catalog.brani), ...Object.values(catalog.suoni)].reduce((a, e) => a + e.byte, 0);
  return `### Brani\n\n${songs.join('\n')}\n\n### Suoni\n\n${sounds.join('\n')}\n\n### Originale registrato\n\n${old.join('\n')}\n\nFile nuovi: ${comma((size / 1e6).toFixed(1))} MB.`;
}

export async function writeTables(catalog, file) {
  if (!existsSync(file)) return;
  const text = await readFile(file, 'utf8'), from = '<!-- misure: inizio -->', to = '<!-- misure: fine -->', a = text.indexOf(from), b = text.indexOf(to);
  if (a < 0 || b < a) throw new Error(`in ${file} mancano i segni delle misure`);
  await writeFile(file, `${text.slice(0, a + from.length)}\n${tables(catalog)}\n${text.slice(b)}`);
}
