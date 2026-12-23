// Il pacco che passa le mesh da Node a Godot: un'intestazione JSON e poi i numeri uno dietro l'altro.
const FIELDS = { position: Float32Array, normal: Float32Array, color: Float32Array, uv: Float32Array, size: Float32Array, custom: Uint8Array, index: Uint32Array };

// models: [{ name, parts: { gruppo: { solid, clear } }, extra }]
export function pack(models) {
  const chunks = []; let offset = 0;
  const add = array => { const b = Buffer.from(array.buffer, array.byteOffset, array.byteLength), at = offset; chunks.push(b); offset += b.length; const pad = (4 - offset % 4) % 4; if (pad) { chunks.push(Buffer.alloc(pad)); offset += pad } return [at, b.length] };
  const header = models.map(m => ({
    name: m.name, extra: m.extra ?? {},
    parts: Object.fromEntries(Object.entries(m.parts).map(([part, surfaces]) => [part, Object.fromEntries(Object.entries(surfaces).filter(([, s]) => s.quads)
      .map(([kind, s]) => [kind, { quads: s.quads, ...Object.fromEntries(Object.keys(FIELDS).map(f => [f, add(s[f])])) }]))])),
  }));
  const text = Buffer.from(JSON.stringify(header)), head = Buffer.alloc(8 + text.length + (4 - text.length % 4) % 4, 32);
  head.write('VXP1', 0); head.writeUInt32LE(head.length - 8, 4); text.copy(head, 8);
  return Buffer.concat([head, ...chunks]);
}

export function unpack(buffer) {
  if (buffer.toString('latin1', 0, 4) !== 'VXP1') throw new Error('non è un pacco di voxel');
  const length = buffer.readUInt32LE(4), body = 8 + length;
  const read = (Type, [at, bytes]) => new Type(buffer.buffer.slice(buffer.byteOffset + body + at, buffer.byteOffset + body + at + bytes));
  return JSON.parse(buffer.toString('utf8', 8, body)).map(m => ({
    ...m, parts: Object.fromEntries(Object.entries(m.parts).map(([part, surfaces]) => [part, Object.fromEntries(Object.entries(surfaces)
      .map(([kind, s]) => [kind, { quads: s.quads, ...Object.fromEntries(Object.entries(FIELDS).map(([f, T]) => [f, read(T, s[f])])) }]))])),
  }));
}
