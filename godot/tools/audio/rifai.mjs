#!/usr/bin/env node
// Dallo spartito al file: rifà musiche e suoni, li misura e aggiorna le tabelle di docs/AUDIO.md.
//   node godot/tools/audio/rifai.mjs                      tutto (scarica i campioni che mancano)
//   node godot/tools/audio/rifai.mjs --solo=menu,parata   solo quei brani e quei suoni
//   node godot/tools/audio/rifai.mjs --originale          registra anche l'originale dal gioco vero (due minuti, serve Playwright)
//   node godot/tools/audio/rifai.mjs --misure             non rifà niente: misura i file che ci sono
import { existsSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
if (!existsSync(path.join(here, 'node_modules'))) {
  console.log('Installo il codificatore OGG (npm ci)');
  if (spawnSync('npm', ['ci', '--no-audit', '--no-fund'], { cwd: here, stdio: 'inherit', shell: true }).status) process.exit(1);
}
const { build } = await import('./officina.mjs');
const args = process.argv.slice(2), only = args.find(a => a.startsWith('--solo='))?.slice(7).split(',') ?? null;
try {
  await build({ only, original: args.includes('--originale'), measureOnly: args.includes('--misure') });
} catch (error) {
  console.error('✗ ' + error.message);
  process.exit(1);
}
