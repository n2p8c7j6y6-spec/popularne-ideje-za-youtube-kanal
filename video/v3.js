export function scene(H){const {S,J,sm,mix,cl,back,beach,space,T,fg,lab,$,THREE}=H,u=beach.u;
 const sc=new THREE.Scene();sc.add(space.bg);const cam=new THREE.PerspectiveCamera(45,.5625,.1,500);
 const earth=space.ball(6.371,T.earth,{earth:1,rim:[.16,.4,1]});earth.rotation.z=.3;sc.add(earth,space.halo(6.371,[.12,.32,.9]));
 const mg=new THREE.Group(),moon=space.ball(1.7374,T.moon,{gain:1.25});mg.add(moon);sc.add(mg);
 let sd=7;const rnd=()=>{sd=(sd*16807)%2147483647;return sd/2147483647};
 const n=9000,ico=new THREE.IcosahedronGeometry(1,1);{const p=ico.attributes.position;const mp={};for(let i=0;i<p.count;i++){const k=[p.getX(i),p.getY(i),p.getZ(i)].map(x=>x.toFixed(2)).join();mp[k]??=.62+.6*rnd();p.setXYZ(i,p.getX(i)*mp[k],p.getY(i)*mp[k],p.getZ(i)*mp[k])}ico.computeVertexNormals()}
 const cm=new THREE.ShaderMaterial({uniforms:{sun:{value:space.sun},heat:{value:0}},vertexShader:`attribute float hot;varying vec3 vN,vP;varying float vH;varying vec3 vC;void main(){vH=hot;vC=instanceColor;mat4 m=modelMatrix*instanceMatrix;vN=normalize(mat3(m)*normal);vec4 w=m*vec4(position,1.);vP=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}`,
  fragmentShader:`uniform vec3 sun;uniform float heat;varying vec3 vN,vP,vC;varying float vH;void main(){float d=max(dot(normalize(vN),sun),0.);float al=dot(vP,sun);float sh=(al<0.&&length(vP-sun*al)<6.371)?.06:1.;vec3 c=vC*(d*1.5+.10)*sh+vec3(2.2,.5,.08)*vH*heat;c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);gl_FragColor=vec4(pow(c,vec3(1./2.2)),1.);}`});
 ico.setAttribute('hot',new THREE.InstancedBufferAttribute(new Float32Array(Array.from({length:n},()=>Math.pow(rnd(),3))),1));
 const im=new THREE.InstancedMesh(ico,cm,n);im.frustumCulled=false;const col=new THREE.Color();const Q=[];for(let i=0;i<n;i++){let x,y,z;do{x=rnd()*2-1;y=rnd()*2-1;z=rnd()*2-1}while(x*x+y*y+z*z>1);const g=.16+.3*rnd();im.setColorAt(i,col.setRGB(g*1.08,g*.98,g*.86));
   let r;do{r=9.6+8.8*rnd()}while(rnd()>(Math.abs(r-14.6)<.35?.05:.45+.55*Math.sin(r*4.1)**2));Q.push({x,y,z,r,u:(rnd()+rnd()*.6-.8)/.8,s:.022+.12*Math.pow(rnd(),7)+(i<60?.12+.2*rnd():0),v:(rnd()-.5)*.10,a:rnd()*6,b:rnd()*6,d:rnd()})}sc.add(im);
 const ring=space.ringMesh(9.3,18.6,{color:new THREE.Color(2.1,1.9,1.6),opacity:0});sc.add(ring);
 const o3=new THREE.Object3D(),V=(...a)=>new THREE.Vector3(...a);
 const city=(t)=>{};
 function sky(t){R0();const d0=384.4;let d=d0,wall=0,amp=1,flood=0;
  if(t<S.now.start-.12){d=d0*Math.pow(19/d0,sm(.1,2.05,t));lab('THE MOON','is coming closer…',t/.3+.6)}
  else if(t<S.half.start-.1){lab('384,400 km','the Moon today',(t-S.now.start)/.3)}
  else if(t<S.tenth.start-.1){d=mix(d0,192.2,sm(S.half.start,S.half.start+1,t));lab(Math.round(d*10)/10==192.2?'192,200 km':Math.round(d*1000).toLocaleString('en-US')+' km','tides 8× stronger',2);amp=1+.5*sm(S.half.start,S.half.end,t)}
  else{d=Math.exp(mix(Math.log(192.2),Math.log(38.44),sm(S.tenth.start,S.tenth.start+1.8,t)));lab(Math.round(d*1000).toLocaleString('en-US')+' km',t<S.tide1000.start?'10× wider':'tides 1,000× stronger',2);
   amp=1.5+1.8*sm(S.tide1000.start,S.coast.start,t);wall=430*Math.pow(sm(S.tide1000.start+.3,S.coast.end+.1,t),1.3);flood=0}
  u.uF.value=2339;u.uHor.value=590+(amp-1)*4*Math.sin(t*2.2);u.uPD.value=Math.max(d-(d<300?4.5*sm(300,40,d):0),12);u.uPR.value=1.7374;u.uEl.value=.250;u.uRot.value=.1;u.uTint.value.set(.80,.87,1);u.uWall.value=wall;u.uAmp.value=amp;u.uCity.value=1;u.uSkyRing.value=0;u.uBright.value=1.15;u.uT.value=t+2;fg(0);beach.render()}
 function R0(){$('.fg').style.display=''}
 return t=>{
  if(t<S.roche.start-.1)return sky(t);
  if(t>=S.end.start-.12){R0();const x=t-S.end.start;u.uF.value=mix(980,900,sm(0,3,x));u.uHor.value=590;u.uPD.value=384.4;u.uEl.value=-.5;u.uPR.value=.01;u.uWall.value=0;u.uCity.value=0;u.uAmp.value=1.1;u.uSkyRing.value=1;u.uTint.value.set(1,.9,.72);u.uBright.value=1;u.uT.value=t;fg(0);lab('YOUR NIGHT SKY','goodbye, Moon',x/.3);return beach.render()}
  $('.fg').style.display='none';
  const k=sm(S.tear.start+.4,S.never.start+.3,t),sp=Math.pow(sm(S.never.start-1.2,S.saturn.start+.4,t),1.5),th=.03+(t-S.roche.start)*.022;
  const A=sm(S.roche.start,S.tear.start,t);const rr=mix(23,18.4,A);
  const mp=V(Math.sin(th)*rr,0,Math.cos(th)*rr);mg.position.copy(mp);mg.rotation.y=th;const str=.42*sm(S.roche.end-.8,S.tear.end,t);moon.scale.set(1-.18*str,1-.18*str,1+str*1.5);moon.rotation.y=0;
  moon.material.uniforms.brk.value=k<=0?0:.12+k*.95;moon.material.uniforms.heat.value=.35*sm(S.roche.end-.4,S.tear.start+1,t);moon.visible=k<.98;
  cm.uniforms.heat.value=sm(0,.25,k)*(1-sm(.15,.8,sp));im.visible=k>0;
  if(im.visible){for(let i=0;i<n;i++){const q=Q[i];const w=Math.pow(18.4/q.r,1.5);const e=1+k*(.35+1.1*q.d);const rx=q.x*1.62*e*.95,ry=q.y*1.62*e*(1-.0*k),rz=q.z*1.62*(1+str*1.5)*e*1.05;
    const rad=mix(rr+rz,q.r,sm(0,1,sp*1.15-.15*q.d));const a=th+rx/rr*(1+k*1.2)+(q.u*3.3+(w-1)*1.6)*sp+(t-S.never.start)*.10*w*sp;const y=mix(ry,q.v,sm(0,.8,sp));
    o3.position.set(Math.sin(a)*rad,y,Math.cos(a)*rad);o3.rotation.set(q.a+t*.6,q.b+t*.4,0);const s=q.s*mix(1.25,.95,sp)*sm(0,.12,k);o3.scale.setScalar(s);o3.updateMatrix();im.setMatrixAt(i,o3.matrix)}im.instanceMatrix.needsUpdate=true}
  ring.material.opacity=.80*sm(.55,1,sp);
  earth.rotation.y=2.2+t*.05;earth.material.uniforms.t.value=t*4;
  const z=sm(S.never.start-.4,S.saturn.start+.2,t);const cp=V(mix(-1.5,6,z),mix(14.5,27,z),mix(45,84,z)-(t-S.roche.start)*.35*(1-z));const la=V(mix(.6,0,z),mix(-1.6,0,z),0);
  cam.up.set(mix(0,.42,z),1,0).normalize();cam.position.copy(cp);cam.lookAt(la);
  space.bg.material.uniforms.off.value.set(t*6,z*160);
  if(t<S.tear.start-.1)lab('18,000 km','the Roche limit',(t-S.roche.start)/.3);else if(t<S.never.start-.1)lab('TORN APART','by Earth’s gravity',(t-S.tear.start)/.3);else if(t<S.ring.start-.1)lab('NO IMPACT','just debris',(t-S.never.start)/.3);else if(t<S.saturn.start-.1)lab('A NEW RING','made of Moon',(t-S.ring.start)/.3);else lab('EARTH 2.0','now with rings',(t-S.saturn.start)/.3);
  space.render(sc,cam)}}
