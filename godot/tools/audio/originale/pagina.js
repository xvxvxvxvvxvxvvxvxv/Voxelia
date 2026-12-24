// Gira dentro il gioco originale: al posto dell'uscita audio mette un registratore (OfflineAudioContext) e fa suonare il codice vero.
window.REG = {
  rate: 44100,
  // Lo stesso banco che il gioco costruisce in auInit(), con i volumi di partenza.
  desk(seconds) {
    const ac = AU.ac = new OfflineAudioContext(2, Math.ceil(seconds * REG.rate), REG.rate);
    AU.mg = ac.createGain(); AU.mg.connect(ac.destination); AU.mu = ac.createGain(); AU.mu.connect(AU.mg);
    AU.fd = ac.createGain(); AU.fd.connect(AU.mu); AU.sf = ac.createGain(); AU.sf.connect(AU.mg);
    const nb = AU.nb = ac.createBuffer(1, REG.rate * .5 | 0, REG.rate), d = nb.getChannelData(0);
    for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1;
    AU.rv = AU.rvIn = null; auVol();
    return ac;
  },
  pack(buffer) {
    REG.out = [0, 1].map(c => buffer.getChannelData(c));
    return { length: buffer.length, rate: buffer.sampleRate };
  },
  // Un pezzo di suono come testo: Playwright passa solo testo, e un brano intero in una volta è troppo.
  piece(channel, from, count) {
    const bytes = new Uint8Array(REG.out[channel].slice(from, from + count).buffer);
    let text = '';
    for (let i = 0; i < bytes.length; i += 32768) text += String.fromCharCode(...bytes.subarray(i, i + 32768));
    return btoa(text);
  },
  // Il brano gira due volte: si tiene il secondo giro, che ha già sotto le code del primo, come quando si ascolta giocando.
  async song(name) {
    __seed(1);
    const T = TRK[name], spb = T.spb || 16, dt = 60 / T.bpm / 4, bars = [...T.form].reduce((a, k) => a + T.parts[k].ch.length, 0), seconds = bars * spb * dt;
    const ac = REG.desk(seconds * 2 + .1);
    AU.tr = AU.want = name;
    for (let n = 0; n < bars * 2 * spb; n++) mstep(T, n % spb, Math.floor(n / spb), .05 + n * dt, dt, spb);
    return { ...REG.pack(await ac.startRendering()), from: Math.round((seconds + .05) * REG.rate), count: Math.round(seconds * REG.rate) };
  },
  // Un momento di gioco: fotogramma per fotogramma il registratore si ferma, il gioco fa un passo, il registratore riparte.
  async moment(play, seconds) {
    const ac = REG.desk(seconds), frames = Math.floor(seconds * 60) - 1;
    for (let f = 1; f <= frames; f++) ac.suspend(f / 60).then(() => { try { play(f); upd(1 / 60) } finally { ac.resume() } });
    return REG.pack(await ac.startRendering());
  },
};
// Campo libero, nessuno intorno, l'eroe pronto. `foe` mette un bersaglio che non reagisce.
{
  const field = () => {
    Object.assign(SET, { lang: 'it', xmas: 0, film: 0, cine: 0 }); evNow = () => null;
    __seed(7); started = 0; begin(1, null); PM = 0; P.cb19 = 1; recalc(); P.hp = P.mx; load('forest'); PM = 0; ents = []; fx = []; PJ = []; pop = [];
    for (let y = 1; y < N - 1; y++) for (let x = 1; x < N - 1; x++) { M[y][x] = 0; DEC[y][x] = '' }
    Object.assign(P, { px: 20.5, py: 20.5, dr: [1, 0], path: [], tg: null, dm: null, iv: 0, dgc: 0, sk: 0, pc: 0, sta: stMax() });
    Object.assign(CMB, { cur: null, step: -1, end: -9, buf: 0, ch: null, press: -9, land: null, spin: null, dash: null, proj: [] });
  };
  const foe = (o = {}) => { const e = mk('goblin', 20, 20); Object.assign(e, { px: P.px + 1, py: P.py, hp: 1e6, mx: 1e6, sp: 0, at: 1, cd: 1e9, cdt: 1e9 }, o); ents.push(e); return e };
  const once = act => f => { if (f === 2) act() };
  // Un tiro fisso: così un colpo è critico, o non lo è, quando lo si vuole registrare.
  const fixed = (value, act) => { const r = Math.random; Math.random = () => value; try { act() } finally { Math.random = r } };
  window.MOMENTI = {
    fendente: () => { field(); return once(() => cbDo(0)) },
    fendente_pesante: () => { field(); return once(() => cbDo(2)) },
    colpo: () => { field(); foe(); return f => { if (f === 2) cbDo(0); fixed(.99, () => { if (CMB.cur && !CMB.cur.hit) upd(0) }) } },
    critico: () => { field(); foe(); P.pf = 3; return once(() => cbDo(0)) },
    colpo_caricato: () => { field(); foe(); return once(() => cbHeavy(1)) },
    affondo: () => { field(); foe({ px: P.px + 2.5 }); return once(() => lunge()) },
    capriola: () => { field(); return once(() => dodge()) },
    // Solo l'avviso: il colpo che lo segue è un altro suono, e così la freccia che arriva più sotto.
    avviso_nemico: () => { field(); const e = foe(); return f => { if (f === 2) rxWind(e); if (f === 12) e.wu = null } },
    schivata_perfetta: () => { field(); const e = foe(); let ready = 0; return f => { if (f === 1) { rxWind(e); ready = f } if (f === 16) dodge() } },
    colpo_perfetto: () => { field(); return once(() => cbDo(1, { perf: 1 })) },
    parata: () => { field(); const e = foe({ th86: 6 }); e.gd86 = t + 5; return once(() => hurtE(e, 10, 0, 0)) },
    eroe_colpito: () => { field(); return once(() => hurtP(20)) },
    pozione: () => { field(); P.pot = 3; P.hp = 5; return once(() => pot()) },
    morte_nemico: () => { field(); const e = foe({ hp: 1 }); return once(() => { hurtE(e, 10, 0, 0) }) },
    arco: () => { field(); const e = foe({ px: P.px + 5 }); return f => { if (f === 2) shoot(e, P); if (f === 12) PJ = [] } },
    magia: () => { field(); P.eq.w = { u: 'reg', s: 'w', r: 0, v: 3, n: 'Bastone', p: 0 }; recalc(); return once(() => cbDo(0)) },
  };
}
