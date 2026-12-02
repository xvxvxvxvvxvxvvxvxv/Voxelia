/* ================= 8.19.2: L'ISPETTORE CARLO =================
   Impermeabile beige lungo, camicia bianca e cravatta scura, distintivo d'oro al collo, taccuino nero e penna blu in mano,
   capelli grigi ai lati e barba brizzolata. Dalla 8.19.4 sta nella sede della Gazzetta di Aldoria: è un ispettore di Andorra,
   la città tropicale oltre il mare a sud, e insegue il Macellaio di Montalbo («The Montalbo Butcher»). Le sue domande
   raccontano il caso: le vittime avevano tutte commesso dei crimini, e i loro resti sono stati trovati in fondo al mare,
   chiusi in sacchi. Un sacco uguale è appena finito nelle reti del Porto di Aldoria. */
Object.assign(NPCS,{carlo:{n:'Ispettore Carlo',c:'#b89a78',hat:'#8a8580',ln:['Ispettore Carlo. Non si preoccupi, faccio solo qualche domanda.','Nel mio taccuino finisce tutto. Anche quello che non mi dice.','In questa città nessuno ha visto niente. Strano, vero?']}});
// il modello voxel (le stesse misure dell'eroe): non si genera a caso come gli altri abitanti
function carloL(){const CO='#b89a78',CD='#9a7e5e',SK='#5a3a28',HR='#9a9590',TR='#1e2230',SH='#4a3020',SI='#e8e0d0',TI='#3a2a20';return[
 // gambe e scarpe (come l'eroe, così camminano)
 [-.2,-.1,0,.15,.2,9,TR],[.05,-.1,0,.15,.2,9,TR],[-.21,.04,0,.17,.1,1.2,SH],[.04,.04,0,.17,.1,1.2,SH],
 // l'impermeabile: busto, cintura, falde lunghe aperte davanti
 [-.235,-.155,9,.47,.31,12,CO],[-.24,-.16,10.6,.48,.32,.8,CD],[.12,.162,10.7,.06,.01,.6,'#6a5a48'],
 [-.23,-.15,5,.46,.12,4,CO],[-.23,-.03,5,.12,.18,4,CO],[.11,-.03,5,.12,.18,4,CO],[-.232,-.152,5,.464,.304,.45,CD],
 // camicia, cravatta, risvolti, colletto alzato solo dietro e sui lati
 [-.06,.156,15.4,.12,.01,5.6,SI],[-.02,.162,12.4,.04,.008,8.4,TI],[-.03,.163,20,.06,.01,.9,TI],[-.13,.157,15,.07,.01,6,CD],[.06,.157,15,.07,.01,6,CD],
 [.1,.157,13,.025,.008,.6,'#6a5a48'],[.1,.157,7.4,.025,.008,.6,'#6a5a48'],
 [-.19,-.15,20.4,.38,.1,1.8,CO],[-.19,-.05,20.4,.05,.14,1.4,CO],[.14,-.05,20.4,.05,.14,1.4,CO],
 // il distintivo al collo
 [-.05,.168,14.8,.008,.006,5.4,'#1d1d24'],[.042,.168,14.8,.008,.006,5.4,'#1d1d24'],[-.045,.17,13.2,.09,.012,1.8,'#1d1d24'],[-.025,.178,13.5,.05,.008,1.2,'#d4af37'],
 // braccia lungo i fianchi: il taccuino nella destra, la penna nella sinistra (si muovono con le braccia)
 [-.34,-.08,10.2,.12,.16,10.4,CO],[.22,-.08,10.2,.12,.16,10.4,CO],[-.342,-.082,10.2,.124,.164,.7,CD],[.218,-.082,10.2,.124,.164,.7,CD],
 [-.33,-.07,8.8,.1,.14,1.4,SK],[.23,-.07,8.8,.1,.14,1.4,SK],[.215,.07,8.8,.13,.04,2.4,'#141418'],[.215,.07,11.2,.13,.04,.2,'#c8c4b8'],[-.3,.075,8.2,.016,.016,2.8,'#2a5ad8'],
 // la testa: calva in cima, capelli grigi corti ai lati e dietro, barba brizzolata
 [-.15,-.12,21,.3,.24,10,SK],[-.165,-.03,24.4,.016,.07,1.8,SK],[.149,-.03,24.4,.016,.07,1.8,SK],
 [-.155,-.135,23.4,.31,.026,5.4,HR],[-.158,-.12,24,.01,.13,4.4,HR],[.148,-.12,24,.01,.13,4.4,HR],
 [-.13,.12,21,.26,.012,2,HR],[-.152,.0,21,.012,.12,3,HR],[.14,.0,21,.012,.12,3,HR],[-.07,.122,23.2,.14,.01,.6,HR],
 [-.09,.12,25.6,.06,.01,1.1,'#1a1210'],[.03,.12,25.6,.06,.01,1.1,'#1a1210'],[-.1,.122,27,.08,.01,.45,'#2a2420'],[.02,.122,27,.08,.01,.45,'#2a2420'],[-.025,.12,23.8,.05,.03,1.6,'#4a2e20']]}
