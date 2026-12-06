// Prova del pulsante Continua con una vera offerta procedurale di Tomorrow.
const assert=require('node:assert/strict');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
const {chromium}=require('playwright');

(async()=>{
  const browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
  try{
    const page=await browser.newPage({viewport:{width:1280,height:800}});
    const errors=[];
    page.on('pageerror',error=>errors.push(error.message));
    await page.goto(pathToFileURL(process.argv[2]||path.resolve(__dirname,'../voxelia.html')).href);
    const offer=await page.evaluate(()=>{
      SET.film=0;SET.cine=0;setLang('it');
      LS.set('voxelia_unl55',{ow:1});LS.set('voxelia_tour',1);LS.set('voxelia_intro',1);
      mode('ow');owGo(1,null);cl();
      // Imposta il seme prima di generare le offerte, non dopo aver salvato il contratto.
      P.tw.seed=237826484;twForget();load('tw:0,0');
      for(let day=0;day<20;day++){
        owRefresh(true);
        const i=P.ow.off.findIndex(c=>c.ar==='infest'&&c.ti==='Infestazione: Boschi di Silarrax');
        if(i>=0){
          const c=P.ow.off[i],s=c.steps[0];
          OW.tab='off';act(ents.find(e=>e.k==='owb'));
          return {i,id:c.id,title:c.ti,z:s.z,t:s.t,n:s.n,name:E[s.t].n,seed:P.tw.seed};
        }
        P.gt+=DAYM;
      }
      throw Error('Offerta di Silarrax non trovata');
    });
    assert.equal(offer.z,'tw:1,-1');
    assert.equal(offer.t,'tw.sciamano_goblin.xsbf');
    await page.locator('#pn .twk').filter({hasText:offer.title}).getByRole('button',{name:'Accetta'}).click();
    assert.equal(await page.evaluate(()=>LS.get(OWK,null).p.ow.act[0].id),offer.id);

    await page.reload();
    await page.evaluate(()=>mode('ow'));
    await page.locator('#owcont .mbtn.cont').click();
    await page.waitForFunction(()=>started&&Zk==='tw:0,0');
    assert.deepEqual(errors,[],'Continua genera errori prima di mostrare il contratto');
    assert.deepEqual(await page.evaluate(()=>({id:P.ow.act[0].id,seed:P.tw.seed})),{id:offer.id,seed:offer.seed});
    const hud=await page.locator('#qt').textContent();
    assert.ok(hud.includes(offer.title)&&hud.includes(offer.name),'contratto incompleto nel riepilogo');

    const board=await page.evaluate(()=>{
      OW.tab='act';act(ents.find(e=>e.k==='owb'));
      return $('pn').textContent;
    });
    assert.ok(board.includes(offer.title)&&board.includes(offer.name),'contratto incompleto sulla bacheca');
    const beforeKill=await page.evaluate(({z,t})=>{
      cl();load(z);
      return ents.filter(e=>e.k==='en'&&e.t===t&&e.hp>0).length;
    },offer);
    assert.ok(beforeKill>=offer.n,'i bersagli richiesti non sono presenti nella regione');
    const next=await page.evaluate(({t,id,n})=>{
      for(let i=0;i<n;i++){
        const enemy=ents.find(e=>e.k==='en'&&e.t===t&&e.hp>0);
        enemy.hp=0;kill(enemy);
      }
      return {step:owCur(P.ow.act[0]).k,champion:ents.some(e=>e.owc===id&&e.owt===1&&e.t===t)};
    },offer);
    assert.deepEqual(next,{step:'hunt',champion:true});
    assert.deepEqual(errors,[]);
    console.log('Continua, riepilogo, bacheca e avanzamento dell’Infestazione verificati.');
  }finally{await browser.close()}
})().catch(err=>{console.error(err);process.exitCode=1});
