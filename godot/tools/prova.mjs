#!/usr/bin/env node
// Tutte le prove del remake con un comando solo:
//   node godot/tools/prova.mjs                 tutto
//   node godot/tools/prova.mjs --solo=danni    solo le prove GDScript che contengono «danni» (più parole: --solo=danni,zaino)
//   node godot/tools/prova.mjs --veloce        salta la copia pulita
// Esce con 0 solo se è tutto a posto. Le parti indipendenti girano insieme.
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';
import { PROJECT, REPO, engineProblems, godot, godotBin, run, testGroups } from './comune/ambiente.mjs';

const args = process.argv.slice(2);
const only = (args.find(a => a.startsWith('--solo=')) || '').slice(7);
const fast = args.includes('--veloce');
const results = [];

function report(name, ok, msec, details = []) {
  results.push(ok);
  console.log(`${ok ? '✓' : '✗'} ${name} (${(msec / 1000).toFixed(1)} s)`);
  for (const line of details) console.log('    ' + line);
}

// Il progetto si importa senza errori né avvisi.
async function importProject() {
  const r = await godot(['--headless', '--path', PROJECT, '--import']);
  const problems = engineProblems(r.output);
  if (r.expired) problems.push('l\'importazione non finisce');
  if (r.code !== 0) problems.push(`codice d'uscita ${r.code}`);
  report('il progetto si importa', !problems.length, r.msec, problems);
  return !problems.length;
}

// In quanti processi si divide un gruppo: le prove di scena aspettano tempi veri, quindi in fila durano troppo.
const PARTS = { scenes: 4, unit: 2 };

// Un gruppo di prove GDScript (una cartella dentro tests/), o una sua parte.
async function group(name, part = '') {
  const r = await godot(['--headless', '--path', PROJECT, 'res://tests/tests.tscn', '--', `--gruppo=${name}`, ...(part ? [`--parte=${part}`] : []), ...(only ? [`--solo=${only}`] : [])], { timeout: 300000 });
  const lines = r.output.split(/\r?\n/), summary = lines.find(l => l.startsWith('ESITO')) || '';
  if ((only || part) && /nessuna prova trovata/.test(r.output)) return false;
  const failed = lines.filter((l, i) => /^✗/.test(l) || /^ {4}(•|…)/.test(l) || /^ {8}/.test(l) && /^( {8}| {4}•)/.test(lines[i - 1] || ''));
  const ok = r.code === 0 && !r.expired && /^ESITO [1-9]\d* passate, 0 fallite$/.test(summary);
  if (!ok && !failed.length) failed.push(r.expired ? 'non finisce' : 'si è chiuso senza dire l\'esito', ...lines.slice(-15));
  report(`prove «${name}${part && ' ' + part}»: ${summary.slice(6) || 'nessun esito'}`, ok, r.msec, ok ? [] : failed);
  return true;
}

// Le prove degli strumenti in Node (*.test.mjs).
async function nodeTests() {
  const files = [];
  const walk = dir => { for (const e of readdirSync(dir, { withFileTypes: true })) { if (e.name === 'node_modules') continue; const p = join(dir, e.name); if (e.isDirectory()) walk(p); else if (e.name.endsWith('.test.mjs')) files.push(p) } };
  walk(join(PROJECT, 'tools'));
  const r = await run(process.execPath, ['--test', '--test-reporter=tap', ...files], { timeout: 300000 });
  const count = n => +(r.output.match(new RegExp(`^# ${n} (\\d+)`, 'm')) || [0, 0])[1];
  const ok = r.code === 0 && !r.expired && count('pass') > 0 && count('fail') === 0;
  report(`prove degli strumenti: ${count('pass')} passate, ${count('fail')} fallite`, ok, r.msec,
    ok ? [] : r.output.split(/\r?\n/).filter(l => /^\s*not ok|error:|message:|expected:|actual:/.test(l)).slice(0, 40));
}

// Il gioco vero parte, gira qualche fotogramma e si chiude senza dire niente di storto.
async function boots() {
  const r = await godot(['--headless', '--path', PROJECT, '--quit-after', '120']);
  const problems = engineProblems(r.output);
  if (r.code !== 0 || r.expired) problems.push(r.expired ? 'non si chiude' : `codice d'uscita ${r.code}`);
  report('il gioco si avvia', !problems.length, r.msec, problems);
}

// Una copia appena scaricata dal repository si apre senza errori: solo i file che git conosce (o conoscerà).
async function cleanCopy() {
  const folder = mkdtempSync(join(tmpdir(), 'voxelia-copia-'));
  try {
    const list = spawnSync('git', ['ls-files', '-co', '--exclude-standard', '-z', '--', 'godot'], { cwd: REPO, maxBuffer: 1 << 28 });
    for (const file of list.stdout.toString().split('\0').filter(Boolean)) {
      const from = resolve(REPO, file);
      if (!existsSync(from) || !statSync(from).isFile()) continue;
      const to = join(folder, file);
      mkdirSync(dirname(to), { recursive: true });
      cpSync(from, to);
    }
    const r = await run(process.execPath, [join(folder, 'godot', 'tools', 'prepara.mjs')], { timeout: 500000, env: { GODOT_BIN: godotBin() } });
    const problems = r.code === 0 && !r.expired ? [] : [r.expired ? 'non finisce' : `codice d'uscita ${r.code}`, ...r.output.split(/\r?\n/).filter(l => l.startsWith('✗')).slice(0, 20)];
    report('una copia pulita si prepara e si apre senza errori', !problems.length, r.msec, problems);
  } finally {
    rmSync(folder, { recursive: true, force: true, maxRetries: 5, retryDelay: 300 });
  }
}

const started = Date.now();
try {
  await importProject();
  const groups = testGroups(join(PROJECT, 'tests'));
  const [found] = await Promise.all([Promise.all(groups.flatMap(name => Array.from({ length: PARTS[name] || 1 }, (_, i) => group(name, `${i + 1}/${PARTS[name] || 1}`)))), ...(only ? [] : [nodeTests(), boots(), ...(fast ? [] : [cleanCopy()])])]);
  if (!found.includes(true)) report(only ? `nessuna prova contiene «${only}»` : 'nessuna prova trovata', false, Date.now() - started);
} catch (e) {
  report(e.message, false, Date.now() - started);
}
const failures = results.filter(ok => !ok).length;
console.log(failures ? `\n✗ ${failures} parti su ${results.length} non vanno` : `\n✓ tutto a posto: ${results.length} parti in ${((Date.now() - started) / 1000).toFixed(0)} s`);
process.exit(failures || !results.length ? 1 : 0);
