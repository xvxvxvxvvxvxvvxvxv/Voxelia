#!/usr/bin/env node
// Gioca la fetta dal menu alla fine della Tana con un controller simulato, e dice dove si ferma.
//   node godot/tools/giocata.mjs                       senza finestra, veloce
//   node godot/tools/giocata.mjs --da=7                riprende dal passo 7, con la partita lasciata lì dall'ultima giocata
//   node godot/tools/giocata.mjs --cartella=C:/foto    con la finestra, e una foto a ogni schermata
import { mkdirSync } from 'node:fs';
import { PROJECT, engineProblems, godot } from './comune/ambiente.mjs';

const args = process.argv.slice(2);
const folder = (args.find(a => a.startsWith('--cartella=')) || '').slice(11);
const passed = args.filter(a => /^--(cartella|lingua|da|minuti|qualita)=/.test(a));
if (folder) mkdirSync(folder, { recursive: true });
// Uno script che non si carica lascerebbe una scena vuota che non finisce mai.
const check = await godot(['--headless', '--path', PROJECT, '--check-only', '--script', 'res://tests/support/giocata/playthrough.gd'], { timeout: 30000 });
// (Gli autoload qui non ci sono: contano solo gli errori di scrittura.)
const wrong = engineProblems(check.output).filter(p => /Parse Error/.test(p));
if (wrong.length) { console.log(wrong.join('\n')); process.exit(1) }
const r = await godot([...(folder ? ['--resolution', '1920x1080'] : ['--headless']), '--path', PROJECT, '--fixed-fps', '60', '--disable-vsync', 'res://tests/support/giocata/playthrough.tscn', '--', ...passed], { timeout: 1000 * +((args.find(a => a.startsWith('--limite=')) || '').slice(9) || 540), onText: text => { for (const line of text.split(/\r?\n/)) if (/^(PASSO|GIOCATA|PROBLEMA)/.test(line)) console.log(line) } });
const problems = engineProblems(r.output);
for (const p of problems.slice(0, 20)) console.log('✗ ' + p);
// Una finestra chiusa a mano esce senza errori: è riuscita solo se la giocata lo dice.
const finished = /^GIOCATA RIUSCITA/m.test(r.output);
const ok = r.code === 0 && finished && !r.expired && !problems.length;
console.log(`${ok ? '✓' : '✗'} giocata ${ok ? 'riuscita' : r.expired ? 'non finisce' : /^GIOCATA/m.test(r.output) ? 'non riuscita' : 'interrotta prima della fine'} in ${(r.msec / 1000).toFixed(0)} s veri`);
process.exit(ok ? 0 : 1);
