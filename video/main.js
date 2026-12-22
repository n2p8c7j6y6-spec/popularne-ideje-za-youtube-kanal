import * as THREE from 'three';import {makeBeach} from './beach.js';import {makeSpace} from './space.js';
const v=new URLSearchParams(location.search).get('v');const J=await (await fetch(v+'.json')).json();
const R=new THREE.WebGLRenderer({antialias:true,preserveDrawingBuffer:true});R.setSize(1080,1920);document.getElementById('gl').append(R.domElement);
R.outputColorSpace=THREE.LinearSRGBColorSpace;
const tl=new THREE.TextureLoader();const T={};
const names={moon:'moon.jpg',mercury:'mercury.jpg',venus:'venus-atmosphere.jpg',mars:'mars.jpg',jupiter:'jupiter.jpg',saturn:'saturn.jpg',uranus:'uranus.jpg',neptune:'neptune.jpg',ring:'saturn-rings.png',earth:'earth-day.jpg',night:'earth-night.jpg',clouds:'earth-clouds.jpg'};
await Promise.all(Object.entries(names).map(async([k,f])=>{const t=await tl.loadAsync('tex/'+f);t.wrapS=THREE.RepeatWrapping;t.anisotropy=4;t.colorSpace=THREE.NoColorSpace;T[k]=t}));
const $=s=>document.querySelector(s);const S=Object.fromEntries(J.seg.map(s=>[s.id,s]));
const cl=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),sm=(a,b,x)=>{x=cl((x-a)/(b-a));return x*x*(3-2*x)},mix=(a,b,k)=>a+(b-a)*k,back=x=>{x=cl(x);const c=1.4;return 1+(c+1)*Math.pow(x-1,3)+c*Math.pow(x-1,2)};
const H={cl,sm,mix,back,S,J,T,$,THREE};
// captions
const chunks=[];for(const s of J.seg){const w=s.text.split(' ');let g=[],gs=[];for(const x of w){const l=g.join(' ').length;if(g.length&&(g.length>=4||l+x.length>17)){gs.push(g);g=[]}g.push(x);if(/[.,!?]$/.test(x)){gs.push(g);g=[]}}if(g.length)gs.push(g);
 const wt=x=>x.length+2+(/[.,!?]$/.test(x)?4:0);const tot=w.reduce((a,x)=>a+wt(x),0);let t=s.start;for(const g of gs){const c={s:t,w:[]};for(const x of g){const d=wt(x)/tot*(s.end-s.start);c.w.push([x.replace(/[.,]$/,''),t]);t+=d}c.e=t;chunks.push(c)}chunks[chunks.length-1].e+=.22}
function caps(t){const nm=v=='v2'&&t>S.mercury.start-.1&&t<S.left.start-.05;const c=nm?null:chunks.find(c=>t>=c.s&&t<c.e);const el=$('#cap');if(!c){el.innerHTML='';return}let on=0;c.w.forEach((w,i)=>{if(t>=w[1])on=i});
 el.innerHTML=c.w.map((w,i)=>`<span class="${i==on?'on':''}">${w[0]}</span>`).join('');const p=back((t-c.s)/.14);el.style.transform=`scale(${.86+.14*p})`}
const fg=(flood)=>{$('.fg').innerHTML=`<g transform="translate(0 ${flood})"><path d="M0 1712C120 1690 260 1700 380 1735S700 1810 1080 1795V1920H0Z" fill="#02040a"/>
<g fill="#02040a"><circle cx="232" cy="1577" r="17"/><path d="M214 1598q18-10 36 0l5 58-9 3-3 58h-9l-2-50-3 50h-9l-3-58-8-3z"/><circle cx="292" cy="1610" r="13"/><path d="M279 1626q13-8 26 0l5 42-8 2-2 46h-7l-2-36-2 36h-7l-2-46-7-2z"/><path d="M250 1606l34 38-4 5-34-36z"/></g></g>`};
const beach=makeBeach(R,T),space=makeSpace(R,T,H);H.beach=beach;H.space=space;H.fg=fg;H.lab=(a,b,k=1)=>{$('#lab b').textContent=a||'';$('#lab i').textContent=b||'';$('#lab').style.transform=`scale(${.8+.2*back(k)})`;$('#lab').style.opacity=cl(k*3)};
const {scene}=await import(`./${v}.js`);const f=scene(H);
window.draw=t=>{f(t);caps(t);R.getContext().finish()};window.dur=J.dur;window.ready=true;