// .cf: il modello è una lista di blocchi fatta a mano; il disegno lo ordina e lo gira verso dove guarda (8.19.5)
{const m0=mkNpc;mkNpc=function(id,x,y,o){const e=m0(id,x,y,o);if(id==='carlo'){e.m=carloL();e.m.cf=1}return e}}

// 8.19.4: nella sede della Gazzetta, accanto all'archivio, con le domande sul caso
Z.in_gazzetta.np.push(['carlo',9,10]);
QA.carlo=[
  [T88('Chi è lei?','Who are you?'),T88('Ispettore Carlo, della polizia di Andorra. Sono qui per un caso che non mi fa dormire da tre anni.','Inspector Carlo, of the Andorra police. I\'m here for a case that hasn\'t let me sleep for three years.')],
  [T88('Dov\'è Andorra?','Where is Andorra?'),T88('Oltre il mare, a sud. Una città tropicale: palme, case colorate, un porto che non dorme mai. E un mare che prima o poi restituisce tutto quello che gli dai.','Across the sea, to the south. A tropical city: palm trees, coloured houses, a harbour that never sleeps. And a sea that sooner or later gives back everything you give it.')],
  [T88('Chi è il Montalbo Butcher?','Who is the Montalbo Butcher?'),T88('Così lo chiamano i giornali: il Macellaio di Montalbo, dal quartiere di Andorra dove abbiamo trovato il primo sacco. Nessuno sa chi sia. Io so solo come lavora.','That\'s what the papers call him: the Montalbo Butcher, after the Andorra quarter where we found the first sack. Nobody knows who he is. I only know how he works.')],
  [T88('Chi erano le vittime?','Who were the victims?'),T88('Undici, finora. E avevano tutte commesso dei crimini: un usuraio, un trafficante, un giudice che si faceva pagare. Gente che la legge non era mai riuscita a toccare. Lui sì.','Eleven, so far. And every one of them had committed crimes: a moneylender, a smuggler, a judge who took bribes. People the law had never managed to touch. He did.')],
  [T88('E i sacchi in fondo al mare?','And the sacks at the bottom of the sea?'),T88('Li tiravano su i pescatori di Andorra, con le reti. Sacchi di tela, legati con la corda delle navi e appesantiti con le pietre. Dentro c\'era quello che restava delle vittime. Il resto lo lascio al mio taccuino.','The Andorra fishermen pulled them up in their nets. Canvas sacks, tied with ship\'s rope and weighed down with stones. Inside was what was left of the victims. I\'ll leave the rest to my notebook.')],
  [T88('Perché è venuto ad Aldoria?','Why did you come to Aldoria?'),T88('Un mese fa le reti del Porto di Aldoria hanno tirato su un sacco. Stessa tela, stessa corda, stesso nodo. O il mare ha viaggiato molto, o il Macellaio adesso è qui.','A month ago the nets at the Port of Aldoria pulled up a sack. Same canvas, same rope, same knot. Either the sea has travelled a long way, or the Butcher is here now.')],
  [T88('Un giustiziere, allora?','A vigilante, then?'),T88('C\'è chi lo pensa: ad Andorra qualcuno gli lascia perfino i fiori sul molo. Io no. Chi decide da solo chi deve vivere non è un giustiziere: è un uomo con un coltello e una lista.','Some think so: in Andorra someone even leaves him flowers on the pier. Not me. A man who decides on his own who gets to live isn\'t a vigilante: he\'s a man with a knife and a list.')],
  [T88('Perché proprio alla Gazzetta?','Why the Gazette, of all places?'),T88('Perché il Macellaio sa sempre chi ha qualcosa da nascondere. E qui, tra questi giornali, c\'è scritto chi ad Aldoria ha qualcosa da nascondere. Se sente qualcosa, sa dove trovarmi.','Because the Butcher always knows who has something to hide. And here, in these papers, it\'s written who in Aldoria has something to hide. If you hear anything, you know where to find me.')]];
// le domande nell'elenco «Domande», la risposta la dice lui nel riquadro in alto (come le leggende dell'Atto I)
{const h0=npcHTML;npcHTML=function(e){let h=h0(e);try{if(e&&e.nid==='carlo'&&!e.slp){const L=QA.carlo,on=QAS.id==='carlo'?QAS.i:-1;
    const q=`<h4><i class="vi" data-v="help"></i> ${esc(T88('Domande','Questions'))}</h4><div class="qa">`+L.map((x,i)=>`<button onclick="QAS={id:'carlo',i:${i}};pn('npc')"${on===i?' class="on"':''}>${esc(x[0])}</button>`).join('')+'</div>';
    const c='<button onclick="cl()">',j=h.lastIndexOf(c);h=j>=0?h.slice(0,j)+q+h.slice(j):h+q;
    if(L[on])h=a1Line(h,L[on][1],T88('Hai chiesto: «{0}»','You asked: “{0}”').replace('{0}',L[on][0]))}}catch(x){console.warn('carlo',x)}return h}}
