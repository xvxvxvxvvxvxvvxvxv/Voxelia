#!/usr/bin/env node
// Misura sul gioco originale quello che serve alle prove del mondo (tests/unit/{zone_links,shop,population}_test.gd):
//   node godot/tools/estrai/misura_mondo.mjs      riscrive tests/data/world_measures.json
// Prezzi di dodici giorni, vetrine, dove si arriva da ogni passaggio della fetta, chi c'è di giorno e di notte. Un minuto al massimo.
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../comune/ambiente.mjs';
import { openBrowser, openGame } from './gioco.mjs';

const limit = setTimeout(() => { console.error('✗ non finisce'); process.exit(2) }, 110000);
const browser = await openBrowser();
const { page, problems } = await openGame(browser, { seed: 1 });
await page.evaluate(`SET.cine=0;SET.film=0;SET.sf=0;SET.muOn=0;document.getElementById('nm').value='Eroe';begin(1,null);cl()`);
const measures = await page.evaluate(`(()=>{
  const at=(day,hour)=>{P.gt=(day-1)*1440+hour*60}, day=()=>at(1,8);
  // prezzi: [tappa, livello, giorno, evento, prezzi, offerte, differenza in percentuale con ieri]
  const K={pot:()=>25,pot5:()=>110,rnd:()=>60+P.lv*20,ela:()=>120,eld:()=>120,fr1:()=>100+P.lv*32,fr2:()=>300+P.lv*85,upg:()=>55,pick:()=>250,motel:()=>250,bag1:()=>1500,bag2:()=>5000,bag3:()=>15000,s_lunare:()=>14};
  const keys=Object.keys(K),prices=[];
  for(const st of[0,1])for(const lv of[1,5,6,10])for(let d=1;d<=12;d++){P.st=st;P.lv=lv;at(d,8);
    prices.push([st,lv,d,dayEv(d),keys.map(k=>px(k,K[k]())),keys.map(k=>offerQ(k,d)?1:0),keys.map(k=>Math.round((pf(k)/pf(k,dayN(-1))-1)*100))])}
  // vetrine: di ogni pezzo tipo, rarità, valore, prezzo di vendita, vita, elemento, nome, prezzo in vetrina
  const stock=[];
  for(const[st,lv,d]of[[0,1,1],[1,1,1],[1,7,5]])for(const id of['ugo','borin']){P.st=st;P.lv=lv;at(d,8);
    stock.push({id,stage:st,level:lv,day:d,items:stockOf(id).map(x=>[x.s,x.r,x.v,x.p,x.hp||0,x.el||'',x.n,x.price])})}
  // arrivi: [da, passaggio x, y, a, arrivo x, y] per ogni passaggio che si può raggiungere restando nella fetta
  P.st=1;P.lv=1;day();P.unl={};for(let i=1;i<7;i++)P.unl['room'+i]=1;
  const out=new Set(['arena','in_casino','desert','peaks','nord','campi','porto','rovine','in_serraglio','in_gazzetta']),seen={},arrivals=[],queue=['town'];
  while(queue.length){const from=queue.shift();if(seen[from])continue;seen[from]=1;load(from);
    for(const[to,x,y]of ents.filter(e=>e.k==='po').map(e=>[e.to,e.px,e.py])){if(out.has(to))continue;
      load(from);P.px=x;P.py=y;load(to,from);arrivals.push([from,x,y,to,P.px,P.py]);if(!seen[to])queue.push(to)}}
  const people=()=>ents.filter(e=>e.k==='npc').map(e=>{const d=e.hx!=null?homeDoor(e):null;return[e.nid,e.n,e.px,e.py,e.so==null?-1:e.so,d?d[0]:-1,d?d[1]:-1]});
  day();load('town');const by_day=people();at(1,2);load('town');const by_night=people();
  return{keys,prices,stock,arrivals,by_day,by_night}})()`);
await browser.close();
clearTimeout(limit);
if (problems.length) { console.error('✗', problems[0]); process.exit(1) }
const rows = list => '[\n' + list.map(row => '  ' + JSON.stringify(row)).join(',\n') + '\n ]';
writeFileSync(join(PROJECT, 'tests/data/world_measures.json'), '{\n' + Object.entries(measures).map(([name, value]) => ` "${name}": ${name === 'keys' ? JSON.stringify(value) : rows(value)}`).join(',\n') + '\n}\n');
console.log(`✓ ${measures.prices.length} righe di prezzi, ${measures.stock.length} vetrine, ${measures.arrivals.length} arrivi`);
