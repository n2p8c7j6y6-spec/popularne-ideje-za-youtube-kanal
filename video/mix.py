import json,numpy as np,soundfile as sf,sys
from scipy.signal import resample_poly,butter,sosfilt
SR=48000;rng=np.random.default_rng(3)
def lp(x,f,o=2):return sosfilt(butter(o,f,'low',fs=SR,output='sos'),x,axis=0)
def hp(x,f,o=2):return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x,axis=0)
def bp(x,a,b):return sosfilt(butter(2,[a,b],'band',fs=SR,output='sos'),x,axis=0)
def rev(x,s=2.2):
    n=int(s*SR);t=np.arange(n)/SR
    from scipy.signal import fftconvolve
    out=np.zeros((len(x),2))
    for c in range(2):
        ir=lp(rng.standard_normal(n)*np.exp(-t*3.2),4500);ir/=np.sqrt((ir**2).sum());out[:,c]=fftconvolve(x if x.ndim==1 else x[:,c],ir)[:len(x)]
    return out
def boom(g=1):
    t=np.arange(int(1.8*SR))/SR;p=2*np.pi*np.cumsum(38+70*np.exp(-t*9))/SR
    return g*(np.sin(p)*np.exp(-t*2.6)+.25*lp(rng.standard_normal(len(t)),300)*np.exp(-t*9))
def whoosh(d=.55,g=1):
    n=int(d*SR);t=np.linspace(0,1,n);x=rng.standard_normal(n);y=np.zeros(n);B=512
    lo=bp(x,300,900);mi=bp(x,800,2600);e=np.sin(np.pi*t**1.6)**2;return g*(lo*(1-t)+mi*t)*e*.9
def ding(f=880,g=1):
    t=np.arange(int(1.1*SR))/SR;return g*sum(a*np.sin(2*np.pi*f*m*t)*np.exp(-t*k) for m,a,k in[(1,1,5),(2.01,.4,8),(3.0,.18,12)])
def riser(d,g=1):
    n=int(d*SR);t=np.linspace(0,1,n);f=90*2**(t*2.2);return g*(.5*np.sin(2*np.pi*np.cumsum(f)/SR)+.7*bp(rng.standard_normal(n),500,3500)*t)*t**2.2
def rumble(d,g=1):
    n=int(d*SR);t=np.linspace(0,1,n);return g*(2.4*lp(rng.standard_normal(n),140)+.5*bp(rng.standard_normal(n),250,1400)*(.6+.4*np.sin(t*37)))*np.minimum(1,t*3)*np.minimum(1,(1-t)*5)
