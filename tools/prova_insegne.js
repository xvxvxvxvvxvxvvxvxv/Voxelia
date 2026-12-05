#!/usr/bin/env node
// Prova di disegno in Chromium: sh build.sh && node tools/prova_insegne.js
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
(async()=>{
  const browser=await chromium.launch();
  try{
    for(const viewport of [{width:980,height:680},{width:390,height:844}]){
      const page=await browser.newPage({viewport,hasTouch:viewport.width<500});
      try{
        await page.goto(pathToFileURL(path.resolve(__dirname,'../voxelia.html')).href);
        const results=await page.evaluate(()=>{
          localStorage.setItem('voxelia_intro','1');localStorage.setItem('voxelia_tour','1');
          SET.film=0;SET.cine=0;SET.ultra=0;SET.lang='it';SET.names=1;D3.on=0;
          begin(1,null);try{cl()}catch(_){}load('town');NK=DK=0;fx=[];pop=[];parts=[];
          const risultati=[],disegna=label;
          for(const fast of [0,1])for(const [zona,edge] of [['in_gazzetta',0],['in_casino',0],['in_motel',0],['in_gazzetta',1]]){
            const e=ents.find(q=>q.k==='po'&&q.st==='door'&&q.to===zona);
            if(!e)throw new Error('porta non trovata: '+zona);
            SET.fast=fast;const d=edge?(W/2-8)/(64*S):0;P.px=e.px+d;P.py=e.py-d;camX=PX(P.px,P.py);camY=PY(P.px,P.py,10);
            let foto=null;
            label=function(s,x,y){
              if(s!==e.n||foto)return disegna.apply(this,arguments);
              const m=g.getTransform(),w=Math.ceil(g.measureText(s).width*m.a)+8,h=Math.ceil(16*m.d)+5;
              const l=Math.floor(m.a*x+m.e-w/2),top=Math.floor(m.d*y+m.f-h+3);
              if(l<0||top<0||l+w>cv.width||top+h>cv.height)throw new Error('scritta tagliata dal bordo: '+s);
              const prima=g.getImageData(l,top,w,h).data;disegna.apply(this,arguments);
              foto={l,top,w,h,prima,dopo:g.getImageData(l,top,w,h).data};
            };
            try{draw()}finally{label=disegna}
            if(!foto)throw new Error('scritta non disegnata: '+e.n);
            const {l,top,w,h,prima,dopo}=foto,finale=g.getImageData(l,top,w,h).data;
            const diverso=(a,b,i)=>a[i]!==b[i]||a[i+1]!==b[i+1]||a[i+2]!==b[i+2];
            let lettere=0,coperti=0;for(let i=0;i<finale.length;i+=4)if(diverso(prima,dopo,i)){lettere++;if(diverso(dopo,finale,i))coperti++}
            risultati.push({zona,fast,edge,lettere,coperti});
          }
          return risultati;
        });
        for(const r of results)if(!r.lettere||r.coperti)throw new Error(viewport.width+' px, '+r.zona+', fast='+r.fast+', bordo='+r.edge+': '+r.coperti+' pixel coperti su '+r.lettere);
        console.log('✓ '+viewport.width+' px: Gazzetta, Casinò e Motel leggibili nei due renderer, anche al bordo');
      }finally{await page.close()}
    }
  }finally{await browser.close()}
})().catch(e=>{console.error('✗ '+e.message);process.exitCode=1});
