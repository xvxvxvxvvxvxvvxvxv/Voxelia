#!/usr/bin/env node
// Fotografa una o più scene del gioco con la finestra vera (senza finestra Godot non disegna niente):
//   node godot/tools/foto.mjs piazza,zaino --lingua=it --dimensioni=1920x1080 --cartella=C:/foto --compatibile
// La finestra si apre fuori dallo schermo e senza prendere il focus, così non disturba chi sta lavorando.
import { mkdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { PROJECT, engineProblems, godot } from './comune/ambiente.mjs';

const args = process.argv.slice(2);
const shots = args.find(a => !a.startsWith('--'));
if (!shots) { console.error('Quale foto? Per esempio: node godot/tools/foto.mjs base'); process.exit(2) }
const value = (name, fallback) => (args.find(a => a.startsWith(`--${name}=`)) || `--${name}=${fallback}`).slice(name.length + 3);
const folder = resolve(value('cartella', join(PROJECT, 'uscite', 'foto')));
const size = value('dimensioni', '1920x1080');
const known = ['cartella', 'dimensioni', 'compatibile', 'visibile', 'gpu'];
const passed = args.filter(a => a.startsWith('--') && !known.includes(a.slice(2).split('=')[0]));
mkdirSync(folder, { recursive: true });

const engine = ['--path', PROJECT, '--resolution', size, '--windowed'];
if (!args.includes('--visibile')) engine.push('--position', '-12000,-12000');
if (args.includes('--compatibile')) engine.push('--rendering-method', 'gl_compatibility');
if (value('gpu', '')) engine.push('--gpu-index', value('gpu', ''));
const r = await godot([...engine, '--', `--foto=${shots}`, `--cartella=${folder}`, `--dimensioni=${size}`, ...passed], { timeout: 300000 });
const problems = engineProblems(r.output);
for (const line of r.output.split(/\r?\n/)) if (line.startsWith('FOTO') || line.startsWith('MISURA')) console.log(line);
for (const line of problems) console.log('✗ ' + line);
if (r.expired) console.log('✗ la foto non finisce');
if (args.includes('--parla')) console.log(r.output);
process.exit(r.code || problems.length || r.expired ? 1 : 0);
