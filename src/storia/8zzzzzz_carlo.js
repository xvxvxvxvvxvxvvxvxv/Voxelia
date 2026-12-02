/* ================= 8.19.2: L'ISPETTORE CARLO (in attesa) =================
   Un personaggio nuovo, pronto ma non ancora in nessuna zona: entrerà nella storia più avanti. Impermeabile beige lungo,
   camicia bianca e cravatta scura, distintivo d'oro al collo, taccuino nero e penna blu in mano, capelli grigi ai lati e
   barba brizzolata. Per metterlo in una zona: N2('carlo',x,y) nel generatore, oppure ents.push(mkNpc('carlo',x,y)). */
Object.assign(NPCS,{carlo:{n:'Ispettore Carlo',c:'#b89a78',hat:'#8a8580',ln:['Ispettore Carlo. Non si preoccupi, faccio solo qualche domanda.','Nel mio taccuino finisce tutto. Anche quello che non mi dice.','In questa città nessuno ha visto niente. Strano, vero?']}});
// il modello voxel (le stesse misure dell'eroe): non si genera a caso come gli altri abitanti
function carloL(){const CO='#b89a78',CD='#9a7e5e',SK='#5a3a28',HR='#8a8580',TR='#1e2230',SH='#4a3020';return[
 [-.2,-.1,0,.15,.2,9,TR],[.05,-.1,0,.15,.2,9,TR],[-.21,.06,0,.17,.08,1.4,SH],[.04,.06,0,.17,.08,1.4,SH],
 [-.25,-.16,3.6,.5,.14,5.6,CO],[-.25,-.02,3.6,.16,.16,5.6,CO],[.09,-.02,3.6,.16,.16,5.6,CO],[-.25,-.165,3.6,.5,.31,.4,CD],
 [-.235,-.155,9,.47,.31,12,CO],[-.07,.155,12,.14,.01,8.6,'#e8e0d0'],[-.025,.163,10.6,.05,.01,9,'#3a2a20'],[-.035,.164,19.4,.07,.012,1,'#3a2a20'],
 [-.13,.156,15.5,.055,.012,5.4,CD],[.075,.156,15.5,.055,.012,5.4,CD],[.1,.157,10,.025,.008,.6,'#6a5a48'],[.1,.157,7,.025,.008,.6,'#6a5a48'],
 [-.18,-.13,20.6,.36,.27,1.6,CO],[-.06,.168,14.6,.008,.006,5,'#1d1d24'],[.05,.168,14.6,.008,.006,5,'#1d1d24'],[-.045,.17,13.2,.09,.012,1.8,'#1d1d24'],[-.025,.178,13.5,.05,.008,1.2,'#d4af37'],
 [-.35,-.08,14.2,.13,.17,6.8,CO],[.22,-.08,14.2,.13,.17,6.8,CO],[-.31,-.04,12.2,.12,.27,2.2,CO],[.19,-.04,12.6,.12,.27,2.2,CO],[-.31,.2,12.2,.122,.03,2.2,CD],[.19,.2,12.6,.122,.03,2.2,CD],
 [-.21,.17,12.4,.1,.08,1.8,SK],[.1,.17,13.2,.09,.08,1.8,SK],[-.16,.2,12.8,.24,.06,1.5,'#141418'],[-.16,.2,14.3,.24,.06,.25,'#e8e4d8'],[.11,.24,14.4,.016,.016,2.4,'#2a5ad8'],
 [-.15,-.12,21,.3,.24,10,SK],[-.165,-.03,24,.02,.07,2,SK],[.145,-.03,24,.02,.07,2,SK],
 [-.155,-.135,24.6,.31,.04,5,HR],[-.16,-.12,26,.02,.16,4,HR],[.14,-.12,26,.02,.16,4,HR],[-.155,-.12,30,.03,.2,1,HR],[.125,-.12,30,.03,.2,1,HR],[-.155,-.135,29.6,.31,.05,1.4,HR],
 [-.13,.12,21,.26,.02,2.2,HR],[-.155,.02,21,.02,.1,3.2,HR],[.135,.02,21,.02,.1,3.2,HR],[-.07,.122,23.3,.14,.012,.6,HR],
 [-.09,.12,25.6,.06,.01,1.1,'#1a1210'],[.03,.12,25.6,.06,.01,1.1,'#1a1210'],[-.1,.122,27.1,.08,.01,.5,'#2a2420'],[.02,.122,27.1,.08,.01,.5,'#2a2420'],[-.025,.12,23.9,.05,.03,1.6,'#4a2e20']]}
{const m0=mkNpc;mkNpc=function(id,x,y,o){const e=m0(id,x,y,o);if(id==='carlo')e.m=carloL();return e}}
