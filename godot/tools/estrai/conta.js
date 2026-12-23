// Gira DENTRO la pagina del gioco e serve solo alla prova: rilegge il gioco per conto suo, senza usare niente
// dell'estrattore (pagina.js). Se i due codici danno gli stessi conti, l'estrazione è giusta.
window.Conta = (() => {
  const round = (v, places) => { const k = 10 ** places; return Math.round(v * k) / k + 0 };
  const hex = c => '#' + x3Col(c).map(v => Math.min(255, Math.max(0, Math.round(v))).toString(16).padStart(2, '0')).join('');
  const isBlock = b => Array.isArray(b) && b.length > 6 && /^(#|rgb|hsl)/.test(String(b[6])) && [0, 1, 2, 3, 4, 5].every(i => Number.isFinite(b[i]));
  const isModel = v => Array.isArray(v) && v.length > 0 && v.every(isBlock);
  const blockText = b => [round(b[0], 4), round(b[1], 4), round(b[2], 3), round(b[3], 4), round(b[4], 4), round(b[5], 3), hex(b[6]),
    round(b[7] ?? 1, 3), round(b[8] ?? 0, 4)].join(' ');

  // Una riga per ogni valore di una tabella: «percorso = valore».
  function lines(name) {
    const out = [];
    const walk = (v, path) => {
      if (v === undefined || v === null) return out.push(path + ' = ∅');
      if (typeof v === 'function') return out.push(path + ' = ƒ');
      if (typeof v !== 'object') return out.push(path + ' = ' + JSON.stringify(v));
      if (v instanceof RegExp) return out.push(path + ' = ' + v);
      if (v instanceof Set) return [...v].forEach((x, i) => walk(x, `${path}{${i}}`));
      if (v instanceof Map) return [...v].forEach(([k, x]) => walk(x, `${path}{${k}}`));
      if (isModel(v)) {
        v.forEach((b, i) => out.push(`${path}[${i}] = ${blockText(b)}`));
        for (const g in v.g || {}) out.push(`${path}.g.${g} = ${v.g[g].join()}`);
        for (const p of ['kind', 'an', 'fem', 'top']) if (v[p] != null) out.push(`${path}.${p} = ${JSON.stringify(typeof v[p] === 'number' ? round(v[p], 3) : v[p])}`);
        return;
      }
      if (Array.isArray(v)) for (let i = 0; i < v.length; i++) walk(v[i], `${path}[${i}]`);
      for (const k of Object.keys(v)) if (!Array.isArray(v) || !/^\d+$/.test(k)) walk(v[k], `${path}.${k}`);
      if (Array.isArray(v) && !v.length) out.push(path + ' = []');
      if (!Array.isArray(v) && !Object.keys(v).length) out.push(path + ' = {}');
    };
    walk((0, eval)(name), name);
    return out;
  }

  // Le memorie che passano da una zona all'altra.
  const clean = () => { EV46.sp = {}; TOR.run = null; CAVA = null; CU9O = null; OL.arr = 0; A3FP = 0 };

  function start(js) {
    Object.assign(SET, { lang: 'it', xmas: 0, film: 0, cine: 0, mv: 0 });
    evNow = () => null;
    clean();
    LS.del(CRK80); LS.del(DIMK);
    __seed(1);
    begin(1, null);
    try { cl() } catch { /* nessuna finestra aperta */ }
    if (js) (0, eval)(js);
    window.__save = JSON.stringify(P);
    window.__stored = JSON.stringify(localStorage);
  }

  function enter(key, salt = '') {
    P = JSON.parse(window.__save);
    clean();
    localStorage.clear();
    Object.entries(JSON.parse(window.__stored)).forEach(([k, v]) => localStorage.setItem(k, v));
    ents = [];
    __seed(hs(key + salt));
    load(key, 'town');
    try { cl() } catch { /* nessuna finestra aperta */ }
    if (Zk !== key) throw new Error(`volevo ${key}, sono in ${Zk}`);
  }

  // Certe tabelle si riempiono solo entrando nelle zone.
  const visit = () => { start(); for (const key of Object.keys(Z)) enter(key); start() };

  const add = (o, k, n = 1) => { o[k] = (o[k] || 0) + n; return o };

  // I conti di una zona. `solid` conta anche i blocchi disegnati, passando dalla funzione con cui il gioco prepara la vista 3D.
  function zone(key, solid) {
    enter(key);
    const r = { size: N, terrain: {}, decor: {}, buildings: BM ? TB.length : 0, buildingCells: 0, entities: {}, names: 0, enemies: {}, doors: [], spawn: [Math.floor(P.px), Math.floor(P.py)], pier: [...PIERD].sort((a, b) => a - b) };
    for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
      add(r.terrain, M[y][x]);
      if (DEC[y][x]) add(r.decor, DEC[y][x]);
      if (BM && BM[y][x] >= 0) r.buildingCells++;
    }
    for (const e of ents) {
      add(r.entities, e.k);
      if (e.n) r.names += e.n.length;
      if (e.k === 'en') add(r.enemies, e.t);
      if (e.k === 'po') r.doors.push(e.to);
    }
    r.doors.sort();
    if (solid) {
      P.px = P.py = -99; NK = 0; DK = 0;
      D3.vx = 0;
      r.boxes = 0; r.volume = 0; r.wallCells = 0;
      for (let y = 0; y < N; y++) for (let x = 0; x < N; x++) {
        const S = [], D = [], L = [];
        d3Tile(x, y, S, D, L, 0);
        if (D.length) for (const v of d3Rec(() => fObj(x, y), 1, 0)) S.push(v);
        r.boxes += S.length / 10;
        for (let i = 0; i < S.length; i += 10) r.volume += Math.abs(S[i + 3]) * S[i + 4] * (S[i + 5] + 1);
      }
      r.volume = Math.round(r.volume);
    }
    return r;
  }

  // Chi e che cosa c'è in una zona con un caso diverso: farfalle e lucciole a parte, che volano dove capita.
  function where(key, salt) {
    enter(key, '#' + salt);
    return M.map(r => r.join('')).join() + ents.filter(e => !['bf', 'ff'].includes(e.k)).map(e => [e.k, e.t, e.nid, e.n, e.px, e.py].join()).sort().join(' ');
  }
  const wall = (i, h) => { NK = 0; return d3Rec(() => EWAL[i].f(0, 0, h, EWAL[i].c), 1, 0).length / 10 };

  // Le parti di gioco che l'estrattore deve spiegare: tutto ciò che non è un dato.
  function odd(name) {
    return lines(name).filter(l => l.endsWith(' = ƒ') || l.endsWith(' = ∅')).map(l => l.replace(/ = (ƒ|∅)$/, (_, m) => m === 'ƒ' ? ' ƒ' : ' ∅'));
  }

  return { lines, start, enter, visit, zone, odd, where, wall };
})();
