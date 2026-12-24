import test from 'node:test';
import assert from 'node:assert/strict';
import { measureCents, midiToHz } from './campionatore.mjs';

const RATE = 44100;
const tone = (hz, seconds) => Float32Array.from({ length: Math.round(RATE * seconds) }, (_, i) => [1, 0.5, 0.3].reduce((a, g, k) => a + g * Math.sin(2 * Math.PI * hz * (k + 1) * i / RATE), 0) * 0.3);

test('il La è a 440 Hz e un\'ottava raddoppia', () => {
  assert.equal(midiToHz(69), 440);
  assert.ok(Math.abs(midiToHz(81) - 880) < 1e-9);
});

// Una raccolta di campioni non è mai intonata del tutto: chi la misura male stona ogni nota.
test('ritrova di quanti centesimi è stonato un campione', () => {
  for (const midi of [45, 60, 74]) for (const cents of [-35, 0, 20]) {
    const got = measureCents(tone(midiToHz(midi) * 2 ** (cents / 1200), 1.5), RATE, 4000, midi);
    assert.ok(Math.abs(got - cents) < 4, `nota ${midi}: ${got} invece di ${cents}`);
  }
});
