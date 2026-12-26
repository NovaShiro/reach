"""Synthesises all music and sound effects. python3 tools/audio/make_audio.py"""
import numpy as np, subprocess, os, sys
from concurrent.futures import ProcessPoolExecutor
SR=44100; OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../assets/audio')
R=np.random.default_rng(4)
def T(d): return np.arange(int(d*SR))/SR
def hz(m): return 440*2**((m-69)/12)
def noise(d): return R.standard_normal(int(d*SR))
def band(x,lo,hi):
    F=np.fft.rfft(x);f=np.fft.rfftfreq(len(x),1/SR);return np.fft.irfft(F*(1/(1+(f/hi)**4))*(1-1/(1+(f/max(lo,1))**4)),len(x))
def koto(m,d=1.6,b=1.):
    t=T(d);f=hz(m);x=sum(np.sin(2*np.pi*f*k*(1+.0004*k*k)*t+k)*np.exp(-t*(1.8+k*1.5))/k**1.15*(1 if k%5 else .3) for k in range(1,13) if f*k<16000)
    x[:300]+=noise(300/SR)[:300]*.25*b*np.linspace(1,0,300);return x*np.minimum(1,t*600)*np.minimum(1,(d-t)*20)*.5
def flute(m,d):
    t=T(d);f=hz(m);v=np.minimum(1,np.maximum(0,t-.18)*3)*.006*np.sin(2*np.pi*5.2*t);sc=1-.03*np.exp(-t*18)
    p=2*np.pi*np.cumsum(f*(sc+v))/SR;e=np.minimum(1,t*12)*np.minimum(1,(d-t)*9)
    return (np.sin(p)+.28*np.sin(2*p)+.1*np.sin(3*p)+band(noise(d),f*.8,f*3)*.12)*e*.34
def pad(ms,d,a=.8):
    t=T(d);e=np.minimum(1,t/a)*np.minimum(1,(d-t)/a);o=0
    for m in ms:
        for dt in(-.05,.05): o=o+sum(np.sin(2*np.pi*hz(m+dt)*k*t+m*k)/k**1.7 for k in range(1,8))
    return o*e*.05
def bass(m,d):
    t=T(d);f=hz(m);return (np.sin(2*np.pi*f*t)+.4*np.sin(4*np.pi*f*t)+.18*np.sin(6*np.pi*f*t))*np.exp(-t*2.2)*np.minimum(1,t*200)*np.minimum(1,(d-t)*30)*.55
def lead(m,d):
    t=T(d);f=hz(m)*(1+.004*np.sin(2*np.pi*5.5*t)*np.minimum(1,t*4));p=np.cumsum(f)/SR*2*np.pi
    return sum(np.sin(k*p)/k**1.25 for k in range(1,9))*np.minimum(1,t*60)*np.minimum(1,(d-t)*14)*.17
def taiko(v=1.,f=62):
    t=T(.8);return (np.sin(2*np.pi*(f*t+f*.09*(1-np.exp(-t*28))))*np.exp(-t*6)+band(noise(.8),80,900)*np.exp(-t*38)*.7)*v
def tick(v=1.):
    t=T(.09);return band(noise(.09),2500,9000)*np.exp(-t*65)*v*.5
def clap(v=1.):
    t=T(.25);return band(noise(.25),700,4500)*np.exp(-t*24)*v*.6
def bell(f,d,v=1.):
    t=T(d);return sum(a*np.sin(2*np.pi*f*r*t)*np.exp(-t*k) for r,a,k in[(.5,.7,.5),(1,.8,.8),(1.19,.5,1.1),(1.5,.35,1.4),(2,.45,1.7),(2.52,.25,2.4),(3.01,.2,3.2),(4.1,.12,5)])*np.minimum(1,t*300)*np.minimum(1,(d-t)*6)*v*.35
class Mix:
    def __init__(s,d): s.n=int(d*SR);s.b=np.zeros((s.n,2));s.w=np.zeros((s.n,2))
    def add(s,x,at,g=1.,pan=0.,wet=.25):
        i=(int(at*SR)+np.arange(len(x)))%s.n;st=np.stack([x*g*np.sqrt((1-pan)/2),x*g*np.sqrt((1+pan)/2)],1);np.add.at(s.b,i,st);np.add.at(s.w,i,st*wet)
    def out(s,name):
        n=int(2.2*SR);t=np.arange(n)/SR;ir=np.stack([band(R.standard_normal(n),200,6000)*np.exp(-t*3)for _ in(0,1)],1);ir/=np.sqrt((ir**2).sum(0))
        F=np.fft.rfft(s.w,axis=0);I=np.fft.rfft(np.concatenate([ir,np.zeros((s.n-n,2))]),axis=0);x=s.b+np.fft.irfft(F*I,s.n,axis=0)*.9
        write(name,x,.2)
