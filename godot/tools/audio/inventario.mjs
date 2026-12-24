#!/usr/bin/env node
// Dove suona l'originale: cerca in src/ ogni chiamata ai suoi strumenti e la unisce agli eventi scritti in inventario.txt.
//   node godot/tools/audio/inventario.mjs        riscrive la tabella dentro docs/AUDIO.md
// «sfx» non c'è apposta: nell'originale sono le particelle.
import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url)), godot = path.resolve(here, '../..');
export const SRC = path.resolve(godot, '../src'), DOCUMENT = path.join(godot, 'docs/AUDIO.md');
const TOOLS = ['tone', 'jingle', 'whoosh', 'note', 'nz', 'ins', 'kick', 'drm', 'music', 'vtone', 'voice', 'scream', 'vvBell', 'fVworp', 'edBeep'];
const CALL = new RegExp(`(?<![\\w.$])(${TOOLS.join('|')})\\(`, 'g');
const NAME = /(?:function\s+([\w$]+)\s*\(|(?:const|let|var)\s+([\w$]+)\s*=\s*(?:async\s*)?(?:function|\([^)]*\)\s*=>|\w+\s*=>)|^([\w$.]+)\s*=\s*(?:function|\([^)]*\)\s*=>))/g;
// Che cosa c'è già nel remake per ogni gruppo. Un gruppo senza niente manca del tutto.
export const GROUPS = {
  musica: 'rifatti 3 brani su 112', motore: 'sostituito da tools/audio e dai file', combattimento: null, boss: 'manca (c\'è solo la musica a fasi di Grugnak)',
  ricompensa: 'manca', interfaccia: 'manca', rifiuto: 'manca', moneta: 'manca', lettura: 'manca', mistero: 'manca', raccolta: 'manca', mondo: 'manca', voce: 'manca',
  bestie: 'manca', pesca: 'manca', guerra: 'manca', enigmi: 'manca', mestieri: 'manca', tempo: 'manca', rete: 'manca', studio: 'manca', 'non suona': '—',
};

export function scan(root = SRC) {
  const found = [], walk = dir => readdirSync(dir, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(path.join(dir, e.name)) : e.name.endsWith('.js') ? [path.join(dir, e.name)] : []);
  for (const file of walk(root)) {
    const lines = readFileSync(file, 'utf8').split(/\r?\n/), groups = new Map();
    lines.forEach((line, i) => {
      const calls = [...line.matchAll(CALL)].filter(m => !/function\s*$/.test(line.slice(0, m.index)));
      if (!calls.length) return;
      let name = '';
      for (let j = i; j >= 0 && !name; j--) {
        const last = [...(j === i ? line.slice(0, calls[0].index) : lines[j]).matchAll(NAME)].at(-1);
        if (last) name = last[1] || last[2] || last[3];
      }
      name ||= '(file)';
      if (!groups.has(name)) groups.set(name, { file: path.relative(root, file).replaceAll('\\', '/'), name, lines: [], calls: {} });
      const group = groups.get(name);
      group.lines.push(i + 1);
      for (const m of calls) group.calls[m[1]] = (group.calls[m[1]] || 0) + 1;
    });
    found.push(...groups.values());
  }
  return found;
}

export function events(text = readFileSync(path.join(here, 'inventario.txt'), 'utf8')) {
  const list = new Map();
  let file = '';
  for (const line of text.split(/\r?\n/)) {
    if (line.startsWith('## ')) { file = line.slice(3).trim(); continue; }
    if (!line || line.startsWith('#')) continue;
    const [name, group, event] = line.split(' | '), sound = event.match(/ suona=(\w+)$/);
    const key = `${file} ${name}`;
    // Due funzioni con lo stesso nome nello stesso file: i loro eventi stanno insieme.
    const text2 = event.replace(/ suona=\w+$/, ''), old = list.get(key);
    if (old) old.event += '; ' + text2; else list.set(key, { group, event: text2, sound: sound?.[1] });
  }
  return list;
}

export function table(found = scan(), known = events()) {
  const rows = ['| Dove | Righe | Che cosa chiama | Evento | Gruppo | Nel remake |', '|---|---|---|---|---|---|'], totals = {};
  for (const f of found) {
    const e = known.get(`${f.file} ${f.name}`), n = Object.values(f.calls).reduce((a, b) => a + b, 0);
    if (!e) throw new Error(`manca l'evento di ${f.file} ${f.name}`);
    (totals[e.group] ||= { places: 0, calls: 0, done: 0 }).places++;
    totals[e.group].calls += n;
    if (e.sound) totals[e.group].done++;
    rows.push(`| \`${f.file}\` \`${f.name}\` | ${f.lines.join(', ')} | ${Object.entries(f.calls).map(([k, v]) => v > 1 ? `${k} ×${v}` : k).join(', ')} | ${e.event} | ${e.group} | ${e.sound ? `\`${e.sound}\`` : GROUPS[e.group] ?? 'manca'} |`);
  }
  const summary = ['| Gruppo | Funzioni | Chiamate | Nel remake |', '|---|---|---|---|'];
  for (const [group, t] of Object.entries(totals).sort((a, b) => b[1].calls - a[1].calls)) summary.push(`| ${group} | ${t.places} | ${t.calls} | ${GROUPS[group] ?? `${t.done} funzioni su ${t.places}`} |`);
  return { summary: summary.join('\n'), rows: rows.join('\n'), places: found.length, calls: found.reduce((a, f) => a + Object.values(f.calls).reduce((x, y) => x + y, 0), 0) };
}

export function between(text, name, body) {
  const from = `<!-- ${name}: inizio -->`, to = `<!-- ${name}: fine -->`, a = text.indexOf(from), b = text.indexOf(to);
  if (a < 0 || b < a) throw new Error(`mancano i segni «${name}»`);
  return `${text.slice(0, a + from.length)}\n${body}\n${text.slice(b)}`;
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const t = table();
  let text = readFileSync(DOCUMENT, 'utf8');
  text = between(text, 'riassunto', `${t.calls} chiamate in ${t.places} funzioni.\n\n${t.summary}`);
  writeFileSync(DOCUMENT, between(text, 'inventario', t.rows));
  console.log(`✓ inventario: ${t.calls} chiamate in ${t.places} funzioni`);
}
