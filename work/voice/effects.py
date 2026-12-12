"""Original spot effects and a loop of winter swing for Snowball."""
from pathlib import Path
import math
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt
from scipy.io import wavfile

R = 44100
out = Path('work/Snowball/audio')
rng = np.random.default_rng(605)
tau=math.tau

def time(d):
    return np.arange(round(d*R))/R

def note(key):
    return 440*2**((key-69)/12)

def noise(t,lo,hi):
    a=sosfilt(butter(2,[lo,hi],fs=R,btype='bandpass',output='sos'),rng.normal(size=len(t)))
    return a/a.std()

def chime(f,d=1.0,rate=4):
    t=time(d)
    a=0
    for ratio,wt in [(1.,1.),(2.01,.45),(3.97,.093),(6.17,.072)]:
        a+=np.sin(tau*f*ratio*t)*np.exp(-rate*t*ratio**.45)*wt
    return a*(1-np.exp(-360*t))*np.clip((d-t)*20,0,1)

def mix(a,b,start,vol=1):
    j=int(start*R)
    n=min(len(a)-j,len(b))
    if n>0: a[j:j+n]+=b[:n]*vol

def export(label,a,volume=.87):
    a[:70]*=np.linspace(0,1,70)
    a[-400:]*=np.linspace(1,0,400)
    a=a/(np.abs(a).max()+1e-7)
    wavfile.write(out/(label+'.wav'),R,(a*volume*32760).astype('<i2'))

for name,keys,span in [('click',[81,88],.037),('spare',[74,81,85,88],.088),
                       ('strike',[74,78,81,86,93,97],.076),('complete',[62,69,76,78,81,86,90,93],.123)]:
    a=time(span*len(keys)+.94)*0
    for n,k in enumerate(keys):
        mix(a,chime(note(k),.97,6.5),span*n)
        if name!='click':
            mix(a,chime(note(k-12),.68,6.),span*n+.026,.48)
    export(name,a)
t=time(.55)
export('push',(np.sin(tau*(58*t+3.6*(1-np.exp(-27*t))))+.24*noise(t,110,390))*np.exp(-12*t)+noise(t,380,3500)*.24*np.exp(-74*t))
t=time(1.52)
phase=200*t+8*t*t
export('roll',(.83*noise(t,56,167)+.25*noise(t,730,3700)+.42*np.sin(phase*math.pi))*(.55+.35*np.sin(t*21)**8)*np.minimum(t*4+.15,1)*np.clip((1.52-t)*3.,0,1))
for i in range(4):
    t=time(.75)
    a=.65*noise(t,200,5900)*np.exp(-12*t)+1.1*noise(t,60,230)*np.exp(-9*t)
    for j in range(15):
        u=time(.25)
        f=rng.uniform(315,1250)
        p=rng.uniform(.015,.26)
        b=(np.sin(tau*f*u)+np.sin(tau*f*1.72*u)*.26+noise(u,1100,6600)*.36)*np.exp(-rng.uniform(21,39)*u)
        mix(a,b,p,.5)
    export('snow'+str(i),a)
t=time(.62)
export('zip',noise(t,360,3700)*(.5-.5*np.cos(tau*t/.62))**2)
t=time(.71)
export('boing',np.sin(tau*(135*t+34*t*t+4.7*(1-np.exp(-8*t))+.82*np.sin(tau*11*t)*np.exp(-4*t)))*np.exp(-4*t))
t=time(.8)
export('miss',np.sin(tau*(245*t-91*t*t+np.sin(33*t)*.077))*.62*np.exp(-2.7*t)+.23*noise(t,75,400)*np.exp(-5*t))
t=time(.6)
export('chirp',np.sin(tau*(1480*t+12*np.cos(tau*t*4.0)))*np.sin(tau*t*2.35)**8*np.exp(-2*t))
# A chorus of startled squeals with staggered start times and different vibrato.
for i in range(3):
    a=time(1.08)*0
    for j in range(5):
        d=rng.uniform(.38,.79)
        u=time(d)
        rise=rng.uniform(.1,.28)
        base=rng.uniform(330,650)
        f=base*(1.+.038*np.sin(tau*u*rng.uniform(6,14))+.72*(1-np.exp(-u*10))-.64*(u/d)**3)
        ph=tau*np.cumsum(f)/R
        harmonics=sum(np.sin(ph*k)*w for k,w in [(1,.75),(2,.52),(3,.37),(4,.21),(6,.13)])
        envelope=np.minimum(u/.044,1)*np.clip((d-u)/.19,0,1)
        mix(a,(harmonics+.096*noise(u,1200,7200))*envelope,rng.uniform(.0,.2))
    export('yell'+str(i),a,.73)
# 32 bars, 112 bpm. Felt bass, clockwork sleigh bells, celeste, and a mellow piano.
beat=60/112
total=32*beat*4
music=time(total)*0
chords=[(38,[54,57,61,64]),(35,[54,57,62,66]),(40,[55,59,62,66]),(33,[55,59,61,64]),
        (38,[54,57,61,64]),(42,[52,57,60,63]),(43,[54,59,62,66]),(33,[55,58,61,64]),
        (35,[54,57,62,66]),(42,[52,57,61,66]),(43,[55,59,62,66]),(40,[55,59,62,65]),
        (38,[54,57,61,64]),(35,[54,57,60,63]),(40,[55,59,62,66]),(33,[55,59,61,64])]
for i in range(32):
    bass,chord=chords[i%16]
    for j in range(4):
        start=beat*(4*i+j)
        key=bass+[0,7,12,7][j]
        u=time(.47)
        phase=tau*note(key)*u
        pluck=(np.sin(phase)+.4*np.sin(phase*2)+.11*np.sin(phase*3))*np.exp(-6.3*u)*np.minimum(1,u*105)
        mix(music,pluck,start,.54)
        for f in [3260,4130,5600,7800]:
            mix(music,chime(f,.134,28),start+.01,.025 if j%2==0 else .055)
        if j%2:
            mix(music,noise(u,1350,10500)*np.exp(-19*u),start,.065)
    for slot in [.0,1.66,3.0]:
        for j,k in enumerate(chord):
            mix(music,chime(note(k),.64,7.5),beat*(4*i+slot)+.008*j,.14)
    melody=[[81,78,74,76],[78,81,85],[83,79,76,74],[76,73,69],[74,76,81],[81,78,75,73],[71,74,79,83],[81,79,76],
            [78,81,86,85],[81,78,76],[79,83,86],[88,83,79,77],[78,76,74],[75,78,81,84],[83,79,76],[73,76,81,85]][i%16]
    for j,k in enumerate(melody):
        if i>=16 and j==0: k-=12
        slot=[.0,.67,1.67,2.67][j]
        mix(music,chime(note(k),1.19,4.3),beat*(4*i+slot),.255)
        mix(music,chime(note(k+12),.69,6.1),beat*(4*i+slot)+.013,.068)
left=music+.17*np.roll(music,int(.17*R))
right=music+.19*np.roll(music,int(.28*R))
stereo=np.column_stack((left,right))
wavfile.write("work/voice/night.wav",R,(stereo/np.max(np.abs(stereo))*28640).astype('<i2'))
subprocess.run(['ffmpeg','-loglevel','error','-y','-i','work/voice/night.wav','-c:a','libvorbis','-q:a','6',str(out/'lake.ogg')],check=True)

