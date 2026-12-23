#!/usr/bin/env node
// Costruisce i modelli a voxel e li consegna a Godot come risorse in resources/voxel/.
//   node godot/tools/voxel/cuoci.mjs              tutto
//   node godot/tools/voxel/cuoci.mjs casa,piazza  solo i modelli che contengono una di queste parole
import { availableParallelism } from 'node:os';
import { mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { Worker, isMainThread, parentPort, workerData } from 'node:worker_threads';
import { fileURLToPath } from 'node:url';
import { PROJECT, engineProblems, godot } from '../comune/ambiente.mjs';
import { catalog } from './catalogo.mjs';
import { mesh, meshOf } from './mesh.mjs';
import { pack } from './pacco.mjs';

export function bake(entry) {
  const made = entry.build(), parts = {}, options = entry.options ?? {};
  for (const [part, grid] of Object.entries(made.parts ?? { all: made.grid })) {
    // I vertici di ogni parte partono dal suo perno: a Godot basta girare il nodo.
    const m = parts[part] = made.clumps ? meshOf(made, options) : mesh(grid, { ...options, ...made.options }), pivot = made.pivots?.[part];
    if (pivot) for (const surface of Object.values(m)) for (let i = 0; i < surface.position.length; i++) surface.position[i] -= pivot[i % 3] * .05;
  }
  const metres = p => p.map(v => v * .05);
  return {
    name: entry.name, parts,
    extra: {
      height: made.height ?? 0,
      pivots: Object.fromEntries(Object.entries(made.pivots ?? {}).map(([k, v]) => [k, metres(v)])),
      lights: (made.lights ?? []).map(l => ({ ...l, at: metres(l.at) })),
    },
  };
}

if (isMainThread && process.argv[1] === fileURLToPath(import.meta.url)) {
  const words = (process.argv.slice(2).find(a => !a.startsWith('--')) ?? '').split(',').filter(Boolean), started = Date.now();
  const names = catalog().map(e => e.name).filter(n => !words.length || words.some(w => n.includes(w)));
  if (!names.length) { console.error('Nessun modello con questo nome'); process.exit(2) }
  const folder = join(PROJECT, 'uscite', 'voxel'); rmSync(folder, { recursive: true, force: true }); mkdirSync(folder, { recursive: true });
  const crew = Math.max(1, Math.min(6, availableParallelism() - 2, names.length));
  const reports = (await Promise.all(Array.from({ length: crew }, (_, k) => new Promise((done, fail) => {
    const w = new Worker(new URL(import.meta.url), { workerData: { names: names.filter((_, i) => i % crew === k), file: join(folder, `${k}.vxp`) } });
    w.on('message', done); w.on('error', fail);
  })))).flat();
  if (process.argv.includes('--dettagli')) for (const r of reports.sort((a, b) => b.quads - a.quads)) console.log(String(r.quads).padStart(7), r.name);
  const r = await godot(['--headless', '--path', PROJECT, '--script', 'res://tools/voxel/importa_mesh.gd', '--', ...Array.from({ length: crew }, (_, k) => join(folder, `${k}.vxp`))], { timeout: 300000 });
  const problems = engineProblems(r.output), saved = +(r.output.match(/RISORSE (\d+)/)?.[1] ?? 0);
  for (const p of problems) console.log('✗ ' + p);
  const ok = !problems.length && saved === names.length && !r.code;
  console.log(`${ok ? '✓' : '✗'} ${saved} modelli su ${names.length}, ${reports.reduce((s, m) => s + m.quads, 0).toLocaleString('it')} facce (${((Date.now() - started) / 1000).toFixed(1)} s)`);
  process.exit(ok ? 0 : 1);
} else if (!isMainThread && workerData?.names) {
  const wanted = new Set(workerData.names), made = catalog().filter(e => wanted.has(e.name)).map(bake);
  writeFileSync(workerData.file, pack(made));
  parentPort.postMessage(made.map(m => ({ name: m.name, quads: Object.values(m.parts).reduce((s, p) => s + p.solid.quads + p.clear.quads, 0) })));
}
