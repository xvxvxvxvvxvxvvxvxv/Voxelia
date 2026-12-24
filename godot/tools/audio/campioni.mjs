// I campioni grezzi: quali servono, da dove si scaricano, come si controllano. Stanno in uscite/campioni/, fuori dal repository.
//   node campioni.mjs              scarica quelli che mancano, controllando grandezza e sha256
//   node campioni.mjs --aggiorna   dopo aver cambiato strumenti o spartiti: rifà campioni.json leggendo gli indici dei depositi
import { readFile, writeFile, mkdir, rename, readdir } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const HERE = path.dirname(fileURLToPath(import.meta.url));
export const GODOT = path.resolve(HERE, '../..');
export const STORE = path.join(GODOT, 'uscite/campioni');
const LIST = path.join(HERE, 'campioni.json');
const readJson = async file => JSON.parse(await readFile(file, 'utf8'));
const sha = bytes => createHash('sha256').update(bytes).digest('hex');

export const instruments = () => readJson(path.join(HERE, 'strumenti.json'));
export const recipes = () => readJson(path.join(HERE, 'suoni/suoni.json'));

export async function scores() {
  const folder = path.join(HERE, 'spartiti'), out = {};
  for (const file of (await readdir(folder)).filter(f => f.endsWith('.json')).sort()) out[path.basename(file, '.json')] = await readJson(path.join(folder, file));
  return out;
}

// Il nome sul disco non viene mai dal deposito: è l'impronta del contenuto, così un nome strano non può uscire dalla cartella.
const placeOf = (kind, hash) => path.join(STORE, kind, hash.slice(0, 2), hash);

async function download(url, size) {
  for (let turn = 1; ; turn++) {
    try {
      const reply = await fetch(url, { signal: AbortSignal.timeout(120000) });
      if (!reply.ok) throw new Error(`${reply.status} ${reply.statusText}`);
      const bytes = Buffer.from(await reply.arrayBuffer());
      if (size && bytes.length !== size) throw new Error(`${bytes.length} byte invece di ${size}`);
      return bytes;
    } catch (error) {
      if (turn === 4) throw new Error(`${url}: ${error.message}`);
      await new Promise(done => setTimeout(done, 1000 * turn));
    }
  }
}

async function store(kind, bytes) {
  const file = placeOf(kind, sha(bytes));
  await mkdir(path.dirname(file), { recursive: true });
  await writeFile(file + '.parte', bytes);
  await rename(file + '.parte', file);
}

async function many(jobs, width, run) {
  let next = 0, done = 0;
  await Promise.all(Array.from({ length: width }, async () => {
    while (next < jobs.length) {
      await run(jobs[next++]);
      if (++done % 100 === 0) console.log(`  ${done} di ${jobs.length}`);
    }
  }));
}

const rawUrl = (source, file) => `https://raw.githubusercontent.com/${source.deposito}/${source.versione}/${file.split('/').map(encodeURIComponent).join('/')}`;

// Scarica quello che manca e dà errore se un file non è quello annotato.
export async function ensureSamples() {
  const list = await readJson(LIST), { fonti } = await instruments();
  const jobs = [];
  for (const [source, files] of Object.entries(list.campioni)) for (const [file, [size, hash]] of Object.entries(files)) {
    if (!existsSync(placeOf('campioni', hash))) jobs.push({ kind: 'campioni', url: rawUrl(fonti[source], file), size, hash });
  }
  for (const pack of Object.values(list.pacchetti)) {
    if (!existsSync(placeOf('pacchetti', pack.sha256))) jobs.push({ kind: 'pacchetti', url: pack.indirizzo, size: pack.byte, hash: pack.sha256 });
  }
  if (!jobs.length) return;
  console.log(`Scarico ${jobs.length} file (${(jobs.reduce((a, j) => a + j.size, 0) / 1e6).toFixed(0)} MB) in uscite/campioni/`);
  await many(jobs, 12, async job => {
    const bytes = await download(job.url, job.size);
    if (sha(bytes) !== job.hash) throw new Error(`${job.url}: il contenuto è cambiato, non lo uso`);
    await store(job.kind, bytes);
  });
}

