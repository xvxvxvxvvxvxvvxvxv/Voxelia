#!/usr/bin/env node
// Esporta il gioco per Windows, da dare a chi lo prova:
//   node godot/tools/esporta.mjs               lo zip in godot/build/
//   node godot/tools/esporta.mjs --verifica    e poi gioca la fetta dentro il gioco esportato
// Servono i modelli di esportazione di Godot, della stessa versione dell'editor. La copia è di quelle «debug»: gli errori degli script
// finiscono nel file di registro con la riga giusta, invece di passare in silenzio.
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { PROJECT, engineProblems, godot, run } from './comune/ambiente.mjs';

const BUILD = join(PROJECT, 'build'), HERE = join(PROJECT, 'tools', 'esporta');
const fail = (why, details = []) => { console.log(`✗ ${why}`); for (const d of details.slice(0, 20)) console.log('    ' + d); process.exit(1) };
const git = (...args) => spawnSync('git', ['-C', PROJECT, ...args], { encoding: 'utf8' }).stdout.trim();

const engine = (await godot(['--version'])).output.trim().split('.').slice(0, 3).join('.');
const templates = join(process.env.APPDATA || '', 'Godot', 'export_templates', engine);
if (!existsSync(join(templates, 'windows_debug_x86_64.exe'))) fail(`mancano i modelli di esportazione ${engine}: dall'editor, «Editor > Gestisci i modelli di esportazione». Li cerco in ${templates}`);

async function exportTo(preset, folder) {
  mkdirSync(folder, { recursive: true });
  const r = await godot(['--headless', '--path', PROJECT, '--export-debug', preset, join(folder, 'Voxelia.exe')], { timeout: 400000 });
  const problems = engineProblems(r.output);
  if (r.code || r.expired || problems.length || !existsSync(join(folder, 'Voxelia.pck'))) fail(`«${preset}» non si esporta`, problems.length ? problems : r.output.split(/\r?\n/).slice(-15));
  return r.msec;
}

mkdirSync(BUILD, { recursive: true });
writeFileSync(join(BUILD, '.gdignore'), '');
const version = readFileSync(join(PROJECT, 'project.godot'), 'utf8').match(/config\/version="([^"]+)"/)[1];
const name = `Voxelia-${version}-${git('rev-parse', '--short', 'HEAD')}${git('status', '--porcelain', '--untracked-files=no', '--', '.') ? '-modificata' : ''}-windows`;
const folder = join(BUILD, name);
rmSync(folder, { recursive: true, force: true });
console.log(`✓ esportato in ${((await exportTo('Windows', folder)) / 1000).toFixed(0)} s`);

// Le carte che accompagnano il gioco.
const crlf = text => '\ufeff' + text.replace(/\r?\n/g, '\r\n');
writeFileSync(join(folder, 'LEGGIMI.txt'), crlf(readFileSync(join(HERE, 'LEGGIMI.txt'), 'utf8').replace('{versione}', name.slice(8, -8))));
writeFileSync(join(folder, 'Voxelia (grafica semplice).bat'), '@start "" "%~dp0Voxelia.exe" --rendering-method gl_compatibility\r\n');
const legal = (await godot(['--headless', '--path', PROJECT, '--script', 'res://tools/esporta/licenze.gd'])).output.match(/INIZIO LICENZE\r?\n([\s\S]*?)FINE LICENZE/);
if (!legal) fail('non trovo le licenze di Godot');
const fonts = join(PROJECT, 'resources', 'fonts', 'originali');
writeFileSync(join(folder, 'LICENZE.txt'), crlf([
  'Voxelia usa il motore Godot, tre famiglie di caratteri e campioni audio di altri autori. Ecco le loro licenze.',
  ...readdirSync(fonts).filter(f => existsSync(join(fonts, f, 'OFL.txt'))).map(f => `######## Carattere: ${f}\n\n${readFileSync(join(fonts, f, 'OFL.txt'), 'utf8')}`),
  `######## Audio\n\n${readFileSync(join(PROJECT, 'audio', 'LICENZE.md'), 'utf8')}`,
  `######## Godot Engine\n\n${legal[1]}`,
].join('\n\n')));

const zip = join(BUILD, name + '.zip');
rmSync(zip, { force: true });
// Il tar di Windows sa scrivere gli zip; quello di Git Bash no.
const packed = spawnSync(join(process.env.SystemRoot || 'C:/Windows', 'System32', 'tar.exe'), ['-a', '-c', '-f', zip, '-C', BUILD, name], { encoding: 'utf8' });
if (packed.status || !existsSync(zip)) fail('lo zip non si fa', [packed.stderr]);
console.log(`✓ ${zip} (${(statSync(zip).size / 1048576).toFixed(0)} MB)`);

if (process.argv.includes('--verifica')) {
  // La stessa esportazione con in più il giocatore automatico: gira con i file del pacchetto, non con quelli del progetto.
  const trial = mkdtempSync(join(tmpdir(), 'voxelia-esportata-'));
  try {
    await exportTo('Windows con la giocata', trial);
    writeFileSync(join(trial, 'override.cfg'), '[application]\nrun/main_scene="res://tests/support/giocata/playthrough.tscn"\n');
    const r = await run(join(trial, 'Voxelia.exe'), ['--headless', '--fixed-fps', '60', '--disable-vsync'], { cwd: trial, timeout: 300000 });
    const problems = engineProblems(r.output), told = r.output.split(/\r?\n/).filter(l => /^(GIOCATA|PROBLEMA)/.test(l));
    if (r.code || r.expired || problems.length || !/^GIOCATA RIUSCITA/m.test(r.output)) fail('la fetta non si gioca dentro il gioco esportato', [...told, ...problems, ...(told.length ? [] : r.output.split(/\r?\n/).slice(-15))]);
    console.log(`✓ ${told[0]}`);
  } finally {
    rmSync(trial, { recursive: true, force: true, maxRetries: 5, retryDelay: 300 });
  }
}
