#!/usr/bin/env node
// Eroi veri per le prove dell'importazione, fatti e riletti dal gioco originale (niente è scritto a mano):
//   node godot/tools/estrai/eroe_di_prova.mjs                     rifà tests/data/eroi/ (file esportati e quello che l'originale ne pensa)
//   node godot/tools/estrai/eroe_di_prova.mjs --controlla=FILE    fa importare un file all'originale e dice com'è l'eroe
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { openBrowser, openGame } from './gioco.mjs';

const FOLDER = join(PROJECT, 'tests/data/eroi');
const check = (process.argv.find(a => a.startsWith('--controlla=')) || '').slice(12);
const limit = setTimeout(() => { console.error('tempo scaduto'); process.exit(2) }, 90000);

// Quello che serve nella pagina: l'esportazione vera, con il file raccolto invece che scaricato, e la fotografia di un eroe.
function helpers() {
  SET.lang = 'it'; SET.film = 0; SET.cine = 0;
  window.setTimeout = () => 0;
  window.exported = kind => {
    let text = '', name = '';
    const blob = window.Blob, click = HTMLAnchorElement.prototype.click;
    window.Blob = function (parts) { text = parts.join(''); return new blob(parts) };
    HTMLAnchorElement.prototype.click = function () { name = this.download };
    try { hxExport(kind) } finally { window.Blob = blob; HTMLAnchorElement.prototype.click = click }
    return { text, name };
  };
  window.portrait = () => ({
    name: NET.name, level: P.lv, xp: P.xp, gold: P.g, potions: P.pot, life: P.hp, life_max: P.mx, attack: atk(), defense: def(), critical: crit(),
    xp_needed: need(), capacity: INV, minutes: P.gt, kills: P.kills, difficulty: DFS.indexOf(DF), stage: P.st, step: P.a1x.s, count: P.a1x.kc | 0,
    chapters: Object.keys(P.a1x.ch), objective: storyObj(1), shards: P.sh.slice(), runs: P.runs, wins: P.done, lore: P.lore.slice(),
    secrets: Object.keys(P.sec || {}), karma: karma(), path: stPath(), look: P.ap, resources: P.res, quests: P.q.map(q => [q.id, q.npc, q.c]),
    done: P.qd, offers: Object.fromEntries(Object.keys(NPCS).filter(id => NPCS[id].qs).map(id => [id, qAvail(id)]).filter(x => x[1])),
    worn: Object.fromEntries([...'whcs'].filter(s => P.eq[s]).map(s => [s, [iname(P.eq[s]), itype(P.eq[s]), iv(P.eq[s])]])),
    bag: P.inv.map(it => [iname(it), itype(it), iv(it)]), stash: P.stash.map(it => [iname(it), itype(it), iv(it)]), zone: Zk, at: [P.px, P.py],
  });
}

// A metà strada: capitolo 1 finito, frammento della Tana preso, missioni aperte, zaino misto, baule pieno.
function midway() {
  const npc = id => ents.find(e => e.k === 'npc' && e.nid === id), kill = (...kinds) => kinds.forEach(t => questKill({ t, px: P.px, py: P.py }));
  const listen = id => { act(npc(id)); a1Talk(); while (A1SAY) a1Page(); cl() };
  $('nm').value = "Èroe d'Oro!"; localStorage.removeItem(SAVEK);
  P = null; APM = apFix({ sk: 2, hs: 3, hc: 4, ec: 1, bd: 1, tu: 2, pa: 1, ca: 3, sz: 2, hh: 0, xh: 0 }); begin(1, null); cl();
  load('in_castle'); PA = npc('re'); pn('npc'); story(1); cl(); listen('ciambellano');
  load('town'); listen('marcus'); qAccept('marcus', 'c1'); qAccept('tommaso', 't1'); qAccept('mira', 'm1');
  load('forest'); cl(); kill('goblin', 'arciere', 'goblin', 'goblin', 'arciere', 'goblin', 'lupo', 'lupo', 'lupo', 'slime', 'slime', 'slime'); cl();
  load('town'); listen('marcus'); questTalk('gatto');
  gainXP(700); P.sec = {}; load(SECD.c1[0]); secretFind('c1'); cl();
  P.lore = ['tana1', 'tana2']; P.runs = { tana: 1 }; P.done = { tana: 1 }; stFix().b.tana = 1; P.sh = ['tana'];
  P.res = { lunare: 4, legna: 2 }; P.bag = 1; INV = 24 + BAGS[1].s; P.kills = 31; P.gt = 480 + 1440 + 372.35; P.g = 1234; P.pot = 6;
  __seed(818);
  for (let i = 0; i < 9; i++) gain(item(P.lv + 1)); gain(uniq('re_goblin', P.lv)); gain(arItem(AR[1], P.lv)); P.inv[2].lk = 1; P.inv[4].up = 3;
  for (const s of 'whcs') { const i = P.inv.findIndex(it => it.s === s && !it.ar); if (i >= 0) { const it = P.inv.splice(i, 1)[0]; if (P.eq[s]) P.stash.push(P.eq[s]); P.eq[s] = it } }
  for (let i = 0; i < 200; i++) wmHit();
  recalc(); P.hp = P.mx - 17; load('town'); save();
}

function import_text(text) {
  localStorage.removeItem(SAVEK);
  const found = hxCheck(text);
  if (!found.ok) return { error: found.err };
  if (!hxImportText(text)) return { error: 'non importato' };
  const save = LS.get(SAVEK, null); $('nm').value = ''; begin(save.df, save); cl();
  return portrait();
}

const browser = await openBrowser();
try {
  const game = await openGame(browser);
  await game.page.evaluate(`(${helpers})();window.import_text=${import_text}`);
  if (check) {
    console.log(JSON.stringify(await game.page.evaluate(text => import_text(text), readFileSync(check, 'utf8')), null, 1));
  } else {
    mkdirSync(FOLDER, { recursive: true });
    const made = await game.page.evaluate(`(() => { (${midway})(); const file = exported('story'); started = 0; return { ...file, truth: import_text(file.text) } })()`);
    writeFileSync(join(FOLDER, 'meta_avventura.voxelia-eroe.json'), made.text);
    writeFileSync(join(FOLDER, 'meta_avventura.atteso.json'), JSON.stringify({ file: made.name, ...made.truth }, null, 1));
    console.log(made.name, made.text.length, 'caratteri');
  }
  if (game.problems.length) { console.error(game.problems.slice(0, 5).join('\n')); process.exitCode = 1 }
} finally { clearTimeout(limit); await browser.close() }
