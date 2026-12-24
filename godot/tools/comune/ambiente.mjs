// Quello che serve a tutti gli strumenti: dove sta il progetto, dov'è Godot, come si lancia e come si legge il suo output.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { spawn } from 'node:child_process';

export const PROJECT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
export const REPO = resolve(PROJECT, '..');

export function readEnv(text) {
  const env = {};
  for (const line of text.split(/\r?\n/)) {
    const m = line.match(/^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$/);
    if (m) env[m[1]] = m[2].replace(/^(["'])(.*)\1$/, '$2');
  }
  return env;
}

// L'eseguibile di Godot: prima la variabile d'ambiente, poi godot/.env.local (che non sta nel repository).
export function godotBin() {
  const file = resolve(PROJECT, '.env.local');
  const bin = process.env.GODOT_BIN || (existsSync(file) ? readEnv(readFileSync(file, 'utf8')).GODOT_BIN : '');
  if (!bin || !existsSync(bin)) {
    throw new Error(`Non trovo Godot. Scrivi il percorso dell'eseguibile in ${file}, così:\nGODOT_BIN=C:/percorso/Godot_v4.8-stable_win64_console.exe`);
  }
  return bin;
}

export const stripAnsi = s => s.replace(/\u001b\[[0-9;]*m/g, '');

// Le righe di errore e di avviso che Godot stampa, ognuna con il punto da cui viene.
export function engineProblems(output) {
  const lines = stripAnsi(output).split(/\r?\n/), problems = [];
  for (let i = 0; i < lines.length; i++) {
    if (!/^(SCRIPT |USER |SHADER )?(ERROR|WARNING):/.test(lines[i])) continue;
    const where = /^\s+at: /.test(lines[i + 1] || '') ? lines[i + 1].trim() : '';
    problems.push(where ? `${lines[i]} ${where}` : lines[i]);
  }
  return problems;
}

// Lancia un programma e aspetta. Allo scadere del tempo lo chiude: un test bloccato è un test fallito.
export function run(command, args, { cwd = PROJECT, timeout = 180000, env = {}, onText = null } = {}) {
  return new Promise(done => {
    const started = Date.now();
    const child = spawn(command, args, { cwd, env: { ...process.env, ...env }, windowsHide: true });
    let output = '', expired = false;
    const timer = setTimeout(() => { expired = true; child.kill() }, timeout);
    child.stdout.on('data', d => { output += d; if (onText) onText(String(d)) });
    child.stderr.on('data', d => { output += d });
    child.on('error', e => { clearTimeout(timer); done({ code: -1, output: output + e.message, expired, msec: Date.now() - started }) });
    child.on('close', code => { clearTimeout(timer); done({ code, output: stripAnsi(output), expired, msec: Date.now() - started }) });
  });
}

export const godot = (args, options) => run(godotBin(), args, options);

// I gruppi di prove: le cartelle di tests/ che Godot vede. Una con .gdignore contiene solo dati di confronto.
export const testGroups = dir => readdirSync(dir, { withFileTypes: true })
  .filter(e => e.isDirectory() && e.name !== 'support' && !existsSync(join(dir, e.name, '.gdignore')))
  .map(e => e.name).sort();
