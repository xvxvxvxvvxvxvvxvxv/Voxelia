// I file finiti: ci sono, sono quelli misurati, e le misure rispettano gli obiettivi. Non serve il codificatore: si guardano impronte e catalogo.
import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = path.dirname(fileURLToPath(import.meta.url)), GODOT = path.resolve(HERE, '../..');
const read = file => JSON.parse(readFileSync(path.join(HERE, file), 'utf8'));
const catalog = JSON.parse(readFileSync(path.join(GODOT, 'audio/catalogo.json'), 'utf8')), book = read('suoni/suoni.json');
const sha = file => createHash('sha256').update(readFileSync(path.join(GODOT, file))).digest('hex');
const FREQUENT = ['fendente', 'fendente_pesante', 'colpo_carne', 'colpo_legno', 'colpo_metallo', 'critico', 'capriola', 'avviso_nemico', 'parata', 'eroe_colpito', 'passo_pietra', 'passo_erba', 'morte_nemico', 'arco', 'magia'];

test('le misure sono di questi file, non di altri', () => {
  for (const [id, track] of Object.entries(catalog.brani)) for (const [layer, file] of Object.entries(track.strati)) assert.equal(sha(file), track.sha256[layer], `${id} ${layer}: rifai le misure`);
  for (const sound of Object.values(catalog.suoni)) sound.file.forEach((file, i) => assert.equal(sha(file), sound.sha256[i], `${file}: rifai le misure`));
});

test('in audio/ non ci sono file che nessuno suona', () => {
  const known = new Set([...Object.values(catalog.brani).flatMap(t => [...Object.values(t.strati), t.originale]), ...Object.values(catalog.suoni).flatMap(s => [...s.file, s.originale])]);
  for (const folder of ['musica', 'suoni', 'originale/musica', 'originale/suoni']) for (const file of readdirSync(path.join(GODOT, 'audio', folder)))
    if (file.endsWith('.ogg')) assert.ok(known.has(`audio/${folder}/${file}`), `${folder}/${file} non è nel catalogo`);
  for (const file of known) if (file) assert.ok(existsSync(path.join(GODOT, file)), `manca ${file}`);
});

for (const [id, track] of Object.entries(catalog.brani)) test(`${id}: volume, picchi, giunzione, melodia`, () => {
  const score = read(`spartiti/${id}.json`);
  for (const [name, state] of Object.entries(track.stati)) {
    const m = state.misure;
    assert.ok(Math.abs(m.lufs - score.stati[name].volume) <= 0.2, `${name}: ${m.lufs} LUFS`);
    assert.ok(Math.abs(m.lufs + 16) <= 1.05, `${name}: ${m.lufs} LUFS`);
    assert.ok(m.picco < -1, `${name}: ${m.picco} dBTP`);
    assert.equal(m.tagliati, 0);
    assert.ok(m.giunzione < 1, `${name}: giunzione ${m.giunzione}`);
    assert.ok(m.escursione > 3, `${name}: senza dinamica (${m.escursione} LU)`);
    assert.equal(m.canto[0], m.canto[1], `${name}: note della melodia che non si trovano`);
    // Le stesse note spostate di un semitono devono trovarsi molto meno, altrimenti la riga sopra passerebbe con qualunque melodia.
    assert.ok(m.controllo < m.canto[1] * 0.75, `${name}: anche le note sbagliate si trovano (${m.controllo})`);
  }
  assert.ok(track.campioni / 44100 > 60, 'più di un minuto prima di ripetersi');
  assert.ok(track.battute.every((t, i) => i === 0 ? t === 0 : t > track.battute[i - 1]));
});

test('venti suoni, con le varianti e il volume chiesti', () => {
  assert.equal(Object.keys(catalog.suoni).length, 20);
  for (const [name, sound] of Object.entries(catalog.suoni)) {
    const m = sound.misure, recipe = book.suoni[name];
    assert.equal(sound.file.length, recipe.varianti);
    assert.equal(new Set(sound.sha256).size, sound.file.length, `${name}: due varianti uguali`);
    assert.ok(m.picco < -1 && m.tagliati === 0, `${name}: ${m.picco} dBTP`);
    assert.ok(m.lufs.every(v => Math.abs(v - recipe.volume) <= 1.6), `${name}: ${m.lufs} invece di ${recipe.volume}`);
  }
  for (const name of FREQUENT) assert.ok(catalog.suoni[name].file.length >= 4, name);
});

// Avviso, schivata perfetta e colpo perfetto si devono distinguere a occhi chiusi: almeno un'ottava fra l'uno e l'altro.
test('i tre avvisi stanno in zone lontane dello spettro', () => {
  const centres = ['avviso_nemico', 'schivata_perfetta', 'colpo_perfetto'].map(n => catalog.suoni[n].misure.centro);
  for (let i = 1; i < 3; i++) assert.ok(centres[i][0] / centres[i - 1][1] >= 1.9, `${centres[i - 1]} e ${centres[i]}`);
});

test('ogni raccolta usata è fra le licenze, ed è di pubblico dominio', () => {
  const text = readFileSync(path.join(GODOT, 'audio/LICENZE.md'), 'utf8');
  for (const pack of Object.values(book.pacchetti)) { assert.equal(pack.licenza, 'CC0 1.0'); assert.ok(text.includes(pack.pagina) && text.includes(pack.autore), pack.nome); }
  for (const source of Object.values(read('strumenti.json').fonti)) { assert.equal(source.licenza, 'CC0 1.0'); assert.ok(text.includes(source.deposito) && text.includes(source.versione), source.nome); }
});
