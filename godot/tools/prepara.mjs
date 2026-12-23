#!/usr/bin/env node
// Da lanciare una volta dopo aver scaricato il repository (serve GODOT_BIN, vedi docs/PROGRESSO.md):
//   node godot/tools/prepara.mjs
// Importa il progetto e costruisce quello che nel repository non sta perché si rifà da solo: i modelli a voxel.
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { PROJECT, engineProblems, godot } from './comune/ambiente.mjs';

// La prima importazione registra le classi degli script: senza, il motore non sa che cos'è un VoxelModel.
await godot(['--headless', '--path', PROJECT, '--import'], { timeout: 400000 });
const bake = spawnSync(process.execPath, [fileURLToPath(new URL('voxel/cuoci.mjs', import.meta.url))], { stdio: 'inherit' });
const r = await godot(['--headless', '--path', PROJECT, '--import'], { timeout: 400000 }), problems = engineProblems(r.output);
for (const p of problems) console.log('✗ ' + p);
if (bake.status || r.code || r.expired || problems.length) process.exit(1);
console.log('✓ il progetto è pronto');
