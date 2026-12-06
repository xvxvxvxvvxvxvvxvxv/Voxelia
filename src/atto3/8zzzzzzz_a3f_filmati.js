/* ================= 10.0: ATTO III · I FILMATI, I TITOLI DI CODA, «CONTINUA» =================
   Undici filmati, girati nei posti veri (la piazza di Aldoria, la Riva secca, i ponti, il vuoto) con gli attori del gioco:
   a3_crepa, a3_raduno, a3_tommaso, a3_aldric, a3_ponti, a3_ugo, a3_vuoto, a3_rivela, a3_phobes, a3_dopo (i funerali),
   a3_trono (il trono nel vuoto). Poi i titoli di coda che scorrono (a3Titoli) e il nero con «Continua...» (a3Continua).
   Il nome del Viandante non compare prima di a3_rivela: fino ad allora è «l'ombra».
   Le parole del Viandante sono quelle scritte dall'autore, parola per parola. */
const a3Ac=(id,p,f,o)=>fA('c_'+id+(o&&o.k?o.k:''),Object.assign({n:id,p,f:f||[0,1]},o||{}));
const a3SFPrima=(p,f,o)=>fSenzaforma(Object.assign({p,f},o));
// La rivelazione conserva i modelli e le dissolvenze originali.
const a3SFa=(p,f,o)=>fA('c_senzaforma'+(o&&o.k?o.k:''),Object.assign({n:'senzaforma',p,f:f||[0,1]},o||{}));
const A3WHO={sf:T88('L\'uomo senza forma','The formless man'),mal:T88('Re Malakar','King Malakar'),ald:T88('Aldric','Aldric'),ugo:T88('Il mercante Ugo','Ugo the merchant'),rosa:T88('Mamma Rosa','Mama Rosa'),via:T88('Il Viandante','The Wanderer'),nina:T88('Nina','Nina')};
// il lampo e il nero: sopra tutto lo schermo (un riquadro colorato trasparente), non un cubo nella scena
function a3Flash(a,rgb){if(a<=0)return;g.save();g.setTransform(DPR,0,0,DPR,0,0);g.fillStyle='rgba('+(rgb||'255,255,255')+','+Math.min(1,a)+')';g.fillRect(0,0,W,H);g.restore()}
// i fuochi dell'Aldoria perduta, nei filmati
function a3FxFuochi(lt,L){for(const[x,y]of L){const f=Math.sin(lt*9+x*3)*.5+.5;box(x-.35,y-.35,0,.7,.7,.4,'#1a120c');box(x-.3,y-.3,.4,.6,.6,5+f*3,'#ff5a14',1.6);box(x-.18,y-.18,3,.36,.36,6+f*4,'#ff9a2a',1.8);box(x-.08,y-.08,6,.16,.16,4+f*4,'#fff0a0',2)}}
const A3FF=[[32.5,39.5],[40.5,39.5],[33.5,43.5],[39.5,44.5],[30.5,36.5],[42.5,35.5]];
// nei filmati: la piazza spaccata (le caselle della vasca diventano macerie anche nel palco) o ancora intera
function a3FilmRotta(on){if(Zk!=='town'&&Zk!=='a3rovine')return;if(!on){A3RUB.clear();return}if(A3RUB.size&&Zk!=='a3rovine')return;for(let y=0;y<N;y++)for(let x=0;x<N;x++)if(DEC[y]&&(DEC[y][x]==='ɷ'||DEC[y][x]==='ɸ')){A3RUB.add(y*N+x);if(Zk==='a3rovine')M[y][x]=0}}
// pezzi che cadono, polvere, il viola che sale dalla crepa
function a3FxCrollo(lt){for(let i=0;i<14;i++){const k=Math.max(0,Math.min(1,(lt-i*.18)/1.2)),x=34+a3H(i,1,1)*4,y=34+a3H(i,2,1)*4;box(x,y,48*(1-k*k),.4+a3H(i,3,1)*.4,.4,.8+a3H(i,4,1),i%3?'#cfc8b8':'#e6e0d2')}
  for(let i=0;i<10;i++){const k=(lt*.6+i*.1)%1;const a0=g.globalAlpha;g.globalAlpha=a0*(1-k)*.5;box(33+a3H(i,5,1)*6,33+a3H(i,6,1)*6,k*20,.6+k,.6+k,.6+k,'#b8b0a0');g.globalAlpha=a0}}
function a3FxCrepa(lt,k){k=k==null?1:k;const p=Math.sin(lt*3)*.5+.5;box(35.6,33,0,.8,6,.2,'#1a0a2a');box(35.8,33,0,.4,6,.25,'#c8a8ff',1.4+p*.4);
  const h=Math.min(1,lt/2)*k;for(let i=0;i<6;i++){const a0=g.globalAlpha;g.globalAlpha=a0*(.5-i*.07);box(36-.4-i*.1,36-.4-i*.1,0,.8+i*.2,.8+i*.2,60*h,'#8a5ad8',1.5);g.globalAlpha=a0}}
// la crepa e l'esercito delle realtà dietro (ombre in fila)
function a3FxOmbre(lt){for(let i=0;i<8;i++){const x=34.5+(i%4)*1.2,y=33.6-(i>>2)*1.2,a0=g.globalAlpha;g.globalAlpha=a0*Math.min(1,Math.max(0,lt-1-i*.3))*.85;box(x-.15,y-.1,0,.3,.2,22,'#120a1a');box(x-.06,y+.1,17,.04,.01,1,'#c8a8ff',1.6);box(x+.04,y+.1,17,.04,.01,1,'#c8a8ff',1.6);g.globalAlpha=a0}}
const a3Bara=(L)=>()=>[[-.5,-.28,0,1,.56,5,'#8a5a30'],[-.52,-.3,5,1.04,.6,.8,'#a8723e'],[-.52,.29,1,1.04,.02,.4,'#d4af37',1.2],[-.12,-.3,5.8,.24,.6,.25,'#d4af37',1.2],[-.4,-.1,5.8,.2,.2,.8,'#f4f0e8'],[-.36,-.06,6.6,.12,.12,.5,'#ff8ab0'],...(L||[])];
const a3SpadaLegno=()=>[[-.05,-.3,0,.1,.6,.3,'#a87a4a'],[-.15,.1,0,.3,.06,.3,'#8a5a2a']];
// il cristallo Phobes: viola scuro con il cuore di sette colori; gira come una moneta (la larghezza va e viene)
function a3Cristallo(x,y,z,s,lt,coin){const w=(coin?Math.abs(Math.cos(lt*4))*.9+.1:1)*.16*s,C=['#ff2a3a','#f0f0ff','#2ad870','#b84aff','#ffd04a','#2a8aff','#ffffff'];
  // una gemma a rombo (punta, ventre, punta), viola scuro con il cuore che cambia colore; gira come una moneta (la larghezza va e viene)
  box(x-w*.35,y-.04*s,z,w*.7,.08*s,2.5*s,'#3a1450',1.5);box(x-w/2,y-.06*s,z+2.5*s,w,.12*s,4*s,'#2a0a3a',1.6);box(x-w*.35,y-.04*s,z+6.5*s,w*.7,.08*s,2.5*s,'#3a1450',1.5);
  box(x-w*.25,y-.03*s,z+3*s,w*.5,.07*s,3*s,'#c8a8ff',1.9);box(x-w*.1,y-.02*s,z+3.8*s,w*.2,.05*s,1.4*s,C[Math.floor(lt*6)%7],2.3)}