def write(name,x,rms=None):
    if x.ndim==1:x=np.stack([x,x],1)
    if rms: x=np.tanh(x/np.sqrt((x**2).mean())*rms*1.1)
    x=x/np.abs(x).max()*.86;p=f'{OUT}/{name}.ogg'
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',p],input=x.astype('<f4').tobytes(),check=True)
def m_town():
    B=60/84;m=Mix(B*4*16);ch=[[50,57,62,65],[46,53,58,62],[48,55,60,64],[45,52,57,64]]*4
    mel=[(0,74,1.5),(1.5,77,.5),(2,81,2),(4,79,1),(5,77,1),(6,74,2),(8,72,1.5),(9.5,74,.5),(10,76,2),(12,69,3.5)]
    for b,c in enumerate(ch):
        m.add(pad(c[1:],B*4.6),b*4*B,.8,0,.5);m.add(bass(c[0]-12,B*3),b*4*B,.55)
        for i,k in enumerate([0,1,2,3,2,1,3,2]): m.add(koto(c[k]+(12 if i%4==3 else 0)),(b*4+i*.5)*B,.4+.12*(i%4==0),(-.4,.4)[i%2],.35)
        if b%4==0:m.add(bell(hz(62),5),b*4*B,.3,0,.6)
    for r,ins in((4,flute),(8,None),(12,flute)):
        for a,n,d in mel: m.add(ins(n,d*B*.98) if ins else koto(n+0,2.2),(r*4+a)*B,.62,.12,.45)
    m.out('music_town')
def m_title():
    B=60/66;m=Mix(B*4*10);ch=[[50,57,62,69],[53,60,65,69],[46,58,62,65],[45,57,61,64],[43,55,58,62]]*2
    for b,c in enumerate(ch):
        m.add(pad(c,B*4.8,1.2),b*4*B,1,0,.6);m.add(bass(c[0]-12,B*3.5),b*4*B,.4)
        for i,k in enumerate([0,2,3,2]):m.add(koto(c[k]+12,2.5),(b*4+i)*B,.34,(-.5,.5)[i%2],.5)
        if b%2==0:m.add(bell(hz(50),7),b*4*B,.55,0,.7)
    for r in(0,5):
        for a,n,d in[(2,69,2),(4,72,3),(7,70,1),(8,69,2),(10,65,2),(12,64,3),(15,65,1),(16,62,3.8)]:m.add(flute(n+(12 if r else 0),d*B),(r*4+a)*B,.5,.1,.6)
    m.out('music_title')
def fight(name,bpm,root,ch,mel,heavy):
    B=60/bpm;m=Mix(B*4*16)
    for b in range(16):
        c=[root+x for x in ch[b%len(ch)]]
        for i in range(8):m.add(bass(c[0]-24+(12 if i%4==3 else 0),B*.55),(b*4+i*.5)*B,.62,0,.05)
        m.add(pad([x for x in c],B*4.2,.2),b*4*B,.9,0,.4)
        for q,v in([(0,1),(.75,.6),(1.5,.85),(2.5,.95),(3.25,.6)] if heavy else[(0,1),(1.5,.7),(2.5,.9)]):m.add(taiko(v,52 if heavy else 62),(b*4+q)*B,.9,0,.2)
        for q in(1,3):m.add(clap(),(b*4+q)*B,.62,.1,.2)
        for i in range(16):m.add(tick(.5+.5*(i%4==2)),(b*4+i*.25)*B,.4,.3)
        for i,k in enumerate([0,1,2,1,0,2,1,2]*2):
            if b>=4 or i%2==0:m.add(koto(c[k]+12,.7),(b*4+i*.25)*B,.25,(-.5,.5)[i%2],.2)
        if b%8==7:
            for i in range(8):m.add(taiko(.4+.08*i,90-i*4),(b*4+2+i*.25)*B,.6,-.4+.1*i)
        if heavy and b%4==0:m.add(bell(hz(root-12),5),b*4*B,.7,0,.5)
    for r in(4,8,12):
        for a,n,d in mel:m.add((lead if r!=8 else flute)(root+n+(12 if r==8 else 0),d*B*.95),(r*4+a)*B,.95 if r!=8 else .7,-.1,.3)
    m.out(name)
