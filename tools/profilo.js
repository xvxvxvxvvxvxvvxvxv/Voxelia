#!/usr/bin/env node
// Uso: node tools/profilo.js gioco [file HTML] | node tools/profilo.js server [giocatori]
const path = require('node:path');
const { setTimeout: delay } = require('node:timers/promises');
const root = path.resolve(__dirname, '..');
const ms = n => Number(n.toFixed(2));

if (require.main !== module && process.send) {
  // Precaricato soltanto nel server locale di prova, con un canale IPC privato.
  const fs = require('node:fs');
  const { monitorEventLoopDelay } = require('node:perf_hooks');
  const histogram = monitorEventLoopDelay({ resolution: 5 });
  const savePath = process.env.DATA_FILE + '.tmp';
  const writeFile = fs.writeFile, rename = fs.rename;
  let saves = [], pendingSave;
  fs.writeFile = function(file, data, ...rest) {
    if (file === savePath) {
      pendingSave = { start: performance.now(), bytes: Buffer.byteLength(data) };
    }
    return writeFile.call(this, file, data, ...rest);
  };
  fs.rename = function(file, target, callback) {
    if (file !== savePath || !pendingSave) return rename.call(this, file, target, callback);
    const save = pendingSave;
    pendingSave = undefined;
    return rename.call(this, file, target, error => {
      saves.push({ bytes: save.bytes, ms: ms(performance.now()-save.start), ok: !error });
      callback(error);
    });
  };
  histogram.enable();
  process.on('message', cmd => {
    if (cmd !== 'start' && cmd !== 'sample') return;
    if (cmd === 'start') { histogram.reset(); saves = []; }
    const mb = process.memoryUsage();
    process.send({ p95EventLoopMs: ms(histogram.percentile(95) / 1e6), maxEventLoopMs: ms(histogram.max / 1e6),
      rssMiB: ms(mb.rss / 1048576), heapMiB: ms(mb.heapUsed / 1048576), saves });
  });
}

async function profileGame(file) {
  const { pathToFileURL } = require('node:url');
  const { chromium } = require('playwright');
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH || undefined });
  const output = [];
  try {
    for (const use3d of [false, true]) {
      const page = await browser.newPage({ viewport: { width: 1280, height: 720 }, deviceScaleFactor: 1 });
      const errors = [];
      page.on('pageerror', e => errors.push(e.message));
      await page.goto(pathToFileURL(path.resolve(file || path.join(root, 'voxelia.html'))).href);
      await page.evaluate(use3d => {
        SET.film = SET.cine = SET.dyn = SET.fpsmax = 0;
        localStorage.setItem('voxelia_intro','1');
        localStorage.setItem('voxelia_unl55',JSON.stringify({ow:1}));
        D3.on = +use3d;
        D3.q = 2;
        const stats = window.voxeliaProfile = { regions: [], backdropGenerationMs: 0 };
        const region = twRegGen, backdrop = d3Backdrop;
        twRegGen = function(key) {
          const cached = TWW.cache.has(key), start = performance.now();
          const data = region(key);
          stats.regions.push({ key, cached, ms: performance.now()-start });
          return data;
        };
        d3Backdrop = function() {
          const start = performance.now();
          const result = backdrop();
          stats.backdropGenerationMs = performance.now()-start;
          return result;
        };
      }, use3d);
      for (const zone of ['town', 'cripta@2', 'tw:0,0', 'tw:1,0']) {
        const row = await page.evaluate(async ({ zone, use3d }) => {
          const next = () => new Promise(resolve => requestAnimationFrame(resolve));
          let previous = await next();
          const stats = window.voxeliaProfile;
          stats.regions.length = 0;
          stats.backdropGenerationMs = 0;
          const beginAt = performance.now();
          if (zone === 'town') begin(1, null);
          else if (zone === 'tw:0,0') {
            toMenu();
            owGo(1, null);
            for(let i=0;i<5;i++){if(INTRO)introEnd();if(CN)cineSkip()}
            if (Zk !== zone) load(zone, Zk);
          } else if (zone === 'tw:1,0') {
            P.px = TWW.m + TWR + 1.5;
            camX = PX(P.px, P.py);
            camY = PY(P.px, P.py, 10);
            twShift(1, 0);
          } else load(zone, Zk);
          if (PM) cl();
          const synchronousLoadMs = performance.now() - beginAt;
          let readyAt, transitionMaxMs = 0;
          const stable = [];
          while (performance.now() - beginAt < 12000) {
            const now = await next(), gap = now - previous;
            previous = now;
            if (readyAt === undefined) {
              transitionMaxMs = Math.max(transitionMaxMs, gap);
              if (use3d && D3.ok === false) throw new Error('WebGL2 non disponibile');
              if (started && Zk === zone && (!use3d || (D3.act && D3.zk === Zk))) readyAt = now;
            } else {
              stable.push(gap);
              if (now - readyAt >= 2000) {
                stable.sort((a, b) => a - b);
                return { zone, view: use3d ? '3D' : '2D', synchronousLoadMs, transitionMaxMs,
                  readyMs: readyAt - beginAt, samples: stable.length,
                  frameP95Ms: stable[Math.ceil(stable.length * .95) - 1], frameMaxMs: stable[stable.length - 1],
                  chunksMs: use3d ? D3.bt : null, backdropMs: use3d ? D3.bdt : null,
                  backdropGenerationMs: use3d ? stats.backdropGenerationMs : null, regions: stats.regions };
              }
            }
          }
          throw new Error('Scena non pronta: ' + zone + ' / ' + Zk);
        }, { zone, use3d });
        output.push(row);
      }
      if (errors.length) throw new Error(errors.join('\n'));
      await page.close();
    }
  } finally { await browser.close(); }
  return output;
}