// Legge un campione già scaricato, ricontrollandolo.
export async function readStored(kind, hash) {
  const bytes = await readFile(placeOf(kind, hash));
  if (sha(bytes) !== hash) throw new Error(`campione rovinato: ${hash}`);
  return bytes;
}

export const sampleList = () => readJson(LIST);

// Gli strumenti nominati dagli spartiti e dalle ricette dei suoni: si scaricano solo questi.
export async function usedInstruments() {
  const used = new Set();
  for (const score of Object.values(await scores())) for (const part of Object.values(score.parti)) { used.add(part.strumento); if (part.breve) used.add(part.breve); }
  for (const recipe of Object.values((await recipes()).suoni)) for (const layer of recipe.strati) if (layer.strumento) used.add(layer.strumento);
  return used;
}

async function refresh() {
  const { fonti, strumenti } = await instruments();
  const list = existsSync(LIST) ? await readJson(LIST) : { campioni: {}, pacchetti: {} };
  const old = list.campioni;
  list.campioni = {};
  const jobs = [], used = await usedInstruments();
  for (const [id, source] of Object.entries(fonti)) {
    const cache = path.join(STORE, `${id}-${source.versione}.json`);
    if (!existsSync(cache)) {
      await mkdir(STORE, { recursive: true });
      await writeFile(cache, await download(`https://api.github.com/repos/${source.deposito}/git/trees/${source.versione}?recursive=1`));
    }
    const tree = (await readJson(cache)).tree.filter(f => f.type === 'blob' && f.path.endsWith('.wav'));
    const picked = list.campioni[id] = {};
    for (const name of used) {
      const tool = strumenti[name];
      if (!tool) throw new Error(`strumento sconosciuto: ${name}`);
      if (tool.fonte !== id) continue;
      const pattern = new RegExp(tool.file);
      const files = tree.filter(f => path.posix.dirname(f.path) === tool.cartella && pattern.test(path.posix.basename(f.path)));
      if (!files.length) throw new Error(`${name}: nessun campione in ${tool.cartella}`);
      for (const f of files) {
        picked[f.path] = old[id]?.[f.path] || null;
        if (!picked[f.path]) jobs.push({ source, picked, file: f.path, size: f.size });
      }
    }
  }
  console.log(`${jobs.length} campioni nuovi (${(jobs.reduce((a, j) => a + j.size, 0) / 1e6).toFixed(0)} MB)`);
  await many(jobs, 12, async ({ source, picked, file, size }) => {
    const bytes = await download(rawUrl(source, file), size);
    picked[file] = [size, sha(bytes)];
    await store('campioni', bytes);
  });
  for (const [name, pack] of Object.entries((await recipes()).pacchetti)) {
    const known = list.pacchetti[name];
    if (known && known.indirizzo === pack.indirizzo && existsSync(placeOf('pacchetti', known.sha256))) continue;
    const bytes = await download(pack.indirizzo);
    list.pacchetti[name] = { indirizzo: pack.indirizzo, byte: bytes.length, sha256: sha(bytes) };
    await store('pacchetti', bytes);
  }
  const sorted = o => Object.fromEntries(Object.entries(o).sort(([a], [b]) => a < b ? -1 : 1));
  for (const id in list.campioni) list.campioni[id] = sorted(list.campioni[id]);
  // Una riga per file: le differenze si leggono.
  const rows = o => Object.entries(o).map(([k, v]) => `      ${JSON.stringify(k)}: ${JSON.stringify(v)}`).join(',\n');
  await writeFile(LIST, `{\n  "_": "Scritto da campioni.mjs --aggiorna: per ogni file la grandezza in byte e lo sha256.",\n  "campioni": {\n${Object.entries(list.campioni).map(([k, v]) => `    ${JSON.stringify(k)}: {\n${rows(v)}\n    }`).join(',\n')}\n  },\n  "pacchetti": {\n${rows(sorted(list.pacchetti))}\n  }\n}\n`);
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  await (process.argv.includes('--aggiorna') ? refresh() : ensureSamples());
}
