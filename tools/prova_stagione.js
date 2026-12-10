// Prova browser con orologio server controllato. Richiede Playwright e Chromium.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawn} = require('node:child_process');
const {chromium} = require('playwright');

async function main(){
  const dir=fs.mkdtempSync(path.join(os.tmpdir(),'voxelia-gelo-'));
  const dati=path.join(dir,'save.json');
  const plugins=path.join(dir,'plugins');
  fs.mkdirSync(plugins);
  fs.writeFileSync(dati,JSON.stringify({plugOff:['acqua','stagione']}));
  fs.writeFileSync(dati+'.acqua.prova.json',JSON.stringify({esito:'aperta',rev:2,giorno:1}));
  const orologio=path.join(dir,'ora');
  let ora=Date.UTC(2026,11,30,12);
  // 10.0.4: si scrive in un file a parte e poi lo si rinomina: il server legge l'orologio di continuo e, se trovava il
  // file a metà scrittura (vuoto), credeva di essere nel 1970 e cacciava un giocatore («La stagione si è conclusa»)
  const imposta=t=>{ora=t;fs.writeFileSync(orologio+'.tmp',String(t));fs.renameSync(orologio+'.tmp',orologio)};
  imposta(ora);
  const stagioneEsistente={id:'gelo202612',seed:3422590688,tema:'Il Grande Gelo',
    versioneCarta:1,fine:Date.UTC(2027,0,1),origine:[0,2],obiettivo:60,carovane:[]};
  fs.writeFileSync(dati+'.stagione.indice.json',JSON.stringify([stagioneEsistente.id]));
  fs.writeFileSync(dati+'.stagione.'+stagioneEsistente.id+'.json',JSON.stringify(stagioneEsistente));
  const port=44000+Math.floor(Math.random()*500), url='http://127.0.0.1:'+port;
  const server=spawn(process.execPath,['-e',
    "const fs=require('node:fs');Date.now=()=>Number(fs.readFileSync(process.env.TEST_VOXELIA_ORA,'utf8'));require('./server.js')"],
    {cwd:path.resolve(__dirname,'..'),windowsHide:true,stdio:'ignore',env:{...process.env,
      PORT:String(port),DATA_FILE:dati,PLUGINS_DIR:plugins,MONDI_DIR:path.join(dir,'mondi'),
      TEST_VOXELIA_ORA:orologio,ADMIN_PASSWORD:'testlocale'}});
  let browser;
  try{
    let pronto=false;
    for(let i=0;i<80;i++){
      try{if((await fetch(url+'/salute')).ok){pronto=true;break}}catch(e){}
      await new Promise(r=>setTimeout(r,100));
    }
    assert.ok(pronto,'server di prova non pronto');
    browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
    const errors=[];
    const acqua=await browser.newPage();
    await acqua.goto(url);
    await acqua.evaluate(()=>{
      SET.film=0;SET.cine=0;owMenu();$('owrc').value='prova';owGo(1,null);cl();
    });
    await acqua.waitForFunction(()=>acquaConnessa()&&acquaStato()?.esito==='aperta');
    await acqua.close();
    async function entra(nome){
      const p=await browser.newPage({locale:'it-IT',viewport:{width:1280,height:800}});
      p.on('pageerror',e=>errors.push(e.message));
      await p.goto(url);
      await p.evaluate(()=>{SET.lang='it';LS.set('voxelia_unl55',{ow:1});mode('ow')}); // i pulsanti si cercano con il testo italiano
      assert.equal(await p.locator('#owdifficulty .dcard').count(),4);
      assert.deepEqual(await p.locator('#owdifficulty .dcard small').allTextContents(),
        await p.locator('#mstory .dcard small').allTextContents());
      assert.equal(await p.locator('#mow .hxr button').count(),2);
      assert.equal(await p.locator('#owextras button').count(),2);
      const layout=()=>p.evaluate(()=>{
        const eroe=document.querySelector('#mow .mhero').getBoundingClientRect();
        const nuova=document.querySelector('#mow .mnew').getBoundingClientRect();
        const ritratto=document.querySelector('#mow canvas');
        return {affiancate:nuova.left>eroe.left+eroe.width/2,
          ritratto:ritratto.getContext('2d').getImageData(0,0,ritratto.width,ritratto.height).data.some(Boolean)};
      });
      assert.deepEqual(await layout(),{affiancate:true,ritratto:true});
      await p.setViewportSize({width:390,height:844});
      await p.waitForTimeout(600);
      assert.deepEqual(await layout(),{affiancate:false,ritratto:true});
      await p.setViewportSize({width:1280,height:800});
      await p.evaluate(async nome=>{
        SET.film=0;SET.cine=0;
        LS.set(SAVEK,{verifica:'storia'});LS.set(OWK,{verifica:'tomorrow'});
        const dati={v:4,p:{lv:7},ow:1};
        LS.set('prova_vecchia_esportazione',JSON.stringify({formato:'voxelia-eroe',v:1,modo:'ow',dati,controllo:hxSum(JSON.stringify(dati))}));
        owMenu();($('ownm')||$('nm')).value=nome;
        await stagioneApri();stagioneEntra();
      },nome);
      await p.waitForFunction(()=>NET.ok&&STAGIONE.partita?.id==='gelo202612');
      return p;
    }
    const [anna,bruno]=await Promise.all([entra('Anna'),entra('Bruno')]);
    for(const p of [anna,bruno]){
      await p.evaluate(()=>{load(twK(...STAGIONE.partita.origine));OW.tab='off';act(ents.find(e=>e.k==='owb'))});
    }
    let totale=0;
    for(let viaggio=0;viaggio<6;viaggio++){
      const p=viaggio%2?bruno:anna;
      const grano=viaggio%2===0;
      await p.getByRole('button',{name:grano?'Spedisci 10 misure di grano':'Spedisci 8 misure di legna'}).click();
      await p.waitForFunction(()=>STAGIONE.stato.inViaggio===1);
      imposta(ora+240001);
      totale+=grano?10:8;
      await Promise.all([anna,bruno].map(p=>p.waitForFunction(n=>STAGIONE.stato.totale===n,totale)));
    }
    const fine=Date.UTC(2027,0,1);
    imposta(fine-240000);
    await anna.getByRole('button',{name:'Spedisci 10 misure di grano'}).click();
    await anna.waitForFunction(()=>STAGIONE.stato.inViaggio===1);
    await anna.evaluate(()=>{P.g=91827;save()});
    imposta(fine);
    await anna.waitForFunction(()=>!started);
    const catalogo=await (await fetch(url+'/plugins/stagione/')).json();
    assert.equal(catalogo.attiva.id,'gelo202701');
    assert.equal(catalogo.attiva.tema,'I Ponti della Piena');
    assert.equal(catalogo.archivi[0].tema,'Il Grande Gelo');
    assert.equal(catalogo.attiva.totale,0);
    assert.equal(catalogo.archivi[0].totale,64);
    assert.equal(catalogo.archivi[0].chiusa,true);
    assert.equal(catalogo.archivi[0].carta.length,25);
    assert.notEqual(catalogo.attiva.seed,catalogo.archivi[0].seed);
    await anna.evaluate(async()=>{toMenu();await stagioneApri();stagioneArchivio(0)});
    assert.match(await anna.locator('#stagione-archivio').innerText(),/sola lettura/);
    const stato=await anna.evaluate(()=>({
      storia:LS.get(SAVEK,null),tomorrow:LS.get(OWK,null),
      premio:LS.get('voxelia_stagione_premi',{}).gelo202612,
      vecchio:LS.get('voxelia_stagione_gelo202612',null),
      esportazione:hxCheck(LS.get('prova_vecchia_esportazione',''))
    }));
    assert.deepEqual(stato.storia,{verifica:'storia'});
    assert.deepEqual(stato.tomorrow,{verifica:'tomorrow'});
    assert.ok(stato.premio.titolo&&stato.premio.trofeo&&stato.premio.cosmetico);
    assert.equal(stato.vecchio.p.g,91827);
    assert.equal(stato.esportazione.s.p.lv,7);
    await anna.evaluate(()=>stagioneEntra());
    await anna.waitForFunction(()=>NET.ok&&STAGIONE.partita?.id==='gelo202701');
    assert.equal(await anna.evaluate(()=>STAGIONE.stato.totale),0);
    assert.equal(await anna.evaluate(()=>P.g),80);
    await anna.evaluate(()=>{load(twK(...STAGIONE.partita.origine));OW.tab='off';act(ents.find(e=>e.k==='owb'))});
    await anna.getByRole('button',{name:'Spedisci 12 misure di pietra'}).click();
    await anna.waitForFunction(()=>STAGIONE.stato.inViaggio===1);
    imposta(ora+180000);
    await anna.waitForFunction(()=>STAGIONE.stato.totale===12);
    imposta(Date.UTC(2027,1,1));
    const febbraio=await (await fetch(url+'/plugins/stagione/')).json();
    assert.equal(febbraio.attiva.tema,'Le Strade di Cenere');
    assert.deepEqual(febbraio.attiva.regole.merci,[['grano',14],['ferro',10]]);
    assert.equal(febbraio.archivi.find(m=>m.id==='gelo202701').totale,12);
    for(const [mese,tema,merci] of [
      [2,'Le Cisterne delle Dune',[['argilla',12],['rame',9]]],
      [3,'La Semina dei Prati',[['grano',18],['legna',12]]],
      [4,'I Fuochi della Selva',[['ferro',13],['carbone',11]]],
      [5,'Il Grande Gelo',[['grano',10],['legna',8]]]
    ]){
      imposta(Date.UTC(2027,mese,1));
      const {attiva,archivi}=await (await fetch(url+'/plugins/stagione/')).json();
      assert.equal(attiva.tema,tema);
      assert.deepEqual(attiva.regole.merci,merci);
      assert.ok(attiva.carta.some(c=>c.borgo===attiva.regole.base));
      assert.equal(archivi.find(m=>m.id==='gelo202612').totale,64);
    }
    assert.deepEqual(errors,[]);
    console.log('Menu desktop e mobile, due client, rotazione di sei temi, archivio, premi e salvataggi verificati.');
  }finally{if(browser)await browser.close();server.kill()}
}
main().catch(e=>{console.error(e);process.exitCode=1});
