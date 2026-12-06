// Prova il protocollo di Sassofosca sul server con WebSocket nativo (Node.js 22+).
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const {spawn} = require('node:child_process');
const wait = ms => new Promise(resolve => setTimeout(resolve, ms));

async function main() {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'voxelia-acqua-'));
  const clock = path.join(dir, 'ora');
  const port = 44500 + Math.floor(Math.random()*500);
  const clients = [];
  let server;
  let now = Date.UTC(2026, 11, 6, 12);
  async function start() {
    fs.writeFileSync(clock, String(now));
    server = spawn(process.execPath, ['-e',
      "const fs=require('node:fs');Date.now=()=>Number(fs.readFileSync(process.env.TEST_VOXELIA_ORA,'utf8'));require('./server.js')"],
      {cwd:path.resolve(__dirname,'..'),windowsHide:true,stdio:'ignore',env:{...process.env,
        PORT:String(port),DATA_FILE:path.join(dir,'save.json'),TEST_VOXELIA_ORA:clock,
        PLUGINS_DIR:path.join(dir,'plugins'),MONDI_DIR:path.join(dir,'mondi'),ADMIN_PASSWORD:'testlocale'}});
    for(let i=0;i<80;i++){
      try { if((await fetch('http://127.0.0.1:'+port+'/salute')).ok)return; } catch {}
      await wait(100);
    }
    throw Error('Server di prova non pronto');
  }
  async function stop() {
    for(const ws of clients.splice(0))ws.close();
    if(server && server.exitCode===null && server.signalCode===null){
      const ended = new Promise(resolve => server.once('exit',resolve));
      server.kill();
      await ended;
    }
  }
  async function entra(name,room) {
    const ws = new WebSocket('ws://127.0.0.1:'+port+'/ws');
    clients.push(ws);
    const messages = [];
    ws.addEventListener('message',e=>messages.push(JSON.parse(e.data)));
    await new Promise((resolve,reject)=>{
      ws.addEventListener('open',resolve,{once:true});
      ws.addEventListener('error',()=>reject(Error('WebSocket non disponibile')),{once:true});
    });
    const send = m=>ws.send(JSON.stringify(m));
    async function receive(predicate) {
      for(let i=0;i<150;i++){
        const found=messages.findIndex(predicate);
        if(found>=0)return messages.splice(found,1)[0];
        await wait(20);
      }
      throw Error('Messaggio mancante per '+name);
    }
    send({t:'hello',code:room,name});
    await receive(m=>m.t==='id');
    send({t:'p',d:{zk:'tw:0,0',rm:room+'-tw:0,0',x:50,y:50,hp:100,mx:100}});
    return {
      invia:(e,d)=>send({t:'x',pl:'acqua',e,d}),
      ricevi:async(predicate=()=>true)=>(await receive(m=>m.pl==='acqua'&&predicate(m.d))).d
    };
  }
  try {
    await start();
    const [anna,bruno,carlo] = await Promise.all([entra('Anna','prima'),entra('Bruno','prima'),entra('Carlo','seconda')]);
    const apri={azione:'chiusa',rev:0,id:'anna'}, manda={azione:'carovana',rev:0,id:'bruno'};
    anna.invia('azione',apri);
    bruno.invia('azione',manda);
    const prima=await anna.ricevi(d=>d.id===apri.id), seconda=await bruno.ricevi(d=>d.id===manda.id);
    assert.deepEqual(prima.stato,seconda.stato);
    assert.notEqual(Boolean(prima.errore),Boolean(seconda.errore));
    const [vincitore,richiesta]=prima.errore?[bruno,manda]:[anna,apri];
    vincitore.invia('azione',richiesta);
    assert.equal((await vincitore.ricevi(d=>d.id===richiesta.id)).errore,undefined);
    carlo.invia('stato');
    assert.equal((await carlo.ricevi()).stato,null);
    carlo.invia('azione',{azione:'carovana',rev:0,id:'carlo'});
    assert.equal((await carlo.ricevi()).stato.esito,'carovana');
    await stop();
    now+=151000;
    await start();
    const dora=await entra('Dora','prima');
    dora.invia('stato');
    assert.equal((await dora.ricevi()).stato.esito,prima.stato.esito==='chiusa'?'chiusa':'consegnata');
    if(prima.stato.esito==='chiusa'){
      dora.invia('azione',{azione:'apri',rev:1,id:'dora'});
      assert.equal((await dora.ricevi()).stato.esito,'aperta');
    }
    const nuova=await entra('Carlo','seconda');
    nuova.invia('stato');
    const consegna=(await nuova.ricevi()).stato;
    assert.equal(consegna.esito,'consegnata');
    assert.equal(consegna.carico,12);
    nuova.invia('stato');
    assert.deepEqual((await nuova.ricevi()).stato,consegna);
    console.log('Scelte incompatibili, retry, ingresso tardivo dopo riavvio, isolamento e consegna verificati.');
  }finally{
    await stop();
    const target=fs.realpathSync(dir), temp=fs.realpathSync(os.tmpdir());
    if(path.dirname(target)===temp&&path.basename(target).startsWith('voxelia-acqua-')){
      fs.rmSync(target,{recursive:true,force:true});
    }
  }
}
main().catch(e=>{console.error(e);process.exitCode=1});
