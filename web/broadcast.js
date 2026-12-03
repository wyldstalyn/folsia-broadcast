'use strict';
const snapshot=globalThis.FOLSIA_DEMO, model=globalThis.FolsiaModel;
let mode='multi',active=0,paused=matchMedia('(prefers-reduced-motion: reduce)').matches,remaining=60,last=performance.now();
const wall=document.querySelector('#wall');
function el(tag,text,cls){const e=document.createElement(tag);e.textContent=text;if(cls)e.className=cls;return e}
function render(){
 wall.className=mode;wall.replaceChildren(...(mode==='multi'?snapshot.projects:[snapshot.projects[active]]).map(p=>{
  const c=el('article','','card'),h=el('header','');h.append(el('span',p.id.slice(-2),'number'),el('h2',p.name),el('span',p.lifecycle,'lifecycle'));
  const b=el('div','','body');b.append(el('p',p.summary,'summary'),el('p',p.update?.headline??'No activity received','headline'),el('p',model.evidence(p),'status'),el('p',p.attention.next_action??'No decision queued','action'),el('p',model.freshness(p)+' · DEMO','source'));c.append(h,b);return c;
 }));
 document.querySelectorAll('[data-mode]').forEach(b=>b.setAttribute('aria-pressed',b.dataset.mode===mode));
 document.querySelector('#attention').textContent=String(snapshot.projects.reduce((n,p)=>n+p.attention.count,0)).padStart(2,'0');update();
}
function update(){document.querySelector('#clock').textContent=new Date().toLocaleTimeString([],{hour:'2-digit',minute:'2-digit'});document.querySelector('#cycle').textContent=paused?'ROTATION PAUSED':mode==='multi'?'GOD’S EYE / ALL NINE BUSINESSES':`BUSINESS ${active+1} / ${snapshot.projects.length} · NEXT IN ${Math.ceil(remaining)}s`;document.querySelector('#pause').textContent=paused?'Resume':'Pause'}
document.querySelectorAll('[data-mode]').forEach(b=>b.onclick=()=>{mode=b.dataset.mode;remaining=60;render()});
document.querySelector('#next').onclick=()=>{active=(active+1)%snapshot.projects.length;mode=mode==='multi'?'focus':mode;remaining=60;render()};
document.querySelector('#pause').onclick=()=>{paused=!paused;update()};
document.querySelector('#fullscreen').onclick=async()=>{try{if(document.fullscreenElement)await document.exitFullscreen();else await document.documentElement.requestFullscreen()}catch{document.querySelector('#cycle').textContent='Full screen unavailable in this browser. Use its window controls.'}};
document.addEventListener('fullscreenchange',()=>{document.querySelector('#fullscreen').textContent=document.fullscreenElement?'Exit full screen':'Full screen'});
document.addEventListener('visibilitychange',()=>{last=performance.now()});
setInterval(()=>{const now=performance.now(),dt=(now-last)/1000;last=now;if(!paused&&!document.hidden&&mode!=='multi'){remaining-=dt;if(remaining<=0){active=(active+1)%snapshot.projects.length;remaining=60;render()}}update()},250);render();