Object.assign(FILMS,{
 a3_crepa:{n:T88('Atto III · La crepa','Act III · The crack'),mus:'a3_crepa',L:[
  {d:6,st:'town',cam:[[36,41,.85],[36,39,1.05]],tx:T88('Una mattina come tante, ad Aldoria. Il mercato apre, le campane suonano le otto, la fontana di Aldric il Primo canta come ogni giorno da mille anni.','A morning like any other, in Aldoria. The market opens, the bells ring eight, the fountain of Aldric the First sings as it has every day for a thousand years.'),
   act:[fA('hero',{hero:1,p:[36.5,41.5],f:[0,-1]})],fx:()=>a3FilmRotta(0)},
  {d:6,st:'town',cam:[[36,38,1.25],[36,37,1.55]],tx:T88('Poi la terra trema. La fontana si spacca in due, e mille anni di pietra vengono giù in un respiro.','Then the earth shakes. The fountain splits in two, and a thousand years of stone come down in a single breath.'),
   act:[fA('hero',{hero:1,p:[36.5,41.5],f:[0,-1]})],fx:lt=>{a3FilmRotta(lt>2.2);a3FxCrollo(lt)}},
  {d:7,st:'town',night:.45,cam:[[36,39.5,1.3],[36,38.5,1.6]],tx:T88('Dove c\'era l\'acqua si apre una crepa. Dentro non c\'è il buio: c\'è un viola che si muove, come un cielo visto da sotto.','Where the water was, a crack opens. Inside there is no darkness: there is a purple that moves, like a sky seen from below.'),
   act:[fA('hero',{hero:1,p:[36.5,41.5],f:[0,-1]})],fx:lt=>{a3FilmRotta(1);a3FxCrepa(lt)}},
  {d:7,st:'town',night:.45,cam:[[36.5,40,1.55],[36.5,40.3,1.8]],who:A3WHO.sf,tx:T88('«Non avere paura del portale. Abbi paura di quello che ci passerà.»','"Don\'t be afraid of the portal. Be afraid of what will come through it."'),
   act:[fA('hero',{hero:1,p:[36.5,41.6],f:[0,-1]}),a3SFPrima([36.5,39.9],[0,1],{in:[.3,1.4],glow:'200,170,255'})],fx:lt=>{a3FilmRotta(1);a3FxCrepa(lt+3,.45)}}]},
 a3_raduno:{n:T88('Atto III · Il raduno','Act III · The gathering'),mus:'a3_guerra',L:[
  {d:8,st:'town',night:.25,cam:[[36.5,42,.85],[36.5,40.5,1.05]],tx:T88('Uno dopo l\'altro, arrivano tutti. Il Re e suo fratello, fianco a fianco per la prima volta da vent\'anni. La Regina. La guaritrice. Il mercante, con il grembiule sotto l\'armatura.','One after another, they all come. The King and his brother, side by side for the first time in twenty years. The Queen. The healer. The merchant, with his apron under his armour.'),
   act:[fA('hero',{hero:1,p:[36.5,40.2],f:[0,-1]}),a3Ac('malakar_re',[34.5,41.5],[0,-1]),a3Ac('aldric_p',[35.5,41.5],[0,-1]),a3Ac('elara',[37.5,41.5],[0,-1]),a3Ac('lia',[38.5,41.5],[0,-1]),a3Ac('ugo',[39.5,41.5],[0,-1]),
     a3Ac('guardia',[34.5,42.7],[0,-1]),a3Ac('guardia',[35.7,42.7],[0,-1],{k:'2'}),a3Ac('guardia',[37.2,42.7],[0,-1],{k:'3'}),a3Ac('guardia',[38.5,42.7],[0,-1],{k:'4'})],fx:lt=>{a3FilmRotta(1);a3FxCrepa(lt+3)}},
  {d:7,st:'town',night:.25,cam:[[34.5,41.2,1.6],[34.5,41.4,1.8]],who:A3WHO.mal,tx:T88('«Aldoria non ha mai avuto un esercito di eroi. Ha avuto fornai, pescatori, mercanti. Oggi basteranno.»','"Aldoria has never had an army of heroes. It has had bakers, fishermen, merchants. Today they will be enough."'),
   act:[a3Ac('malakar_re',[34.5,41.5],[0,-1],{talk:[.3,6]}),a3Ac('aldric_p',[35.5,41.5],[-1,0])],fx:()=>a3FilmRotta(1)},
  {d:6,st:'town',cam:[[31,45,1.5],[30.6,45.3,1.7]],tx:T88('In fondo alla piazza, dietro le gambe dei grandi, un bambino stringe una spada di legno.','At the back of the square, behind the grown-ups\' legs, a small boy grips a wooden sword.'),
   act:[a3Ac('tommaso',[30.5,45.5],[1,-1]),a3Ac('rosa',[29.6,45.2],[1,-1],{an:'nervous'}),fA('sl',{L:a3SpadaLegno,p:[30.9,45.9]})],fx:()=>a3FilmRotta(1)},
  {d:6,st:'town',night:.4,cam:[[36,36.5,1.4],[36,36,1.7]],tx:T88('Dalla crepa arriva il primo rumore di passi. Non sono passi umani.','From the crack comes the first sound of footsteps. They are not human footsteps.'),fx:lt=>{a3FilmRotta(1);a3FxCrepa(lt+3);a3FxOmbre(lt)}}]},
 a3_tommaso:{n:T88('Atto III · Tommaso','Act III · Tommaso'),mus:'a3_funerale',L:[
  {d:6,st:'town',night:.3,cam:[[44,46,1.1],[45,46,1.3]],tx:T88('La battaglia delle mura è finita. Ma nel silenzio dopo, qualcuno chiama un nome.','The battle of the walls is over. But in the silence afterwards, someone calls a name.'),
   act:[fA('hero',{hero:1,go:[[42.5,46.5],[45.5,46.5]],v:1.2,t0:.5,f:[1,0]})],fx:()=>a3FilmRotta(1)},
  {d:8,st:'town',night:.3,cam:[[46.5,46.3,1.6],[46.5,46.4,1.85]],tx:T88('Tommaso era venuto di nascosto, con la sua spada di legno, per essere coraggioso. Lo era stato. Un ultimo nemico l\'aveva visto prima di te.','Tommaso had come in secret, with his wooden sword, to be brave. He had been. One last enemy had seen him before you did.'),
   act:[fA('hero',{hero:1,p:[45.7,46.5],f:[1,0],kneel:1}),a3Ac('tommaso',[46.6,46.6],[0,1],{lie:1}),a3Ac('rosa',[47.4,46.1],[-1,0],{kneel:1,an:'sad'}),fA('sl',{L:a3SpadaLegno,p:[46.7,47.3]})],fx:()=>a3FilmRotta(1)},
  {d:7,st:'town',night:.3,cam:[[47.3,46,1.8],[47.3,46,2]],who:A3WHO.rosa,tx:T88('«Gli eroi non restano mai a casa, mi aveva detto. Gli eroi non restano mai a casa...»','"Heroes never stay at home, he told me. Heroes never stay at home..."'),
   act:[a3Ac('rosa',[47.4,46.1],[-1,0],{kneel:1,an:'sad'}),a3Ac('tommaso',[46.6,46.6],[0,1],{lie:1})],fx:()=>a3FilmRotta(1)}]},
 a3_aldric:{n:T88('Atto III · Aldric','Act III · Aldric'),mus:'a3_funerale',L:[
  {d:6,st:'a3rovine',night:.35,cam:[[37,41,1.1],[36.8,40,1.3]],tx:T88('Tra le macerie dell\'Aldoria perduta, l\'ultimo re corrotto punta dritto al Re di Aldoria.','Among the ruins of the lost Aldoria, the last corrupted king heads straight for the King of Aldoria.'),
   act:[fA('hero',{hero:1,p:[38.6,42.4],f:[-1,-1]}),a3Ac('malakar_re',[36.5,41],[0,-1]),a3Ac('aldric_p',[35.2,41.5],[1,-1]),fA('nem',{boss:'a3_corr_r',go:[[36.5,33.2],[36.5,39.4]],v:.9,t0:.5,f:[0,1]})],fx:lt=>{a3FilmRotta(1);a3FxFuochi(lt,A3FF)}},
  {d:5,st:'a3rovine',night:.35,cam:[[36.3,40.2,1.6],[36.3,40.2,1.9]],tx:T88('Aldric non ci pensa. Si mette davanti al fratello e prende il colpo al posto suo.','Aldric doesn\'t think. He steps in front of his brother and takes the blow in his place.'),
   act:[a3Ac('malakar_re',[36.5,41],[0,-1]),a3Ac('aldric_p',[35.2,41.5],[1,-1],{go:[[35.2,41.5],[36.4,40.1]],v:2.4,t0:.2}),fA('nem',{boss:'a3_corr_r',p:[36.5,38.9],f:[0,1]})],fx:lt=>{a3FilmRotta(1);a3FxFuochi(lt,A3FF);if(lt>1.6&&lt<2.2)a3Flash((2.2-lt)*1.2)}},
  {d:8,st:'a3rovine',night:.35,cam:[[36.4,40.4,1.9],[36.4,40.5,2.1]],who:A3WHO.ald,tx:T88('«Una volta ho riso di te davanti a tutti... Adesso sono contento di essere qui. Con te. Fratello.»','"Once I laughed at you in front of everyone... Now I\'m glad to be here. With you. Brother."'),
   act:[a3Ac('aldric_p',[36.4,40.1],[0,1],{lie:1}),a3Ac('malakar_re',[36.5,40.95],[0,-1],{kneel:1})],fx:lt=>{a3FilmRotta(1);a3FxFuochi(lt,A3FF)}},
  {d:7,st:'a3rovine',night:.35,cam:[[36.5,40.8,1.7],[36.5,40.6,1.5]],tx:T88('Malakar non dice niente per molto tempo. Poi si alza, e il suo bastone si accende di una luce che nessuno gli aveva mai visto.','Malakar says nothing for a long time. Then he stands, and his staff lights up with a light no one had ever seen in it.'),
   act:[a3Ac('aldric_p',[36.4,40.1],[0,1],{lie:1}),a3Ac('malakar_re',[36.5,40.95],[0,1],{glow:'200,140,255'})],fx:lt=>{a3FilmRotta(1);a3FxFuochi(lt,A3FF)}}]},
 a3_ponti:{n:T88('Atto III · I ponti fra le realtà','Act III · The bridges between realities'),mus:'a3_guerra',L:[
  {d:8,st:'vvguerra',cam:[[12,12,.6],[24,24,.7]],tx:T88('Oltre la crepa dell\'Aldoria perduta ci sono i ponti. Le realtà che resistono hanno mandato i loro eserciti: bandiere che non hai mai visto, sulla stessa strada.','Beyond the crack in the lost Aldoria are the bridges. The realities still standing have sent their armies: banners you have never seen, on the same road.'),fx:lt=>vvWarFx(lt,{armi:1})},
  {d:7,st:'a3ponti',cam:[[6.5,8,1.4],[6.5,8.3,1.6]],who:A3WHO.sf,tx:T88('«Vado avanti, ad aprire la strada. Ci rivedremo in fondo. Te lo prometto.»','"I\'ll go on ahead, to open the way. We will meet again at the end. I promise you."'),
   act:[fA('hero',{hero:1,p:[6.5,9],f:[0,-1]}),a3SFPrima([6.5,7.3],[0,1]),a3Ac('malakar_re',[5.4,9.2],[1,-1]),a3Ac('ugo',[7.6,9.3],[-1,-1]),a3Ac('lia',[5.6,10.2],[1,-1])]},
  {d:5,st:'a3ponti',cam:[[6.5,7.5,1.6],[6.5,7.2,1.7]],tx:T88('E l\'uomo senza forma si sfalda in cubi di luce, e sparisce oltre il ponte.','And the formless man crumbles into cubes of light, and vanishes beyond the bridge.'),
   act:[fA('hero',{hero:1,p:[6.5,9],f:[0,-1]}),a3SFPrima([6.5,7.3],[0,1],{out:[1,2]})],fx:lt=>{for(let i=0;i<8;i++){const k=Math.max(0,(lt-1)/3),a=i/8*6.283;box(6.5+Math.cos(a+lt)*k*2,7.3+Math.sin(a+lt)*k*2,12+k*20,.2,.2,.2,['#c0282a','#d4af37','#2a8aff','#5ad87a','#f0e8ff','#ff7ad8','#ffb04a','#8a7aff'][i],1.6)}}}]},
 a3_ugo:{n:T88('Atto III · Ugo','Act III · Ugo'),mus:'a3_ugo',L:[
  {d:6,st:'a3ponti',cam:[[20,17,1.2],[20,16.5,1.4]],tx:T88('Sul ponte più lungo, un mago spezzato alza la mano verso di te. Ugo lo vede prima di tutti.','On the longest bridge, a broken mage raises his hand towards you. Ugo sees him before anyone else.'),
   act:[fA('hero',{hero:1,p:[20.5,18],f:[0,-1]}),a3Ac('ugo',[21.6,18.2],[-1,-1]),fA('mg',{boss:'a3_mago',p:[20.5,14.6],f:[0,1]})]},
  {d:5,st:'a3ponti',cam:[[20.6,17,1.6],[20.6,17.2,1.9]],tx:T88('Il colpo era per te. Lo prende lui.','The blow was meant for you. He takes it.'),
   act:[fA('hero',{hero:1,p:[20.5,18],f:[0,-1]}),a3Ac('ugo',[21.6,18.2],[-1,-1],{go:[[21.6,18.2],[20.5,16.9]],v:2.6,t0:.3}),fA('mg',{boss:'a3_mago',p:[20.5,14.6],f:[0,1],out:[2.6,1]})],
   fx:lt=>{if(lt>1.1&&lt<1.6){for(let i=0;i<6;i++)box(20.4,14.8+i*.35,14,.2,.2,.2,'#c8a8ff',2)}if(lt>1.5&&lt<2.1)a3Flash((2.1-lt)*1.2)}},
  {d:9,st:'a3ponti',cam:[[20.5,17.3,2],[20.5,17.4,2.3]],who:A3WHO.ugo,tx:T88('«Ehi... non fare quella faccia.»','"Hey... don\'t make that face."'),
   act:[fA('hero',{hero:1,p:[20.5,17.9],f:[0,-1],kneel:1}),a3Ac('ugo',[20.6,17.1],[0,1],{lie:1})]}]},
 a3_vuoto:{n:T88('Atto III · Il vuoto','Act III · The void'),mus:'a3_ombra',L:[
  {d:7,st:'a3vuoto',cam:[[16,22,.9],[16,20,1.1]],tx:T88('In fondo ai ponti, il vuoto. Nessun cielo, nessuna terra: solo una piattaforma di pietra e i cubi di otto colori che le girano intorno.','At the end of the bridges, the void. No sky, no ground: only a stone platform and the eight-coloured cubes circling it.'),
   act:[fA('hero',{hero:1,go:[[16.5,26.5],[16.5,22.5]],v:1.1,t0:.3,f:[0,-1]}),a3Ac('malakar_re',[15.3,23.5],[0,-1]),a3Ac('lia',[17.6,23.6],[0,-1])]},
  {d:8,st:'a3vuoto',cam:[[16.5,15,1.15],[16.5,13,1.05]],tx:T88('E poi, l\'ombra. La stessa del prologo, quella che non si vedeva mai bene. Adesso si vede. È più grande di qualunque cosa.','And then, the shadow. The same one from the prologue, the one that could never be seen clearly. Now it can. It is bigger than anything.'),
   act:[fA('om',{boss:'a3_ombra',p:[16.5,10],f:[0,1],in:[.5,3]}),fA('hero',{hero:1,p:[16.5,22.5],f:[0,-1]})],fx:lt=>{if(lt>3){const p=Math.sin(lt*4)*.5+.5;box(16.5-.65,10.9,89,1.3,.05,1.2,'#ff2a2a',1.6+p*.5)}}},
  {d:6,st:'a3vuoto',cam:[[15.3,23,1.7],[15.3,23.2,1.9]],who:A3WHO.mal,tx:T88('«Campione. Qualunque cosa sia... finiamola qui.»','"Champion. Whatever it is... let\'s end it here."'),
   act:[a3Ac('malakar_re',[15.3,23.5],[0,-1],{talk:[.3,5],glow:'200,140,255'}),fA('hero',{hero:1,p:[16.5,22.5],f:[-1,0]})]}]},
 a3_rivela:{n:T88('Atto III · La rivelazione','Act III · The revelation'),mus:'a3_viandante',L:[
  {d:7,st:'a3vuoto',cam:[[16.5,12,1],[16.5,12.5,1.3]],tx:T88('L\'ombra cade. Si sfalda pezzo dopo pezzo, e sotto la nebbia c\'è qualcuno. Un uomo piccolo, con il mantello consumato e il bastone da viaggio.','The shadow falls. It crumbles piece by piece, and beneath the mist there is someone. A small man, with a worn cloak and a walking staff.'),
   act:[fA('om',{boss:'a3_ombra',p:[16.5,11],f:[0,1],out:[.5,3]}),a3Ac('viandante',[16.5,12],[0,1],{kneel:1,in:[2.5,2]}),fA('hero',{hero:1,p:[16.5,15],f:[0,-1]})]},
  {d:8,st:'a3vuoto',cam:[[16.5,12.4,1.9],[16.5,12.5,2.1]],who:A3WHO.via,tx:T88('«Ogni giorno, in piazza, ti ho messo davanti a una scelta. Ti ho guardato scegliere. Ti ho giudicato.»','"Every day, in the square, I put a choice in front of you. I watched you choose. I judged you."'),
   act:[a3Ac('viandante',[16.5,12],[0,1],{kneel:1,talk:[.3,7]}),fA('hero',{hero:1,p:[16.5,14.2],f:[0,-1]})]},
  {d:8,st:'a3vuoto',cam:[[16.5,12.3,1.9],[16.5,12.3,2.2]],tx:T88('Il suo volto cambia. Maschera d\'oro, mezzo teschio, una crepa di luce sul petto. È l\'uomo senza forma. È sempre stato lui.','His face changes. A golden mask, half a skull, a crack of light on his chest. It is the formless man. It has always been him.'),
   act:[a3Ac('viandante',[16.5,12],[0,1],{kneel:1,out:[1,2]}),a3SFa([16.5,12],[0,1],{in:[1.6,2]})]},
  {d:7,st:'a3vuoto',cam:[[16.5,12.4,2],[16.5,12.4,2.2]],who:A3WHO.via,tx:T88('«Non sono io il cattivo. Cercavo di mettere controllo in un mondo pieno di caos.»','"I am not the villain. I was trying to bring control to a world full of chaos."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,6]})]},
  {d:8,st:'a3vuoto',cam:[[16.5,12.6,1.7],[16.5,12.2,2.3]],who:A3WHO.via,tx:T88('«VOI CREDETE CHE SIA IO IL MOSTRO? Siete stati voi stessi a distruggervi, con le vostre stesse mani.»','"YOU THINK I AM THE MONSTER? It was you who destroyed yourselves, with your own hands."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,7]})],fx:lt=>{if(lt<.6)a3Flash((.6-lt)*.8,'200,168,255')}},
  {d:9,st:'a3vuoto',cam:[[16.5,12.4,2],[16.5,12.4,2.1]],who:A3WHO.via,tx:T88('«Vi ho osservato per tanto tempo, per secoli. Ho visto tutto: le guerre, i sacrifici, la distruzione, tutto il male che avete causato.»','"I have watched you for a long time, for centuries. I have seen everything: the wars, the sacrifices, the destruction, all the evil you have caused."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,8]})]},
  {d:8,st:'a3vuoto',cam:[[16.5,12.6,1.6],[16.5,12.3,2.4]],who:A3WHO.via,tx:T88('«Io sono soltanto il giudice che è arrivato per le vostre azioni. MORIRETE TUTTI PER QUELLO CHE AVETE FATTO.»','"I am only the judge who has come for your actions. YOU WILL ALL DIE FOR WHAT YOU HAVE DONE."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,7]})],fx:lt=>{if(lt>4.5&&lt<5.2)a3Flash((5.2-lt)*.6,'255,40,40')}},
  {d:9,st:'a3vuoto',cam:[[16.5,12.4,2],[16.5,12.4,2]],who:A3WHO.via,tx:T88('«C\'è soltanto un futuro su 1.934.328 realtà. L\'unico futuro per salvarci tutti, l\'unico modo, è l\'estinzione: il reset di tutte le realtà fino alla seguente.»','"There is only one future in 1,934,328 realities. The only future that saves us all, the only way, is extinction: the reset of every reality until the next."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,8]})],
   fx:lt=>{for(let i=0;i<24;i++){const a=i/24*6.283+lt*.2,r=6+(i%3);box(16.5+Math.cos(a)*r,12+Math.sin(a)*r,20+Math.sin(lt+i)*4,.3,.3,.3,i%5?'#3a2a5a':'#c8a8ff',1.3+(i%5?0:.4))}}},
  {d:7,st:'a3vuoto',cam:[[16.5,12.4,2.1],[16.5,12.4,2.2]],who:A3WHO.via,tx:T88('«L\'unico modo per porre fine al loop. Ma ormai è tardi…»','"The only way to put an end to the loop. But now it is too late…"'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,6]})]},
  {d:8,st:'a3vuoto',cam:[[16.5,12.5,1.8],[16.5,12.3,2.5]],who:A3WHO.via,tx:T88('«Voi esseri sapete solo combattere e uccidere. Non rimarrà nulla di voi. NULLA. Perché siete nati per uccidere, e morirete.»','"You beings only know how to fight and kill. Nothing will remain of you. NOTHING. Because you were born to kill, and you will die."'),act:[a3SFa([16.5,12],[0,1],{talk:[.2,7]})]},
  {d:7,st:'a3vuoto',night:.2,cam:[[16.5,12.6,1.7],[16.5,12.9,1.4]],tx:T88('Poi le forze lo lasciano. Il Viandante cade in ginocchio, e poi a terra, sulla pietra fredda del vuoto.','Then his strength leaves him. The Wanderer falls to his knees, and then to the ground, on the cold stone of the void.'),
   act:[a3SFa([16.5,12],[0,1],{out:[2.2,1.4],glow:'200,170,255'}),a3SFa([16.5,12.3],[0,1],{k:'t',lie:1,in:[2.6,1.4]}),fA('hero',{hero:1,p:[17.8,14.6],f:[-1,-1]})]}]},
 a3_malakar:{n:T88('Atto III · Il colpo di Malakar','Act III · Malakar\'s strike'),mus:'a3_viandante',L:[
  {d:8,st:'a3vuoto',night:.3,cam:[[16.4,14.6,1],[16.1,13.4,1.35]],tx:T88('Il Viandante è a terra. La crepa di luce sul suo petto trema, come una candela al vento. Nessuno parla.','The Wanderer is on the ground. The crack of light on his chest flickers, like a candle in the wind. Nobody speaks.'),
   act:[a3SFa([16.5,12.3],[0,1],{lie:1}),a3Ac('malakar_re',[13.2,15.4],[1,-1],{go:[[13.2,15.4],[15.6,13]],v:.7,t0:.6}),fA('hero',{hero:1,p:[17.8,14.6],f:[-1,-1]}),a3Ac('lia',[18.7,14.1],[-1,-1])],fx:lt=>a3Petto(lt,1)},
  {d:7,st:'a3vuoto',night:.35,cam:[[15.7,12.9,2.5],[15.7,12.85,2.8]],tx:T88('Malakar stringe il bastone con tutte e due le mani. Le nocche diventano bianche. La pietra in cima si accende, sempre più forte.','Malakar grips his staff with both hands. His knuckles turn white. The stone at the top lights up, brighter and brighter.'),
   act:[a3Ac('malakar_re',[15.6,13],[1,-1],{glow:'200,140,255',filt:A3NOST}),a3SFa([16.5,12.3],[0,1],{lie:1})],fx:lt=>{a3Petto(lt,1);a3BastoneSu(15.6,13,0,Math.min(1,lt/5))}},
  {d:7,st:'a3vuoto',night:.4,cam:[[15.9,12.7,2],[15.9,12.7,2.25]],who:A3WHO.mal,tx:T88('«Questo è per mio fratello. E per tutte le persone morte.»','"This is for my brother. And for all the people who died."'),
   act:[a3Ac('malakar_re',[15.6,13],[1,-1],{talk:[.3,5],glow:'200,140,255',filt:A3NOST}),a3SFa([16.5,12.3],[0,1],{lie:1})],fx:lt=>{a3Petto(lt,1);a3BastoneSu(15.6,13,Math.min(1,Math.max(0,(lt-3.5)/1.5)),1)}},
  {d:6,st:'a3vuoto',night:.4,cam:[[16.1,12.6,2.25],[16.1,12.6,2.45]],tx:T88('Il bastone scende.','The staff comes down.'),
   act:[a3Ac('malakar_re',[15.6,13],[1,-1],{glow:'200,140,255',filt:A3NOST}),a3SFa([16.5,12.3],[0,1],{lie:1})],
   fx:lt=>{const k=Math.max(0,Math.min(1,(lt-.5)/.3));if(k<1)a3BastoneSu(15.6,13,1-k*.2,1);else a3BastoneGiu(1);a3Petto(lt,k<1?1:Math.max(0,1-(lt-.8)/1.5));if(lt>.8)a3Schegge(lt-.8);if(lt>.8&&lt<1.6)a3Flash((1.6-lt)*1.1,'210,170,255')}},
  {d:8,st:'a3vuoto',night:.3,cam:[[16.3,12.7,1.85],[16.3,12.9,1.5]],tx:T88('La crepa di luce si spegne. Il corpo si sfalda in una polvere di cubi, e il vuoto, per la prima volta, è in silenzio.','The crack of light goes out. The body crumbles into a dust of cubes, and the void, for the first time, is silent.'),
   act:[a3Ac('malakar_re',[15.6,13],[1,-1],{kneel:1,filt:A3NOST}),a3SFa([16.5,12.3],[0,1],{lie:1,out:[1.5,3]}),fA('hero',{hero:1,p:[17.8,14.6],f:[-1,-1]})],fx:lt=>{a3BastoneGiu(1);a3Polvere(lt)}},
  {d:6,st:'a3vuoto',night:.25,cam:[[16.4,13.6,1.6],[16.4,13.8,1.4]],tx:T88('Malakar resta in ginocchio a lungo. Il bastone resta piantato nella pietra, dove prima c\'era il Viandante.','Malakar stays on his knees for a long time. The staff stays planted in the stone, where the Wanderer used to be.'),
   act:[a3Ac('malakar_re',[15.6,13],[1,-1],{kneel:1,filt:A3NOST}),fA('hero',{hero:1,go:[[17.8,14.6],[16.9,13.9]],v:.6,t0:1,f:[-1,-1]}),a3Ac('lia',[18.7,14.1],[-1,-1])],fx:()=>a3BastoneGiu(1)}]},
 a3_giuramento:{n:T88('Atto III · Il giuramento','Act III · The oath'),mus:'a3_giuramento',L:[
  {d:7,st:'a3vuoto',night:.15,cam:[[16.5,18.6,1],[16.5,17.3,1.2]],tx:T88('Gli ultimi rimasti si radunano intorno al Re. Pochi. Stanchi. Vivi.','The last ones left gather around the King. Few. Tired. Alive.'),act:a3Sopravvissuti(),fx:()=>a3BastoneGiu(1,16.5,12.3)},
  {d:7,st:'a3vuoto',night:.15,cam:[[16.5,15.6,2],[16.5,15.7,2.2]],who:A3WHO.mal,tx:T88('«Abbiamo vinto questa battaglia. Ma la guerra è dietro l’angolo.»','"We have won this battle. But the war is just around the corner."'),act:a3Sopravvissuti({talk:[.3,6]})},
  {d:7,st:'a3vuoto',night:.15,cam:[[16.5,17.6,1.7],[16.6,17.6,1.9]],who:A3WHO.mal,tx:T88('«Non so cosa ci prospetta il futuro. Ma sono sicuro di una cosa.»','"I don\'t know what the future holds for us. But I am sure of one thing."'),act:a3Sopravvissuti({talk:[.2,6]})},
  {d:9,st:'a3vuoto',night:.15,cam:[[16.5,15.8,2.1],[16.5,16.9,1.15]],who:A3WHO.mal,tx:T88('«Insieme arriveremo in fondo a questa storia. E scopriremo colui che ci ha fatto tutto questo.»','"Together we will get to the end of this story. And we will find out who did all this to us."'),act:a3Sopravvissuti({talk:[.2,7],glow:'200,140,255'})},
  {d:7,st:'a3vuoto',night:.15,cam:[[16.5,17.2,1.2],[16.5,17.8,1]],tx:T88('Nessuno risponde. Non serve. Uno alla volta, alzano le armi verso il Re.','Nobody answers. There is no need. One by one, they raise their weapons towards the King.'),act:a3Sopravvissuti(),fx:lt=>a3Armi(lt)}]},
 a3_phobes:{n:T88('Atto III · Il cristallo Phobes','Act III · The Phobes crystal'),mus:'a3_viandante',L:[
  {d:7,st:'a3vuoto',cam:[[16.5,15,1.4],[16.5,15,1.7]],tx:T88('Il suo potere non se ne va. Ti cerca. Gli otto cubi si alzano da terra e ti girano intorno, sempre più veloci.','His power does not leave. It seeks you. The eight cubes rise from the ground and circle you, faster and faster.'),
   act:[fA('hero',{hero:1,p:[16.5,15],f:[0,1]})],fx:lt=>{for(let i=0;i<8;i++){const a=i/8*6.283+lt*lt*.25,r=2.2-lt*.15;box(16.5+Math.cos(a)*r,15+Math.sin(a)*r,8+lt*2,.25,.25,.25,['#c0282a','#d4af37','#2a8aff','#5ad87a','#f0e8ff','#ff7ad8','#ffb04a','#8a7aff'][i],1.6)}}},
  {d:8,st:'a3vuoto',cam:[[16.5,15,1.8],[16.5,15,2.1]],tx:T88('E con loro le sette gemme: le sei della Corona e la settima, quella senza colore. Si avvicinano. Si toccano. Si fondono.','And with them the seven gems: the six of the Crown and the seventh, the colourless one. They draw closer. They touch. They fuse.'),
   act:[fA('hero',{hero:1,p:[16.5,15],f:[0,1]})],fx:lt=>{const C=['#ff2a3a','#f0f0ff','#2ad870','#b84aff','#ffd04a','#2a8aff','#ffffff'],k=Math.min(1,lt/6);for(let i=0;i<7;i++){const a=i/7*6.283+lt*1.5,r=1.8*(1-k);box(16.5+Math.cos(a)*r-.12,15+Math.sin(a)*r-.12,30,.24,.24,.6,C[i],1.9)}if(lt>6)a3Flash(Math.min(1,(lt-6))*.9)}},
  {d:7,st:'a3vuoto',cam:[[16.5,15,2.2],[16.5,15,2.4]],tx:T88('Il cristallo Phobes. Dentro c\'è tutto: ogni realtà, ogni scelta, ogni fine. Con questo si può creare qualunque cosa. O distruggerla.','The Phobes crystal. Inside it is everything: every reality, every choice, every ending. With it you can create anything. Or destroy it.'),
   act:[fA('hero',{hero:1,p:[16.5,15],f:[0,1]})],fx:lt=>a3Cristallo(16.5,15.3,48+Math.sin(lt*2),2.6,lt,0)}]},
 a3_dopo:{n:T88('Atto III · I funerali','Act III · The funerals'),mus:'a3_funerale',L:[
  {d:8,st:'town',night:.15,cam:[[36.5,40.8,1.45],[36.5,40,1.7]],tx:T88('Tre giorni dopo, in piazza, dove c\'era la fontana.','Three days later, in the square, where the fountain used to be.'),
   act:[fA('b1',{L:a3Bara(),p:[35,38.7]}),fA('b2',{L:a3Bara(),p:[36.5,38.7]}),fA('b3',{L:a3Bara(),s:.7,p:[38,38.7]}),a3Ac('malakar_re',[36.5,40.3],[0,-1]),a3Ac('elara',[37.6,40.5],[0,-1]),a3Ac('lia',[35.4,40.5],[0,-1]),
     a3Ac('rosa',[38.6,39.5],[0,-1],{kneel:1,an:'sad'}),a3Ac('ugo_app',[34.4,39.6],[0,-1],{an:'sad'}),fA('hero',{hero:1,p:[36.5,41.5],f:[0,-1]}),a3Ac('guardia',[33.4,41],[1,-1]),a3Ac('guardia',[39.6,41],[-1,-1],{k:'2'})],fx:()=>{a3FilmRotta(1);cv.style.filter='saturate(.38) brightness(.9) sepia(.12)'}},
  {d:9,st:'town',night:.15,cam:[[36.5,39.8,1.8],[36.5,39.9,2]],who:A3WHO.mal,tx:T88('«Ugo, che c\'era dal primo giorno. Aldric, mio fratello, che è morto da fratello. Tommaso, che voleva essere un eroe, e lo è stato.»','"Ugo, who was there from the first day. Aldric, my brother, who died as a brother. Tommaso, who wanted to be a hero, and was one."'),
   act:[a3Ac('malakar_re',[36.5,40.3],[0,-1],{talk:[.3,8]}),fA('b2',{L:a3Bara(),p:[36.5,38.7]})],fx:()=>{a3FilmRotta(1);cv.style.filter='saturate(.38) brightness(.9) sepia(.12)'}},
  {d:8,st:'town',night:.15,cam:[[37,39.2,1.7],[37.3,39.2,1.9]],tx:T88('Mamma Rosa lascia una spada di legno sulla bara più piccola. Nina, su quella di Ugo, una moneta: «Per il prossimo credito.»','Mama Rosa leaves a wooden sword on the smallest coffin. Nina leaves a coin on Ugo\'s: "For the next credit."'),
   act:[fA('b1',{L:a3Bara([[-.05,-.05,5.9,.12,.12,.1,'#ffd84a',1.5]]),p:[35,38.7]}),fA('b3',{L:a3Bara([[-.05,-.3,5.9,.1,.6,.25,'#c89a5a'],[-.15,0,5.9,.3,.06,.25,'#8a5a2a']]),s:.7,p:[38,38.7]}),a3Ac('rosa',[38.6,39.5],[0,-1],{kneel:1,an:'sad'}),a3Ac('ugo_app',[34.8,39.5],[0,-1],{an:'sad'})],fx:()=>{a3FilmRotta(1);cv.style.filter='saturate(.38) brightness(.9) sepia(.12)'}},
  {d:7,st:'town',night:.2,cam:[[36.5,40.8,1],[36.5,42.5,.8]],tx:T88('Il cielo di Aldoria è grigio. Abbiamo vinto. Ma a che prezzo.','The sky over Aldoria is grey. We won. But at what price.'),
   act:[fA('b1',{L:a3Bara(),p:[35,38.7]}),fA('b2',{L:a3Bara(),p:[36.5,38.7]}),fA('b3',{L:a3Bara(),s:.7,p:[38,38.7]}),fA('hero',{hero:1,p:[36.5,41.5],f:[0,-1]})],fx:()=>{a3FilmRotta(1);cv.style.filter='saturate(.3) brightness(.85) sepia(.12)'}}]},
 a3_trono:{n:T88('Atto III · Il trono nel vuoto','Act III · The throne in the void'),mus:'a3_trono',L:[
  {d:8,st:'a3vuoto',cam:[[16.5,18,.9],[16.5,16,1.2]],tx:T88('Lontano da tutto, nella dimensione del vuoto, c\'è un trono nero.','Far from everything, in the dimension of the void, there is a black throne.'),
   act:[fA('tr',{L:a3Trono,p:[16.5,14]}),fA('hero',{hero:1,p:[16.5,14.5],f:[0,1],kneel:1,z:7})]},
  {d:9,st:'a3vuoto',cam:[[16.5,14.6,2.1],[16.5,14.6,2.4]],tx:T88('Il Campione è seduto lì. Fa girare il cristallo Phobes tra le dita, come una moneta. Su, giù. Su, giù.','The Champion sits there. He spins the Phobes crystal between his fingers, like a coin. Up, down. Up, down.'),
   act:[fA('tr',{L:a3Trono,p:[16.5,14]}),fA('hero',{hero:1,p:[16.5,14.5],f:[0,1],kneel:1,z:7})],fx:lt=>a3Cristallo(17.1,14.9,40+Math.abs(Math.sin(lt*2.2))*9,1.7,lt,1)},
  {d:7,st:'a3vuoto',cam:[[16.5,14.6,2.4],[16.5,14.6,2.6]],tx:T88('Aspetta. Non sa ancora che cosa. Ma qualcosa, prima o poi, arriverà.','Waiting. He doesn\'t know for what, yet. But something, sooner or later, will come.'),
   act:[fA('tr',{L:a3Trono,p:[16.5,14]}),fA('hero',{hero:1,p:[16.5,14.5],f:[0,1],kneel:1,z:7})],fx:lt=>{a3Cristallo(17.1,14.9,40+Math.abs(Math.sin(lt*2.2))*9,1.7,lt,1);if(lt>5)a3Flash(Math.min(1,(lt-5)/1.8),'0,0,0')}}]}});
// il bastone del modello di Malakar (asta e pietra viola): nei filmati del colpo lo si toglie, perché lo disegna il filmato
function A3NOST(q){return!((q[6]==='#5a3a2a'&&q[0]>.2)||q[6]==='#c46bff')}
// il bastone di Malakar nelle sue mani: dritto davanti a lui (su=0) o alzato sopra la testa (su=1); la pietra in cima si accende (luce 0..1)
function a3BastoneSu(x,y,su,luce){const z0=su*12,cx=x+.27,cy=y-.02;box(cx-.03,cy-.03,z0,.06,.06,36,'#5a3a2a');
  const p=Math.sin(t*9)*.5+.5;box(cx-.07,cy-.07,z0+36,.14,.14,4.5,'#c46bff',1.4+luce*(1+p*.7));if(luce>.6)box(cx-.03,cy-.03,z0+41,.06,.06,1,'#f4e8ff',1.8+p*.4)}
// il bastone piantato nel petto del Viandante (inclinato, dalla parte di Malakar)
function a3BastoneGiu(k,x,y){x=x==null?16.5:x;y=y==null?12.3:y;const hx=x-.55,hy=y+.5,n=10;for(let i=0;i<n;i++){const u=i/(n-1);box(hx+(x-hx)*u-.04,hy+(y-hy)*u-.04,28*(1-u)+1.5,.08,.08,.6+(1-u)*.4,'#5a3a2a')}
  box(hx-.1,hy-.1,28.6,.2,.2,2.4,'#7a4ad8',1.3)}
// la crepa di luce sul petto del Viandante a terra (k: quanta luce resta)
function a3Petto(lt,k){if(k<=0)return;const p=Math.sin(lt*7)*.5+.5;box(16.47,12.05,3.2,.06,.5,.1,'#c8a8ff',1.3+k*(.6+p*.6));if(k>.5)box(16.45,12.2,3.25,.1,.2,.1,'#f0e0ff',1.6+p*.5)}
// il colpo: schegge di luce e i cubi di otto colori che saltano via dal petto e ricadono
function a3Schegge(dt){const C=['#c0282a','#d4af37','#2a8aff','#5ad87a','#f0e8ff','#ff7ad8','#ffb04a','#8a7aff'];for(let i=0;i<16;i++){const a=i/16*6.283+a3H(i,1,2),v=1.2+a3H(i,2,2)*1.4,r=Math.min(2.4,v*dt),z=Math.max(0,4+dt*26-dt*dt*30);
  box(16.5+Math.cos(a)*r-.08,12.3+Math.sin(a)*r-.08,z,.16,.16,4.5,C[i%8],1.5)}for(let i=0;i<6;i++){const a0=g.globalAlpha;g.globalAlpha=a0*Math.max(0,.7-dt*.6);box(16.48+Math.cos(i)*.2,12.3+Math.sin(i)*.2,3,.04,.04,10+dt*40,'#d8c0ff',2);g.globalAlpha=a0}}
// il corpo che si sfalda: cubetti scuri che salgono e svaniscono
function a3Polvere(lt){for(let i=0;i<22;i++){const k=Math.max(0,Math.min(1,(lt-1.4-a3H(i,3,3)*2)/3));if(k<=0||k>=1)continue;const a0=g.globalAlpha;g.globalAlpha=a0*(1-k);
  box(16.1+a3H(i,4,3)*.8,12+a3H(i,5,3)*.6,2+k*24,.1,.1,3,i%4?'#2a1e3a':'#c8a8ff',i%4?1:1.6);g.globalAlpha=a0}}
// gli ultimi sopravvissuti intorno al Re (o: in più per Malakar, per esempio la voce)
function a3SoldatoL(c){return()=>[[-.12,-.08,0,.1,.12,8,'#2a2a30'],[.02,-.08,0,.1,.12,8,'#2a2a30'],[-.16,-.12,8,.32,.24,9,c],[-.12,-.1,17,.24,.2,6,'#e0c0a0'],[-.14,-.12,22,.28,.24,2.4,shx(c,.6)],[.16,-.04,9,.05,.05,14,'#c8ccd8'],[-.26,-.14,9,.06,.3,6,shx(c,.7)]]}
function a3Sopravvissuti(o){return[a3Ac('malakar_re',[16.5,15.2],[0,1],Object.assign({filt:A3NOST},o||{})),fA('hero',{hero:1,p:[16.5,17.1],f:[0,-1]}),a3Ac('lia',[15.3,16.8],[1,-1]),a3Ac('guardia',[17.7,16.8],[-1,-1]),a3Ac('guardia',[14.3,17.6],[1,-1],{k:'2'}),
  a3Ac('guardia',[18.7,17.6],[-1,-1],{k:'3'}),fA('so1',{L:a3SoldatoL('#3a6ad8'),p:[15.5,18.4]}),fA('so2',{L:a3SoldatoL('#c0282a'),p:[17.5,18.4]}),fA('so3',{L:a3SoldatoL('#2a8a4a'),p:[13.7,18.7]}),fA('so4',{L:a3SoldatoL('#d4af37'),p:[19.3,18.7]})]}
// le armi alzate: una lama di luce sopra ognuno, una dopo l'altra
function a3Armi(lt){const P2=[[15.3,16.8],[17.7,16.8],[14.3,17.6],[18.7,17.6],[15.5,18.4],[17.5,18.4],[13.7,18.7],[19.3,18.7],[16.5,17.1]];P2.forEach(([x,y],i)=>{const k=Math.max(0,Math.min(1,(lt-.6-i*.35)/.6));if(k<=0)return;
  box(x+.12,y-.05,22+k*8,.05,.05,12,'#d8dce8',1.3+k*.4);box(x+.09,y-.08,34+k*8,.11,.11,.6,'#f0e8ff',1.6+k*.5)})}
// il trono nero: alto, con lo schienale a punte e una crepa viola
function a3Trono(){return[[-.6,-.6,0,1.2,1.2,2,'#0c0814'],[-.5,-.5,2,1,1,5,'#120c1c'],[-.5,-.6,7,1,.25,26,'#0c0814'],[-.5,-.6,33,.18,.2,6,'#160e22'],[-.09,-.6,33,.18,.2,9,'#160e22'],[.32,-.6,33,.18,.2,6,'#160e22'],
  [-.6,-.5,7,.12,1,6,'#160e22'],[.48,-.5,7,.12,1,6,'#160e22'],[-.04,-.34,10,.08,.02,18,'#c8a8ff',1.5]]}
// nei filmati dell'atto i personaggi in scena sono attori: quelli fermi nel palco con lo stesso nome non si disegnano
const A3FILM=['a3_crepa','a3_raduno','a3_tommaso','a3_aldric','a3_ponti','a3_ugo','a3_vuoto','a3_rivela','a3_malakar','a3_giuramento','a3_phobes','a3_dopo','a3_trono'];
for(const id of A3FILM)for(const s of FILMS[id].L){const d=(s.act||[]).map(a=>a.n).filter(Boolean);if(d.length)s.drop=[...new Set([...(s.drop||[]),...d])]}
/* ---- i titoli di coda ---- */
const A3TIT=()=>[['h',T88('VOXELIA','VOXELIA')],['s',T88('Atto III · La guerra delle realtà','Act III · The War of Realities')],['g',''],
  ['r',T88('Il Campione di Aldoria','The Champion of Aldoria'),(P&&P.nm)||T88('tu','you')],['r',T88('Re Malakar','King Malakar'),T88('il Re che voleva capire','the King who wanted to understand')],['r',T88('Aldric','Aldric'),T88('il fratello','the brother')],
  ['r',T88('La Regina Elara','Queen Elara'),T88('chi conta quelli che tornano','the one who counts those who come back')],['r',T88('Lia','Lia'),T88('la guaritrice','the healer')],['r',T88('Il mercante Ugo','Ugo the merchant'),T88('dal primo giorno','from the first day')],
  ['r',T88('Il piccolo Tommaso','Little Tommaso'),T88('l\'eroe più piccolo','the smallest hero')],['r',T88('Mamma Rosa','Mama Rosa'),T88('la sua mamma','his mother')],['r',T88('Il Viandante','The Wanderer'),T88('l\'uomo senza forma','the formless man')],['g',''],
  ['s',T88('In memoria di','In memory of')],['m','Ugo'],['m','Aldric'],['m','Tommaso'],['p',T88('e di tutte le realtà che si sono spente','and of all the realities that went out')],['g',''],
  ['p',T88('Grazie per aver giocato.','Thank you for playing.')]];
let A3TCB=null;
function a3Titoli(cb){A3TCB=cb;let el=$('a3tit');if(!el){el=document.createElement('div');el.id='a3tit';document.body.appendChild(el)}
  const h=A3TIT().map(([k,a,b])=>k==='h'?`<h1>${esc(a)}</h1>`:k==='s'?`<h3>${esc(a)}</h3>`:k==='g'?'<div class="g"></div>':k==='m'?`<div class="m">🕯 ${esc(a)}</div>`:k==='p'?`<p>${esc(a)}</p>`:`<div class="r"><span>${esc(a)}</span><b>${esc(b)}</b></div>`).join('');
  el.innerHTML=`<div class="sc">${h}</div><button onclick="a3TitoliSalta()">${esc(T88('Salta','Skip'))} ▸</button>`;el.style.display='block';try{music('a3_funerale')}catch(_){}
  clearTimeout(A3TCB_T);A3TCB_T=setTimeout(a3TitoliSalta,46000)}
let A3TCB_T=0;
function a3TitoliSalta(){clearTimeout(A3TCB_T);const el=$('a3tit');if(el)el.style.display='none';const cb=A3TCB;A3TCB=null;if(cb)cb()}
/* ---- nero, «Continua...» ---- */
let A3CCB=null,A3CCB_T=0;
function a3Continua(cb){A3CCB=cb;let el=$('a3cont');if(!el){el=document.createElement('div');el.id='a3cont';document.body.appendChild(el)}
  el.innerHTML=`<div>${esc(T88('Continua...','To be continued...'))}</div>`;el.style.display='flex';el.onclick=a3ContinuaFine;clearTimeout(A3CCB_T);A3CCB_T=setTimeout(a3ContinuaFine,6000)}
function a3ContinuaFine(){clearTimeout(A3CCB_T);const el=$('a3cont');if(el)el.style.display='none';const cb=A3CCB;A3CCB=null;try{uFx()}catch(_){}if(cb)cb()}
(function(){const st=document.createElement('style');st.textContent=`#a3tit{display:none;position:fixed;inset:0;z-index:9800;background:#000;overflow:hidden;color:#e8e0d0;font-family:Georgia,serif;text-align:center}
#a3tit .sc{position:absolute;left:50%;top:100%;transform:translateX(-50%);width:min(560px,90vw);animation:a3sc 44s linear forwards}
#a3tit h1{font-size:56px;letter-spacing:12px;color:#c8a8ff;margin:0 0 6px}#a3tit h3{font-size:20px;font-weight:normal;color:#d4af37;letter-spacing:3px;margin:30px 0 14px}
#a3tit .r{display:flex;justify-content:space-between;gap:20px;margin:10px 0;font-size:17px}#a3tit .r b{font-weight:normal;font-style:italic;color:#a8a0b8}#a3tit .g{height:90px}
#a3tit .m{font-size:24px;margin:10px 0;color:#ffd88a}#a3tit p{font-style:italic;color:#a8a0b8;font-size:16px}
#a3tit button{position:absolute;right:20px;bottom:20px;background:transparent;color:#a8a0b8;border:1px solid #4a4058;border-radius:6px;padding:6px 14px;cursor:pointer}
@keyframes a3sc{to{transform:translate(-50%,-140%)}}
#a3cont{display:none;position:fixed;inset:0;z-index:9810;background:#000;align-items:center;justify-content:center;cursor:pointer}
#a3cont div{color:#e8e0d0;font:italic 34px Georgia,serif;letter-spacing:6px;opacity:0;animation:a3in 2.4s ease 1s forwards}@keyframes a3in{to{opacity:1}}`;document.head.appendChild(st)})();
/* ---- la fine: Phobes, titoli, funerali, trono, «Continua», poi Aldoria ---- */
a3Fine=function(){const o=a3O();if(o.fin)return;o.fin=1;o.s=A3S.length;save();try{if(typeof a3Phobes==='function')a3Phobes()}catch(x){console.warn('Atto III',x)}
  const casa=()=>{try{irisGo(()=>load('town'))}catch(_){load('town')}};
  a3Titoli(()=>filmPlay('a3_dopo',()=>{try{uFx()}catch(_){}filmPlay('a3_trono',()=>a3Continua(casa))}))};
/* ---- si rivedono da «Prologo e filmati» ---- */
{const f0=filmMenu;filmMenu=function(){f0();try{const el=$('fmenu'),box=el&&el.querySelector('.fmb');if(!box)return;const seen=fSeen(),all=typeof DEV!=='undefined'&&DEV.on;let h=`<h4>⚔ ${esc(T88('Atto III · La guerra delle realtà','Act III · The War of Realities'))}</h4>`;
  for(const id of A3FILM){const F=FILMS[id],ok=all||seen[id];h+=`<div class="it"><span>${ok?'🎬 '+esc(F.n):'🔒 <span class="mu">'+esc(T88('Ancora da scoprire','Still to discover'))+'</span>'}</span><span>${ok?`<button onclick="filmMenuClose();filmPlay('${id}',()=>{$('menu').style.display='';music('menu')})">▶ ${esc(T88('Guarda','Watch'))}</button>`:''}</span></div>`}
  const b=box.lastElementChild;const d=document.createElement('div');d.innerHTML=h;box.insertBefore(d,b)}catch(x){console.warn('Atto III',x)}}}
// i funerali sono grigi anche rivisti dal menu: finito il filmato, il colore torna com'era
{const p0=filmPlay;filmPlay=function(id,cb){if(id==='a3_dopo'){const c0=cb;cb=function(){try{uFx()}catch(_){}if(c0)c0.apply(this,arguments)}}return p0.call(this,id,cb)}}
// finito un filmato dell'atto, le macerie della piazza tornano quelle della città in cui si sta giocando
{const p0=filmPlay;filmPlay=function(id,cb){if(typeof id==='string'&&id.startsWith('a3_')){const c0=cb;cb=function(){try{a3RipristinaMacerie()}catch(_){}if(c0)c0.apply(this,arguments)}}return p0.call(this,id,cb)}}
