import test from 'node:test';
import assert from 'node:assert/strict';
import { convolve, spectrum } from './fft.mjs';

test('la convoluzione veloce dà gli stessi numeri di quella scritta per esteso', () => {
  const s = Float32Array.from({ length: 500 }, (_, i) => Math.sin(i * 1.7) * Math.cos(i * 0.31));
  const k = Float32Array.from({ length: 37 }, (_, i) => Math.cos(i * 2.3) / (1 + i));
  const slow = new Float64Array(536), ring = new Float64Array(500);
  s.forEach((x, i) => k.forEach((y, j) => { slow[i + j] += x * y; ring[(i + j) % 500] += x * y; }));
  convolve(s, k).forEach((v, i) => assert.ok(Math.abs(v - slow[i]) < 1e-5, `campione ${i}`));
  convolve(s, k, 500).forEach((v, i) => assert.ok(Math.abs(v - ring[i]) < 1e-5, `anello, campione ${i}`));
});

test('lo spettro ha il massimo alla frequenza del tono', () => {
  const s = Float32Array.from({ length: 4096 }, (_, i) => Math.sin(2 * Math.PI * 440 * i / 44100));
  const m = spectrum(s, 0, 4096);
  assert.equal(m.indexOf(Math.max(...m)), Math.round(440 * 4096 / 44100));
});
