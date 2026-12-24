// Lettore di WAV: PCM a 8, 16, 24 e 32 bit e virgola mobile. I file vengono da fuori, quindi ogni misura è controllata prima di usarla.
export function readWav(bytes) {
  if (bytes.length < 44 || bytes.toString('latin1', 0, 4) !== 'RIFF' || bytes.toString('latin1', 8, 12) !== 'WAVE') throw new Error('non è un WAV');
  let format = null, data = null;
  for (let at = 12; at + 8 <= bytes.length;) {
    const id = bytes.toString('latin1', at, at + 4), size = bytes.readUInt32LE(at + 4), start = at + 8;
    const end = Math.min(start + size, bytes.length);
    if (id === 'fmt ' && end - start >= 16) {
      format = { kind: bytes.readUInt16LE(start), channels: bytes.readUInt16LE(start + 2), rate: bytes.readUInt32LE(start + 4), bits: bytes.readUInt16LE(start + 14) };
      if (format.kind === 0xFFFE && end - start >= 26) format.kind = bytes.readUInt16LE(start + 24);
    } else if (id === 'data') data = bytes.subarray(start, end);
    at = start + size + (size & 1);
  }
  if (!format || !data) throw new Error('WAV senza formato o senza dati');
  const { kind, channels, rate, bits } = format, width = bits / 8;
  if (channels < 1 || channels > 8 || rate < 8000 || rate > 192000) throw new Error('WAV con misure impossibili');
  const read = reader(kind, bits, data);
  const length = Math.floor(data.length / (width * channels));
  const out = Array.from({ length: channels }, () => new Float32Array(length));
  for (let i = 0, at = 0; i < length; i++) for (let c = 0; c < channels; c++, at += width) out[c][i] = read(at);
  return { channels: out, rate };
}

function reader(kind, bits, data) {
  if (kind === 1 && bits === 16) return at => data.readInt16LE(at) / 32768;
  if (kind === 1 && bits === 24) return at => data.readIntLE(at, 3) / 8388608;
  if (kind === 1 && bits === 32) return at => data.readInt32LE(at) / 2147483648;
  if (kind === 1 && bits === 8) return at => (data[at] - 128) / 128;
  if (kind === 3 && bits === 32) return at => data.readFloatLE(at);
  throw new Error(`WAV di tipo sconosciuto (${kind}, ${bits} bit)`);
}
