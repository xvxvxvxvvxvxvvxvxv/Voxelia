/* ================= 8.19: LE MOSSE DELLE ARMI NUOVE =================
   Ogni arma dell'armeria (78b_armeria.js) ha la sua catena di tre colpi e il suo colpo caricato, fatti con le stesse
   forme e gli stessi effetti delle armi classiche (arco, linea, cerchio, dardo, catena; sanguinamento, corazza spezzata,
   stordimento, rallentamento, risucchio). Lo Stocco ora è un'arma a sé, con le sue stoccate. */
Object.assign(CBW,{
  kat:{n:'Katana',ic:'⚔',c:'235,240,255',
    c3:[{n:'Iaido',sh:'arc',r:1.9,a:120,m:1.05,d:.28,h:.45,p:'sw',kb:.15},{n:'Taglio di ritorno',sh:'arc',r:1.9,a:120,m:1.05,d:.28,h:.45,p:'bh',kb:.15},{n:'Lama del vento',sh:'line',r:2.6,w:.7,m:1.7,d:.4,h:.5,p:'th',kb:.4,st:{bld:3}}],
    hv:{n:'Passo fulmineo',k:'dash',r:4,m:1.6,cd:5,st:{bld:3}}},
  sci:{n:'Scimitarra',ic:'🌙',c:'255,235,200',
    c3:[{n:'Mezzaluna',sh:'arc',r:1.7,a:160,m:.95,d:.3,h:.46,p:'sw',kb:.2},{n:'Rovescio curvo',sh:'arc',r:1.7,a:160,m:.95,d:.3,h:.46,p:'bh',kb:.2},{n:'Giro del deserto',sh:'circ',r:2,m:1.4,d:.44,h:.52,p:'sp1',kb:.5}],
    hv:{n:'Vortice di sabbia',k:'spin',r:2.4,m:1.1,n2:3,cd:5.5,st:{slw:2}}},
  mzc:{n:'Mazza chiodata',ic:'🔨',c:'255,200,160',
    c3:[{n:'Colpo chiodato',sh:'arc',r:1.6,a:110,m:1.35,d:.44,h:.56,p:'sw',kb:.6,st:{bld:2}},{n:'Rovescio chiodato',sh:'arc',r:1.6,a:110,m:1.35,d:.44,h:.56,p:'bh',kb:.6,st:{bld:2}},{n:'Spezzaossa',sh:'arc',r:1.8,a:80,m:1.9,d:.52,h:.58,p:'ov',kb:.8,st:{stn:1,vul:4}}],
    hv:{n:'Pioggia di chiodi',k:'slam',r:3,m:2,cd:6.5,st:{bld:4}}},
  fla:{n:'Flagello',ic:'⛓',c:'230,220,210',
    c3:[{n:'Frustata',sh:'arc',r:2.2,a:150,m:1.2,d:.42,h:.55,p:'sw',kb:.5},{n:'Rovescio di catena',sh:'arc',r:2.2,a:150,m:1.2,d:.42,h:.55,p:'bh',kb:.5},{n:'Mulinello',sh:'circ',r:2.4,m:1.6,d:.54,h:.6,p:'sp1',kb:1}],
    hv:{n:'Catena rotante',k:'spin',r:2.8,m:1.4,n2:3,cd:6.5,st:{stn:.8}}},
  hal:{n:'Alabarda',ic:'🔱',c:'220,235,255',
    c3:[{n:'Affondo d\'asta',sh:'line',r:2.9,w:.7,m:1.1,d:.34,h:.46,p:'th',kb:.3},{n:'Fendente d\'asta',sh:'arc',r:2.5,a:140,m:1.25,d:.42,h:.52,p:'sw',kb:.5},{n:'Mietitura dell\'alabarda',sh:'arc',r:2.7,a:240,m:1.5,d:.5,h:.56,p:'sp1',kb:1.3}],
    hv:{n:'Colpo dall\'alto',k:'leap',r:3.8,m:2.2,ar:2,cd:6.5,st:{vul:5}}},
  gsw:{n:'Spadone',ic:'⚔',c:'240,240,255',
    c3:[{n:'Fendente a due mani',sh:'arc',r:2,a:150,m:1.4,d:.46,h:.55,p:'sw',kb:.6},{n:'Montante a due mani',sh:'arc',r:2,a:150,m:1.4,d:.46,h:.55,p:'bh',kb:.6},{n:'Colpo del gigante',sh:'arc',r:2.2,a:90,m:2.1,d:.56,h:.6,p:'ov',kb:1.2,st:{stn:1}}],
    hv:{n:'Ruota d\'acciaio',k:'spin',r:2.6,m:1.5,n2:2,cd:6.5}},
  stc:{n:'Stocco',ic:'🗡',c:'235,240,255',
    c3:[{n:'Stoccata',sh:'line',r:2.3,w:.6,m:.95,d:.24,h:.42,p:'th',kb:.1},{n:'Doppia stoccata',sh:'line',r:2.3,w:.6,m:1,d:.26,h:.42,p:'th',kb:.1},{n:'Affondo mortale',sh:'line',r:2.8,w:.6,m:1.8,d:.36,h:.48,p:'th',kb:.4,st:{bld:3}}],
    hv:{n:'Flèche',k:'dash',r:4.2,m:1.7,cd:4.5}},
  bip:{n:'Ascia bipenne',ic:'🪓',c:'255,215,180',
    c3:[{n:'Doppio taglio',sh:'arc',r:1.8,a:160,m:1.35,d:.44,h:.56,p:'sw',kb:.5},{n:'Rovescio bipenne',sh:'arc',r:1.8,a:160,m:1.35,d:.44,h:.56,p:'bh',kb:.5},{n:'Turbine d\'asce',sh:'circ',r:2.1,m:1.8,d:.56,h:.6,p:'sp1',kb:.8,st:{vul:5}}],
    hv:{n:'Salto del berserker',k:'leap',r:3.8,m:2.4,ar:2.4,cd:7,st:{vul:6}}},
  wrh:{n:'Martello da guerra',ic:'🔨',c:'255,205,140',
    c3:[{n:'Colpo di becco',sh:'arc',r:1.7,a:100,m:1.5,d:.5,h:.58,p:'sw',kb:.9},{n:'Colpo di mazza',sh:'arc',r:1.7,a:100,m:1.6,d:.5,h:.58,p:'bh',kb:.9},{n:'Rompiscudi',sh:'circ',r:2.2,m:2.3,d:.64,h:.62,p:'ov',kb:1,st:{stn:1.5}}],
    hv:{n:'Scossa',k:'slam',r:3.6,m:2.5,cd:7.5,st:{stn:2}}},
  run:{n:'Bastone runico',ic:'✨',c:'140,255,230',
    c3:[{n:'Dardo runico',sh:'proj',r:7.5,m:1,d:.3,h:.45,p:'ca'},{n:'Dardo runico',sh:'proj',r:7.5,m:1,d:.3,h:.45,p:'ca'},{n:'Catena runica',sh:'chain',r:6.5,m:1.3,d:.46,h:.5,p:'ca',ch:3}],
    hv:{n:'Cerchio runico',k:'nova',r:3,m:2.1,cd:5.5,st:{vul:4}}},
  drl:{n:'Lancia draconica',ic:'🐉',c:'255,170,120',
    c3:[{n:'Morso del drago',sh:'line',r:2.9,w:.7,m:1.05,d:.32,h:.46,p:'th',kb:.3},{n:'Artiglio',sh:'line',r:2.9,w:.7,m:1.15,d:.32,h:.46,p:'th',kb:.3},{n:'Coda del drago',sh:'arc',r:2.6,a:240,m:1.4,d:.48,h:.55,p:'sp1',kb:1}],
    hv:{n:'Fiato di fuoco',k:'wave',r:4.5,a:70,m:1.8,cd:6,kb:.8,st:{bld:3}}},
  gla:{n:'Falcione',ic:'🌙',c:'220,255,220',
    c3:[{n:'Fendente lungo',sh:'arc',r:2.4,a:150,m:1.2,d:.42,h:.52,p:'sw',kb:.4},{n:'Rovescio lungo',sh:'arc',r:2.4,a:150,m:1.2,d:.42,h:.52,p:'bh',kb:.4},{n:'Uncino',sh:'line',r:2.6,w:.8,m:1.5,d:.46,h:.52,p:'th',pull:.8}],
    hv:{n:'Mietitore',k:'spin',r:2.8,m:1.35,n2:2,cd:6,ls:.1}}});
Object.assign(CBN,{dag:'Pugnale',kat:'Katana',sci:'Scimitarra',mzc:'Mazza chiodata',fla:'Flagello',hal:'Alabarda',gsw:'Spadone',stc:'Stocco',bip:'Ascia bipenne',wrh:'Martello da guerra',run:'Bastone runico',drl:'Lancia draconica',gla:'Falcione'});
// la fatica di ogni colpo (come le armi classiche: le leggere costano poco, le pesanti tanto)
Object.assign(STW,{kat:12,sci:12,mzc:20,fla:17,hal:16,gsw:20,stc:9,bip:20,wrh:23,run:10,drl:15,gla:16});
// combattimento classico (abilità dell'arma): ogni arma nuova usa quella della famiglia più vicina
Object.assign(LGA,{Katana:'Spada',Scimitarra:'Spada',Spadone:'Spada',Flagello:'Martello',Falcione:'Falce'});
// in prima persona le teste larghe si tengono di traverso, come ascia e falce
FPWR.add('bip');FPWR.add('gla');FPWR.add('hal');
