/* ================= 8.18: ATTO I — LE VOCI DI ALDORIA =================
   La Storia prima del Re Lich diventa un capitolo a passi, come l'Atto II: sette capitoli con i personaggi della città,
   ognuno apre il dungeon dopo. Dentro: le tre leggende (il culto dell'Occhio, il Vuoto, la guerra dei Fondatori), le
   apparizioni del Culto dell'Occhio che segue l'eroe, il Palazzo di Tolomino (8zzzzzv_tolomino.js) e la fase segreta
   del Ciambellano con la Gazzetta di Aldoria (8zzzzzw_ciambellano.js). P.st resta com'era.
   Lo stato sta in P.a1x: s (il passo, contato su tutti i capitoli), ch (capitoli finiti), cu (apparizioni viste),
   leg (leggende ascoltate), tol (segreti di Tolomino), np (la Gazzetta letta).
   Vale solo nella Storia giocata da soli: nel mondo condiviso i dungeon restano aperti e il capitolo non c'è.
   Le partite della Storia di prima della 8.18 (senza a1x) non si aprono più: si ricomincia da zero.
   TRADUZIONE: ogni testo passa da T88(italiano, inglese) (storia/8zzzzs_atto2.js). */
XSV.add('a1x');
const a1On=()=>!!(th86Mode()&&!NET.tm);
function a1Fix(){if(!P)return{s:0,ch:{},cu:{},leg:{},tol:{},np:0};let o=P.a1x;if(!o||typeof o!=='object')o=P.a1x={s:0,ch:{},cu:{},leg:{},tol:{},np:0};
  o.s=o.s|0;for(const k of['ch','cu','leg','tol'])if(!o[k]||typeof o[k]!=='object')o[k]={};o.np=o.np|0;return o}
{const n0=newP;newP=function(){const p=n0();p.a1x={s:0,ch:{},cu:{},leg:{},tol:{},np:0};return p}}
/* ---- le partite di prima della 8.18 ---- */
const A1OLD=T88('Voxelia 8.18 ha una Storia nuova dall\'inizio: le partite della Storia di prima non si possono continuare. Le schegge della Corona, Tomorrow e i tuoi mondi restano.',
  'Voxelia 8.18 has a brand new Story from the start: Story games from before can\'t be continued. The Crown splinters, Tomorrow and your worlds are kept.');
function a1OldShow(){let el=$('a1old');if(!el){el=document.createElement('div');el.id='a1old';document.body.appendChild(el)}
  el.innerHTML=`<div class="a1ob"><h3>📜 ${esc(T88('Una Storia nuova','A new Story'))}</h3><p>${esc(A1OLD)}</p><button onclick="$('a1old').hidden=true">${esc(T88('Comincia','Start'))}</button></div>`;el.hidden=false}
{const b0=begin;begin=function(d,s){if(s&&s.p&&!s.p.a1x){b0(d,null);a1OldShow();return}b0(d,s)}}
(function(){const st=document.createElement('style');st.textContent=`#a1old{position:fixed;inset:0;z-index:60;display:flex;align-items:center;justify-content:center;background:#000b}#a1old[hidden]{display:none}
.a1ob{width:min(480px,92vw);background:var(--pn,#1b2030);color:var(--fg,#e8ecf4);border:2px solid var(--ac,#f5b942);padding:14px 20px;text-align:center;box-shadow:0 10px 40px #0009}`;document.head.appendChild(st)})();
