// Legge i JSON di godot/data e scioglie i segni speciali scritti dall'estrattore. Lo usa la prova; è anche la
// descrizione più breve del formato.
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';

export const DATA = join(PROJECT, 'data');
const cache = new Map();

export function readJson(path) {
  if (!cache.has(path)) cache.set(path, JSON.parse(readFileSync(join(DATA, path), 'utf8')));
  return cache.get(path);
}

export const list = folder => existsSync(join(DATA, folder)) ? readdirSync(join(DATA, folder)).filter(f => f.endsWith('.json')).map(f => f.slice(0, -5)) : [];

export function model(id) {
  const file = readJson(`models/${id.split('/')[0]}.json`);
  if (!file[id]) throw new Error(`manca il modello ${id}`);
  return file[id];
}

const blockText = b => [b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7] ?? 1, b[8] ?? 0].join(' ');

// Le stesse righe «percorso = valore» che Conta.lines legge dal gioco.
export function lines(name, value) {
  const out = [];
  const walk = (v, path) => {
    if (v === null || v === undefined) return out.push(path + ' = ∅');
    if (typeof v !== 'object') return out.push(path + ' = ' + JSON.stringify(v));
    if ('$code' in v) return out.push(path + ' = ƒ');
    if ('$regex' in v) return out.push(`${path} = /${v.$regex}/${v.flags}`);
    if ('$set' in v) return v.$set.forEach((x, i) => walk(x, `${path}{${i}}`));
    if ('$map' in v) return v.$map.forEach(([k, x]) => walk(x, `${path}{${k}}`));
    if ('$model' in v) {
      const m = model(v.$model);
      m.blocks.forEach((b, i) => out.push(`${path}[${i}] = ${blockText(b)}`));
      for (const g in m.groups || {}) out.push(`${path}.g.${g} = ${m.groups[g].join()}`);
      for (const [p, k] of [['kind', 'kind'], ['an', 'gesture'], ['fem', 'female'], ['top', 'top']]) if (m[k] != null) out.push(`${path}.${p} = ${JSON.stringify(m[k])}`);
      return;
    }
    if ('$list' in v) {
      v.$list.forEach((x, i) => walk(x, `${path}[${i}]`));
      for (const k in v.$props) walk(v.$props[k], `${path}.${k}`);
      return;
    }
    if (Array.isArray(v)) { v.forEach((x, i) => walk(x, `${path}[${i}]`)); if (!v.length) out.push(path + ' = []'); return }
    for (const k of Object.keys(v)) walk(v[k], `${path}.${k}`);
    if (!Object.keys(v).length) out.push(path + ' = {}');
  };
  walk(value, name);
  return out;
}

// Un file .po, quanto basta per i nostri: msgid e msgstr, su una o più righe.
export function readPo(text) {
  const entries = new Map();
  let key = null, value = null, target = null;
  const flush = () => { if (key) entries.set(key, value); key = value = target = null };
  for (const line of text.split('\n')) {
    let m;
    if ((m = line.match(/^msgid (".*")$/))) { flush(); key = JSON.parse(m[1]); target = 'key' }
    else if ((m = line.match(/^msgstr (".*")$/))) { value = JSON.parse(m[1]); target = 'value' }
    else if ((m = line.match(/^(".*")$/))) { if (target === 'key') key += JSON.parse(m[1]); else value += JSON.parse(m[1]) }
  }
  flush();
  return entries;
}

// Le strisce «quanti, che cosa» delle mappe di geometria tornano un elenco, una voce per casella.
export function unroll(runs) {
  const out = [];
  for (let i = 0; i < runs.length; i += 2) for (let n = 0; n < runs[i]; n++) out.push(runs[i + 1]);
  return out;
}
