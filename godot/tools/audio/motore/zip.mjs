// Legge un solo file da uno ZIP senza scrivere nulla sul disco: i nomi dentro al pacchetto non diventano mai percorsi.
import { inflateRawSync } from 'node:zlib';

const LIMIT = 64 * 1024 * 1024;

export function listZip(bytes) {
  let end = bytes.length - 22;
  while (end >= 0 && bytes.readUInt32LE(end) !== 0x06054B50) end--;
  if (end < 0) throw new Error('non è uno ZIP');
  const entries = new Map();
  let at = bytes.readUInt32LE(end + 16);
  for (let n = bytes.readUInt16LE(end + 10); n > 0; n--) {
    if (bytes.readUInt32LE(at) !== 0x02014B50) throw new Error('indice dello ZIP rovinato');
    const nameSize = bytes.readUInt16LE(at + 28);
    entries.set(bytes.toString('utf8', at + 46, at + 46 + nameSize), {
      method: bytes.readUInt16LE(at + 10), packed: bytes.readUInt32LE(at + 20), size: bytes.readUInt32LE(at + 24), at: bytes.readUInt32LE(at + 42),
    });
    at += 46 + nameSize + bytes.readUInt16LE(at + 30) + bytes.readUInt16LE(at + 32);
  }
  return entries;
}

export function readZip(bytes, name, entries = listZip(bytes)) {
  const entry = entries.get(name);
  if (!entry) throw new Error(`nello ZIP manca ${name}`);
  if (entry.size > LIMIT) throw new Error(`${name} è troppo grande`);
  const start = entry.at + 30 + bytes.readUInt16LE(entry.at + 26) + bytes.readUInt16LE(entry.at + 28);
  const packed = bytes.subarray(start, start + entry.packed);
  if (entry.method === 0) return Buffer.from(packed);
  if (entry.method === 8) return inflateRawSync(packed, { maxOutputLength: LIMIT });
  throw new Error(`${name}: compressione sconosciuta`);
}
