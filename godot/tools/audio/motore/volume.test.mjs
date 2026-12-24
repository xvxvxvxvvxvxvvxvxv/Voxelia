import test from 'node:test';
import assert from 'node:assert/strict';
import { kFilters, loudness, truePeak, range } from './volume.mjs';

const sine = (hz, db, seconds, rate, phase = 0) =>
  Float32Array.from({ length: Math.round(seconds * rate) }, (_, i) => Math.pow(10, db / 20) * Math.sin(2 * Math.PI * hz * i / rate + phase));
const near = (value, wanted, slack) => assert.ok(Math.abs(value - wanted) <= slack, `${value} invece di ${wanted}`);

test('a 48 kHz il filtro K ha i coefficienti scritti nella norma', () => {
  const [shelf, high] = kFilters(48000);
  [1.53512485958697, -2.69169618940638, 1.19839281085285, -1.69065929318241, 0.73248077421585].forEach((v, i) => near(shelf[i], v, 1e-6));
  near(high[3], -1.99004745483398, 1e-6);
  near(high[4], 0.99007225036621, 1e-6);
});

// Casi di EBU Tech 3341: la risposta giusta è scritta nel documento, con 0,1 LU di gioco.
test('tono stereo a -23 dBFS: -23 LUFS, a 44,1 e a 48 kHz', () => {
  for (const rate of [44100, 48000]) { const s = sine(1000, -23, 20, rate); near(loudness([s, s], rate), -23, 0.1); }
});

test('la soglia relativa scarta i tratti piano (caso 3: -36, -23, -36)', () => {
  const rate = 48000, quiet = sine(1000, -36, 10, rate), loud = sine(1000, -23, 60, rate);
  const s = Float32Array.from([...quiet, ...loud, ...quiet]);
  near(loudness([s, s], rate), -23, 0.1);
});

test('la soglia assoluta scarta il silenzio (caso 4)', () => {
  const rate = 48000, part = (db, t) => [...sine(1000, db, t, rate)];
  const s = Float32Array.from([...part(-72, 10), ...part(-36, 10), ...part(-23, 60), ...part(-36, 10), ...part(-72, 10)]);
  near(loudness([s, s], rate), -23, 0.1);
});

test('il picco vero trova la cresta fra due campioni', () => {
  const rate = 48000, s = sine(rate / 4, -6, 1, rate, Math.PI / 4);
  near(Math.max(...s.slice(100, 200)), Math.pow(10, -6 / 20) * Math.SQRT1_2, 1e-3);
  near(truePeak([s.slice(0)]), -6, 0.4);
  // Dentro l'onda, lontano dai bordi, l'errore è molto più piccolo.
  near(truePeak([s.map((v, i) => v * Math.min(1, i / 4800, (s.length - 1 - i) / 4800))]), -6, 0.05);
});

test('la differenza fra forte e piano è quella vera (EBU Tech 3342, caso 1: 10 LU)', () => {
  const rate = 48000, s = Float32Array.from([...sine(1000, -20, 20, rate), ...sine(1000, -30, 20, rate)]);
  near(range([s, s], rate), 10, 1);
});