async function profileServer(count = 24) {
  if (!Number.isInteger(count) || count < 8 || count > 40) throw new Error('Scegli da 8 a 40 giocatori');
  if (typeof WebSocket !== 'function') throw new Error('La prova del server richiede Node.js 22+');
  const fs = require('node:fs');
  const os = require('node:os');
  const net = require('node:net');
  const { fork } = require('node:child_process');
  const { once } = require('node:events');
  const { randomBytes } = require('node:crypto');
  const port = await new Promise((resolve, reject) => {
    const socket = net.createServer().on('error', reject).listen(0, '127.0.0.1', () => {
      const port = socket.address().port;
      socket.close(() => resolve(port));
    });
  });
  const tmp = fs.realpathSync(os.tmpdir());
  const directory = fs.mkdtempSync(path.join(tmp, 'voxelia-profilo-'));
  const players = [];
  const password = randomBytes(18).toString('hex');
  let server;
  const output = [];
  try {
    const plugins = path.join(directory, 'plugins');
    const data = path.join(directory, 'data.json');
    fs.writeFileSync(data, JSON.stringify({ cfg: { maxp: count } }));
    fs.cpSync(path.join(root, 'plugins'), plugins, { recursive: true });
    server = fork(path.join(root, 'server.js'), [], { cwd: root, execArgv: ['--require', __filename],
      stdio: ['ignore', 'ignore', 'inherit', 'ipc'], env: { ...process.env, PORT: String(port), VOXELIA_HOST: '127.0.0.1', ADMIN_PASSWORD: password,
        DATA_FILE: data, MONDI_DIR: path.join(directory, 'mondi'), PLUGINS_DIR: plugins, TLS_CERT: '', TLS_KEY: '' } });
    const url = 'http://127.0.0.1:' + port;
    for (let attempts = 0;; attempts++) {
      try {
        const health = await fetch(url + '/salute', { signal: AbortSignal.timeout(1000) });
        if (health.ok) break;
        throw new Error('Controllo di salute fallito: ' + health.status);
      }
      catch (err) { if (attempts === 30 || server.exitCode !== null) throw err; }
      await delay(100);
    }
    const archive = (await (await fetch(url + '/versioni')).json()).versioni;
    const adminPost = async (endpoint, body, cookie) => {
      const headers = { 'content-type':'application/json', 'x-voxelia':'1' };
      if (cookie) headers.cookie = cookie;
      const response = await fetch(url + '/admin/' + endpoint, { method:'POST', headers,
        body:JSON.stringify(body), signal:AbortSignal.timeout(3000) });
      if (!response.ok) throw new Error('Richiesta al pannello di prova fallita: ' + response.status);
      await response.json();
      return response.headers;
    };
    const logIn = await adminPost('login', { pw:password });
    const cookie = (logIn.get('set-cookie') || '').split(';')[0];
    if (!cookie) throw new Error('Sessione admin di prova assente');
    const metric = async cmd => {
      const reply = once(server, 'message', { signal: AbortSignal.timeout(3000) });
      server.send(cmd);
      return (await reply)[0];
    };
    for (const size of [4, count]) {
      let bytes = 0, messages = 0;
      for (let i=0;i<count;i++) {
        const room = 'profilo' + Math.floor(i / size);
        const ws = new WebSocket('ws://127.0.0.1:' + port + '/ws');
        const send = msg => ws.send(JSON.stringify(msg));
        const player = { ws, presence: x => send({ t:'p', d:{ rm:room+'-town', zk:'town', x, y:12, lv:1, hp:50, mx:50 } }) };
        players.push(player);
        await new Promise((resolve, reject) => {
          const timeout = setTimeout(() => reject(new Error('Ingresso WebSocket scaduto')), 3000);
          ws.addEventListener('open', () => send({ t:'hello', name:'Eroe'+i, code:room }), { once:true });
          ws.addEventListener('error', () => { clearTimeout(timeout); reject(new Error('Connessione WebSocket fallita')); }, { once:true });
          ws.addEventListener('message', ({ data }) => {
            const message = JSON.parse(data);
            if (message.t === 'id') { clearTimeout(timeout); resolve(); }
            if (message.t === 'kick') { clearTimeout(timeout); reject(new Error(message.s)); }
            if (message.t === 's') { bytes += Buffer.byteLength(data); messages++; }
          });
        });
        player.presence(12);
      }
      let step = 0;
      const movement = setInterval(() => { step++; for (const p of players) p.presence(12 + step % 12 / 10); }, 100);
      try {
        await delay(750);
        for (const sample of ['steady', 'archive', 'save']) {
          await metric('start');
          bytes = messages = 0;
          const start = performance.now();
          let coldDownloadMs = null;
          if (sample === 'save') await adminPost('api/act', { a:'cfg', c:{ motd:'Profilo ' + size } }, cookie);
          if (sample === 'archive' && archive.length) {
            const version = archive[size === 4 ? 0 : Math.min(1,archive.length-1)].v;
            const response = await fetch(url + '/versioni/' + version + '/', { headers:{'accept-encoding':'gzip'}, signal:AbortSignal.timeout(10000) });
            if (!response.ok || response.headers.get('content-encoding') !== 'gzip') throw new Error('Archivio gzip non disponibile');
            await response.arrayBuffer();
            coldDownloadMs = ms(performance.now()-start);
          }
          await delay(Math.max(0, 4000-(performance.now()-start)));
          const seconds = (performance.now()-start)/1000;
          const totals = { presenceMessagesPerSecond:ms(messages/seconds), presenceBytesPerSecond:ms(bytes/seconds) };
          const system = await metric('sample');
          if (sample === 'save' && !system.saves.some(s => s.ok)) throw new Error('Nessun salvataggio completato durante la prova');
          output.push({ players:count, playersPerRoom:size, sample, coldDownloadMs, ...totals, ...system });
        }
      } finally { clearInterval(movement); }
      for (const {ws} of players.splice(0)) ws.close();
      await delay(250);
    }
  } finally {
    for (const {ws} of players) ws.close();
    if (server && server.exitCode === null && server.signalCode === null) {
      const closed = once(server,'exit');
      server.kill();
      await closed;
    }
    if (path.dirname(fs.realpathSync(directory)) === tmp) fs.rmSync(directory, { recursive:true, force:true });
  }
  return output;
}

if (require.main === module) {
  const [mode, option] = process.argv.slice(2);
  const run = mode === 'gioco' ? () => profileGame(option) : mode === 'server' ? () => profileServer(option === undefined ? undefined : Number(option)) : null;
  if (!run) { console.error('Uso: node tools/profilo.js gioco [file HTML] | server [giocatori]'); process.exitCode = 1; }
  else run().then(rows => console.log(JSON.stringify(rows, (_, value) => typeof value === 'number' ? ms(value) : value, 2)))
    .catch(error => { console.error(error.cause?.message || error.message); process.exitCode = 1; });
}
