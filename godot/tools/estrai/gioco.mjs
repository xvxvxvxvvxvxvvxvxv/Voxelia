// Apre il gioco originale in un browser nascosto, sempre nello stesso modo: stesso caso, stessa data, orologio fermo,
// niente rete, niente tema natalizio. Due aperture danno gli stessi dati, byte per byte.
import { createRequire } from 'node:module';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { REPO } from '../comune/ambiente.mjs';

// Un giorno qualunque di giugno: nessuna festa, nessun tema stagionale.
const START = new Date('2026-06-15T10:00:00');

export async function openBrowser() {
  const require = createRequire(join(REPO, 'package.json'));
  let chromium;
  try {
    ({ chromium } = require('playwright'));
  } catch {
    throw new Error('Manca Playwright: lancia «npm ci» nella cartella principale, poi «npx playwright install chromium».');
  }
  // Nessun nome si risolve: l'originale non può mandare né ricevere niente.
  return chromium.launch({ args: ['--host-resolver-rules=MAP * ~NOTFOUND'] });
}

// `scripts` sono i file da caricare nella pagina dopo il gioco.
export async function openGame(browser, { seed = 1, scripts = [] } = {}) {
  const context = await browser.newContext({ viewport: { width: 1280, height: 720 }, locale: 'it-IT', timezoneId: 'Europe/Rome' });
  const page = await context.newPage();
  const problems = [];
  page.on('pageerror', e => problems.push('errore nella pagina: ' + e.message.split('\n')[0]));
  page.on('request', r => { if (!/^(file|data|blob):/.test(r.url())) problems.push('il gioco ha chiesto ' + r.url().slice(0, 120)) });
  await page.clock.install({ time: START });
  await page.clock.pauseAt(new Date(+START + 1000));
  await page.addInitScript(first => {
    let state = first | 0;
    window.__seed = value => { state = value | 0 };
    Math.random = () => {
      state = state + 0x6D2B79F5 | 0;
      let t = Math.imul(state ^ state >>> 15, 1 | state);
      t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t;
      return ((t ^ t >>> 14) >>> 0) / 4294967296;
    };
    // Nessun fotogramma: qui si legge, non si disegna. Il ciclo di disegno rallenterebbe tutto di molte volte.
    window.requestAnimationFrame = () => 0;
    localStorage.setItem('voxelia_intro', '1');
    localStorage.setItem('voxelia_tour', '1');
  }, seed);
  await page.goto(pathToFileURL(join(REPO, 'voxelia.html')).href);
  // Le cose che il gioco rimanda di qualche istante, in ordine e una volta sola. Poi il tempo resta fermo.
  await page.clock.runFor(2000);
  for (const path of scripts) await page.addScriptTag({ path });
  return { page, problems, close: () => context.close() };
}
