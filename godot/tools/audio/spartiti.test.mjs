import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { scores } from './campioni.mjs';
import { readScore, parseLine, parseChords, originalMelody, voice, parseChord, BAR } from './motore/partitura.mjs';

const TRK = JSON.parse(readFileSync(new URL('../../data/tables/musica.json', import.meta.url))).TRK;
const all = await scores();
const bare = notes => notes.map(({ at, steps, midi }) => ({ at, steps, midi }));

test('la notazione dell\'originale si legge: ottave, alterazioni, pause', () => {
  assert.deepEqual(bare(parseLine('0:2 7:2 r:4 6#:4 -1b:4', 60, 'maj').notes), [
    { at: 0, steps: 2, midi: 60 }, { at: 2, steps: 2, midi: 72 }, { at: 8, steps: 4, midi: 72 }, { at: 12, steps: 4, midi: 58 }]);
  assert.throws(() => parseLine('9x:4', 60, 'maj'));
});

test('gli accordi riempiono le battute, i bassi con la barra restano', () => {
  const [a, b, c] = parseChords('C G/B:8 | F#m7'.replace('C G', 'C:8 G'), 2);
  assert.deepEqual([a.steps, b.bass, c.at], [8, 11, 16]);
  assert.throws(() => parseChords('C:4 G:4', 1));
});

test('le voci di un accordo si muovono poco da uno all\'altro', () => {
  const first = voice(parseChord('C'), 3, [55, 76]), next = voice(parseChord('Am'), 3, [55, 76], first);
  assert.ok(next.reduce((a, n, i) => a + Math.abs(n - first[i]), 0) <= 3);
});

for (const [id, score] of Object.entries(all)) {
  const track = TRK[score.originale];

  test(`${id}: tonalità e scala sono quelle dell'originale`, () => {
    assert.equal(score.tonica, track.root);
    assert.equal(score.scala, track.sc);
  });

  test(`${id}: la melodia è quella dell'originale, nota per nota`, () => {
    let checked = 0;
    for (const [name, section] of Object.entries(score.sezioni)) {
      if (!section.originale) continue;
      const root = section.tonica ?? score.tonica, scale = section.scala ?? score.scala;
      assert.deepEqual(bare(parseLine(section.canto, root, scale).notes), originalMelody(track, section.originale), `${name}, melodia`);
      if (section.canto2) assert.deepEqual(bare(parseLine(section.canto2, root, scale).notes), originalMelody(track, section.originale, 'm2'), `${name}, seconda voce`);
      checked++;
    }
    assert.ok(checked >= track.form.length);
  });

  test(`${id}: la forma dell'originale si ritrova in ordine, e in ogni stato c'è chi canta`, () => {
    const parts = score.forma.map(s => score.sezioni[s].originale).filter(Boolean);
    let at = 0;
    for (const letter of track.form) { at = parts.indexOf(letter, at) + 1; assert.ok(at > 0, `manca la parte ${letter}`); }
    for (const [state, { strati }] of Object.entries(score.stati)) for (const name of score.forma) {
      const section = score.sezioni[name];
      if (!section.originale) continue;
      const singers = Object.entries(section.parti).filter(([part, entry]) => strati.includes(score.parti[part].strato ?? score.strati[0]) && [entry].flat().some(e => e.canto === 1 && !e.voce));
      assert.ok(singers.length, `${state}, ${name}: nessuno canta la melodia`);
    }
  });

  test(`${id}: chi suona sta dentro al brano e ogni parte dichiarata si usa`, () => {
    const { parts, steps, times } = readScore(score);
    assert.equal(steps % BAR, 0);
    for (let i = 0; i < steps; i++) assert.ok(times[i + 1] > times[i]);
    for (const [name, notes] of Object.entries(parts)) {
      assert.ok(notes.length, `${name} non suona mai`);
      for (const n of notes) {
        assert.ok(n.at >= 0 && n.at + n.steps <= steps, `${name}: nota fuori dal brano`);
        assert.ok(n.midi === null || n.midi >= 24 && n.midi <= 108, `${name}: nota impossibile ${n.midi}`);
      }
    }
  });
}
