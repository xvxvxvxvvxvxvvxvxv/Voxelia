// Dallo spartito alle note da suonare. Un passo è un sedicesimo, una battuta ne ha 16.
// La melodia si scrive come nell'originale: «grado:passi», con # e b dopo il grado, r per le pause e 7 per l'ottava sopra.
export const SCALES = { maj: [0, 2, 4, 5, 7, 9, 11], hm: [0, 2, 3, 5, 7, 8, 11] };
export const BAR = 16;
const LETTERS = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
const CHORDS = {
  '': [0, 4, 7], m: [0, 3, 7], 5: [0, 7], 7: [0, 4, 7, 10], maj7: [0, 4, 7, 11], m7: [0, 3, 7, 10], 6: [0, 4, 7, 9], m6: [0, 3, 7, 9],
  9: [0, 4, 7, 10, 14], add9: [0, 4, 7, 14], sus4: [0, 5, 7], sus2: [0, 2, 7], '7sus4': [0, 5, 7, 10], dim: [0, 3, 6], m7b5: [0, 3, 6, 10], dim7: [0, 3, 6, 9],
};

export const degreeToMidi = (degree, root, scale) => root + SCALES[scale][(degree % 7 + 7) % 7] + 12 * Math.floor(degree / 7);

// «A4», «F#3»: qui il Do centrale è C4 = 60.
export function nameToMidi(name) {
  const m = /^([A-G])([#b]?)(-?\d)$/.exec(name);
  if (!m) throw new Error(`nota illeggibile: ${name}`);
  return LETTERS[m[1]] + (m[2] === '#' ? 1 : m[2] === 'b' ? -1 : 0) + 12 * (Number(m[3]) + 1);
}

// Una riga di note. In più dell'originale: «!» accento, «'» staccato, e una nota può anche essere scritta col nome (A4:4).
export function parseLine(text, root, scale) {
  const out = [];
  let at = 0;
  for (const token of text.trim().split(/[\s|]+/)) {
    const m = /^(r|-?\d+|[A-G][#b]?\d)([#b]?)(!?'?):(\d+)$/.exec(token);
    if (!m) throw new Error(`nota illeggibile: «${token}»`);
    const steps = Number(m[4]);
    if (m[1] !== 'r') {
      const midi = /^[A-G]/.test(m[1]) ? nameToMidi(m[1]) : degreeToMidi(Number(m[1]), root, scale) + (m[2] === '#' ? 1 : m[2] === 'b' ? -1 : 0);
      out.push({ at, steps, midi, accent: m[3].includes('!'), short: m[3].includes("'") });
    }
    at += steps;
  }
  return { notes: out, steps: at };
}

export function parseChord(name) {
  const m = /^([A-G][#b]?)([^/]*)(?:\/([A-G][#b]?))?$/.exec(name);
  if (!m || !(m[2] in CHORDS)) throw new Error(`accordo illeggibile: «${name}»`);
  const pc = n => ((LETTERS[n[0]] + (n[1] === '#' ? 1 : n[1] === 'b' ? -1 : 0)) % 12 + 12) % 12;
  const root = pc(m[1]), tones = CHORDS[m[2]].map(t => (root + t) % 12);
  return { name, root, tones, fifth: tones.includes((root + 7) % 12) ? (root + 7) % 12 : tones[2] ?? root, bass: m[3] ? pc(m[3]) : root };
}

// «C | G/B | Am7:8 F:4 G:4»: battute divise in parti uguali, se le lunghezze non sono scritte.
export function parseChords(text, bars) {
  const out = [], cells = text.split('|');
  if (cells.length !== bars) throw new Error(`accordi per ${cells.length} battute invece di ${bars}: «${text}»`);
  cells.forEach((cell, bar) => {
    const names = cell.trim().split(/\s+/);
    let at = bar * BAR;
    for (const item of names) {
      const [name, length] = item.split(':'), steps = length ? Number(length) : BAR / names.length;
      out.push({ ...parseChord(name), at, steps });
      at += steps;
    }
    if (at !== (bar + 1) * BAR) throw new Error(`gli accordi non riempiono la battuta: «${cell}»`);
  });
  return out;
}

const pitches = (tones, low, high) => { const out = []; for (let n = low; n <= high; n++) if (tones.includes(n % 12)) out.push(n); return out; };

// Accordo a `voices` voci nel registro dato, il più vicino possibile a quello di prima: ogni voce si muove poco.
export function voice(chord, voices, [low, high], before) {
  let tones = [...new Set(chord.tones)];
  if (tones.length > voices) tones = tones.filter(t => t !== chord.fifth);
  if (tones.length > voices) tones = tones.filter(t => t !== chord.root);
  const all = pitches(tones, low, high), choices = [];
  for (let i = 0; i + voices <= all.length; i++) choices.push(all.slice(i, i + voices));
  if (!choices.length) throw new Error(`${chord.name}: ${voices} voci non stanno fra ${low} e ${high}`);
  const middle = (low + high) / 2;
  const cost = v => before && before.length === v.length ? v.reduce((a, n, i) => a + Math.abs(n - before[i]), 0) : Math.abs(v.reduce((a, b) => a + b, 0) / v.length - middle);
  return choices.reduce((best, v) => cost(v) < cost(best) - 1e-9 ? v : best);
}

const HITS = { X: 0.22, x: 0, o: -0.25 };

// Una voce di accompagnamento o di canto, dentro una sezione lunga `bars` battute. Restituisce note con il passo contato dall'inizio della sezione.
function play(entry, section, chords, root, scale, memory) {
  const total = section.battute * BAR, out = [];
  const chordAt = step => chords.find(c => step >= c.at && step < c.at + c.steps);
  const shift = 12 * (entry.ottava || 0);
  if (entry.canto || entry.note) {
    const text = entry.note || (entry.canto === 2 ? section.canto2 : section.canto);
    if (!text) throw new Error('canto non scritto');
    const line = parseLine(text, entry.note ? root : section.tonica ?? root, section.scala ?? scale);
    if (line.steps !== total) throw new Error(`${line.steps} passi invece di ${total}: «${text}»`);
    for (const note of line.notes) {
      let midi = note.midi + shift;
      if (entry.voce === 'sotto') midi = pitches(chordAt(note.at).tones, midi - 12, midi - 3).pop();
      out.push({ ...note, midi, song: !entry.voce && !entry.note });
    }
  } else if (entry.accordo) {
    const rhythm = entry.ritmo?.replace(/\s/g, '');
    for (const chord of chords) {
      const notes = memory.voicing = voice(chord, entry.accordo, entry.registro, memory.voicing);
      if (!rhythm) { for (const midi of notes) out.push({ at: chord.at, steps: chord.steps, midi: midi + shift }); continue; }
      for (let s = chord.at; s < chord.at + chord.steps; s++) {
        const sign = rhythm[s % rhythm.length];
        if (!(sign in HITS)) continue;
        let steps = 1;
        while (s + steps < chord.at + chord.steps && rhythm[(s + steps) % rhythm.length] === '-') steps++;
        notes.forEach((midi, i) => out.push({ at: s, steps, midi: midi + shift, force: HITS[sign], rank: i, of: notes.length }));
      }
    }
  } else if (entry.figura) {
    const tokens = entry.figura.trim().split(/\s+/), step = entry.passo || 2;
    for (let s = 0, k = 0; s < total; s += step, k++) {
      const token = tokens[k % tokens.length], chord = chordAt(s);
      if (token === 'r') continue;
      const ladder = pitches(chord.tones, entry.registro[0], 108);
      const strong = token.endsWith('!');
      for (const index of token.replace('!', '').split('+')) {
        const steps = Math.min(entry.lascia ? chord.at + chord.steps - s : step, total - s);
        out.push({ at: s, steps, midi: ladder[Number(index) - 1] + shift, accent: strong });
      }
    }
  } else if (entry.basso) {
    const tokens = entry.basso.trim().split(/\s+/).map(t => t.split(':'));
    const [low, high] = entry.registro;
    for (let s = 0, k = 0; s < total; k++) {
      const [name, length] = tokens[k % tokens.length], chord = chordAt(s), steps = Number(length);
      if (name !== 'r') {
        let midi = low;
        const want = { R: chord.bass, F: chord.root, 5: chord.fifth, 3: chord.tones[1], 8: chord.bass }[name.replace(/[!']/g, '')];
        if (want === undefined) throw new Error(`basso illeggibile: «${name}»`);
        while (midi % 12 !== want) midi++;
        if (name.startsWith('8')) midi += 12;
        if (midi > high) midi -= 12;
        out.push({ at: s, steps: Math.min(steps, total - s), midi: midi + shift, accent: name.includes('!'), short: name.includes("'") });
      }
      s += steps;
    }
  } else if (entry.colpi) {
    const hits = entry.colpi.replace(/[\s|]/g, '');
    if (hits.length % BAR) throw new Error(`colpi non multipli di una battuta: «${entry.colpi}»`);
    for (let s = 0; s < total; s++) {
      const sign = hits[s % hits.length];
      if (sign === '.') continue;
      if (!(sign in HITS)) throw new Error(`colpo sconosciuto: ${sign}`);
      out.push({ at: s, steps: entry.passi || 1, midi: entry.nota ? nameToMidi(entry.nota) : null, force: HITS[sign] });
    }
  } else throw new Error('voce senza canto, note, accordo, figura, basso o colpi');
  return out;
}

// Tutto il brano: sezioni in fila, istanti dei passi, note di ogni parte con la loro intensità (0..1).
export function readScore(score) {
  const root = score.tonica, scale = score.scala, parts = {}, sections = [], beats = [];
  for (const name in score.parti) parts[name] = [];
  let start = 0;
  const memories = {};
  for (const id of score.forma) {
    const section = score.sezioni[id];
    if (!section) throw new Error(`sezione sconosciuta: ${id}`);
    const chords = parseChords(section.accordi, section.battute), steps = section.battute * BAR;
    if (section.canto) for (const k of ['canto', 'canto2']) if (section[k] && parseLine(section[k], 0, 'maj').steps !== steps) throw new Error(`${id}: ${k} non dura ${steps} passi`);
    const [from, to] = section.dinamica;
    const force = step => from + (to - from) * Math.min(1, step / steps);
    for (const [name, written] of Object.entries(section.parti)) {
      if (!parts[name]) throw new Error(`${id}: parte sconosciuta ${name}`);
      const memory = memories[name] ??= {};
      for (const entry of [written].flat()) {
        let notes;
        try { notes = play(entry, section, chords, root, scale, memory); } catch (error) { throw new Error(`${id}, ${name}: ${error.message}`); }
        for (const note of notes) parts[name].push({
          ...note, at: start + note.at, section: id, db: entry.db || 0, hold: entry.tenuta || 1,
          force: force(note.at) + (entry.forza || 0) + (note.force || 0) + (note.accent ? 0.14 : 0),
          forceEnd: force(note.at + note.steps) + (entry.forza || 0) + (note.force || 0),
        });
      }
    }
    for (let bar = 0; bar < section.battute; bar++) beats.push(section.tempo?.[bar] ?? 1);
    sections.push({ id, from: start, bars: section.battute, chords: chords.map(c => ({ ...c, at: c.at + start })) });
    start += steps;
  }
  // Il tempo scivola da una battuta all'altra invece di saltare.
  const times = new Float64Array(start + 1);
  for (let s = 0; s < start; s++) {
    const bar = Math.floor(s / BAR), blend = (s % BAR) / BAR, next = beats[Math.min(bar + 1, beats.length - 1)];
    const speed = bar + 1 < beats.length ? beats[bar] * (1 - blend) + next * blend : beats[bar];
    times[s + 1] = times[s] + 60 / score.bpm / 4 / speed;
  }
  for (const name in parts) parts[name].sort((a, b) => a.at - b.at);
  return { parts, sections, times, steps: start, seconds: times[start] };
}

// La melodia dell'originale, letta con le regole del suo motore: gradi dalla tonica della sezione, che può avere la sua.
export function originalMelody(track, part, key = 'm') {
  const section = track.parts[part];
  return parseLine(section[key], section.root ?? track.root, section.sc ?? track.sc).notes.map(({ at, steps, midi }) => ({ at, steps, midi }));
}
