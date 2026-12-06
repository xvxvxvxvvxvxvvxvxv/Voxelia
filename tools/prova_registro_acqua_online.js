// Prova il Registro rapido di Tomorrow con due giocatori sullo stesso server.
// Uso: sh build.sh && node tools/prova_registro_acqua_online.js (Playwright e Chromium).
const assert=require('node:assert/strict');
const fs=require('node:fs');
const os=require('node:os');
const path=require('node:path');
const {spawn}=require('node:child_process');
const {chromium}=require('playwright');

async function main(){
  const dir=fs.mkdtempSync(path.join(os.tmpdir(),'voxelia-registro-'));
  const port=46000+Math.floor(Math.random()*500), url='http://127.0.0.1:'+port;
  const server=spawn(process.execPath,['server.js'],{
    cwd:path.resolve(__dirname,'..'),windowsHide:true,stdio:'ignore',env:{...process.env,
      PORT:String(port),DATA_FILE:path.join(dir,'save.json'),MONDI_DIR:path.join(dir,'mondi'),ADMIN_PASSWORD:'testlocale'}
  });
  let browser;
  try{
    let pronto=false;
    for(let i=0;i<80;i++){
      try{if((await fetch(url+'/salute')).ok){pronto=true;break}}catch(_){}
      await new Promise(r=>setTimeout(r,100));
    }
    assert.ok(pronto,'server di prova non pronto');
    browser=await chromium.launch({executablePath:process.env.CHROMIUM_PATH||undefined});
    const errors=[];
    async function entra(nome){
      const p=await browser.newPage({locale:'it-IT',viewport:{width:1600,height:950},reducedMotion:'reduce'});
      p.on('pageerror',e=>errors.push(e.message));
      await p.goto(url);
      await p.evaluate(nome=>{
        LS.set('voxelia_intro',1);LS.set('voxelia_tour',1);LS.set('voxelia_unl55',{ow:1});
        SET.film=0;SET.cine=0;SET.lang='it';
        owMenu();$('ownm').value=nome;$('owrc').value='registroacqua';owGo(1,null);cl();
        SET.oldbar=1;wheelApply();
      },nome);
      await p.waitForFunction(()=>started&&Zk==='tw:0,0'&&acquaConnessa());
      await p.locator('#twrapido-btn').click();
      assert.match(await p.locator('#pn').innerText(),/La cisterna è a secco/);
      return p;
    }
    const [anna,bruno]=await Promise.all([entra('Anna'),entra('Bruno')]);
    const pannello=p=>p.locator('#pn');
    await pannello(anna).getByRole('button',{name:'Ripara l’acquedotto'}).click();
    for(const p of [anna,bruno]){
      await p.waitForFunction(()=>acquaStato()?.esito==='chiusa');
      const h=await pannello(p).innerText();
      assert.match(h,/Hai preso in carico l’acquedotto/, 'il Registro aperto deve aggiornarsi senza riaprirlo');
      assert.doesNotMatch(h,/Ripara l’acquedotto|Manda la carovana/);
      assert.equal(await pannello(p).getByRole('button',{name:'Registro'}).getAttribute('aria-pressed'),'true');
    }

    await pannello(bruno).getByRole('button',{name:'Carovane'}).click();
    await anna.evaluate(()=>act(ents.find(e=>e.k==='chiusa')));
    for(const p of [anna,bruno])await p.waitForFunction(()=>acquaStato()?.esito==='aperta');
    assert.match(await pannello(anna).innerText(),/La chiusa è aperta dal giorno/);
    assert.equal(await pannello(bruno).getByRole('button',{name:'Carovane'}).getAttribute('aria-pressed'),'true');
    assert.doesNotMatch(await pannello(bruno).innerText(),/La chiusa è aperta/);
    assert.deepEqual(errors,[]);
    console.log('Registro aperto aggiornato su entrambi i client; scheda Carovane invariata.');
  }finally{
    try{if(browser)await browser.close()}finally{
      if(server.exitCode===null&&server.signalCode===null){
        const chiuso=new Promise(r=>server.once('exit',r));
        server.kill();await chiuso;
      }
      fs.rmSync(dir,{recursive:true,force:true});
    }
  }
}
main().catch(e=>{console.error(e);process.exitCode=1});
