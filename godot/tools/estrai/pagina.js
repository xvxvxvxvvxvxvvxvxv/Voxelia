// Gira DENTRO la pagina del gioco: trasforma quello che c'è in memoria in dati che si possono scrivere in JSON.
// Niente si perde in silenzio: ciò che non è un dato lascia un segno ({"$code": percorso}) e finisce nel rapporto.
//
// Segni speciali nei JSON:
//   {"$model": id}               un modello, tenuto una volta sola in models/
//   {"$code": percorso}          qui c'era una funzione: vedi il rapporto. "$result" è quello che restituisce o disegna
//   {"$set": […]} {"$map": […]}  insiemi e mappe
//   {"$regex": testo, "flags"}   espressioni regolari
//   {"$list": […], "$props": {}} un elenco che ha anche delle proprietà
//   {"$building": n}             un edificio della stessa zona, per numero
window.Extractor = (() => {
  'use strict';
  const round = places => { const k = 10 ** places; return v => Math.round(v * k) / k + 0 };
  const r3 = round(3), r4 = round(4);
  const hex = (r, g, b) => '#' + [r, g, b].map(v => Math.max(0, Math.min(255, Math.round(v))).toString(16).padStart(2, '0')).join('');
  const hexOf = color => hex(...x3Col(color));

  // ---------------------------------------------------------------- modelli
  // Un blocco: [x, y, z, larghezza, profondità, altezza, colore, luce = 1, angolo = 0 (radianti), trasparenza = 0].
  // I valori in fondo che valgono quanto il predefinito non si scrivono.
  const trim = b => {
    if (!b[9]) { b.length = 9; if (!b[8]) { b.length = 8; if (b[7] === 1) b.length = 7 } }
    return b;
  };
  const isBlock = b => Array.isArray(b) && b.length >= 7 && b.length <= 11 && typeof b[6] === 'string' && /^(#|rgb|hsl)/.test(b[6]) && b.slice(0, 6).every(Number.isFinite);
  const isModel = v => Array.isArray(v) && v.length > 0 && v.every(isBlock);
  const block = b => trim([r4(b[0]), r4(b[1]), r3(b[2]), r4(b[3]), r4(b[4]), r3(b[5]), hexOf(b[6]), r3(b[7] ?? 1), r4(b[8] ?? 0), 0]);
  // Proprietà dei modelli: quelle che servono hanno un nome chiaro, quelle di servizio si lasciano (con il motivo).
  const MODEL_PROPS = { kind: 'kind', g: 'groups', an: 'gesture', fem: 'female', top: 'top', sq: 'squash', rng: 'ranged', float: 'floats', al: 'transparent' };
  const MODEL_SKIP = { rg: 'dice solo che il modello ha i gruppi: basta "groups"', cf: 'segna il modello come già rivolto alla telecamera', __iso: 'copia di servizio per l\'ordine di disegno 2D', HEAD: 'da quale blocco comincia la testa della renna di Natale' };

  function toModel(v, path, notes) {
    const m = { blocks: v.map(block) };
    // Nella Corona del menu ogni blocco dice anche di che materiale è e a quale gemma appartiene.
    if (v.some(b => b.length > 9)) { m.materials = v.map(b => b[9] || 0); m.gems = v.map(b => b[10] || 0) }
    for (const p of Object.keys(v)) {
      if (/^\d+$/.test(p) || v[p] === undefined || v[p] === null) continue;
      if (MODEL_PROPS[p]) m[MODEL_PROPS[p]] = typeof v[p] === 'number' ? r3(v[p]) : JSON.parse(JSON.stringify(v[p]));
      else if (p in MODEL_SKIP) notes.skipped[p] = MODEL_SKIP[p];
      else notes.fields.push({ path: `${path}.${p}`, kind: 'proprietà di un modello', source: String(v[p]).slice(0, 120) });
    }
    return m;
  }

  // Quello che una funzione del gioco disegna: d3Rec è il registratore della sua vista 3D, 10 numeri per blocco.
  // Il registratore inghiotte gli errori: qui invece devono uscire.
  function record(draw, { time = 0, night = 0 } = {}) {
    const lights = [];
    let error = null;
    NK = night; DK = 0;
    const raw = d3Rec(() => {
      nlight = (...a) => lights.push(a);
      try { draw() } catch (e) { error = e }
    }, 1, time);
    NK = 0;
    if (error) throw error;
    return { raw, lights };
  }
  const blocksOf = (raw, x0 = 0, y0 = 0) => {
    const out = [];
    for (let i = 0; i < raw.length; i += 10) {
      const w = raw[i + 3];
      // Il gioco segna con una larghezza negativa i blocchi girati di 45 gradi intorno al loro centro.
      out.push(trim([r4(raw[i] - x0), r4(raw[i + 1] - y0), r3(raw[i + 2]), r4(Math.abs(w)), r4(raw[i + 4]), r3(raw[i + 5]),
        hex(raw[i + 6], raw[i + 7], raw[i + 8]), r3(raw[i + 9] % 10), w < 0 ? r4(Math.PI / 4) : 0, raw.al && raw.al[i / 10] || 0]));
    }
    return out;
  };

  // ---------------------------------------------------------------- tabelle
  // `callable` e `drawable` dicono quali funzioni si possono chiamare per avere un dato o un disegno.
  function serializer(notes, { callable = [], drawable = [] } = {}) {
    const can = callable.map(r => new RegExp(r)), draws = drawable.map(r => new RegExp(r));
    const open = [];
    const fromFunction = (fn, path) => {
      const mark = { $code: path };
      notes.fields.push({ path, kind: 'funzione', source: fn.toString().slice(0, 160) });
      if (can.some(r => r.test(path))) {
        t = 0;
        const value = fn();
        if (Array.isArray(value) && !value.length) mark.$result = [];
        else if (value !== undefined && value !== null) mark.$result = write(value, path + '()');
      } else if (draws.some(r => r.test(path))) {
        const wall = path.startsWith('EWAL'), color = wall ? (0, eval)(path.replace(/\.f$/, '.c')) : undefined;
        const draw = (h, time = 0) => blocksOf(record(() => fn(0, 0, h, color), { time }).raw), blocks = draw(.5);
        if (blocks.length) mark.$result = { $model: notes.model({ blocks }, path) };
        if (JSON.stringify(draw(.5, 1.7)) !== JSON.stringify(blocks)) notes.fields[notes.fields.length - 1].moves = true;
        if (wall) {
          // Un muro cambia con il caso h, da 0 a 1: una variante per ogni forma, con l'h da cui comincia.
          const seen = new Set([blocks.length]);
          for (let i = 0; i <= 20; i++) {
            const h = i / 20, shape = draw(h);
            if (seen.has(shape.length)) continue;
            seen.add(shape.length);
            (mark.$variants ||= {})[h] = { $model: notes.model({ blocks: shape }, `${path}@${h}`) };
          }
        }
      }
      return mark;
    };
    function write(v, path) {
      if (v === null || typeof v === 'string' || typeof v === 'boolean') return v;
      if (typeof v === 'number') {
        if (Number.isFinite(v)) return v;
        notes.fields.push({ path, kind: 'numero speciale', source: String(v) });
        return null;
      }
      if (v === undefined) { notes.empty[path.match(/^[\w$]+/)[0]] = (notes.empty[path.match(/^[\w$]+/)[0]] || 0) + 1; return null }
      if (typeof v === 'function') return fromFunction(v, path);
      if (typeof v !== 'object') { notes.fields.push({ path, kind: typeof v, source: String(v) }); return null }
      if (open.includes(v)) { notes.fields.push({ path, kind: 'riferimento circolare', source: '' }); return null }
      if (v instanceof RegExp) return { $regex: v.source, flags: v.flags };
      if (v instanceof Node || v instanceof Date || ArrayBuffer.isView(v)) {
        notes.fields.push({ path, kind: v.constructor.name, source: String(v).slice(0, 120) });
        return null;
      }
      open.push(v);
      try {
        if (isModel(v)) return { $model: notes.model(toModel(v, path, notes), path) };
        if (v instanceof Set) return { $set: [...v].map((x, i) => write(x, `${path}{${i}}`)) };
        if (v instanceof Map) return { $map: [...v].map(([k, x]) => [k, write(x, `${path}{${k}}`)]) };
        if (Array.isArray(v)) {
          const list = Array.from(v, (x, i) => write(x, `${path}[${i}]`)), props = Object.keys(v).filter(k => !/^\d+$/.test(k));
          return props.length ? { $list: list, $props: Object.fromEntries(props.map(k => [k, write(v[k], `${path}.${k}`)])) } : list;
        }
        const out = {};
        for (const k of Object.keys(v)) {
          if (v[k] === undefined) notes.fields.push({ path: `${path}.${k}`, kind: 'vuoto', source: '' });
          else out[k] = write(v[k], `${path}.${k}`);
        }
        return out;
      } finally { open.pop() }
    }
    return write;
  }

  // I modelli trovati in questa pagina, una volta sola ognuno. Il nome definitivo lo dà chi raccoglie tutte le pagine.
  function notebook() {
    const models = [], seen = new Map();
    return {
      fields: [], empty: {}, skipped: {}, models,
      model(m, path) {
        const text = JSON.stringify(m);
        if (!seen.has(text)) { seen.set(text, models.length); models.push({ path, model: m }) }
        return seen.get(text);
      },
    };
  }
  const close = notes => ({ fields: notes.fields, empty: notes.empty, skipped: notes.skipped, models: notes.models });

  // ---------------------------------------------------------------- partita
  // Una partita nuova, più il pezzo di storia già fatto se c'è (`js` viene da varianti.json).
  let save = '', notes0 = null;
  // Quello che una zona o una partita di prima può aver lasciato in giro: la corsa della Torre, la cava, l'evento già partito…
  function sweep() { EV46.sp = {}; TOR.run = null; CAVA = null; CU9O = null; OL.arr = 0; A3FP = 0 }
  function start(js = '') {
    Object.assign(SET, { lang: 'it', xmas: 0, film: 0, cine: 0, mv: 0 });
    evNow = () => null;   // gli eventi del mondo dipendono dall'ora vera
    sweep();
    LS.del(CRK80); LS.del(DIMK);
    __seed(1);
    begin(1, null);
    try { cl() } catch { /* nessuna finestra aperta */ }
    if (js) (0, eval)(js);
    save = JSON.stringify(P);
    notes0 = [LS.get(CRK80), LS.get(DIMK)];
    return JSON.parse(save);
  }
  // Entrare in una zona cambia la partita: ogni volta si riparte dalla stessa copia.
  // `salt` cambia il caso: serve a scoprire che cosa il gioco rimescola a ogni ingresso.
  function enter(key, salt = '') {
    P = JSON.parse(save);
    sweep();
    [CRK80, DIMK].forEach((k, i) => notes0[i] == null ? LS.del(k) : LS.set(k, notes0[i]));
    ents = [];
    __seed(hs(key + salt));
    load(key, 'town');
    try { cl() } catch { /* nessuna finestra aperta */ }
    if (Zk !== key) throw new Error(`volevo entrare in ${key}, sono in ${Zk}`);
  }

  // ---------------------------------------------------------------- zone
  // Campi delle entità che sono lo stato del momento e non un contenuto: si lasciano solo se valgono quello che dice il motivo.
  const ENTITY_SKIP = {
    wt: [() => true, 'attesa a caso prima del prossimo passo'],
    nsh: [() => true, 'a caso: quando griderà la prossima volta'],
    so: [() => true, 'a caso: sfasa le battute'],
    t0: [() => true, 'istante di nascita'],
    slt: [() => true, 'contatore interno del bersaglio'],
    cdt: [() => true, 'ricarica che manca al primo colpo'],
    fl: [v => v === 0, 'lampo bianco quando viene colpito: parte da zero'],
    ns: [v => v === 0, 'prossimo passo: parte da zero'],
    al: [v => v === 0, 'allarme: parte da zero'],
    hx: [(v, e) => v === e.px, 'posto di partenza, uguale a px'],
    hy: [(v, e) => v === e.py, 'posto di partenza, uguale a py'],
    path: [v => Array.isArray(v) && !v.length, 'strada che sta facendo: all\'inizio vuota'],
  };

  // Negli interni il gioco azzera la mappa degli edifici (BM) ma lascia in TB l'elenco della zona di prima: non conta.
  const buildingsHere = () => BM && TB ? TB : [];

  // Che cosa cambia in una zona fra un ingresso e l'altro: quante entità per tipo, e se cambia anche la mappa.
  // Farfalle e lucciole volano dove capita: non contano.
  function rerolled(key) {
    const look = salt => { enter(key, salt); return { map: M.map(r => r.join('')).join(), here: ents.filter(e => !['bf', 'ff'].includes(e.k)).map(e => [e.k, [e.k, e.t, e.nid, e.n, e.px, e.py].join()]) } };
    const a = look('#1'), b = look('#2'), known = new Set(b.here.map(([, id]) => id)), moved = {};
    for (const [kind, id] of a.here) if (!known.has(id)) moved[kind] = (moved[kind] || 0) + 1;
    return a.map !== b.map || Object.keys(moved).length || a.here.length !== b.here.length ? { map: a.map !== b.map, entities: moved } : null;
  }

  function zone(key, notes) {
    enter(key);
    const write = serializer(notes);
    // Una casa può sporgere oltre il bordo: quelle caselle il gioco non le guarda mai.
    if (M.some(row => row.length > N)) notes.fields.push({ path: `Z.${key}`, kind: 'caselle oltre il bordo', source: '' });
    const terrain = M.map(row => row.slice(0, N).join(''));
    if (terrain.length !== N || terrain.some(r => !/^[0-9]+$/.test(r) || r.length !== N)) throw new Error(`${key}: terreno strano`);
    const decor = {}, cells = {};
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const code = DEC[y][x];
      if (code) {
        if (typeof code !== 'string') throw new Error(`${key}: decorazione strana in ${x},${y}`);
        (decor[code] ||= []).push(y * N + x);
      }
      if (BM && BM[y][x] >= 0) (cells[BM[y][x]] ||= []).push(y * N + x);
    }
    const entities = ents.map((e, i) => {
      const o = {};
      for (const f of Object.keys(e)) {
        if (e[f] === undefined) continue;
        if (f === 'm') { o.m = { $model: notes.model(toModel(e.m, `${key}:${e.nid || e.t || e.k}`, notes), `@${e.k}:${e.nid || e.t || e.k}@${key}`) }; continue }
        if (f === 'b') {
          const n = buildingsHere().indexOf(e.b);
          if (n >= 0) o.building = n;
          else if (e.b !== E[e.t]) o.b = write(e.b, `${key}:entità[${i}].b`);   // sui campi di battaglia ognuno ha la sua scheda
          continue;
        }
        if (f in ENTITY_SKIP && ENTITY_SKIP[f][0](e[f], e)) continue;
        o[f] = f === 'px' || f === 'py' ? r4(e[f]) : write(e[f], `${key}:entità[${i}].${f}`);
      }
      if (e.lock) o.locked = !!gateLocked(e);
      return o;
    });
    const definition = {};
    for (const f of Object.keys(ZZ)) if (ZZ[f] !== undefined) definition[f] = write(ZZ[f], `Z.${key}.${f}`);
    return {
      key, name: ZZ.n, size: N, spawn: [Math.floor(P.px), Math.floor(P.py)], definition, terrain, decor,
      path_under_decor: [...RDF].sort((a, b) => a - b), buildings: buildingsHere().map((b, i) => write(b, `${key}:edificio[${i}]`)), building_cells: cells, entities,
      ...(PIERD.size ? { pier: [...PIERD].sort((a, b) => a - b) } : {}),   // acqua coperta da assi di molo
    };
  }

  // Tutto quello che si vede nella zona appena caricata: i blocchi di ogni casella, edificio ed entità, col punto da cui si misurano.
  // Ogni pezzo si registra tre volte: di giorno, più tardi (si muove?) e di notte (luci e finestre).
  const KINDS = ['floors', 'objects', 'buildings', 'entities'];
  function survey() {
    const px = P.px, py = P.py;
    P.px = P.py = -99;   // l'eroe lontano: vicino a lui alberi e muri diventano trasparenti
    const out = { size: N, floors: [], objects: [], buildings: [], entities: [] };
    const take = (draw, x0, y0) => {
      const day = blocksOf(record(draw).raw, x0, y0), text = JSON.stringify(day);
      const later = JSON.stringify(blocksOf(record(draw, { time: 1.7 }).raw, x0, y0));
      const dark = record(draw, { night: 1 }), night = blocksOf(dark.raw, x0, y0);
      const lights = dark.lights.map(([x, y, z, radius, c, a]) => [r4(x), r4(y), r3(z), r3(radius), String(c), r3(a ?? 1)]);
      if (!day.length && !night.length && !lights.length) return null;
      return { day, night: JSON.stringify(night) === text ? null : night, moving: later !== text, lights };
    };
    const byBuilding = new Map();
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      const c = M[y][x], i = y * N + x;
      if (c === 9) { out.floors.push(null); out.objects.push(null); continue }
      const shade = HHc && HHc.length === N * N ? HHc[i] : hh(x, y);
      const ground = c === 2 || c === 0 || c === 4 || c === 8 || c === 6 || c === 1 && openW(x, y);
      out.floors.push(ground ? take(() => {
        if (c === 2) { WMODE = 1; try { floor(x, y, 2, shade) } finally { WMODE = 0 } }
        else floor(x, y, c === 6 ? (RDF.has(i) ? 4 : 0) : c === 1 ? 0 : c, shade);
      }, x, y) : null);
      // Le caselle di un edificio fanno un pezzo solo, misurato dal suo angolo.
      const n = c === 3 && BM ? BM[y][x] : -1;
      if (n >= 0) { if (!byBuilding.has(n)) byBuilding.set(n, []); byBuilding.get(n).push([x, y]) }
      out.objects.push(n >= 0 ? null : take(() => fObj(x, y), x, y));
    }
    out.buildings = buildingsHere().map((b, i) => byBuilding.has(i) ? take(() => { for (const [x, y] of byBuilding.get(i)) fObj(x, y) }, b.x, b.y) : null);
    out.entities = ents.map(e => {
      if (e.m && ['npc', 'en', 'tr'].includes(e.k)) return null;   // basta il modello
      P.px = e.px + 1; P.py = e.py + 1.5;   // lontane dall'eroe non si disegnano
      return take(() => ent(e), e.px, e.py);
    });
    P.px = px; P.py = py;
    return out;
  }

  // I pezzi uguali una volta sola, i colori in una tavolozza.
  function packer() {
    const palette = [], colors = new Map(), pieces = [], known = new Map();
    const color = c => { if (!colors.has(c)) { colors.set(c, palette.length); palette.push(c) } return colors.get(c) };
    const piece = blocks => {
      if (!blocks || !blocks.length) return -1;
      const text = JSON.stringify(blocks);
      if (!known.has(text)) { known.set(text, pieces.length); pieces.push(blocks.map(b => { const q = b.slice(); q[6] = color(b[6]); return q })) }
      return known.get(text);
    };
    return { palette, pieces, piece };
  }
  const used = o => Object.fromEntries(Object.entries(o).filter(([, v]) => v.length));

  function geometry(s) {
    const { palette, pieces, piece } = packer(), out = { palette, pieces }, night = {}, moving = {}, lights = [];
    for (const kind of KINDS) {
      const list = s[kind].map(q => piece(q && q.day));
      night[kind] = s[kind].flatMap((q, i) => q && q.night ? [[i, piece(q.night)]] : []);
      moving[kind] = s[kind].flatMap((q, i) => q && q.moving ? [i] : []);
      for (const q of s[kind]) if (q) lights.push(...q.lights);
      if (kind === 'floors' || kind === 'objects') { const runs = []; for (const p of list) { if (runs.length && runs[runs.length - 1] === p) runs[runs.length - 2]++; else runs.push(1, p) } out[kind] = runs }
      else out[kind] = list;
    }
    return { ...out, night: used(night), moving: used(moving), lights };
  }

  // ---------------------------------------------------------------- dungeon
  // Un piano generato, com'è quando l'eroe ci entra dall'alto. Ogni parte è un testo: così il confronto dice quale parte cambia.
  // Il seme è fatto di stanza (vuota se si gioca da soli), dungeon, piano e ciclo.
  function dungeonFloor(id, floor, run, room) {
    P = JSON.parse(save);
    sweep();
    LVR.open = {};
    P.runs = { ...P.runs, [id]: run };
    NET.code = room;
    ents = [];
    __seed(1);
    const key = id + '@' + floor;
    try { load(key, floor === 1 ? DG[id].ent : id + '@' + (floor - 1)) } finally { NET.code = '' }
    if (Zk !== key || !RT55) throw new Error(`il piano ${key} non si genera`);
    const cells = value => { const out = []; for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) { const v = value(x, y); if (v) out.push(`${y * N + x}:${v}`) } return out.join(' ') };
    // I pavimenti a tratti: «da quale casella+quante:stile».
    const runs = value => { const out = []; for (let i = 0; i < N * N; i++) { const v = value(i), last = out[out.length - 1]; if (last && last[2] === v && last[0] + last[1] === i) last[1]++; else if (v) out.push([i, 1, v]) } return out.map(([i, n, v]) => `${i}+${n}:${v}`).join(' ') };
    const at = e => Math.floor(e.px) + ',' + Math.floor(e.py), kind = (k, text) => ents.filter(e => e.k === k).map(text).join(' ');
    const known = new Set(['po', 'en', 'tc', 'ch', 'lore', 'lev']), strange = ents.filter(e => !known.has(e.k));
    if (strange.length) throw new Error(`${key}: entità mai viste nei dungeon: ${strange.map(e => e.k)}`);
    return {
      size: String(N), terrain: M.map(r => r.join('')).join('\n'), decor: cells((x, y) => DEC[y][x]), floor_styles: runs(i => RT55[i]),
      rooms: RM55.map(r => [r.x, r.y, r.w, r.h, r.ty].join()).join(' '), spawn: at(P), sanctuary: SAN55.map(v => v * 2).join(),
      portals: kind('po', e => `${e.st}:${e.to}:${at(e)}`), enemies: kind('en', e => `${e.t}:${at(e)}`),
      torches: kind('tc', e => Math.round(e.px * 100) + ',' + Math.round(e.py * 100)), chests: kind('ch', at), lore: kind('lore', e => `${e.id}:${at(e)}`), levers: kind('lev', at),
    };
  }

  // Come sono fatti muri, pavimenti e arredi di un dungeon: si girano parecchi piani e si tiene un esemplare per ogni forma.
  const INVISIBLE = 'nell\'originale non si vede';
  function dungeonPieces(id, notes, runs = 10, most = 8) {
    const groups = {}, seen = new Set();
    const keep = (group, draw, x, y, note) => {
      const blocks = blocksOf(record(draw).raw, x, y);
      if (!blocks.length) return false;
      const shape = group + JSON.stringify(blocks.map(b => b[6]).sort()), list = groups[group] ||= [];
      if (seen.has(shape) || list.length >= most) return true;
      seen.add(shape);
      list.push(notes.model({ blocks, ...(note ? { note } : {}) }, `dungeon/${id}/${group}`));
      return true;
    };
    // Un arredo che il gioco mette ma non disegna: la forma c'è (PR55), una riga di un altro file la salta.
    const furnish = (code, x, y) => {
      if (keep('arredo ' + code, () => fObj(x, y), x, y)) return;
      if (!PR55[code] || !keep('arredo ' + code, () => PR55[code](x, y, hh(x, y)), x, y, INVISIBLE + (M[y][x] === 6 ? ', ma blocca il passo' : ''))) throw new Error(`${id}: l'arredo ${code} non ha blocchi`);
    };
    for (let run = 0; run < runs; run++) for (let f = 1; f <= DG[id].fls; f++) {
      dungeonFloor(id, f, run, '');
      P.px = P.py = -99;
      for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
        const c = M[y][x], shade = hh(x, y);
        // I muri circondati da altri muri non si vedono: contano quelli che danno su una stanza.
        if (c === 1) { if ([[1, 0], [-1, 0], [0, 1], [0, -1]].some(([i, j]) => ![1, undefined].includes(M[y + j]?.[x + i]))) keep('muro', () => fObj(x, y), x, y) }
        else if (c === 2) keep('vasca', () => { WMODE = 1; try { floor(x, y, 2, shade) } finally { WMODE = 0 } }, x, y);
        else { keep('pavimento ' + (RT55[y * N + x] || 'semplice'), () => floor(x, y, 0, shade), x, y); if (DEC[y][x]) furnish(DEC[y][x], x, y) }
      }
      for (const e of ents) {
        if (e.k === 'en') continue;
        P.px = e.px + 1; P.py = e.py + 1.5;
        keep({ tc: 'torcia', ch: 'forziere', lore: 'diario', lev: 'leva' }[e.k] || `scala ${e.st}${e.seal ? ' chiusa' : ''}`, () => ent(e), e.px, e.py);
      }
    }
    return groups;
  }

  // ---------------------------------------------------------------- momenti della storia
  // Campi che dipendono solo da livello e difficoltà: li dà una formula, non un momento della storia.
  const STRENGTH = new Set(['hp', 'mx', 'at', 'xp', 'sp', 'cd', 'r', 'ag', 'bar86', 'bmx86', 'bt86', 'brf86', 'th86']);
  const sameText = (a, b) => JSON.stringify(a) === JSON.stringify(b);
  const cellMap = decor => { const m = new Map(); for (const code in decor) for (const c of decor[code]) m.set(c, code); return m };

  // Una zona con i modelli scritti per intero: fra due letture diverse il loro numero può cambiare, il contenuto no.
  function inline(key) {
    const notes = notebook(), z = zone(key, notes);
    for (const e of z.entities) if (e.m) e.m = { $inline: notes.models[e.m.$model] };
    return z;
  }

  // Che cosa cambia in una zona rispetto alla partita nuova. Vuoto se non cambia niente.
  function difference(a, b) {
    const d = {};
    const terrain = {}, decor = {};
    a.terrain.forEach((row, y) => { for (let x = 0; x < a.size; x++) if (row[x] !== b.terrain[y][x]) terrain[y * a.size + x] = +b.terrain[y][x] });
    if (Object.keys(terrain).length) d.terrain = terrain;
    const da = cellMap(a.decor), db = cellMap(b.decor);
    for (const [c, code] of db) if (da.get(c) !== code) decor[c] = code;
    for (const c of da.keys()) if (!db.has(c)) decor[c] = '';
    if (Object.keys(decor).length) d.decor = Object.fromEntries(Object.entries(decor).sort(([p], [q]) => p - q));
    if (!sameText(a.path_under_decor, b.path_under_decor)) d.path_under_decor = b.path_under_decor;
    if (!sameText(a.buildings, b.buildings) || !sameText(a.building_cells, b.building_cells)) { d.buildings = b.buildings; d.building_cells = b.building_cells }
    if (!sameText(a.spawn, b.spawn)) d.spawn = b.spawn;
    if (!sameText(a.pier, b.pier)) d.pier = b.pier || [];
    const definition = {};
    for (const f of new Set([...Object.keys(a.definition), ...Object.keys(b.definition)])) if (!sameText(a.definition[f], b.definition[f])) definition[f] = b.definition[f] ?? null;
    if (Object.keys(definition).length) d.definition = definition;
    // Le entità si riconoscono da chi sono e da dove stanno; quelle rimaste possono aver cambiato qualche campo.
    const who = e => JSON.stringify([e.k, e.nid, e.t, e.n, e.px, e.py, e.to, e.st, e.sid]);
    const pool = new Map();
    a.entities.forEach((e, i) => { const w = who(e); (pool.get(w) || pool.set(w, []).get(w)).push(i) });
    const added = [], addedAt = [], changed = [];
    b.entities.forEach((e, j) => {
      const list = pool.get(who(e));
      if (!list || !list.length) { added.push(e); addedAt.push(j); return }
      const i = list.shift(), old = a.entities[i], fields = {};
      for (const f of new Set([...Object.keys(old), ...Object.keys(e)])) if (!STRENGTH.has(f) && f !== 'id' && !sameText(old[f], e[f])) fields[f] = e[f] ?? null;
      if (Object.keys(fields).length) changed.push([i, fields, j]);
    });
    const removed = [...pool.values()].flat().sort((p, q) => p - q);
    if (added.length || removed.length || changed.length) d.entities = used({ removed, added, changed: changed.map(([i, f]) => [i, f]) });
    return { diff: d, addedAt, changedAt: changed.map(([i, , j]) => [i, j]) };
  }

  // La geometria delle sole cose cambiate, con la sua tavolozza.
  function geometryDifference(a, b, { addedAt, changedAt }) {
    const { palette, pieces, piece } = packer(), out = { palette, pieces }, night = {}, moving = {};
    let any = false;
    for (const kind of ['floors', 'objects', 'buildings']) {
      const cells = [], dark = [], alive = [], n = Math.max(a[kind].length, b[kind].length);
      for (let i = 0; i < n; i++) {
        const p = a[kind][i] ?? null, q = b[kind][i] ?? null;
        if (sameText(p, q)) continue;
        any = true;
        cells.push([i, piece(q && q.day)]);
        if (q && q.night) dark.push([i, piece(q.night)]);
        if (q && q.moving) alive.push(i);
      }
      if (cells.length) out[kind] = cells;
      night[kind] = dark; moving[kind] = alive;
    }
    if (addedAt.length) { out.added = addedAt.map(j => piece(b.entities[j] && b.entities[j].day)); if (out.added.some(p => p >= 0)) any = true; else delete out.added }
    const redrawn = changedAt.filter(([i, j]) => !sameText(a.entities[i], b.entities[j])).map(([i, j]) => [i, piece(b.entities[j] && b.entities[j].day)]);
    if (redrawn.length) { out.changed = redrawn; any = true }
    const lightsOf = s => KINDS.flatMap(k => s[k].flatMap(q => q ? q.lights : []));
    const lights = lightsOf(b);
    if (!sameText(lightsOf(a), lights)) { out.lights = lights; any = true }
    if (!any) return null;
    if (Object.keys(used(night)).length) out.night = used(night);
    if (Object.keys(used(moving)).length) out.moving = used(moving);
    return out;
  }

  // Un eroe a metà avventura, con lo zaino pieno di oggetti fatti dal gioco stesso: serve alle interfacce, finché non c'è una partita vera.
  function sampleHero() {
    start();
    __seed(14);
    const put = (slot, name, rarity, level) => { let it; do it = item(level, rarity, slot); while (it.r !== rarity || it.n !== name + RS[rarity]); return it };
    P.lv = 14; P.xp = 1480; P.g = 1286; P.pot = 5; P.st = 1; P.sh = SHARDS.slice(0, 3); P.gt = 2 * DAYM + 10 * 60 + 40;
    P.eq = { w: put('w', 'Spada', 3, 13), h: null, c: put('c', 'Corazza', 1, 12), s: put('s', 'Scudo', 2, 12) };
    P.inv = [put('h', 'Elmo', 0, 11), put('w', 'Lancia', 1, 13), put('s', 'Brocchiere', 0, 12), uniq('re_goblin', 12), put('c', 'Tunica', 2, 14), put('w', 'Ascia', 2, 13), put('h', 'Cappuccio', 1, 13),
      put('s', 'Pavese', 1, 13), arItem(AR[1], 13), put('w', 'Falce', 0, 14), put('c', 'Cotta di maglia', 0, 13), put('h', 'Corona', 3, 14), put('w', 'Bastone', 2, 14), put('w', 'Martello', 1, 14)];
    P.eq.w.up = 2; P.inv[3].lk = 1;
    recalc();
    P.hp = Math.round(P.mx * .72);
    const view = it => it && { name: it.n, slot: it.s, type: itype(it), rarity: it.r, base: it.v, power: iv(it), upgrade: it.up || 0, critical: it.cr || 0, life: it.hp || 0, price: it.p, locked: !!it.lk, arena: !!it.ar };
    const lunge = lgTypeOf(P.eq.w.n);
    return { level: P.lv, xp: P.xp, xp_needed: need(), life: P.hp, life_max: P.mx, stamina: Math.round(stMax() * .8), stamina_max: stMax(), gold: P.g, potions: P.pot, minutes: P.gt % DAYM, day: Math.floor(P.gt / DAYM) + 1,
      objective: storyObj(), lunge: { name: lunge.n, cooldown: lunge.cd }, attack: atk(), defense: def(), critical: crit(), capacity: INV, equipped: Object.fromEntries([...'whcs'].map(k => [k, view(P.eq[k])])), backpack: P.inv.map(view) };
  }

  return { sampleHero, start, enter, zone, rerolled, inline, survey, geometry, dungeonFloor, dungeonPieces, difference, geometryDifference, serializer, notebook, close, record, blocksOf, toModel, isModel, r3, r4,
    skipped: () => Object.fromEntries(Object.entries(ENTITY_SKIP).map(([k, v]) => [k, v[1]])), strength: () => [...STRENGTH] };
})();
