import json,re,sys,numpy as np,soundfile as sf
from kokoro_onnx import Kokoro
S='assets'
k=Kokoro(S+'/kokoro/kokoro-v1.0.onnx',S+'/kokoro/voices-v1.0.bin')
# (id, spoken, caption or None, gap after)
V={
'v1':[('hook','This is how big Jupiter would look, if it replaced the Moon.',.35),
('moon',"Here's the real Moon.",.35),
('mercury','Swap in Mercury. Barely bigger.',.25),
('mars','Mars. Twice as wide.',.25),
('venus','Venus. Three and a half times wider.',.3),
('neptune','Neptune. Fourteen times wider.',.3),
('uranus','Uranus. Even bigger.',.3),
('saturn','Saturn. Its rings would span almost forty degrees of sky.',.35),
('jupiter','And Jupiter. Forty times wider than the Moon.',.4),
('catch',"But here's the catch. Jupiter wouldn't orbit us.",.15),
('orbit','We would orbit Jupiter. One lap, every thirty-seven hours.',.35),
('tides','And the tides? Twenty-six thousand times stronger.',.5),
('end','So, which planet would you pick?',.5)],
'v2':[('hook','Can every planet fit between Earth and the Moon?',.3),
('yes',"The internet says yes. Let's check, at true scale.",.35),
('mercury','Mercury.',.3),('venus','Venus.',.3),('mars','Mars.',.35),
('uranus','Uranus.',.35),('neptune','Neptune.',.35),('saturn','Saturn.',.4),
('left','Only Jupiter is left. The gap is a hundred and thirty-six thousand kilometers.',.2),
('jupiter','Jupiter is almost a hundred and forty thousand.',.45),
('nofit',"It doesn't fit! It's too wide, by more than the entire Moon.",.4),
('why','People get this wrong, because they measure from the center of Earth, to the center of the Moon.',.35),
('apogee',"But the Moon's orbit isn't a perfect circle. At its farthest point, the gap grows.",.2),
('fits','And Jupiter slides right in.',.45),
('end','So the real answer is: only sometimes. Did you get it right?',.5)],
'v3':[('hook','What if the Moon kept getting closer?',.35),
('now','Right now, it is three hundred and eighty-four thousand kilometers away.',.3),
('half','Cut that in half, and tides get eight times stronger.',.35),
('tenth','At a tenth of the distance, the Moon looks ten times wider.',.25),
('tide1000','And the tides? A thousand times stronger.',.2),
('coast','Every coastline on Earth goes under.',.5),
('roche','But at eighteen thousand kilometers, something stranger happens.',.35),
('tear',"Earth's gravity pulls so unevenly, that the Moon gets torn apart.",.5),
('never','It never even hits us.',.35),
('ring','Instead, the pieces spread out, into a giant ring.',.4),
('saturn','Earth would look like Saturn.',.4),
('end','And this would be your night sky.',.9)]}
voice=sys.argv[1] if len(sys.argv)>1 else 'am_michael'
for v,L in V.items():
    out=[];t=.12;tl=[];sr=24000;buf=[np.zeros(int(.12*sr))]
    for id,txt,gap in L:
        a,sr=k.create(txt,voice=voice,speed=1.08,lang='en-us')
        idx=np.where(np.abs(a)>.012)[0];a=a[max(0,idx[0]-300):idx[-1]+900]
        d=len(a)/sr;tl.append(dict(id=id,text=txt,start=round(t,3),end=round(t+d,3)))
        buf+=[a,np.zeros(int(gap*sr))];t+=d+gap
    x=np.concatenate(buf);sf.write(f'{v}_vo.wav',x,sr)
    json.dump(dict(dur=round(len(x)/sr,3),seg=tl),open(f'{v}.json','w'),indent=0)
    print(v,round(len(x)/sr,2),[(s['id'],s['start']) for s in tl])
