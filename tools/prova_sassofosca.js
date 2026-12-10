// Come tools/prova.js: eseguire dopo build.sh, con Playwright e Chromium.
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright');

async function main(){
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
  try{
    const page=await browser.newPage();
    const errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    await page.goto(pathToFileURL(process.argv[2]||path.resolve(__dirname,'../voxelia.html')).href);
    const legacy=await page.evaluate(()=>{
      SET.film=0;SET.cine=0;owGo(1,null);owRefresh();owTake(0);save();
      const old=LS.get(OWK,null);
      old.p.tw.seed=17;old.p.g=731;
      return old;
    });
    const resume=async(saved,room='')=>{
      await page.reload();
      await page.evaluate(({saved,room})=>{
        SET.film=0;SET.cine=0;SET.lang='it';
        const s=saved||LS.get(OWK,null);
        owMenu();($('owrc')||$('rc')).value=room;owGo(s.df,s);cl();
      },{saved,room});
    };
    const board=async()=>{
      await page.evaluate(()=>{OW.tab='off';act(ents.find(e=>e.k==='owb'))});
      return page.locator('#pn');
    };
    const plaza=()=>page.evaluate(()=>{
      const [x,y]=twHub(0,0),d=bfs(P.px|0,P.py|0);
      const reachable=k=>{
        const e=ents.find(e=>e.k===k);
        return !!e&&d.some((n,i)=>n>=0&&Math.hypot(i%N+.5-e.px,Math.floor(i/N)+.5-e.py)<1.7);
      };
      return {base:TWW.cache.get(Zk).M[y-2][x],water:M[y-2][x],name:ZZ.n,
        reserve:acquaRiserva(acquaStato()),gold:P.g,gate:reachable('chiusa'),tank:reachable('cisterna')};
    });
    const disegnoCisterna=()=>page.evaluate(()=>{
      const colori=[],disegna=box;
      try{
        box=(x,y,z,w,d,h,colore)=>colori.push(colore);
        ent(ents.find(e=>e.k==='cisterna'));
      }finally{box=disegna}
      return colori;
    });
    await resume(legacy);
    assert.equal(await page.evaluate(()=>P.ow.act[0].id),legacy.p.ow.act[0].id);
    assert.deepEqual(await plaza(),{base:2,water:6,name:'Sassofosca',reserve:0,gold:731,gate:true,tank:true});
    const terrain=()=>page.evaluate(()=>{
      const [x,y]=twHub(0,0),base=TWW.cache.get(Zk).M;
      const changed=M.flatMap((row,j)=>row.flatMap((v,i)=>v!==base[j][i]?[i+','+j]:[]));
      const basin=[x+','+(y-2),(x+1)+','+(y-2),x+','+(y-1),(x+1)+','+(y-1)];
      if(changed.some(k=>!basin.includes(k)))throw Error('Modifica fuori dalla cisterna');
      return ['tw:0,0','tw:-1,0','tw:-1,-1'].map(k=>hs(JSON.stringify(twRegGen(k).M)));
    });
    const original=await terrain();
    await (await board()).getByRole('button',{name:'Ripara l’acquedotto'}).click();
    await page.evaluate(()=>{load('tw:1,0');save()});
    await resume();
    await page.evaluate(()=>{load('tw:0,0');act(ents.find(e=>e.k==='chiusa'));load('tw:1,0');save()});
    await resume();
    await page.evaluate(()=>load('tw:0,0'));
    assert.equal((await plaza()).water,2);
    assert.ok((await disegnoCisterna()).includes('#70d6e5'),'manca il getto dalla condotta');
    assert.deepEqual(await terrain(),original);
    assert.match(await (await board()).innerText(),/chiusa è aperta/);
    await page.evaluate(()=>{cl();P.gt+=DAYM;carTick()});
    assert.equal((await plaza()).reserve,12);
    console.log('✓ Acquedotto raggiungibile, riparazione e produzione dopo il rientro');

    await resume(legacy);
    await (await board()).getByRole('button',{name:'Manda la carovana'}).click();
    await page.evaluate(()=>{acquaScegli('chiusa');acquaScegli('carovana')});
    await page.evaluate(()=>{load('tw:1,0');save()});
    await resume();
    const shipments=await page.evaluate(()=>{
      const c=carList().find(c=>c.civica==='acqua');
      if(!c||acquaStato().esito!=='carovana')throw Error('Viaggio perso alla ricarica');
      c.t0=Date.now()-c.dur-1;carTick();carTick();save();
      return carList().filter(c=>c.civica==='acqua'&&c.done).length;
    });
    assert.equal(shipments,1);
    await resume();await resume();
    await page.evaluate(()=>load('tw:0,0'));
    assert.equal((await plaza()).reserve,12);
    assert.equal((await plaza()).water,2);
    const botti=await disegnoCisterna();
    assert.equal(botti.filter(c=>c==='#996637').length,2);
    assert.ok(!botti.includes('#70d6e5'),'la consegna ha riparato anche la condotta');
    assert.match(await (await board()).innerText(),/scaricato le botti/);
    await page.evaluate(()=>{cl();P.gt+=2*DAYM;carTick();save()});
    await resume();
    assert.equal((await plaza()).water,6);
    assert.deepEqual(await terrain(),original);
    assert.match(await (await board()).innerText(),/scorte sono esaurite/);
    console.log('✓ Viaggio salvato, consegna unica e scorte esaurite dopo due giorni');
    await resume(legacy,'prova');
    assert.equal(await page.evaluate(()=>ents.some(e=>e.k==='cisterna')),false);
    assert.doesNotMatch(await (await board()).innerText(),/Ripara l’acquedotto/);
    assert.deepEqual(errors,[]);
    console.log('✓ Senza connessione al server la stanza mantiene la piazza procedurale');
  }finally{await browser.close()}
}
main().catch(error=>{console.error(error);process.exitCode=1});
