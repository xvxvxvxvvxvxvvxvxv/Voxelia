import test from 'node:test';
import assert from 'node:assert/strict';
import { addReverb, limiterGain, master, place, stereo, toDb } from './mixer.mjs';
import { peakCurve, truePeak } from './volume.mjs';
import { seeded } from './caso.mjs';

const RATE = 44100;
const noise = (n, seed, gain) => { const dice = seeded(seed); return Float32Array.from({ length: n }, () => (dice() * 2 - 1) * gain); };

test('il limitatore tiene il picco vero sotto il tetto senza scalini', () => {
  const x = noise(RATE, 'colpi', 0.1);
  for (const at of [40, 9000, 9100, 30000, RATE - 30]) for (let i = 0; i < 200; i++) x[(at + i) % RATE] += 1.6 * Math.sin(i / 7) * Math.exp(-i / 60);
  const curve = peakCurve(x, true), gain = limiterGain(curve, 0.8, RATE);
  let step = 0;
  for (let i = 0; i < x.length; i++) {
    assert.ok(gain[i] * curve[i] <= 0.8 + 1e-4, `campione ${i}: ${gain[i] * curve[i]}`);
    step = Math.max(step, Math.abs(gain[i] - gain[(i + 1) % x.length]));
  }
  assert.ok(step < 0.01, `il guadagno salta di ${step}, anche alla giunzione`);
});

test('quello che non supera il tetto non viene toccato', () => {
  assert.ok(limiterGain(new Float32Array(1000).fill(0.5), 0.8, RATE).every(g => Math.abs(g - 1) < 1e-6));
});

// Il punto degli strati: qualunque stato si suoni, la somma dei file sta sotto il tetto e al volume chiesto.
test('un limitatore solo per tutti gli stati', () => {
  const n = RATE * 4, layers = { a: [noise(n, 1, 0.3), noise(n, 2, 0.3)], b: [noise(n, 3, 0.4), noise(n, 4, 0.4)] };
  const states = { calma: { strati: ['a'], volume: -17 }, furia: { strati: ['a', 'b'], volume: -16 } };
  const { stateDb } = master(layers, states, RATE, -1.6);
  assert.equal(Math.max(...Object.values(stateDb)), 0, 'nessuno stato va alzato oltre il file');
  for (const [name, state] of Object.entries(states)) {
    const mix = [0, 1].map(c => layers.a[c].map((v, i) => (v + (state.strati.includes('b') ? layers.b[c][i] : 0)) * 10 ** (stateDb[name] / 20)));
    assert.ok(truePeak(mix, true) <= -1.5, `${name}: ${truePeak(mix, true)} dBTP`);
  }
});

test('la coda del riverbero della fine rientra dall\'inizio', () => {
  const dry = stereo(4096), send = stereo(4096), tail = Float32Array.from({ length: 1000 }, (_, i) => i === 500 ? 0.5 : 0);
  send[0][4000] = 1;
  addReverb(dry, send, [tail, tail]);
  assert.ok(Math.abs(dry[0][(4000 + 500) % 4096] - 0.5) < 1e-4);
});

test('un suono al centro resta uguale nei due lati, uno di lato no', () => {
  const one = [new Float32Array([1]), new Float32Array([1])], middle = stereo(1), left = stereo(1);
  place(middle, one, 0); place(left, one, -0.8);
  assert.ok(Math.abs(toDb(middle[0][0] / middle[1][0])) < 1e-6);
  assert.ok(toDb(left[0][0] / left[1][0]) > 6);
});
