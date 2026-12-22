import * as THREE from 'three';
const FS=`precision highp float;
uniform float uT,uF,uHor,uPR,uPD,uEl,uRot,uMix,uRing,uRoll,uWall,uCity,uAmp,uSkyRing,uBright,uFlood,uAz;
uniform vec3 uTint; uniform sampler2D tA,tB,tR; out vec4 o;
#define PI 3.14159265
float h1(float n){return fract(sin(n*127.1)*43758.5453);}
float h2(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float ns(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+1.),f.x),f.y);}
float fbm(vec2 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*ns(p);p=mat2(1.6,1.2,-1.2,1.6)*p;a*=.5;}return s;}
vec3 L=normalize(vec3(-.5,.32,-.8));
vec4 planet(vec3 d,float lod){ // rgb,cover
  vec3 c=uPD*vec3(sin(uAz)*cos(uEl),sin(uEl),cos(uAz)*cos(uEl));
  vec3 col=vec3(0);float cov=0.;
  float b=dot(d,c),px=uPD/uF*(1.+lod*14.);
  vec3 q=d*b-c;float r=length(q);
  float edge=1.-smoothstep(uPR-px,uPR+px*.6,r);
  // basis with roll
  vec3 f=normalize(c),rt=normalize(cross(vec3(0,1,0),f)),up=cross(f,rt);
  float cr=cos(uRoll),sr=sin(uRoll);vec3 X=rt*cr+up*sr,Y=-rt*sr+up*cr;
  float tl=.32;vec3 Yp=normalize(Y*cos(tl)-f*sin(tl)),Zp=cross(X,Yp);
  float tp=1e9;
  if(edge>0.){float k=sqrt(max(uPR*uPR-r*r,0.));tp=b-k;vec3 n=(d*tp-c)/uPR;
    vec3 m=vec3(dot(n,X),dot(n,Yp),dot(n,Zp));
    vec2 uv=vec2(atan(m.z,m.x)/(2.*PI)+uRot,asin(clamp(m.y,-1.,1.))/PI+.5);
    float ml=lod*4.;
    vec3 a=mix(textureLod(tA,uv,ml).rgb,textureLod(tB,uv,ml).rgb,uMix);a=pow(a,vec3(2.5));a=max(mix(vec3(dot(a,vec3(.3,.59,.11))),a,1.28),0.);
    float nl=dot(normalize(n),L);float li=smoothstep(-.06,.75,nl);
    float mu=max(dot(-d,n),0.);
    col=a*li*(.45+.75*pow(mu,.55))*.82*uBright;
    if(uRing>0.){float s2=dot(-n*uPR,Yp)/dot(L,Yp);vec3 hp=n*uPR+L*s2;float rr=length(hp);if(s2>0.&&rr>74.&&rr<137.)col*=1.-.6*uRing*textureLod(tR,vec2((rr-74.)/66.,.5),2.).a;}
    cov=edge;}
  if(uRing>0.){float t=dot(c,Yp)/dot(d,Yp);if(t>0.){vec3 hp=d*t-c;float rr=length(hp);float k=(rr-74.5)/65.7;
    if(k>0.&&k<1.&&(t<tp||cov<.5)){vec4 g=textureLod(tR,vec2(k,.5),1.5+lod*2.);
     float sh=1.;float bl=dot(hp,L);if(bl<0.&&length(hp-L*bl)<uPR)sh=.08;
     float al=g.a*uRing*.95;vec3 rc=pow(g.rgb,vec3(2.1))*vec3(1.,.92,.78)*.95*sh*uBright;col=mix(col,rc,al);cov=max(cov,al);}}}
  return vec4(col,cov);}
float ringSky(vec3 d,out float br){ // ring of debris around Earth, observer lat ~32
  float la=.56;vec3 up=vec3(0,1,0);vec3 O=up*6.371;vec3 n=normalize(vec3(0.,sin(la),cos(la)*-1.));n=normalize(n+vec3(.28,0,0));
  float t=-dot(O,n)/dot(d,n);br=0.;if(t<0.)return 0.;vec3 p=O+d*t;float r=length(p);
  float e=smoothstep(8.6,9.4,r)*(1.-smoothstep(17.8,18.6,r));if(e<=0.)return 0.;
  float a=.35+.65*ns(vec2(r*3.1,1.));a*=.55+.45*ns(vec2(r*13.,4.));a*=smoothstep(.0,.25,abs(r-14.6));
  float an=atan(p.z,p.x)*60.;br=pow(ns(vec2(an*3.,r*22.)),6.)*.9;return e*a;}
vec3 sky(vec3 d,float lod){
  float y=max(d.y,0.);
  vec3 c=mix(vec3(.020,.042,.090),vec3(.0022,.0045,.015),pow(smoothstep(0.,.5,y),.55));
  c+=vec3(.20,.085,.045)*exp(-y*22.)*.42;
  c+=uTint*uTint*.010*exp(-y*4.);
  vec3 pc=vec3(sin(uAz)*cos(uEl),sin(uEl),cos(uAz)*cos(uEl));float ang=acos(clamp(dot(d,pc),-1.,1.)),ar=asin(min(uPR/uPD,1.));
  float gl=exp(-max(ang-ar,0.)*(11./(1.+ar*9.)));
  vec4 p=planet(d,lod);
  if(lod<.5&&p.a<.9){vec2 g=vec2(atan(d.x,d.z),asin(d.y))*150.;vec2 i=floor(g),f=fract(g)-.5;float h=h2(i);
    if(h>.86){vec2 k=(vec2(h2(i+7.),h2(i+13.))-.5)*.7;float s=exp(-dot(f-k,f-k)*mix(700.,190.,pow(h1(h*91.),6.)));c+=s*(.25+1.1*pow(h1(h*77.),4.))*mix(vec3(.7,.82,1.),vec3(1.,.85,.7),h1(h*33.))*(.8+.2*sin(uT*3.+h*400.))*smoothstep(0.,.12,y);}
  }
  if(uSkyRing>0.){float br;float a=ringSky(d,br)*uSkyRing;c+=a*(vec3(.92,.84,.72)*.75+br);}
  c+=uTint*uTint*(gl*gl*.055+gl*.018)*uBright;
  c=c*(1.-p.a*.55)+p.rgb;
  // thin clouds
  if(d.y>0.){vec2 q=d.xz/(d.y+.10)*vec2(.9,1.5)+vec2(uT*.012,0.);float f=fbm(q);float cl=smoothstep(.50,.85,f)*smoothstep(.32,.03,y)*smoothstep(0.,.02,y);
    c=mix(c,vec3(.010,.016,.030)+uTint*uTint*(.015+.13*gl)*uBright+vec3(.03,.016,.01),cl*.6);}
  return c;}
void main(){
  vec2 px=gl_FragCoord.xy;float hy=px.y-uHor;vec3 d=normalize(vec3((px.x-540.)/uF,hy/uF,1.));
  vec3 c;
  float az=px.x;
  float crest=uWall*(1.+.10*(ns(vec2(az*.006,uT*.5))-.5)+.035*(ns(vec2(az*.03,uT*1.3))-.5));
  if(hy>0.){
    c=sky(d,0.);
    // city skyline
    if(uCity>0.){for(int k=0;k<2;k++){float w=k==0?34.:46.;float id=floor((az+float(k)*17.)/w);float hh=h1(id*3.7+float(k)*51.);
      float env=exp(-pow((az-(k==0?300.:720.))/260.,2.));float H=(18.+hh*115.*env+env*26.)*uCity;float fx=fract((az+float(k)*17.)/w);
      if(hy<H&&fx>.06&&fx<.95){vec3 b=vec3(.012,.017,.03)*(k==0?1.4:1.);vec2 g=vec2(floor(fx*w/5.),floor(hy/7.));float lit=step(.80,h2(g+id*9.));
       vec2 gf=vec2(fract(fx*w/5.),fract(hy/7.));lit*=step(.25,gf.x)*step(.35,gf.y);lit*=step(crest*.8,hy+4.);
       c=b*.7+lit*vec3(1.,.62,.26)*.5*h2(g+3.);}}}
    // wave wall
    if(uWall>1.&&hy<crest){float v=hy/crest;vec2 q=vec2(az*.012,v*2.2-uT*.55);float f=fbm(q*vec2(1.,1.6)+fbm(q*2.));
      float st=fbm(vec2(az*.022+fbm(vec2(az*.01,v*4.-uT))*1.6,v*6.-uT*1.6));
      vec3 w=mix(vec3(.008,.03,.045),vec3(.03,.12,.15),v*.8+.3*f);w+=uTint*.10*pow(v,2.)*uBright;
      w+=vec3(.36,.47,.52)*smoothstep(.48,.86,st)*(.10+.55*v*v);
      float fo=smoothstep(.86,.99,v+.12*(ns(vec2(az*.05,uT*2.))-.5));w=mix(w,vec3(.72,.82,.88)*(.45+.35*uBright),fo*.85);
      float mist=smoothstep(.45,0.,v);w=mix(w,vec3(.17,.23,.28),mist*(.55+.45*ns(vec2(az*.012+uT,v*4.-uT*.8))));c=w*(.75+.5*exp(-pow((az-540.)/420.,2.)));}
    else if(uWall>1.){float sp=exp(-(hy-crest)/(18.+uWall*.08));c+=vec3(.30,.38,.44)*sp*.42*smoothstep(.2,.8,fbm(vec2(az*.018+uT*.6,hy*.022-uT*1.6)));}
  } else {
    float t=2.2/max(-d.y,.0006);vec2 p=d.xz*t;p.y+=uT*.9;
    float fl=1./(1.+t*.010);
    vec2 e=vec2(.05+.004*t,0.);
    #define W(q) (ns((q)*vec2(.9,1.7)+uT*vec2(.35,.5))*.5+ns((q)*vec2(2.3,3.9)-uT*vec2(.5,-.7))*.27+ns((q)*vec2(6.1,8.3)+uT*1.1)*.12+ns((q)*vec2(.23,.41)-uT*.16)*1.1)
    float w0=W(p),wx=W(p+e.xy),wz=W(p+e.yx);
    vec3 n=normalize(vec3(-(wx-w0)/e.x*.30*uAmp*fl,1.,-(wz-w0)/e.x*.30*uAmp*fl));
    vec3 r=reflect(d,n);r.y=abs(r.y)+.004;r=normalize(r);
    float fr=.03+.97*pow(1.-max(dot(-d,n),0.),5.);fr=clamp(fr,0.,.92);
    vec3 s=sky(r,.7);
    c=mix(vec3(.004,.016,.026)+uTint*.012,s,fr);
    vec3 pc=normalize(vec3(sin(uAz)*cos(uEl),sin(uEl),cos(uAz)*cos(uEl)));
    c+=uTint*pow(max(dot(r,pc),0.),260.)*.55*uBright;
    float foam=smoothstep(.55,.85,fbm(p*vec2(.55,1.5)+w0*.8))*smoothstep(150.,12.,t)*clamp((uAmp-1.)*.5,0.,1.);foam*=.35+.65*ns(p*vec2(7.,12.));c=mix(c,vec3(.24,.31,.35),foam*.75);
    c=mix(c,vec3(.03,.035,.05)+uTint*.012,smoothstep(-26.,0.,hy)*.5);
    if(uWall>1.){float mm=exp(hy/(12.+uWall*.22));c=mix(c,vec3(.17,.23,.28)*(.75+.5*exp(-pow((az-540.)/420.,2.))),mm*(.55+.45*ns(vec2(az*.012+uT,-uT*.8))));}
  }
  c*=1.25;c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14);c=pow(clamp(c,0.,1.),vec3(1./2.2));
  vec2 u=px/vec2(1080.,1920.)-.5;c*=1.-.32*dot(u,u);c+=(h2(px+fract(uT)*91.)-.5)*.016;
  o=vec4(c,1.);}`;
export function makeBeach(renderer,T){
  const u={};for(const [k,v] of Object.entries({uT:0,uF:2339,uHor:590,uPR:1.737,uPD:384.4,uEl:.271,uRot:0,uMix:0,uRing:0,uRoll:.9,uWall:0,uCity:0,uAmp:1,uSkyRing:0,uBright:1,uFlood:0,uAz:0}))u[k]={value:v};
  u.uTint={value:new THREE.Vector3(.8,.85,1)};u.tA={value:T.moon};u.tB={value:T.moon};u.tR={value:T.ring};
  const m=new THREE.ShaderMaterial({glslVersion:THREE.GLSL3,uniforms:u,vertexShader:'void main(){gl_Position=vec4(position.xy,0.,1.);}',fragmentShader:FS,depthTest:false,depthWrite:false});
  const s=new THREE.Scene();const q=new THREE.Mesh(new THREE.PlaneGeometry(2,2),m);q.frustumCulled=false;s.add(q);const c=new THREE.Camera();
  return {u,render(){renderer.autoClear=true;renderer.render(s,c)}};
}
