/* ================= 8.16: TELEMETRIA CON GLITCHLESS (avvio) =================
   Glitchless misura come gira il gioco per chi gioca davvero: fotogrammi e scatti, errori, dove si muore, quali dungeon si
   finiscono o si abbandonano, il ping in multigiocatore. Va a https://api.glitchless.gg (gioco «Voxelia»).
   - Modalità anonima (quella predefinita di Glitchless): nessun ID del giocatore, nessuna posizione, dati del dispositivo
     approssimati. Nomi degli eroi, chat e codici stanza in chiaro non escono mai (il codice stanza parte già cifrato).
   - Il giocatore la spegne in Impostazioni → Prestazioni → «Condividi dati anonimi sulle prestazioni» (SET.glx); Glitchless
     salva anche lui la scelta, così da spento non manda niente nemmeno all'avvio successivo.
   - Parte solo se il gioco arriva da http/https (il server, itch.io): aperto come file dal computer non manda niente.
   - ?nogd=1 nell'indirizzo la spegne del tutto (non parte nemmeno); ?gldev=1 accende il pannello di Glitchless (tasto `) e
     gli strumenti WebMCP per gli agenti. Dal computer di casa (localhost) le sessioni sono «dev», nei test automatici
     (navigator.webdriver, ?autoplay=1) «synthetic»: Glitchless le tiene fuori dai numeri dei giocatori.
   - La telemetria non deve MAI rompere il gioco: tutto passa da GL.call, che inghiotte gli errori. Se l'SDK manca o non
     parte, GL.call non fa niente. Gli agganci al gioco (zone, dungeon, morti, rete…) sono in 8zzzzzzt_telemetria.js. */
const GL=(()=>{let g=null,dev=false;
  try{const q=new URLSearchParams(location.search),host=location.hostname;dev=q.has('gldev');
    // solo da una pagina servita in rete (il server, itch.io…): aperto come file, l'indirizzo della pagina conterrebbe la
    // cartella del computer (spesso con il nome dell'utente), e Glitchless lo manda con l'inizio della sessione
    if(!q.has('nogd')&&/^https?:$/.test(location.protocol)&&window.Glitchless&&typeof Glitchless.init==='function'){
      const local=/^(localhost|127\.0\.0\.1|\[::1\])$/.test(host);
      g=Glitchless.init({service:'voxelia',version:GAME_VER,env:local||dev?'dev':'prod',
        intake:'https://api.glitchless.gg',clientToken:'gl_pub_wAiJW8mvQAXJiwh3F_rAT4d5',
        sessionType:navigator.webdriver||q.has('autoplay')?'synthetic':'user',
        overlay:dev,webmcp:dev});
      g.setEnabled(SET.glx!==0)}}
  catch(e){g=null}
  return{get on(){return!!g},get dev(){return dev},get inst(){return g},
    call(m,...a){if(!g)return;try{return g[m](...a)}catch(e){}}}})();