def music(D,root,prog,bpm):
    n=int(D*SR);t=np.arange(n)/SR;o=np.zeros((n,2));bar=60/bpm*4
    hz=lambda s:root*2**(s/12)
    for i in range(int(D/bar)+1):
        a=int(i*bar*SR);b=min(n,int((i+1.35)*bar*SR));
        if a>=n:break
        T=np.arange(b-a)/SR;env=np.minimum(1,T/.9)*np.minimum(1,(T[-1]-T+1e-3)/1.1)
        for s in prog[i%len(prog)]:
            for c in range(2):
                f=hz(s)*(1+(c-.5)*.004);w=sum(np.sin(2*np.pi*f*k*T+k*c)/k**1.7 for k in(1,2,3,4,5));o[a:b,c]+=w*env*.05
        f=hz(prog[i%len(prog)][0]-12);o[a:b]+=(np.sin(2*np.pi*f*T)*env*.16)[:,None]
    # pulse arpeggio
    st=60/bpm/2
    for i in range(int(D/st)):
        a=int(i*st*SR);ch=prog[int(i*st/bar)%len(prog)];f=hz(ch[(i*2+i//4)%len(ch)]+24);T=np.arange(int(.5*SR))/SR;w=np.sin(2*np.pi*f*T+1.2*np.sin(2*np.pi*f*2*T)*np.exp(-T*14))*np.exp(-T*9)*.06*(1 if i%4==0 else .6)
        e=min(n,a+len(w));p=.5+.35*np.sin(i*1.3);o[a:e,0]+=w[:e-a]*(1-p);o[a:e,1]+=w[:e-a]*p
        if i%4==0:
            k=boom(.10)[:int(.35*SR)]*np.linspace(1,0,int(.35*SR));e=min(n,a+len(k));o[a:e]+=k[:e-a,None]
    return lp(o,5200)+.35*rev(o,2.5)
def build(v,root,prog,bpm,fx):
    J=json.load(open(v+'.json'));S={s['id']:s for s in J['seg']};D=J['dur'];n=int(D*SR)
    vo,sr=sf.read(v+'_vo.wav');vo=resample_poly(vo,2,1);vo=np.pad(vo,(0,max(0,n-len(vo))))[:n];vo=hp(vo,80);vo/=np.abs(vo).max();vo=np.tanh(vo*1.7)*.62
    m=music(D,root,prog,bpm);m=m[:n]/np.abs(m).max()*.5
    env=lp(np.abs(vo),5);env=np.clip(env/env.max()*2.2,0,1);m*=(1-.55*env)[:,None]
    F=np.zeros((n+SR*4,2))
    for t,x in fx(S,D):
        a=max(0,int(t*SR));F[a:a+len(x)]+=(x[:len(F)-a])[:,None]
    F=F[:n];F=F+.3*rev(F,1.8)
    out=np.stack([vo,vo],1)+.62*m+F*.33;out+=.05*rev(vo,1.0)
    f=int(.25*SR);out[-f:]*=np.linspace(1,0,f)[:,None]**.7;out/=max(1,np.abs(out).max()/.95);sf.write(v+'_mix.wav',out,SR);print(v,D)
def f1(S,D):
    L=[(0,boom(1.2))]
    for i,k in enumerate(['moon','mercury','mars','venus','neptune','uranus','saturn','jupiter']):L+=[(S[k]['start']-.28,whoosh(.5,.5+.05*i)),(S[k]['start']+.1,boom(.25+.13*i))]
    s=S['tides'];return L+[(S['catch']['start']-.1,boom(.9)),(S['orbit']['start']-.2,whoosh(.6,.6)),(s['start']-1.2,riser(1.3,.6)),(s['start'],rumble(S['end']['start']-s['start']+.5,.9)),(S['end']['start']-.1,ding(660,.5))]
def f2(S,D):
    L=[(0,boom(1)),(S['yes']['end']-1,whoosh(.9,.8))]
    for i,k in enumerate(['mercury','venus','mars','uranus','neptune','saturn']):L+=[(S[k]['start']-.2,whoosh(.4,.5)),(S[k]['start']+.12,ding(520*2**(i/6),.35)),(S[k]['start']+.16,boom([.2,.3,.25,.6,.6,.9][i]))]
    h=S['nofit']['start']+.12;return L+[(S['jupiter']['start']-.1,whoosh(1,.7)),(h-1.3,riser(1.3,.7)),(h,boom(1.7)),(h+.02,rumble(.7,.7)),(S['why']['start']+.2,whoosh(.8,.5)),(S['apogee']['start']+.5,riser(3.2,.35)),(S['fits']['start']-.05,whoosh(.9,.8)),(S['fits']['start']+.8,boom(1)),(S['fits']['start']+.82,ding(784,.7)),(S['fits']['start']+.95,ding(1175,.6))]
def f3(S,D):
    return [(0,boom(.9)),(.1,riser(2,.6)),(S['now']['start']-.1,boom(.9)),(S['half']['start']-.1,whoosh(1.1,.6)),(S['tenth']['start']-.1,whoosh(1.8,.8)),(S['tenth']['start']+1.6,boom(1)),(S['tide1000']['start'],rumble(S['roche']['start']-S['tide1000']['start']+.1,1.1)),(S['roche']['start']-.1,boom(1.1)),(S['tear']['start']-1,riser(1.6,.6)),(S['tear']['start']+.5,boom(1.6)),(S['tear']['start']+.5,rumble(4,1.0)),(S['ring']['start'],whoosh(2.4,.7)),(S['saturn']['start']-.05,boom(.9)),(S['end']['start']-.15,boom(1)),(S['end']['start'],ding(523,.45)),(S['end']['start']+.25,ding(784,.4))]
build('v1',110,[[0,7,12,15],[-4,3,8,12],[3,7,10,15],[-2,5,10,14]],92,f1)
build('v2',98,[[0,7,10,15],[3,7,10,14],[-4,3,8,12],[-2,5,9,14]],104,f2)
build('v3',87.31,[[0,7,12,15],[1,5,8,13],[-4,3,8,12],[0,3,7,14]],80,f3)