def m_battle(): fight('music_battle',148,57,[[0,7,12],[0,7,12],[-4,8,12],[-2,7,10]],[(0,12,1),(1,15,.5),(1.5,17,.5),(2,19,1.5),(3.5,17,.5),(4,15,1),(5,17,.5),(5.5,15,.5),(6,12,2),(8,12,.5),(8.5,15,.5),(9,20,1.5),(10.5,19,1.5),(12,17,1),(13,14,1),(14,10,2)],False)
def m_boss(): fight('music_boss',160,50,[[0,7,12],[1,8,13],[0,7,12],[-2,6,13]],[(0,24,1.5),(1.5,25,.5),(2,24,1),(3,19,1),(4,20,1.5),(5.5,25,.5),(6,20,2),(8,19,.5),(8.5,20,.5),(9,24,1),(10,27,1.5),(11.5,25,.5),(12,24,1),(13,22,1),(14,18,2)],True)
def sfx():
    def env(d,k):t=T(d);return np.exp(-t*k)*np.minimum(1,t*900)*np.minimum(1,(d-t)*40)
    def sweep(d,lo,hi,k):
        n=noise(d);o=np.zeros_like(n);N=6;L=len(n)
        for i in range(N):
            c=lo*(hi/lo)**(i/(N-1));w=np.exp(-((np.arange(L)/L-(i+.5)/N)*N/1.2)**2);o+=band(n,c*.6,c*1.6)*w
        return o*env(d,k)
    def pd(x,n):return np.concatenate([x,np.zeros(max(0,n-len(x)))])
    def add(*x):n=max(map(len,x));return sum(pd(a,n) for a in x)
    def seq(l):n=max(int(a*SR)+len(x)for a,x in l);o=np.zeros(n)
    t=T(.4);S={}
    def sq(l):
        n=max(int(a*SR)+len(x) for a,x in l);o=np.zeros(n)
        for a,x in l:i=int(a*SR);o[i:i+len(x)]+=x
        return o
    S['tap']=add(koto(81,.25)*.6,tick(.4));S['back']=koto(69,.3)*.6;S['error']=sq([(0,koto(57,.25)),(.09,koto(56,.3))])
    S['slash']=add(sweep(.28,1200,6500,9)*2,bell(2600,.3,.25));S['heavy']=add(sweep(.42,400,3600,6)*2,taiko(.8,55))
    S['hit']=add(taiko(.8,95)[:int(.3*SR)]*env(.3,9),clap(1.3));S['crit']=add(taiko(1.2,60),clap(2),bell(1500,.7,.5),sweep(.4,3000,900,8))
    S['fire']=add(band(noise(1.1),60,1400)*env(1.1,3.2)*(1+.6*band(noise(1.1),5,40)/.05*.02),taiko(1,48));S['rock']=add(taiko(1.4,42),band(noise(.8),100,1800)*env(.8,6)*1.1)
    S['ice']=add(*[pd(np.concatenate([np.zeros(int(i*.035*SR)),bell(1900+i*430,.7,.35)]),10) for i in range(6)],sweep(.5,7000,2500,6))
    tt=T(.7);S['dark']=add(np.sin(2*np.pi*(190*tt-120*tt**2))*env(.7,4)*.9,sweep(.7,900,200,3.5)*1.6)
    S['heal']=sq([(i*.07,add(koto(n,.9)*.8,bell(hz(n+12),.8,.2)))for i,n in enumerate([69,74,78,81,86])]);S['buff']=sq([(i*.06,koto(n,.6))for i,n in enumerate([62,69,74])]+[(0,sweep(.5,400,2600,4))])
    S['break']=add(bell(900,1.4,1),sweep(.7,6000,700,5)*2,taiko(1.3,45));S['bell']=bell(196,4,1);S['ult']=add(sweep(.9,200,5200,1.2)*1.4,np.concatenate([np.zeros(int(.35*SR)),bell(294,1.6,.9)]))
    S['coin']=sq([(0,bell(1800,.3,.6)),(.07,bell(2400,.5,.6))]);S['level']=sq([(i*.09,add(koto(n,1),bell(hz(n),.9,.35)))for i,n in enumerate([62,66,69,74,78])])
    S['win']=sq([(a*.17,add(lead(n,d*.17)*2,koto(n,1)*.8,koto(n-12,1)*.5))for a,n,d in[(0,69,1),(1,69,1),(2,74,2),(4,78,2),(6,76,1),(7,78,1),(8,81,6)]]+[(1.36,bell(294,2.4,.7)),(0,taiko()),(1.36,taiko(1.2))])
    S['lose']=sq([(a*.34,flute(n,.34*d))for a,n,d in[(0,69,1),(1,65,1),(2,64,1),(3,57,4)]]+[(1,bell(110,3,.8))])
    for k,x in S.items():write('sfx_'+k,x)
if __name__=='__main__':
    os.makedirs(OUT,exist_ok=True)
    with ProcessPoolExecutor(4) as ex:
        for f in[ex.submit(g)for g in(m_town,m_title,m_battle,m_boss,sfx)]:f.result()
