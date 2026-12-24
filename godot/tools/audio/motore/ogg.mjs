// Dal suono al file OGG Vorbis e ritorno. Il codificatore è libvorbis compilato in WebAssembly (wasm-media-encoders, MIT).
import { createOggEncoder } from 'wasm-media-encoders';
import { OggVorbisDecoder } from '@wasm-audio-decoders/ogg-vorbis';

const PIECE = 1 << 16;

// `channels` è un elenco di Float32Array lunghe uguali; `quality` va da -1 a 10, come in oggenc.
export async function encodeOgg(channels, rate, quality = 4) {
  const encoder = await createOggEncoder();
  encoder.configure({ sampleRate: rate, channels: channels.length, vbrQuality: quality });
  const pieces = [], length = channels[0].length;
  for (let at = 0; at < length; at += PIECE) {
    pieces.push(Buffer.from(encoder.encode(channels.map(c => c.subarray(at, Math.min(at + PIECE, length))))));
  }
  pieces.push(Buffer.from(encoder.finalize()));
  return settle(Buffer.concat(pieces));
}

// Il codificatore dà un numero a caso a ogni flusso: qui diventa fisso, così lo stesso suono dà lo stesso file byte per byte.
function settle(bytes) {
  for (let at = 0; at + 27 <= bytes.length;) {
    if (bytes.toString('latin1', at, at + 4) !== 'OggS') throw new Error('pagina OGG rovinata');
    const segments = bytes[at + 26];
    let size = 27 + segments;
    for (let i = 0; i < segments; i++) size += bytes[at + 27 + i];
    bytes.writeUInt32LE(0x564F5845, at + 14);
    bytes.writeUInt32LE(0, at + 22);
    bytes.writeUInt32LE(crc(bytes, at, at + size), at + 22);
    at += size;
  }
  return bytes;
}

const CRC = new Uint32Array(256).map((_, i) => {
  let r = i << 24;
  for (let k = 0; k < 8; k++) r = r & 0x80000000 ? r << 1 ^ 0x04C11DB7 : r << 1;
  return r >>> 0;
});

function crc(bytes, from, to) {
  let value = 0;
  for (let i = from; i < to; i++) value = (value << 8 ^ CRC[(value >>> 24 ^ bytes[i]) & 255]) >>> 0;
  return value;
}

export async function decodeOgg(bytes) {
  const decoder = new OggVorbisDecoder();
  await decoder.ready;
  try {
    const { channelData, sampleRate, errors } = await decoder.decodeFile(new Uint8Array(bytes));
    if (errors.length) throw new Error('OGG illeggibile: ' + errors[0].message);
    return { channels: channelData, rate: sampleRate };
  } finally {
    decoder.free();
  }
}
