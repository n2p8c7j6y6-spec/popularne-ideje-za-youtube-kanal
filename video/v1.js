export function scene(H){const {S,sm,mix,cl,back,beach,T,fg,lab}=H,u=beach.u;
 const P={jupiter:[69.911,'JUPITER','40× wider than the Moon',[1,.84,.66]],moon:[1.7374,'THE MOON','what you see tonight',[.8,.86,1]],mercury:[2.44,'MERCURY','1.4× wider',[.82,.8,.78]],mars:[3.39,'MARS','2× wider',[1,.55,.35]],venus:[6.05,'VENUS','3.5× wider',[1,.92,.72]],neptune:[24.62,'NEPTUNE','14× wider',[.38,.55,1]],uranus:[25.36,'URANUS','14.6× wider',[.6,.92,1]],saturn:[58.23,'SATURN','33× wider + rings',[1,.88,.66]]};
 const K=[['jupiter',-9],['moon',S.moon.start],...['mercury','mars','venus','neptune','uranus','saturn','jupiter'].map(k=>[k,S[k].start])];
 return t=>{let i=0;K.forEach((k,j)=>{if(t>=k[1]-.05)i=j});const [n,s]=K[i],p=P[n],q=P[K[Math.max(0,i-1)][0]];const x=cl((t-s+.05)/.55),k=i?back(x):1;
  u.uT.value=t+3;u.uEl.value=.250;u.uPR.value=Math.max(.3,mix(q[0],p[0],k));u.tA.value=T[i?K[i-1][0]:n];u.tB.value=T[n];u.uMix.value=i?sm(.1,.6,x):1;u.uRot.value=.12+t*.008;
  const rn=n=='saturn'?sm(.3,1,x):(i&&K[i-1][0]=='saturn'?1-sm(0,.35,x):0);u.uRing.value=rn;u.uRoll.value=mix(.25,.95,rn);
  const c=p[3].map((a,j)=>mix(q[3][j],a,sm(0,1,x)));u.uTint.value.set(...c);u.uBright.value=1+.5*Math.exp(-Math.abs(x-.35)*9)*(i&&x<1?1:0);
  const td=S.tides;const w=sm(td.start-.1,td.end+.3,t);const e=1-sm(S.end.start-.1,S.end.start+.5,t);u.uWall.value=w*e*470;u.uAmp.value=1+2.2*w*e;
  // slow push in
  u.uHor.value=590+6*Math.sin(t*.7)*(1+2*w*e);u.uF.value=2339*(1+.0*t);
  fg(0);
  const lt=t-s;if(i==0)lab('JUPITER?','if it replaced the Moon',t/.3+.6);
  else if(t<S.catch.start-.2)lab(p[1],p[2],lt/.3);
  else if(t<S.orbit.start-.1)lab('318× EARTH’S MASS','Jupiter is the boss here',(t-S.catch.start)/.3);
  else if(t<td.start-.1)lab('1 LAP = 37 HOURS','Earth becomes the moon',(t-S.orbit.start)/.3);
  else if(t<S.end.start-.1)lab(Math.round(26000*sm(td.start,td.start+1.6,t)/100)*100>=1000?(Math.round(260*sm(td.start,td.start+1.6,t))*100).toLocaleString('en-US')+'×':'1×','stronger tides',(t-td.start)/.3);
  else lab('YOUR PICK?','comment below',(t-S.end.start)/.3);
  beach.render();}}
