import * as THREE from 'three';
const TM=`vec3 tm(vec3 c){c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);return pow(clamp(c,0.,1.),vec3(1./2.2));}
float h3(vec3 p){p=fract(p*.3183+.1);p*=17.;return fract(p.x*p.y*p.z*(p.x+p.y+p.z));}
float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+1.),f.x),f.y),f.z);}
float f3(vec3 p){return n3(p)*.55+n3(p*2.1)*.28+n3(p*4.3)*.17;}`;
const VS=`varying vec3 vN,vP,vO;varying vec2 vU;void main(){vU=uv;vO=position;vN=normalize(mat3(modelMatrix)*normal);vec4 w=modelMatrix*vec4(position,1.);vP=w.xyz;gl_Position=projectionMatrix*viewMatrix*w;}`;
export function makeSpace(R,T,H){
 const sun=new THREE.Vector3(-.62,.42,.66).normalize();
 const ball=(r,map,o={})=>{const m=new THREE.ShaderMaterial({vertexShader:VS,transparent:!!o.tr,uniforms:{map:{value:map},night:{value:T.night},cl:{value:T.clouds},sun:{value:sun},t:{value:0},rim:{value:new THREE.Color(...(o.rim||[0,0,0]))},earth:{value:o.earth?1:0},ortho:{value:o.ortho?1:0},brk:{value:0},heat:{value:0},gain:{value:o.gain||1},alpha:{value:1},flash:{value:new THREE.Vector4(0,0,0,0)}},
  fragmentShader:TM+`varying vec3 vN,vP,vO;varying vec2 vU;uniform sampler2D map,night,cl;uniform vec3 sun,rim;uniform float t,earth,ortho,brk,heat,gain,alpha;uniform vec4 flash;
  void main(){vec3 N=normalize(vN),V=ortho>.5?vec3(0,0,1):normalize(cameraPosition-vP);float nl=dot(N,sun);float d=smoothstep(-.08,.95,nl);
   vec3 a=pow(texture2D(map,vU).rgb,vec3(2.3));a=max(mix(vec3(dot(a,vec3(.3,.59,.11))),a,1.15),0.);vec3 c;
   if(earth>.5){float cc=texture2D(cl,vU+vec2(t*.0012,0.)).r;a=mix(a*1.05,vec3(.8),smoothstep(.15,.95,cc)*.9);c=a*d*1.35;c+=pow(texture2D(night,vU).rgb,vec3(1.7))*vec3(1.,.75,.45)*1.6*smoothstep(.12,-.12,nl)*(1.-cc*.7);
     vec3 h=normalize(sun+V);c+=vec3(.9,.8,.6)*pow(max(dot(N,h),0.),60.)*.25*(1.-cc);}
   else c=a*d*1.5*gain;
   float fr=pow(1.-max(dot(N,V),0.),3.);c+=rim*fr*(.12+1.5*smoothstep(-.25,.7,nl));c+=a*.012;
   if(brk>0.){float n=f3(vO*2.6+3.);float k=brk*1.05;if(n<k*.95-.05)discard;float e=smoothstep(k+.07,k-.02,n);c+=vec3(2.6,.62,.10)*e*smoothstep(0.,.08,brk);}
   c+=vec3(1.4,.35,.08)*heat*fr;c=mix(c,flash.rgb,flash.a);gl_FragColor=vec4(tm(c*1.15),alpha);}`});
  const g=new THREE.Mesh(new THREE.SphereGeometry(r,96,64),m);g.userData.r=r;return g};
 const halo=(r,col,o=1.045)=>new THREE.Mesh(new THREE.SphereGeometry(r*o,96,64),new THREE.ShaderMaterial({vertexShader:VS,side:THREE.BackSide,transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,uniforms:{sun:{value:sun},c:{value:new THREE.Color(...col)}},fragmentShader:`varying vec3 vN,vP;uniform vec3 sun,c;void main(){vec3 N=normalize(vN),V=normalize(cameraPosition-vP);float k=pow(max(dot(N,-V),0.)*2.6,2.2);gl_FragColor=vec4(c*k*smoothstep(-.35,.6,dot(N,sun)),1.);}`}));
 const ringMesh=(a,b,o={})=>{const g=new THREE.RingGeometry(a,b,220,1);const u=g.attributes.uv,p=g.attributes.position;for(let i=0;i<u.count;i++)u.setXY(i,(Math.hypot(p.getX(i),p.getY(i))-a)/(b-a),.5);
  const m=new THREE.Mesh(g,new THREE.MeshBasicMaterial({map:T.ring,side:2,transparent:true,depthWrite:false,...o}));m.rotation.x=-Math.PI/2;return m};
 // star background
 const bg=new THREE.Mesh(new THREE.PlaneGeometry(2,2),new THREE.ShaderMaterial({depthTest:false,depthWrite:false,uniforms:{off:{value:new THREE.Vector2()},z:{value:1},t:{value:0}},vertexShader:'void main(){gl_Position=vec4(position.xy,1.,1.);}',fragmentShader:TM+`uniform vec2 off;uniform float z,t;float h(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
  void main(){vec2 p=(gl_FragCoord.xy-vec2(540.,960.))*z+off;vec3 c=vec3(.0025,.004,.011);float f=f3(vec3(p*.0022,1.));float b=exp(-pow((p.x*.6+p.y*.42+150.)/330.,2.));c+=b*f*f*vec3(.040,.032,.062)*1.3+vec3(.010,.022,.045)*pow(f3(vec3(p*.0014,7.)),3.);
  for(int k=0;k<2;k++){float s=k==0?27.:64.;vec2 g=p/s+float(k)*37.;vec2 i=floor(g),q=fract(g)-.5;float r=h(i);if(r>.80){vec2 o=(vec2(h(i+5.),h(i+11.))-.5)*.7;float w=k==0?2.:3.4;float m=exp(-dot(q-o,q-o)*s*s/w);c+=m*(.12+1.3*pow(h(i+19.),5.))*mix(vec3(.65,.8,1.),vec3(1.,.85,.68),h(i+23.));}}
  gl_FragColor=vec4(tm(c),1.);}`}));bg.frustumCulled=false;bg.renderOrder=-10;
 return {sun,ball,halo,ringMesh,bg,THREE,render(s,c){R.render(s,c)}};
}
