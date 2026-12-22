export function scene(H){const {S,J,sm,mix,cl,back,space,T,fg,lab,$,THREE}=H;fg(4000);$('.fg').style.display='none';
 const sc=new THREE.Scene();sc.add(space.bg);const cam=new THREE.OrthographicCamera(-1,1,1,-1,-1000,1000);
 const earth=space.ball(6.371,T.earth,{earth:1,ortho:1,rim:[.18,.42,1]});earth.rotation.y=-1.9;sc.add(earth);
 const moon=space.ball(1.7374,T.moon,{ortho:1,gain:1.3});moon.position.z=300;sc.add(moon);
 const D=[['mercury',4.8794],['venus',12.1036],['mars',6.779],['uranus',50.724],['neptune',49.244],['saturn',116.464],['jupiter',139.822]];
 const N={mercury:'4,879 km',venus:'12,104 km',mars:'6,779 km',uranus:'50,724 km',neptune:'49,244 km',saturn:'116,464 km',jupiter:'139,822 km'};
 let y=6.371;const P=D.map(([k,d],i)=>{const m=space.ball(d/2,T[k],{ortho:1,rim:{uranus:[.2,.5,.6],neptune:[.1,.2,.8],venus:[.5,.4,.2]}[k]});const g=new THREE.Group();g.add(m);m.rotation.y=1+i;if(k=='saturn'){const r=space.ringMesh(74.5,136.8,{color:0xd8c6a4});const tl=new THREE.Group();tl.rotation.x=.13;tl.rotation.z=.05;tl.add(r);g.add(tl)}
   const o={k,d,m,g,y:y+d/2,side:i%2?-1:1};g.position.z=-i*2;y+=d;sc.add(g);return o});
 const top=y-139.822;// top of saturn
 const tags=$('#tags');tags.innerHTML=P.map(p=>`<div class=tag id=t_${p.k}>${p.k.toUpperCase()}</div>`).join('')+`<div class=tag id=t_e>EARTH</div><div class=tag id=t_m>MOON</div>`+`<svg id=ov width=1080 height=1920 style="position:absolute;z-index:3;left:0;top:0"></svg>`;
 const cams=[[0,600,187.5],[S.yes.end,600,187.5],[S.mercury.start+.15,60,15],[S.mars.end+.1,68,18],[S.uranus.start+.45,170,48],[S.neptune.start+.45,260,78],[S.saturn.start+.6,600,187.5],[S.nofit.start+.2,600,187.5],[S.nofit.start+1.25,34,382.5],[S.nofit.end+.25,30,383],[S.why.start+.7,600,187.5],[S.apogee.start+.4,600,187.5],[S.apogee.end-.3,630,197],[J.dur,630,197]];
 const camAt=t=>{let i=0;while(i<cams.length-1&&t>=cams[i+1][0])i++;const a=cams[i],b=cams[Math.min(i+1,cams.length-1)];if(a==b)return[a[1],a[2]];const k=sm(a[0],b[0],t);const h=Math.exp(mix(Math.log(a[1]),Math.log(b[1]),k));const q=Math.abs(a[1]-b[1])<1?k:(h-a[1])/(b[1]-a[1]);return[h,mix(a[2],b[2],q)]};
 return t=>{let [h,c]=camAt(t);const w=h*.5625;let shake=0;const hit=S.nofit.start+.12;
  if(t>hit&&t<hit+.5)shake=Math.sin((t-hit)*70)*Math.exp(-(t-hit)*8)*.012*h;
  cam.left=-w/2+shake;cam.right=w/2+shake;cam.top=c+h/2;cam.bottom=c-h/2;cam.updateProjectionMatrix();
  const px=x=>((x-shake)/w+.5)*1080,py=y=>(.5-(y-c)/h)*1920,sc1=1920/h;
  space.bg.material.uniforms.off.value.set(0,c*1.2);space.bg.material.uniforms.z.value=mix(.8,1,h/600);
  const ap=sm(S.apogee.start+.5,S.apogee.end-.2,t)*(1-sm(J.dur-1.2,J.dur-.2,t)*0);const my=384.4+21.1*ap;moon.position.y=my;moon.rotation.y=t*.1;earth.rotation.y=-1.9+t*.12;earth.children;
  const out=sm(S.yes.end-1.0,S.yes.end-.1,t);
  P.forEach((p,i)=>{p.m.rotation.y=1+i+t*.18;let x=0;const s=S[p.k].start;const far=w*.5+p.d*(p.k=='saturn'?1.25:.6);
   if(t<S.mercury.start-.2)x=p.side*out*out*(330+p.d);
   else if(p.k!='jupiter'){const k=cl((t-s+.12)/.42);x=t<s-.12?9999:p.side*(1-back(k))*Math.min(far*1.1,p.d*2.2+60)}
   else{ // jupiter choreography
    const inn=sm(S.jupiter.start-.1,S.jupiter.start+.9,t),go=sm(S.jupiter.end+.1,hit,t);x=mix(mix(320,152,inn),0,go*go);
    const ex=sm(S.why.start+.2,S.why.start+1,t);x+=ex*165;const f=sm(S.fits.start-.05,S.fits.start+.85,t);x=x*(1-f)}
   p.g.position.x=x;p.g.position.y=p.y;p.g.visible=x<2000;
   const el=$('#t_'+p.k);const on=t>=s-.05&&t>S.mercury.start-.2&&t<S.left.start+(p.k=='jupiter'?99:0)&&p.k!='jupiter'||(p.k!='jupiter'&&t>=S.left.start&&h>300);const r=p.d/2*sc1;const big=r>105;
   el.style.display=on?'':'none';if(h>300&&(r<30||(p.k=='neptune'&&t>S.left.start)))el.style.display='none';const fs=h<300?Math.max(34,Math.min(84,r*.42)):42;el.style.fontSize=fs+'px';if(big){el.style.left=px(x)+'px';el.style.transform='translate(-50%,-50%)'}else{el.style.left=px(x)+r+16+'px';el.style.transform='translate(0,-50%)'}el.style.top=py(p.y)-(p.k=='saturn'?.35*r:0)+'px';el.style.opacity=on?cl((t-s)/.2):0});
  const jp=P[6],jx=jp.g.position.x;const te=$('#t_e');te.style.left=px(6.371)+18+'px';te.style.top=py(0)+'px';te.style.transform='translate(0,-50%)';te.style.fontSize=h<100?'44px':'32px';
  const tm=$('#t_m');const lf=t>S.fits.start+.6;tm.style.left=(lf?px(-1.74)-18:px(1.74)+18)+'px';tm.style.top=py(my)+'px';tm.style.transform=lf?'translate(-100%,-50%)':'translate(0,-50%)';tm.style.fontSize=h<60?'52px':'32px';tm.style.display=t>S.nofit.start+.5&&t<S.why.start+.4?'none':'';
  // overlay
  let o='';const line=(x,a,b,col,txt,off=1)=>{const A=py(a),B=py(b);return `<g stroke="${col}" stroke-width="6" fill="none"><path d="M${x} ${A}V${B}M${x-20} ${A}h40M${x-20} ${B}h40"/></g><text x="${x+26*off}" y="${(A+B)/2+14}" text-anchor="${off>0?'start':'end'}" fill="${col}" stroke="#000" stroke-width="10" paint-order="stroke" font-family="Inter" font-weight="900" font-size="46">${txt}</text>`};
  if(t>S.yes.end-.9&&t<S.mercury.start-.25){o+=line(200,6.371,384.4-1.737,'#ffd93b','376,292 km')}
  if(t>S.left.start&&t<S.nofit.start-.05){o+=line(150,top,384.4-1.737,'#ffd93b','136,098 km')}
  if(t>S.jupiter.start+.5&&t<S.nofit.start-.2){const X=px(jx),Y=py(jp.y+0);o+=`<text x="${Math.min(X,1050-0)-0}" y="${Y+230}" text-anchor="end" fill="#ff8a5c" stroke="#000" stroke-width="10" paint-order="stroke" font-family="Inter" font-weight="900" font-size="50">139,822 km</text>`}
  if(t>S.nofit.start+1.0&&t<S.why.start+.1){const a=384.4-1.737,b=jp.y+69.911;const X=px(4.1);o+=`<rect x="0" y="${py(b)}" width="1080" height="${py(a)-py(b)}" fill="#ff2e2e" opacity="${.22+.1*Math.sin(t*9)}"/>`+line(X,a,b,'#ff5a4d','3,724 km')+`<circle cx="${px(0)}" cy="${py(my)}" r="${1.737*sc1+4}" fill="none" stroke="#fff" stroke-width="5"/><text x="${px(-2.2)}" y="${py(my)+14}" text-anchor="end" fill="#fff" stroke="#000" stroke-width="10" paint-order="stroke" font-family="Inter" font-weight="900" font-size="46">MOON</text>`}
  if(t>S.why.start+.7&&t<S.apogee.start){const k=sm(S.why.start+2.6,S.why.start+3.6,t);o+=line(110,0,384.4*k,'#ff8a5c',k>.98?'384,400 km':'');if(k>.98)o+=`<text x="136" y="${py(192)+66}" fill="#ff8a5c" stroke="#000" stroke-width="8" paint-order="stroke" font-family="Inter" font-weight="800" font-size="36">center to center</text>`;o+=`<circle cx="${px(0)}" cy="${py(0)}" r="9" fill="#ff8a5c"/><circle cx="${px(0)}" cy="${py(my)}" r="7" fill="#ff8a5c"/>`}
  if(t>S.apogee.start&&t<S.fits.start-.1){o+=line(110,6.371,my-1.737,'#7dffb0',Math.round(376292+21100*ap).toLocaleString('en-US')+' km')}
  if(t>S.fits.start+.8){o+=line(620,jp.y+69.911,my-1.737,'#7dffb0','17,376 km to spare')}
  $('#ov').innerHTML=o;
  const fl=(m,c,a)=>m.material.uniforms.flash.value.set(...c,a);fl(jp.m,[1.5,.05,.03],t>hit&&t<S.why.start+.3?.45*Math.exp(-(t-hit)*1.2)+.12:0);if(t>S.fits.start+.8)fl(jp.m,[.2,1.4,.5],.4*Math.exp(-(t-S.fits.start-.8)*3));
  // header
  const step=['mercury','venus','mars','uranus','neptune','saturn'];let left=376292;step.forEach((k,i)=>{if(t>=S[k].start)left-=D[i][1]*1000*sm(S[k].start,S[k].start+.45,t)});
  if(t<S.mercury.start-.25)lab('WILL THEY FIT?','Earth ↔ Moon, true scale',t/.3+.6);
  else if(t<S.jupiter.start-.05)lab(Math.round(left).toLocaleString('en-US')+' km','gap left',2);
  else if(t<S.nofit.start)lab('JUPITER','the last one',(t-S.jupiter.start)/.3);
  else if(t<S.why.start)lab('DOESN’T FIT ❌','on average distance',(t-S.nofit.start)/.25);
  else if(t<S.apogee.start)lab('THE MISTAKE','measuring from the centers',(t-S.why.start)/.3);
  else if(t<S.fits.start+.7)lab('FARTHEST POINT','Moon at 405,500 km',(t-S.apogee.start)/.3);
  else if(t<S.end.start)lab('IT FITS! ✅','',(t-S.fits.start-.7)/.25);
  else lab('ONLY SOMETIMES','did you get it right?',(t-S.end.start)/.3);
  space.render(sc,cam)}}
